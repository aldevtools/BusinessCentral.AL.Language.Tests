#!/usr/bin/env python3
"""Skip the BC test legs of a pull request push that changes nothing a test can see (CONTRIBUTING.md, "Push that changes only comments").

    skip-comment-only.py decide --repo OWNER/REPO --pr N --head SHA [--checkout-head SHA] [--shards JSON] [--github]

Every push to a pull request used to run the whole selected test matrix again, also a push of a comment. The legs are
skipped when ALL of these hold; any doubt, any API error and any unreadable file means "run the tests":

  1. The pull request has no label `full-run` and is not the corpus bump (head branch al-runtime-rs-staging).
  2. An earlier head of the SAME pull request (one of its commits, found through the API, never through a commit
     message) has a run of ci.yml for the event pull_request, from the same head repository and branch, in which every
     required BC check of the base branch ruleset and every other job whose name starts with `BC ` (all legs, also the not
     required ones and the web-service leg) has the conclusion success (bc_jobs_green). If that run skipped its legs by this
     rule, its own reference head must have been tested in the same way.
  3. The earlier head is an ancestor of this head, and no commit in between is a merge (master merged into the branch
     brings code that the green run did not test), and the API lists every commit and every file of the comparison.
  4. Every file that differs is either a `.md` file, or a `.al` file that exists on both sides and has the same text once
     every comment blanked in place (`normalize`, byte for byte, trailing blanks of a line excepted). Line numbers are
     visible to tests (Code Coverage "Line No.", call stacks), so an added or removed line, also a comment or blank line, is code. A file that
     was added, deleted, renamed or copied, and any other file type (app.json, yml, py, xlf, rdlc, txt, tsv), is code.

`normalize` is a real scanner of AL: `//` and `/* */` outside text literals ('..' with '' as the escape) and outside
quoted identifiers (".."). Not understood (a literal or comment that does not end) means code. Three kinds of comment
are kept, so that changing them is a code change: a comment on a preprocessor line (`#if`, `#pragma`, `#region` ...),
and a comment that a script of this repository reads as data (DIRECTIVES below). No leg reads one of them, but the
tests of the cheap checks run on every head anyway, and a wrong skip would merge an untested change.

The earlier green run may itself have skipped its legs by this rule (its step SKIP_MARK succeeded). Then it counts only when its own
reference head was tested, up to MAX_CHAIN steps back.
Master that moved without a merge into the branch is not a reason to run: a pull request is never tested again after master moves
unless it is pushed with code (the merge train tests the merge).

--shards JSON is the shard plan of the prepare job. When the legs are skipped, `shards=` is that plan with every leg set
to [] (bc-leg.yml: a leg without a shard reports success without starting BC). Outputs (--github): skip=true|false, shards.
Without --github it is a dry run: it prints the decision and writes nothing (GH_TOKEN or a gh login reads the API).
"""
import argparse
import json
import os
import re
import subprocess
import sys
import urllib.parse

# Comments that scripts of this repository read as data. A change of one is a code change. check-must-not-compile.py and
# facts.py read the `// @expect/@from/@until/@target/@depends` header, check-singleinstance-fixture-owners.py the
# `singleinstance-shared-on-purpose` marker, check-cited-runs.py the "Cited CI runs" lines. No BC leg reads a comment
# (select-tests.py, slim-app.py and ci-shards.py drop them); `@tags` is kept in case a script starts to.
DIRECTIVES = re.compile(r'@(?:expect|from|until|target|depends|tags)\b|singleinstance-shared-on-purpose|Cited CI runs?|select-tests|ci-skip', re.I)
FULL_RUN_LABEL = 'full-run'
BUMP_BRANCH = 'al-runtime-rs-staging'
WORKFLOW = 'ci.yml'
MAX_CANDIDATES = 12  # earlier heads looked at, newest first
MAX_CHAIN = 4  # skipped runs followed back to a run that tested
SKIP_MARK = 'The BC legs were skipped (comment-only push)'  # step of job prepare in ci.yml, runs only when the step skip skipped
MAX_FILES = 100  # more differing files than this: run (the API lists at most 300)
API_FILE_LIMIT = 300
API_COMMIT_LIMIT = 250


class ApiError(Exception):
    pass


# ------------------------------------------------------------------------------------------------------------- the scanner

def normalize(text):
    """The text with every comment blanked in place, or None when the scanner does not understand it.
    Line numbers are visible to tests (Code Coverage "Line No.", "line N" in call stacks), so every newline stays and a
    blank line is kept: an added or removed line, a comment too, makes the text differ. A comment becomes one space
    (it still separates two tokens), a block comment keeps its newlines; a line loses its trailing blanks."""
    out = []
    i, n = 0, len(text)
    preprocessor = False  # the current line starts with '#'
    line_start = True  # only blanks so far on this line
    while i < n:
        c = text[i]
        if c == '\n':
            out.append(c)
            i += 1
            preprocessor, line_start = False, True
            continue
        if c in ' \t\r':
            out.append(c)
            i += 1
            continue
        if line_start and c == '#':
            preprocessor = True
        line_start = False
        if c == "'":
            j = i + 1
            while True:
                j = text.find("'", j)
                if j < 0:
                    return None
                if text.startswith("''", j):
                    j += 2
                    continue
                break
            lit = text[i:j + 1]
            if '\n' in lit:
                return None
            out.append(lit)
            i = j + 1
        elif c == '"':
            j = text.find('"', i + 1)
            if j < 0 or '\n' in text[i:j]:
                return None
            out.append(text[i:j + 1])
            i = j + 1
        elif text.startswith('//', i):
            j = text.find('\n', i)
            j = n if j < 0 else j
            if preprocessor or DIRECTIVES.search(text[i:j]):
                out.append(text[i:j])
            i = j
        elif text.startswith('/*', i):
            j = text.find('*/', i + 2)
            if j < 0:
                return None
            comment = text[i:j + 2]
            out.append(comment if preprocessor or DIRECTIVES.search(comment) else ' ' + '\n' * comment.count('\n'))
            if '\n' in comment:
                preprocessor = False
            i = j + 2
        else:
            out.append(c)
            i += 1
    lines = ''.join(out).split('\n')
    return '\n'.join(l.rstrip(' \t') for l in lines)


def comment_only_difference(old, new):
    """True when two byte strings of a .al file differ in comments and blank lines only (both must be understood)."""
    try:
        a, b = normalize(old.decode('utf-8')), normalize(new.decode('utf-8'))
    except UnicodeDecodeError:
        return False
    return a is not None and a == b


# ------------------------------------------------------------------------------------------------------------------ GitHub

class Api:
    """The read-only calls of the decision, through the gh CLI (GH_TOKEN). Any failure raises ApiError."""

    def __init__(self, repo):
        self.repo = repo

    def _gh(self, *args):
        p = subprocess.run(['gh', 'api', *args], capture_output=True)
        if p.returncode != 0:
            raise ApiError('gh api %s: %s' % (' '.join(args[:1]), p.stderr.decode(errors='replace').strip()[:200]))
        return p.stdout

    def _json(self, path):
        return json.loads(self._gh(path))

    def _lines(self, path, jq):
        out = self._gh('--paginate', path, '--jq', jq + ' | tojson').decode()
        return [json.loads(l) for l in out.splitlines() if l.strip()]

    def pull(self, n):
        d = self._json('repos/%s/pulls/%d' % (self.repo, n))
        return {'head_sha': d['head']['sha'], 'head_ref': d['head']['ref'], 'head_repo': (d['head']['repo'] or {}).get('full_name', ''),
                'base_ref': d['base']['ref'], 'number': n, 'labels': [l['name'] for l in d['labels']]}

    def required_checks(self, base_ref):
        return self._lines('repos/%s/rules/branches/%s' % (self.repo, urllib.parse.quote(base_ref, safe='')),
                           '.[] | select(.type == "required_status_checks") | .parameters.required_status_checks[].context')

    def pr_commits(self, n):
        return self._lines('repos/%s/pulls/%d/commits?per_page=100' % (self.repo, n), '.[].sha')

    def workflow_runs(self, sha):
        return self._lines('repos/%s/actions/workflows/%s/runs?head_sha=%s&per_page=100' % (self.repo, WORKFLOW, sha), '.workflow_runs[]')

    def run_jobs(self, run_id):
        """{job name: conclusion} of the latest attempt."""
        jobs = self._lines('repos/%s/actions/runs/%d/jobs?filter=latest&per_page=100' % (self.repo, run_id), '.jobs[] | {name, conclusion}')
        return {j['name']: j['conclusion'] for j in jobs}

    def run_skipped(self, run_id):
        """True when the run skipped its legs by this script: its step SKIP_MARK succeeded."""
        steps = self._lines('repos/%s/actions/runs/%d/jobs?filter=latest&per_page=100' % (self.repo, run_id), '.jobs[] | .steps[]? | {name, conclusion}')
        return any(x['name'] == SKIP_MARK and x['conclusion'] == 'success' for x in steps)

    def compare(self, a, b):
        return self._json('repos/%s/compare/%s...%s?per_page=%d' % (self.repo, a, b, API_FILE_LIMIT))

    def file(self, path, sha):
        """The bytes of a file at a commit, or None."""
        try:
            return self._gh('-H', 'Accept: application/vnd.github.raw', 'repos/%s/contents/%s?ref=%s' % (self.repo, urllib.parse.quote(path), sha))
        except ApiError:
            return None


# ---------------------------------------------------------------------------------------------------------------- decision

def short(sha):
    return sha[:7]


def bc_jobs_green(jobs, required):
    """True when every required check and every job of the run that starts with `BC ` ended in success. The jobs a
    reusable workflow has inside a leg (`BC 29.0 / slim_check`, `/ drop_slim_results`, `/ slim shard ...`; a name with
    ' / ' that does not end in ' / test') are skipped in every green run, so there `skipped` counts as green. A red, cancelled,
    unfinished or missing job, and a skipped leg (a name without ' / ' or ending in ' / test'), does not."""
    if not all(jobs.get(name) == 'success' for name in required):
        return False
    for name, conclusion in jobs.items():
        if not name.startswith('BC ') or conclusion == 'success':
            continue
        inner = ' / ' in name and not name.endswith(' / test')
        if not (inner and conclusion == 'skipped'):
            return False
    return True


def green_run(api, sha, required, pr, depth=0):
    """The newest run of ci.yml for this pull request at `sha` that tested it, or None: every `BC ` job of it is green
    (bc_jobs_green), and when this step itself skipped its legs (the step SKIP_MARK), the head it relied on was tested too (`tested_by`)."""
    runs = [r for r in api.workflow_runs(sha) if r.get('event') == 'pull_request' and r.get('head_sha') == sha
            and r.get('head_branch') == pr['head_ref'] and (r.get('head_repository') or {}).get('full_name') == pr['head_repo']]
    for r in sorted(runs, key=lambda r: r.get('created_at', ''), reverse=True):
        if not bc_jobs_green(api.run_jobs(r['id']), required):
            continue
        if api.run_skipped(r['id']) and (depth >= MAX_CHAIN or tested_by(api, sha, required, pr, depth + 1) is None):
            continue
        return r
    return None


def tested_by(api, head, required, pr, depth):
    """(earlier head, run) that really tested `head` through a chain of comment-only pushes, or None. Reads the pull request
    commits the way _decide does, so a skipped run counts as tested only when its own reference head was."""
    commits = api.pr_commits(pr['number'])
    if head not in commits:
        return None
    for sha in commits[:commits.index(head)][::-1][:MAX_CANDIDATES]:
        run = green_run(api, sha, required, pr, depth)
        if run is not None and only_comments(api, sha, head)[0]:
            return sha, run
    return None


def only_comments(api, earlier, head):
    """(True, [paths]) when `head` differs from `earlier` in comment text and .md files only, else (False, why)."""
    cmp_ = api.compare(earlier, head)
    if cmp_.get('status') != 'ahead':
        return False, 'the earlier head %s is not an ancestor of the head (compare: %s)' % (short(earlier), cmp_.get('status'))
    commits = cmp_.get('commits') or []
    if cmp_.get('total_commits') != len(commits) or len(commits) >= API_COMMIT_LIMIT:
        return False, 'the comparison lists only %d of %s commits' % (len(commits), cmp_.get('total_commits'))
    merges = [c['sha'] for c in commits if len(c.get('parents') or []) != 1]
    if merges:
        return False, 'commit %s between the heads is a merge' % short(merges[0])
    files = cmp_.get('files') or []
    if len(files) >= API_FILE_LIMIT or len(files) > MAX_FILES:
        return False, '%d files differ (more than are compared)' % len(files)
    paths = []
    for f in files:
        path = f['filename']
        if f.get('status') != 'modified' or f.get('previous_filename'):
            return False, '%s was %s: counts as code' % (path, f.get('status'))
        if path.endswith('.md'):
            pass
        elif path.endswith('.al'):
            old, new = api.file(path, earlier), api.file(path, head)
            if old is None or new is None:
                return False, '%s could not be read' % path
            if not comment_only_difference(old, new):
                return False, '%s differs in code' % path
        else:
            return False, '%s is neither a .al nor a .md file: counts as code' % path
        paths.append(path)
    return True, paths


def decide(api, pr_number, head, checkout_head=None):
    """(skip, one line why). Never raises: an API error means (False, reason)."""
    try:
        return _decide(api, pr_number, head, checkout_head)
    except ApiError as e:
        return False, 'Tests run: GitHub did not answer (%s)' % e
    except (KeyError, ValueError, TypeError) as e:
        return False, 'Tests run: an answer of GitHub was not understood (%s: %s)' % (type(e).__name__, e)


def _decide(api, n, head, checkout_head):
    if checkout_head is not None and checkout_head != head:
        return False, 'Tests run: the checkout (%s) is not the head of the pull request (%s)' % (short(checkout_head), short(head))
    pr = api.pull(n)
    if FULL_RUN_LABEL in pr['labels']:
        return False, 'Tests run: the pull request has the label %s' % FULL_RUN_LABEL
    if pr['head_ref'] == BUMP_BRANCH:
        return False, 'Tests run: a corpus bump pull request always runs the tests'
    required = [c for c in api.required_checks(pr['base_ref']) if c.startswith('BC ')]
    if not required:
        return False, 'Tests run: no required BC check is known for %s' % pr['base_ref']
    commits = api.pr_commits(n)
    if head not in commits:
        return False, 'Tests run: the head %s is not among the commits of the pull request' % short(head)
    earlier = commits[:commits.index(head)][::-1][:MAX_CANDIDATES]
    if not earlier:
        return False, 'Tests run: no earlier head in this pull request'
    why = []
    for sha in earlier:
        run = green_run(api, sha, required, pr)
        if run is None:
            continue
        ok, detail = only_comments(api, sha, head)
        if ok:
            return True, ('Tests skipped: head %s differs from %s only in comment text or .md files (%d file%s); every BC job '
                          'of that head is green in run %s (%s).' % (short(head), short(sha), len(detail), '' if len(detail) == 1 else 's',
                                                                       run['id'], run['html_url']))
        why.append('%s: %s' % (short(sha), detail))
    if not why:
        return False, 'Tests run: none of the last %d earlier heads has a run with every BC job green' % len(earlier)
    return False, 'Tests run: ' + '; '.join(why[:3])


def emptied(shards_json):
    """The shard plan {version: {app: [shards]}} with every list empty, or None when it is no such plan."""
    try:
        plan = json.loads(shards_json)
    except (TypeError, ValueError):
        return None
    if not isinstance(plan, dict) or not plan or not all(isinstance(v, dict) for v in plan.values()):
        return None
    return json.dumps({ver: {app: [] for app in apps} for ver, apps in plan.items()}, separators=(',', ':'))


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    sub = ap.add_subparsers(dest='cmd', required=True)
    d = sub.add_parser('decide')
    d.add_argument('--repo', required=True)
    d.add_argument('--pr', type=int, required=True)
    d.add_argument('--head', required=True, help='the head commit of the pull request that this run tests')
    d.add_argument('--checkout-head', help='the second parent of the merge commit that is checked out; must equal --head')
    d.add_argument('--shards', default='', help='the shard plan of the prepare job')
    d.add_argument('--github', action='store_true', help='write the outputs and the step summary')
    a = ap.parse_args(argv)
    skip, why = decide(Api(a.repo), a.pr, a.head, a.checkout_head)
    out = {}
    if skip and a.github:  # without --github (a dry run) nothing is written, so no plan is needed
        out['shards'] = emptied(a.shards)
        if out['shards'] is None:
            skip, why = False, 'Tests run: the shard plan is missing, so no leg can be skipped'
            out = {}
    print(why)
    if a.github:
        with open(os.environ['GITHUB_OUTPUT'], 'a') as f:
            f.write('skip=%s\n' % ('true' if skip else 'false'))
            for k, v in out.items():
                f.write('%s=%s\n' % (k, v))
        if os.environ.get('GITHUB_STEP_SUMMARY'):
            with open(os.environ['GITHUB_STEP_SUMMARY'], 'a') as f:
                f.write(why + '\n')
    return 0


if __name__ == '__main__':
    sys.exit(main())
