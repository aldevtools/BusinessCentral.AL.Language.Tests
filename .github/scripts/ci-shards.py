#!/usr/bin/env python3
"""Split a CI leg's test codeunits into shards, each run in a BC container of its own, and merge the shards' JUnit.

    ci-shards.py measure --junit MAJOR=FILE ... [--max-minutes M] [--shards N] [--shards-for MAJOR=N] [--sharded-by FILE] --app DIR [--range-start ID] [--source TEXT] --file FILE
    ci-shards.py plan --ci-yml FILE --versions JSON --file FILE --event NAME [--selection FILE] [--github]
    ci-shards.py measure-units --junit MAJOR=FILE ... --shards N [--shards-for MAJOR=N] --app DIR --file FILE
    ci-shards.py units --app DIR
    ci-shards.py ranges --file FILE --app DIR --major N
    ci-shards.py merge --out FILE IN ...
    ci-shards.py company --app DIR ...

WHY. The "Run AL tests" step of the al-language legs ran about 53 minutes in one container (master run 41270764562:
3051 s on 27.5, 2494 s on 28.5, 3175 s on 29.0), and the run waited for the slowest leg. The codeunits are independent
of each other's order (bc-linux runs them in an order that is not fixed), so a leg can run them in N containers at once
and merge the results. Each container still compiles and publishes every app, so a shard costs about 25 to 40 minutes
of job time before its first test (master run 49085348360: "Publish AL apps to BC" alone 21 to 23 minutes): more shards
are not free (CONTRIBUTING.md, "Shards in CI").

measure: reads the al-language JUnit file of a full run per BC major and writes, per major, the first codeunit id of
each shard to FILE (.github/ci-shards.json). A shard is a contiguous id range, so a new codeunit falls into the shard of
its neighbours and the shards need no edit when tests are added. The ranges are balanced by wall time per codeunit:
the time from its start to the next codeunit's start in run order (the JUnit timestamps), which includes the runner's
cost per codeunit that the testsuite time leaves out. In a sharded run that next start is taken within the codeunit's
own container (--sharded-by: each normal shard without the company codeunits, each company shard with only them).
--max-minutes M adds shards, per major and for the company shards apart, until no shard measures more than M minutes
of tests; the cut gives the smallest largest shard. A shard never starts between two neighbour test codeunits of one
file (joined()). Rerun it when the shards drift apart (the run summary of each shard shows its time).

plan: the shards each leg of a run runs, as the job output `shards`: {bc_version: {test app dir: [{"n": "1 of 3",
"range": codeunit_range}]}}. An app without entry in FILE runs as one shard. A full run gives each shard its id range,
cut down to the job's codeunit_range. A subset run (select-tests.py --json, its `selection`) with at most
SINGLE_SHARD_MAX selected codeunits in an app runs them in one shard, plus the app's sentinel. A larger selection gives
each shard the selected codeunits of its range plus the sentinel; a shard with no selected codeunit does not run. An
app whose selection is its sentinel only (nothing in it is affected) gets no shard at all, and its leg reports success
without starting BC. This holds for a pull request and for a dispatched subset run (select_codeunits, the CI batcher)
alike.

ranges: the shards of one app on one BC major as [{"n": "1 of 3", "range": "0..69518"}, ...], the same partition `plan`
uses for a full run. The nightly Windows workflow (nightly-windows.yml) runs its corpus in these shards.

UNIT SHARDS. A unit is a chapter: the first folder below the app, or the first two for `datatypes`, `objects` and `pages` (UNIT_TWO_LEVEL;
before the restructure it is a top folder of the old tree). measure-units packs the units of the test codeunits (company
codeunits left out) into N shards by the wall time of a full run (largest unit first into the lightest shard, ties by name) and
writes them under "units" in FILE. When FILE has units for an app and a BC major, `plan` gives each shard the ids of its
units instead of a contiguous id range, and a full run also gives it `seeds`: the base64 JSON list of the test files of its
units, which bc-leg.yml passes to slim-app.py apply, so the shard publishes only the files its tests reach (the same app, the
same identity). A new codeunit lands in the shard of its unit; a unit missing from FILE (a new chapter) goes to the shard
with the fewest units. Without "units" in FILE nothing changes.

UNITS APART. "units_apart" of FILE ({app: [unit, ...]}) names units that run in one shard of their own, after the packed shards, in every
unit run (measure-units leaves them out of the packing, plan appends them as the last shard). A probe that checks the first load of a Base
Application object in the session fails when an earlier test of the same container loaded that object. objects/permissionset holds
LTY93WildScope (Y93_Cross_SetInXapp_C_1) expects the denial "CodeUnit 365 Format Address Execute" on its control case. In the failed job
(CI run 50063955954, BC 29.0 / shard 5 of 5) the Execute check passed and the next check failed (TableData 98 General Ledger Setup Read):
Format Address was already loaded in the session. Only 29.0 failed; the other shards of 29.0 were not run through it, and 27.5 and 28.5 passed. The
likely loader is a report dataset header test of the same shard (the header carries a company address block from BC 29, AhDatasetHeader.al); the
old id ranges had put the unit behind none of them. The reason is a guess; the placement does not depend on it.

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
import base64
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
                    # parse_al sets text only on an object whose braces close; one that never closes (a
                    # must-not-compile case such as 5019) is no readable object and runs no company operation.
                    objs += [o for o in st.parse_al(path, fh.read())
                             if o.kind and o.name and getattr(o, 'text', None) is not None]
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


def containers(starts, company_starts, cids):
    """The containers a run ran, as id tests: one per normal shard (its id span without the company codeunits cids) and,
    when company_starts is given, one per company shard (its span, company codeunits only). The containers ran at the
    same time, so each one has its own timeline."""
    out = [functools.partial(lambda lo, hi, i: lo <= i <= hi and i not in cids, lo, hi) for lo, hi in shard_spans(starts)]
    if company_starts is not None:
        out += [functools.partial(lambda lo, hi, i: lo <= i <= hi and i in cids, lo, hi) for lo, hi in shard_spans(company_starts)]
    return out


def run_containers(used, app, major, cids):
    """containers() of one BC major of a run that used the shards file `used` (parsed), or None when it did not shard the
    app: unit shards hold the codeunits of their chapters, span shards an id range."""
    company = used.get('company', {}).get(app, {}).get(major)
    by_unit = unit_shard_ids(used, app, major, unit_tests(app)) if app in used.get('units', {}) else None
    if by_unit:
        out = [functools.partial(lambda ids, i: i in ids and i not in cids, ids) for ids in by_unit[0]]
        return out + [functools.partial(lambda lo, hi, i: lo <= i <= hi and i in cids, lo, hi) for lo, hi in shard_spans(company or [0])]
    starts = used.get('apps', {}).get(app, {}).get(major)
    return containers(starts, company, cids) if starts else None


def wall_costs(path, groups=None):
    """{codeunit id: seconds}: time from its start to the next codeunit's start, in run order. For the merged JUnit of a
    sharded run, `groups` are the containers that run used (containers()): the next start is taken within the
    codeunit's own container."""
    rows = []
    for i, s in enumerate(ET.parse(path).getroot().iter('testsuite')):
        name = (s.get('name') or '').split()
        if len(name) == 2 and name[0] == 'Codeunit' and name[1].isdigit() and s.get('timestamp'):
            rows.append((_ts(s.get('timestamp')), i, int(name[1]), float(s.get('time') or 0)))
    cost = {}
    for member in groups or [lambda i: True]:
        mine = sorted(r for r in rows if member(r[2]))
        for k, (t, _, cu, own) in enumerate(mine):
            cost[cu] = cost.get(cu, 0) + (mine[k + 1][0] - t if k + 1 < len(mine) else own)
    return cost


# ---------- cut ----------

def test_files(app_dirs, tests_root='tests'):
    """{id: file} of the test codeunits in app_dirs."""
    objs, _ = _company_objects(os.path.normpath(tests_root))
    dirs = [os.path.normpath(a) + os.sep for a in app_dirs]
    return {int(o.id): o.path for o in objs
            if o.subtype == 'test' and o.id and any(os.path.normpath(o.path).startswith(x) for x in dirs)}


def marked_needs(files):
    """{id: ids} of the `// select-tests: needs` lines of the files of `files` ({id: file})."""
    st, by_file = _select_tests(), {}
    for f in set(files.values()):
        with open(f, encoding='utf-8-sig', errors='replace') as h:
            by_file[f] = st.marked_needs(h.read())
    return {i: by_file[f] for i, f in files.items() if by_file[f]}


def joined(files, marked={}):
    """The ids of `files` ({id: file}) whose neighbour below, in id order, is a test codeunit of the same file. A shard
    never starts at one of them: neighbour test codeunits of one file may depend on each other (a setup codeunit whose
    committed state the next ones read, as the SQFI NumberSequence probe 83476-83814, or a writer and its reader, as
    OnRunDeleteCarry.al), and a container runs its codeunits in id order. Nor at an id above one that `marked`
    (marked_needs()) names for it or for a codeunit further up: they are in other files, and one shard runs both."""
    ids = sorted(files)
    out = {b for a, b in zip(ids, ids[1:]) if files[a] == files[b]}
    for i, deps in marked.items():
        out.update(x for d in deps if d in files for x in ids if d < x <= i)
    return out


def boundary_ok(start, files, marked={}):
    """A shard may start at `start`: the test codeunits right below and right above it are not of one file, and no
    codeunit at or above it names one below it (marked_needs())."""
    below = [i for i in files if i < start]
    above = [i for i in files if i >= start]
    if any(d < start <= i for i, deps in marked.items() for d in deps if d in files):
        return False
    return not below or not above or files[max(below)] != files[min(above)]


def _units(cost, keep):
    """[(first id, cost)]: the codeunits in id order, each one that may not start a shard (keep) merged into the one before."""
    units = []
    for i in sorted(cost):
        if units and i in keep:
            units[-1][1] += cost[i]
        else:
            units.append([i, cost[i]])
    return units


def _fill(units, limit):
    """Indexes in units where a shard starts, filling each shard up to limit (a unit above the limit stands alone)."""
    starts, acc = [0], 0
    for k, (_, c) in enumerate(units):
        if k and acc + c > limit:
            starts.append(k)
            acc = 0
        acc += c
    return starts


def cut(cost, n, start, keep=frozenset()):
    """The first codeunit id of each of at most n contiguous shards with the smallest largest shard by cost; the first
    shard starts at `start`. No shard starts at an id of keep (joined())."""
    units = _units(cost, keep)
    if not units:
        return [start]
    lo, hi = max(c for _, c in units), sum(c for _, c in units)
    for _ in range(100):
        mid = (lo + hi) / 2
        if len(_fill(units, mid)) <= n:
            hi = mid
        else:
            lo = mid
    return [start] + [units[k][0] for k in _fill(units, hi)[1:]]


def count(cost, limit, keep=frozenset()):
    """The fewest contiguous shards in which no shard costs more than limit (a codeunit above it gets a shard of its own)."""
    return len(_fill(_units(cost, keep), limit)) if cost else 1


# ---------- units ----------

UNIT_TWO_LEVEL = ('datatypes', 'objects', 'pages')  # pages alone is 30 of 93 test minutes on BC 27.5: one shard


def unit_of(path, app):
    """The unit of a file of the app: its first folder below the app (two for UNIT_TWO_LEVEL), '(root)' for a file in the app folder."""
    parts = os.path.relpath(path, app).replace(os.sep, '/').split('/')
    if len(parts) == 1:
        return '(root)'
    return '/'.join(parts[:2]) if parts[0] in UNIT_TWO_LEVEL and len(parts) > 2 else parts[0]


def unit_tests(app, tests_root='tests'):
    """{unit: {id: file}} of the test codeunits of the app."""
    out = {}
    for i, f in test_files([app], tests_root).items():
        out.setdefault(unit_of(f, app), {})[i] = f
    return out


def pack(costs, n):
    """[[unit, ...]] in at most n shards: units by falling cost into the shard with the least cost so far, ties by name."""
    shards = [[0.0, []] for _ in range(max(1, n))]
    for unit, c in sorted(costs.items(), key=lambda kv: (-kv[1], kv[0])):
        lightest = min(shards, key=lambda s: (s[0], len(s[1])))
        lightest[0] += c
        lightest[1].append(unit)
    return [sorted(s[1]) for s in shards if s[1]]


def slim_units(app, units, whole_files):
    """The units of `units` (unit_tests(app)) whose test codeunits reach no listing of the whole app, by the rule slim-app.py applies to
    a pull request and to a side app (reads_whole_app, the keep ratio): their shard may publish a slim app. The empty set when
    slim-app.py or its config is not there or fails: every shard then publishes the full app.
    whole_files: ask what reads a listing per file (slim-app.py reached), the wider rule of a full run that is no pull request."""
    try:
        spec = importlib.util.spec_from_file_location('slim_app', os.path.join(HERE, 'slim-app.py'))
        sa = importlib.util.module_from_spec(spec)
        sys.modules['slim_app'] = sa
        spec.loader.exec_module(sa)
        config = sa.load_config(os.path.join(HERE, '..', 'slim-app.json'))
        if config['app'] != app:
            return set()
        tree = sa.Tree(sa.read_app('.', app))
        always = sa.always_paths(tree, config)
        out = set()
        for u, ids in units.items():
            seeds = {f for f in ids.values() if f in tree.files}
            start = sa.start_objects(tree, [], [{'id': i, 'file': f} for i, f in ids.items() if f in tree.files])
            if seeds and not sa.whole_app_reasons(tree, sa.reached(tree, start, whole_files), config) \
                    and len(sa.closure(tree, seeds, always)) <= config.get('max_keep_ratio', 0.6) * len(tree.files):
                out.add(u)
        return out
    except Exception as e:  # noqa: BLE001 - any failure is the full app
        print('slim units: %s: %s (full app)' % (type(e).__name__, e))
        return set()


def unit_shard_ids(conf, app, major, units):
    """[set of codeunit ids] per unit shard of the app on a BC major, or None when FILE has no unit shards for it. `units` is
    unit_tests(app). A unit that FILE does not list joins the shard with the fewest units. The units under "units_apart" of FILE
    (UNITS APART in the module text) are in no listed group: they make the last shard together."""
    groups = _starts(conf.get('units', {}).get(app, {}), major)
    if not groups:
        return None
    apart = [u for u in conf.get('units_apart', {}).get(app, []) if u in units]
    groups = [[u for u in g if u not in apart] for g in groups]
    groups = [g for g in groups if g]
    listed = {u for g in groups for u in g} | set(apart)
    for u in sorted(set(units) - listed):
        min(groups, key=len).append(u)
    if apart:
        groups.append(sorted(apart))
    return [{i for u in g for i in units.get(u, {})} for g in groups], groups


# ---------- plan ----------

def app_spans(conf, app, major):
    """The shard id spans of one test app on one BC major: the major's entry in the file, else the newest major's, else one span."""
    starts = _starts(conf.get('apps', {}).get(app, {}), major)
    return shard_spans(starts) if starts else [(0, TOP)]


def plan(sel, jobs, versions, conf, event, single_max=SINGLE_SHARD_MAX, company=None, units=None, slim=None):
    """company: {test app key: set of company codeunit ids} (company_codeunits); they run in the app's company shards
    (boundaries conf["company"][key][major], one shard when the app has none) and in no other shard.
    units: {test app key: unit_tests(app)}; with conf["units"] an app runs in unit shards (see UNIT SHARDS above).
    slim: {test app key: set of units whose shard may publish a slim app} (slim_units); a shard gets seeds only when all its units are in it."""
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
            by_unit = unit_shard_ids(conf, key, major, units[key]) if units and key in units else None  # no unit data for the app: span shards
            if by_unit:  # unit shards: a shard holds a set of ids, not one span
                sets, groups = by_unit
                n = len(sets)
                spans_of = [norm([(x, x) for x in sorted(ids)]) for ids in sets]
                files_of = [sorted({f for u in g for f in units[key].get(u, {}).values()}) for g in groups]
            else:
                n = len(sp)
                spans_of = [[s_] for s_ in sp]
                files_of = None
            csp = shard_spans(_starts(conf.get('company', {}).get(key, {}), major) or [0])
            cids = sorted(i for i in (company or {}).get(key, ()) if intersect(job_range, [(i, i)]))
            entry = sel['apps'].get(key) if subset else None
            shards = []
            if entry is None:
                for i, s in enumerate(spans_of):
                    r = subtract(intersect(job_range, s), cids)
                    if r:
                        shards.append({'n': '%d of %d' % (i + 1, n), 'range': fmt(r)})
                        if files_of and set(groups[i]) <= (slim or {}).get(key, set()):
                            shards[-1]['seeds'] = _seeds(files_of[i])
                shards += _company_shards(cids, csp, [])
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
                for i, sps in enumerate(spans_of if not shards else []):
                    mine = [c for c in own if intersect(sps, [(c, c)])]
                    if mine:
                        ids = sorted(set(mine) | set(sentinels))
                        shards.append({'n': '%d of %d' % (i + 1, n), 'range': ','.join(map(str, ids))})
                if not shards and mine_c:
                    shards = _company_shards(mine_c, csp, sentinels)  # the sentinel rides along: no container for it alone
                else:
                    if not shards and sentinels:
                        i = next(i for i, sps in enumerate(spans_of) if intersect(sps, [(sentinels[0], sentinels[0])]))
                        shards.append({'n': '%d of %d' % (i + 1, n), 'range': ','.join(map(str, sentinels))})
                    shards += _company_shards(mine_c, csp, [])
                if not shards:  # an empty selection: run the full range rather than nothing
                    shards = [{'n': '1 of 1', 'range': fmt(subtract(job_range, cids))}] + _company_shards(cids, csp, [])
            legs[key] = shards
    return out


def _seeds(files):
    """The seeds of a unit shard's slim app (slim-app.py apply --seeds-b64): the test files of its units."""
    return base64.b64encode(json.dumps(sorted(files)).encode()).decode()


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

def newest_suites(paths):
    """(roots, suites) of the JUnit files, oldest first: per codeunit (testsuite name) the suite of the last file that
    has it, in the order the codeunits first appear."""
    suites, order, roots = {}, [], []
    for p in paths:
        root = ET.parse(p).getroot()
        roots.append(root)
        for s in root.findall('testsuite'):
            k = s.get('name')
            if k not in suites:
                order.append(k)
            suites[k] = s
    return roots, [suites[k] for k in order]


def merge(paths, out_path):
    roots, kept = newest_suites(paths)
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
    m.add_argument('--shards', type=int, default=1, help='shards per major (with --max-minutes: at least this many)')
    m.add_argument('--shards-for', action='append', default=[], help='MAJOR=N: another shard count for one major')
    m.add_argument('--app', required=True)
    m.add_argument('--range-start', type=int, default=50000)
    m.add_argument('--sharded-by', help='the ci-shards.json the measured run used, when it ran in shards')
    m.add_argument('--source', default='')
    m.add_argument('--company-shards', type=int, default=1, help='shards for the company codeunits of the app')
    m.add_argument('--company-shards-for', action='append', default=[], help='MAJOR=N: another company shard count')
    m.add_argument('--max-minutes', type=float, help='add shards until no shard (normal or company) measures more than this')
    m.add_argument('--file', required=True)
    p = sub.add_parser('plan')
    p.add_argument('--ci-yml', required=True)
    p.add_argument('--versions', required=True, help='the prepare job matrix, {"include": [{"bc_version": ...}]}')
    p.add_argument('--file', required=True)
    p.add_argument('--event', required=True)
    p.add_argument('--selection', help='select-tests.py --json output; missing or unreadable: a full run')
    p.add_argument('--github', action='store_true')
    mu = sub.add_parser('measure-units')
    mu.add_argument('--junit', action='append', required=True, help='MAJOR=FILE, the JUnit of a full run')
    mu.add_argument('--shards', type=int, default=5)
    mu.add_argument('--shards-for', action='append', default=[], help='MAJOR=N: another shard count for one major')
    mu.add_argument('--app', required=True)
    mu.add_argument('--sharded-by', help='the ci-shards.json the measured run used, when it ran in shards')
    mu.add_argument('--source', default='')
    mu.add_argument('--file', required=True)
    un = sub.add_parser('units')
    un.add_argument('--app', required=True)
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
        used = json.load(open(a.sharded_by)) if a.sharded_by else {}
        app, comp = {}, {}
        counts = {k: int(v) for k, _, v in (x.partition('=') for x in a.shards_for)}
        ccounts = {k: int(v) for k, _, v in (x.partition('=') for x in a.company_shards_for)}
        cids = set(company_codeunits([a.app]))
        files = test_files([a.app])
        marked = marked_needs(files)
        keep = joined({i: f for i, f in files.items() if i not in cids}, marked)
        ckeep = joined({i: f for i, f in files.items() if i in cids}, marked)
        for spec in a.junit:
            major, _, path = spec.partition('=')
            groups = run_containers(used, a.app, major, cids)
            cost = wall_costs(path, groups)
            for out, n, mine, start, k in ((app, counts.get(major, a.shards), {i: c for i, c in cost.items() if i not in cids}, a.range_start, keep),
                                           (comp, ccounts.get(major, a.company_shards), {i: c for i, c in cost.items() if i in cids}, 0, ckeep)):
                if a.max_minutes:
                    n = max(n, count(mine, a.max_minutes * 60, k))
                out[major] = cut(mine, n, start, k)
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
        conf = json.load(open(a.file))
        units = {k: unit_tests(k) for k in {j['key'] or j['test_app_dirs'][0] for j in jobs} if k in conf.get('units', {})}
        # Seeds go only to shards of a full run; the closure of every unit is the slow part, so a subset run skips it.
        # A full run that is no pull request checks the slim runs of pull requests, so it takes the wider rule (whole files).
        whole_files = a.event != 'pull_request'
        slim = {k: slim_units(k, u, whole_files) for k, u in units.items()} if (sel or {}).get('mode') != 'subset' else {}
        out = plan(sel, jobs, json.loads(a.versions), conf, a.event, company=company, units=units, slim=slim)
        text = summary(out)
        print(text)
        if a.github:
            if os.environ.get('GITHUB_STEP_SUMMARY'):
                with open(os.environ['GITHUB_STEP_SUMMARY'], 'a') as f:
                    f.write(text)
            with open(os.environ['GITHUB_OUTPUT'], 'a') as f:
                f.write('shards=%s\n' % json.dumps(out, separators=(',', ':')))
    elif a.cmd == 'measure-units':
        conf = json.load(open(a.file)) if os.path.exists(a.file) else {}
        used = json.load(open(a.sharded_by)) if a.sharded_by else {}
        cids = set(company_codeunits([a.app]))
        units = unit_tests(a.app)
        of = {i: u for u, ids in units.items() for i in ids}
        counts = {k: int(v) for k, _, v in (x.partition('=') for x in a.shards_for)}
        out = {}
        for spec in a.junit:
            major, _, path = spec.partition('=')
            groups = run_containers(used, a.app, major, cids)
            cost = {}
            for i, c in wall_costs(path, groups).items():
                if i in of and i not in cids:
                    cost[of[i]] = cost.get(of[i], 0) + c
            apart = set(conf.get('units_apart', {}).get(a.app, []))  # they run in a shard of their own, outside the packing
            cost = {u: c for u, c in cost.items() if u not in apart}
            for u in units:  # a unit with no measured time still gets a shard
                if u not in apart:
                    cost.setdefault(u, 0.0)
            out[major] = pack(cost, counts.get(major, a.shards))
        conf.setdefault('units', {})[a.app] = out
        if a.source:
            conf.setdefault('units_source', {})[a.app] = a.source
        with open(a.file, 'w') as f:
            json.dump(conf, f, indent=1, sort_keys=True)
            f.write('\n')
        for major, shards in out.items():
            print('BC %s: %s' % (major, ' | '.join('%d units' % len(g) for g in shards)))
    elif a.cmd == 'units':
        cids = set(company_codeunits([a.app]))
        for u, ids in sorted(unit_tests(a.app).items()):
            print('%s\t%d codeunits\t%d company' % (u, len(ids), len(set(ids) & cids)))
    elif a.cmd == 'ranges':
        sp = app_spans(json.load(open(a.file)), a.app, a.major)
        print(json.dumps([{'i': i + 1, 'n': '%d of %d' % (i + 1, len(sp)), 'range': fmt([s])} for i, s in enumerate(sp)], separators=(',', ':')))
    elif a.cmd == 'company':
        for cid, (name, path) in sorted(company_codeunits(a.app).items()):
            print('%d\t%s\t%s' % (cid, name, path))
    else:
        merge(a.inputs, a.out)
    return 0


if __name__ == '__main__':
    sys.exit(main())
