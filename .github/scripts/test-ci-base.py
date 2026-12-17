#!/usr/bin/env python3
"""Self-test for ci-base.py (the base database of ci.yml), and a check of the real ci.yml: every job that passes base_database
lists the base's apps first, in the same order."""
import importlib.util
import json
import os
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

real = HERE.parent / 'workflows' / 'ci.yml'
errors = cb.check(real.read_text(encoding='utf-8'))
check('ci.yml: every job with base_database starts with the base apps', errors == [], errors)
check('ci.yml: the main job uses the base', 'test' in cb.users(cb.jobs(real.read_text(encoding='utf-8'))))
repo = HERE.parent.parent
base_dirs = cb.app_dirs(cb.jobs(real.read_text(encoding='utf-8'))['base'])
check('ci.yml: every base app dir has an app.json', all((repo / x / 'app.json').is_file() for x in base_dirs))
check('ci.yml: the base app ids are distinct', len(set(cb.ids(base_dirs, str(repo)))) == len(base_dirs))

sys.exit(1 if FAILED else 0)
