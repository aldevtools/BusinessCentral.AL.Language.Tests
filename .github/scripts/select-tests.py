#!/usr/bin/env python3
"""Pick the test codeunits that a change can affect, so that CI runs those instead of the whole suite.

    select-tests.py --base REV [--head REV] [--merge-base] [--repo DIR] [--json FILE] [--github]
    select-tests.py --full-reason TEXT [--head REV] [--repo DIR] [--json FILE] [--github]
    select-tests.py --codeunits JSON [--head REV] [--repo DIR] [--json FILE] [--github]
    select-tests.py --check-reuse JSON --head REV [--repo DIR]

The change is the tree diff from the merge base of BASE and HEAD to HEAD (three dots, BASE...HEAD): what HEAD changed
since it left BASE. For a pull request BASE is the merge commit's first parent, which is also the merge base. For a
dispatched run BASE is select_base (for example al-runtime-rs-staging): a branch cut from master or from an older
staging then stays a subset run after master and staging move on. In a shallow clone with no merge base the script
fetches the missing history first. Both trees are read from git objects, so no checkout of either is needed.

What is selected, per test job of .github/workflows/ci.yml:
  * every test codeunit (Subtype = Test, at least one [Test] procedure) declared in a changed file, and
  * every test codeunit that references a changed object, directly or through other objects: an object that names a
    changed object by name or id (any number, see DECLARED_ID for the two exceptions) is itself treated as changed, until
    nothing new is found. An extension object
    (tableextension, pageextension, enumextension, ...) also counts as a change of the object it extends. A changed
    object is one whose code changed, not every object of a changed file.
  * event subscribers: an object that runs a publisher may run its automatic subscribers, so the tests that use the
    publisher are selected for a changed subscriber (Graph.fires). A Manual subscriber runs only once bound, which names
    its codeunit. A subscriber that can run in any test (platform publisher, install or upgrade event, a publisher more
    than MAX_PUBLISHER_USERS test codeunits use, a name the scan cannot resolve) means a full run.
  * shared fixtures (CONTRIBUTING.md, standing rule 3): a change to a file the base already has under
    tests/<app>/_fixtures/ (an edit, a deletion, a move out) means a full run. A new fixture file is selected as usual.
  * every job also runs one small test codeunit outside any #if (the sentinel): the reusable workflow fails a leg that
    ran no test at all, and a selected codeunit can be compiled out on an older BC version. The leg still compiles and
    publishes every app.
Only codeunits inside the job's own codeunit_range are selected, so a codeunit the full run leaves out stays out.

--codeunits (ci.yml: the workflow_dispatch input select_codeunits) skips the diff and uses a given selection: a JSON
object {test app dir: "50010,50012..50015|50020"}. The corpus CI batcher passes the union of the selections it made for
each branch of a batch alone: the selection of the merged diff would mostly be a full run (more than MAX_FILES files).
Only runnable test codeunits of the job's range are kept (a range never pulls in a Subtype = Test codeunit without a
[Test] procedure); every app still gets its sentinel; an app the input leaves out gets only its sentinel, and
ci-shards.py then starts no shard for it. An input that cannot be read, or that names an app no test job reads the selection for, means a full run.

A change to ci.yml that edits nothing but the values of codeunit_range lines (a "CI range edit") is no reason for a
full run: the selection is made as usual, plus every test codeunit the edit brings into its job's range.

A change that only adds, removes or edits the isolation probe lines of the job test-webservice in ci.yml (WS_JOB,
ISOLATION_LINE), alone or with a CI range edit, is selected as usual too. A change of files that no BC leg reads
(leg_blind: must-not-compile cases, Markdown, the Windows nightly's own files, an app no keyed job builds), a check-only script, such a ci.yml edit or an
added id range of a dependency app runs the sentinels only. A dependency app that only adds plain objects (DEPENDENCY_NEW_KINDS,
no subscriber) is selected by reference like the support app.

A full run is chosen instead when the change touches something a reference scan cannot follow (the rules are in
FULL_RULES below and in CONTRIBUTING.md, "Test selection in CI"). Any error in this script also means a full run.
Every full-run reason has a kind (reason_kinds in --json, same order as reasons); readers match the kind, not the text.

--check-reuse (the al-runtime-rs corpus bump, ADR-077) asks whether results reused from an older commit still hold at
HEAD: a JSON object {source commit: {test app dir: "ids"}}. A result of codeunit K from commit S holds at HEAD only when
the selection of S..HEAD (two dots, no file cap) is a subset run that does not select K; a full-run reason of a kind in
REUSE_KINDS does not count. A test app dir that no job reads the selection of, a range, or an id that is no runnable test
codeunit at HEAD is refused. The exit code is 1 when any result is refused (each is printed) or the check fails, else 0.

Output: the step summary (--github: $GITHUB_STEP_SUMMARY), and the job output `subset` ($GITHUB_OUTPUT): a JSON object
{test app dir: "id,id,..."}; {} means a full run. ci.yml passes the value as codeunit_range, or the job's full range
when its key is missing. --json FILE writes the whole result (mode, reasons, per app selection with the why).
"""
import argparse
import fnmatch
import io
import json
import os
import re
import subprocess
import sys
import zipfile

CI_YML = '.github/workflows/ci.yml'
MAX_FILES = 50
# The full-run reasons that do not make a reused result stale (--check-reuse): the file cap (a span of many merges passes
# it, and --check-reuse computes the selection without it), and an empty diff or one that no test app reads.
REUSE_KINDS = {'file-cap', 'nothing-to-select', 'no-changed-files'}

# The support app (CONTRIBUTING.md, "Support app"): fixtures shared by several test apps, with no test codeunit and no
# subscriber. Its objects are in the reference graph like the objects of a test app, so a change to one selects the test
# codeunits that name it. Every other app that CI publishes without tests stays dependency-only: a change is a full run
# (the cross-app fixtures A to R decide the subscriber and install order).
SUPPORT_APPS = ('tests/al-language-support',)

# Shared fixtures (CONTRIBUTING.md, standing rule 3). A change to a file under one that the base already has is a full run.
FIXTURE_FILE = re.compile(r'^tests/[^/]+/_fixtures/')

# Files that only the Windows nightly (nightly-windows.yml) reads: its workflow, its folder (scripts, data, helper apps such as
# encryption-key), its composite action, and the expected failures of bc-test-results.py. No job of ci.yml that builds or runs
# tests names one (test-select-tests.py checks that against ci.yml, bc-leg.yml and every script they reach). An app the
# nightly alone publishes belongs under .github/nightly-windows/, never under tests/.
NIGHTLY_ONLY = (
    re.compile(r'^\.github/nightly-windows/'), re.compile(r'^\.github/actions/nightly-windows[^/]*/'),
    re.compile(r'^\.github/workflows/nightly-windows\.yml$'), re.compile(r'^\.github/expected-failures/'),
)
# Paths outside the CI apps that no CI leg reads. A change to anything else outside the CI apps means a full run.
IGNORED_OUTSIDE_APPS = (
    re.compile(r'^docs/'), re.compile(r'^scripts/'), re.compile(r'^\.claude/'), re.compile(r'^tests/must-not-compile/'),
    re.compile(r'^[^/]+\.md$'), re.compile(r'^tests/[^/]+\.md$'), re.compile(r'^tests/al-surface(-inscope)?\.json$'),
    re.compile(r'^(tests/)?v2-classification\.json$'), re.compile(r'^\.gitignore$'),
    # The restructure rename map and facts-changes file: read by facts.py (coverage-facts job) and by al-runtime-rs, never by a BC leg.
    re.compile(r'^tests/rename-map\.tsv$'), re.compile(r'^tests/facts-changes\.tsv$'),
) + NIGHTLY_ONLY
# Scripts under .github/scripts/ that only check or report: no BC leg, no job that builds or publishes an app and no
# script such a job calls reads them (test-select-tests.py checks that against ci.yml and bc-leg.yml). Their checks (the
# ones a job runs) and self-tests run on every pull request in their own jobs, so a change to one needs no test run beyond the sentinels. The
# ONE list of them: a script that is not on it stays a full run (CONTRIBUTING.md, "Test selection in CI"). Before adding
# a name: is it read by a job that builds, publishes or runs tests, or loaded by a script such a job calls (select-tests,
# slim-app, ci-shards, provenance, run-artifacts)? Then it does not belong here.
CHECK_ONLY_SCRIPTS = (
    'test-*.py',  # the self-tests, run by the script-self-tests job through a glob
    'check-object-ids.py', 'check-id-ranges.py', 'check-cross-pr-object-ids.py', 'check-install-triggers.py',
    'check-singleinstance-fixture-owners.py', 'check-must-not-compile.py',  # local tools: no job of ci.yml calls them, only their self-tests
    'facts.py',  # the coverage-facts job
    'support-app.py',  # `support-app.py check` in the object-ids-local job; a read-only analysis
    'compare-results.py',  # the comparison of a full master run (job "Nightly comparison"), never a pull request's legs
    'bc-test-results.py', 'isolation-probe-results.py', 'merge-nightly-results.py', 'codeunit-coverage.py',  # the Windows nightly only
)
# Files no BC leg of a job with a test selection reads or builds, so a change of nothing else runs the sentinels only
# (every leg still runs and reports; the leg without a shard reports success without starting BC, as for a check-only
# script): the Windows nightly's own files (NIGHTLY_ONLY), the must-not-compile cases (read by the job coverage-facts and the self-tests only; slim-app.py leaves the folder
# out), Markdown files, and a file of an app under tests/ that no such job builds (the web-service apps and the isolation
# probe: the job test-webservice has its own `if` (step `webservice` of prepare) and runs for every change to them). One predicate, `leg_blind`.
MUST_NOT_COMPILE = re.compile(r'^tests/must-not-compile/')
# The job test-webservice runs one RunTests call per line of WS_TEST_APPS (run-webservice-tests.sh), so an isolation probe
# line is independent of the others; the step `webservice` of prepare runs the job for every change to ci.yml. No other job reads the
# probe app (test-select-tests.py checks it on the real ci.yml). A change that only adds, removes or edits such lines
# changes nothing a selection can follow, whatever the ranges are: the job runs them.
WS_JOB = re.compile(r'^  test-webservice:\s*$')
JOB_HEADER = re.compile(r'^  [A-Za-z0-9_-]+:\s*$')
ISOLATION_LINE = re.compile(r'^            tests/al-language-isolation-probe [0-9.|,]+(?: [0-9]+)?\s*$')
# The keys of the app.json of a dependency app that a change may touch without a full run: idRanges, and only by adding a
# range. The compiler reads idRanges to check object ids (the object-ids jobs check them too); nothing at run time reads it.
DEPENDENCY_ADDITIVE_KEYS = ('idRanges',)
# The kinds of object that a dependency app may ADD without a full run (the reference scan then selects the users, as for
# the support app). Not: an extension (it changes another object), a permission set or entitlement, a profile, a
# control add-in; a codeunit only with no Subtype (install, upgrade, test runner and test codeunits stay a full run).
DEPENDENCY_NEW_KINDS = ('codeunit', 'table', 'page', 'report', 'query', 'xmlport', 'enum', 'interface')
# Files inside a CI app that the compile does not read.
IGNORED_INSIDE_APP = re.compile(r'(\.md|\.py|/bc-full-results\.json|/\.dev/.*)$')

KINDS = ('codeunit', 'table', 'tableextension', 'page', 'pageextension', 'pagecustomization', 'report', 'reportextension',
         'query', 'xmlport', 'enum', 'enumextension', 'permissionset', 'permissionsetextension', 'interface',
         'controladdin', 'profile', 'entitlement')
EXTENSION_KINDS = {'tableextension', 'pageextension', 'pagecustomization', 'reportextension', 'enumextension',
                   'permissionsetextension'}
PERMISSION_KINDS = {'permissionset', 'permissionsetextension', 'entitlement'}

# One pass over the source: comments (dropped), strings, quoted identifiers, braces, everything else.
LEX = re.compile(r"//[^\n]*|/\*.*?\*/|'(?:[^']|'')*'|\"[^\"\n]*\"|[{}]|[^/'\"{}]+|/", re.S)
WORD = re.compile(r'[A-Za-z_][A-Za-z0-9_]*|\d+')
NAME = r'(?:"[^"\n]*"|[A-Za-z_][A-Za-z0-9_]*)'
QUALIFIED = r'(?:(?:%s)\s*\.\s*)*%s' % (NAME, NAME)
# A quoted name may follow the kind or the id without a space.
HEADER = re.compile(r'\b(%s)\b(?:\s+(\d+))?(?:\s+|\s*(?="))(%s)(?:\s+(?:extends|customizes)\s+(%s))?' % ('|'.join(KINDS), NAME, QUALIFIED),
                    re.I | re.S)
DOTNET_HEADER = re.compile(r'\bdotnet\s*$', re.I)
DOTNET_ALIAS = re.compile(r'\btype\s*\(\s*"[^"]*"\s*;\s*(%s)\s*\)' % NAME, re.I)
SUBTYPE = re.compile(r'\bSubtype\s*=\s*(\w+)\s*;', re.I)
TEST_ATTR = re.compile(r'\[\s*Test\s*\]', re.I)
HANDLER_ATTR = re.compile(r'\[\s*HandlerFunctions\s*\(', re.I)
SUBSCRIBER_ATTR = re.compile(r'\[\s*EventSubscriber\s*\(', re.I)
# [EventSubscriber(ObjectType::Table, Database::"X", 'OnAfterInsertEvent', ...)]: the publisher's type, the kind word before the
# name, its name or id, the event.
SUBSCRIBER_ARGS = re.compile(r"\[\s*EventSubscriber\s*\(\s*ObjectType\s*::\s*(\w+)\s*,\s*(?:(\w+)\s*::\s*(%s)|(\d+))\s*,\s*"
                             r"('(?:[^']|'')*'|%s)" % (QUALIFIED, NAME), re.I)
MANUAL = re.compile(r'\bEventSubscriberInstance\s*=\s*Manual\s*;', re.I)
SINGLE_INSTANCE = re.compile(r'\bSingleInstance\s*=\s*true\s*;', re.I)
PUBLISHER_KINDS = {'table': 'table', 'codeunit': 'codeunit', 'page': 'page', 'report': 'report', 'query': 'query',
                   'xmlport': 'xmlport'}
# The kind word before `::` in the second argument -> the kind of the object it names (`Database::"X"` is a table).
WORD_KINDS = dict(PUBLISHER_KINDS, database='table')
# Platform codeunits whose events fire in every session or around install and upgrade, whatever a test names. They are
# not corpus objects, so a subscriber to them is unresolved anyway; the list keeps that true if a corpus object ever
# takes one of these names.
GLOBAL_PUBLISHERS = {'global triggers', 'system initialization', 'company triggers', 'extension triggers',
                     'system action triggers', 'database triggers', 'navapp triggers'}
GLOBAL_EVENT = re.compile(r'install|upgrade', re.I)
# A subscriber is selected by the tests that use its publisher only while at most this many test codeunits use the
# publisher (directly or through other objects). Above it the publisher is shared fixture: a subscriber there changes
# the behavior of many unrelated tests, and effects between codeunits that a subset run does not reproduce
# (SingleInstance state, rows an earlier codeunit left) become likely. Measured on al-runtime-rs-staging, 2026-10-19:
# the publishers of the subscribers writers add for their own objects were used by 0 to 13 test codeunits; the shared
# fixture publishers ("ALT Triggered", "ALT Event Publisher", "ALT Subscribed Table", ...) by 255 to 258, mostly
# through "ALTFixtureCleanup". 40 is three times the largest narrow one and far below the shared ones.
MAX_PUBLISHER_USERS = 40
PREPROCESSOR_IF = re.compile(r'^\s*#if\b', re.I | re.M)
PREPROCESSOR_END = re.compile(r'^\s*#endif\b', re.I)


def if_blocks(text):
    """(the lines of text outside every #if block, how many #if blocks are still open at its end)."""
    depth, outside = 0, []
    for line in text.splitlines():
        if PREPROCESSOR_IF.match(line):
            depth += 1
        elif PREPROCESSOR_END.match(line):
            depth = max(0, depth - 1)
        elif depth == 0:
            outside.append(line)
    return '\n'.join(outside), depth


KIND_WORD = re.compile(r'\b(?:%s)\b' % '|'.join(KINDS), re.I)
HEADER_TAIL = re.compile(r'\s*(?:implements\b[^{]*)?', re.I)


def check_only(f):
    """True for a script of CHECK_ONLY_SCRIPTS (f: a path from the repository root)."""
    folder, _, name = f.rpartition('/')
    return folder == '.github/scripts' and any(fnmatch.fnmatchcase(name, p) for p in CHECK_ONLY_SCRIPTS)


def declaration(head_text):
    """The object declaration of the text before an object's '{': the last one that reaches the '{' (only an
    implements clause may follow), so a stray line such as "report 98103, test codeunit 98104" above it is not read as
    the declaration. Without such a match, the last declaration found anywhere in the text."""
    for k in reversed([m.start() for m in KIND_WORD.finditer(head_text)]):
        m = HEADER.match(head_text, k)
        if m and HEADER_TAIL.fullmatch(head_text, m.end()):
            return m
    hm = None
    for hm in HEADER.finditer(head_text):
        pass
    return hm


def has_code(text):
    """False for a file of comments and blank lines only."""
    return any(not (t.startswith('//') or t.startswith('/*') or t.isspace()) for t in (m.group(0) for m in LEX.finditer(text)))


# `// select-tests: needs 96122, 96100`: the test codeunits of this file read what those codeunits of another file left.
NEEDS = re.compile(r'^[ \t]*//[ \t]*select-tests:[ \t]*needs[ \t]+(\d+(?:[ \t]*,[ \t]*\d+)*)[ \t]*\r?$', re.M)


def marked_needs(text):
    return {int(i) for m in NEEDS.finditer(text) for i in re.findall(r'\d+', m.group(1))}


def needs(tests, texts):
    """{id: ids that must run before it}. One app's test codeunits run in one session in id order, and a codeunit may read
    what an earlier one left there (a SingleInstance field, committed rows): every earlier test codeunit of its own file
    (ci-shards.py joined() keeps them in one shard) and the lower ids its file's NEEDS line names. tests = {id: file} of
    the app's runnable test codeunits."""
    by_file, out = {}, {}
    for i in sorted(tests):
        by_file.setdefault(tests[i], []).append(i)
    for f, ids in by_file.items():
        marked = marked_needs(texts[f])
        for k, i in enumerate(ids):
            out[i] = set(ids[:k]) | {d for d in marked if d < i and d in tests}
    return out


def with_needed(picked, before):
    """{id: id that needs it} of the codeunits that `picked` needs, at any depth (before = needs())."""
    added, todo = {}, sorted(picked)
    while todo:
        i = todo.pop()
        for d in sorted(before[i]):
            if d not in added and d not in picked:
                added[d] = i
                todo.append(d)
    return added


def app_tests(objs, runnable, app, texts):
    """({id: index in objs}, {id: file}) of the app's runnable test codeunits."""
    cands = {int(objs[n].id): n for n in range(len(objs)) if runnable(n) == app}
    return cands, {i: objs[n].path for i, n in cands.items()}


def unquote(name):
    name = name.strip()
    if name.startswith('"') and name.endswith('"'):
        name = name[1:-1]
    return name.lower()


def last_name(qualified):
    """The object name of a possibly namespaced name: Microsoft.Sales."Gen. Jnl.-Post" -> gen. jnl.-post."""
    return unquote(re.findall(NAME, qualified)[-1])


class Obj:
    __slots__ = ('path', 'kind', 'id', 'name', 'display', 'target', 'subtype', 'tests', 'handlers', 'subscriber', 'size',
                 'tokens', 'aliases', 'conditional', 'subscriptions', 'words', 'manual', 'single', 'text')

    def keys(self):
        """What other objects use to name this one."""
        k = {self.name} if self.name else set()
        if self.id:
            k.add(self.id)
        if self.target:
            k.add(self.target)
        k.update(self.aliases)
        return k

    def label(self):
        return ' '.join(x for x in (self.kind, self.id, '"%s"' % self.display if self.display else None) if x)


def parse_al(path, text):
    """The top-level objects of one .al file. An object's tokens are the identifiers, quoted identifiers, numbers and
    string literals of its header and body, lower-cased, comments left out. `conditional`: a BC version may compile the
    object out, or all its [Test] procedures (its declaration, or every [Test], is inside an #if)."""
    objs = []
    depth = 0
    header = []
    body = []
    for m in LEX.finditer(text):
        t = m.group(0)
        if t.startswith('//') or t.startswith('/*'):
            continue
        if depth == 0:
            if t == '{':
                depth = 1
                body = []
                head_tokens = header
                head_text = ''.join(header)
                header = []
                hm = declaration(head_text)
                o = Obj()
                o.path, o.aliases = path, set()
                o.conditional = if_blocks(text[:m.start()])[1] > 0 or bool(PREPROCESSOR_IF.search(head_text))
                if hm is not None:
                    o.kind, o.id, o.name = hm.group(1).lower(), hm.group(2), unquote(hm.group(3))
                    o.display = hm.group(3).strip().strip('"')
                    target = hm.group(4)
                    o.target = last_name(target) if target else None
                    if o.kind not in EXTENSION_KINDS:
                        o.target = None
                elif DOTNET_HEADER.search(head_text):
                    o.kind, o.id, o.name, o.display, o.target = 'dotnet', None, None, None, None
                else:
                    o.kind = None  # not an object we can read: the caller decides
                    o.id = o.name = o.display = o.target = None
                o.tokens = head_tokens
                objs.append(o)
            else:
                header.append(t)
            continue
        if t == '{':
            depth += 1
        elif t == '}':
            depth -= 1
            if depth == 0:
                finish(objs[-1], body)
                continue
        body.append(t)
    return objs


def words(parts):
    tokens = set()
    for part in parts:
        if part.startswith("'"):
            tokens.add(part[1:-1].replace("''", "'").lower())
        elif part.startswith('"'):
            tokens.add(part[1:-1].lower())
        else:
            tokens.update(w.lower() for w in WORD.findall(part))
    return tokens


# Every number in an object is read as an object id: Page.Run(N), RecordRef.Open(N), a property, a filter, a table relation, a case
# label, a comparison (`if TableId = N` in a subscriber). Two kinds of number cannot be one, and reading them as one links objects
# that have nothing to do with each other: the id in the declaration of a field or an enum value, and a character code.
DECLARED_ID = re.compile(r'\b(?:field|value)\s*\(\s*(\d+)\s*;', re.I)
COMPARED = re.compile(r'(?<![\w.":])([A-Za-z_]\w*)\s*(?:<>|<=|>=|=|<|>)\s*(\d+)(?=\s*(?:\)|(?:then|and|or|do)\b))', re.I)
PROCEDURE_HEAD = re.compile(r'\b(?:procedure|trigger)\b[^(;]*\(([^)]*)\)', re.I)


def is_text(name, code):
    """True when every declaration of `name` in the code gives it the type Text or Code."""
    types = re.findall(r'(?<![\w.:])"?%s"?\s*(?:,\s*(?:\w+|"[^"]*")\s*)*:(?![:=])\s*(Text\b|Code\s*\[)?' % name, code, re.I)
    return bool(types) and all(types)


def holds_characters(name, code):
    """True when the variable `name` can only hold a character of a text, and its value goes nowhere: it is a local or global number
    or Char, every assignment is `name := T[..];` with T a Text or Code, and every other use compares it or takes its div or mod.
    Any other use (an argument, a parameter, a loop, the right side of an assignment) answers False: the number then stays an id.
    `name[` is not the variable: a number has no elements (it is the type Code[20], for a variable called Code)."""
    word = r'"?\b%s\b"?' % name
    if any(re.search(word + r'\s*:', m.group(1), re.I) for m in PROCEDURE_HEAD.finditer(code)) or re.search(
            r'\)\s*%s\s*:(?!=)' % word, code, re.I):  # a parameter or a named return value
        return False
    written = False
    for m in re.finditer(r'(?<![\w.:"])%s\s*(?::\s*(?:Integer|BigInteger|Char|Byte)\s*;|:=\s*(\w+)\s*\[[^\[\];]*\]\s*;|'
                         r'(?:<>|<=|>=|=|<|>|div\b|mod\b|\[)|(.?))' % word, code, re.I | re.S):
        if m.group(2) is not None:
            return False
        if m.group(1):
            if not is_text(m.group(1), code):
                return False
            written = True
    return written


def without_plain_numbers(body):
    """The parts of an object's body, with the numbers that are no object id (see DECLARED_ID) replaced by spaces."""
    code = ''.join("'%s'" % (' ' * (len(p) - 2)) if p[:1] == "'" else p for p in body)  # same length, no text of strings
    spans = [m.span(1) for m in DECLARED_ID.finditer(code)]
    characters = {}
    for m in COMPARED.finditer(code):
        name = m.group(1).lower()
        if name not in characters:
            characters[name] = holds_characters(name, code)
        if characters[name]:
            spans.append(m.span(2))
    if not spans:
        return body
    text = ''.join(body)
    for a, b in spans:
        text = text[:a] + ' ' * (b - a) + text[b:]
    out, at = [], 0
    for p in body:
        out.append(text[at:at + len(p)])
        at += len(p)
    return out


def finish(o, body):
    text = ''.join(body)
    # what the object is, comments left out and whitespace outside strings folded: equal text = unchanged object
    o.text = ''.join(t if t[:1] in '\'"' else re.sub(r'\s+', ' ', t) for t in o.tokens + body).strip()
    head, tokens = words(o.tokens), words(without_plain_numbers(body))
    # The header's own id and name are not a reference: without this, table 60985 would "name" codeunit 60985.
    o.tokens = tokens | (head - {o.id, o.name})
    sm = SUBTYPE.search(text)
    o.subtype = sm.group(1).lower() if (sm and o.kind == 'codeunit') else None
    o.tests = len(TEST_ATTR.findall(text)) if o.subtype == 'test' else 0
    o.conditional = o.conditional or (o.tests > 0 and not TEST_ATTR.search(if_blocks(text)[0]))
    o.handlers = bool(HANDLER_ATTR.search(text))
    o.subscriber = bool(SUBSCRIBER_ATTR.search(text))
    # one (publisher kind, publisher name or id, event) per [EventSubscriber]; None for one this scan cannot read
    args = list(SUBSCRIBER_ARGS.finditer(text))
    subs = [(m.group(1).lower(), last_name(m.group(3)) if m.group(3) else m.group(4), unquote(m.group(5).strip("'"))) for m in args]
    o.subscriptions = subs + [None] * (len(SUBSCRIBER_ATTR.findall(text)) - len(subs))
    # per subscription the kind word before the name, None for an id or one this scan cannot read
    o.words = [(m.group(2) or '').lower() or None for m in args] + [None] * (len(o.subscriptions) - len(subs))
    o.manual = bool(MANUAL.search(text))
    o.single = bool(SINGLE_INSTANCE.search(text))
    o.size = len(text)
    if o.kind == 'dotnet':
        o.aliases = {unquote(a) for a in DOTNET_ALIAS.findall(text)}


# ---------- git ----------

class Git:
    def __init__(self, repo):
        self.repo = repo

    def run(self, *args, binary=False):
        p = subprocess.run(['git', '-C', self.repo] + list(args), capture_output=True)
        if p.returncode != 0:
            raise RuntimeError('git %s: %s' % (' '.join(args), p.stderr.decode(errors='replace').strip()))
        return p.stdout if binary else p.stdout.decode('utf-8', errors='replace')

    def rev(self, rev):
        return self.run('rev-parse', '--verify', rev + '^{commit}').strip()

    def merge_base(self, base, head):
        try:
            return self.run('merge-base', base, head).strip()
        except RuntimeError:
            if self.run('rev-parse', '--is-shallow-repository').strip() != 'true':
                raise
        # a CI checkout (depth 2, select_base fetched with depth 1) has no common history yet: fetch it, then retry
        self.run('fetch', '--no-tags', '--quiet', '--unshallow', 'origin', base, head)
        return self.run('merge-base', base, head).strip()

    def changed(self, base, head):
        out = self.run('diff', '--name-only', '--no-renames', '-z', base, head)
        return sorted(f for f in out.split('\0') if f)

    def files(self, rev):
        return [f for f in self.run('ls-tree', '-r', '-z', '--name-only', rev).split('\0') if f]

    def read(self, rev, paths):
        """{path: text} for the paths that exist in rev."""
        paths = list(paths)
        if not paths:
            return {}
        out = {}
        data = subprocess.run(['git', '-C', self.repo, 'cat-file', '--batch'], capture_output=True,
                              input=''.join('%s:%s\n' % (rev, p) for p in paths).encode()).stdout
        pos = 0
        for p in paths:
            nl = data.index(b'\n', pos)
            head = data[pos:nl].decode(errors='replace').split(' ')
            pos = nl + 1
            # "<sha> <type> <size>", or "<name as asked> missing", where the name may itself hold spaces
            if head[-1] == 'missing':
                continue
            size = int(head[-1])
            out[p] = data[pos:pos + size].decode('utf-8-sig', errors='replace')
            pos += size + 1
        return out


# ---------- ci.yml ----------

RANGE_EXPR = re.compile(r"^\$\{\{\s*fromJson\(needs\.prepare\.outputs\.subset\)\[\s*'([^']+)'\s*\]\s*\|\|\s*'([^']*)'\s*\}\}$")
# A job with a row per test app (`matrix: set:`, test-geturl): the app and the range come from the row.
SET_APP = '${{ matrix.set.app }}'
SET_RANGE = '${{ fromJson(needs.prepare.outputs.subset)[matrix.set.app] || matrix.set.range }}'
SET_ROW = re.compile(r'^          (- |  )([a-z0-9_]+):\s*(.*?)\s*$')


def parse_ci(text):
    """The jobs of ci.yml that call the BC test workflow: [{job, app_dirs, test_app_dirs, range, key, slim_side}]. `key` is the
    subset key the job's codeunit_range reads, or None when the job always runs its full range. `slim_side` is true for a
    side app: its slim_seeds_b64 reads the plan of slim-app.py side, so it runs against a slim al-language in every run.
    A job whose test app comes from the rows of `matrix: set:` (SET_APP, SET_RANGE) gives one entry per row."""
    jobs, cur, in_jobs = [], None, False
    lines = text.split('\n')
    i = 0
    while i < len(lines):
        line = lines[i]
        if re.match(r'^jobs:\s*$', line):
            in_jobs = True
        elif in_jobs and re.match(r'^  ([A-Za-z0-9_-]+):\s*$', line):
            cur = {'job': line.strip()[:-1], 'with': {}, 'sets': set_rows(lines, i + 1)}
            jobs.append(cur)
        elif cur is not None:
            m = re.match(r'^      ([a-z0-9_]+):\s*(.*?)\s*$', line)
            if m and lines_in_with(lines, i):
                key, val = m.group(1), m.group(2)
                if val in ('|', '|-', '>'):
                    vals = []
                    while i + 1 < len(lines) and (lines[i + 1].startswith('        ') or not lines[i + 1].strip()):
                        i += 1
                        if lines[i].strip():
                            vals.append(lines[i].strip())
                    val = '\n'.join(vals)
                elif len(val) >= 2 and val[0] == val[-1] and val[0] in '"\'':
                    val = val[1:-1]
                cur['with'][key] = val
        i += 1
    out = []
    for j in jobs:
        w = j['with']
        # The job `base` publishes apps and runs no test (codeunit_range ""): it is not a test job.
        if 'test_app_dirs' not in w or 'codeunit_range' not in w or 'backup_database' in w:
            continue
        rng, key = w['codeunit_range'], None
        m = RANGE_EXPR.match(rng)
        if m:
            key, rng = m.group(1), m.group(2)
        entry = {'job': j['job'], 'app_dirs': [d for d in w.get('app_dirs', '').split('\n') if d],
                 'test_app_dirs': [d for d in w['test_app_dirs'].split('\n') if d], 'range': rng, 'key': key,
                 'slim_side': 'slim_side' in w.get('slim_seeds_b64', '')}
        if w['test_app_dirs'] == SET_APP and rng == SET_RANGE:
            out += [dict(entry, test_app_dirs=[r['app']], range=r['range'], key=r['app']) for r in j['sets']]
        else:
            out.append(entry)
    return out


def set_rows(lines, i):
    """The rows of `matrix: set:` of the job whose body starts at line i: [{'app', 'range', ..}]."""
    rows, inside = [], False
    while i < len(lines) and not re.match(r'^  \S', lines[i]):
        if lines[i] == '        set:':
            inside = True
        elif inside and lines[i].strip() and not lines[i].lstrip().startswith('#'):
            m = SET_ROW.match(lines[i])
            if not m:
                break
            if m.group(1) == '- ':
                rows.append({})
            rows[-1][m.group(2)] = m.group(3).strip('"')
        i += 1
    return rows


def lines_in_with(lines, i):
    """True when line i sits under a `    with:` key of its job."""
    for k in range(i - 1, -1, -1):
        s = lines[k]
        if re.match(r'^    [a-z_-]+:', s):
            return s.strip() == 'with:'
        if re.match(r'^  \S', s):
            return False
    return False


RANGE_LINE = re.compile(r'^      codeunit_range:\s*(.*?)\s*$')
SET_RANGE_LINE = re.compile(r'^            range:\s*(\S+)\s*$')


def range_line_key(lines, i):
    """For a codeunit_range line of a test job, or the `range` line of a `matrix: set:` row (written after the row's `app`):
    ('key', subset key or None). None when line i is not one."""
    if SET_RANGE_LINE.match(lines[i]):
        m = SET_ROW.match(lines[i - 1])
        return ('key', m.group(3)) if m and m.group(2) == 'app' else None
    m = RANGE_LINE.match(lines[i])
    if not m or not lines_in_with(lines, i):
        return None
    k = RANGE_EXPR.match(m.group(1))
    return ('key', k.group(1) if k else None)


def ci_range_edit(base_text, head_text):
    """True when ci.yml changed, but only in the values of codeunit_range lines (a "CI range edit"): same lines
    otherwise, and every changed codeunit_range line still reads the same subset key (or still none)."""
    b, h = base_text.split('\n'), head_text.split('\n')
    if len(b) != len(h):
        return False
    diff = [i for i, (x, y) in enumerate(zip(b, h)) if x != y]
    return bool(diff) and all(range_line_key(b, i) is not None and range_line_key(b, i) == range_line_key(h, i)
                              for i in diff)


def split_ws_lines(text):
    """(text without the isolation probe lines of the job test-webservice (ISOLATION_LINE), those lines)."""
    out, removed, in_job = [], [], False
    for line in text.split('\n'):
        if JOB_HEADER.match(line):
            in_job = bool(WS_JOB.match(line))
        (removed if in_job and ISOLATION_LINE.match(line) else out).append(line)
    return '\n'.join(out), removed


def ci_edit(base_text, head_text):
    """(range_edit, ws_edit) for a ci.yml that changed only in codeunit_range values (ci_range_edit) and/or in the
    isolation probe lines of the job test-webservice (WS_JOB, ISOLATION_LINE); None for any other change. The range
    part is read on the text without the isolation lines, so a line that is not exactly of that form, or sits in another
    job, is an ordinary difference and the result is None."""
    (sb, lb), (sh, lh) = split_ws_lines(base_text), split_ws_lines(head_text)
    if sb == sh:
        return (False, True)
    if ci_range_edit(sb, sh):
        return (True, lb != lh)
    return None


def additive_manifest(base_text, head_text):
    """True when the app.json of a dependency app differs from its base only in DEPENDENCY_ADDITIVE_KEYS, and there only
    by added ranges (every range of the base is still there). Anything unreadable: False."""
    try:
        b, h = json.loads(base_text), json.loads(head_text)
    except ValueError:
        return False
    if not isinstance(b, dict) or not isinstance(h, dict):
        return False
    for key in DEPENDENCY_ADDITIVE_KEYS:
        old, new = b.pop(key, None), h.pop(key, None)
        if not isinstance(old, list) or not isinstance(new, list) or any(r not in new for r in old):
            return False
    return b == h


def spans(expr):
    out = []
    for part in expr.replace('|', ',').split(','):
        part = part.strip()
        if not part:
            continue
        lo, _, hi = part.partition('..')
        try:
            out.append((int(lo), int(hi or lo)))
        except ValueError:
            pass
    return out


def in_spans(sp, cid):
    return any(lo <= cid <= hi for lo, hi in sp)


# ---------- the selection ----------

def app_of(path, app_dirs):
    for d in app_dirs:
        if path.startswith(d.rstrip('/') + '/'):
            return d
    return None


class Head:
    """What a selection needs of HEAD, read once and shared by every diff to it (--check-reuse): the test jobs of ci.yml,
    the files, and, on first use, the objects with their reference graph."""

    def __init__(self, git, head, ci_text=None, ms_names_file=None):
        self.git, self.head, self.ms_names_file = git, head, ms_names_file
        self.ci = parse_ci(ci_text if ci_text is not None else git.read(head, [CI_YML]).get(CI_YML, ''))
        self.test_apps = {}
        for j in self.ci:
            for d in j['test_app_dirs']:
                self.test_apps.setdefault(d, []).append(j)
        self.ci_apps = sorted({d for j in self.ci for d in j['app_dirs'] + j['test_app_dirs']}, key=len, reverse=True)
        self.all_files = git.files(head)
        self.app_resources = resource_dirs(git, head, self.ci_apps)
        self.objs = None

    def load(self):
        if self.objs is not None:
            return self
        al_files = [f for f in self.all_files if f.endswith('.al') and app_of(f, self.ci_apps)]
        self.texts = self.git.read(self.head, al_files)
        self.objs = []
        for f in al_files:
            self.objs.extend(parse_al(f, self.texts[f]))
        index = {}
        for n, o in enumerate(self.objs):
            for t in o.tokens:
                index.setdefault(t, []).append(n)
        self.by_path = {}
        for n, o in enumerate(self.objs):
            self.by_path.setdefault(o.path, []).append(n)
        self.runnable = runnable_fn(self.objs, self.test_apps)
        self.graph = Graph(self.objs, index, self.runnable,
                           lambda: microsoft_names(self.git, self.head, self.all_files, self.ci_apps, self.ms_names_file))
        return self


def select(git, base, head, merge_base=True, ci_text=None, max_files=MAX_FILES, loaded=None, ms_names_file=None):
    """The selection for the diff base..head (base...head with merge_base). max_files=None: no file cap (--check-reuse
    needs the selection of a long span). loaded: a Head of the same head, to share its graph between diffs."""
    head = git.rev(head)
    base = git.rev(base)
    if merge_base:
        base = git.merge_base(base, head)
    result = {'base': base, 'head': head, 'mode': 'subset', 'reasons': [], 'reason_kinds': [], 'changed_files': [], 'apps': {}}
    h = loaded if loaded is not None else Head(git, head, ci_text, ms_names_file)
    if h.head != head:
        raise ValueError('the loaded head is %s, not %s' % (h.head, head))
    ci, test_apps, ci_apps, all_files = h.ci, h.test_apps, h.ci_apps, h.all_files
    if not ci:
        return full(result, ('ci-unreadable', 'could not read the test jobs of %s' % CI_YML))
    unwired = [j['job'] for j in ci if not j['key']]
    if len(unwired) == len(ci):
        return full(result, ('ci-unwired', 'no test job of %s reads the selection' % CI_YML))
    dependency_only = sorted(set(ci_apps) - set(test_apps) - set(SUPPORT_APPS))

    changed = git.changed(base, head)
    result['changed_files'] = changed
    if not changed:
        return full(result, ('no-changed-files', 'no changed files between %s and %s' % (base[:10], head[:10])))

    ci_texts = git.read(base, [CI_YML]), git.read(head, [CI_YML])
    edit = ci_edit(ci_texts[0].get(CI_YML, ''), ci_texts[1].get(CI_YML, '')) if CI_YML in changed else None
    range_edit, ws_edit = edit or (False, False)
    app_resources = h.app_resources
    relevant, ignored, check_only_files, blind = [], [], [], []
    reasons = []
    # a dependency app's files that the base has: an added file is one it lacks (the diff has no renames)
    dep_files = [f for f in changed if app_of(f, ci_apps) in dependency_only]
    dep_base = git.read(base, dep_files)
    for f in changed:
        app = app_of(f, ci_apps)
        if f == CI_YML and edit:
            # only codeunit_range values and/or isolation probe lines changed: select as usual
            if range_edit:
                result['ci_range_edit'] = [f]
            if ws_edit:
                result['ci_ws_edit'] = [f]
                blind.append(f)
        elif check_only(f):
            check_only_files.append(f)
        elif f.startswith('.github/') and not any(p.search(f) for p in IGNORED_OUTSIDE_APPS):
            reasons.append(('ci-config', 'CI configuration changed: %s' % f))
        elif app is None:
            if any(p.search(f) for p in IGNORED_OUTSIDE_APPS) or test_app_outside_ci(f, all_files, ci_apps):
                ignored.append(f)
                if leg_blind(f, all_files, ci_apps):
                    blind.append(f)
            else:
                reasons.append(('outside-apps', 'file outside the test apps that CI may read: %s' % f))
        elif app in dependency_only:
            if f == app + '/app.json' and f in dep_base and additive_manifest(dep_base[f], git.read(head, [f]).get(f, '')):
                ignored.append(f)  # only id ranges added: the compiler reads them, no test does (DEPENDENCY_ADDITIVE_KEYS)
                blind.append(f)
            elif f not in dep_base and not f.startswith(app + '/.alpackages/') and f != app + '/app.json' \
                    and not any(f.startswith(r + '/') for r in app_resources.get(app, ())) \
                    and (f.endswith('.al') or not IGNORED_INSIDE_APP.search(f)):
                relevant.append(f)  # a new object file: the objects are checked below, then selected by reference
            else:
                reasons.append(('dependency-app', 'dependency app changed: %s' % f))
        elif f == app + '/app.json' or f.startswith(app + '/.alpackages/'):
            reasons.append(('manifest', 'app manifest or symbols changed: %s' % f))
        elif any(f.startswith(r + '/') for r in app_resources.get(app, ())):
            reasons.append(('resource', 'app resource changed (NavApp.ListResources sees every resource): %s' % f))
        elif IGNORED_INSIDE_APP.search(f) and not f.endswith('.al'):
            ignored.append(f)
            if leg_blind(f, all_files, ci_apps):
                blind.append(f)
        else:
            relevant.append(f)
    result['ignored_files'] = ignored + check_only_files
    if check_only_files:
        result['check_only_files'] = check_only_files
    # Only check-only scripts and files that no leg reads (leg_blind): every leg still runs its sentinel. Evidence is
    # needed (a check-only script, or a blind file other than Markdown): a change of docs/ or README.md alone stays
    # "nothing to select". Every ignored file under tests/ must be blind; the other ones (a .py or .dev file inside an app, an
    # al-surface file) were never shown to be unread by a leg.
    # A Markdown file is blind but no evidence: a change of documentation alone keeps its answer ("nothing to select").
    sentinels_only = bool(check_only_files or [f for f in blind if not f.endswith('.md')]) and not relevant \
        and all(f in blind for f in ignored if f.startswith('tests/'))
    if blind:
        result['blind_files'] = blind
    # shared fixtures (CONTRIBUTING.md, standing rule 3): a fixture file the base already has, changed, deleted or moved
    edited = [f for f in relevant if FIXTURE_FILE.match(f)]
    for f in sorted(git.read(base, edited)) if edited else ():
        reasons.append(('fixture-edit', 'shared fixture changed in place (an edit, a deletion or a move): %s' % f))
    if max_files is not None and len(relevant) > max_files:
        reasons.append(('file-cap', '%d changed files in the test apps (more than %d)' % (len(relevant), max_files)))
    if reasons:
        return full(result, *reasons)
    if not relevant and not sentinels_only:
        return full(result, ('nothing-to-select', 'no changed file in the test apps, so nothing to select'))


    h.load()
    texts, objs, by_path, runnable, graph = h.texts, h.objs, h.by_path, h.runnable, h.graph

    # seeds: the changed objects of the changed files (head and base versions), objects that name a changed non-AL file.
    # An object whose text is the same on both sides is not a seed: it can only behave differently through a changed
    # object it names, and the closure reaches it from there.
    base_texts = git.read(base, [f for f in relevant if f.endswith('.al')])
    seeds = []  # (description, keys, head object indices, needs_coverage, follow_events)
    why = {}  # every test codeunit declared in a changed file runs, changed or not
    before = []  # the base version of every changed or removed object
    for f in relevant:
        if f.endswith('.al'):
            here = by_path.get(f, []) if f in texts else []
            for n in here:
                if runnable(n):
                    why[n] = 'changed: %s' % f
            base_objs = parse_al(f, base_texts[f]) if f in base_texts else []
            if f in texts and not here and has_code(texts[f]):
                reasons.append(('unreadable', 'no AL object found in %s' % f))
            if file_scope(texts.get(f, '')) != file_scope(base_texts.get(f, '')):
                base_sig, head_sig = set(), set()  # using, namespace or #define changed: every object of the file counts
            else:
                base_sig, head_sig = {sig(o) for o in base_objs}, {sig(objs[n]) for n in here}
            changed_here = [n for n in here if sig(objs[n]) not in base_sig]
            changed_base = [o for o in base_objs if sig(o) not in head_sig]
            before += changed_base
            for o in [objs[n] for n in changed_here] + changed_base:
                if app_of(f, ci_apps) in dependency_only and (o.kind not in DEPENDENCY_NEW_KINDS or o.subtype not in (None, 'normal')
                                                              or o.subscriber):
                    reasons.append(('dependency-app', 'dependency app: %s in %s is not a plain new object (DEPENDENCY_NEW_KINDS, no '
                                    'event subscriber, Subtype not Install, Upgrade, Test or TestRunner)' % (o.label() or 'an object', f)))
                elif o.kind is None:
                    reasons.append(('unreadable', 'an object in %s could not be read' % f))
                elif o.subtype in ('install', 'upgrade', 'testrunner'):
                    reasons.append(('subtype', 'Subtype = %s codeunit in %s' % (o.subtype.capitalize(), f)))
                elif o.kind in PERMISSION_KINDS:
                    reasons.append(('permission', '%s in %s' % (o.kind, f)))
            if changed_here:
                seeds.append(('changed: %s' % f, set(), changed_here, True, True))
            elif here and not changed_base:
                # only comments or layout changed: nothing behaves differently; run the users of the file's objects
                seeds.append(('changed (comments or layout only): %s' % f, set(), here, True, False))
            # the base version of a changed or removed subscriber fired in the tests that use its publisher
            for o in changed_base:
                pubs, cause = graph.fires(o)
                if cause:
                    reasons.append(('subscriber', 'event subscriber in %s (%s, before this change): it %s' % (f, o.label(), cause)))
                elif pubs:
                    seeds.append(('event subscriber changed or removed in %s (%s)' % (f, o.label()), set(), pubs, False,
                                  True))
            gone = {o.name for o in changed_base} - {objs[n].name for n in here}
            if gone:
                # deleted or renamed objects: the compile proves nothing else names them; follow their names anyway
                keys = set().union(*[o.keys() for o in changed_base if o.name in gone])
                seeds.append(('object removed from %s' % f, keys, [], False, True))
        else:
            base_name = f.rsplit('/', 1)[-1].lower()
            app = app_of(f, ci_apps)
            users = [n for n, o in enumerate(objs) if o.path.startswith(app + '/') and base_name in texts[o.path].lower()]
            users = sorted({n for n in users})
            if not users and f in all_files:
                reasons.append(('unnamed-file', 'no AL object names the changed file %s' % f))
            seeds.append(('changed: %s (named in %s)' % (f, ', '.join(sorted({objs[n].path for n in users})) or 'nothing'),
                          set(), users, f in all_files, True))
    # A subscriber that names its publisher through another kind word (other_kind_names) had the old id of the named object.
    by_other_word = {x for o in objs + before for x in other_kind_names(o)}
    for o in before:
        if (o.kind, o.name) in by_other_word and not any(objs[n].id == o.id for n in graph.by_kind.get((o.kind, o.name), ())):
            reasons.append(('subscriber', '%s has another id than before (or is gone), and an event subscriber takes its publisher '
                            'from that id' % o.label()))
    if reasons:
        return full(result, *reasons)

    for desc, keys, here, needs_cover, events in seeds:
        reached, escapes = graph.closure(keys, here, events)
        for n, reason in escapes:
            reasons.append(('escape', '%s: %s %s, which %s' % (desc, 'it declares' if n in here else 'it can run',
                                                    '%s (%s)' % (objs[n].label(), objs[n].path), reason)))
        tests = {n: v for n, v in reached.items() if runnable(n)}
        if needs_cover and not tests and not escapes:
            reasons.append(('no-user', 'nothing in a test codeunit uses what %s declares, so its effect is unknown' % desc.split(': ', 1)[-1]))
        for n, v in tests.items():
            if n not in why:
                why[n] = describe(objs, v, desc)
    if reasons:
        return full(result, *reasons)
    if range_edit:
        # a test codeunit the CI range edit brings into its job's range has never run in CI: run it too
        base_ranges = {}
        for j in parse_ci(ci_texts[0].get(CI_YML, '')):
            for d in j['test_app_dirs']:
                base_ranges.setdefault(d, []).extend(spans(j['range']))
        for n in range(len(objs)):
            app = runnable(n)
            if app and n not in why and not in_spans(base_ranges.get(app, []), int(objs[n].id)):
                why[n] = 'brought into codeunit_range by the CI range edit in %s' % CI_YML
    if not why and not sentinels_only:
        return full(result, ('nothing-to-select', 'nothing selected'))
    for app in test_apps:
        cands, tests = app_tests(objs, runnable, app, texts)
        for i, by in with_needed({i for i, n in cands.items() if n in why}, needs(tests, texts)).items():
            why[cands[i]] = 'runs before codeunit %d, which may read what it leaves in the session' % by

    for app, jobs in sorted(test_apps.items()):
        if not any(j['key'] for j in jobs):
            continue
        picked = sorted((n for n in why if runnable(n) == app), key=lambda n: int(objs[n].id))
        entry = {'codeunits': [{'id': int(objs[n].id), 'name': objs[n].display, 'file': objs[n].path, 'why': why[n]}
                               for n in picked],
                 'test_codeunits_in_app': sum(1 for n in range(len(objs)) if runnable(n) == app)}
        add_sentinel(entry, objs, [n for n in range(len(objs)) if runnable(n) == app], picked, texts)
        result['apps'][app] = entry
    result['unwired_jobs'] = unwired
    return result


def runnable_fn(objs, test_apps):
    """runnable(n): the test app whose job runs objs[n] (a Subtype = Test codeunit with a [Test] procedure inside the
    job's codeunit_range), else None."""
    def runnable(n):
        o = objs[n]
        if o.subtype != 'test' or not o.tests or not o.id:
            return None
        app = app_of(o.path, list(test_apps))
        if app is None:
            return None
        if not any(in_spans(spans(j['range']), int(o.id)) for j in test_apps[app]):
            return None
        return app
    return runnable


def parse_given(text):
    """The select_codeunits input: {test app dir: [(lo, hi)]}. Raises ValueError, stricter than spans()."""
    try:
        d = json.loads(text)
    except ValueError as e:
        raise ValueError('not JSON: %s' % e)
    if not isinstance(d, dict) or not d:
        raise ValueError('not a non-empty JSON object {test app dir: "ids"}')
    out = {}
    for app, expr in d.items():
        if not isinstance(expr, str):
            raise ValueError('the value for %s is not a string' % app)
        sp = []
        for part in expr.replace('|', ',').split(','):
            part = part.strip()
            if not part:
                continue
            lo, sep, hi = (x.strip() for x in part.partition('..'))
            if not lo.isdigit() or (sep and not hi.isdigit()):
                raise ValueError('%r for %s is no id or lo..hi range' % (part, app))
            lo, hi = int(lo), int(hi) if sep else int(lo)
            if hi < lo:
                raise ValueError('range %r for %s ends before it starts' % (part, app))
            sp.append((lo, hi))
        out[app] = sp
    return out


def given(git, head, text, ci_text=None):
    """--codeunits: the given selection, checked against HEAD's objects and ci.yml (see the module docstring)."""
    head = git.rev(head)
    result = {'base': None, 'head': head, 'mode': 'subset', 'reasons': [], 'reason_kinds': [], 'changed_files': [], 'apps': {},
              'given': True}
    try:
        want = parse_given(text)
    except ValueError as e:
        return full(result, ('given-invalid', 'the select_codeunits input is not valid (%s)' % e))
    ci = parse_ci(ci_text if ci_text is not None else git.read(head, [CI_YML]).get(CI_YML, ''))
    if not ci:
        return full(result, ('ci-unreadable', 'could not read the test jobs of %s' % CI_YML))
    test_apps = {}
    for j in ci:
        for d in j['test_app_dirs']:
            test_apps.setdefault(d, []).append(j)
    wired = sorted(d for d, jobs in test_apps.items() if any(j['key'] for j in jobs))
    unknown = sorted(set(want) - set(wired))
    if unknown:
        return full(result, ('given-unknown-app', 'the select_codeunits input names %s, which is no test app whose job reads the selection'
                    % ', '.join(unknown)))
    ci_apps = sorted({d for j in ci for d in j['app_dirs'] + j['test_app_dirs']}, key=len, reverse=True)
    al_files = [f for f in git.files(head) if f.endswith('.al') and app_of(f, ci_apps)]
    texts = git.read(head, al_files)
    objs = []
    for f in al_files:
        objs.extend(parse_al(f, texts[f]))
    runnable = runnable_fn(objs, test_apps)
    for app in wired:
        cands, tests = app_tests(objs, runnable, app, texts)
        sp = want.get(app, [])
        found = {i for i in cands if in_spans(sp, i)}
        needed = with_needed(found, needs(tests, texts))
        picked = [cands[i] for i in sorted(found | set(needed))]
        entry = {'codeunits': [{'id': int(objs[n].id), 'name': objs[n].display, 'file': objs[n].path,
                                'why': 'named in the select_codeunits input' if int(objs[n].id) in found else
                                'runs before codeunit %d, which may read what it leaves in the session' % needed[int(objs[n].id)]}
                               for n in picked],
                 'test_codeunits_in_app': len(cands)}
        if sum(hi - lo + 1 for lo, hi in sp) <= 100000:  # a listed id that is no runnable test codeunit: say so
            entry['dropped'] = sorted({i for lo, hi in sp for i in range(lo, hi + 1) if hi == lo} - found)
        add_sentinel(entry, objs, list(cands.values()), picked, texts)
        result['apps'][app] = entry
    result['unwired_jobs'] = [j['job'] for j in ci if not j['key']]
    return result


def other_kind_names(o):
    """[(kind, name)] of the objects that a subscription of `o` names with the kind word of another kind than its ObjectType."""
    return [(WORD_KINDS.get(w), s[1]) for s, w in zip(o.subscriptions, o.words) if w and WORD_KINDS.get(w) != PUBLISHER_KINDS.get(s[0])]


class Graph:
    """The reference graph of the test apps' objects: who may run what."""

    def __init__(self, objs, index, runnable, symbols=lambda: {}):
        self.objs, self.index, self.runnable = objs, index, runnable
        self.symbols, self.ms_names = symbols, None
        self.by_kind = {}
        for n, o in enumerate(objs):
            if o.kind in PUBLISHER_KINDS.values():
                for k in (o.name, o.id):
                    if k:
                        self.by_kind.setdefault((o.kind, k), []).append(n)
        self.users = {}

    def fires(self, o):
        """([publisher object index], None) for an object whose event subscribers may run, or ([], why) when one of
        them can run in any test. A subscriber runs when its publisher's event is raised, so whatever may run the
        publisher may run the subscriber. A Manual subscriber runs only after BindSubscription on an instance of its
        codeunit, which names the codeunit, so the plain reference scan covers it. A SingleInstance one stays bound into
        later test codeunits, so it is treated like an automatic one."""
        if not o.subscriptions or (o.manual and not o.single):
            return [], None
        out = []
        for s, word in zip(o.subscriptions, o.words):
            if s is None:
                return [], 'has an [EventSubscriber] whose publisher this scan cannot read, so it can run in any test'
            kind, name, event = s
            wanted = PUBLISHER_KINDS.get(kind)
            if word:  # the second argument is only a number: `ObjectType::Codeunit, Report::"X"` is the codeunit with X's id
                kind = 'table' if word == 'database' else word
            named = WORD_KINDS.get(kind)
            what = '%s %s event %s' % (kind, name if name.isdigit() else '"%s"' % name, event)
            if GLOBAL_EVENT.search(event) or name in GLOBAL_PUBLISHERS:
                return [], 'subscribes to %s, which fires around install, upgrade or every session' % what
            found = self.by_kind.get((named, name))
            if not found:
                return [], ('subscribes to %s, which is not an object of the test apps (a platform, System or Base '
                            'Application object), so it can run in any test' % what)
            if self.ms_names is None:
                try:
                    self.ms_names = self.symbols()
                except Exception as e:  # noqa: BLE001 - any failure: the name check cannot be made
                    self.ms_names = 'the Microsoft symbol packages could not be read (%s: %s)' % (type(e).__name__, e)
            if isinstance(self.ms_names, str):
                return [], 'subscribes to %s; %s, so it can run in any test' % (what, self.ms_names)
            if (named, name) in self.ms_names:
                return [], ('subscribes to %s; a Microsoft object has that name too, so the scan cannot tell which one, '
                            'and it can run in any test' % what)
            if named != wanted:  # take the tests of both: the object with the id raises the event, the named one is its source
                by_id = [p for n in found for p in self.by_kind.get((wanted, self.objs[n].id), ())]
                if not by_id:
                    return [], ('subscribes to %s with ObjectType::%s, and no %s of the test apps has the id of %s "%s", so it can '
                                'run in any test' % (what, s[0], s[0], kind, name))
                found = found + by_id
            for p in found:
                k = self.user_count(p)
                if k > MAX_PUBLISHER_USERS:
                    return [], 'subscribes to %s, which %d test codeunits use (more than %d)' % (what, k, MAX_PUBLISHER_USERS)
                out.append(p)
        return out, None

    def user_count(self, p):
        if p not in self.users:
            reached, _ = self.closure(set(), [p], follow_events=False)
            self.users[p] = sum(1 for n in reached if self.runnable(n))
        return self.users[p]

    def closure(self, keys, start, follow_events=True):
        """({object index: (key, from)}, escapes) for every object that names one of keys or a key of start, directly
        or through other objects, or that runs an event whose subscriber is reached; from is the object the key belongs
        to (None for a key of a removed object; key None: from is the subscriber whose publisher this is). escapes:
        [(object index, why)] for a reached object whose effect is not limited to the tests that reach it (an event
        subscriber that can run in any test, an install or upgrade codeunit)."""
        objs = self.objs
        reached = {n: None for n in start}
        work = list(start)  # reached objects whose keys and events are still to follow
        todo = [(k, None) for k in keys]
        seen, escapes = set(), []
        while work or todo:
            while todo:
                k, src = todo.pop()
                if k in seen:
                    continue
                seen.add(k)
                for n in self.index.get(k, ()):
                    if n not in reached:
                        reached[n] = (k, src)
                        work.append(n)
            while work:
                n = work.pop()
                todo.extend((k, n) for k in objs[n].keys())
                if not follow_events:
                    continue
                if objs[n].subtype in ('install', 'upgrade'):
                    escapes.append((n, 'runs when the app is installed or upgraded, before any test'))
                pubs, why = self.fires(objs[n])
                if why:
                    escapes.append((n, why))
                for p in pubs:
                    if p not in reached:
                        reached[p] = (None, n)
                        work.append(p)
        return reached, escapes


SYMBOL_KINDS = {'Tables': 'table', 'Codeunits': 'codeunit', 'Pages': 'page', 'Reports': 'report', 'Queries': 'query',
                'XmlPorts': 'xmlport'}


def package_names(data):
    """{(kind, lower-case name)} of the objects in one symbol package (.app bytes: the NAVX header, then a zip)."""
    names = set()

    def walk(d):
        for key, kind in SYMBOL_KINDS.items():
            for o in d.get(key) or []:
                names.add((kind, o['Name'].lower()))
        for ns in d.get('Namespaces') or []:
            walk(ns)
    z = zipfile.ZipFile(io.BytesIO(data[data.find(b'PK\x03\x04'):]))
    if 'readytorunappmanifest.json' in z.namelist():  # a ready-to-run package: the symbols are in the nested .app
        nested = json.loads(z.read('readytorunappmanifest.json').decode('utf-8-sig')).get('EmbeddedAppFileName', '')
        z = zipfile.ZipFile(io.BytesIO(z.read(nested)))
    walk(json.loads(z.read('SymbolReference.json').decode('utf-8-sig')))
    return names


NAMES_COUNT = re.compile(r'# count: (\d+)')


def listed_names(text):
    """{(kind, lower-case name)} of a names list (--ms-names): one "kind<TAB>name" per line, "#" lines are comments, and
    exactly one line "# count: N" with the number of names (ms-object-names.py writes it, so a file cut short is seen).
    A line that is not of that form, a missing or wrong count raises: a list that cannot be read must not narrow the
    selection."""
    names, counts = set(), []
    for line in text.splitlines():
        if not line.strip():
            continue
        if line.startswith('#'):
            m = NAMES_COUNT.fullmatch(line)
            if m:
                counts.append(int(m.group(1)))
            continue
        kind, tab, name = line.partition('\t')
        if not tab or kind not in SYMBOL_KINDS.values() or not name.strip() or name != name.lower():
            raise ValueError('bad line in the Microsoft names file: %r' % line)
        names.add((kind, name))
    if not names:
        raise ValueError('the Microsoft names file lists no object')
    if counts != [len(names)]:
        raise ValueError('the Microsoft names file lists %d names but its count line says %s (a file cut short?)'
                         % (len(names), counts or 'nothing'))
    return names


def microsoft_names(git, rev, files, ci_apps, names_file=None):
    """{(kind, lower-case name)} of the Microsoft objects a corpus publisher name may also mean: the union of the names
    file (--ms-names; the prepare job writes it with ms-object-names.py from the platform artifact of each BC version of
    the matrix, cached by build) and the symbol packages in the tree (.alpackages/*.app of the CI apps, present in a
    local checkout). Whatever is given and cannot be read raises, and the caller makes that a full run. Neither source
    raises too: an empty set would narrow the selection without knowing."""
    names, found = set(), False
    if names_file:
        with open(names_file, encoding='utf-8') as f:
            names |= listed_names(f.read())
        found = True
    for f in files:
        if f.endswith('.app') and '/.alpackages/' in f and app_of(f, ci_apps):
            names |= package_names(git.run('cat-file', 'blob', '%s:%s' % (rev, f), binary=True))
            found = True
    if not found:
        raise RuntimeError('no Microsoft symbol packages in the tree')
    return names


def sig(o):
    return (o.kind, o.id, o.name, o.text)


FILE_SCOPE = re.compile(r'^\s*(?:(?:using|namespace)\s+[^;]+;|#\s*(?:define|undef)\b[^\n]*)', re.I | re.M)


def file_scope(text):
    """The statements of a file that change how every object in it compiles: namespace, using, #define, #undef."""
    code = ''.join(t for t in (m.group(0) for m in LEX.finditer(text)) if not (t.startswith('//') or t.startswith('/*')))
    return [re.sub(r'\s+', ' ', x.strip()).lower() for x in FILE_SCOPE.findall(code)]


def describe(objs, via, seed):
    if via is None:
        return seed
    key, src = via
    if src is None:
        return 'uses "%s"; %s' % (key, seed)
    o = objs[src]
    if key is None:
        return 'raises an event of which %s subscribes; %s' % (o.label(), seed)
    if o.target and key == o.target:
        return 'uses "%s", which %s extends; %s' % (key, o.label(), seed)
    return 'uses %s; %s' % (o.label(), seed)


def add_sentinel(entry, objs, in_app, picked, texts):
    """Add the app's sentinel to its entry. One test codeunit that every BC version builds always runs too: the test
    workflow fails a leg that runs no codeunit, and a selected codeunit can be compiled out on an older BC version.
    An app without one runs all its test codeunits. Only that app: a full run of every app because of it cost each
    pull request about 1,600 job minutes from 2026-12-19 to 2026-12-21."""
    tests = {int(objs[n].id): objs[n].path for n in in_app}
    before = needs(tests, texts)
    alone = [n for n in in_app if not before[int(objs[n].id)]]  # a sentinel brings no other codeunit
    s = sentinel(objs, [n for n in alone if not objs[n].conditional])
    if s is None:
        entry['codeunits'] += [{'id': int(objs[n].id), 'name': objs[n].display, 'file': objs[n].path,
                                'why': 'the app has no test codeunit that every BC version builds: all of it runs'}
                               for n in sorted(set(in_app) - set(picked), key=lambda n: int(objs[n].id))]
        entry['sentinel'] = False
        return
    if s not in picked:
        entry['codeunits'].append({'id': int(objs[s].id), 'name': objs[s].display, 'file': objs[s].path,
                                   'why': 'sentinel: one small codeunit every leg runs, so that no leg runs zero codeunits',
                                   'sentinel': True})
    entry['sentinel'] = not picked


def sentinel(objs, candidates):
    """The cheapest-looking test codeunit: no handler functions, fewest tests, least code, lowest id."""
    if not candidates:
        return None
    return min(candidates, key=lambda n: (objs[n].handlers, objs[n].tests, objs[n].size, int(objs[n].id)))


def resource_dirs(git, head, apps):
    out = {}
    texts = git.read(head, [a + '/app.json' for a in apps])
    for a in apps:
        try:
            manifest = json.loads(texts.get(a + '/app.json', '{}'))
        except ValueError:
            continue
        out[a] = [a + '/' + r.strip('/') for r in manifest.get('resourceFolders', [])]
    return out


def test_app_outside_ci(f, all_files, ci_apps):
    """A file of an app under tests/ that no CI job builds (for example the isolation probe app)."""
    parts = f.split('/')
    return len(parts) > 2 and parts[0] == 'tests' and ('tests/%s/app.json' % parts[1]) in all_files \
        and ('tests/' + parts[1]) not in ci_apps


def leg_blind(f, all_files, ci_apps):
    """True for an ignored file that no BC leg of a job with a test selection reads or builds (see MUST_NOT_COMPILE)."""
    return bool(MUST_NOT_COMPILE.search(f)) or f.endswith('.md') or any(p.search(f) for p in NIGHTLY_ONLY) \
        or test_app_outside_ci(f, all_files, ci_apps)


def full(result, *reasons):
    """A full run. reasons: (kind, text) pairs; --json writes the texts as reasons and the kinds as reason_kinds, in the
    same order. Readers match a reason by its kind, never by its text."""
    pairs = list(dict.fromkeys(reasons))
    result['mode'] = 'full'
    result['reasons'] = [t for _, t in pairs]
    result['reason_kinds'] = [k for k, _ in pairs]
    result['apps'] = {}
    return result


# ---------- output ----------

def subset_output(result):
    if result['mode'] != 'subset':
        return {}
    return {app: ','.join(str(c['id']) for c in e['codeunits']) for app, e in result['apps'].items()}


def summary(result):
    out = []
    if result['mode'] == 'full':
        out.append('## Test selection: full run\n')
        out.append('Every test codeunit in every job runs. Why:\n')
        out.extend('- %s' % r for r in result['reasons'])
    else:
        n = sum(1 for e in result['apps'].values() for c in e['codeunits'] if not c.get('sentinel'))
        out.append('## Test selection: %d test codeunit%s\n' % (n, '' if n == 1 else 's'))
        out.append('Only the test codeunits that the change can affect run. Every app is still compiled and published. '
                   'Rules: CONTRIBUTING.md, "Test selection in CI". Add the label `full-run` to a pull request and '
                   're-run all jobs to run everything.\n')
        for app, e in result['apps'].items():
            own = sum(1 for c in e['codeunits'] if not c.get('sentinel'))
            label = 'nothing affected, sentinel only' if e.get('sentinel') else '%d of %d' % (own, e['test_codeunits_in_app'])
            out.append('- `%s`: %s' % (app, label))
        if result.get('given'):
            out.append('- selection given by the `select_codeunits` input of this run (the CI batcher passes the union of '
                       'the selections of the branches it merged), not computed from a diff')
            for app, e in result['apps'].items():
                if e.get('dropped'):
                    out.append('- `%s`: listed but no runnable test codeunit of the job range: %s'
                               % (app, ', '.join(map(str, e['dropped']))))
        if result.get('check_only_files'):
            out.append('- only check or report scripts changed (%s), so no test is affected; every leg runs its sentinel '
                       'and the script self-tests and checks run in their own jobs' % ', '.join('`%s`' % f for f in result['check_only_files']))
        if result.get('blind_files'):
            out.append('- changed files that no BC leg reads (%s), so no test is affected; every leg runs its sentinel' %
                       ', '.join('`%s`' % f for f in result['blind_files']))
        if result.get('ci_ws_edit'):
            out.append('- `%s`: only isolation probe lines of the job `test-webservice` changed; that job runs them' % CI_YML)
        if result.get('ci_range_edit'):
            out.append('- `%s`: only `codeunit_range` values changed (CI range edit), so no full run' % CI_YML)
        if result.get('unwired_jobs'):
            out.append('- jobs that always run their full range: %s' % ', '.join(result['unwired_jobs']))
        out.append('\n| App | Codeunit | Name | Why |\n|---|---|---|---|')
        for app, e in result['apps'].items():
            for c in e['codeunits']:
                out.append('| `%s` | %d | %s | %s |' % (app, c['id'], c['name'].replace('|', '\\|'), c['why'].replace('|', '\\|')))
    if result.get('base'):
        out.append('\nDiff: `%s..%s`, %d changed file%s%s.' % (
            result['base'][:10], (result.get('head') or '')[:10], len(result.get('changed_files', [])),
            '' if len(result.get('changed_files', [])) == 1 else 's',
            ', %d of them not read by CI' % len(result['ignored_files']) if result.get('ignored_files') else ''))
    return '\n'.join(out) + '\n'


def known_reuse(h, wanted):
    """[refusal text] for reused results the check cannot place at HEAD: an app dir that is no test app whose job reads
    the selection, a range instead of an id, or an id that is no runnable test codeunit of that app."""
    wired = {d for d, jobs in h.test_apps.items() if any(j['key'] for j in jobs)}
    refused = []
    for src, apps in sorted(wanted.items()):
        for app, sp in sorted(apps.items()):
            if app not in wired:
                refused.append('%s: %s is no test app whose job reads the selection' % (src[:10], app))
                continue
            h.load()
            ids = {int(h.objs[n].id) for n in range(len(h.objs)) if h.runnable(n) == app}
            for lo, hi in sp:
                if lo != hi:
                    refused.append('%s: %s %d..%d is a range; a reused result is listed by its id' % (src[:10], app, lo, hi))
                elif lo not in ids:
                    refused.append('%s: %s codeunit %d is no runnable test codeunit at HEAD' % (src[:10], app, lo))
    return refused


def check_reuse(git, head, text, ci_text=None):
    """--check-reuse: [refusal text] for reused results that HEAD may have made stale. text: {source commit: {test app
    dir: "ids"}}. A reused codeunit is refused when the selection of source..HEAD (two dots, no file cap) selects it, and
    every codeunit of a source commit when that span has a full-run reason other than REUSE_KINDS."""
    try:
        given_by_source = json.loads(text)
        if not isinstance(given_by_source, dict) or not given_by_source:
            raise ValueError('not a non-empty JSON object')
        wanted = {src: parse_given(json.dumps(apps)) for src, apps in given_by_source.items()}
    except ValueError as e:
        return ['the --check-reuse input is not {source commit: {test app dir: "ids"}} (%s)' % e]
    head = git.rev(head)
    loaded = Head(git, head, ci_text)
    refused = known_reuse(loaded, wanted)
    for src in sorted(wanted):
        r = select(git, src, head, False, ci_text, max_files=None, loaded=loaded)
        span = '%s..%s' % (src[:10], head[:10])
        if r['mode'] == 'full':
            refused.extend('%s: full-run reason %s: %s' % (span, k, t)
                           for k, t in zip(r['reason_kinds'], r['reasons']) if k not in REUSE_KINDS)
            continue
        for app, sp in sorted(wanted[src].items()):
            for c in r['apps'].get(app, {}).get('codeunits', []):
                if not c.get('sentinel') and in_spans(sp, c['id']):
                    refused.append('%s: %s codeunit %d is selected (%s)' % (span, app, c['id'], c['why']))
    return refused


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('--base')
    ap.add_argument('--head', default='HEAD')
    ap.add_argument('--repo', default='.')
    ap.add_argument('--merge-base', action='store_true',
                    help='diff from the merge base of BASE and HEAD (what a branch changed since it left BASE); '
                         'the default, kept for older callers')
    ap.add_argument('--ci-yml', help='read the test jobs from this file instead of HEAD:%s (local measurements)' % CI_YML)
    ap.add_argument('--full-reason')
    ap.add_argument('--codeunits', help='use this selection, a JSON object {test app dir: "ids and lo..hi ranges"}, '
                                        'instead of a diff (ci.yml: the select_codeunits input)')
    ap.add_argument('--check-reuse', help='JSON {source commit: {test app dir: "ids"}}: exit 1 and print each reused '
                                          'result HEAD may have made stale (al-runtime-rs corpus bump)')
    ap.add_argument('--ms-names', help='the names of the Microsoft objects (ms-object-names.py fetch): what the symbol '
                                       'packages would say, in a checkout that has none (the prepare job)')
    ap.add_argument('--json')
    ap.add_argument('--github', action='store_true', help='write $GITHUB_STEP_SUMMARY and $GITHUB_OUTPUT')
    a = ap.parse_args(argv)
    if a.check_reuse is not None:
        try:
            refused = check_reuse(Git(a.repo), a.head, a.check_reuse, open(a.ci_yml).read() if a.ci_yml else None)
        except Exception as e:  # noqa: BLE001 - the check could not be made: refuse, never pass
            refused = ['the reuse check failed (%s: %s)' % (type(e).__name__, e)]
        for line in refused:
            print('refused: %s' % line)
        if not refused:
            print('every reused result is still valid at %s' % a.head)
        return 1 if refused else 0
    if not a.full_reason and not a.base and a.codeunits is None:
        ap.error('--base, --codeunits, --check-reuse or --full-reason is required')
    git = Git(a.repo)
    if a.full_reason:
        result = full({'base': None, 'head': None, 'mode': 'full', 'reasons': [], 'apps': {}}, ('requested', a.full_reason))
    else:
        try:
            ci_text = open(a.ci_yml).read() if a.ci_yml else None
            if a.codeunits is not None:
                result = given(git, a.head, a.codeunits, ci_text)
            else:
                result = select(git, a.base, a.head, True, ci_text, ms_names_file=a.ms_names)
        except Exception as e:  # never block CI on this script: run everything
            result = full({'base': None, 'head': None, 'mode': 'full', 'reasons': [], 'apps': {}},
                          ('script-failed', 'the selection script failed (%s: %s)' % (type(e).__name__, e)))
    text = summary(result)
    print(text)
    if a.json:
        with open(a.json, 'w') as f:
            json.dump(result, f, indent=1)
    if a.github:
        if os.environ.get('GITHUB_STEP_SUMMARY'):
            with open(os.environ['GITHUB_STEP_SUMMARY'], 'a') as f:
                f.write(text)
        if os.environ.get('GITHUB_OUTPUT'):
            with open(os.environ['GITHUB_OUTPUT'], 'a') as f:
                f.write('subset=%s\n' % json.dumps(subset_output(result), separators=(',', ':')))
        n = sum(1 for e in result['apps'].values() for c in e['codeunits'] if not c.get('sentinel'))
        print('::notice title=Test selection::%s' % (
            'full run: ' + '; '.join(result['reasons'])[:900] if result['mode'] == 'full'
            else '%d test codeunit(s) selected; the prepare job summary says which and why' % n))
    return 0


if __name__ == '__main__':
    sys.exit(main())
