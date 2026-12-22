#!/usr/bin/env python3
"""Coverage facts of the corpus: what every test asserts, so a restructure PR can prove it lost nothing.

  facts.py extract <corpus checkout> <out.tsv>
      one row per asserted fact of every [Test] procedure, and per @expect line of every must-not-compile case
  facts.py diff <base.tsv> <head.tsv> [rename-map.tsv [facts-changes.tsv]]
      exit 1 when a base case is missing at head, or a base fact is not held at head by the same case
      (or by the cases the rename map sends it to), unless a facts-changes line replaces that fact
  facts.py map <base rename-map.tsv or -> <head rename-map.tsv>
      exit 1 when a line of the base map is gone at head (the map is append-only), or a head line is not in the
      format al-runtime-rs reads (crates/al-test-cli/src/rename_map.rs)

A row key is "<app folder>/<codeunit id>/<test name>", or "mnc/<file stem>" for a must-not-compile case. The case key that
diff compares is "<codeunit id>/<test name>" (the JUnit key; owner decision 2026-11-28): the app folder is not part of it, so a
move to another app keeps every key. Codeunit ids are unique across the apps; one case key in two apps is an error. A fact is (kind, expected value, API members of the checked expression, #if context of the test procedure):

  Assert.AreEqual(e, a) / AreNotEqual   -> eq / ne | e | members(a)
  Assert.IsTrue(x) / IsFalse(x)         -> true / false | | members(x), or x when it calls nothing
  Assert.ExpectedError(t)               -> error | t |
  Assert.ExpectedErrorCode(c)           -> errorcode | c |
  <x>.Expect(n, v)                      -> expect | n=v |
  <x>.Observe(n, e) / ObserveError      -> observe / observeerror | n | members(e)
  must-not-compile // @expect line      -> mnc | CODE | text | the @from/@until/@target/@depends lines
  every codeunit (not in must-not-compile) -> a row "codeunit-name/<id>", kind name, value its name
  a test with no assertion              -> runs (it pins "runs without error")

The facts of a test include the facts of the procedures of its own codeunit that it calls, transitively. Paths and variable names do
not count, so moving a file or renaming a local keeps every fact. Known weakness: when the checked value is a local variable, only
the kind and the expected value are compared; the full CI run covers the rest.

The rename map (tests/rename-map.tsv) has lines old_key<TAB>new_key, each key a row key (the app folder is read but not compared).
It is only read for a base key that is gone at head: its facts must then be held by the union of its new keys. A renamed test,
a renumbered codeunit (one line per test) and a removed or merged test each need a line. al-runtime-rs cites a codeunit by its
name (owner decision 2026-11-28), so a codeunit whose name changes (AL compares names without case) needs a line
codeunit-name/<id>/<old name><TAB>codeunit-name/<id>/<new name>, the same id on both sides. Lines starting with # and the header
line are skipped; a repeated line (a union merge, .gitattributes) counts once.

The facts-changes file (tests/facts-changes.tsv) records an intended change of an asserted fact (real BC does something else than
the test said). One line per changed fact, ten tab-separated columns:
  key, old kind, old value, old members, old ifctx, new kind, new value, new members, new ifctx, reason
A line covers one missing occurrence of the old fact of that base key when the new fact is held at head by the key (or by its
rename targets). The reason is required. A lost-fact report prints the first five columns of the line to add.
A line whose new kind is "removed" (new value, members and ifctx empty) drops one occurrence of a broken check with no
replacement, for example a check that asserted recycled memory, not BC behavior. It fails as BAD REMOVAL when the head still
holds that fact. The reason is required, and the pull request body names the line.
"""
import collections
import os
import re
import subprocess
import sys

CU = re.compile(r'^\s*codeunit\s+(\d+)\s+("(?:[^"])*"|\w+)', re.I | re.M)
PROC = re.compile(r'^[ \t]*(?:\[[^\]]*\]\s*)*(?:local\s+|internal\s+)?procedure\s+("?[\w ]+"?)\s*\(', re.I | re.M)
CALL = re.compile(r'\b(Assert\.(AreEqual|AreNotEqual|IsTrue|IsFalse|ExpectedError|ExpectedErrorCode)|\w+\.(Expect|Observe|ObserveError))\s*\(', re.I)
MNC_APP = 'must-not-compile'
NAME = 'codeunit-name/'
HEADER = 'key\tpath\tkind\tvalue\tmembers\tifctx\n'
MAP_HEADER = 'old_key\tnew_key'
REMOVED = 'removed'  # new kind of a facts-changes line that drops a broken check with no replacement
CHANGES_HEADER = 'key\told_kind\told_value\told_members\told_ifctx\tnew_kind\tnew_value\tnew_members\tnew_ifctx\treason'


def strip(src):
    """Remove comments, keep strings and the line structure."""
    o, i, n = [], 0, len(src)
    while i < n:
        c = src[i]
        if c == "'":
            j = i + 1
            while j < n:
                if src[j] == "'":
                    if j + 1 < n and src[j + 1] == "'":
                        j += 2
                        continue
                    break
                if src[j] == '\n':
                    break
                j += 1
            o.append(src[i:j + 1])
            i = j + 1
        elif c == '"':
            j = src.find('"', i + 1)
            if j < 0 or '\n' in src[i:j]:
                j = i
            o.append(src[i:j + 1])
            i = j + 1
        elif src.startswith('//', i):
            j = src.find('\n', i)
            i = n if j < 0 else j
        elif src.startswith('/*', i):
            j = src.find('*/', i + 2)
            j = n if j < 0 else j + 2
            o.append('\n' * src[i:j].count('\n'))
            i = j
        else:
            o.append(c)
            i += 1
    return ''.join(o)


def body_end(s, start):
    """End of the { } block that starts at or after start."""
    d = 0
    i = s.find('{', start)
    if i < 0:
        return len(s)
    k, n = i, len(s)
    while k < n:
        c = s[k]
        if c == "'":
            j = k + 1
            while j < n and s[j] != '\n':
                if s[j] == "'":
                    if j + 1 < n and s[j + 1] == "'":
                        j += 2
                        continue
                    break
                j += 1
            k = j + 1
            continue
        if c == '"':
            j = s.find('"', k + 1)
            if j != -1 and '\n' not in s[k:j]:
                k = j + 1
                continue
        if c == '{':
            d += 1
        elif c == '}':
            d -= 1
            if d == 0:
                return k + 1
        k += 1
    return len(s)


def args_of(s, i):
    """The top-level arguments of the call whose '(' ends just before i."""
    d, cur, out = 1, [], []
    while i < len(s) and d:
        c = s[i]
        if c == "'":
            j = i + 1
            while j < len(s) and not (s[j] == "'" and (j + 1 >= len(s) or s[j + 1] != "'")):
                j += 2 if s[j] == "'" else 1
            cur.append(s[i:j + 1])
            i = j + 1
            continue
        if c in '([':
            d += 1
        elif c in ')]':
            d -= 1
            if d == 0:
                break
        if c == ',' and d == 1:
            out.append(''.join(cur).strip())
            cur = []
        else:
            cur.append(c)
        i += 1
    out.append(''.join(cur).strip())
    return out


def members(x):
    return ','.join(sorted(set(m.lower() for m in re.findall(r'(?:\.|\b)([A-Za-z_]\w*)\s*\(', x))))


def ifctx(src, pos):
    stack = []
    for m in re.finditer(r'^\s*#(if|elif|else|endif)\b([^\n]*)', src[:pos], re.M | re.I):
        k = m.group(1).lower()
        if k == 'if':
            stack.append(m.group(2).strip())
        elif k in ('elif', 'else') and stack:
            stack[-1] = ('not ' + stack[-1]) if k == 'else' else m.group(2).strip()
        elif k == 'endif' and stack:
            stack.pop()
    return '&'.join(stack)


def facts_of(body):
    out = []
    for am in CALL.finditer(body):
        a = args_of(body, am.end())
        m = (am.group(2) or am.group(3)).lower()
        if m in ('areequal', 'arenotequal'):
            fact = ('eq' if m == 'areequal' else 'ne', a[0], members(a[1] if len(a) > 1 else ''))
        elif m in ('istrue', 'isfalse'):
            fact = (m[2:], '', members(a[0]) or a[0])
        elif m == 'expectederror':
            fact = ('error', a[0], '')
        elif m == 'expectederrorcode':
            fact = ('errorcode', a[0], '')
        elif m == 'expect':
            fact = ('expect', '='.join(a[:2]), '')
        else:
            fact = (m, a[0], members(a[1] if len(a) > 1 else ''))
        out.append(fact)
    return out


def mnc_rows(f, raw):
    hdr = [l for l in raw.splitlines() if l.startswith('//')]
    scope = ' '.join(l[2:].strip() for l in hdr if re.match(r'//\s*@(from|until|target|depends)\b', l))
    key = 'mnc/' + os.path.basename(f)[:-3]
    return [(key, f, 'mnc', m.group(1).strip(), scope, '') for m in (re.match(r'//\s*@expect\s+(.*)', l) for l in hdr) if m]


def test_rows(app, f, raw):
    rows = []
    s = strip(raw)
    for cm in CU.finditer(s):
        rows.append((NAME + cm.group(1), f, 'name', cm.group(2).strip('"'), '', ''))
        end = body_end(s, cm.end())
        cu = s[cm.end():end]
        if not re.search(r'Subtype\s*=\s*Test\b', cu, re.I):
            continue
        procs = list(PROC.finditer(cu))
        bodies = {}
        for k, pm in enumerate(procs):
            e = procs[k + 1].start() if k + 1 < len(procs) else len(cu)
            bodies[pm.group(1).strip('"').lower()] = cu[pm.end():e]

        def reach(name, seen):
            # the facts of a procedure and of the procedures of the same codeunit it calls, transitively
            if name in seen or name not in bodies:
                return []
            seen.add(name)
            body = bodies[name]
            out = facts_of(body)
            for callee in sorted(set(c.lower().strip('"') for c in re.findall(r'(?<![.\w])("?[A-Za-z_][\w ]*"?)\s*\(', body))):
                if callee in bodies and callee != name:
                    out += reach(callee, seen)
            return out

        for pm in procs:
            head = cu[pm.start():pm.end()]
            prev = cu[max(0, pm.start() - 200):pm.start()].split('\n')
            if not re.search(r'\[\s*Test\s*\]', head + '\n'.join(l for l in prev[-4:] if l.strip().startswith('[')), re.I):
                continue
            name = pm.group(1).strip('"')
            key = f'{app}/{cm.group(1)}/{name}'
            ctx = ifctx(s, cm.end() + pm.end())
            fl = reach(name.lower(), set())
            rows += [(key, f, fact[0], fact[1], fact[2], ctx) for fact in fl]
            if not fl:
                rows.append((key, f, 'runs', '', '', ctx))
    return rows


def extract(root, out):
    ls = subprocess.run(['git', '-C', root, 'ls-files', 'tests/'], capture_output=True, text=True, check=True).stdout.split('\n')
    rows = []
    for f in sorted(x for x in ls if x.endswith('.al')):
        app = f.split('/')[1]
        raw = open(os.path.join(root, f), encoding='utf-8-sig', errors='replace').read()
        rows += mnc_rows(f, raw) if app == MNC_APP else test_rows(app, f, raw)
    with open(out, 'w', encoding='utf-8') as o:
        o.write(HEADER)
        for r in rows:
            o.write('\t'.join(x.replace('\t', ' ').replace('\n', ' ') for x in r) + '\n')
    print(sum(1 for r in rows if r[2] != 'name'), 'facts,', len({r[0] for r in rows if r[2] != 'name'}), 'tests and must-not-compile cases')
    return 0


def case_key(k):
    """The case key of a row key: "<codeunit id>/<test name>" without the app folder; a must-not-compile key as it is."""
    return k if k.startswith('mnc/') else k.split('/', 1)[-1]


def load(p):
    """{case key: Counter of facts}, {case key: (row key, path)}, {codeunit id: (name, path)}."""
    d = collections.defaultdict(collections.Counter)
    where, names = {}, {}
    with open(p, encoding='utf-8') as fh:
        for line in fh.read().splitlines()[1:]:
            k, f, kind, v, mem, ctx = line.split('\t')
            if kind == 'name':
                cid = k[len(NAME):]
                if names.setdefault(cid, (v, f))[0] != v:
                    raise SystemExit(f'{p}: codeunit {cid} is declared twice: "{names[cid][0]}" ({names[cid][1]}) and "{v}" ({f})')
                continue
            ck = case_key(k)
            if where.setdefault(ck, (k, f))[0] != k:
                raise SystemExit(f'{p}: case key {ck} is in two apps: {where[ck][0]} ({where[ck][1]}) and {k} ({f})')
            d[ck][(kind, v, mem, ctx)] += 1
    return d, where, names


def load_map(p):
    rmap = collections.defaultdict(list)
    if not p:
        return rmap
    with open(p, encoding='utf-8') as fh:
        for line in fh.read().splitlines():
            if not line.strip() or line.startswith('#') or line.startswith(MAP_HEADER):
                continue
            parts = line.split('\t')
            if len(parts) < 2 or not parts[0] or not parts[1]:
                raise SystemExit(f'{p}: not old_key<TAB>new_key: {line!r}')
            if parts[0].startswith(NAME):
                continue
            new = case_key(parts[1])
            if new not in rmap[case_key(parts[0])]:
                rmap[case_key(parts[0])].append(new)
    return rmap


def load_names(p):
    """{(codeunit id, old name lower case): {new names, lower case}} from the codeunit-name lines of a rename map."""
    out = collections.defaultdict(set)
    for line in map_lines(p):
        parts = line.split('\t')
        if len(parts) >= 2 and parts[0].startswith(NAME):
            cid, _, old = parts[0][len(NAME):].partition('/')
            out[(cid, old.lower())].add(parts[1][len(NAME):].partition('/')[2].lower())
    return out


def load_changes(p):
    """{base key: [(old fact, new fact)]} from a facts-changes file."""
    changes = collections.defaultdict(list)
    if not p:
        return changes
    with open(p, encoding='utf-8') as fh:
        for line in fh.read().splitlines():
            if not line.strip() or line.startswith('#') or line.startswith(CHANGES_HEADER):
                continue
            parts = line.split('\t')
            if len(parts) != 10 or not parts[0] or not parts[1] or not parts[5] or not parts[9].strip() or (
                    parts[5] == REMOVED and any(parts[6:9])):
                raise SystemExit(f'{p}: not key, old kind, old value, old members, old ifctx, new kind, new value, new members, new ifctx, reason (10 columns, reason required): {line!r}')
            changes[case_key(parts[0])].append((tuple(parts[1:5]), tuple(parts[5:9])))
    return changes


def diff(base, head, ren=None, chg=None, out=print):
    b, bw, bn = load(base)
    h, hw, hn = load(head)
    rmap = load_map(ren)
    renames = load_names(ren)
    changes = load_changes(chg)
    gh = os.environ.get('GITHUB_ACTIONS') == 'true'
    err = '::error::' if gh else ''
    lost_cases, lost_facts, bad_targets, bad_removals = [], [], [], []
    for k, facts in b.items():
        if k in h:
            targets = [k]
        else:
            targets = rmap.get(k, [])
            if not targets:
                lost_cases.append(k)
                continue
            bad_targets += [(bw[k][0], t) for t in targets if t not in h]
        pool = collections.Counter()
        for t in targets:
            pool.update(h.get(t, {}))
        for fct, n in facts.items():
            missing = n - pool[fct]
            if missing > 0:
                # an intended change: a facts-changes line from this fact to a fact the head holds
                missing -= sum(1 for old, new in changes.get(k, []) if old == fct and new[0] != REMOVED and pool[new] > 0)
            removed = sum(1 for old, new in changes.get(k, []) if old == fct and new[0] == REMOVED)
            if removed > max(missing, 0):
                bad_removals.append((*bw[k], fct))
            missing -= removed
            if missing > 0:
                lost_facts.append((*bw[k], fct))
    for k in lost_cases:
        out(f'{err}LOST CASE  {bw[k][0]}  ({bw[k][1]}): not at head and not in the rename map')
    for k, t in bad_targets:
        out(f'{err}BAD RENAME  {k} -> {t}: the new key is not at head')
    for k, p, f in bad_removals:
        out(f'{err}BAD REMOVAL  {k}  ({p}): a removed line names kind={f[0]} value={f[1]} members={f[2]} ifctx={f[3]}, which the head still holds')
    for k, p, f in lost_facts:
        out(f'{err}LOST FACT  {k}  ({p}): kind={f[0]} value={f[1]} members={f[2]} ifctx={f[3]}')
        out('facts-changes line: ' + '\t'.join((k,) + f) + '\t<new kind>\t<new value>\t<new members>\t<new ifctx>\t<reason>')
    # a codeunit that keeps its id and changes its name (AL compares names without case) needs a codeunit-name line
    renamed = [(cid, bn[cid][0], hn[cid]) for cid in sorted(bn, key=int) if cid in hn and bn[cid][0].lower() != hn[cid][0].lower()
               and hn[cid][0].lower() not in renames.get((cid, bn[cid][0].lower()), ())]
    for cid, old, (new, f) in renamed:
        out(f'{err}CODEUNIT RENAMED  {cid} "{old}" -> "{new}"  ({f}): not in the rename map')
        out(f'map line: {NAME}{cid}/{old}\t{NAME}{cid}/{new}')
    new = sum(1 for k in h if k not in b)
    out(f'{len(b)} base cases, {len(lost_cases)} lost cases, {len(lost_facts)} lost facts, {len(bad_targets)} bad renames, '
        f'{len(renamed)} renamed codeunits without a line, {new} new cases at head')
    return 1 if (lost_cases or lost_facts or bad_targets or bad_removals or renamed) else 0


def codeunit_id(cid):
    """Whether cid is a codeunit id as al-runtime-rs reads it (rename_map.rs `codeunit_id`): ASCII digits, below 2**32."""
    return cid.isdigit() and cid.isascii() and int(cid) < 2**32


def map_key(text):
    """(kind, None) for a key as al-runtime-rs reads it (rename_map.rs `key`; kind 'mnc' or 'test'), or a codeunit-name key
    (kind 'name'), else (None, why not)."""
    if text.startswith('mnc/'):
        return 'mnc', None
    if text.startswith(NAME):
        cid, _, name = text[len(NAME):].partition('/')
        if not codeunit_id(cid):
            return None, f'{cid!r} is not a codeunit id'
        return ('name', None) if name else (None, 'no codeunit name')
    parts = text.split('/', 2)
    if len(parts) < 3:
        return None, 'not <app folder>/<codeunit id>/<test name>'
    if not codeunit_id(parts[1]):
        return None, f'{parts[1]!r} is not a codeunit id'
    if not parts[2]:
        return None, 'no test name'
    return 'test', None


def map_lines(p):
    """The map lines of a rename map, comments, blank lines and the header left out; [] for no file."""
    if not p or not os.path.exists(p):
        return []
    with open(p, encoding='utf-8') as fh:
        return [l for l in fh.read().splitlines() if l.strip() and not l.startswith('#') and not l.startswith(MAP_HEADER)]


def map_check(base, head, out=print):
    """The rename map is append-only, and each of its lines is old_key<TAB>new_key in the format al-runtime-rs reads."""
    err = '::error::' if os.environ.get('GITHUB_ACTIONS') == 'true' else ''
    bad = 0
    lines = map_lines(head)
    for gone in sorted(set(map_lines(base)) - set(lines)):
        out(f'{err}MAP LINE REMOVED  {gone!r}: tests/rename-map.tsv is append-only; add a line, never edit or remove one')
        bad += 1
    for line in lines:
        cols = line.split('\t')
        kinds = [map_key(c) for c in cols[:2]]
        why = ('not old_key<TAB>new_key' if len(cols) < 2 else
               next((f'{c!r}: {w}' for c, (_, w) in zip(cols, kinds) if w), None) or
               ('two kinds of key on one line' if kinds[0][0] != kinds[1][0] else None) or
               ('a codeunit-name line with two codeunit ids' if kinds[0][0] == 'name' and
                cols[0].split('/')[1] != cols[1].split('/')[1] else None))
        if why:
            out(f'{err}BAD MAP LINE  {line!r}: {why}')
            bad += 1
    out(f'{len(lines)} map lines, {bad} problems')
    return 1 if bad else 0


def main(argv):
    if len(argv) >= 3 and argv[0] == 'extract':
        return extract(argv[1], argv[2])
    if len(argv) in (3, 4, 5) and argv[0] == 'diff':
        return diff(argv[1], argv[2], argv[3] if len(argv) > 3 else None, argv[4] if len(argv) > 4 else None)
    if len(argv) == 3 and argv[0] == 'map':
        return map_check(None if argv[1] == '-' else argv[1], argv[2])
    print(__doc__)
    return 2


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
