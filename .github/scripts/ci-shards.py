#!/usr/bin/env python3
"""Split a CI leg's test codeunits into shards, each run in a BC container of its own, and merge the shards' JUnit.

    ci-shards.py measure --junit MAJOR=FILE ... --shards N [--shards-for MAJOR=N] [--sharded-by FILE] --app DIR [--range-start ID] [--source TEXT] --file FILE
    ci-shards.py plan --ci-yml FILE --versions JSON --file FILE --event NAME [--selection FILE] [--github]
    ci-shards.py ranges --file FILE --app DIR --major N
    ci-shards.py merge --out FILE IN ...
    ci-shards.py company --app DIR ...

WHY. The "Run AL tests" step of the al-language legs ran about 53 minutes in one container (master run 41270764562:
3051 s on 27.5, 2494 s on 28.5, 3175 s on 29.0), and the run waited for the slowest leg. The codeunits are independent
of each other's order (bc-linux runs them in an order that is not fixed), so a leg can run them in N containers at once
and merge the results. Each container still compiles and publishes every app, so a shard costs about 9 to 12 minutes of
setup: more shards are not free (CONTRIBUTING.md, "Shards in CI").

measure: reads the al-language JUnit file of a full run per BC major and writes, per major, the first codeunit id of
each shard to FILE (.github/ci-shards.json). A shard is a contiguous id range, so a new codeunit falls into the shard of
its neighbours and the shards need no edit when tests are added. The ranges are balanced by wall time per codeunit:
the time from its start to the next codeunit's start in run order (the JUnit timestamps), which includes the runner's
cost per codeunit that the testsuite time leaves out. Rerun it when the shards drift apart (the run summary of each
shard shows its time).

plan: the shards each leg of a run runs, as the job output `shards`: {bc_version: {test app dir: [{"n": "1 of 3",
"range": codeunit_range}]}}. An app without entry in FILE runs as one shard. A full run gives each shard its id range,
cut down to the job's codeunit_range. A subset run (select-tests.py --json, its `selection`) with at most
SINGLE_SHARD_MAX selected codeunits in an app runs them in one shard, plus the app's sentinel. A larger selection gives
each shard the selected codeunits of its range plus the sentinel; a shard with no selected codeunit does not run. An
app whose selection is its sentinel only (nothing in it is affected) gets no shard at all, and its leg reports success
without starting BC. This holds for a pull request and for a dispatched subset run (select_codeunits, the CI batcher)
alike.

ranges: the shards of one app on one BC major as [{"n": "1 of 2", "range": "0..69518|...", "i": 1}, ...] followed by the
company shards ({"n": "company 1 of 2", "range": "67221,67947,...", "i": 3}, ...): the same shards `plan` gives a full run.
"range" is a span list (see spans), "i" numbers the shards from 1. The nightly Windows workflow (nightly-windows.yml)
runs its corpus in these shards.

COMPANY SHARDS (issue 1919). A test codeunit that copies, creates, renames, deletes or locks a company (COMPANY_OP,
directly or through any object of tests/ it names) runs in a "company" shard of its own, never beside the other
codeunits. Why: company operations create or drop a table per table of the app in one transaction (100 to 600 s
each in CI). They failed at random with "Transaction was rolled back by the server", "An unexpected error occurred
after a database command was cancelled" and "a record in table 'Company' is being updated in a transaction done by
another session", and they made up half of each leg's test time (70 to 85 of 130 to 147 minutes in master run
47311509807), which pushed the shards holding them to the 100-minute job limit. A shard runs one test session at a
time, so the other session is a session left over in the same container: a background session an earlier codeunit
started (StartSession, background tasks), or the server session of a codeunit the runner's 10-minute watchdog gave
up on, which keeps the Company row locked until the server stops it. The company shards are found from the source on
every run, so a new company test cannot land in a normal shard; their boundaries are under "company" in FILE.

company: prints the company codeunits of the test apps given, one "id<TAB>name<TAB>file" per line.

merge: merges JUnit files into one, in the order given. A codeunit that appears again in a later file (the shard of a
re-run) replaces the earlier result in place. The totals are summed again.
"""
import argparse
import datetime
import functools
import importlib.util
import json
import os
import re
import sys
import xml.etree.ElementTree as ET

TOP = 2 ** 31 - 1

# A subset run puts an app's selected codeunits into ONE shard while there are at most this many (sentinel not
# counted); above it, each shard range with a selected codeunit runs, as in a full run. WHY 250: a shard container
# costs 9 to 14 minutes before its first test (compile, publish, BC boot; probe pull request run 41800358788: jobs of 12
# to 14 minutes with 0.3 to 0.5 minutes of tests), and a codeunit costs about 1.2 s on 27.5 (3435 s for 2869 codeunits,
# run 41193457271; 28.5 and 29.0 are faster). 250 codeunits are about 5 minutes of tests, so one shard ends in about
# 15 minutes, like the OnPrem and TestLibraries legs of the same run. A second shard would save at most 2.5 minutes of
# wall time and cost a whole container (about 10 runner minutes) plus a place in the queue for the account's 20
# concurrent jobs, which is where a subset run spends most of its wall time.
SINGLE_SHARD_MAX = 250
HERE = os.path.dirname(os.path.abspath(__file__))


def _select_tests():
    spec = importlib.util.spec_from_file_location('select_tests', os.path.join(HERE, 'select-tests.py'))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def parse_ci(text):
    """The test jobs of ci.yml as select-tests.py reads them: [{job, test_app_dirs, range, key}]."""
    return _select_tests().parse_ci(text)


# ---------- company codeunits ----------

# An object runs a company operation when its code calls CopyCompany, runs the Copy Company report, or inserts,
# modifies, renames, deletes or locks a Record Company variable that is not temporary.
COMPANY_DIRECT = re.compile(r'\bCopyCompany\s*\(|\bReport\s*::\s*(?:"Copy Company"|357\b)|\bReport\s+"Copy Company"', re.I)
COMPANY_VAR = re.compile(r'(\w+|"[^"]+")\s*:\s*Record\s+(?:"Company"|Company)\s*(?!temporary)[;)]', re.I)
COMPANY_WRITE = r'(?<![\w"])%s\s*\.\s*(?:Insert|Modify|ModifyAll|Rename|Delete|DeleteAll|LockTable)\s*\('


def company_op(text):
    if COMPANY_DIRECT.search(text):
        return True
    return any(re.search(COMPANY_WRITE % re.escape(v), text, re.I) for v in set(COMPANY_VAR.findall(text)))


def _al_objects(root):
    st = _select_tests()
    objs = []
    for d, _, files in os.walk(root):
        for f in sorted(files):
            if f.endswith('.al'):
                path = os.path.join(d, f)
                with open(path, encoding='utf-8-sig', errors='replace') as fh:
                    objs += [o for o in st.parse_al(path, fh.read()) if o.kind and o.name]
    return objs


@functools.lru_cache(maxsize=None)
def _company_objects(tests_root):
    """The objects of tests_root and the names of those that run a company operation, directly or through others."""
    objs = _al_objects(tests_root)
    hot = {o.name for o in objs if company_op(o.text)}
    grown = True
    while grown:
        grown = False
        for o in objs:
            if o.name not in hot and o.tokens & hot:
                hot.add(o.name)
                grown = True
    return objs, hot


def company_codeunits(app_dirs, tests_root='tests'):
    """{id: (name, file)} of the test codeunits in app_dirs that run a company operation themselves or through an
    object of tests_root they name (by name, as select-tests.py reads a use), at any depth."""
    objs, hot = _company_objects(os.path.normpath(tests_root))
    dirs = [os.path.normpath(a) + os.sep for a in app_dirs]
    return {int(o.id): (o.name, o.path) for o in objs
            if o.subtype == 'test' and o.id and o.name in hot and any(os.path.normpath(o.path).startswith(x) for x in dirs)}


# ---------- id spans ----------

def spans(expr):
    out = []
    for part in (expr or '').replace('|', ',').split(','):
        part = part.strip()
        if part:
            lo, _, hi = part.partition('..')
            out.append((int(lo), int(hi or lo)))
    return out


def norm(sp):
    out = []
    for lo, hi in sorted(sp):
        if out and lo <= out[-1][1] + 1:
            out[-1] = (out[-1][0], max(out[-1][1], hi))
        else:
            out.append((lo, hi))
    return out


def intersect(a, b):
    return [(max(x, y), min(p, q)) for x, p in a for y, q in b if max(x, y) <= min(p, q)]


def subtract(sp, ids):
    """The spans sp without the ids."""
    out = []
    for lo, hi in norm(sp):
        for i in sorted(x for x in set(ids) if lo <= x <= hi):
            if lo < i:
                out.append((lo, i - 1))
            lo = i + 1
        if lo <= hi:
            out.append((lo, hi))
    return out


def fmt(sp):
    return '|'.join(str(lo) if lo == hi else '%d..%d' % (lo, hi) for lo, hi in sp)


def shard_spans(starts):
    """Shard i covers starts[i] up to the next start; the first reaches down to 0 and the last up to TOP."""
    return [(0 if i == 0 else s, (starts[i + 1] - 1) if i + 1 < len(starts) else TOP) for i, s in enumerate(starts)]


# ---------- measure ----------

def _ts(text):
    return datetime.datetime.fromisoformat(text.replace('Z', '+00:00')).timestamp()


def wall_costs(path, groups=None):
    """{codeunit id: seconds}: time from its start to the next codeunit's start, in run order. For the merged JUnit of a
    sharded run, `groups` are the shard spans that run used: the shards ran at the same time, so the next start is
    taken within the codeunit's own shard."""
    groups = groups or [(0, TOP)]
    cost = {}
    for lo, hi in groups:
        for cu, c in _wall_costs(path, lo, hi).items():
            cost[cu] = cost.get(cu, 0) + c
    return cost


def _wall_costs(path, lo, hi):
    rows = []
    for i, s in enumerate(ET.parse(path).getroot().iter('testsuite')):
        name = (s.get('name') or '').split()
        if len(name) == 2 and name[0] == 'Codeunit' and name[1].isdigit() and s.get('timestamp'):
            if lo <= int(name[1]) <= hi:
                rows.append((_ts(s.get('timestamp')), i, int(name[1]), float(s.get('time') or 0)))
    rows.sort()
    cost = {}
    for k, (t, _, cu, own) in enumerate(rows):
        c = rows[k + 1][0] - t if k + 1 < len(rows) else own
        cost[cu] = cost.get(cu, 0) + c
    return cost


def cut(cost, n, start):
    """The first codeunit id of each of n contiguous shards, balanced by cost; the first shard starts at `start`."""
    ids = sorted(cost)
    total = sum(cost.values())
    before, acc = [], 0
    for i in ids:
        before.append(acc)
        acc += cost[i]
    starts = [start]
    for k in range(1, n):
        target = total * k / n
        cands = [j for j, i in enumerate(ids) if i > starts[-1]]
        if not cands:
            break
        j = min(cands, key=lambda j: abs(before[j] - target))
        starts.append(ids[j])
    return starts


# ---------- plan ----------

def app_spans(conf, app, major):
    """The shard id spans of one test app on one BC major: the major's entry in the file, else the newest major's, else one span."""
    starts = _starts(conf.get('apps', {}).get(app, {}), major)
    return shard_spans(starts) if starts else [(0, TOP)]


def plan(sel, jobs, versions, conf, event, single_max=SINGLE_SHARD_MAX, company=None):
    """company: {test app key: set of company codeunit ids} (company_codeunits); they run in the app's company shards
    (boundaries conf["company"][key][major], one shard when the app has none) and in no other shard."""
    out = {}
    subset = (sel or {}).get('mode') == 'subset'
    for v in versions.get('include', []):
        bc = v['bc_version']
        major = bc.split('.')[0]
        legs = out.setdefault(bc, {})
        for j in jobs:
            key = j['key'] or j['test_app_dirs'][0]
            job_range = spans(j['range'])
            sp = app_spans(conf, key, major)
            n = len(sp)
            csp = shard_spans(_starts(conf.get('company', {}).get(key, {}), major) or [0])
            cids = sorted(i for i in (company or {}).get(key, ()) if intersect(job_range, [(i, i)]))
            entry = sel['apps'].get(key) if subset else None
            shards = []
            if entry is None:
                shards = _full_shards(job_range, sp, cids, csp)
            elif entry.get('sentinel'):
                shards = []  # nothing in this app is affected: the leg reports success without starting BC
            else:
                cus = entry.get('codeunits', [])
                sentinels = sorted({c['id'] for c in cus if c.get('sentinel')})
                picked = {c['id'] for c in cus if not c.get('sentinel')}
                own = sorted(picked - set(cids))
                mine_c = sorted(picked & set(cids))
                if own and len(own) <= single_max:
                    shards = [{'n': '1 of 1', 'range': ','.join(map(str, sorted(set(own) | set(sentinels))))}]
                for i, (lo, hi) in enumerate(sp if not shards else []):
                    mine = [c for c in own if lo <= c <= hi]
                    if mine:
                        ids = sorted(set(mine) | set(sentinels))
                        shards.append({'n': '%d of %d' % (i + 1, n), 'range': ','.join(map(str, ids))})
                if not shards and mine_c:
                    shards = _company_shards(mine_c, csp, sentinels)  # the sentinel rides along: no container for it alone
                else:
                    if not shards and sentinels:
                        i = next(i for i, (lo, hi) in enumerate(sp) if lo <= sentinels[0] <= hi)
                        shards.append({'n': '%d of %d' % (i + 1, n), 'range': ','.join(map(str, sentinels))})
                    shards += _company_shards(mine_c, csp, [])
                if not shards:  # an empty selection: run the full range rather than nothing
                    shards = [{'n': '1 of 1', 'range': fmt(subtract(job_range, cids))}] + _company_shards(cids, csp, [])
            legs[key] = shards
    return out


def _full_shards(job_range, sp, cids, csp):
    """The shards of a full run: the normal shards (the spans sp cut down to job_range, without the company codeunits
    cids) and then the company shards."""
    out = []
    for i, s in enumerate(sp):
        r = subtract(intersect(job_range, [s]), cids)
        if r:
            out.append({'n': '%d of %d' % (i + 1, len(sp)), 'range': fmt(r)})
    return out + _company_shards(cids, csp, [])


def _starts(by_major, major):
    return by_major.get(major) or (by_major[max(by_major, key=int)] if by_major else None)


def _company_shards(ids, csp, extra):
    """The company shards that hold any of ids, each with its ids; extra (the sentinel) joins the first."""
    out = []
    for i, (lo, hi) in enumerate(csp):
        mine = [c for c in ids if lo <= c <= hi]
        if mine:
            out.append({'n': 'company %d of %d' % (i + 1, len(csp)), 'range': ','.join(map(str, sorted(set(mine) | set(extra))))})
            extra = []
    return out


def summary(out):
    lines = ['## Shards\n', '| BC | Test app | Shards | Ranges |', '|---|---|---|---|']
    for bc, legs in out.items():
        for app, shards in legs.items():
            what = ', '.join('%s: `%s`' % (s['n'], (s['range'] if len(s['range']) < 60 else s['range'][:57] + '...').replace('|', '\\|'))
                             for s in shards) or 'none: nothing in this app is affected, the leg reports success'
            lines.append('| %s | `%s` | %d | %s |' % (bc, app, len(shards), what))
    return '\n'.join(lines) + '\n'


# ---------- merge ----------

def merge(paths, out_path):
    suites, order, roots = {}, [], []
    for p in paths:
        root = ET.parse(p).getroot()
        roots.append(root)
        for s in root.findall('testsuite'):
            k = s.get('name')
            if k not in suites:
                order.append(k)
            suites[k] = s
    kept = [suites[k] for k in order]
    first = roots[0] if roots else ET.Element('testsuites')

    def isum(attr):
        return str(sum(int(s.get(attr, '0')) for s in kept))

    stamps = [r.get('timestamp') for r in roots if r.get('timestamp')]
    merged = ET.Element('testsuites', {
        'name': first.get('name', 'merged'), 'tests': isum('tests'), 'failures': isum('failures'),
        'errors': isum('errors'), 'skipped': isum('skipped'),
        'time': '%.3f' % sum(float(r.get('time') or 0) for r in roots if any(s in kept for s in r.findall('testsuite'))),
        'timestamp': max(stamps) if stamps else ''})
    for s in kept:
        merged.append(s)
    ET.ElementTree(merged).write(out_path, encoding='unicode', xml_declaration=True)


# ---------- command line ----------

def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    sub = ap.add_subparsers(dest='cmd', required=True)
    m = sub.add_parser('measure')
    m.add_argument('--junit', action='append', required=True, help='MAJOR=FILE, the al-language JUnit of a full run')
    m.add_argument('--shards', type=int, required=True)
    m.add_argument('--shards-for', action='append', default=[], help='MAJOR=N: another shard count for one major')
    m.add_argument('--app', required=True)
    m.add_argument('--range-start', type=int, default=50000)
    m.add_argument('--sharded-by', help='the ci-shards.json the measured run used, when it ran in shards')
    m.add_argument('--source', default='')
    m.add_argument('--company-shards', type=int, default=1, help='shards for the company codeunits of the app')
    m.add_argument('--company-shards-for', action='append', default=[], help='MAJOR=N: another company shard count')
    m.add_argument('--file', required=True)
    p = sub.add_parser('plan')
    p.add_argument('--ci-yml', required=True)
    p.add_argument('--versions', required=True, help='the prepare job matrix, {"include": [{"bc_version": ...}]}')
    p.add_argument('--file', required=True)
    p.add_argument('--event', required=True)
    p.add_argument('--selection', help='select-tests.py --json output; missing or unreadable: a full run')
    p.add_argument('--github', action='store_true')
    r = sub.add_parser('ranges')
    r.add_argument('--file', required=True)
    r.add_argument('--app', required=True)
    r.add_argument('--major', required=True)
    g = sub.add_parser('merge')
    g.add_argument('--out', required=True)
    g.add_argument('inputs', nargs='+')
    c = sub.add_parser('company')
    c.add_argument('--app', action='append', required=True)
    a = ap.parse_args(argv)

    if a.cmd == 'measure':
        conf = json.load(open(a.file)) if os.path.exists(a.file) else {}
        used = json.load(open(a.sharded_by))['apps'].get(a.app, {}) if a.sharded_by else {}
        app, comp = {}, {}
        counts = {k: int(v) for k, _, v in (x.partition('=') for x in a.shards_for)}
        ccounts = {k: int(v) for k, _, v in (x.partition('=') for x in a.company_shards_for)}
        cids = set(company_codeunits([a.app]))
        for spec in a.junit:
            major, _, path = spec.partition('=')
            groups = shard_spans(used[major]) if major in used else None
            cost = wall_costs(path, groups)
            app[major] = cut({k: c for k, c in cost.items() if k not in cids}, counts.get(major, a.shards), a.range_start)
            comp[major] = cut({k: c for k, c in cost.items() if k in cids}, ccounts.get(major, a.company_shards), 0)
        conf.setdefault('apps', {})[a.app] = app
        if cids:
            conf.setdefault('company', {})[a.app] = comp
        if a.source:
            conf.setdefault('source', {})[a.app] = a.source
        with open(a.file, 'w') as f:
            json.dump(conf, f, indent=1, sort_keys=True)
            f.write('\n')
        print(json.dumps(app))
    elif a.cmd == 'plan':
        sel = None
        if a.selection:
            try:
                sel = json.load(open(a.selection))
            except (OSError, ValueError) as e:
                print('selection %s not readable (%s): a full run' % (a.selection, e))
        jobs = parse_ci(open(a.ci_yml).read())
        company = {j['key'] or j['test_app_dirs'][0]: set(company_codeunits(j['test_app_dirs'])) for j in jobs}
        out = plan(sel, jobs, json.loads(a.versions), json.load(open(a.file)), a.event, company=company)
        text = summary(out)
        print(text)
        if a.github:
            if os.environ.get('GITHUB_STEP_SUMMARY'):
                with open(os.environ['GITHUB_STEP_SUMMARY'], 'a') as f:
                    f.write(text)
            with open(os.environ['GITHUB_OUTPUT'], 'a') as f:
                f.write('shards=%s\n' % json.dumps(out, separators=(',', ':')))
    elif a.cmd == 'ranges':
        conf = json.load(open(a.file))
        csp = shard_spans(_starts(conf.get('company', {}).get(a.app, {}), a.major) or [0])
        shards = _full_shards([(0, TOP)], app_spans(conf, a.app, a.major), set(company_codeunits([a.app])), csp)
        print(json.dumps([dict(s, i=i + 1) for i, s in enumerate(shards)], separators=(',', ':')))
    elif a.cmd == 'company':
        for cid, (name, path) in sorted(company_codeunits(a.app).items()):
            print('%d\t%s\t%s' % (cid, name, path))
    else:
        merge(a.inputs, a.out)
    return 0


if __name__ == '__main__':
    sys.exit(main())
