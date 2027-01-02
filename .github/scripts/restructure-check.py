#!/usr/bin/env python3
"""The restructure check (CONTRIBUTING.md, standing rule 11): a pull request that moves, renames, renumbers, splits or
merges existing tests keeps the outcome of every test key on every BC version.

    restructure-check.py --repo REPO --base SHA --head SHA --run ID --matrix JSON --work DIR [--github]

WHY. The facts check (facts.py) compares what the tests assert. It cannot see whether BC still runs every key with the
same outcome after a move. al-runtime-rs needs that: a renamed passing test must still pass (owner decision 2026-11-28).

Which pull requests: the check runs on every pull request and compares only when the diff from the merge base (BASE)
to the merge commit (HEAD) touches an existing test (touched): a test file (a .al file under tests/, outside
tests/must-not-compile/, that declares a codeunit with Subtype = Test) that is deleted, moved or renamed, or a modified
test file where a test key of the base (codeunit id and [Test] procedure name, facts.py test_rows) is gone at head (a
changed codeunit id or a renamed or removed test), or whose test codeunit has another name at head (all its keys). A
content edit that keeps every key and codeunit name (a fix round of a probe pull request) touches nothing. Touched codeunits: the codeunits of those keys at the base (all of a
deleted or moved file). No touched codeunit: the check passes without comparing.

What is compared, per BC version of the run's matrix: the base is master's newest full run (compare-results.py
newest_master_run: a green master run whose commit is HEAD or an ancestor of it and whose results manifest counts). Each
test key of a touched codeunit in the base run's JUnit files (the legs its manifest names) must be in this run's JUnit
files with the same outcomes (compare-results.py read_leg; the outcomes of all legs, sorted, since a move to another
app changes the leg but not the key). A key this run lacks is looked up in tests/rename-map.tsv (facts.py load_map, at
HEAD); each key it maps to (followed when that key is mapped again) must be in this run with the same outcomes. Only
suites of this run count (source_run is RUN). A problem: a missing key, a changed outcome, or a version that cannot be
compared (no base run, or the base run lacks the version). A base run on another BC build than this run is compared too:
the note names both builds, and says on a problem that the difference can come from the new build. A touched codeunit
the base run lacks (added after it) is listed, not a problem: it has no outcome to keep.

Exit 1 on any problem, 0 otherwise. With --github the summary table goes to $GITHUB_STEP_SUMMARY.
"""
import argparse
import importlib.util
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
MNC = 'tests/must-not-compile/'
RENAME_MAP = 'tests/rename-map.tsv'
# Rows of the problem table printed in the summary; the rest are counted.
MAX_ROWS = 200


def _load(name, file):
    spec = importlib.util.spec_from_file_location(name, os.path.join(HERE, file))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


cr = _load('compare_results', 'compare-results.py')
facts = _load('facts', 'facts.py')
pv = cr.pv


# ---------- which codeunits the pull request touches ----------

def test_keys(path, raw):
    """{case key "<codeunit id>/<test name>"} of the [Test] procedures of a file (facts.py test_rows)."""
    return {facts.case_key(r[0]) for r in facts.test_rows(path.split('/')[1], path, raw) if r[2] != 'name'}


def codeunit_names(path, raw):
    """{codeunit id: name in lower case} of the codeunits a file declares (facts.py test_rows; AL compares names
    without case)."""
    return {r[0][len(facts.NAME):]: r[3].lower() for r in facts.test_rows(path.split('/')[1], path, raw)
            if r[2] == 'name'}


def _git(args, cwd):
    p = subprocess.run(['git', *args], cwd=cwd, capture_output=True, text=True)
    if p.returncode != 0:
        raise SystemExit('git %s failed: %s' % (' '.join(args), p.stderr.strip()))
    return p.stdout


def touched(base, head, cwd=None):
    """(sorted touched codeunit ids, [(status, base path, gone keys)]) of the diff base..head (module doc)."""
    ids, why = set(), []
    for line in _git(['diff', '--name-status', '-M', base, head, '--', 'tests/'], cwd).splitlines():
        f = line.split('\t')
        status, path = f[0][0], f[1]
        if status not in 'DRM' or not path.endswith('.al') or path.startswith(MNC):
            continue
        raw = _git(['show', '%s:%s' % (base, path)], cwd)
        before = test_keys(path, raw)
        if status in 'DR':
            gone = before
        else:
            now = _git(['show', '%s:%s' % (head, path)], cwd)
            names, after = codeunit_names(path, raw), codeunit_names(path, now)
            renamed = {cid for cid, n in names.items() if cid in after and after[cid] != n}
            # a renamed test codeunit: every key of it counts; a content edit that keeps every key and name is no restructure
            gone = (before - test_keys(path, now)) | {k for k in before if k.split('/', 1)[0] in renamed}
        if gone:
            ids |= {int(k.split('/', 1)[0]) for k in gone}
            why.append((f[0], path, sorted(gone)))
    return sorted(ids), why


# ---------- the comparison ----------

def outcomes(files, run=None):
    """{case key: sorted outcomes over all files} of the JUnit files (compare-results.py read_leg); with run, only the
    suites whose source_run is run."""
    out = {}
    for path in files:
        for cu, s in cr.read_leg(path).items():
            if run is not None and s['source_run'] != str(run):
                continue
            for test, o in s['tests'].items():
                out.setdefault('%d/%s' % (cu, test), []).extend(o)
    return {k: sorted(v) for k, v in out.items()}


def targets(key, rmap, now, seen=None):
    """The keys rename map rmap sends key to, followed while a target is not in now and is mapped again."""
    seen = seen if seen is not None else {key}
    out = []
    for t in rmap.get(key, []):
        if t in seen:
            continue
        seen.add(t)
        out += targets(t, rmap, now, seen) if t not in now and rmap.get(t) else [t]
    return out


def compare_keys(base, now, ids, rmap):
    """(rows, compared, absent ids): rows are the problems {key, base, now, via, problem}; compared counts the base keys
    of the codeunits ids; absent ids are those of ids the base has no key of."""
    rows, compared, seen_ids = [], 0, set()
    for key in sorted(base, key=lambda k: (int(k.split('/', 1)[0]), k)):
        cu = int(key.split('/', 1)[0])
        if cu not in ids:
            continue
        seen_ids.add(cu)
        compared += 1
        if key in now:
            if now[key] != base[key]:
                rows.append({'key': key, 'base': base[key], 'now': now[key], 'via': None, 'problem': 'changed outcome'})
            continue
        ts = targets(key, rmap, now)
        if not ts:
            rows.append({'key': key, 'base': base[key], 'now': None, 'via': None,
                         'problem': 'missing: not in this run and not in %s' % RENAME_MAP})
        for t in ts:
            if t not in now:
                rows.append({'key': key, 'base': base[key], 'now': None, 'via': t,
                             'problem': 'missing: mapped to %s, which is not in this run' % t})
            elif now[t] != base[key]:
                rows.append({'key': key, 'base': base[key], 'now': now[t], 'via': t, 'problem': 'changed outcome'})
    return rows, compared, sorted(set(ids) - seen_ids)


def compare_version(build, now_files, base_ver, base_files, base_build_note, run, ids, rmap):
    """The result of one BC version: {rows, compared, absent, note}. base_ver None: the base run lacks the version."""
    if base_build_note:
        return {'rows': [], 'compared': 0, 'absent': [], 'note': base_build_note, 'problem': True}
    if base_ver is None:
        return {'rows': [], 'compared': 0, 'absent': [], 'note': 'the base run has no results for this BC version',
                'problem': True}
    legs = sorted(base_ver.get('legs') or {})
    lacking = [name for name in legs if name not in base_files]
    if lacking:
        raise SystemExit('the base run has no %s, its manifest names it' % ', '.join(lacking))
    base = outcomes([base_files[name] for name in legs])
    now = outcomes([now_files[name] for name in sorted(now_files)], run)
    rows, compared, absent = compare_keys(base, now, set(ids), rmap)
    note = None
    if base_ver.get('bc_build') != build:
        note = 'the base run ran BC %s, this run BC %s' % (base_ver.get('bc_build'), build)
        if rows:
            note += ('; a difference can come from the new build: a full master run on the new build is needed to tell '
                     '(CONTRIBUTING.md, "Scheduled full runs"), then re-run this check')
    return {'rows': rows, 'compared': compared, 'absent': absent, 'note': note, 'problem': bool(rows)}


def summary(ids, why, base_run, results):
    lines = ['## Restructure check (CONTRIBUTING.md, standing rule 11)\n']
    if not ids:
        return '\n'.join(lines + ['No existing test is moved, renamed, renumbered or removed: nothing to compare.']) + '\n'
    lines += ['Touched codeunits: %s. Base: master run %s.\n' % (', '.join(map(str, ids)), base_run or '-'),
              '| File | Status | Gone keys |', '|---|---|---|']
    lines += ['| %s | %s | %d |' % (p, s, len(g)) for s, p, g in why]
    lines += ['', '| BC version | Result | Compared keys | Problems | Touched codeunits not in the base run | Note |',
              '|---|---|---|---|---|---|']
    for v, r in sorted(results.items()):
        lines.append('| %s | %s | %d | %d | %s | %s |' % (v, 'problem' if r['problem'] else 'same', r['compared'],
                                                         len(r['rows']), ', '.join(map(str, r['absent'])) or '-',
                                                         r['note'] or ''))
    rows = [(v, x) for v, r in sorted(results.items()) for x in r['rows']]
    if rows:
        lines += ['', '| BC | Key | Master | This run | Problem |', '|---|---|---|---|---|']
        for v, x in rows[:MAX_ROWS]:
            lines.append('| %s | %s | %s | %s | %s |' % (v, x['key'], ', '.join(x['base']),
                                                        ', '.join(x['now']) if x['now'] else '-', x['problem']))
        if len(rows) > MAX_ROWS:
            lines.append('\n%d more problems.' % (len(rows) - MAX_ROWS))
    return '\n'.join(lines) + '\n'


def check(a, gh_json=cr._gh_json, download=cr._download, is_ancestor=cr._is_ancestor, cwd=None):
    """The command; the I/O functions are parameters for the self-test. Returns the exit code."""
    ids, why = touched(a.base, a.head, cwd)
    results, base_run = {}, None
    if ids:
        try:
            matrix = json.loads(a.matrix or '{}').get('include') or []
        except ValueError:
            matrix = []
        if not matrix:
            raise SystemExit('touched codeunits %s, but no BC matrix (the job prepare failed?)' % ids)
        rmap = facts.load_map(os.path.join(cwd or '.', RENAME_MAP))
        run, manifest, notes = cr.newest_master_run(a.repo, a.head, a.work, gh_json, download, is_ancestor)
        for n in notes:
            print(n)
        base_run = run and run['id']
        for e in matrix:
            v = e['bc_version']
            download(a.run, 'junit-test-results-%s' % v, os.path.join(a.work, 'now', v))
            if run is not None:
                download(run['id'], 'junit-test-results-%s' % v, os.path.join(a.work, 'base', v))
            results[v] = compare_version(
                e.get('bc_build'), pv.leg_files(os.path.join(a.work, 'now', v)),
                manifest['versions'].get(v) if manifest else None, pv.leg_files(os.path.join(a.work, 'base', v)),
                None if run else 'no green master run at or before this commit with a results manifest that counts',
                a.run, ids, rmap)
    text = summary(ids, why, base_run, results)
    print(text)
    if a.github and os.environ.get('GITHUB_STEP_SUMMARY'):
        with open(os.environ['GITHUB_STEP_SUMMARY'], 'a') as f:
            f.write(text)
    return 1 if any(r['problem'] for r in results.values()) else 0


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    for x in ('--repo', '--base', '--head', '--run', '--work'):
        ap.add_argument(x, required=True)
    ap.add_argument('--matrix', default='')
    ap.add_argument('--github', action='store_true')
    return check(ap.parse_args(argv))


if __name__ == '__main__':
    sys.exit(main())
