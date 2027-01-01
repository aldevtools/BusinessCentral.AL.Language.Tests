#!/usr/bin/env python3
"""Self-test for ci-base.py (the base database of ci.yml), and a check of the real ci.yml: every job that passes base_database
lists the base's apps first, in the same order."""
import importlib.util
import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location('ci_base', HERE / 'ci-base.py')
cb = importlib.util.module_from_spec(spec)
spec.loader.exec_module(cb)
FAILED = []


def check(name, cond, detail=''):
    print('%s %s%s' % ('ok  ' if cond else 'FAIL', name, '' if cond else ': %s' % (detail,)))
    if not cond:
        FAILED.append(name)


def job(name, apps, tests, base=True):
    lines = ['  %s:' % name, '    uses: ./.github/workflows/bc-leg.yml', '    with:']
    if base:
        lines.append('      base_database:        ${{ x }}')
    lines.append('      app_dirs: |')
    lines += ['        %s' % a for a in apps]
    lines.append('      test_app_dirs:        "%s"' % tests)
    return '\n'.join(lines) + '\n'


def ci(*jobs):
    return 'name: x\njobs:\n' + '\n'.join(jobs)


BASE = job('base', ['a', 'b', 'c'], 'main', base=False)
MATRIX = {'include': [{'bc_version': '27.5'}, {'bc_version': '28.5'}]}

good = ci(BASE, job('test', ['a', 'b', 'c'], 'main'), job('side', ['a', 'b', 'c', 'main', 'd'], 'side-test'), job('onprem', ['a', 'x', 'b'], 'op', base=False))
check('check: jobs that start with the base pass', cb.check(good) == [])
check('check: a different order fails', len(cb.check(ci(BASE, job('t', ['a', 'c', 'b'], 'main')))) == 1)
check('check: a shorter list fails', len(cb.check(ci(BASE, job('t', ['a', 'b'], 'main')))) == 1)
check('check: a test app in the base list must be its last app', len(cb.check(ci(BASE, job('t', ['a', 'b', 'c', 'main'], 'b')))) == 1)
check('check: a test app in the base list that is last passes', cb.check(ci(BASE, job('t', ['a', 'b', 'c', 'main'], 'main'))) == [])
check('check: no user fails', cb.check(ci(BASE, job('t', ['a'], 'm', base=False))) != [])
check('check: no base job fails', cb.check(ci(job('t', ['a'], 'm'))) != [])
check('base list = app_dirs then test_app_dirs', cb.app_dirs(cb.jobs(good)['base']) == ['a', 'b', 'c', 'main'])

shards = {'27.5': {'main': [{'n': '1 of 2'}], 'side-test': []}, '28.5': {'main': [], 'side-test': []}}
p = cb.plan(good, MATRIX, shards, '')
check('plan: only versions where a user has a shard', [e['bc_version'] for e in p['base_matrix']['include']] == ['27.5'] and p['base_any'] == 'true')
check('plan: the base apps', p['base_app_dirs'] == ['a', 'b', 'c', 'main'])
check('plan: a slim app means no base', cb.plan(good, MATRIX, shards, 'seeds')['base_any'] == 'false')
check('plan: no shard anywhere means no base', cb.plan(good, MATRIX, {'27.5': {'main': [], 'side-test': []}, '28.5': {'main': [], 'side-test': []}}, '')['base_any'] == 'false')
check('plan: a failed shard plan ({}) means a base everywhere', len(cb.plan(good, MATRIX, {}, '')['base_matrix']['include']) == 2)
check('plan: a version the plan does not know falls to the base', len(cb.plan(good, MATRIX, {'27.5': {}}, '')['base_matrix']['include']) == 2)

with tempfile.TemporaryDirectory() as d:
    (Path(d) / 'one').mkdir()
    (Path(d) / 'one' / 'app.json').write_text('﻿' + json.dumps({'id': 'ABC-1'}), encoding='utf-8')
    check('ids: lower case, in order', cb.ids(['one'], d) == ['abc-1'])

# COMPILE ONCE: the job base hands its compiled apps to the jobs that wait for it.
SAME = ('bc_version', 'bc_country', 'preprocessor_symbols', 'al_tool_version', 'runtime_version', 'bc_artifact_url')


def once(name, tests, lines, needs='[prepare, base]', **other):
    t = job(name, ['a'], tests, base=False).replace('    with:\n', '    with:\n' + ''.join(
        '      %s: "%s"\n' % (k, other.get(k, k)) for k in SAME) + ''.join('      %s\n' % x for x in lines))
    return t.replace('    uses:', '    needs: %s\n    uses:' % needs, 1)


HAND = ["artifact_name_suffix: ${{ format('base-{0}', matrix.bc_version) }}", 'upload_compiled_apps: true', 'start_bc_after_compile: true']
TAKE = ['base_database: x', "compiled_apps: ${{ needs.base.result != 'skipped' && format('compiled-apps-base-{0}', matrix.bc_version) || '' }}", 'compile_first: true']
b1, t1 = once('base', 'main', HAND, needs='prepare'), once('test', 'main', TAKE)
small = once('small', 'other', [], needs='prepare')
cc = lambda *j: cb.check_compile(ci(*j))
check('compile: base hands over, test takes', cc(b1, t1, small) == [], cc(b1, t1, small))
check('compile: a base without the upload fails', len(cc(once('base', 'main', [HAND[0], HAND[2]], needs='prepare'), t1)) == 1)
check('compile: a base that compiles next to BC fails', len(cc(once('base', 'main', HAND[:2], needs='prepare'), t1)) == 1)
check('compile: a job with the database but without the apps fails', len(cc(b1, once('test', 'main', [TAKE[0], TAKE[2]]))) == 1)
check('compile: another artifact name fails', len(cc(b1, once('test', 'main', [TAKE[0], TAKE[1].replace('apps-base', 'apps'), TAKE[2]]))) == 1)
check('compile: a job that does not wait for the base fails', len(cc(b1, once('test', 'main', TAKE, needs='prepare'))) == 1)
check('compile: a job with the main app and no compile_first fails', len(cc(b1, t1, once('op', 'main', [], needs='prepare'))) == 1)
check('compile: the main app compiled first passes', cc(b1, t1, once('op', 'main', [TAKE[2]], needs='prepare')) == [])
for k in SAME:
    check('compile: another %s fails (nothing would be reused)' % k, len(cc(b1, once('test', 'main', TAKE, **{k: 'z'}))) == 1)


PREPARE = '  prepare:\n    steps:\n      - id: base\n        name: Plan\n        run: x\n'
LIMITS = ['timeout_minutes: 240', 'publish_timeout: "10800"']
LEG = ('on:\n  workflow_call:\n    inputs:\n      timeout_minutes:        {type: number, default: 240}\n      publish_timeout:        {type: string, default: "10800"}\n'
       'jobs:\n  shard:\n    if: ${{ !cancelled() && %s }}\n    name: shard\n' % cb.SHARD_NEEDS_BASE)
nb = once('base', 'main', LIMITS, needs='prepare')
nt = once('test', 'main', ['base_database: ' + cb.BASE_DATABASE, 'base_result: ' + cb.BASE_RESULT])
nf = lambda *j, leg=LEG: cb.check_no_fallback(ci(*j), leg)
check('no fallback: a good workflow passes', nf(PREPARE, nb, nt, small) == [], nf(PREPARE, nb, nt, small))
check('no fallback: a leg that drops a missing database fails', len(nf(PREPARE, nb, nt.replace(cb.BASE_DATABASE, "${{ needs.base.result == 'success' && 'database-base-x' || '' }}"))) == 1)
check('no fallback: a leg that does not get the result of the base fails', len(nf(PREPARE, nb, nt.replace('base_result', 'other'))) == 1)
check('no fallback: a plan step that may fail silently fails', len(nf(PREPARE + '        continue-on-error: true\n', nb, nt)) == 1)
check('no fallback: continue-on-error of the next step is not the plan step', nf(PREPARE + '      - id: next\n        continue-on-error: true\n', nb, nt) == [])
check('no fallback: shards that start without the base fail', len(nf(PREPARE, nb, nt, leg=LEG.replace(cb.SHARD_NEEDS_BASE, "needs.base_plan.result != 'failure'"))) == 1)
check('no fallback: a base without room after its publish fails', len(nf(PREPARE, nb.replace('240', '200'), nt)) == 1)
check('no fallback: a leg default without room after its publish fails', len(nf(PREPARE, nb, nt, leg=LEG.replace('240', '200'))) == 1)


real = HERE.parent / 'workflows' / 'ci.yml'
errors = cb.check(real.read_text(encoding='utf-8'))
check('ci.yml: every job with base_database starts with the base apps', errors == [], errors)
compile_errors = cb.check_compile(real.read_text(encoding='utf-8'))
check('ci.yml: compile once', compile_errors == [], compile_errors)
leg = (HERE.parent / 'workflows' / 'bc-leg.yml').read_text(encoding='utf-8')
fallback_errors = cb.check_no_fallback(real.read_text(encoding='utf-8'), leg)
check('ci.yml, bc-leg.yml: no leg publishes the base apps itself', fallback_errors == [], fallback_errors)
pins = set(re.findall(r'(?:bc-test-from-source\.yml@|bc_linux_ref:\s+"|ref: )([0-9a-f]{40})', leg + real.read_text(encoding='utf-8')))
check('one bc-linux commit in ci.yml and bc-leg.yml', len(pins) == 1, pins)
check('ci.yml: the main job uses the base', 'test' in cb.users(cb.jobs(real.read_text(encoding='utf-8'))))
repo = HERE.parent.parent
base_dirs = cb.app_dirs(cb.jobs(real.read_text(encoding='utf-8'))['base'])
check('ci.yml: every base app dir has an app.json', all((repo / x / 'app.json').is_file() for x in base_dirs))
check('ci.yml: the base app ids are distinct', len(set(cb.ids(base_dirs, str(repo)))) == len(base_dirs))

sys.exit(1 if FAILED else 0)
