#!/usr/bin/env python3
"""Self-test for ms-object-names.py: it reads only the Microsoft apps of the corpus out of a platform artifact zip by HTTP
range requests (a local server stands in for the artifact storage), and select-tests.py reads what it writes."""
import http.server
import importlib.util
import io
import json
import os
import re
import tempfile
import threading
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent


def load(name, file):
    spec = importlib.util.spec_from_file_location(name, HERE / file)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def package(tables, codeunits=(), nested=()):
    buf = io.BytesIO()
    ns = {'Namespaces': [{'Codeunits': [{'Id': 1, 'Name': n} for n in nested]}]} if nested else {}
    ref = dict(ns, Tables=[{'Id': 1, 'Name': n} for n in tables], Codeunits=[{'Id': 2, 'Name': n} for n in codeunits])
    with zipfile.ZipFile(buf, 'w') as z:
        z.writestr('SymbolReference.json', json.dumps(ref))
    return b'NAVX' + b' ' * 36 + buf.getvalue()


def ready_to_run(inner):
    """A ready-to-run package (Base Application, System Application, Business Foundation): the symbols are in a nested .app."""
    buf = io.BytesIO()
    with zipfile.ZipFile(buf, 'w') as z:
        z.writestr('readytorunappmanifest.json', json.dumps({'EmbeddedAppFileName': 'abc_1.0.app'}))
        z.writestr('abc_1.0.app', inner[inner.find(b'PK\x03\x04'):])
        z.writestr('publishedartifacts/x.dll', b'MZ')
    return b'NAVX' + b' ' * 36 + buf.getvalue()


def artifact(entries):
    buf = io.BytesIO()
    with zipfile.ZipFile(buf, 'w', zipfile.ZIP_DEFLATED) as z:
        for name, data in entries.items():
            z.writestr(name, data)
    return buf.getvalue()


class Storage(http.server.BaseHTTPRequestHandler):
    """Serves self.server.files {path: bytes} with HEAD and Range, and records each request."""
    def log_message(self, *a):
        pass

    def do_HEAD(self):
        self.answer(False)

    def do_GET(self):
        self.answer(True)

    def answer(self, body):
        self.server.requests.append((self.command, self.path, self.headers.get('Range')))
        data = self.server.files.get(self.path)
        if data is None:
            self.send_error(404)
            return
        start, end, code = 0, len(data) - 1, 200
        m = re.fullmatch(r'bytes=(\d*)-(\d*)', self.headers.get('Range') or '')
        if m:
            code = 206
            if m.group(1) == '':
                start = max(0, len(data) - int(m.group(2)))
            else:
                start = int(m.group(1))
                end = min(end, int(m.group(2))) if m.group(2) else end
        self.send_response(code)
        self.send_header('Content-Length', str(end - start + 1))
        if code == 206:
            self.send_header('Content-Range', 'bytes %d-%d/%d' % (start, end, len(data)))
        self.end_headers()
        if body:
            self.wfile.write(data[start:end + 1])


def serve(files):
    srv = http.server.ThreadingHTTPServer(('127.0.0.1', 0), Storage)
    srv.files, srv.requests = files, []
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    return srv


FAILED = []


def check(name, cond, detail=''):
    print('%s %s%s' % ('ok  ' if cond else 'FAIL', name, '' if cond else ': %s' % detail))
    if not cond:
        FAILED.append(name)


def _rejects(st, text):
    """[True] when listed_names raises on text."""
    try:
        st.listed_names(text)
    except ValueError:
        return [True]
    return [False]


def main():
    st, gen = load('select_tests', 'select-tests.py'), load('ms_object_names', 'ms-object-names.py')
    big = b'x' * 3_000_000  # an app the corpus does not use: must never be downloaded
    def rest(entries):
        """The other Microsoft apps of MS_APPS, empty, so that only the ones a case names carry names."""
        have = ' '.join(entries)
        return dict(entries, **{'Applications/%s/Microsoft_%s.app' % (a, a): package([]) for a in gen.MS_APPS
                                if 'Microsoft_%s.app' % a not in have and not (a == 'System' and 'System.app' in have)})
    platform = artifact(rest({
        'Applications/BaseApp/Source/Microsoft_Base Application.app': ready_to_run(package(['Customer', 'Old Table'], ['Base Codeunit'])),
        'Applications/System Application/Source/Microsoft_System Application.app': package([], ['Sys Codeunit'], nested=['Nested One']),
        'ModernDev/PFiles/Microsoft Dynamics NAV/280/AL Development Environment/System.app': package(['Platform Table']),
        'Applications/BaseApp/Test/Microsoft_Tests-Foo.app': big,
        'ServiceTier/Big.dll': big,
    }))
    platform29 = artifact(rest({
        'Applications/BaseApp/Source/Microsoft_Base Application.app': package(['Customer', 'New Table']),
        'ModernDev/PFiles/Microsoft Dynamics NAV/290/AL Development Environment/System.app': package(['Platform Table']),
    }))
    srv = serve({'/sandbox/28.5.1.2/platform': platform, '/sandbox/29.0.3.4/platform': platform29})
    base = 'http://127.0.0.1:%d' % srv.server_port
    matrix = {'include': [{'bc_version': '28.5', 'bc_build': '28.5.1.2', 'bc_artifact_url': base + '/sandbox/28.5.1.2/w1'},
                          {'bc_version': '29.0', 'bc_build': '29.0.3.4', 'bc_artifact_url': base + '/sandbox/29.0.3.4/w1'}]}
    with tempfile.TemporaryDirectory() as d:
        out = os.path.join(d, 'names.txt')
        check('fetch runs', gen.main(['fetch', '--matrix', json.dumps(matrix), '--out', out]) == 0)
        names = st.listed_names(Path(out).read_text())
        check('the file is the union of the versions, lower case, nested namespaces included', names == {
            ('table', 'customer'), ('table', 'old table'), ('table', 'new table'), ('table', 'platform table'),
            ('codeunit', 'base codeunit'), ('codeunit', 'sys codeunit'), ('codeunit', 'nested one')}, sorted(names))
        fetched = sum(int(re.search(r'-(\d+)$', r or '0-0').group(1)) - int(re.search(r'=(\d+)', r or '=0').group(1)) + 1
                      for _, _, r in srv.requests if r and not r.startswith('bytes=-'))
        check('only ranges are requested, never a whole zip, and the unused apps are not read', all(
            r for c, _, r in srv.requests if c == 'GET') and fetched < len(big), (fetched, srv.requests[:5]))
        text = Path(out).read_text()
        check('the file names the builds it was made from', '28.5.1.2' in text and '29.0.3.4' in text, text[:300])
        check('the file carries the count of its names, and the reader rejects a file cut short', '# count: 7\n' in text
              and all(_rejects(st, text[:text.rindex('\n', 0, len(text) - 1) + 1])), text[-200:])
        check('no temporary file is left beside the file', sorted(os.listdir(d)) == ['names.txt'], os.listdir(d))
        check('a file that cannot be written gives exit 1', gen.main(['fetch', '--matrix', json.dumps(matrix), '--out',
              os.path.join(d, 'no-such-folder', 'n.txt')]) == 1)

        for name, files, mx in (('a platform zip that is not there', {}, matrix),
                                ('a platform zip without the Microsoft apps', {'/sandbox/28.5.1.2/platform': artifact({'a.txt': b'x'})},
                                 {'include': matrix['include'][:1]}),
                                ('an app that is no package', {'/sandbox/28.5.1.2/platform': artifact({
                                    'Applications/BaseApp/Source/Microsoft_Base Application.app': b'junk'})},
                                 {'include': matrix['include'][:1]})):
            bad = serve(files)
            mx = json.loads(json.dumps(mx).replace(base, 'http://127.0.0.1:%d' % bad.server_port))
            failed_out = os.path.join(d, 'none.txt')
            try:
                code = gen.main(['fetch', '--matrix', json.dumps(mx), '--out', failed_out, '--attempts', '1'])
            except SystemExit as e:
                code = e.code or 1
            check('fetch fails and writes no file: %s' % name, code != 0 and not os.path.exists(failed_out), code)
    # the apps it reads are the Microsoft apps the corpus depends on
    deps = set()
    for f in (HERE.parent.parent / 'tests').glob('*/app.json'):
        for dep in json.loads(f.read_text(encoding='utf-8-sig')).get('dependencies', []):
            if dep.get('publisher') == 'Microsoft':
                deps.add(dep['name'])
    check('every Microsoft dependency of a corpus app is read', deps <= set(gen.MS_APPS), sorted(deps - set(gen.MS_APPS)))
    if FAILED:
        print('%d failed: %s' % (len(FAILED), ', '.join(FAILED)))
        return 1
    print('all passed')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
