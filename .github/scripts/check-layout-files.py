#!/usr/bin/env python3
"""Fail the build when two layouts of one app name the same layout file.

Why: the AL compiler writes layout files while it compiles, and it compiles objects of one app in parallel. Two layouts
that name one file make two threads write and read it at once, and the compile fails now and then: "error AL0444:
Malformed Word report layout at './reports/html-email-body/RXAfpKinds.docx'" (warning AL0835 "The LayoutFile ... is
already being used" is the other trace of it). Two apps never compile in one process, so apps may share a file.

Read: every LayoutFile, RDLCLayout, WordLayout and ExcelLayout property of every .al file under tests/<app>/. A path is
relative to the app folder; it is compared without case, "./" or the direction of its slashes. A file that does not
exist counts too: the compiler creates it. Each branch of an #if counts.

Usage: check-layout-files.py [repository]. Exit code 0: nothing flagged. 1: flagged files (GitHub error annotations).
"""
import posixpath
import re
import sys
from pathlib import Path

# A comment or a string is one token, so that "//" inside a path and a property inside a comment are not read as code.
TOKEN = re.compile(r"""//[^\n]*|/\*.*?\*/|"(?:[^"\n])*"|\b(?:LayoutFile|RDLCLayout|WordLayout|ExcelLayout)\s*=\s*'(?:[^'\n]|'')*'|'(?:[^'\n]|'')*'""",
                   re.I | re.S)


def layout_paths(text):
    """The (line, path) pairs of every layout property in `text`."""
    for m in TOKEN.finditer(text):
        token = m.group(0)
        if token[0] in '/"\'':
            continue
        value = token[token.index("'") + 1:-1].replace("''", "'")
        yield text.count('\n', 0, m.start()) + 1, value


def key(path):
    return posixpath.normpath(path.replace('\\', '/')).lower()


def apps(repo):
    return sorted(p.parent for p in (Path(repo) / 'tests').glob('*/app.json'))


def shared(repo):
    """[(app folder, path as first written, [(al file, line), ...]), ...] for each file that two layouts name."""
    found = []
    for app in apps(repo):
        uses = {}
        for al in sorted(app.rglob('*.al')):
            for line, path in layout_paths(al.read_text(encoding='utf-8-sig', errors='replace')):
                uses.setdefault(key(path), (path, []))[1].append((al.relative_to(repo).as_posix(), line))
        found += [(app.name, path, where) for _, (path, where) in sorted(uses.items()) if len(where) > 1]
    return found


def main():
    repo = sys.argv[1] if len(sys.argv) > 1 else '.'
    found = shared(repo)
    for app, path, where in found:
        others = ', '.join('%s:%d' % w for w in where[1:])
        print('::error file=%s,line=%d::%s: %d layouts of %s name this file (also %s): give each its own copy'
              % (where[0][0], where[0][1], path, len(where), app, others))
    print('%d apps checked, %d layout files named twice' % (len(apps(repo)), len(found)))
    return 1 if found else 0


if __name__ == '__main__':
    sys.exit(main())
