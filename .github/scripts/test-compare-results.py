#!/usr/bin/env python3
"""Self-test for compare-results.py, the nightly comparison (CONTRIBUTING.md, "Scheduled full runs"): which codeunits a
master run at the nightly's commit would have reused from the base run, the key-by-key comparison of those codeunits,
the choice of the base run, and the comparison fields it writes into the nightly's results manifest. Also checks that
ci.yml runs master on its schedule (four times a day, no push runs) and has the job "Nightly comparison"."""
import importlib.util
import json
import os
import re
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


cr = load('compare_results', 'compare-results.py')
pv = load('provenance', 'provenance.py')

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


def junit(path, suites, run='300', commit='head', build='27.5.10.0', ts='2026-11-18T02:00:00Z', runs=None):
    """suites: {codeunit id: {test name: outcome}}; outcome passed, failure, error or skipped. runs: {codeunit id:
    (source run, source commit)} for suites reused from another run."""
    os.makedirs(os.path.dirname(path), exist_ok=True)
    root = ET.Element('testsuites', {'name': 'DEFAULT'})
    for cu, tests in suites.items():
        s = ET.SubElement(root, 'testsuite', {'name': 'Codeunit %d' % cu, 'tests': str(len(tests)), 'timestamp': ts})
        props = ET.SubElement(s, 'properties')
        src_run, src_commit = (runs or {}).get(cu, (run, commit))
        for k, v in zip(pv.PROPS, (src_run, '1', src_commit, build, 'full')):
            ET.SubElement(props, 'property', {'name': k, 'value': v})
        for name, outcome in tests.items():
            c = ET.SubElement(s, 'testcase', {'classname': 'Codeunit %d' % cu, 'name': name, 'time': '0.1'})
            if outcome != 'passed':
                ET.SubElement(c, outcome, {'message': 'x'})
    ET.ElementTree(root).write(path, encoding='unicode', xml_declaration=True)


def version(build='27.5.10.0', legs=('junit-al-language.xml',)):
    apps = {'junit-al-language.xml': 'tests/al-language', 'junit-al-language-onprem.xml': 'tests/al-language-onprem'}
    return {'bc_build': build, 'mode': 'full', 'chain': 0, 'app': 'full',
            'legs': {n: {'test_app_dir': apps[n], 'fresh': 1, 'reused': 0, 'dropped': 0} for n in legs}}


def manifest(run, commit, versions, event='push'):
    return {'schema': 1, 'run_id': run, 'run_attempt': 1, 'commit': commit, 'event': event, 'base_run': None,
            'base_commit': None, 'versions': versions}


# Two test jobs as ci-shards.py parse_ci reads them from ci.yml.
JOBS = [{'job': 'test', 'app_dirs': [], 'test_app_dirs': ['tests/al-language'], 'range': '50000..59999',
         'key': 'tests/al-language'},
        {'job': 'test-onprem', 'app_dirs': [], 'test_app_dirs': ['tests/al-language-onprem'], 'range': '61000..61999',
         'key': 'tests/al-language-onprem'}]
VERSIONS = {'include': [{'bc_version': '27.5'}, {'bc_version': '28.5'}]}
SUBSET = {'mode': 'subset', 'base': 'base', 'head': 'head', 'reasons': [], 'changed_files': ['tests/al-language/a.al'],
          'apps': {'tests/al-language': {'codeunits': [{'id': 50002}, {'id': 50009, 'sentinel': True}]}}}


def main():
    # ---- outcome of a test case ----
    with tempfile.TemporaryDirectory() as d:
        p = os.path.join(d, 'j.xml')
        junit(p, {50001: {'A': 'passed', 'B': 'failure', 'C': 'error', 'D': 'skipped'}})
        leg = cr.read_leg(p)
        check('read_leg: the outcome of each case', leg[50001]['tests'] == {
            'A': ['passed'], 'B': ['failure'], 'C': ['error'], 'D': ['skipped']}, leg)
        check('read_leg: the provenance and timestamp of the suite',
              (leg[50001]['source_run'], leg[50001]['source_commit'], leg[50001]['timestamp'])
              == ('300', 'head', '2026-11-18T02:00:00Z'), leg[50001])

    # ---- what a master run at the nightly's commit would have reused ----
    ids = {50001, 50002, 50003, 50009}
    reuse, note = cr.reuse_rule(SUBSET, 'base', 'head', JOBS, {}, VERSIONS)
    check('reuse: a subset selection reuses every codeunit it does not run (the sentinel runs)',
          reuse('tests/al-language', ids) == {50001, 50003}, reuse('tests/al-language', ids))
    check('reuse: an app the subset selection leaves out runs its full range, nothing reused',
          reuse('tests/al-language-onprem', {61000}) == set())
    check('reuse: a codeunit outside the job range is not run, so it is reused',
          reuse('tests/al-language-onprem', {61000, 62000}) == {62000}, reuse('tests/al-language-onprem', {61000, 62000}))
    only_sentinel = dict(SUBSET, apps={'tests/al-language': {'codeunits': [{'id': 50009, 'sentinel': True}],
                                                             'sentinel': True}})
    reuse, note = cr.reuse_rule(only_sentinel, 'base', 'head', JOBS, {}, VERSIONS)
    check('reuse: an app with nothing affected starts no BC, every codeunit reused (ci-shards.py plan)',
          reuse('tests/al-language', ids) == ids, reuse('tests/al-language', ids))
    empty = dict(SUBSET, apps={'tests/al-language': {'codeunits': []}})
    reuse, note = cr.reuse_rule(empty, 'base', 'head', JOBS, {}, VERSIONS)
    check('reuse: an app with an empty selection runs its full range, nothing reused (ci-shards.py plan)',
          reuse('tests/al-language', ids) == set(), reuse('tests/al-language', ids))
    check('reuse: an app no job runs: nothing reused', reuse('tests/elsewhere', ids) == set())
    reuse, note = cr.reuse_rule(None, 'same', 'same')
    check('reuse: the base run is at the nightly commit: every codeunit', reuse('tests/al-language', ids) == ids)
    reuse, note = cr.reuse_rule(None, 'base', 'head')
    check('reuse: no selection (the script failed): nothing', reuse('tests/al-language', ids) == set() and note, note)
    ignored = {'mode': 'full', 'base': 'base', 'head': 'head', 'reasons': ['no changed file in the test apps'],
               'apps': {}, 'changed_files': ['docs/a.md', 'README.md'], 'ignored_files': ['docs/a.md', 'README.md']}
    reuse, note = cr.reuse_rule(ignored, 'base', 'head')
    check('reuse: only files CI does not read changed: every codeunit', reuse('tests/al-language', ids) == ids)
    full = dict(ignored, changed_files=['docs/a.md', '.github/workflows/ci.yml'], ignored_files=['docs/a.md'],
                reasons=['CI configuration changed: .github/workflows/ci.yml'])
    reuse, note = cr.reuse_rule(full, 'base', 'head')
    check('reuse: a full selection with a reason: nothing', reuse('tests/al-language', ids) == set() and 'CI' in note,
          note)
    early = {'mode': 'full', 'base': 'base', 'head': 'head', 'reasons': ['could not read the test jobs'], 'apps': {},
             'changed_files': []}
    reuse, note = cr.reuse_rule(early, 'base', 'head')
    check('reuse: a full selection that stopped before the diff (no ignored_files): nothing',
          reuse('tests/al-language', ids) == set())

    # ---- the comparison of one version ----
    def setup(d, nightly, base, base_build='27.5.10.0', base_legs=None):
        nf = os.path.join(d, 'n', 'junit-al-language.xml')
        bf = os.path.join(d, 'b', 'junit-al-language.xml')
        junit(nf, nightly)
        junit(bf, base, run='200', commit='base', ts='2026-11-17T09:00:00Z')
        return ({'junit-al-language.xml': nf}, {'junit-al-language.xml': bf} if base_legs is None else base_legs)

    every = lambda app, ids: set(ids)
    same = {50001: {'A': 'passed'}, 50002: {'B': 'passed'}}
    BM = manifest(200, 'base', {'27.5': version()})
    with tempfile.TemporaryDirectory() as d:
        nf, bf = setup(d, same, same)
        r = cr.compare_version(version(), nf, version(), bf, every, BM)
        check('compare: equal results are identical', (r['comparison'], r['compared'], r['differences'])
              == ('identical', 2, []), r)
        check('compare: the detail names the run compared with and the runs it confirmed',
              (r['compared_run'], r['compared_commit'], r['source_runs'], r['base_reused'], r['base_reused_compared'])
              == (200, 'base', {'200': 2}, 0, 0), r)
        check('compare: the detail names the attempt of the base run that was compared',
              r['compared_attempt'] == 1, r)
        r2 = cr.compare_version(version(), nf, version(), bf, every, dict(BM, run_attempt=2))
        check('compare: a base run at attempt 2 is named as attempt 2', r2['compared_attempt'] == 2, r2)
    with tempfile.TemporaryDirectory() as d:
        nf, bf = setup(d, {50001: {'A': 'failure'}, 50002: {'B': 'passed'}}, same)
        r = cr.compare_version(version(), nf, version(), bf, every, BM)
        check('compare: another outcome differs, with the source of the reused result',
              r['comparison'] == 'differs' and r['differences'] == [
                  {'leg': 'junit-al-language.xml', 'codeunit': 50001, 'test': 'A', 'nightly': ['failure'],
                   'base': ['passed'], 'source_run': '200', 'source_commit': 'base',
                   'timestamp': '2026-11-17T09:00:00Z'}], r)
    with tempfile.TemporaryDirectory() as d:
        nf, bf = setup(d, {50001: {'A': 'passed'}, 50002: {}}, same)
        r = cr.compare_version(version(), nf, version(), bf, every, BM)
        check('compare: a lost test differs', r['comparison'] == 'differs'
              and [(x['test'], x['nightly'], x['base']) for x in r['differences']] == [('B', [], ['passed'])], r)
    with tempfile.TemporaryDirectory() as d:
        nf, bf = setup(d, {50001: {'A': 'passed', 'A2': 'passed'}, 50002: {'B': 'passed'}}, same)
        r = cr.compare_version(version(), nf, version(), bf, every, BM)
        check('compare: an added test differs', r['comparison'] == 'differs', r)
    with tempfile.TemporaryDirectory() as d:
        nf, bf = setup(d, {**same, 50003: {'C': 'passed'}}, same)
        r = cr.compare_version(version(), nf, version(), bf, every, BM)
        check('compare: a reused codeunit without a base result differs', r['comparison'] == 'differs'
              and [(x['codeunit'], x['test'], x['base']) for x in r['differences']] == [(50003, None, None)], r)
    with tempfile.TemporaryDirectory() as d:
        nf, bf = setup(d, {50001: {'A': 'passed'}}, same)
        r = cr.compare_version(version(), nf, version(), bf, every, BM)
        check('compare: a base codeunit the nightly lost, nothing deleted (same commit): a difference',
              r['comparison'] == 'differs' and r['dropped'] == 0
              and [(x['codeunit'], x['test'], x['nightly'], x['base'], x['source_run']) for x in r['differences']]
              == [(50002, None, None, {'B': ['passed']}, '200')], r)
        r = cr.compare_version(version(), nf, version(), bf, every, BM, gone=lambda app, cu: cu == 50002)
        check('compare: a base codeunit whose files the diff deleted or renamed is dropped, not a difference',
              (r['comparison'], r['compared'], r['dropped']) == ('identical', 1, 1), r)
        r = cr.compare_version(version(), nf, version(), bf, every, BM, gone=lambda app, cu: False)
        check('compare: a base codeunit whose file is still there (changed) is a difference',
              r['comparison'] == 'differs' and r['dropped'] == 0, r)
    with tempfile.TemporaryDirectory() as d:
        p = os.path.join(d, 'twice.xml')
        junit(p, {50001: {'A': 'failure'}})
        root = ET.parse(p).getroot()
        root.append(ET.fromstring(ET.tostring(root.find('testsuite'))))
        ET.ElementTree(root).write(p)
        err = raises(lambda: cr.read_leg(p))
        check('read_leg: two suites of one codeunit stop the comparison', err and '50001' in err, err)

    with tempfile.TemporaryDirectory() as d:
        nf, bf = setup(d, same, same)
        root = ET.parse(bf['junit-al-language.xml']).getroot()
        s = root.find('testsuite')
        s.remove(s.find('properties'))
        ET.ElementTree(root).write(bf['junit-al-language.xml'])
        err = raises(lambda: cr.compare_version(version(), nf, version(), bf, every, BM))
        check('compare: a base suite without provenance stops the comparison', err and '50001' in err, err)

    # ---- the base run's reused results must all be compared ----
    with tempfile.TemporaryDirectory() as d:
        nf = os.path.join(d, 'n', 'junit-al-language.xml')
        bf = os.path.join(d, 'b', 'junit-al-language.xml')
        junit(nf, same)
        junit(bf, same, run='200', commit='base', runs={50001: ('100', 'older')})
        nf, bf = {'junit-al-language.xml': nf}, {'junit-al-language.xml': bf}
        r = cr.compare_version(version(), nf, version(), bf, every, BM)
        check('reused: every reused base result compared: identical, the earlier run confirmed',
              (r['comparison'], r['base_reused'], r['base_reused_compared'], r['source_runs'])
              == ('identical', 1, 1, {'100': 1, '200': 1}), r)
        r = cr.compare_version(version(), nf, version(), bf, lambda app, ids: set(), BM)
        check('reused: nothing compared (full selection or no selection) while the base reused: incomplete',
              (r['comparison'], r['base_reused'], r['base_reused_compared']) == ('incomplete', 1, 0), r)
        r = cr.compare_version(version(), nf, version(), bf, lambda app, ids: set(ids) - {50001}, BM)
        check('reused: the reused base codeunit not compared: incomplete',
              (r['comparison'], r['compared']) == ('incomplete', 1), r)
        r = cr.compare_version(version(), nf, version(build='27.5.9.0'), bf, every, BM)
        check('reused: another BC build while the base reused: incomplete',
              (r['comparison'], r['compared'], r['base_reused']) == ('incomplete', 0, 1), r)
        r = cr.compare_version(version(), nf, None, {}, every, BM)
        check('reused: a version the base run lacks: identical, nothing reused there',
              (r['comparison'], r['base_reused']) == ('identical', 0), r)
        r = cr.compare_version(version(), nf, version(legs=()), bf, every, BM)
        check('reused: a base leg its manifest does not name is not read', r['base_reused'] == 0, r)
    with tempfile.TemporaryDirectory() as d:
        nf, bf = setup(d, {50001: {'A': 'passed'}, 50002: {'B': 'failure'}}, same)
        r = cr.compare_version(version(), nf, version(), bf, lambda app, ids: set(ids) - {50002}, BM)
        check('compare: a codeunit the master run would run again is not compared',
              (r['comparison'], r['compared']) == ('identical', 1), r)
    with tempfile.TemporaryDirectory() as d:
        nf, bf = setup(d, {50001: {'A': 'failure'}}, same)
        r = cr.compare_version(version(), nf, version(build='27.5.9.0'), bf, every, BM)
        check('compare: another BC build is not compared', (r['comparison'], r['compared']) == ('identical', 0)
              and '27.5.9.0' in r['note'], r)
        err = raises(lambda: cr.compare_version(version(build='27.5.9.0'), nf, version(), {}, every, BM))
        check('compare: another BC build still reads the base legs (their reused results)',
              err and 'junit-al-language.xml' in err, err)
        r = cr.compare_version(version(), nf, None, {}, every, BM)
        check('compare: a version the base run lacks is not compared',
              (r['comparison'], r['compared']) == ('identical', 0) and r['note'], r)
        err = raises(lambda: cr.compare_version(version(), nf, version(), {}, every, BM))
        check('compare: a leg the base manifest names without its file stops the comparison',
              err and 'junit-al-language.xml' in err, err)

    # ---- the base run ----
    def run(id_, sha, attempt=1, conclusion='success', event='schedule'):
        return {'id': id_, 'head_sha': sha, 'run_attempt': attempt, 'status': 'completed', 'conclusion': conclusion,
                'event': event, 'created_at': '2026-11-%02dT01:30:00Z' % (id_ - 180)}

    runs = [run(205, 'later'), run(204, 'nomanifest'), run(203, 'rerun', attempt=2), run(202, 'good'), run(201, 'old')]
    mans = {204: None, 203: dict(manifest(203, 'rerun', {}), run_attempt=1), 202: manifest(202, 'good', {}),
            201: manifest(201, 'old', {})}
    anc = lambda a, b: a != 'later'
    got, man, notes = cr.find_base(runs, 'head', anc, lambda r: mans[r['id']])
    check('base: the newest green master run at or before the commit whose manifest counts',
          got and got['id'] == 202 and man['run_id'] == 202 and len(notes) == 3, (got, notes))
    got, man, notes = cr.find_base([run(205, 'later')], 'head', anc, lambda r: mans.get(r['id']))
    check('base: none', got is None and man is None and notes, notes)

    # ---- the whole comparison and the manifest it writes ----
    with tempfile.TemporaryDirectory() as d:
        legs, base = os.path.join(d, 'legs'), os.path.join(d, 'base')
        for v, build in (('27.5', '27.5.10.0'), ('29.0', '29.0.1.0')):
            junit(os.path.join(legs, v, '2026-11-18T03:00:00Z-1', 'junit-al-language.xml'), same, build=build)
        junit(os.path.join(base, '27.5', '2026-11-17T10:00:00Z-1', 'junit-al-language.xml'),
              {50001: {'A': 'passed'}, 50002: {'B': 'failure'}}, run='202', commit='good')
        junit(os.path.join(base, '29.0', '2026-11-17T10:00:00Z-1', 'junit-al-language.xml'), same, run='202',
              commit='good', build='29.0.1.0')
        nm = manifest(300, 'head', {'27.5': version(), '29.0': version(build='29.0.1.0')}, event='schedule')
        bm = manifest(202, 'good', {'27.5': version(), '29.0': version(build='29.0.1.0')})
        results = cr.compare(nm, legs, bm, base, every)
        check('compare: per version', (results['27.5']['comparison'], results['29.0']['comparison'])
              == ('differs', 'identical') and results['27.5']['compared_run'] == 202, results)
        pv.set_comparison(nm, results)
        check('manifest: comparison per version', [nm['versions'][v]['comparison'] for v in ('27.5', '29.0')]
              == ['differs', 'identical'], nm)
        check('manifest: the detail names the run compared with and the differences',
              nm['versions']['27.5']['comparison_detail']['compared_run'] == 202
              and nm['versions']['27.5']['comparison_detail']['differences'][0]['codeunit'] == 50002, nm)
        check('manifest: still a full run, base_run null (al-runtime-rs reads both)',
              nm['base_run'] is None and all(e['mode'] == 'full' and e['chain'] == 0 for e in nm['versions'].values()))
        check('manifest: is JSON', json.loads(json.dumps(nm)) == nm)
        err = raises(lambda: pv.set_comparison(manifest(1, 'x', {'27.5': version()}), {}))
        check('manifest: a version without a comparison is an error', err and '27.5' in err, err)
        err = raises(lambda: pv.set_comparison(manifest(1, 'x', {'27.5': version()}),
                                               {'27.5': dict(results['27.5'], comparison='unknown')}))
        check('manifest: only identical, differs or incomplete', err and 'unknown' in err, err)
        pv.set_comparison(nm, dict(results, **{'27.5': dict(results['27.5'], comparison='incomplete')}))
        check('manifest: incomplete is an answer', nm['versions']['27.5']['comparison'] == 'incomplete', nm)

        results = cr.compare(nm, legs, None, None, every)
        check('compare: no base run: identical, nothing compared, with the reason',
              all(r['comparison'] == 'identical' and r['compared'] == 0 and r['compared_run'] is None
                  and r['compared_attempt'] is None and r['note']
                  for r in results.values()), results)

    # ---- the command nightly, with fake I/O ----
    with tempfile.TemporaryDirectory() as d:
        def put_manifest(folder, m):
            os.makedirs(folder, exist_ok=True)
            json.dump(m, open(os.path.join(folder, 'results-manifest.json'), 'w'))

        put_manifest(os.path.join(d, 'manifest', '2026-11-18T03:00:00Z-9'),
                     manifest(300, 'head', {'27.5': version()}, event='schedule'))
        junit(os.path.join(d, 'legs', '27.5', '2026-11-18T02:00:00Z-1', 'junit-al-language.xml'),
              {50001: {'A': 'passed'}, 50002: {'B': 'failure'}})
        calls = []

        def download(run_id, name, into):
            calls.append((run_id, name, os.path.relpath(into, d)))
            if name == 'results-manifest' and run_id == 202:
                put_manifest(os.path.join(into, '2026-11-17T10:00:00Z-5'), manifest(202, 'good', {'27.5': version()}))
            elif name == 'junit-test-results-27.5':
                junit(os.path.join(into, '2026-11-17T09:00:00Z-4', 'junit-al-language.xml'),
                      {50001: {'A': 'passed'}, 50002: {'B': 'passed'}}, run='202', commit='good')

        selected = []

        def select(base, head, out):
            selected.append((base, head))
            return dict(SUBSET, apps={'tests/al-language': {'codeunits': [{'id': 50009, 'sentinel': True}]}})

        listed = []

        def gh_json(*args):
            check('nightly: lists the green master runs of ci.yml',
                  'actions/workflows/ci.yml/runs?branch=master&event=' in args[1] and '&status=success' in args[1], args)
            event = args[1].split('&event=')[1].split('&')[0]
            listed.append(event)
            # master stopped running on push on 2026-12-02: the base may be a scheduled run or an older push run
            # a full run by hand on master (workflow_dispatch without inputs, owner 2026-12-02) is a base too
            return {'workflow_runs': {'schedule': [run(205, 'later'), run(202, 'good')],
                                      'workflow_dispatch': [],
                                      'push': [run(201, 'old', event='push')]}[event]}

        out = os.path.join(d, 'out.json')
        a = cr.argparse.Namespace(repo='o/r', head='head', manifest_dir=os.path.join(d, 'manifest'),
                                  legs=os.path.join(d, 'legs'), work=os.path.join(d, 'work'), out=out, github=False)
        never_gone = lambda base, head: (lambda app, cu: False)
        gh_out = os.path.join(d, 'github-output')
        os.environ['GITHUB_OUTPUT'] = gh_out
        os.environ.pop('GITHUB_STEP_SUMMARY', None)
        cr.nightly(cr.argparse.Namespace(**dict(vars(a), github=True)), gh_json=gh_json, download=download,
                   is_ancestor=lambda x, y: x != 'later', select=select, gone_rule=never_gone)
        written = json.load(open(out))
        check('nightly: lists the scheduled, the by-hand and the push runs',
              sorted(listed) == ['push', 'schedule', 'workflow_dispatch'], listed)
        check('nightly: --github writes the answer to GITHUB_OUTPUT', open(gh_out).read() == 'answer=differs\n',
              open(gh_out).read())
        e = written['versions']['27.5']
        check('nightly: base run 202, its JUnit downloaded, the selection from its commit',
              e['comparison_detail']['compared_run'] == 202 and e['comparison_detail']['compared_attempt'] == 1
              and (202, 'junit-test-results-27.5', 'work/base/27.5') in calls
              and selected == [('good', 'head')], (e, calls, selected))
        check('nightly: the changed outcome of a reused codeunit is written as differs',
              e['comparison'] == 'differs' and [x['codeunit'] for x in e['comparison_detail']['differences']] == [50002], e)
        check('nightly: the rest of the manifest is unchanged',
              (written['run_id'], written['event'], written['base_run'], e['mode']) == (300, 'schedule', None, 'full'))
        err = raises(lambda: cr.nightly(cr.argparse.Namespace(**dict(vars(a), manifest_dir=os.path.join(d, 'none'))),
                                        gh_json=gh_json, download=download, is_ancestor=lambda x, y: True, select=select,
                                        gone_rule=never_gone))
        check('nightly: no manifest of this run stops the comparison', err and 'results-manifest.json' in err, err)
        os.remove(gh_out)
        cr.nightly(cr.argparse.Namespace(**dict(vars(a), github=True)), gh_json=gh_json, download=download,
                   is_ancestor=lambda x, y: False, select=select, gone_rule=never_gone)
        written = json.load(open(out))
        check('nightly: no base run: identical with the reason, answer identical',
              written['versions']['27.5']['comparison'] == 'identical'
              and written['versions']['27.5']['comparison_detail']['note'] and open(gh_out).read() == 'answer=identical\n',
              (written['versions']['27.5'], open(gh_out).read()))
        del os.environ['GITHUB_OUTPUT']

    # ---- git: ancestry and the files a diff deleted or renamed ----
    with tempfile.TemporaryDirectory() as d:
        def git(*args):
            return subprocess.run(['git', '-C', d, '-c', 'user.name=t', '-c', 'user.email=t@t', *args], check=True,
                                  capture_output=True, text=True).stdout.strip()

        def put(path, text):
            os.makedirs(os.path.dirname(os.path.join(d, path)), exist_ok=True)
            open(os.path.join(d, path), 'w').write(text)

        git('init', '-q')
        put('tests/al-language/a.al', 'codeunit 50001 "A"\n{\n}\n')
        put('tests/al-language/b.al', 'codeunit 50002 "B"\n{\n}\n')
        put('tests/al-language/c.al', 'codeunit 50003 "C"\n{\n}\n')
        put('tests/al-language/d.al', '// codeunit 50004 is in e.al\n')
        put('tests/al-language/e.al', '  Codeunit 50004 "D"\n{\n}\n')
        put('tests/al-language-onprem/f.al', 'codeunit 50005 "F"\n{\n}\n')
        git('add', '.')
        git('commit', '-q', '-m', 'one')
        c1 = git('rev-parse', 'HEAD')
        git('rm', '-q', 'tests/al-language/a.al', 'tests/al-language-onprem/f.al')
        git('mv', 'tests/al-language/b.al', 'tests/al-language/b2.al')
        put('tests/al-language/c.al', 'codeunit 50003 "C"\n{\n  // changed\n}\n')
        git('add', '.')
        git('commit', '-q', '-m', 'two')
        c2 = git('rev-parse', 'HEAD')
        check('git: an ancestor is yes, a later commit is no',
              cr._is_ancestor(c1, c2, cwd=d) is True and cr._is_ancestor(c2, c1, cwd=d) is False)
        err = raises(lambda: cr._is_ancestor('0' * 40, c2, cwd=d))
        check('git: a commit git cannot read stops the comparison', err and '0' * 12 in err and c2[:12] in err, err)
        gone = cr.make_gone(c1, c2, cwd=d)
        check('git: deleted and renamed files make their codeunits gone; a changed file does not',
              [gone('tests/al-language', cu) for cu in (50001, 50002, 50003, 50004)] == [True, True, False, False],
              [gone('tests/al-language', cu) for cu in (50001, 50002, 50003, 50004)])
        check('git: only files under the leg\'s test app count', gone('tests/al-language', 50005) is False
              and gone('tests/al-language-onprem', 50005) is True)
        check('git: a codeunit no file declared is not gone', gone('tests/al-language', 59999) is False)

    # ---- the real ci.yml ----
    ci = (HERE.parent / 'workflows' / 'ci.yml').read_text()
    on = re.search(r'^on:\n((?:  .*\n|\n)*)', ci, re.M).group(1)
    check('real ci.yml: master runs on the schedule, four times a day, and not on push (owner, 2026-12-02)',
          re.search(r"^  schedule:\n    - cron: '30 1,7,13,19 \* \* \*'", on, re.M) is not None
          and re.search(r'^  push:', on, re.M) is None)
    job = re.search(r'^  nightly-comparison:\n((?:    .*\n|\n)*)', ci, re.M)
    body = job.group(1) if job else ''
    check('real ci.yml: the job "Nightly comparison" runs on the schedule after the manifest job',
          re.search(r'^    name: Nightly comparison$', body, re.M) and re.search(r'^    needs: \[.*\bmanifest\b.*\]', body, re.M)
          and re.search(r"^    if: .*full_master", body, re.M), body[:300])
    check('real ci.yml: it runs compare-results.py and replaces the manifest artifact',
          'compare-results.py nightly' in body and 'name: results-manifest' in body and 'overwrite: true' in body)
    final = re.search(r'- name: Comparison result\n((?:        .*\n|\n)*)', body)
    check('real ci.yml: the last step fails unless the answer is identical (an empty answer fails too)',
          final and 'steps.compare.outputs.answer' in final.group(1)
          and re.search(r'if \[ "\$ANSWER" != identical \]', final.group(1)), final and final.group(1))
    m = re.search(r'^  manifest:\n((?:    .*\n|\n)*)', ci, re.M)
    cond = m and re.search(r'^    if: (.*)$', m.group(1), re.M)
    check('real ci.yml: the manifest job runs for full master runs',
          cond and "full_master" in cond.group(1), cond and cond.group(1))
    prep = re.search(r'^  prepare:\n((?:    .*\n|\n)*)', ci, re.M)
    prep = prep.group(1) if prep else ''
    set_at = prep.find('- id: set')
    step = re.search(r'- name: Cancel when a green full master run already tested this commit and these builds\n'
                     r'((?:        .*\n|\n)*)', prep)
    step = step.group(1) if step else ''
    check('real ci.yml: a scheduled run cancels itself in prepare, after the builds are resolved (id: set)',
          re.search(r'^      actions: write$', prep, re.M) and "if: github.event_name == 'schedule'" in step
          and 'gh run cancel "$GITHUB_RUN_ID"' in step and 0 <= set_at < prep.index('gh run cancel'), prep[:300])
    check('real ci.yml: the self-cancel compares the BC builds and the attempt (provenance.py tested-by)',
          'provenance.py tested-by' in step and 'steps.set.outputs.matrix' in step, step[:300])
    check('real ci.yml: a failed gh run cancel runs the tests (exit 0), never a red run',
          re.search(r'gh run cancel "\$GITHUB_RUN_ID" -R "\$GITHUB_REPOSITORY" \\?\s*\|\| \{[^}]*exit 0; \}', step), step)
    # A full master run: every scheduled run, and a dispatch on master without inputs (owner, 2026-12-02, "Cron plus a
    # run per bump"). The same condition keys the concurrency group and the prepare output full_master.
    conc = re.search(r'^concurrency:\n((?:  .*\n)*)', ci, re.M)
    conc = conc.group(1) if conc else ''
    out = re.search(r'^      full_master: \$\{\{ (.*) \}\}$', prep, re.M)
    cond_full = out and out.group(1)
    check('real ci.yml: prepare has the output full_master: schedule, or a dispatch on master without inputs',
          cond_full and "github.event_name == 'schedule'" in cond_full and "github.ref == 'refs/heads/master'" in cond_full
          and all("inputs.%s == ''" % i in cond_full for i in ('bc_version', 'select_base', 'select_codeunits')),
          cond_full)
    check('real ci.yml: full master runs share one concurrency group that never cancels a running run',
          cond_full and ('(%s)' % cond_full) in conc and "'full-master'" in conc
          and re.search(r"^  cancel-in-progress: \$\{\{ !\(", conc, re.M) and conc.count(cond_full) == 2, conc)
    for name in ('manifest', 'nightly-comparison'):
        j = re.search(r'^  %s:\n((?:    .*\n|\n)*)' % name, ci, re.M)
        check('real ci.yml: the job %s runs on every full master run' % name,
              j and re.search(r"^    if: \$\{\{ needs\.prepare\.outputs\.full_master == 'true' && success\(\) \}\}$",
                              j.group(1), re.M), j and j.group(1)[:200])

    if FAILED:
        raise SystemExit('%d check(s) failed: %s' % (len(FAILED), FAILED))
    print('self-test OK')


main()
