#!/usr/bin/env python3
"""Self-test for restructure-check.py, the restructure check (CONTRIBUTING.md, standing rule 11): which codeunits a diff
touches, the key-by-key comparison with master's newest full run (rename map, moves to another leg, changed outcomes,
another BC build), the command with fake downloads, and the job in ci.yml."""
import importlib.util
import json
import os
import re
import shutil
import subprocess
import tempfile
import xml.etree.ElementTree as ET
from pathlib import Path

HERE = Path(__file__).resolve().parent


def load(name, file):
    spec = importlib.util.spec_from_file_location(name, HERE / file)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


rc = load('restructure_check', 'restructure-check.py')
pv = rc.pv

FAILED = []


def check(name, cond, detail=''):
    print('%s %s%s' % ('ok  ' if cond else 'FAIL', name, '' if cond else ': %s' % (detail,)))
    if not cond:
        FAILED.append(name)


def raises(fn):
    try:
        fn()
    except SystemExit as e:
        return str(e)
    return None


def junit(path, suites, run='500', build='27.5.10.0'):
    """suites: {codeunit id: {test name: outcome}}; outcome passed, failure, error or skipped."""
    os.makedirs(os.path.dirname(path), exist_ok=True)
    root = ET.Element('testsuites', {'name': 'DEFAULT'})
    for cu, tests in suites.items():
        s = ET.SubElement(root, 'testsuite', {'name': 'Codeunit %d' % cu, 'tests': str(len(tests))})
        props = ET.SubElement(s, 'properties')
        for k, v in zip(pv.PROPS, (run, '1', 'c', build, 'full')):
            ET.SubElement(props, 'property', {'name': k, 'value': v})
        for name, outcome in tests.items():
            c = ET.SubElement(s, 'testcase', {'classname': 'Codeunit %d' % cu, 'name': name})
            if outcome != 'passed':
                ET.SubElement(c, outcome, {'message': 'x'})
    ET.ElementTree(root).write(path, encoding='unicode', xml_declaration=True)


def cu(cid, name, tests, subtype='Test'):
    procs = ''.join('    [Test]\n    procedure %s()\n    begin\n        Assert.IsTrue(true, \'\');\n    end;\n\n' % t
                    for t in tests)
    return 'codeunit %d "%s"\n{\n    Subtype = %s;\n\n%s}\n' % (cid, name, subtype, procs)


def git(root, *args):
    return subprocess.run(['git', '-C', root, '-c', 'user.name=t', '-c', 'user.email=t@t', '-c', 'commit.gpgsign=false',
                           *args], check=True, capture_output=True, text=True).stdout.strip()


def write(root, files):
    for rel, text in files.items():
        p = os.path.join(root, rel)
        if text is None:
            os.remove(p)
            continue
        os.makedirs(os.path.dirname(p), exist_ok=True)
        open(p, 'w').write(text)


BASE_FILES = {
    'tests/al-language/a/Moved.al': cu(50001, 'A Moved', ['One', 'Two']),
    'tests/al-language/a/Renamed.al': cu(50002, 'A Renamed', ['Old', 'Kept']),
    'tests/al-language/a/Renumbered.al': cu(50003, 'A Renumbered', ['X']),
    'tests/al-language/a/Deleted.al': cu(50004, 'A Deleted', ['Gone']),
    'tests/al-language/a/ValueOnly.al': cu(50005, 'A Value Only', ['Same']),
    'tests/al-language/a/Helper.al': cu(50006, 'A Helper', [], subtype='Normal'),
    'tests/al-language/a/Untouched.al': cu(50007, 'A Untouched', ['Stay']),
    'tests/al-language/a/NameChange.al': cu(50010, 'A Name Old', ['N']),
    'tests/must-not-compile/Case.al': cu(50008, 'Mnc', ['M']),
}
HEAD_FILES = {
    'tests/al-language/a/Moved.al': None,
    'tests/al-language-onprem/b/Moved.al': cu(50001, 'A Moved', ['One', 'Two']),
    'tests/al-language/a/Renamed.al': cu(50002, 'A Renamed', ['New', 'Kept']),
    'tests/al-language/a/Renumbered.al': cu(50013, 'A Renumbered', ['X']),
    'tests/al-language/a/Deleted.al': None,
    'tests/al-language/a/ValueOnly.al': cu(50005, 'A Value Only', ['Same']).replace('true', 'false'),
    'tests/al-language/a/Helper.al': None,
    'tests/al-language/a/Added.al': cu(50009, 'A Added', ['Fresh']),
    'tests/al-language/a/NameChange.al': cu(50010, 'A Name New', ['N']),
    'tests/must-not-compile/Case.al': None,
}


def repo(d, base_files, head_files):
    write(d, base_files)
    git(d, 'init', '-q')
    git(d, 'add', '-A')
    git(d, 'commit', '-q', '-m', 'base')
    base = git(d, 'rev-parse', 'HEAD')
    write(d, head_files)
    git(d, 'add', '-A')
    git(d, 'commit', '-q', '-m', 'head')
    return base, git(d, 'rev-parse', 'HEAD')


def test_touched():
    with tempfile.TemporaryDirectory() as d:
        base, head = repo(d, BASE_FILES, HEAD_FILES)
        ids, why = rc.touched(base, head, d)
        check('touched: a moved, a renamed-test, a renumbered and a deleted test file; not a value change, a non-test '
              'codeunit, an added file or a must-not-compile case', ids == [50001, 50002, 50003, 50004, 50010], ids)
        gone = {p: g for _, p, g in why}
        check('touched: a renamed test is gone alone, the kept test of the file is not',
              gone.get('tests/al-language/a/Renamed.al') == ['50002/Old'], gone)
        check('touched: every key of a moved file counts (a move to another app changes the leg)',
              gone.get('tests/al-language/a/Moved.al') == ['50001/One', '50001/Two'], gone)
        check('touched: a renamed test codeunit counts with every key',
              gone.get('tests/al-language/a/NameChange.al') == ['50010/N'], gone)
        check('touched: a content edit that keeps every key and name (a probe fix round) touches nothing',
              'tests/al-language/a/ValueOnly.al' not in gone, gone)
        check('touched: a renumbered codeunit is gone under its base id',
              gone.get('tests/al-language/a/Renumbered.al') == ['50003/X'], gone)
    with tempfile.TemporaryDirectory() as d:
        base, head = repo(d, BASE_FILES, {'tests/al-language/a/Untouched.al': cu(50007, 'A Untouched', ['Stay', 'Next']),
                                          'tests/al-language/a/ValueOnly.al':
                                              cu(50005, 'A VALUE ONLY', ['Same']).replace('true', 'false'),
                                          'README.md': 'x\n'})
        check('touched: adding a test, a content edit and a codeunit name in other case touch nothing', rc.touched(base, head, d) == ([], []),
              rc.touched(base, head, d))


def test_compare_keys():
    base = {'1/A': ['passed'], '1/B': ['passed'], '2/C': ['failure'], '3/D': ['passed'], '9/Z': ['passed']}
    now = {'1/A': ['passed'], '1/B': ['error'], '2/C2': ['failure'], '4/D': ['passed']}
    rows, compared, absent = rc.compare_keys(base, now, {1, 2, 3, 5}, {'2/C': ['2/C2'], '3/D': ['3/D1'],
                                                                         '3/D1': ['4/D']})
    check('compare_keys: counts the base keys of the touched codeunits only', compared == 4, compared)
    check('compare_keys: a touched codeunit the base run lacks is listed', absent == [5], absent)
    check('compare_keys: a changed outcome of the same key is a problem, a renamed key with the same outcome and a '
          'chain of map lines are not', [(r['key'], r['problem']) for r in rows] == [('1/B', 'changed outcome')], rows)
    rows, _, _ = rc.compare_keys({'1/A': ['passed']}, {}, {1}, {})
    check('compare_keys: a key that is gone without a map line is missing',
          [r['problem'] for r in rows] == ['missing: not in this run and not in tests/rename-map.tsv'], rows)
    rows, _, _ = rc.compare_keys({'1/A': ['passed']}, {'1/A2': ['passed']}, {1}, {'1/A': ['1/A2', '1/A3']})
    check('compare_keys: a merge target that did not run is missing',
          [(r['via'], r['problem'][:8]) for r in rows] == [('1/A3', 'missing:')], rows)
    rows, _, _ = rc.compare_keys({'1/A': ['passed']}, {'1/A2': ['skipped']}, {1}, {'1/A': ['1/A2']})
    check('compare_keys: a renamed key with another outcome is a changed outcome',
          [(r['via'], r['problem']) for r in rows] == [('1/A2', 'changed outcome')], rows)
    rows, _, _ = rc.compare_keys({'1/A': ['passed']}, {}, {1}, {'1/A': ['1/B'], '1/B': ['1/A']})
    check('compare_keys: a map cycle ends', len(rows) == 1 and rows[0]['problem'].startswith('missing'), rows)


def test_outcomes_and_version():
    with tempfile.TemporaryDirectory() as d:
        a, b = os.path.join(d, 'junit-a.xml'), os.path.join(d, 'junit-b.xml')
        junit(a, {50001: {'One': 'passed'}, 50002: {'Old': 'failure'}}, run='500')
        junit(b, {50001: {'Two': 'passed'}, 50003: {'X': 'passed'}}, run='400')
        check('outcomes: the keys of every file, failure read from JUnit',
              rc.outcomes([a, b]) == {'50001/One': ['passed'], '50002/Old': ['failure'], '50001/Two': ['passed'],
                                      '50003/X': ['passed']}, rc.outcomes([a, b]))
        check('outcomes: with a run id, only the suites of that run', set(rc.outcomes([a, b], '500')) ==
              {'50001/One', '50002/Old'}, rc.outcomes([a, b], '500'))
        ver = {'bc_build': '27.5.10.0', 'legs': {'junit-a.xml': {}}}
        m, n = os.path.join(d, 'junit-base.xml'), os.path.join(d, 'junit-now.xml')
        junit(m, {50001: {'One': 'passed', 'Two': 'passed'}}, run='400')
        both = {'bc_build': '27.5.10.0', 'legs': {'junit-base.xml': {}}}

        def other_build(tests):
            junit(n, {50001: tests}, run='500', build='27.5.11.0')
            return rc.compare_version('27.5.11.0', {'junit-now.xml': n}, both, {'junit-base.xml': m}, None, '500',
                                      [50001], {})

        r = other_build({'One': 'passed', 'Two': 'passed'})
        check('compare_version: another BC build with the same outcome of every key is same, with a note that names '
              'both builds', not r['problem'] and r['compared'] == 2 and '27.5.10.0' in r['note']
              and '27.5.11.0' in r['note'], r)
        for what, tests in (('differs', {'One': 'failure', 'Two': 'passed'}), ('is missing', {'One': 'passed'})):
            r = other_build(tests)
            check('compare_version: another BC build where a key %s is a problem with the row and a note' % what,
                  r['problem'] and len(r['rows']) == 1 and '27.5.10.0' in r['note'] and '27.5.11.0' in r['note']
                  and 'new build' in r['note'] and 'full master run' in r['note'], r)
        r = rc.compare_version('27.5.10.0', {'junit-base.xml': a}, both, {'junit-base.xml': a}, None, '500', [50001], {})
        check('compare_version: the same BC build has no note', not r['problem'] and r['note'] is None, r)
        r = rc.compare_version('27.5.10.0', {}, None, {}, None, '500', [50001], {})
        check('compare_version: a version the base run lacks is a problem', r['problem'] and r['note'], r)
        err = raises(lambda: rc.compare_version('27.5.10.0', {}, ver, {}, None, '500', [50001], {}))
        check('compare_version: a leg the base manifest names but that was not downloaded stops the check',
              err and 'junit-a.xml' in err, err)


def test_command():
    with tempfile.TemporaryDirectory() as d:
        src, work = os.path.join(d, 'src'), os.path.join(d, 'work')
        os.makedirs(src)
        head_files = dict(HEAD_FILES, **{'tests/rename-map.tsv': 'old_key\tnew_key\n'
                                         'al-language/50002/Old\tal-language/50002/New\n'
                                         'al-language/50003/X\tal-language/50013/X\n'
                                         'al-language/50004/Gone\tal-language/50007/Stay\n'
                                         'codeunit-name/50010/A Name Old\tcodeunit-name/50010/A Name New\n'})
        base, head = repo(src, BASE_FILES, head_files)
        master_run = {'id': 300, 'head_sha': base, 'created_at': '2026-12-05T01:00:00Z', 'status': 'completed',
                      'conclusion': 'success', 'run_attempt': 1}
        manifest = {'schema': pv.SCHEMA, 'run_id': 300, 'run_attempt': 1, 'commit': base, 'event': 'schedule',
                    'base_run': None, 'base_commit': None,
                    'versions': {'27.5': {'bc_build': '27.5.10.0', 'mode': 'full', 'chain': 0, 'app': 'full',
                                          'legs': {'junit-al-language.xml': {'test_app_dir': 'tests/al-language'}}}}}
        base_suites = {50001: {'One': 'passed', 'Two': 'passed'}, 50002: {'Old': 'passed', 'Kept': 'passed'},
                       50003: {'X': 'passed'}, 50004: {'Gone': 'passed'}, 50007: {'Stay': 'passed'},
                       50010: {'N': 'passed'}}
        pr = {'junit-al-language.xml': {50002: {'New': 'passed', 'Kept': 'passed'}, 50013: {'X': 'passed'},
                                        50007: {'Stay': 'passed'}, 50010: {'N': 'passed'}},
              'junit-al-language-onprem.xml': {50001: {'One': 'passed', 'Two': 'passed'}}}
        calls = []

        def gh_json(*args):
            return {'workflow_runs': [master_run] if 'event=schedule' in args[1] else []}

        def download(run_id, name, into):
            calls.append((run_id, name))
            folder = os.path.join(into, '2026-12-05T00:00:00Z-1')
            if name == 'results-manifest':
                os.makedirs(folder, exist_ok=True)
                json.dump(manifest, open(os.path.join(folder, 'results-manifest.json'), 'w'))
            elif run_id == 300:
                junit(os.path.join(folder, 'junit-al-language.xml'), base_suites, run='300')
            else:
                for f, suites in pr.items():
                    junit(os.path.join(folder, f), suites, run='500')

        def run(**over):
            shutil.rmtree(work, ignore_errors=True)
            a = rc.argparse.Namespace(**dict(dict(repo='o/r', base=base, head=head, run='500', work=work, github=False,
                                                  matrix=json.dumps({'include': [{'bc_version': '27.5',
                                                                                  'bc_build': '27.5.10.0'}]})), **over))
            return rc.check(a, gh_json=gh_json, download=download, is_ancestor=lambda x, y: True, cwd=src)

        check('command: a move to another app, a renamed test, a renumbered codeunit and a merged test that keep every '
              'outcome pass', run() == 0, calls)
        check('command: it downloads the manifest of the base run and the JUnit files of both runs',
              ('300', 'results-manifest') in [(str(r), n) for r, n in calls] and (300, 'junit-test-results-27.5') in calls
              and ('500', 'junit-test-results-27.5') in calls, calls)
        pr['junit-al-language-onprem.xml'][50001]['Two'] = 'failure'
        check('command: a moved test that now fails is a problem', run() == 1)
        pr['junit-al-language-onprem.xml'][50001]['Two'] = 'passed'
        del pr['junit-al-language.xml'][50013]
        check('command: a renumbered codeunit that did not run is a problem', run() == 1)
        check('command: no BC matrix with touched codeunits stops the check', raises(lambda: run(matrix='')))
        calls.clear()
        check('command: a diff that touches no existing test passes without a download',
              run(base=head) == 0 and calls == [], calls)


def test_ci_yml():
    ci = (HERE.parent / 'workflows' / 'ci.yml').read_text()
    j = re.search(r'^  restructure-check:\n((?:    .*\n|\n)*)', ci, re.M)
    j = j.group(1) if j else ''
    check('ci.yml: the job "Restructure keeps every result" (the required check name) exists',
          re.search(r'^    name: Restructure keeps every result$', j, re.M), j[:300])
    check('ci.yml: it runs on every pull request unless the run is cancelled, after every test leg',
          "if: ${{ !cancelled() && github.event_name == 'pull_request' }}" in j
          and all(x in j for x in ('test,', 'test-onprem,', 'test-onprem-dotnet', 'test-testlibraries',
                                   'test-trywrite-allowed', 'test-install-session', 'test-login-session',
                                   'test-implied-app')), j[:400])
    check('ci.yml: it compares from the merge base with the run\'s matrix',
          'restructure-check.py' in j and 'git merge-base' in j and 'needs.prepare.outputs.matrix' in j
          and re.search(r'^      actions: read$', j, re.M), j)


def main():
    test_touched()
    test_compare_keys()
    test_outcomes_and_version()
    test_command()
    test_ci_yml()
    if FAILED:
        raise SystemExit('%d check(s) failed: %s' % (len(FAILED), FAILED))
    print('self-test OK')


main()
