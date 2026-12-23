#!/usr/bin/env python3
"""Every version change id in tests/ needs a page docs/content/changes/<id>.md, and every page's probe lines hold its id.

A version guard (#if BC29PLUS and similar) that exists because Business Central behavior or shipped data changed carries
the comment `// version change: <id>` on its own line (CONTRIBUTING.md, "Version changes site"). The page documents the
change on the public site. This check reads every line of a .al file under tests/ that mentions "version change" (also
"version changes", in any case), and takes from it the id of a `// version change: <id>` comment and every other token
of the form <major>.<minor>-<slug> (so an id written inside a sentence is checked too). It fails when such an id has no
page, when the id of a `// version change:` comment does not have the form <major>.<minor>-<slug>, when a page's front
matter `id:` differs from its file name, or when an entry `<path>:<line>` of a page's `probes:` list names a file or
line that does not exist or a line that does not hold the page's id.

Usage: check-version-change-docs.py [repo root]   (default: the current directory)
"""
import os
import re
import sys

COMMENT = re.compile(r'//\s*version change:\s*(\S+)', re.IGNORECASE)
MENTION = re.compile(r'version changes?\b', re.IGNORECASE)
TOKEN = re.compile(r'(?<![\w.])\d+\.\d+-[a-z][a-z0-9]*(?:-[a-z0-9]+)*')
ID_FORM = re.compile(r'^\d+\.\d+-[a-z0-9]+(?:-[a-z0-9]+)*$')
FRONT_ID = re.compile(r'^id:\s*["\']?([^"\'\s]+)["\']?\s*$', re.MULTILINE)
PROBE = re.compile(r'^\s*-\s*["\']?([^"\'\s:]+):(\d+)["\']?\s*$')


def line_ids(line):
    """The version change ids a line names: none unless it mentions "version change"."""
    if not MENTION.search(line):
        return []
    ids = [m.group(1).rstrip('.,;:)') for m in COMMENT.finditer(line)]
    ids += [t for t in TOKEN.findall(line) if t not in ids]
    return ids


def comment_ids(tests_dir):
    """{id: [(path, line), ...]} for every version change id in the .al files under tests_dir."""
    found = {}
    for root, dirs, files in os.walk(tests_dir):
        dirs.sort()
        for name in sorted(files):
            if not name.lower().endswith('.al'):
                continue
            path = os.path.join(root, name)
            with open(path, encoding='utf-8-sig', errors='replace') as f:
                for n, line in enumerate(f, 1):
                    for cid in line_ids(line):
                        found.setdefault(cid, []).append((path, n))
    return found


def front_matter(text):
    return text.split('---', 2)[1] if text.startswith('---') else ''


def probe_entries(front):
    """[(path, line)] of the front matter's `probes:` list."""
    out, inside = [], False
    for line in front.split('\n'):
        if re.match(r'^probes:\s*$', line):
            inside = True
            continue
        if inside:
            m = PROBE.match(line)
            if m:
                out.append((m.group(1), int(m.group(2))))
            elif line.strip():
                inside = line.startswith((' ', '\t'))
    return out


def probe_problems(cid, front, rel, root):
    problems = []
    for path, n in probe_entries(front):
        full = os.path.join(root, path)
        if not os.path.isfile(full):
            problems.append('%s: probe %s:%d: no such file' % (rel, path, n))
            continue
        with open(full, encoding='utf-8-sig', errors='replace') as f:
            lines = f.read().split('\n')
        if n < 1 or n > len(lines):
            problems.append('%s: probe %s:%d: the file has %d lines' % (rel, path, n, len(lines)))
        elif cid not in lines[n - 1]:
            problems.append('%s: probe %s:%d does not hold the id %s' % (rel, path, n, cid))
    return problems


def page_problems(changes_dir, root):
    """Problems of the pages themselves: an id that differs from the file name, a probe line without the id."""
    problems = []
    if not os.path.isdir(changes_dir):
        return problems
    for name in sorted(os.listdir(changes_dir)):
        if not name.endswith('.md') or name == '_index.md':
            continue
        path = os.path.join(changes_dir, name)
        with open(path, encoding='utf-8') as f:
            text = f.read()
        rel = os.path.relpath(path, root)
        front = front_matter(text)
        m = FRONT_ID.search(front)
        if not m:
            problems.append('%s: no `id:` in the front matter' % rel)
        elif m.group(1) != name[:-3]:
            problems.append('%s: front matter id %r differs from the file name' % (rel, m.group(1)))
        else:
            problems += probe_problems(m.group(1), front, rel, root)
    return problems


def check(root):
    tests_dir = os.path.join(root, 'tests')
    changes_dir = os.path.join(root, 'docs', 'content', 'changes')
    problems = []
    ids = comment_ids(tests_dir)
    for cid, places in sorted(ids.items()):
        where = ', '.join('%s:%d' % (os.path.relpath(p, root), n) for p, n in places)
        if not ID_FORM.match(cid):
            problems.append('version change id %r (%s) is not of the form <major>.<minor>-<slug>' % (cid, where))
        elif not os.path.isfile(os.path.join(changes_dir, cid + '.md')):
            problems.append('version change %s (%s) has no page docs/content/changes/%s.md' % (cid, where, cid))
    problems += page_problems(changes_dir, root)
    return ids, problems


def main(argv):
    root = argv[1] if len(argv) > 1 else '.'
    ids, problems = check(root)
    for p in problems:
        print('::error title=Version change docs::%s' % p)
    if problems:
        print('%d problem(s). Add the page (CONTRIBUTING.md, "Version changes site").' % len(problems))
        return 1
    print('%d version change id(s) in tests/, each has its page.' % len(ids))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv))
