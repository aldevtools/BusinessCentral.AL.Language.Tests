#!/usr/bin/env python3
"""Self-test for run-artifacts.sh, the download of a run's artifacts that bc-leg.yml (merge step) and ci.yml (job
manifest) share. Also the merge step of
bc-leg.yml, run as it stands in the workflow. It runs the real script with a fake gh (the real jq applies the script's filter to a fake artifact
list) and a fake curl (answers per artifact id)."""
import re
import io
import json
import os
import shutil
import subprocess
import tempfile
import textwrap
import zipfile
import xml.etree.ElementTree as ET
from pathlib import Path

HERE = Path(__file__).resolve().parent
SCRIPT = HERE / 'run-artifacts.sh'
FAILED = []
CALLS = []  # the artifact id of every download try of the last run()


def check(name, cond, detail=''):
    print('%s %s%s' % ('ok  ' if cond else 'FAIL', name, '' if cond else ': %s' % (detail,)))
    if not cond:
        FAILED.append(name)


FAKE_GH = r'''#!/usr/bin/env python3
import json, os, subprocess, sys
a = sys.argv[1:]
fake = os.environ['FAKE_DIR']
if '-i' in a:  # the metadata of one artifact: gh api -i repos/o/r/actions/artifacts/<id>; headers first, like gh
    id_ = a[-1].rstrip('/').split('/')[-1]
    meta = dict(l.split() for l in open(os.path.join(fake, 'meta.txt')) if l.strip())
    code = meta.get(id_, '200')
    sys.stdout.write('HTTP/2.0 %s X\r\nContent-Type: application/json\r\n\r\n{}' % code)
    sys.exit(0 if code == '200' else 1)
jq = a[a.index('--jq') + 1]
data = open(os.path.join(fake, 'artifacts.json')).read()
sys.stdout.write(subprocess.run(['jq', '-r', jq], input=data, capture_output=True, text=True, check=True).stdout)
'''

FAKE_CURL = r'''#!/usr/bin/env python3
import os, shutil, sys
a = sys.argv[1:]
out, url = a[a.index('-o') + 1], a[-1]
assert '-L' in a and 'Authorization: Bearer tok' in a, a
id_ = url.rstrip('/').split('/')[-2]
fake = os.environ['FAKE_DIR']
answer = dict(l.split() for l in open(os.path.join(fake, 'answers.txt')) if l.strip())
seq = answer.get(id_, '200').split(',')  # one answer per try, the last one repeats
with open(os.path.join(fake, 'calls.txt'), 'a') as f:
    f.write(id_ + '\n')
n = open(os.path.join(fake, 'calls.txt')).read().split().count(id_)
code = seq[min(n, len(seq)) - 1]
if code == 'neterr':
    sys.stderr.write('curl: (6) Could not resolve host\n'); sys.exit(6)
if code == '200':
    shutil.copy(os.path.join(fake, id_ + '.zip'), out)
else:
    open(out, 'w').write('{"message": "x"}')
sys.stdout.write(code)
'''


def zipped(files):
    b = io.BytesIO()
    with zipfile.ZipFile(b, 'w') as z:
        for n, t in files.items():
            z.writestr(n, t)
    return b.getvalue()


def run(artifacts, answers, args, meta=None, extra=None, script=None):
    """artifacts: [(id, name, created_at, expired, {file: text} or bytes)]; answers: {id: '404' | '500' | 'neterr'}
    (the zip download); meta: {id: '404' | '500'} (the artifact's metadata; default 200, the artifact exists).
    extra: more environment. script: run this bash text instead, in a copy of the repo's scripts, as a job step would;
    the third value is then the merged files {name: [codeunit names]}."""
    w = Path(tempfile.mkdtemp())
    try:
        fake, bin_ = w / 'fake', w / 'bin'
        fake.mkdir(); bin_.mkdir()
        for n, t in (('gh', FAKE_GH), ('curl', FAKE_CURL)):
            (bin_ / n).write_text(t); (bin_ / n).chmod(0o755)
        lst = []
        for id_, name, at, expired, content in artifacts:
            lst.append({'id': id_, 'name': name, 'created_at': at, 'expired': expired})
            (fake / ('%d.zip' % id_)).write_bytes(content if isinstance(content, bytes) else zipped(content))
        (fake / 'artifacts.json').write_text(json.dumps({'total_count': len(lst), 'artifacts': lst}))
        (fake / 'answers.txt').write_text(''.join('%s %s\n' % kv for kv in answers.items()))
        (fake / 'meta.txt').write_text(''.join('%s %s\n' % kv for kv in (meta or {}).items()))
        env = {'PATH': '%s:%s' % (bin_, os.environ['PATH']), 'FAKE_DIR': str(fake), 'GH_TOKEN': 'tok',
               'GITHUB_REPOSITORY': 'o/r', 'GITHUB_RUN_ID': '7', 'GITHUB_API_URL': 'https://api.example',
               'RUN_ARTIFACTS_WAITS': '0 0 0 0'}
        env.update(extra or {})
        if script:
            shutil.copytree(HERE, w / 'repo' / '.github' / 'scripts')
            env.update(GITHUB_STEP_SUMMARY=str(w / 'summary'), GITHUB_OUTPUT=str(w / 'output'))
            p = subprocess.run(['bash', '-c', script], cwd=w / 'repo', env=env, capture_output=True, text=True)
            merged = {f.name: [s.get('name') for s in ET.parse(f).getroot().findall('testsuite')]
                      for f in (w / 'repo' / 'merged').glob('*.xml')}
            return p.returncode, p.stdout.split(), merged, p.stderr
        p = subprocess.run(['bash', str(SCRIPT), args[0], str(w / 'out')] + args[1:],
                           env=env, capture_output=True, text=True)
        tree = {}
        if (w / 'out').is_dir():
            for d in sorted((w / 'out').iterdir()):
                tree[d.name] = sorted(f.name for f in d.iterdir())
        calls = fake / 'calls.txt'
        CALLS[:] = calls.read_text().split() if calls.is_file() else []
        return p.returncode, p.stdout.split(), tree, p.stderr
    finally:
        shutil.rmtree(w)


N = 'junit-test-results-28.5'
OWN, OTHER = 'junit-al-language-onprem.xml', 'junit-al-language-onprem-dotnet.xml'
ARTS = [
    (101, N, '2026-11-18T04:40:00Z', False, {OWN: '<testsuites/>'}),
    (102, N, '2026-11-18T04:40:30Z', False, {OTHER: '<testsuites/>'}),
    (103, 'junit-test-results-29.0', '2026-11-18T04:39:00Z', False, {OWN: '<testsuites/>'}),
    (104, N, '2026-11-18T04:39:30Z', True, {OWN: '<testsuites/>'}),
    (105, N, '2026-11-18T04:41:00Z', False, {OWN: '<testsuites/>'}),
]


def merge_step():
    """The `run` block of bc-leg.yml's step `merge` (job `test`)."""
    text = (HERE.parent / 'workflows' / 'bc-leg.yml').read_text()
    block = text.split('      - id: merge\n', 1)[1].split('        run: |\n', 1)[1]
    # The block ends at the first line that is indented less than its own lines.
    return textwrap.dedent(re.split(r'\n {0,9}(?=\S)', block, maxsplit=1)[0])


def suite(codeunit):
    return '<testsuites><testsuite name="%s" tests="1"/></testsuites>' % codeunit


def merge_checks():
    """A slim run that did not count leaves its artifact in the run (a fork's token cannot delete it)."""
    slim = (201, N, '2026-11-18T05:00:00Z', False, {OWN: suite('50001 slim')})
    full = (202, N, '2026-11-18T06:00:00Z', False, {OWN: suite('50002 full')})

    def merged(arts, ok, ids, ids_result):
        env = {'NAME': N, 'TEST_APP_DIRS': 'tests/al-language-onprem', 'SHARDS': '[{"n":"1 of 1"}]',
               'BC_ARTIFACT_URL': 'https://bcartifacts.example/sandbox/28.5.1.2/w1', 'SLIM_OK': ok, 'SLIM_IDS': ids,
               'SLIM_IDS_RESULT': ids_result, 'GITHUB_RUN_ATTEMPT': '1', 'GITHUB_SHA': 'abc'}
        code, _, files, err = run(arts, {}, [N], extra=env, script=merge_step())
        return code, files, err

    code, files, err = merged([slim], 'false', '201', 'success')
    check('merge: slim result, full run died before its tests: nothing merged', code == 0 and files == {},
          (code, files, err))
    code, files, err = merged([slim, full], 'false', '201', 'success')
    check('merge: slim did not count: only the full run is merged', code == 0 and files == {OWN: ['50002 full']},
          (code, files, err))
    code, files, err = merged([slim], 'true', '', 'skipped')
    check('merge: slim counted: its result is merged', code == 0 and files == {OWN: ['50001 slim']}, (code, files, err))
    code, files, err = merged([slim], 'false', '', 'failure')
    check('merge: the slim artifacts could not be listed: nothing merged', code == 0 and files == {}, (code, files, err))
    code, files, err = merged([full], '', '', 'skipped')
    check('merge: no slim planned: the full run is merged', code == 0 and files == {OWN: ['50002 full']},
          (code, files, err))


def main():
    merge_checks()
    code, out, tree, err = run(ARTS, {}, [N, OWN])
    check('member: only this name, not expired, only artifacts holding the file, oldest first',
          code == 0 and out == ['2026-11-18T04:40:00Z-101', '2026-11-18T04:41:00Z-105'], (code, out, err))
    check('member: only the member is unzipped, the zip is removed',
          tree == {'2026-11-18T04:40:00Z-101': [OWN], '2026-11-18T04:41:00Z-105': [OWN]}, tree)

    code, out, tree, err = run(ARTS, {}, [N])
    check('no member: every artifact of the name, whole',
          code == 0 and out == ['2026-11-18T04:40:00Z-101', '2026-11-18T04:40:30Z-102', '2026-11-18T04:41:00Z-105']
          and tree['2026-11-18T04:40:30Z-102'] == [OTHER], (code, out, tree, err))

    code, out, tree, err = run(ARTS, {'102': '404'}, [N, OWN], {'102': '404'})
    check('race: zip 404 and the artifact itself gone (metadata 404): skipped, success',
          code == 0 and out == ['2026-11-18T04:40:00Z-101', '2026-11-18T04:41:00Z-105'] and '102' not in ''.join(tree)
          and 'HTTP 404' in err, (code, out, err))
    code, out, tree, err = run(ARTS, {'102': '404'}, [N, OWN], {'102': '200'})
    check('zip 404 but the artifact still exists (metadata 200): the script fails',
          code != 0 and 'exists' in err, (code, out, err))
    code, out, tree, err = run(ARTS, {'102': '404'}, [N, OWN], {'102': '500'})
    check('zip 404 and the metadata answers 500: the script fails', code != 0, (code, out, err))

    for answer in ('500', '403', '410', 'neterr'):
        code, out, _, err = run(ARTS, {'102': answer}, [N, OWN])
        check('download %s: the script fails' % answer, code != 0, (code, out, err))

    for seq, meta in (('500,500,200', None), ('neterr,neterr,200', None), ('503,502,200', None), ('404,404,200', {'101': '200'})):
        code, out, tree, err = run(ARTS, {'101': seq}, [N, OWN], meta)
        check('download %s: tried again until it answers' % seq,
              code == 0 and out[:1] == ['2026-11-18T04:40:00Z-101'] and tree.get('2026-11-18T04:40:00Z-101') == [OWN]
              and CALLS.count('101') == 3, (code, out, err, CALLS))
    for answer in ('500', 'neterr', '404'):
        code, out, _, err = run(ARTS, {'101': answer}, [N, OWN])
        check('download %s every time: five tries, then the script fails' % answer,
              code != 0 and CALLS.count('101') == 5, (code, out, err, CALLS))
    run(ARTS, {'102': '404'}, [N, OWN], {'102': '404'})
    check('gone artifact: one try', CALLS.count('102') == 1, CALLS)
    run(ARTS, {'102': '403'}, [N, OWN])
    check('download 403: one try', CALLS.count('102') == 1, CALLS)

    bad = list(ARTS) + [(106, N, '2026-11-18T04:42:00Z', False, b'not a zip')]
    code, out, _, err = run(bad, {}, [N, OWN])
    check('a broken zip fails, also with a member', code != 0, (code, out, err))

    code, out, tree, err = run([a for a in ARTS if a[0] in (102, 103)], {}, [N, OWN])
    check('no artifact holds the member: success, nothing printed', code == 0 and out == [] and tree == {},
          (code, out, tree, err))

    if FAILED:
        raise SystemExit('%d check(s) failed: %s' % (len(FAILED), FAILED))
    print('self-test OK')


main()
