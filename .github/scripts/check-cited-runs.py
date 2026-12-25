#!/usr/bin/env python3
"""Fail a pull request that cites a CI run which is not a green run of its own branch.

Corpus files and PR bodies cite the run that measured a value ("run 49399252979", "CI run 49399252979", ".../actions/runs/49399252979").
A cited run counts when it is completed with conclusion success AND its commit belongs to the pull request branch (a commit in base..head).

An earlier commit of the branch is accepted when the citing file did not change in code between that commit and the head (open question 2
of corpus issue 2288, corpus issue 2305): the run still measured the code it is cited from. Changes in AL comments (`//` lines and
`/* */` blocks) and in whitespace do not count, so adding the citing line itself does not invalidate the run. Any other change does.
The PR body has no file, so any commit of the branch will do.

Only runs cited on lines the pull request adds or changes, and in the PR body, are checked, so old files never fail. A run id the base
tree already cites anywhere is old evidence that moved (restructure and consolidation pull requests copy citations), so it is skipped. Files under .github/ are
skipped (the checks and their fixtures name made-up runs).

A message names file, line, the run's state and, when there is one, the latest green ci.yml run of the PR head to cite instead.

Environment: GITHUB_TOKEN (actions: read), GITHUB_REPOSITORY, BASE_REF (e.g. origin/master), HEAD_SHA, PR_BODY. Self-test: test-cited-runs.py.
"""
import json
import os
import re
import subprocess
import sys
import urllib.request

# A line cites runs when it says "run" (or has an actions/runs URL); every number of 11+ digits on it is a run id (comment ids have 10).
RUN_WORD = re.compile(r'\bruns?\b|actions/runs/', re.I)
RUN_ID = re.compile(r'\b\d{11,}\b')


def cited_ids(text):
    return RUN_ID.findall(text) if RUN_WORD.search(text) else []


def code_of(text):
    """The AL code of a file: comments removed, whitespace outside literals folded to one space. Literals ('...' and "...") are kept as written."""
    out, i, n, gap = [], 0, len(text), False  # gap: whitespace or a comment lies between the last token and the next
    while i < n:
        c = text[i]
        if c in '\'"':  # a literal ends at its closing quote; a doubled quote is an escape and opens the next literal at once
            j = i + 1
            while j < n and text[j] != c and text[j] != '\n':
                j += 1
            out.append((' ' if gap and out else '') + text[i:j + 1])
            gap, i = False, j + 1
        elif text.startswith('//', i):
            gap = True
            while i < n and text[i] != '\n':
                i += 1
        elif text.startswith('/*', i):
            end = text.find('*/', i + 2)
            gap, i = True, n if end < 0 else end + 2
        elif c.isspace():
            gap, i = True, i + 1
        else:
            out.append((' ' if gap and out else '') + c)
            gap, i = False, i + 1
    return ''.join(out)


def added_lines(diff):
    """(file, line number, text) of every added line of a `git diff -U0`; deleted files and .github/ are skipped."""
    out, path, n = [], None, 0
    for raw in diff.splitlines():
        if raw.startswith('+++ '):
            path = raw[6:] if raw.startswith('+++ b/') else None
            if path and path.startswith('.github/'):
                path = None
        elif m := re.match(r'@@ -\S+ \+(\d+)', raw):
            n = int(m.group(1))
        elif path and raw.startswith('+'):
            out.append((path, n, raw[1:]))
            n += 1
    return out


def problems(cites, run_info, on_branch, unchanged_since, latest_green):
    """cites: [(file or None for the PR body, line, run id)]. The four callables are the only outside world (see test-cited-runs.py):
    run_info(id) -> {'status','conclusion','head_sha'} or None; on_branch(sha); unchanged_since(sha, file) (true when the file's code is the same, comments and whitespace aside); latest_green() -> id or None."""
    out = []
    for path, line, rid in cites:
        info = run_info(rid)
        where = f'{path}:{line}' if path else 'PR body'
        if info is None:
            why = 'does not exist in this repository'
        elif info['status'] != 'completed' or info['conclusion'] != 'success':
            why = f"is {info['status']}/{info['conclusion'] or 'no conclusion'}, not completed/success"
        elif not on_branch(info['head_sha']):
            why = f"ran on {info['head_sha'][:10]}, which is not a commit of this pull request"
        elif path and not unchanged_since(info['head_sha'], path):
            why = f"ran on {info['head_sha'][:10]}, an earlier commit, and the code of {path} changed since"
        else:
            continue
        green = latest_green()
        out.append(f"{where}: run {rid} {why}. " + (f'Cite run {green}, the latest green run of the PR head.' if green else 'No green run of the PR head yet.'))
    return out


def git(*args):
    # a test resource may hold bytes that are no UTF-8 on purpose
    return subprocess.run(['git', *args], capture_output=True, text=True, errors='replace')


def code_unchanged(old_sha, new_sha, path):
    old, new = git('show', f'{old_sha}:{path}'), git('show', f'{new_sha}:{path}')
    return old.returncode == 0 and new.returncode == 0 and code_of(old.stdout) == code_of(new.stdout)


def main():
    repo, token, base, head, body = (os.environ[k] for k in ('GITHUB_REPOSITORY', 'GITHUB_TOKEN', 'BASE_REF', 'HEAD_SHA', 'PR_BODY'))
    api = lambda path: json.load(urllib.request.urlopen(urllib.request.Request(
        f'https://api.github.com/repos/{repo}/{path}', headers={'Authorization': f'Bearer {token}', 'Accept': 'application/vnd.github+json'})))

    def run_info(rid):
        try:
            return api(f'actions/runs/{rid}')
        except urllib.error.HTTPError as e:
            if e.code == 404:
                return None
            raise

    branch = set(git('rev-list', f'{base}..{head}').stdout.split())
    cites = [(f, n, rid) for f, n, t in added_lines(git('diff', '-U0', '--no-color', f'{base}...{head}').stdout) for rid in cited_ids(t)]
    cites += [(None, 0, rid) for rid in cited_ids(body)]
    old = set(RUN_ID.findall(git('grep', '-hoE', r'[0-9]{11,}', base).stdout))
    cites = [c for c in cites if c[2] not in old]
    green = lambda: next(iter(api(f'actions/workflows/ci.yml/runs?head_sha={head}&status=success&per_page=1')['workflow_runs']), {}).get('id')
    found = problems(
        cites, run_info,
        on_branch=lambda sha: sha in branch,
        unchanged_since=lambda sha, f: code_unchanged(sha, head, f),
        latest_green=green)
    for p in found:
        print(f'::error::{p}')
    print(f'{len(cites)} cited run(s) checked, {len(found)} problem(s).')
    return 1 if found else 0


if __name__ == '__main__':
    sys.exit(main())
