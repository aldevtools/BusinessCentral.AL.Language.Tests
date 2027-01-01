#!/usr/bin/env python3
"""Self-test for ci-shards.py: the shard boundaries it measures, the shards it plans per leg (full run, subset run,
pull request skip, sentinel, company shards), the company codeunits it finds in the source, and the JUnit merge of a leg's shards. Also checks that the real ci.yml and
ci-shards.json fit together."""
import base64
import importlib.util
import json
import os
import tempfile
import xml.etree.ElementTree as ET
from pathlib import Path

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location('ci_shards', HERE / 'ci-shards.py')
cs = importlib.util.module_from_spec(spec)
spec.loader.exec_module(cs)

FAILED = []


def check(name, cond, detail=''):
    print('%s %s%s' % ('ok  ' if cond else 'FAIL', name, '' if cond else ': %s' % detail))
    if not cond:
        FAILED.append(name)


def junit(path, name, suites):
    """suites: [(codeunit id, timestamp, time, [(test, failed)])]"""
    root = ET.Element('testsuites', {'name': name, 'tests': '0', 'failures': '0', 'errors': '0', 'skipped': '0',
                                      'time': '10.000', 'timestamp': '2026-11-01T04:00:00Z'})
    for cu, ts, t, cases in suites:
        s = ET.SubElement(root, 'testsuite', {'name': 'Codeunit %d' % cu, 'tests': str(len(cases)),
                                              'failures': str(sum(1 for _, f in cases if f)), 'errors': '0',
                                              'skipped': '0', 'time': str(t), 'timestamp': ts})
        for n, f in cases:
            c = ET.SubElement(s, 'testcase', {'classname': 'Codeunit %d' % cu, 'name': n, 'time': '0.1'})
            if f:
                ET.SubElement(c, 'failure', {'message': 'boom'}).text = 'boom'
    ET.ElementTree(root).write(path, encoding='unicode', xml_declaration=True)


CI = """jobs:
  prepare:
    runs-on: ubuntu-latest
  test:
    name: BC ${{ matrix.bc_version }}
    uses: ./.github/workflows/bc-leg.yml
    with:
      test_app_dirs:        "tests/main"
      codeunit_range:       ${{ fromJson(needs.prepare.outputs.subset)['tests/main'] || '50000..50099|50200..50299' }}
  test-onprem:
    name: BC OnPrem ${{ matrix.bc_version }}
    uses: ./.github/workflows/bc-leg.yml
    with:
      test_app_dirs:        "tests/onprem"
      codeunit_range:       ${{ fromJson(needs.prepare.outputs.subset)['tests/onprem'] || '60000..60099' }}
"""
VERSIONS = {'include': [{'bc_version': '27.5'}, {'bc_version': '29.0'}]}
SHARDS = {'apps': {'tests/main': {'27': [50000, 50050, 50210], '29': [50000, 50020]}}}


def sel_subset(main, onprem, main_sentinel_only=False, onprem_sentinel_only=False):
    def entry(ids, sentinel_only, sentinel):  # as select-tests.py --json writes it
        if sentinel_only:
            return {'codeunits': [{'id': sentinel, 'sentinel': True}], 'sentinel': True}
        return {'codeunits': [{'id': i} for i in ids] + [{'id': sentinel, 'sentinel': True}], 'sentinel': False}
    return {'mode': 'subset', 'apps': {'tests/main': entry(main, main_sentinel_only, 50001),
                                       'tests/onprem': entry(onprem, onprem_sentinel_only, 60001)}}


def main():
    jobs = cs.parse_ci(CI)

    # ---- measure: contiguous id ranges, balanced by wall time per codeunit ----
    with tempfile.TemporaryDirectory() as d:
        p = os.path.join(d, 'j.xml')
        # wall time per codeunit = time to the next codeunit's start (run order, not id order); the last: its own time
        junit(p, 'hybrid', [(50010, '2026-11-01T04:00:00Z', 1, [('a', False)]),
                            (50030, '2026-11-01T04:00:10Z', 1, [('a', False)]),
                            (50020, '2026-11-01T04:00:40Z', 1, [('a', False)]),
                            (50040, '2026-11-01T04:00:50Z', 30, [('a', False)])])
        cost = cs.wall_costs(p)
        check('measure: cost is the time to the next start in run order', cost == {50010: 10, 50030: 30, 50020: 10, 50040: 30}, cost)
        starts = cs.cut(cost, 2, 50000)
        check('measure: two shards split the cost evenly, first starts at the range start', starts == [50000, 50040], starts)
        check('measure: one shard', cs.cut(cost, 1, 50000) == [50000])
        # a sharded run: the shards ran at the same time, so the next start is the next one in the same shard
        ps = os.path.join(d, 's.xml')
        junit(ps, 'hybrid', [(50010, '2026-11-01T04:00:00Z', 1, [('a', False)]),
                             (50030, '2026-11-01T04:00:05Z', 1, [('a', False)]),
                             (50020, '2026-11-01T04:00:20Z', 3, [('a', False)]),
                             (50040, '2026-11-01T04:00:25Z', 4, [('a', False)])])
        cost = cs.wall_costs(ps, cs.containers([50000, 50030], None, set()))
        check('measure: a sharded run is timed per shard', cost == {50010: 20, 50020: 3, 50030: 20, 50040: 4}, cost)
        # company codeunits ran in containers of their own at the same time as the normal shards, so they are timed
        # apart from the normal codeunits of their id range (the normal shard 50000.. ran 50010, then 50040)
        cost = cs.wall_costs(ps, cs.containers([50000], [0], {50020, 50030}))
        check('measure: company codeunits are timed in their own container', cost == {50010: 25, 50040: 4, 50030: 15, 50020: 3}, cost)
        conf = os.path.join(d, 'c.json')
        cs.main(['measure', '--junit', '27=' + p, '--junit', '29=' + p, '--shards', '2', '--shards-for', '27=3',
                 '--app', 'tests/main', '--file', conf])
        got = json.load(open(conf))['apps']['tests/main']
        check('measure: --shards-for gives one major its own shard count', got == {'27': [50000, 50030, 50040], '29': [50000, 50040]}, got)
        cs.main(['measure', '--junit', '27=' + p, '--max-minutes', str(31 / 60), '--app', 'tests/main', '--file', conf])
        got = json.load(open(conf))['apps']['tests/main']['27']
        check('measure: --max-minutes adds shards until each one fits the budget', got == [50000, 50030, 50040], got)
        cs.main(['measure', '--junit', '27=' + p, '--max-minutes', str(1 / 60), '--app', 'tests/main', '--file', conf])
        got = json.load(open(conf))['apps']['tests/main']['27']
        check('measure: a budget below one codeunit adds no shard that does not lower the largest', got == [50000, 50030, 50040], got)

    # ---- cut: never between two neighbour test codeunits of one file (they may share state, e.g. a setup codeunit) ----
    files = {50010: 'a.al', 50020: 'b.al', 50025: 'b.al', 50030: 'b.al', 50040: 'c.al'}
    joined = cs.joined(files)
    check('joined: an id whose neighbour below is in the same file', joined == {50025, 50030}, joined)
    cost = {50010: 10, 50020: 10, 50030: 10, 50040: 10}
    check('cut: without the rule the even cut is inside b.al', cs.cut(cost, 2, 50000) == [50000, 50030])
    starts = cs.cut(cost, 2, 50000, joined)
    check('cut: the boundary moves to an id that starts a file run', starts == [50000, 50040], starts)
    check('cut: no allowed boundary left, fewer shards', cs.cut({50020: 1, 50030: 1}, 2, 50000, joined) == [50000])
    check('boundary_ok: inside a file run is not', not cs.boundary_ok(50030, files) and not cs.boundary_ok(50026, files), files)
    check('boundary_ok: between files is', cs.boundary_ok(50020, files) and cs.boundary_ok(50031, files), files)
    marked = {50040: {50010}}  # a `// select-tests: needs` line: another file's codeunit runs in the same shard
    check('joined: every id up to a marked codeunit', cs.joined(files, marked) == {50020, 50025, 50030, 50040},
          cs.joined(files, marked))
    check('boundary_ok: not between a codeunit and the one it needs', not cs.boundary_ok(50020, files, marked))

    # ---- spans ----
    check('spans: intersect', cs.fmt(cs.intersect(cs.spans('50000..50099|50200..50299'), [(50050, 50249)]))
          == '50050..50099|50200..50249')
    check('spans: shard spans from starts', cs.shard_spans([50000, 50050, 50210]) == [(0, 50049), (50050, 50209), (50210, cs.TOP)])

    # ---- plan: full run ----
    full = {'mode': 'full', 'apps': {}}
    out = cs.plan(full, jobs, VERSIONS, SHARDS, 'push')
    m27 = out['27.5']['tests/main']
    check('plan full: three shards on 27', [s['n'] for s in m27] == ['1 of 3', '2 of 3', '3 of 3'], m27)
    check('plan full: shard ranges cut the job range', [s['range'] for s in m27]
          == ['50000..50049', '50050..50099|50200..50209', '50210..50299'], m27)
    check('plan full: unsharded app runs its full range in one shard',
          out['27.5']['tests/onprem'] == [{'n': '1 of 1', 'range': '60000..60099'}], out['27.5'])
    check('plan full: 29 has its own boundaries', [s['range'] for s in out['29.0']['tests/main']]
          == ['50000..50019', '50020..50099|50200..50299'], out['29.0'])
    out = cs.plan(full, jobs, {'include': [{'bc_version': '30.1'}]}, SHARDS, 'push')
    check('plan full: an unknown major uses the newest boundaries', len(out['30.1']['tests/main']) == 2, out)
    out = cs.plan(full, jobs, VERSIONS, SHARDS, 'pull_request')
    check('plan full on a pull request: nothing skipped', len(out['29.0']['tests/onprem']) == 1, out)

    # ---- plan: subset ----
    sel = sel_subset([50010, 50060], [60011])
    out = cs.plan(sel, jobs, VERSIONS, SHARDS, 'pull_request')
    m27 = out['27.5']['tests/main']
    check('plan subset: a small selection runs in one shard with the sentinel, not one shard per range',
          m27 == [{'n': '1 of 1', 'range': '50001,50010,50060'}], m27)
    check('plan subset: unsharded app keeps its selection',
          out['27.5']['tests/onprem'] == [{'n': '1 of 1', 'range': '60001,60011'}], out['27.5'])
    check('plan subset: the threshold is SINGLE_SHARD_MAX selected codeunits', cs.SINGLE_SHARD_MAX == 250, cs.SINGLE_SHARD_MAX)
    out = cs.plan(sel, jobs, VERSIONS, SHARDS, 'pull_request', single_max=1)
    m27 = out['27.5']['tests/main']
    check('plan subset above the threshold: only shards with a selected codeunit run, each with the sentinel',
          m27 == [{'n': '1 of 3', 'range': '50001,50010'}, {'n': '2 of 3', 'range': '50001,50060'}], m27)
    out = cs.plan(sel_subset([50010], [60011, 60012]), jobs, VERSIONS, SHARDS, 'pull_request', single_max=1)
    check('plan subset above the threshold: an unsharded app still runs one shard',
          out['27.5']['tests/onprem'] == [{'n': '1 of 1', 'range': '60001,60011,60012'}], out['27.5'])
    sel = sel_subset([50010], [], onprem_sentinel_only=True)
    out = cs.plan(sel, jobs, VERSIONS, SHARDS, 'pull_request')
    check('plan subset, pull request: an app with nothing affected is skipped', out['27.5']['tests/onprem'] == [], out)
    out = cs.plan(sel, jobs, VERSIONS, SHARDS, 'workflow_dispatch')
    check('plan subset, dispatch (CI batcher): an app with nothing affected is skipped too',
          out['27.5']['tests/onprem'] == [], out)
    sel = sel_subset([], [60011], main_sentinel_only=True)
    out = cs.plan(sel, jobs, VERSIONS, SHARDS, 'workflow_dispatch')
    check('plan subset, dispatch: a sharded app with only its sentinel starts no shard', out['27.5']['tests/main'] == [],
          out['27.5'])
    sel = {'mode': 'subset', 'apps': {'tests/main': {'codeunits': [{'id': 50060}], 'sentinel': False}}}
    out = cs.plan(sel, jobs, VERSIONS, SHARDS, 'pull_request')
    check('plan subset: an app missing from the selection runs its full range',
          out['27.5']['tests/onprem'] == [{'n': '1 of 1', 'range': '60000..60099'}], out)
    check('plan subset: no sentinel known, the shard runs only its ids',
          out['27.5']['tests/main'] == [{'n': '1 of 1', 'range': '50060'}], out)

    # ---- company codeunits (issue 1919) ----
    with tempfile.TemporaryDirectory() as d:
        app, fix = os.path.join(d, 'tests', 'main'), os.path.join(d, 'tests', 'fixture')
        os.makedirs(app)
        os.makedirs(fix)
        files = {
            os.path.join(app, 'a.al'): '''
codeunit 50010 "T Copy" { Subtype = Test; [Test] procedure T() begin CopyCompany('A', 'B'); end; }
codeunit 50011 "T Lock" { Subtype = Test; [Test] procedure T() var C: Record Company; begin C.LockTable(); end; }
codeunit 50012 "T Read" { Subtype = Test; [Test] procedure T() var C: Record Company; begin C.FindFirst(); end; }
codeunit 50013 "T Temp" { Subtype = Test; [Test] procedure T() var C: Record Company temporary; begin C.Insert(); end; }
codeunit 50014 "T Via Helper" { Subtype = Test; [Test] procedure T() var H: Codeunit "Fx Helper"; begin H.Run(); end; }
codeunit 50015 "T Via Report" { Subtype = Test; [Test] procedure T() begin Report.Run(Report::"Copy Company"); end; }
codeunit 50016 "T Comment" { Subtype = Test; [Test] procedure T() begin // CopyCompany('A', 'B');
end; }
codeunit 50017 "T Delete" { Subtype = Test; [Test] procedure T() var "My Co": Record "Company"; begin "My Co".Delete(true); end; }
''',
            os.path.join(fix, 'h.al'): '''
codeunit 50900 "Fx Helper" { trigger OnRun() var I: Codeunit "Fx Inner"; begin I.Run(); end; }
codeunit 50901 "Fx Inner" { trigger OnRun() var C: Record Company; begin C.Rename('X'); end; }
codeunit 50902 "Fx Not A Test" { Subtype = Test; [Test] procedure T() begin CopyCompany('A', 'B'); end; }
''',
            # A must-not-compile case whose braces never close (as 5019 and 5020): parse_al gives it no text, and
            # company_codeunits must skip it rather than fail.
            os.path.join(fix, 'open.al'): '''
table 50950 "Fx Open" { fields { field(1; Id; Integer) { } } var X: Integer; fieldgroups { A ( B;
'''}
        for path, text in files.items():
            Path(path).write_text(text)
        got = sorted(cs.company_codeunits([app], os.path.join(d, 'tests')))
        check('company: CopyCompany, a Company write or lock, the Copy Company report, and helpers of tests/ at any depth',
              got == [50010, 50011, 50014, 50015, 50017], got)
        check('company: only test codeunits of the apps given', 50902 not in got, got)
    check('company: subtract ids from spans', cs.subtract(cs.spans('50000..50099|50200..50299'), [50000, 50050, 50299, 60000])
          == [(50001, 50049), (50051, 50099), (50200, 50298)])
    comp = {'tests/main': {50010, 50060, 50240}}
    cshards = dict(SHARDS, company={'tests/main': {'27': [0, 50100]}})
    out = cs.plan({'mode': 'full', 'apps': {}}, jobs, VERSIONS, cshards, 'push', company=comp)
    m27 = out['27.5']['tests/main']
    check('plan full + company: company codeunits leave the normal shards and run in their own',
          m27 == [{'n': '1 of 3', 'range': '50000..50009|50011..50049'}, {'n': '2 of 3', 'range': '50050..50059|50061..50099|50200..50209'},
                  {'n': '3 of 3', 'range': '50210..50239|50241..50299'},
                  {'n': 'company 1 of 2', 'range': '50010,50060'}, {'n': 'company 2 of 2', 'range': '50240'}], m27)
    out = cs.plan({'mode': 'full', 'apps': {}}, jobs, VERSIONS, SHARDS, 'push', company=comp)
    check('plan full + company: an app without company boundaries runs them in one company shard',
          out['29.0']['tests/main'][-1] == {'n': 'company 1 of 1', 'range': '50010,50060,50240'}, out['29.0'])
    out = cs.plan(sel_subset([50010, 50020], [60011]), jobs, VERSIONS, cshards, 'pull_request', company=comp)
    check('plan subset + company: a selected company codeunit runs in its company shard, the rest as before',
          out['27.5']['tests/main'] == [{'n': '1 of 1', 'range': '50001,50020'}, {'n': 'company 1 of 2', 'range': '50010'}],
          out['27.5'])
    out = cs.plan(sel_subset([50240], [60011]), jobs, VERSIONS, cshards, 'pull_request', company=comp)
    check('plan subset + company: only company codeunits selected: the sentinel joins the company shard',
          out['27.5']['tests/main'] == [{'n': 'company 2 of 2', 'range': '50001,50240'}], out['27.5'])

    # ---- merge ----
    with tempfile.TemporaryDirectory() as d:
        a, b, rerun, o = (os.path.join(d, x) for x in ('a.xml', 'b.xml', 'r.xml', 'o.xml'))
        junit(a, 'hybrid', [(50020, '2026-11-01T04:00:00Z', 1, [('x', False)]), (50010, '2026-11-01T04:00:01Z', 1, [('y', False)])])
        junit(b, 'hybrid', [(50060, '2026-11-01T04:00:00Z', 1, [('z', True), ('w', False)])])
        junit(rerun, 'hybrid', [(50060, '2026-11-01T05:00:00Z', 1, [('z', False), ('w', False)])])
        cs.merge([a, b], o)
        r = ET.parse(o).getroot()
        check('merge: every suite, shard order kept', [s.get('name') for s in r.findall('testsuite')]
              == ['Codeunit 50020', 'Codeunit 50010', 'Codeunit 50060'], ET.tostring(r)[:300])
        check('merge: totals summed', (r.get('tests'), r.get('failures'), r.get('name')) == ('4', '1', 'hybrid'), r.attrib)
        cs.merge([o, rerun], o)
        r = ET.parse(o).getroot()
        check('merge: a later file (re-run shard) replaces a codeunit, in place',
              [s.get('name') for s in r.findall('testsuite')] == ['Codeunit 50020', 'Codeunit 50010', 'Codeunit 50060']
              and r.get('failures') == '0' and r.get('tests') == '4', ET.tostring(r)[:400])

    # ---- the real files ----
    real = cs.parse_ci((HERE.parent / 'workflows' / 'ci.yml').read_text())
    conf = json.loads((HERE.parent / 'ci-shards.json').read_text())
    keys = {j['key'] for j in real}
    check('real ci.yml: every test job reads the subset', all(j['key'] for j in real), real)
    check('real ci-shards.json: every sharded app is a test job of ci.yml', set(conf['apps']) <= keys, (conf['apps'].keys(), keys))
    check('real ci-shards.json: every app with company shards is a test job of ci.yml', set(conf.get('company', {})) <= keys,
          conf.get('company'))
    root = HERE.parent.parent
    company = {j['key']: set(cs.company_codeunits([str(root / a) for a in j['test_app_dirs']], str(root / 'tests'))) for j in real}
    known = {68392, 68394, 80287, 80288, 80289, 80290, 80291, 92173, 92177, 92179, 92180}  # failed at random in CI (issue 1919)
    check('real: the company codeunits that failed at random are found', known <= company.get('tests/al-language', set()),
          sorted(known - company.get('tests/al-language', set())))
    for app, majors in conf['apps'].items():
        app_dirs = next(j['test_app_dirs'] for j in real if j['key'] == app)
        files = cs.test_files([str(root / a) for a in app_dirs], str(root / 'tests'))
        normal = {i: f for i, f in files.items() if i not in company[app]}
        only_c = {i: f for i, f in files.items() if i in company[app]}
        marked = cs.marked_needs(files)
        bad = ['%s %s normal %d' % (app, m, b) for m, starts in majors.items() for b in starts[1:] if not cs.boundary_ok(b, normal, marked)]
        bad += ['%s %s company %d' % (app, m, b) for m, starts in conf.get('company', {}).get(app, {}).items()
                for b in starts[1:] if not cs.boundary_ok(b, only_c, marked)]
        check('real ci-shards.json: no boundary splits test codeunits that may depend on each other', not bad, bad)
    out = cs.plan({'mode': 'full', 'apps': {}}, real, {'include': [{'bc_version': '27.5'}, {'bc_version': '28.5'},
                                                                    {'bc_version': '29.0'}]}, conf, 'push', company=company)
    check('real: a full run puts each company codeunit in a company shard only',
          all((s['n'].startswith('company ')) == bool(set(i for lo, hi in cs.spans(s['range']) for i in company[j['key']] if lo <= i <= hi))
              for v in out for j in real for s in out[v][j['key']]), out)
    check('real: a full run covers each job range exactly',
          all(cs.norm(cs.spans('|'.join(s['range'] for s in out[v][j['key']]))) == cs.norm(cs.spans(j['range']))
              for v in out for j in real), out)
    ci_text = (HERE.parent / 'workflows' / 'ci.yml').read_text()
    callers = ci_text.count('uses: ./.github/workflows/bc-leg.yml')
    check('real ci.yml: every test job calls the local leg workflow and passes its shards',
          callers == len({j['job'] for j in real})
          and ci_text.count("shards:               ${{ toJson(fromJson(needs.prepare.outputs.shards)[matrix.bc_version]")
          + ci_text.count("shards:               ${{ toJson(fromJson(needs.prepare.outputs.shards)[matrix.leg.bc_version][matrix.set.app])") == callers,
          'uses/shards lines')
    # The required check of a leg: `test` is skipped only when the leg has no shard, and only by its own `if` (a skipped caller
    # job reports a name without the version, and the required check never arrives).
    leg_text = (HERE.parent / 'workflows' / 'bc-leg.yml').read_text()
    check('real bc-leg.yml: the job test runs whenever a shard is planned',
          leg_text.count("  test:\n    needs: [slim_check, list_slim_results, shard]\n    if: ${{ always() && inputs.shards != '[]' }}\n") == 1)
    for job in ('test', 'test-onprem', 'test-onprem-dotnet'):
        body = ci_text.split('\n  %s:\n' % job)[1].split('\n    uses:')[0]
        check('real ci.yml: the required leg %s is not skipped as a whole when it has no shard' % job, 'outputs.shards' not in body, body)
    # GitHub copies the called workflows into every calling job and refuses the whole run at a size limit ("Maximum object
    # size exceeded", no job starts). Measured: 19 callers run (run 51539195841), 26 do not (run 51584119262).
    check('real ci.yml: at most 19 jobs call bc-leg.yml (a new test app with other settings is a matrix row, see test-geturl)',
          callers <= 19, callers)

    # ---- ranges (the nightly Windows corpus shards) ----
    rconf = {'apps': {'tests/al-language': {'27': [50000, 60000, 70000, 80000], '28': [50000, 69519, 84650]}}}
    r28 = [{'n': '%d of 3' % (i + 1), 'range': x} for i, x in enumerate(['0..69518', '69519..84649', '84650..2147483647'])]
    check('ranges: major 28 gives its three shards', [dict(n=s['n'], range=cs.fmt([sp])) for s, sp in zip(r28, cs.app_spans(rconf, 'tests/al-language', '28'))] == r28)
    check('ranges: an unlisted major takes the newest major', len(cs.app_spans(rconf, 'tests/al-language', '29')) == 3)
    check('ranges: an app without entry is one span', cs.app_spans(rconf, 'tests/other', '28') == [(0, cs.TOP)])
    real_sp = cs.app_spans(json.loads((HERE.parent / 'ci-shards.json').read_text()), 'tests/al-language', '28')
    check('real: the shards of the nightly cover every id once',
          real_sp[0][0] == 0 and real_sp[-1][1] == cs.TOP and all(real_sp[i][1] + 1 == real_sp[i + 1][0] for i in range(len(real_sp) - 1)), real_sp)

    # ---- merge-nightly-results.py ----
    mspec = importlib.util.spec_from_file_location('merge_nightly', HERE / 'merge-nightly-results.py')
    mn = importlib.util.module_from_spec(mspec)
    mspec.loader.exec_module(mn)
    with tempfile.TemporaryDirectory() as d:
        d = Path(d)
        def put(rel, text):
            f = d / 'parts' / rel
            f.parent.mkdir(parents=True, exist_ok=True)
            f.write_text(text)
        put('nightly-windows-part-corpus-shard2-bc28.4-1/xunit-al-language-shard2.xml', '<assemblies><assembly name="60000 B"/></assemblies>')
        put('nightly-windows-part-corpus-shard1-bc28.4-1/xunit-al-language-shard1.xml', '<assemblies><assembly name="50000 A"/></assemblies>')
        put('nightly-windows-part-corpus-shard1-bc28.4-1/xunit-al-language-onprem-shard1.xml', '<assemblies><assembly name="61200 O"/></assemblies>')
        put('nightly-windows-part-corpus-shard1-bc28.4-1/environment.json', '{"shard": 1}')
        put('nightly-windows-part-corpus-shard2-bc28.4-1/environment.json', '{"shard": 2}')
        put('nightly-windows-part-isolation-bc28.4-1/xunit-isolation-function.xml', '<assemblies/>')
        put('nightly-windows-part-isolation-bc28.4-1/test-results/isolation-probe.md', 'rows')
        rc = mn.main(['--parts', str(d / 'parts'), '--out', str(d / 'out')])
        names = lambda f: [a.get('name') for a in ET.parse(d / 'out' / f).getroot().iter('assembly')]
        check('merge-nightly: exits 0', rc == 0, rc)
        check('merge-nightly: shards merged in shard order under the old name', names('xunit-al-language.xml') == ['50000 A', '60000 B'], names('xunit-al-language.xml'))
        check('merge-nightly: onprem file keeps its name', names('xunit-al-language-onprem.xml') == ['61200 O'])
        check('merge-nightly: isolation files and test-results keep their paths',
              (d / 'out' / 'xunit-isolation-function.xml').exists() and (d / 'out' / 'test-results' / 'isolation-probe.md').exists())
        check('merge-nightly: environment.json is the first shard\'s, no shard file is left over',
              (d / 'out' / 'environment.json').read_text() == '{"shard": 1}' and not list((d / 'out').glob('*-shard*')))

    # ---- unit shards: units packed by time, ids by unit, seeds only for slim units ----
    check('unit_of: first folder below the app', cs.unit_of('tests/main/record/a.al', 'tests/main') == 'record')
    check('unit_of: two folders for datatypes and objects', cs.unit_of('tests/main/datatypes/page/x/a.al', 'tests/main') == 'datatypes/page')
    check('unit_of: a file straight in datatypes is the unit datatypes', cs.unit_of('tests/main/datatypes/a.al', 'tests/main') == 'datatypes')
    check('unit_of: a file in the app folder', cs.unit_of('tests/main/a.al', 'tests/main') == '(root)')
    check('pack: largest unit first into the lightest shard, ties by name',
          cs.pack({'a': 5, 'b': 4, 'c': 3, 'd': 3, 'e': 1}, 2) == [['a', 'd'], ['b', 'c', 'e']], cs.pack({'a': 5, 'b': 4, 'c': 3, 'd': 3, 'e': 1}, 2))
    check('pack: a unit with no cost still gets a shard slot', cs.pack({'a': 0, 'b': 0}, 2) == [['a'], ['b']])
    check('pack: no more shards than units', cs.pack({'a': 1}, 3) == [['a']])
    units = {'tests/main': {'a': {50010: 'f1', 50020: 'f2'}, 'b': {50030: 'f3'}, 'c': {50060: 'f4'}}}
    uconf = {'apps': SHARDS['apps'], 'units': {'tests/main': {'27': [['a', 'c'], ['b']], '29': [['a', 'b', 'c']]}}}
    out = cs.plan(full, jobs, VERSIONS, uconf, 'push', units=units, slim={'tests/main': {'a', 'c'}})
    m27 = out['27.5']['tests/main']
    check('unit plan: a shard runs the ids of its units, not a range', [s['range'] for s in m27] == ['50010|50020|50060', '50030'], m27)
    check('unit plan: names count the unit shards', [s['n'] for s in m27] == ['1 of 2', '2 of 2'], m27)
    check('unit plan: seeds only for a shard whose units are all slim',
          'seeds' in m27[0] and 'seeds' not in m27[1], m27)
    check('unit plan: the seeds are the test files of the shard units',
          json.loads(base64.b64decode(m27[0]['seeds'])) == ['f1', 'f2', 'f4'], m27[0])
    check('unit plan: one shard on 29', [s['range'] for s in out['29.0']['tests/main']] == ['50010|50020|50030|50060'], out['29.0'])
    check('unit plan: an app without units keeps its range', out['27.5']['tests/onprem'] == [{'n': '1 of 1', 'range': '60000..60099'}], out['27.5'])
    out = cs.plan(full, jobs, VERSIONS, uconf, 'push', units=units)
    check('unit plan: no slim set, no seeds', all('seeds' not in s for s in out['27.5']['tests/main']), out['27.5'])
    units2 = {'tests/main': dict(units['tests/main'], d={50070: 'f5'})}
    out = cs.plan(full, jobs, VERSIONS, uconf, 'push', units=units2)
    check('unit plan: a new unit joins the shard with the fewest units', [s['range'] for s in out['27.5']['tests/main']] == ['50010|50020|50060', '50030|50070'], out['27.5'])
    aconf = dict(uconf, units_apart={'tests/main': ['b', 'x']})  # x: not in the tree, ignored
    out = cs.plan(full, jobs, VERSIONS, aconf, 'push', units=units2)
    check('unit plan: a unit apart runs in the last shard alone, the others keep theirs',
          [s['range'] for s in out['27.5']['tests/main']] == ['50010|50020|50060|50070', '50030'], out['27.5'])
    check('unit plan: the shards count the shard apart', [s['n'] for s in out['27.5']['tests/main']] == ['1 of 2', '2 of 2'], out['27.5'])
    check('unit plan: on 29 the packed shard is followed by the shard apart',
          [s['range'] for s in out['29.0']['tests/main']] == ['50010|50020|50060|50070', '50030'], out['29.0'])
    sel = sel_subset([50010, 50020], [])
    out = cs.plan(sel, jobs, VERSIONS, uconf, 'pull_request', units=units2, slim={'tests/main': {'a', 'b', 'c', 'd'}})
    m27 = out['27.5']['tests/main']
    check('unit plan: a one-chapter pull request runs one shard, with the sentinel and no seeds',
          m27 == [{'n': '1 of 1', 'range': '50001,50010,50020'}], m27)
    sel = sel_subset([50010, 50030], [])
    m27 = cs.plan(sel, jobs, VERSIONS, uconf, 'pull_request', units=units2)['27.5']['tests/main']
    check('unit plan: two chapters of two shards still run in one small subset shard', m27 == [{'n': '1 of 1', 'range': '50001,50010,50030'}], m27)

    # ---- measure-units and units on a small tree ----
    with tempfile.TemporaryDirectory() as d:
        cwd = os.getcwd()
        os.chdir(d)
        cs._company_objects.cache_clear()
        try:
            for i, (folder, cu) in enumerate([('record', 50010), ('record', 50020), ('events', 50030), ('datatypes/page', 50040), ('datatypes/page/deep', 50050)]):
                f = Path('tests/main') / folder / ('t%d.al' % i)
                f.parent.mkdir(parents=True, exist_ok=True)
                f.write_text('codeunit %d "T%d"\n{\n    Subtype = Test;\n}\n' % (cu, i))
            got = cs.unit_tests('tests/main')
            check('unit_tests: test codeunits by unit', {u: sorted(i) for u, i in got.items()} == {'record': [50010, 50020], 'events': [50030], 'datatypes/page': [50040, 50050]}, got)
            p = os.path.join(d, 'j.xml')
            junit(p, 'x', [(50010, '2026-11-01T04:00:00Z', 1, [('a', False)]), (50030, '2026-11-01T04:00:30Z', 1, [('a', False)]),
                           (50020, '2026-11-01T04:00:40Z', 1, [('a', False)]), (50040, '2026-11-01T04:00:50Z', 1, [('a', False)]),
                           (50050, '2026-11-01T04:01:00Z', 1, [('a', False)])])
            conf = os.path.join(d, 'c.json')
            cs.main(['measure-units', '--junit', '27=' + p, '--junit', '29=' + p, '--shards', '2', '--shards-for', '29=1', '--app', 'tests/main',
                     '--source', 'test', '--file', conf])
            got = json.load(open(conf))
            check('measure-units: 29 is one shard of all units', got['units']['tests/main']['29'] == [['datatypes/page', 'events', 'record']], got)
            check('measure-units: 27 is two shards, every unit once', sorted(u for g in got['units']['tests/main']['27'] for u in g) == ['datatypes/page', 'events', 'record'] and len(got['units']['tests/main']['27']) == 2, got)
            check('measure-units: the source is kept', got['units_source']['tests/main'] == 'test', got)
            conf2 = os.path.join(d, 'c2.json')
            json.dump({'units_apart': {'tests/main': ['events']}}, open(conf2, 'w'))
            cs.main(['measure-units', '--junit', '27=' + p, '--shards', '2', '--app', 'tests/main', '--file', conf2])
            got = json.load(open(conf2))
            check('measure-units: a unit apart is left out of the packing and the entry is kept',
                  sorted(u for g in got['units']['tests/main']['27'] for u in g) == ['datatypes/page', 'record']
                  and got['units_apart'] == {'tests/main': ['events']}, got)
            # a run in unit shards: each container held chapters, not one id span, so it is timed per chapter set
            used = {'units': {'tests/main': {'27': [['record'], ['datatypes/page', 'events']]}}}
            cost = cs.wall_costs(p, cs.run_containers(used, 'tests/main', '27', set()))
            check('measure: a run in unit shards is timed per unit shard', cost == {50010: 40, 50020: 1, 50030: 20, 50040: 10, 50050: 1}, cost)
            cost = cs.wall_costs(p, cs.run_containers(dict(used, company={'tests/main': {'27': [0]}}), 'tests/main', '27', {50020, 50040}))
            check('measure: company codeunits of a run in unit shards are timed in their own container',
                  cost == {50010: 1, 50030: 30, 50050: 1, 50020: 10, 50040: 1}, cost)
            check('measure: a major the run did not shard has one timeline', cs.run_containers({}, 'tests/main', '27', set()) is None)
        finally:
            os.chdir(cwd)
            cs._company_objects.cache_clear()

    # ---- unit shards: the rule that says "this unit needs the whole app" follows from the kind of run ----
    with tempfile.TemporaryDirectory() as d:
        cwd = os.getcwd()
        os.chdir(d)
        try:
            def al(folder, name, text):
                f = Path('tests/al-language') / folder / name
                f.parent.mkdir(parents=True, exist_ok=True)
                f.write_text(text)

            def cu(i, name, body='', head='Subtype = Test;'):
                return 'codeunit %d "%s"\n{\n    %s\n    procedure P()\n    begin\n        %s\n    end;\n}\n' % (i, name, head, body)

            al('plain', 'a.al', cu(50010, 'Plain'))
            # the listing read is in another object of a file the test brings
            al('neighbour', 'b.al', cu(50020, 'Caller', '"Helper".Run();'))
            al('neighbour', 'h.al', cu(70001, 'Helper', '', '') + cu(70002, 'Other', 'AllObj.FindFirst();', ''))
            al('direct', 'c.al', cu(50030, 'Reader', 'AllObj.FindFirst();'))
            al('source', 'd.al', cu(50040, 'Opens', '"Field Page".Run();'))
            al('source', 'p.al', 'page 70003 "Field Page"\n{\n    SourceTable = Field;\n}\n')
            for i in range(20):
                al('rest', 'r%d.al' % i, cu(71000 + i, 'Rest %d' % i, '', ''))
            units = cs.unit_tests('tests/al-language')
            got = cs.slim_units('tests/al-language', units, whole_files=False)
            check('slim units, pull request: asked per object', got == {'plain', 'neighbour'}, got)
            got = cs.slim_units('tests/al-language', units, whole_files=True)
            check('slim units, full master run: asked per file, a page on a listing counts too', got == {'plain'}, got)

            Path('ci.yml').write_text(CI)
            Path('c.json').write_text(json.dumps({'apps': {}, 'units': {'tests/main': {'27': [['a']]}}}))
            real, asked = cs.slim_units, []
            cs.slim_units = lambda app, units, whole_files: asked.append(whole_files) or set()
            try:
                for event in ('pull_request', 'schedule', 'workflow_dispatch'):
                    cs.main(['plan', '--ci-yml', 'ci.yml', '--versions', json.dumps(VERSIONS), '--file', 'c.json', '--event', event])
            finally:
                cs.slim_units = real
            check('plan: only a pull request run asks per object', asked == [False, True, True], asked)
        finally:
            os.chdir(cwd)

    if FAILED:
        raise SystemExit('%d check(s) failed: %s' % (len(FAILED), FAILED))
    print('self-test OK')


main()
