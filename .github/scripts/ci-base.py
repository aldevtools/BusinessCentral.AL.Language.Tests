#!/usr/bin/env python3
"""The base database of ci.yml: one job per BC version publishes the shared apps once, the legs restore its backup.

    ci-base.py plan  --ci-yml FILE --versions MATRIX_JSON --shards SHARDS_JSON --slim-seeds B64 [--github]
    ci-base.py ids   --dirs "DIR\\nDIR..." [--repo DIR] [--github]
    ci-base.py check --ci-yml FILE --leg-yml FILE

The job `base` of ci.yml lists the apps it publishes (app_dirs, then test_app_dirs: the publish order). A job that passes
`base_database` to bc-leg.yml restores that database and publishes only the apps it lists after them, so its own list
(app_dirs, then test_app_dirs) must start with the base list, in the same order (CONTRIBUTING.md, "Publish once").

plan   prints the matrix of the job `base` ({"include": [...]}, the versions where a leg that uses the base has a shard to
       run) and the base's app dirs. A pull request with a slim app (slim_seeds set) gets no base: its legs publish the slim
       app themselves.
ids    prints the app ids (lower case, comma separated) of the given app dirs: bc-linux's skip_publish_app_ids.
check  fails when a job that uses the base does not start with the base's list, or tests an app of the base list that is not
       its last app (bc-linux skips that test app's publish, so it must come after everything it depends on). Also fails when a
       job compiles the main app without need or next to BC (check_compile), or when a leg could publish the base apps itself
       because the base database is missing (check_no_fallback).
"""
import argparse
import json
import os
import re
import sys

BASE_JOB = 'base'
# The apps of the base are compiled before they are published, so its artifact also helps when its publish failed.
COMPILED_APPS = "${{ needs.base.result != 'skipped' && format('compiled-apps-base-{0}', matrix.bc_version) || '' }}"
# The database of the base: always asked for when a base was planned, whatever became of it. The leg gets the result of the job next to it.
BASE_DATABASE = "${{ needs.base.result != 'skipped' && format('database-base-{0}', matrix.bc_version) || '' }}"
BASE_RESULT = "${{ needs.base.result }}"
# What the full-run shards of bc-leg.yml wait for: no base in the plan, or a base that exists and the ids of its apps.
SHARD_NEEDS_BASE = "(inputs.base_database == '' || (inputs.base_result == 'success' && needs.base_plan.result == 'success'))"
# Minutes a publishing job has on top of its publish limit: setup and compile took up to 20, the tests of OnPrem up to 10 (runs of 2026-12-27 to 12-31).
ROOM_AFTER_PUBLISH = 45
# Inputs that go into a compile: with another value every app has another key and is compiled again.
SAME_IN_BASE = ('bc_version', 'bc_country', 'preprocessor_symbols', 'al_tool_version', 'runtime_version', 'bc_artifact_url')


def jobs(text):
    """{job name: its text} of the top-level `jobs:` section."""
    out, name, buf, in_jobs = {}, None, [], False
    for line in text.splitlines():
        if re.match(r'^jobs:\s*$', line):
            in_jobs = True
            continue
        if not in_jobs:
            continue
        m = re.match(r'^  ([A-Za-z0-9_-]+):\s*$', line)
        if m:
            if name:
                out[name] = '\n'.join(buf)
            name, buf = m.group(1), []
        elif name:
            buf.append(line)
    if name:
        out[name] = '\n'.join(buf)
    return out


def app_dirs(job_text):
    """Publish order of a job: its app_dirs, then its test_app_dirs."""
    dirs = []
    m = re.search(r'^ {6}app_dirs:\s*\|\s*\n((?: {8}\S.*\n?)+)', job_text, re.M)
    if m:
        dirs += [x.strip() for x in m.group(1).splitlines() if x.strip()]
    m = re.search(r'^ {6}test_app_dirs:\s*"([^"]*)"', job_text, re.M)
    if m:
        dirs += [x.strip() for x in m.group(1).split() if x.strip()]
    return dirs


def user_apps(job_text):
    """The test app dir of a job that uses the base: its shards are looked up under this key."""
    m = re.search(r'^ {6}test_app_dirs:\s*"([^"]*)"', job_text, re.M)
    return m.group(1).strip() if m else ''


def users(all_jobs):
    return {n: t for n, t in all_jobs.items() if n != BASE_JOB and re.search(r'^ {6}base_database:', t, re.M)}


def plan(ci_text, matrix, shards, slim_seeds):
    all_jobs = jobs(ci_text)
    if BASE_JOB not in all_jobs:
        raise SystemExit('ci.yml has no job %s' % BASE_JOB)
    base_dirs = app_dirs(all_jobs[BASE_JOB])
    apps = sorted({user_apps(t) for t in users(all_jobs).values()} - {''})
    include = []
    if not slim_seeds:
        for entry in matrix.get('include', []):
            v = entry['bc_version']
            # {} = the shard plan failed: every leg runs its range as one shard.
            if not shards or any(shards.get(v, {}).get(a, None) != [] for a in apps):
                include.append(entry)
    return {'base_matrix': {'include': include}, 'base_any': 'true' if include else 'false', 'base_app_dirs': base_dirs}


def check(ci_text):
    all_jobs = jobs(ci_text)
    if BASE_JOB not in all_jobs:
        return ['ci.yml has no job %s' % BASE_JOB]
    base = app_dirs(all_jobs[BASE_JOB])
    errors = []
    if not base:
        errors.append('job %s lists no apps' % BASE_JOB)
    found = users(all_jobs)
    if not found:
        errors.append('no job passes base_database')
    for name, text in sorted(found.items()):
        own = app_dirs(text)
        if own[:len(base)] != base:
            errors.append('job %s does not start with the apps of job %s (same dirs, same order): it would publish them in another order' % (name, BASE_JOB))
        # A job whose test app is in the base list (the main shards: al-language) skips the publish of that test app in the
        # test run (skip_publish_app_ids), so it must be the base's last app, published after every app it depends on.
        test_app = user_apps(text)
        if test_app in base and base[-1] != test_app:
            errors.append('job %s tests %s, which is in the base list but not its last app' % (name, test_app))
    return errors


def value(job_text, name):
    """The text of an input of a job, without quotes, or ''."""
    m = re.search(r'^ {6}%s:[ \t]*(.*?)[ \t]*$' % re.escape(name), job_text, re.M)
    return m.group(1).strip('"') if m else ''


def check_compile(ci_text):
    """COMPILE ONCE: the job base uploads its compiled apps, the jobs that wait for it take them (CONTRIBUTING.md, "Compile once")."""
    all_jobs = jobs(ci_text)
    base = all_jobs.get(BASE_JOB, '')
    main_app = (app_dirs(base) or [''])[-1]
    errors = []
    for name in ('upload_compiled_apps', 'start_bc_after_compile'):
        if value(base, name) != 'true':
            errors.append('job %s must set %s: true' % (BASE_JOB, name))
    for name, text in sorted(all_jobs.items()):
        if name == BASE_JOB:
            continue
        # The compile of the main app needs 4.6 GB: never next to SQL Server and BC.
        if main_app in app_dirs(text) and value(text, 'compile_first') != 'true':
            errors.append('job %s compiles %s: it must set compile_first: true' % (name, main_app))
    for name, text in sorted(users(all_jobs).items()):
        if value(text, 'compiled_apps') != COMPILED_APPS:
            errors.append('job %s must pass compiled_apps: %s' % (name, COMPILED_APPS))
        if not re.search(r'^ {4}needs:.*\b%s\b' % BASE_JOB, text, re.M):
            errors.append('job %s takes the apps of job %s but does not wait for it' % (name, BASE_JOB))
        for key in SAME_IN_BASE:
            if value(text, key) != value(base, key):
                errors.append('job %s: %s differs from job %s, so no compiled app would be reused' % (name, key, BASE_JOB))
    return errors


def check_no_fallback(ci_text, leg_text):
    """NO FALLBACK: without its base database a leg fails and starts no shard; it never publishes the base apps itself (CONTRIBUTING.md,
    "Publish once"). And every job that publishes the main app has time for it."""
    all_jobs, leg_jobs = jobs(ci_text), jobs(leg_text)
    errors = []
    for name, text in sorted(users(all_jobs).items()):
        for key, want in (('base_database', BASE_DATABASE), ('base_result', BASE_RESULT)):
            if value(text, key) != want:
                errors.append('job %s must pass %s: %s' % (name, key, want))
    m = re.search(r'^ {6}- id: base\n((?: {8}.*\n|\n)+)', all_jobs.get('prepare', ''), re.M)
    if not m:
        errors.append('job prepare has no step with the id base')
    elif re.search(r'^ {8}continue-on-error:', m.group(1), re.M):
        errors.append('job prepare: the step base must not continue on error, a failed plan would leave every leg to publish the base apps')
    cond = re.search(r'^ {4}if: (.*)$', leg_jobs.get('shard', ''), re.M)
    if not cond or ' && %s ' % SHARD_NEEDS_BASE not in cond.group(1):
        errors.append('bc-leg.yml: the `if` of job shard must contain && %s' % SHARD_NEEDS_BASE)
    base = all_jobs.get(BASE_JOB, '')
    defaults = {k: v for k, v in re.findall(r'^ {6}(timeout_minutes|publish_timeout): .*default: "?(\d+)"?', leg_text, re.M)}
    for where, get in (('job %s' % BASE_JOB, lambda k: value(base, k)), ('bc-leg.yml', lambda k: defaults.get(k, ''))):
        limit, publish = get('timeout_minutes'), get('publish_timeout')
        if not limit or not publish or int(limit) * 60 < int(publish) + ROOM_AFTER_PUBLISH * 60:
            errors.append('%s: timeout_minutes (%s) must be publish_timeout (%s s) plus %d minutes or more' % (where, limit, publish, ROOM_AFTER_PUBLISH))
    return errors


def ids(dirs, repo='.'):
    out = []
    for d in dirs:
        with open(os.path.join(repo, d, 'app.json'), encoding='utf-8-sig') as f:
            out.append(json.load(f)['id'].lower())
    return out


def emit(values, github):
    for k, v in values.items():
        text = v if isinstance(v, str) else json.dumps(v, separators=(',', ':')) if isinstance(v, dict) else '\n'.join(v)
        print('%s=%s' % (k, text.replace('\n', ' ')))
        if github:
            with open(os.environ['GITHUB_OUTPUT'], 'a') as f:
                f.write('%s<<EOF_CI_BASE\n%s\nEOF_CI_BASE\n' % (k, text))


def main(argv=None):
    p = argparse.ArgumentParser()
    sub = p.add_subparsers(dest='cmd', required=True)
    a = sub.add_parser('plan')
    a.add_argument('--ci-yml', required=True)
    a.add_argument('--versions', required=True)
    a.add_argument('--shards', default='{}')
    a.add_argument('--slim-seeds', default='')
    a.add_argument('--github', action='store_true')
    b = sub.add_parser('ids')
    b.add_argument('--dirs', required=True)
    b.add_argument('--repo', default='.')
    b.add_argument('--github', action='store_true')
    c = sub.add_parser('check')
    c.add_argument('--ci-yml', required=True)
    c.add_argument('--leg-yml', required=True)
    args = p.parse_args(argv)
    if args.cmd == 'plan':
        with open(args.ci_yml, encoding='utf-8') as f:
            emit(plan(f.read(), json.loads(args.versions), json.loads(args.shards or '{}'), args.slim_seeds), args.github)
    elif args.cmd == 'ids':
        emit({'ids': ','.join(ids([x.strip() for x in args.dirs.splitlines() if x.strip()], args.repo))}, args.github)
    else:
        with open(args.ci_yml, encoding='utf-8') as f:
            text = f.read()
        with open(args.leg_yml, encoding='utf-8') as f:
            errors = check(text) + check_compile(text) + check_no_fallback(text, f.read())
        for e in errors:
            print('FAIL %s' % e)
        return 1 if errors else 0
    return 0


if __name__ == '__main__':
    sys.exit(main())
