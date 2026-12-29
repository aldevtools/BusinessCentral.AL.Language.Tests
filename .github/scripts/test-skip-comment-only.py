#!/usr/bin/env python3
"""Self-test for skip-comment-only.py: the AL comment scanner, and every rule that decides whether a push to a pull request
may reuse the green BC run of an earlier head. A fake API stands in for GitHub. Also checks that ci.yml wires the step."""
import importlib.util
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location('skip_comment_only', HERE / 'skip-comment-only.py')
sk = importlib.util.module_from_spec(spec)
spec.loader.exec_module(sk)

FAILED = []


def check(name, cond, detail=''):
    print('%s %s%s' % ('ok  ' if cond else 'FAIL', name, '' if cond else ': %s' % detail))
    if not cond:
        FAILED.append(name)


# ---------------------------------------------------------------------------------------------------------------- scanner

def same(a, b):
    na, nb = sk.normalize(a), sk.normalize(b)
    return na is not None and na == nb


def scanner():
    code = "codeunit 50000 \"X\"\n{\n    procedure P()\n    begin\n        Foo('a');\n    end;\n}\n"
    check('scanner: a line comment added', same(code, code.replace("Foo('a');", "Foo('a'); // note")))
    # line numbers are visible to tests (Code Coverage "Line No.", call stacks): every added or removed line is code
    check('scanner: a comment line added is code (line numbers shift)', not same(code, code.replace('    begin\n', '    begin\n        // note\n')))
    check('scanner: a comment line removed is code', not same(code.replace('    begin\n', '    begin\n        // note\n'), code))
    check('scanner: a block comment added over lines is code', not same(code, code.replace('    begin\n', '    begin\n        /* a\n b */\n')))
    check('scanner: a block comment that changes its number of lines is code', not same('x; /* a\nb */ y;', 'x; /* a\nb\nc */ y;'))
    check('scanner: a block comment with the same number of lines is equal', same('x; /* a\nb */ y;', 'x; /* c\nd e */ y;'))
    check('scanner: a blank line added is code', not same(code, code.replace('    begin\n', '\n    begin\n')))
    check('scanner: a blank line removed is code', not same(code.replace('    begin\n', '\n    begin\n'), code))
    check('scanner: a comment text changed on its line is equal', same('x;\n// one\ny;', 'x;\n// two and more\ny;'))
    check('scanner: a comment line turned blank keeps the line', same('x;\n// one\ny;', 'x;\n\ny;'))
    check('scanner: trailing blanks of a line are ignored', same(code, code.replace('    begin\n', '    begin   \n')))
    check('scanner: a block comment on one line added', same(code, code.replace('Foo();', 'Foo(); /* n */')))
    check('scanner: a comment changed', same(code.replace('begin', 'begin // one'), code.replace('begin', 'begin // two')))
    check('scanner: code changed is code', not same(code, code.replace("'a'", "'b'")))
    check('scanner: a token added is code', not same(code, code.replace("Foo('a');", "Foo('a'); Bar();")))
    check('scanner: indentation changed is code', not same(code, code.replace('        Foo', '    Foo')))
    check('scanner: CRLF against LF is code', not same(code, code.replace('\n', '\r\n')))
    check('scanner: a comment between tokens is not glued', not same('a /**/ b', 'ab') and not same('a/**/b', 'ab'))
    check('scanner: // in a string is no comment', not same("x := 'a//b';", "x := 'a';"))
    check('scanner: /* in a string is no comment', not same("x := 'a/*b'; y := 1; // */", "x := 'a'; y := 1;"))
    check('scanner: string change after // inside it', not same("x := 'http://a';", "x := 'http://b';"))
    check('scanner: escaped quote keeps the string open', not same("x := 'it''s // not'; y := 1;", "x := 'it''s '; y := 1;"))
    check('scanner: a comment after an escaped quote string is a comment', same("x := 'it''s'; // c", "x := 'it''s';"))
    check('scanner: // in a quoted identifier is no comment', not same('Rec."A//B" := 1;', 'Rec."A" := 1;'))
    check('scanner: an apostrophe in a comment is no string', same("x := 1; // don't\ny := 2;", 'x := 1;\ny := 2;'))
    check('scanner: a quote in a comment is no identifier', same('x := 1; // say "hi\ny := 2;', 'x := 1;\ny := 2;'))
    check('scanner: #pragma line with a comment is code', not same('#pragma warning disable AL0432 // a', '#pragma warning disable AL0432 // b'))
    check('scanner: #if line with a comment is code', not same('#if BC27PLUS // a\nx;\n#endif', '#if BC27PLUS // b\nx;\n#endif'))
    check('scanner: #region line with a comment is code', not same('#region Foo // a\n#endregion', '#region Foo // b\n#endregion'))
    check('scanner: a #pragma line added is code', not same('x;\n', '#pragma warning disable AL0432\nx;\n'))
    check('scanner: a comment after an indented #if line is code', not same('   #if A // a\n#endif', '   #if A // b\n#endif'))
    for d in ('// @expect AL0118', '// @from 28', '// @until 27', '// @target OnPrem', '// @depends A', '// @tags x',
              '// singleinstance-shared-on-purpose: x', '// Cited CI runs: 1', '/* @expect AL0118 */'):
        a = 'x;\n' + d + '\n'
        more = d[:-3] + ' more */' if d.endswith('*/') else d + ' more'
        check('scanner: a comment a script reads (%s) is code' % d, not same(a, a.replace(d, more)))
    check('scanner: a CLAIM line is a comment', same('x;\n// CLAIM: a\n', 'x;\n// CLAIM: b\n'))
    check('scanner: an unterminated string is not understood', sk.normalize("x := 'abc;\n") is None)
    check('scanner: a string over a line end is not understood', sk.normalize("x := 'abc\ndef';\n") is None)
    check('scanner: an unterminated quoted identifier is not understood', sk.normalize('x := "abc;\n') is None)
    check('scanner: an unterminated block comment is not understood', sk.normalize('x; /* abc\n') is None)
    check('scanner: a BOM is part of the file', not same('\ufeffx;', 'x;'))


# ------------------------------------------------------------------------------------------------------------ the decision

HEAD, PREV, OLD = 'h' * 40, 'p' * 40, 'o' * 40
BC = ['BC %s / test' % v for v in ('27.5', '28.5', '29.0')] + ['BC OnPrem %s / test' % v for v in ('27.5', '28.5', '29.0')] \
    + ['BC OnPrem DotNet %s / test' % v for v in ('27.5', '28.5', '29.0')]
CODE = "codeunit 50000 \"X\"\n{\n    procedure P()\n    begin\n        Foo();\n    end;\n}\n"


class Fake:
    """GitHub, as the script sees it. files: {(sha, path): bytes}. runs: {sha: [run]}. jobs: {run id: {name: conclusion}}."""

    def __init__(self, **kw):
        self.pr_data = dict(head_sha=HEAD, head_ref='topic', head_repo='o/r', number=5, base_ref='master', labels=[])
        self.pr_data.update(kw.pop('pr', {}))
        self.required = kw.pop('required', BC + ['Object IDs must be unique and in range', 'Coverage facts must not shrink'])
        self.commits = kw.pop('commits', [OLD, PREV, HEAD])
        self.runs = kw.pop('runs', {PREV: [self.run(1, PREV)]})
        self.jobs = kw.pop('jobs', {1: {n: 'success' for n in BC}})
        self.skipped = kw.pop('skipped', set())  # ids of runs whose step SKIP_MARK succeeded
        self.compares = kw.pop('compares', {})
        self.files = kw.pop('files', {})
        self.fail = kw.pop('fail', None)
        assert not kw, kw

    @staticmethod
    def run(i, sha, branch='topic', repo='o/r', event='pull_request'):
        return {'id': i, 'head_sha': sha, 'head_branch': branch, 'head_repository': {'full_name': repo}, 'event': event,
                'html_url': 'https://github.com/o/r/actions/runs/%d' % i, 'created_at': '2026-12-20T10:00:%02dZ' % i}

    def _guard(self, what):
        if self.fail == what:
            raise sk.ApiError(what)

    def pull(self, n):
        self._guard('pull')
        return self.pr_data

    def required_checks(self, base_ref):
        self._guard('required')
        return self.required

    def pr_commits(self, n):
        self._guard('commits')
        return self.commits

    def workflow_runs(self, sha):
        self._guard('runs')
        return self.runs.get(sha, [])

    def run_jobs(self, run_id):
        self._guard('jobs')
        return self.jobs.get(run_id, {})

    def run_skipped(self, run_id):
        self._guard('jobs')
        return run_id in self.skipped

    def compare(self, a, b):
        self._guard('compare')
        return self.compares.get((a, b), {'status': 'ahead', 'total_commits': 1, 'commits': [{'sha': b, 'parents': [{'sha': a}]}], 'files': []})

    def file(self, path, sha):
        self._guard('file')
        return self.files.get((sha, path))


def cmp_(files, status='ahead', commits=None, total=None):
    commits = commits if commits is not None else [{'sha': HEAD, 'parents': [{'sha': PREV}]}]
    return {(PREV, HEAD): {'status': status, 'total_commits': len(commits) if total is None else total, 'commits': commits,
                           'files': [f if isinstance(f, dict) else {'filename': f[0], 'status': f[1]} for f in files]}}


def decide(api, checkout_head=HEAD, **kw):
    return sk.decide(api, 5, HEAD, checkout_head=checkout_head, **kw)


def al_change(path='tests/a/X.al', new=None, old=CODE):
    return {(PREV, path): old.encode(), (HEAD, path): (new if new is not None else old.replace('Foo();', 'Foo(); // note')).encode()}


def decisions():
    p = 'tests/a/X.al'
    api = Fake(compares=cmp_([(p, 'modified')]), files=al_change())
    skip, why = decide(api)
    check('a comment-only .al change after a green head: skip', skip, why)
    check('the reason names the green run and both heads', 'runs/1' in why and PREV[:7] in why and HEAD[:7] in why, why)
    check('the reason is one line', '\n' not in why, why)

    api = Fake(compares=cmp_([('docs/x.md', 'modified'), ('README.md', 'modified')]))
    check('.md files only: skip', decide(api)[0], decide(api)[1])

    api = Fake(compares=cmp_([]))
    check('the same tree (no file differs): skip', decide(api)[0], decide(api)[1])

    api = Fake(compares=cmp_([(p, 'modified')]), files=al_change(new=CODE.replace('Foo();', 'Bar();')))
    check('a code change in a .al file: run', not decide(api)[0])

    for st_ in ('added', 'removed', 'renamed', 'copied', 'changed'):
        api = Fake(compares=cmp_([(p, st_)]), files=al_change())
        check('a %s .al file: run' % st_, not decide(api)[0], decide(api)[1])
    api = Fake(compares=cmp_([{'filename': 'tests/a/Y.al', 'status': 'modified', 'previous_filename': p}]), files=al_change())
    check('a renamed file with a previous name: run', not decide(api)[0])
    api = Fake(compares=cmp_([('docs/new.md', 'added')]))
    check('an added .md file: run (added, deleted and renamed files count as code)', not decide(api)[0])

    for other in ('tests/a/app.json', '.github/workflows/ci.yml', '.github/scripts/x.py', 'tests/a/x.xlf', 'tests/a/x.rdlc',
                  'tests/a/list.txt', 'tests/a/_fixtures/x.al.bak', 'tests/rename-map.tsv', 'Makefile', 'tests/a/X.AL', 'README.MD'):
        api = Fake(compares=cmp_([(other, 'modified')]))
        check('file type of %s counts as code: run' % other, not decide(api)[0])
    api = Fake(compares=cmp_([(p, 'modified'), ('tests/a/app.json', 'modified')]), files=al_change())
    check('a comment-only .al file next to an app.json change: run', not decide(api)[0])

    api = Fake(compares=cmp_([(p, 'modified')]), files={(PREV, p): CODE.encode(), (HEAD, p): b"x := 'abc;\n"})
    check('a head file the scanner does not understand: run', not decide(api)[0])
    api = Fake(compares=cmp_([(p, 'modified')]), files={(PREV, p): CODE.encode()})
    check('a head file that cannot be read: run', not decide(api)[0])
    api = Fake(compares=cmp_([(p, 'modified')]), files={(HEAD, p): CODE.encode()})
    check('an earlier file that cannot be read: run', not decide(api)[0])
    api = Fake(compares=cmp_([(p, 'modified')]), files={(PREV, p): b'\xff\xfe', (HEAD, p): b'\xff\xfe'})
    check('a file that is no UTF-8: run', not decide(api)[0])

    # the earlier head
    api = Fake(compares=cmp_([('x.md', 'modified')]), jobs={1: {**{n: 'success' for n in BC}, 'BC 29.0 / test': 'failure'}})
    check('one required BC check red: run', not decide(api)[0])
    for state in ('cancelled', 'in_progress', None):
        api = Fake(compares=cmp_([('x.md', 'modified')]), jobs={1: {**{n: 'success' for n in BC}, 'BC OnPrem 28.5 / test': state}})
        check('one required BC check %s: run' % state, not decide(api)[0])
    api = Fake(compares=cmp_([('x.md', 'modified')]), jobs={1: {n: 'success' for n in BC[:-1]}})
    check('one required BC check missing: run', not decide(api)[0])
    api = Fake(compares=cmp_([('x.md', 'modified')]), runs={})
    check('no earlier run: run', not decide(api)[0])
    api = Fake(compares=cmp_([('x.md', 'modified')]), runs={PREV: [Fake.run(1, PREV, branch='other')]})
    check('a run of another branch: ignored, run', not decide(api)[0])
    api = Fake(compares=cmp_([('x.md', 'modified')]), runs={PREV: [Fake.run(1, PREV, repo='fork/r')]})
    check('a run of another repository: ignored, run', not decide(api)[0])
    api = Fake(compares=cmp_([('x.md', 'modified')]), runs={PREV: [Fake.run(1, PREV, event='workflow_dispatch')]})
    check('a run of another event: ignored, run', not decide(api)[0])
    api = Fake(compares=cmp_([('x.md', 'modified')]), runs={PREV: [Fake.run(2, PREV), Fake.run(1, PREV)]},
               jobs={2: {n: 'failure' for n in BC}, 1: {n: 'success' for n in BC}})
    check('two runs of a head, one green: the green one counts', decide(api)[0] and 'runs/1' in decide(api)[1], decide(api)[1])
    api = Fake(compares=cmp_([('x.md', 'modified')]), required=['Object IDs must be unique and in range'])
    check('no required BC check known: run', not decide(api)[0])
    api = Fake(compares=cmp_([('x.md', 'modified')]), required=['BC 29.0 / test', 'BC 28.5 / test'], jobs={1: {'BC 29.0 / test': 'success'}})
    check('a required BC check the earlier run lacks: run', not decide(api)[0])
    api = Fake(compares=cmp_([('x.md', 'modified')]), required=BC[:2], jobs={1: {n: 'success' for n in BC[:2]}})
    check('the required list decides which checks must be green', decide(api)[0])

    # every `BC ` job of the earlier run counts, not only the required ones
    legs = {n: 'success' for n in BC}
    extra = {'BC Install Session 29.0 / test': 'success', 'BC WebService 29.0': 'success', 'BC HttpsUrls 28.5 / shard 1 of 1 / test': 'success'}
    inner = {'BC 29.0 / slim_check': 'skipped', 'BC 29.0 / list_slim_results': 'skipped', 'BC 29.0 / slim shard ${{ matrix.shard.n }}': 'skipped',
             'BC GetUrl Bounds 29.0 / base_plan': 'skipped'}
    api = Fake(compares=cmp_([('x.md', 'modified')]), jobs={1: {**legs, **extra, **inner}})
    check('all legs green, the slim jobs of a leg skipped: skip', decide(api)[0], decide(api)[1])
    nothing = {'BC OnPrem 28.5 / test': 'skipped', 'BC Install Session 29.0 / test': 'skipped', 'BC WebService ${{ matrix.bc_version }}': 'skipped'}
    api = Fake(compares=cmp_([('x.md', 'modified')]), jobs={1: {**legs, **nothing}})
    check('legs without a shard and the web-service job skipped: skip', decide(api)[0], decide(api)[1])
    for name in ('BC HttpsUrls 28.5 / shard 1 of 1 / test', 'BC Install Session ${{ matrix.bc_version }}'):
        api = Fake(compares=cmp_([('x.md', 'modified')]), jobs={1: {**legs, **extra, name: 'skipped'}})
        check('a skipped shard or a leg that never started, %s: run' % name, not decide(api)[0])
    for name in extra:
        for state in ('failure', 'cancelled', None):
            api = Fake(compares=cmp_([('x.md', 'modified')]), jobs={1: {**legs, **extra, name: state}})
            check('a not required leg job %s is %s: run' % (name, state), not decide(api)[0])
    api = Fake(compares=cmp_([('x.md', 'modified')]), jobs={1: {**legs, **extra, 'BC 29.0 / slim_check': 'failure'}})
    check('a red inner job of a leg: run', not decide(api)[0])
    api = Fake(compares=cmp_([('x.md', 'modified')]), jobs={1: {**legs, **extra, 'BC 29.0 / slim_check': None}})
    check('an unfinished inner job of a leg: run', not decide(api)[0])

    # a run that skipped its legs tested nothing: the search goes on to a head that was tested
    legs = {n: 'success' for n in BC}

    def skipped_run(old_jobs, old_runs=True, old_code=CODE):
        old_head = {(OLD, HEAD): {**cmp_([(p, 'modified')])[(PREV, HEAD)]}}
        return Fake(compares={**cmp_([(p, 'modified')]), **old_head}, files={**al_change(), (OLD, p): old_code.encode()},
                    runs={PREV: [Fake.run(1, PREV)], **({OLD: [Fake.run(2, OLD)]} if old_runs else {})},
                    jobs={1: legs, 2: old_jobs}, skipped={1})
    skip, why = decide(skipped_run(legs))
    check('skipped run: an older tested head that differs in comments only: skip, and it is the one named', skip and 'runs/2' in why, why)
    check('skipped run: the older head is red: run', not decide(skipped_run({**legs, 'BC 29.0 / test': 'failure'}))[0])
    check('skipped run: the older head has no run: run', not decide(skipped_run(legs, old_runs=False))[0])
    check('skipped run: the older tested head differs in code: run', not decide(skipped_run(legs, old_code=CODE.replace('Foo();', 'Bar();')))[0])

    # many skipped heads in a row: one look at each run, no recursion
    heads = [c * 40 for c in 'abcdefgk']
    api = Fake(commits=heads + [HEAD], runs={s: [Fake.run(i, s)] for i, s in enumerate(heads)}, jobs={i: legs for i in range(8)},
               skipped=set(range(1, 8)), files={**al_change(), (heads[0], p): CODE.encode()},
               compares={(heads[0], HEAD): cmp_([(p, 'modified')])[(PREV, HEAD)]})
    calls = []
    read = api.run_jobs
    api.run_jobs = lambda run_id: calls.append(run_id) or read(run_id)
    skip, why = decide(api)
    check('eight heads, seven skipped: skip by the first, which was tested', skip and 'runs/0' in why, why)
    check('eight heads: the jobs of each run are read once', sorted(calls) == list(range(8)), calls)

    # history
    merge = [{'sha': 'm' * 40, 'parents': [{'sha': PREV}, {'sha': 'z' * 40}]}, {'sha': HEAD, 'parents': [{'sha': 'm' * 40}]}]
    api = Fake(compares=cmp_([('x.md', 'modified')], commits=merge))
    check('master merged into the branch since the green head: run', not decide(api)[0])
    for status in ('diverged', 'behind'):
        api = Fake(compares=cmp_([('x.md', 'modified')], status=status))
        check('the earlier head is not an ancestor (%s): run' % status, not decide(api)[0])
    api = Fake(compares=cmp_([('x.md', 'modified')], total=300))
    check('more commits than the API lists: run', not decide(api)[0])
    api = Fake(compares=cmp_([('x.md', 'modified')] * 300))
    check('300 files (the API cuts the list): run', not decide(api)[0])
    api = Fake(commits=[OLD, PREV])
    check('the head is not in the commits of the pull request: run', not decide(api)[0])
    api = Fake(commits=[HEAD])
    check('no earlier head: run', not decide(api)[0])
    api = Fake(compares=cmp_([('x.md', 'modified')]))
    check('the checkout is not the head of the pull request: run', not decide(api, checkout_head='c' * 40)[0])
    api = Fake(compares=cmp_([('x.md', 'modified')]), commits=['f' * 40, PREV, HEAD, 'n' * 40])
    check('a newer push after this run started: the commits up to this head decide', decide(api)[0], decide(api)[1])

    # a revert: the newest green head differs in code, an older green head differs in comments only
    older = {(OLD, HEAD): {'status': 'ahead', 'total_commits': 2, 'commits': [{'sha': PREV, 'parents': [{'sha': OLD}]},
                                                                           {'sha': HEAD, 'parents': [{'sha': PREV}]}],
                           'files': [{'filename': p, 'status': 'modified'}]}}
    cmps = {**cmp_([(p, 'modified')]), **older}
    files = {(PREV, p): CODE.replace('Foo();', 'Bar();').encode(), (OLD, p): CODE.encode(), (HEAD, p): CODE.replace('Foo();', 'Foo(); // c').encode()}
    api = Fake(compares=cmps, files=files, runs={PREV: [Fake.run(1, PREV)], OLD: [Fake.run(2, OLD)]},
               jobs={1: {n: 'success' for n in BC}, 2: {n: 'success' for n in BC}})
    skip, why = decide(api)
    check('an older green head that differs in comments only is used', skip and 'runs/2' in why, why)

    # no label, no bump
    for kw, name in (({'labels': ['full-run']}, 'the label full-run'), ({'head_ref': 'al-runtime-rs-staging'}, 'a corpus bump')):
        api = Fake(compares=cmp_([('x.md', 'modified')]), pr=kw, runs={PREV: [Fake.run(1, PREV, branch=kw.get('head_ref', 'topic'))]})
        check('%s: always a full run' % name, not decide(api)[0], decide(api)[1])

    # every API failure runs the tests
    for what in ('pull', 'required', 'commits', 'runs', 'jobs', 'compare', 'file'):
        api = Fake(compares=cmp_([(p, 'modified')]), files=al_change(), fail=what)
        skip, why = decide(api)
        check('API failure (%s): run, with a reason' % what, not skip and why, (skip, why))

    # the pull request answer must match the run
    api = Fake(compares=cmp_([('x.md', 'modified')]), pr={'head_sha': 'q' * 40})
    check('the pull request has moved on (head differs): the commits up to this head decide', decide(api)[0], decide(api)[1])


# ------------------------------------------------------------------------------------------------------------ shards, ci.yml

def shards():
    plan = {'27.5': {'tests/al-language': [{'n': '1 of 2', 'range': '1..2'}, {'n': '2 of 2', 'range': '3..4'}], 'tests/x': []},
            '29.0': {'tests/al-language': [{'n': '1 of 1', 'range': '1..2'}]}}
    out = json.loads(sk.emptied(json.dumps(plan)))
    check('emptied: every leg of every version gets []', out == {'27.5': {'tests/al-language': [], 'tests/x': []}, '29.0': {'tests/al-language': []}}, out)
    check('emptied: no plan, no answer', sk.emptied('') is None and sk.emptied('not json') is None and sk.emptied('[]') is None)


def workflow():
    ci = (HERE.parent / 'workflows' / 'ci.yml').read_text()
    check('ci.yml: no pull_request_target', 'pull_request_target' not in ci)
    m = re.search(r'\n      - id: skip\n(.*?)(?=\n      - id: |\n  [a-z-]+:\n)', ci, re.S)
    check('ci.yml: the prepare job has the step skip', m is not None)
    body = m.group(1) if m else ''
    check('ci.yml: the step skip runs on a pull request only', "github.event_name == 'pull_request'" in body, body)
    check('ci.yml: the step skip never fails the job', 'continue-on-error: true' in body, body)
    check('ci.yml: the step skip uses no secret', 'secrets.' not in body, body)
    check('ci.yml: the step skip reads the planned shards', 'steps.shards.outputs.shards' in body, body)
    i = lambda s: ci.index(s)
    check('ci.yml: a step marks the skipped run', 'name: ' + sk.SKIP_MARK in ci and "steps.skip.outputs.skip == 'true'" in ci)
    check('ci.yml: the order is shards, skip, base', i('- id: shards') < i('- id: skip') < i('- id: base'))
    check('ci.yml: the job output shards prefers the emptied plan',
          re.search(r"shards: \$\{\{ steps\.skip\.outputs\.shards \|\| steps\.shards\.outputs\.shards \|\| '\{\}' \}\}", ci) is not None)
    check('ci.yml: the base plan reads the emptied plan',
          re.search(r"SHARDS: \$\{\{ steps\.skip\.outputs\.shards \|\| steps\.shards\.outputs\.shards \}\}", ci) is not None)
    check('ci.yml: the web-service job does not start BC when the tests are skipped',
          'SKIP_TESTS: ${{ steps.skip.outputs.skip }}' in ci and re.search(r'skip_tests: \$\{\{ steps\.skip\.outputs\.skip \}\}', ci) is not None)
    check('ci.yml: the planned shards are read in three places only: the job output, the step skip and the step base',
          ci.count('steps.shards.outputs.shards') == 3, ci.count('steps.shards.outputs.shards'))


def main():
    scanner()
    decisions()
    shards()
    workflow()
    if FAILED:
        print('%d failed: %s' % (len(FAILED), ', '.join(FAILED)))
        return 1
    print('all passed')
    return 0


if __name__ == '__main__':
    sys.exit(main())
