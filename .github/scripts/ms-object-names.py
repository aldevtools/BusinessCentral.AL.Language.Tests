#!/usr/bin/env python3
"""Write the names of the Microsoft objects that the corpus apps can see, for select-tests.py in the prepare job.

    ms-object-names.py fetch --matrix JSON --out FILE [--attempts N]

Why: select-tests.py must know whether a Microsoft table, codeunit, page, report, query or XmlPort has the same name as a
corpus object that an [EventSubscriber] names, because the scan cannot tell the two apart. The prepare job has no symbol
packages (the BC legs stage them from the BC artifact: bc-linux scripts/download-artifacts.sh and stage-symbols.py).
This script reads the same artifact: for each entry of the prepare matrix (it carries bc_artifact_url, the artifact of
the build every leg uses), the platform zip beside it (<base>/<type>/<build>/platform). It does not download the zip
(about 1 GB). It reads the zip's directory and the few Microsoft apps of MS_APPS by HTTP range requests, about 150 MB per build.
Only the names go into FILE, one "kind<TAB>name" per line, lower case, sorted, after a "# count: N" line that the reader checks.
FILE is written to a temporary name and renamed. ci.yml caches FILE by the builds and the scripts that shape it.

Any failure (a request, a missing app, a package that cannot be read) exits 1 and writes no file, so the selection falls
back to a full run.
"""
import argparse
import importlib.util
import io
import json
import os
import re
import sys
import time
import urllib.request
import zipfile

HERE = os.path.dirname(os.path.abspath(__file__))
_spec = importlib.util.spec_from_file_location('select_tests', os.path.join(HERE, 'select-tests.py'))
st = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(st)

# The Microsoft apps of the corpus (every Microsoft dependency of a tests/*/app.json, test-ms-object-names.py checks it,
# and the apps they need: Application and Business Foundation come with Base Application, System is the platform).
MS_APPS = ('Application', 'Base Application', 'Business Foundation', 'System', 'System Application',
           'System Application Test Library', 'Test Runner', 'Permissions Mock')
APP_FILE = re.compile(r'(?:.*/)?(?:Microsoft_)?(%s)(?:_[\d.]+)?\.app' % '|'.join(re.escape(a) for a in MS_APPS))
BLOCK = 8 << 20


class RangeFile(io.RawIOBase):
    """A read-only seekable file over an HTTP URL, by Range requests."""

    def __init__(self, url, attempts=3, timeout=120):
        self.url, self.attempts, self.timeout, self.pos = url, attempts, timeout, 0
        head = self.request('bytes=0-0')
        self.size = int(head[1].rsplit('/', 1)[1])

    def request(self, rng):
        last = None
        for n in range(self.attempts):
            try:
                req = urllib.request.Request(self.url, headers={'Range': rng})
                with urllib.request.urlopen(req, timeout=self.timeout) as r:
                    if r.status != 206:
                        raise RuntimeError('%s answered %s to a range request' % (self.url, r.status))
                    return r.read(), r.headers['Content-Range']
            except Exception as e:  # noqa: BLE001 - retried, then raised
                last = e
                time.sleep(2 * n)
        raise RuntimeError('%s %s: %s' % (self.url, rng, last))

    def readable(self):
        return True

    def seekable(self):
        return True

    def tell(self):
        return self.pos

    def seek(self, off, whence=0):
        self.pos = (off, self.pos + off, self.size + off)[whence]
        return self.pos

    def readinto(self, b):
        n = min(len(b), self.size - self.pos)
        if n <= 0:
            return 0
        data, _ = self.request('bytes=%d-%d' % (self.pos, self.pos + n - 1))
        b[:len(data)] = data
        self.pos += len(data)
        return len(data)


def platform_url(artifact_url):
    """<base>/<type>/<build>/<country> -> <base>/<type>/<build>/platform (bc-linux download-artifacts.sh does the same)."""
    base, _, country = artifact_url.rstrip('/').rpartition('/')
    if not base or not country:
        raise ValueError('not an artifact URL: %r' % artifact_url)
    return base + '/platform'


def names_of_platform(url, attempts=3):
    """({MS_APPS name: [zip path]}, {(kind, name)}) read from the platform zip at url."""
    z = zipfile.ZipFile(io.BufferedReader(RangeFile(url, attempts), BLOCK))
    found = {}
    for info in z.infolist():
        m = APP_FILE.fullmatch(info.filename)
        if m:
            found.setdefault(m.group(1), []).append(info)
    missing = [a for a in MS_APPS if a not in found]
    if missing:
        raise RuntimeError('%s has no app named %s' % (url, ', '.join(missing)))
    names = set()
    for infos in found.values():
        for info in infos:
            names |= st.package_names(z.read(info))
    return found, names


def fetch(matrix, attempts=3):
    names, builds = set(), []
    for e in matrix['include']:
        _, got = names_of_platform(platform_url(e['bc_artifact_url']), attempts)
        names |= got
        builds.append(e.get('bc_build') or e['bc_artifact_url'])
    head = ['# Names of the Microsoft objects in the platform artifacts of: %s' % ', '.join(builds),
            '# Made by .github/scripts/ms-object-names.py; read by select-tests.py (--ms-names). Names only.',
            '# count: %d' % len(names)]
    text = '\n'.join(head + ['%s\t%s' % k for k in sorted(names)]) + '\n'
    st.listed_names(text)  # what is written can be read back
    return text


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    sub = ap.add_subparsers(dest='cmd', required=True)
    f = sub.add_parser('fetch')
    f.add_argument('--matrix', required=True, help='the prepare matrix: {"include": [{"bc_build", "bc_artifact_url"}]}')
    f.add_argument('--out', required=True)
    f.add_argument('--attempts', type=int, default=3)
    a = ap.parse_args(argv)
    try:
        text = fetch(json.loads(a.matrix), a.attempts)
    except Exception as e:  # noqa: BLE001 - no file: the selection runs everything
        print('ms-object-names.py: %s: %s' % (type(e).__name__, e), file=sys.stderr)
        return 1
    tmp = a.out + '.tmp'  # written whole, then renamed: a write that fails leaves no file at the final name
    try:
        with open(tmp, 'w', newline='\n') as out:
            out.write(text)
        os.replace(tmp, a.out)
    except OSError as e:
        print('ms-object-names.py: %s' % e, file=sys.stderr)
        if os.path.exists(tmp):
            os.remove(tmp)
        return 1
    print('%d names -> %s' % (len(st.listed_names(text)), a.out))
    return 0


if __name__ == '__main__':
    sys.exit(main())
