#!/usr/bin/env python3
"""Self-test for run-artifacts.sh, the download of a run's artifacts that bc-leg.yml (merge step) and ci.yml (job
manifest) share. Also the merge step of
bc-leg.yml, run as it stands in the workflow. It runs the real script with a fake curl (answers the listing, the
metadata and the download) and a fake sleep (records, never sleeps)."""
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
URLS = []  # every URL the last run() asked curl for
SLEEPS = []  # the seconds of every sleep of the last run()


def check(name, cond, detail=''):
    print('%s %s%s' % ('ok  ' if cond else 'FAIL', name, '' if cond else ': %s' % (detail,)))
    if not cond:
        FAILED.append(name)


FAKE_GH = r'''#!/bin/sh
echo "run-artifacts.sh calls the API with curl, not gh: $*" >&2
exit 1
'''

FAKE_CURL = r'''#!/usr/bin/env python3
import json, os, shutil, sys, time, urllib.parse
a = sys.argv[1:]
out, url = a[a.index('-o') + 1], a[-1]
heads = a[a.index('-D') + 1] if '-D' in a else None
assert '-L' in a and 'Authorization: Bearer tok' in a, a
fake = os.environ['FAKE_DIR']
with open(os.path.join(fake, 'urls.txt'), 'a') as f:
    f.write(url + '\n')
u = urllib.parse.urlsplit(url)
query = dict(urllib.parse.parse_qsl(u.query))
last = u.path.split('/')[-1]
if last == 'zip':
    key = u.path.split('/')[-2]
elif last == 'artifacts':
    key = 'list'
else:
    key = 'meta:' + last
answer = dict(l.split() for l in open(os.path.join(fake, 'answers.txt')) if l.strip())
seq = answer.get(key, '200').split(',')  # one answer per try, the last one repeats
with open(os.path.join(fake, 'keys.txt'), 'a') as f:
    f.write(key + '\n')
n = open(os.path.join(fake, 'keys.txt')).read().split().count(key)
kind = seq[min(n, len(seq)) - 1]
if key.isdigit():
    with open(os.path.join(fake, 'calls.txt'), 'a') as f:
        f.write(key + '\n')
if kind == 'neterr':
    sys.stderr.write('curl: (6) Could not resolve host\n'); sys.exit(6)
now = int(time.time())
# kind: (status, extra headers, message)
LIMITS = {
    'primary': (403, {'x-ratelimit-remaining': '0', 'x-ratelimit-reset': str(now + 120)}, 'x'),
    'far': (403, {'x-ratelimit-remaining': '0', 'x-ratelimit-reset': str(now + 3000)}, 'x'),
    'past': (403, {'x-ratelimit-remaining': '0', 'x-ratelimit-reset': str(now - 100)}, 'x'),
    'text': (403, {}, 'API rate limit exceeded for installation.'),
    '429': (429, {}, 'Too Many Requests'),
    'secondary': (403, {'retry-after': '7', 'x-ratelimit-remaining': '4000'}, 'You have exceeded a secondary rate limit.'),
    'forbidden': (403, {'x-ratelimit-remaining': '4000', 'x-ratelimit-reset': str(now + 120)},
                  'Resource not accessible by integration'),
}
code, extra, message = LIMITS.get(kind) or (int(kind), {}, 'x')
link = None
if code != 200:
    body = json.dumps({'message': message}).encode()
elif key == 'list':
    data = json.load(open(os.path.join(fake, 'artifacts.json')))['artifacts']
    if 'name' in query:
        data = [x for x in data if x['name'] == query['name']]
    size = int(os.environ.get('FAKE_PAGE') or query.get('per_page', 30))
    page = int(query.get('page', 1))
    if page * size < len(data):
        q = dict(query, page=page + 1)
        link = '<%s://%s%s?%s>; rel="next"' % (u.scheme, u.netloc, u.path, urllib.parse.urlencode(q))
    body = json.dumps({'total_count': len(data), 'artifacts': data[(page - 1) * size:page * size]}).encode()
elif key.startswith('meta:'):
    body = b'{}'
else:
    body = open(os.path.join(fake, key + '.zip'), 'rb').read()
if heads:
    with open(heads, 'w', newline='') as f:
        # -L writes one header block per response; a redirect's block must not count.
        f.write('HTTP/2 302 \r\nx-ratelimit-remaining: 0\r\n\r\n')
        f.write('HTTP/2 %d \r\n' % code)
        for k, v in extra.items():
            f.write('%s: %s\r\n' % (k, v))
        if link:
            f.write('link: %s\r\n' % link)
        f.write('\r\n')
open(out, 'wb').write(body)
sys.stdout.write(str(code))
'''

FAKE_SLEEP = r'''#!/bin/sh
echo "$1" >> "$FAKE_DIR/sleeps.txt"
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
        for n, t in (('gh', FAKE_GH), ('curl', FAKE_CURL), ('sleep', FAKE_SLEEP)):
            (bin_ / n).write_text(t); (bin_ / n).chmod(0o755)
        lst = []
        for id_, name, at, expired, content in artifacts:
            lst.append({'id': id_, 'name': name, 'created_at': at, 'expired': expired})
            (fake / ('%d.zip' % id_)).write_bytes(content if isinstance(content, bytes) else zipped(content))
        (fake / 'artifacts.json').write_text(json.dumps({'total_count': len(lst), 'artifacts': lst}))
        answers = dict({'meta:%s' % k: v for k, v in (meta or {}).items()}, **{str(k): v for k, v in answers.items()})
        (fake / 'answers.txt').write_text(''.join('%s %s\n' % kv for kv in answers.items()))
        (fake / 'meta.txt').write_text(''.join('%s %s\n' % kv for kv in (meta or {}).items()))
        env = {'PATH': '%s:%s' % (bin_, os.environ['PATH']), 'FAKE_DIR': str(fake), 'GH_TOKEN': 'tok',
               'GITHUB_REPOSITORY': 'o/r', 'GITHUB_RUN_ID': '7', 'GITHUB_API_URL': 'https://api.example',
               'RUN_ARTIFACTS_WAITS': '0 0 0 0'}
        env.update(extra or {})
        def record():
            for into, fname in ((CALLS, 'calls.txt'), (URLS, 'urls.txt'), (SLEEPS, 'sleeps.txt')):
                f = fake / fname
                into[:] = f.read_text().split() if f.is_file() else []
        if script:
            shutil.copytree(HERE, w / 'repo' / '.github' / 'scripts')
            env.update(GITHUB_STEP_SUMMARY=str(w / 'summary'), GITHUB_OUTPUT=str(w / 'output'))
            p = subprocess.run(['bash', '-c', script], cwd=w / 'repo', env=env, capture_output=True, text=True)
            merged = {f.name: [s.get('name') for s in ET.parse(f).getroot().findall('testsuite')]
                      for f in (w / 'repo' / 'merged').glob('*.xml')}
            record()
            return p.returncode, p.stdout.split(), merged, p.stderr
        p = subprocess.run(['bash', str(SCRIPT), args[0], str(w / 'out')] + args[1:],
                           env=env, capture_output=True, text=True)
        tree = {}
        if (w / 'out').is_dir():
            for d in sorted((w / 'out').iterdir()):
                tree[d.name] = sorted(f.name for f in d.iterdir())
        record()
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


def merge_names(version, leg):
    """NAME and EARLIER_NAME of bc-leg.yml's step `merge`, for one leg."""
    step = (HERE.parent / 'workflows' / 'bc-leg.yml').read_text().split('      - id: merge\n', 1)[1].split('        run: |\n', 1)[0]
    return {k: v.replace('${{ inputs.bc_version }}', version).replace('${{ inputs.leg }}', leg)
            for k, v in re.findall(r'^          (NAME|EARLIER_NAME): (.*)$', step, re.M)}


def merge_checks():
    """A slim run that did not count leaves its artifact in the run (a fork's token cannot delete it)."""
    # A shard uploads under the name of its leg; the merged file of a leg has the name every leg of the version shares.
    mine = 'junit-test-results-28.5-test-onprem-28.5'
    other = 'junit-test-results-28.5-test-onprem-dotnet-28.5'
    slim = (201, mine, '2026-11-18T05:00:00Z', False, {OWN: suite('50001 slim')})
    full = (202, mine, '2026-11-18T06:00:00Z', False, {OWN: suite('50002 full')})
    theirs = (203, other, '2026-11-18T05:30:00Z', False, {OTHER: suite('60001')})
    their_merged = (204, N, '2026-11-18T05:40:00Z', False, {OTHER: suite('60001')})
    earlier = (205, N, '2026-11-18T05:50:00Z', False, {OWN: suite('50001 attempt 1')})

    def merged(arts, ok, ids, ids_result, attempt='1', red=''):
        env = {**merge_names('28.5', 'test-onprem'), 'TEST_APP_DIRS': 'tests/al-language-onprem', 'SHARDS': '[{"n":"1 of 1"}]',
               'BC_ARTIFACT_URL': 'https://bcartifacts.example/sandbox/28.5.1.2/w1', 'SLIM_OK': ok, 'SLIM_RED': red, 'SLIM_IDS': ids,
               'SLIM_IDS_RESULT': ids_result, 'GITHUB_RUN_ATTEMPT': attempt, 'GITHUB_SHA': 'abc'}
        code, _, files, err = run(arts, {}, [N], extra=env, script=merge_step())
        return code, files, err

    code, files, err = merged([slim], 'false', '', 'skipped', red='true')
    check('merge: a red slim run is the result of the leg', code == 0 and files == {OWN: ['50001 slim']},
          (code, files, err))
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
    code, files, err = merged([full, theirs, their_merged], '', '', 'skipped')
    check('merge, first attempt: downloads only the files of its own leg', code == 0 and CALLS == ['202']
          and files == {OWN: ['50002 full']} and len(listed()) == 1, (code, files, CALLS, listed(), err))
    code, files, err = merged([earlier, their_merged], '', '', 'skipped', attempt='2')
    check('merge, second attempt: the merged file of attempt 1 is there',
          code == 0 and files == {OWN: ['50001 attempt 1']}, (code, files, err))
    code, files, err = merged([full, earlier], '', '', 'skipped', attempt='2')
    check('merge, second attempt: the earlier merged file and the re-run shard are merged',
          code == 0 and files == {OWN: ['50001 attempt 1', '50002 full']} and len(listed()) == 2,
          (code, files, listed(), err))


LIST = 'https://api.example/repos/o/r/actions/runs/7/artifacts?name=%s&per_page=100'
FIRST = ['2026-11-18T04:40:00Z-101', '2026-11-18T04:41:00Z-105']


def listed():
    return [u for u in URLS if '/runs/7/artifacts?' in u]


def listing_checks():
    code, out, _, err = run(ARTS, {}, [N, OWN])
    check('listing: asks the API by name, one call', code == 0 and listed() == [LIST % N], (code, listed(), err))
    code, out, _, err = run(ARTS, {}, [N, OWN], extra={'FAKE_PAGE': '2'})
    check('listing: reads the next page too', code == 0 and out == FIRST and len(listed()) == 2
          and 'page=2' in listed()[1], (code, out, listed(), err))
    code, out, _, err = run(ARTS, {}, ['a b&c=d#e+f'])
    check('listing: a name is encoded for the query',
          code == 0 and listed() == [LIST % 'a%20b%26c%3Dd%23e%2Bf'], (code, listed(), err))
    code, out, _, err = run(ARTS, {'list': '500'}, [N, OWN])
    check('listing 500: the script fails', code != 0 and len(listed()) == 1, (code, listed(), err))


def rate_limit_checks():
    # kind of answer: the range of the seconds waited (retry-after or reset, plus up to 60)
    waits = {'primary': (110, 180), 'text': (60, 120), '429': (60, 120), 'secondary': (7, 67), 'past': (1, 61)}
    for what, key, extra_answers in (('listing', 'list', {}), ('download', '101', {}),
                                     ('metadata', 'meta:101', {'101': '404,200'})):
        for kind, (low, high) in waits.items():
            code, out, _, err = run(ARTS, dict(extra_answers, **{key: kind + ',200' if what != 'metadata' else kind + ',404'}),
                                    [N, OWN])
            # A metadata answer of 404 after the wait means the artifact is gone: 101 is then skipped.
            expected = FIRST[1:] if what == 'metadata' else FIRST
            check('%s %s: waits, then goes on' % (what, kind),
                  code == 0 and out == expected and len(SLEEPS) == 1 and low <= int(SLEEPS[0]) <= high
                  and 'rate limit' in err, (code, out, SLEEPS, err))
        code, out, _, err = run(ARTS, dict(extra_answers, **{key: 'forbidden'}), [N, OWN])
        check('%s 403 without a sign of a rate limit: fails at once' % what,
              code != 0 and SLEEPS == [], (code, out, SLEEPS, err))
        code, out, _, err = run(ARTS, dict(extra_answers, **{key: 'far'}), [N, OWN])
        check('%s reset too far away: fails, names the reset time' % what,
              code != 0 and SLEEPS == [] and re.search(r'resets? at 20\d\d-\d\d-\d\dT\d\d:\d\d:\d\dZ', err),
              (code, out, SLEEPS, err))
    code, out, _, err = run(ARTS, {'list': 'primary'}, [N, OWN])
    check('limited every time: the waits of one run have one upper limit',
          code != 0 and 1 <= len(SLEEPS) and sum(map(int, SLEEPS)) <= 660 and 'reset' in err, (code, SLEEPS, err))
    code, out, _, err = run(ARTS, {'list': 'past'}, [N, OWN])
    check('limited every time with a reset in the past: ends', code != 0 and len(SLEEPS) <= 8, (code, SLEEPS, err))


def main():
    merge_checks()
    listing_checks()
    rate_limit_checks()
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
