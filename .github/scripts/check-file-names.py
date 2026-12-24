#!/usr/bin/env python3
"""Fail the build when a tracked path cannot be checked out on Windows.

Why: the Windows nightly (nightly-windows.yml) and every contributor on Windows check this repository out. One path that
Windows refuses stops the whole checkout: "error: invalid path 'tests/al-language/session/res/ih-eos/nul.txt'" (the
nightly of 2026-12-23, all jobs).

Flagged, for each part of a path: a device name (CON, PRN, AUX, NUL, COM0-COM9, LPT0-LPT9), with or without an extension,
in any case; a character Windows does not allow (< > : " | ? * \\ and control characters); a trailing blank or dot. Flagged
too: two paths that differ in case only.

Usage: check-file-names.py [repository]. Exit code 0: nothing flagged. 1: flagged paths (GitHub error annotations).
"""
import re
import subprocess
import sys

DEVICE = re.compile(r'(con|prn|aux|nul|com[0-9]|lpt[0-9])(\..*)?', re.I)
NOT_ALLOWED = re.compile(r'[<>:"|?*\\\x00-\x1f]')


def reason(path):
    """Why Windows refuses `path`, or None."""
    for part in path.split('/'):
        if DEVICE.fullmatch(part):
            return '"%s" is a device name on Windows' % part
        if NOT_ALLOWED.search(part):
            return '"%s" holds a character that Windows does not allow' % part
        if part.endswith((' ', '.')):
            return '"%s" ends with a blank or a dot' % part
    return None


def problems(paths):
    """The (path, reason) pairs of `paths` that Windows cannot check out."""
    found, by_lower = [], {}
    for p in paths:
        why = reason(p)
        if why:
            found.append((p, why))
        other = by_lower.setdefault(p.lower(), p)
        if other != p:
            found.append((p, 'differs from %s in case only' % other))
    return found


def main():
    repo = sys.argv[1] if len(sys.argv) > 1 else '.'
    listed = subprocess.run(['git', '-C', repo, 'ls-files', '-z'], check=True, capture_output=True).stdout
    paths = [p for p in listed.decode('utf-8', 'surrogateescape').split('\0') if p]
    found = problems(paths)
    for path, why in found:
        print('::error file=%s::%s: rename the file' % (path, why))
    print('%d paths checked, %d that Windows cannot check out' % (len(paths), len(found)))
    return 1 if found else 0


if __name__ == '__main__':
    sys.exit(main())
