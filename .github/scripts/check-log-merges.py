#!/usr/bin/env python3
"""Checks that an object consolidation did not change what a test observes.

A consolidation replaces private log codeunits (and exact copies of other objects) by one shared
object. The shared trace "SH Trace" (tests/al-language-support/_fixtures/SHTrace.Codeunit.al) holds
its lines in one SingleInstance instance. Two logs may only be merged when these are the same:

  separator  the text a test reads back. A private log that wrote '; ', ' | ' or nothing between
             the lines, or put the separator between the lines only, needs
             SetSeparator(sep, between) in every test file that used it. ';' after every line is
             the default of the trace.
  limits     a private log that cuts its text (Text[N]) is not merged: the trace does not cut.
  reset      a test codeunit that binds SH Trace calls Reset() at least once: the instance lives as
             long as the session, so the lines and the separator of the codeunit before would leak.
  lifetime   a test that reads what the test before it left (name ends in _Read, Read<N>,
             _NextTest) must not call Reset() first: the private log kept its lines between tests.
  identity   a table, codeunit, report, report extension, enum or query is not replaced by a copy
             when the file of the test is about the object itself: its id (bookmark, GetUrl,
             bookmark), its first use in the session (load memo, setup calls, Global Triggers setup, Execute checked on
             first load) or its place among the extensions (report extensions are the test).
             A report extension is never merged.
  subscriber a table with a static EventSubscriber bound to it is never merged, neither away nor as
             the survivor: the subscriber would run for the tests of another file.

Usage: check-log-merges.py [base ref [head ref]]   (default: the merge base with origin/master, HEAD)
Exit 0 = nothing found, 1 = findings (printed), 2 = no base to compare with.
"""
import re
import subprocess
import sys

OBJ = re.compile(r'^(codeunit|table|page|pageextension|tableextension|report|reportextension|query|xmlport|'
                 r'enum|enumextension|interface|permissionset|permissionsetextension|profile|controladdin|entitlement)'
                 r'\s+(\d+)?\s*("[^"]+"|\w+)', re.M | re.I)
LOG_ADD = re.compile(r'procedure\s+(Add|Log|Write)\b')
LOG_READ = re.compile(r'procedure\s+(Take|Get|Dump|Text|Read|Joined)\b')
IDENTITY = re.compile(r'GetUrl|bookmark|first (time|load|write|touch|access|use)|session loads|load ?memo'
                      r'|GetDatabaseTableTriggerSetup|GetGlobalTableTriggerMask|Global Triggers?|trigger setup', re.I)
READER = re.compile(r'(_Read\b|_Read$|Read\d+_|Read\d+$|_NextTest)')
TABLE_SUB = re.compile(r'\[EventSubscriber\(\s*ObjectType::Table\s*,\s*Database::("[^"]+"|\w+)', re.I)
MANUAL = re.compile(r'EventSubscriberInstance\s*=\s*Manual\s*;', re.I)


def objects(text):
    ms = list(OBJ.finditer(text))
    out = {}
    for i, m in enumerate(ms):
        end = ms[i + 1].start() if i + 1 < len(ms) else len(text)
        out[(m.group(1).lower(), m.group(3).strip('"'))] = text[m.start():end]
    return out


def is_log(kind, body):
    return kind == 'codeunit' and LOG_ADD.search(body) and LOG_READ.search(body)


def log_format(body):
    """(separator literal, between) of a private log, None for the default ';' after every line."""
    add = re.search(r'procedure\s+(?:Add|Log|Write)\b.*?\n    end;', body, re.S)
    a = add.group(0) if add else ''
    if re.search(r'\.Add\(', a):  # a List: the separator is in the member that joins it
        j = re.search(r'procedure\s+(?:Joined|Text|Take|Get|Dump)\b.*?\n    end;', body, re.S)
        a = j.group(0) if j else a
    m = re.search(r"if\s+\w+\s*<>\s*''\s+then\s+\w+\s*\+=\s*('(?:[^']|'')*')\s*;\s*\w+\s*\+=\s*\w+\s*;", a)
    if m:
        return m.group(1), True
    m = re.search(r"\w+\s*\+=\s*\w+\s*\+\s*('(?:[^']|'')*')\s*;", a)
    if m:
        return (m.group(1), False) if m.group(1) != "';'" else None
    if re.search(r"\w+\s*\+=\s*\w+\s*;", a):
        return "''", False
    return None


def setsep_present(text, fmt):
    sep, between = fmt
    if sep == "''":  # nothing between the lines: both flags give the same text
        return bool(re.search(r"SetSeparator\(''\s*,\s*(true|false)\)", text))
    return f"SetSeparator({sep}, {'true' if between else 'false'})" in text


def subscribed_tables(files):
    """The tables that a static (not Manual) subscriber is bound to."""
    out = set()
    for text in files.values():
        for (kind, _), body in objects(text).items():
            if kind == 'codeunit' and not MANUAL.search(body):
                out.update(m.group(1).strip('"') for m in TABLE_SUB.finditer(body))
    return out


def mentions(text, name):
    return re.search(rf'"{re.escape(name)}"|Database::{re.escape(name)}\b', text) is not None


def check_subscribed(old, new, changed):
    """A merge must not move a test off, or onto, a table with a static subscriber."""
    out = []
    left = {name for text in new.values() for (kind, name) in objects(text) if kind == 'table'}
    removed = {}
    for path, text in old.items():
        if changed is None or path in changed:
            removed.update({name: path for (kind, name) in objects(text) if kind == 'table' and name not in left})
    old_subs = subscribed_tables(old)
    for name, path in sorted(removed.items()):
        if name in old_subs:
            out.append(f'{path}: table "{name}" has a static EventSubscriber bound to it; it is never merged')
    survivors = sorted(subscribed_tables(new))
    for path, text in new.items():
        if changed is not None and path not in changed:
            continue
        before = old.get(path, '')
        gone = sorted(n for n in removed if mentions(before, n))
        for table in survivors if gone else ():
            if mentions(text, table) and not mentions(before, table):
                out.append(f'{path}: "{gone[0]}" replaced by table "{table}", which has a static '
                           f'EventSubscriber bound to it; it is never merged')
    return out


def procedures(text):
    ms = list(re.finditer(r'^    procedure\s+(\w+)\s*\(', text, re.M))
    for i, m in enumerate(ms):
        end = ms[i + 1].start() if i + 1 < len(ms) else len(text)
        yield m.group(1), text[max(0, m.start() - 30):m.start()], text[m.start():end]


def check(old, new, changed=None):
    """old, new: {path: text} of the tests tree; changed: the paths the change touches (default all).
    Returns a list of findings."""
    out = []
    # an object that a file of the same app still declares was moved, not removed
    app = lambda path: '/'.join(path.split('/')[:2])
    declared = {(app(path), key) for path, text in new.items() for key in objects(text)}
    users_of = {}
    for path, text in old.items():
        for name in re.findall(r'Codeunit\s+"([^"]+)"', text):
            users_of.setdefault(name, set()).add(path)
    for path, text in old.items():
        if changed is not None and path not in changed:
            continue
        new_text = new.get(path)
        n_objs = objects(new_text) if new_text is not None else {}
        for (kind, name), body in objects(text).items():
            if (kind, name) in n_objs or (app(path), (kind, name)) in declared:
                continue
            if is_log(kind, body):
                if re.search(r'\bText\[\d+\]', body):
                    out.append(f'{path}: log "{name}" cuts its text (Text[N]); the trace does not')
                fmt = log_format(body)
                if fmt is None:
                    continue
                for user in sorted(users_of.get(name, ())):
                    if 'Subtype = Test' in old[user] and (user not in new or not setsep_present(new[user], fmt)):
                        out.append(f'{user}: log "{name}" wrote {fmt[0]} (between={fmt[1]}); '
                                   f'no SetSeparator({fmt[0]}, {"true" if fmt[1] else "false"}) in the file')
            elif kind == 'reportextension':
                out.append(f'{path}: report extension "{name}" removed; an extension is what the test is about')
            else:
                base_name = path.rsplit('/', 1)[-1]
                tests = [t for p, t in old.items() if 'Subtype = Test' in t and (p == path or base_name in t)]
                hit = next((m for t in tests for m in [IDENTITY.search(t)] if m), None)
                if hit:
                    out.append(f'{path}: {kind} "{name}" replaced by a copy in a file whose test observes the object '
                               f'itself ({hit.group(0)})')
    for path, text in new.items():
        if changed is not None and path not in changed:
            continue
        if 'Subtype = Test' not in text or '"SH Trace"' not in text:
            continue
        if not re.search(r'\.Reset\(\)', text):
            out.append(f'{path}: binds SH Trace and never calls Reset(); it would see the lines and separator of another codeunit')
        for name, before, body in procedures(text):
            if '[Test]' in before and READER.search(name) and re.search(r'^\s+\w+\.Reset\(\);', body, re.M) \
                    and re.search(r'\.(Take|Dump|Text)\(\)', body) and not re.search(r'\.Open(Edit|View|New)', body):
                out.append(f'{path}: {name} reads what the test before it left but calls Reset() first')
    return out + check_subscribed(old, new, changed)


def git(*args):
    r = subprocess.run(['git', *args], capture_output=True, text=True)
    return r.stdout if r.returncode == 0 else None


def tree(ref, paths):
    """The text of every path at ref, read with one git process."""
    if not paths:
        return {}
    r = subprocess.run(['git', 'cat-file', '--batch'], input=''.join(f'{ref}:{p}\n' for p in paths).encode(),
                       capture_output=True)
    data, out, i = r.stdout, {}, 0
    for p in paths:
        eol = data.index(b'\n', i)
        head = data[i:eol].split()
        if len(head) == 3 and head[1] == b'blob':
            size = int(head[2])
            out[p] = data[eol + 1:eol + 1 + size].decode('utf-8', 'replace')
            i = eol + 1 + size + 1
        else:
            i = eol + 1
    return out


def main(argv):
    head = argv[2] if len(argv) > 2 else 'HEAD'
    base = argv[1] if len(argv) > 1 else (git('merge-base', 'HEAD', 'origin/master') or '').strip()
    if not base:
        print('no base to compare with (no origin/master)')
        return 2
    changed = (git('diff', '--name-only', base, head, '--', 'tests') or '').split()
    paths = [p for p in changed if p.endswith('.al')]
    # every file that mentions a removed log is read from the base, so the user of a log is found
    all_base = (git('ls-tree', '-r', '--name-only', base, 'tests') or '').split()
    old = tree(base, [p for p in all_base if p.endswith('.al')])
    new = tree(head, sorted(set(old) | set(paths)))
    findings = check(old, new, set(paths))
    for f in findings:
        print(f)
    print(f'{len(findings)} finding(s)')
    return 1 if findings else 0


if __name__ == '__main__':
    sys.exit(main(sys.argv))
