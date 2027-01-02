#!/usr/bin/env python3
"""Build a slim variant of the al-language app for a pull request, so that a BC leg publishes a few hundred objects
instead of about 24,000 (the publish step is most of a leg's time).

    slim-app.py plan  [--repo DIR] --selection FILE [--base REV] [--config FILE] [--json FILE] [--github]
    slim-app.py apply [--repo DIR] --seeds-b64 TEXT [--config FILE]
    slim-app.py side  [--repo DIR] --apps DIR[,DIR...] [--config FILE] [--json FILE] [--github]
    slim-app.py check --shards JSON [--range R] JUNIT_FILE...
    slim-app.py tests [--repo DIR] --apps DIR --ranges R [--symbols A,B] [--known FILE --bc-version V] JUNIT_FILE

It is the SAME app: app.json, id, name, publisher and id ranges are not touched. Only .al files are left out of the
build tree, so what BC measures about the app (module info, Internal access, permissions, texts that name the
extension) does not change. Nothing is committed: `apply` edits the checkout of one job, which actions/checkout
cleans at the next job start (bc-linux input pre_compile_script, bc-leg.yml).

THE UNIT IS A FILE, not a folder. Measured 2026-12-11: the folders of tests/al-language hold event subscribers, install
code or permission sets in 20 of 29 top folders, so a folder-level cut keeps nearly everything. The files with a global
effect are 146 of about 4,950. The unit is only ever a path of the tree, never a folder name, so the restructure (files
moving into docs-page chapters) changes nothing here; `always_prefixes` in .github/slim-app.json is the only path list.

WHAT THE SLIM APP HOLDS (the closure of the seeds):
  * the seeds: the .al files the pull request changed, and the files of the test codeunits select-tests.py picked,
  * `always` files (below),
  * forward: every file that declares an object whose name or id a kept file's text names, until nothing new is found,
  * reverse, because these change what a kept object does without being named by it: an extension object (tableextension,
    pageextension, ...) whose target a kept file names, and an automatic event subscriber whose publisher is a kept
    object.
ALWAYS KEPT (a global effect, or one the scan cannot place; each has a reason in the plan):
  * Install, Upgrade and TestRunner codeunits (run outside any test),
  * permission sets, permission set extensions, entitlements and profiles (app-wide listings and assignments),
  * an automatic event subscriber whose publisher is not an object of this app (platform, System or Base Application:
    it can run in any test), or whose publisher the scan cannot read; a Manual subscriber that is not SingleInstance
    runs only when bound, which names its codeunit, so the forward scan covers it,
  * an extension object (tableextension, enumextension, pageextension, ...) of an object that is not in this app (Base
    Application, platform): Base Application code can reach the extended table or enum without any test naming it,
    and a by-number use (RecRef.Open(18)) never names it either,
  * a file with an object the scan cannot read,
  * the paths of `always_prefixes` (the shared fixtures).
A file of `reviewed_reads` (path, hash of its text, reason) does not force the full path for what it reads.

THE FULL PATH (mode full, the leg publishes the whole app, as master does) is taken when any of these holds:
  the selection is not a subset run; a changed file is outside the app (unless the selection ignores it, only the jobs of
  another test app build it, or it is an .al or layout file of a support app), is not .al and not a layout (.docx, .rdl, .rdlc,
  .xlsx: it counts as the .al files that name it, and one that none names is a full run), is app.json, is under .github/ or
  is under an `always_prefixes` path; a changed file (head or base version) is an always file; an object the run reaches (from the
  selected codeunits and the objects of the changed files, also in a support app; not the other objects of a kept file) names
  something in `full_tokens`, or uses a table of `full_tables` (TABLE_USE), or holds a number
  literal of a platform system table in `platform_ids` (a test that reads a listing of the whole app: object metadata,
  event subscribers, fields, keys, relations, report layouts, page actions; the ids are the tables pinned to list
  the app (LTPIListsApp, tests/al-language-onprem/platform/system-tables), the ones measured to list it only standalone,
  and the ones that cannot be read; every other table of 2000000000..2000000999 reads the same in a slim app); more than `max_seeds` seeds; the slim
  app would keep more than `max_keep_ratio` of the files. Any error in this script also means the full path.

The leg compiles the slim app. Its result is the leg's result when it is green and ran at least one test per shard
(`slim-app.py check`, job slim_check), or when it is red with test failures and nothing else (`slim-app.py red`). Any
other failure, and any re-run of a red one, runs the full app in the same leg and its result decides. A missed
compile reference costs time (the full app runs). A dropped file with an effect the scan cannot see could still let a slim
run pass where the full app fails; master builds the full app.
"""
import argparse
import base64
import collections
import hashlib
import importlib.util
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
_spec = importlib.util.spec_from_file_location('select_tests', os.path.join(HERE, 'select-tests.py'))
st = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(st)

DEFAULT_CONFIG = '.github/slim-app.json'
SAFE_PATH = re.compile(r'^[A-Za-z0-9_./ +()\-]+$')


def load_config(path):
    with open(path, encoding='utf-8') as f:
        return json.load(f)


class Tree:
    """The objects of the app's .al files: {path: [Obj]}, read from a directory or from texts."""

    def __init__(self, texts):
        self.texts = texts
        self.files = {p: st.parse_al(p, t) for p, t in texts.items()}
        self.objs = [o for p in sorted(self.files) for o in self.files[p]]
        self.corpus = set()  # (publisher kind, name or id) of every object that can publish an event
        self.by_key = collections.defaultdict(list)  # name, id or alias -> objects declaring it
        self.ext_by_target = collections.defaultdict(list)  # extension target -> extension objects
        self.sub_by_publisher = collections.defaultdict(list)  # publisher name or id -> automatic subscribers
        self.always = {}  # file -> reason
        self.unnamed = collections.defaultdict(list)  # file -> its objects that run without being named
        for o in self.objs:
            if o.kind in st.PUBLISHER_KINDS.values():
                for k in (o.name, o.id):
                    if k:
                        self.corpus.add((o.kind, k))
        for o in self.objs:
            for k in (o.name, o.id, *o.aliases):
                if k:
                    self.by_key[k].append(o)
            if o.kind in st.EXTENSION_KINDS and o.target:
                self.ext_by_target[o.target].append(o)
            self._classify(o)
        for o in self.objs:  # needs by_key complete
            if o.kind in st.EXTENSION_KINDS and o.target and o.target not in self.by_key and o.path not in self.always:
                self.always[o.path] = 'extension of %s, an object outside this app: Base Application code can use it in any test' % o.target

    def _classify(self, o):
        why = None
        if o.kind is None:
            why = 'an object the scan cannot read'
        elif o.subtype in ('install', 'upgrade', 'testrunner'):
            why = 'Subtype = %s codeunit: runs outside any test' % o.subtype.capitalize()
        elif o.kind in st.PERMISSION_KINDS or o.kind == 'profile':
            why = '%s: app-wide listing or assignment' % o.kind
        elif o.subscriptions and not (o.manual and not o.single):
            for s in o.subscriptions:
                if s is None:
                    why = why or 'event subscriber whose publisher the scan cannot read'
                    continue
                kind, name, _event = s
                if (st.PUBLISHER_KINDS.get(kind), name) in self.corpus:
                    self.sub_by_publisher[name].append(o)
                else:
                    why = why or 'event subscriber to a publisher outside this app (%s %s): can run in any test' % (kind, name)
        if why:
            self.always.setdefault(o.path, why)
            if o.kind not in st.PERMISSION_KINDS and o.kind != 'profile':  # these have no code that runs
                self.unnamed[o.path].append(o)

    def brings(self, o):
        """(object, why) for every object that `o` brings with it: what its text names, the extensions of what it names or is, and the
        automatic subscribers of what it is. The one rule for what the slim app compiles (closure, by file) and for what the
        selected tests can run (reached, by object)."""
        for k in o.keys():
            for x in self.sub_by_publisher.get(k, ()):
                yield x, 'subscribes to %s (kept in %s)' % (k, o.path)
            for x in self.ext_by_target.get(k, ()):
                yield x, 'extends %s (kept in %s)' % (k, o.path)
        for t in o.tokens:
            for x in self.by_key.get(t, ()):
                yield x, 'named by %s' % o.path
            for x in self.ext_by_target.get(t, ()):
                yield x, 'extends %s (named in %s)' % (t, o.path)


def closure(tree, seeds, always_paths):
    """{file: why}: the files the slim app compiles, and how each one got in: the seeds, the always files, and every file with an object
    that an object of a kept file brings. A file is compiled whole, so all its objects count."""
    kept = {}
    work = []

    def keep(path, why):
        if path in kept or path not in tree.files:
            return
        kept[path] = why
        work.append(path)

    for p in sorted(seeds):
        keep(p, 'seed')
    for p in sorted(tree.always):
        keep(p, 'always: ' + tree.always[p])
    for p in sorted(always_paths):
        keep(p, 'always: ' + always_paths[p])
    while work:
        for o in tree.files[work.pop()]:
            for x, why in tree.brings(o):
                keep(x.path, why)
    return kept


def reached(tree, start, whole_files=False):
    """{object: why}: the objects that a run of the objects `start` can use. By object, not by file: the other objects of a compiled file
    do not run. An always file counts only through an object that something here brings: it is in the slim app for its global
    effect, and a subscriber in it runs only when its event is raised, by a test that names the publisher.
    The exception (Tree.unnamed): when any object of a file is found, its Install, Upgrade and TestRunner codeunits and its
    subscribers to publishers outside the app count too. They run without being named, and what they read can be stored in a
    table of their file, which the test reads.
    whole_files: the wider form, by file: every object of the file of an object found counts too. A full master run takes it
    (ci-shards.py slim_units), because it is the check on the slim runs of pull requests."""
    found = {}
    work = []

    def take(o, why):
        for x in tree.files[o.path] if whole_files else (o, *tree.unnamed.get(o.path, ())):
            if x not in found:
                found[x] = why
                work.append(x)

    for o in start:
        take(o, 'selected or changed')
    while work:
        for x, why in tree.brings(work.pop()):
            take(x, why)
    return found


def start_objects(tree, changed, codeunits):
    """What a pull request's run starts from: every object of the changed files, and the selected test codeunits ({id, file} of the
    selection), not the other objects of their files. A codeunit that is not found in its file counts as the whole file."""
    out = [o for f in changed for o in tree.files.get(f, ())]
    for c in codeunits:
        here = tree.files.get(c.get('file'), [])
        out += [o for o in here if o.kind == 'codeunit' and o.id == str(c['id'])] or here
    return out


PLATFORM_ID = re.compile(r'(?<![\w.])2000000\d{3}(?![\w.])')


def platform_ids(config):
    """The platform system table ids (numbers) whose rows depend on the objects of the app: the ones a corpus test pins as
    listing it (LTPIListsApp), the ones only measured standalone (kept on the full app until a test pins them) and the ones
    that cannot be read (treated as listing)."""
    ids = config.get('platform_ids', {})
    return {int(i) for key in ('pinned', 'kept_unpinned', 'unknown') for i in ids.get(key, [])}


# How AL names a table it reads: a variable, Database::X, the source of a page, a data item of a report or query, an XMLport element.
TABLE_USE = r'(?:\bRecord\s+|\bDatabase\s*::\s*|\bSourceTable\s*=\s*|\b(?:dataitem|tableelement)\s*\([^;()]*;\s*)("%s"|%s\b)'


def whole_app_reads(text, tables, ids=()):
    """What in the text of an object (Obj.text: no comments, blanks folded) reads a listing of the whole app: a use of a table of
    `tables` (TABLE_USE), or a number literal that is one of the platform system table `ids` (RecordRef.Open(2000000141)). A
    slim app lists fewer objects, so such a test sees another app."""
    hits = set()
    for t in tables:
        if re.search(TABLE_USE % (re.escape(t), re.escape(t)), text, re.I):
            hits.add(t)
    for m in PLATFORM_ID.finditer(text):
        if int(m.group()) in ids:
            hits.add('a platform system table number that lists the app (%s)' % m.group())
    return sorted(hits)


def whole_app_reasons(tree, objects, config):
    """One reason per object of `objects` ({object of `tree`: why it is there}) that reads a listing of the whole app (full_tokens,
    full_tables, a number of `platform_ids`): a slim app would list fewer objects, so such a test sees another app."""
    full_tokens = set(config.get('full_tokens', []))
    tables, ids = config.get('full_tables', []), platform_ids(config)
    out = []
    for o, why in objects.items():
        hit = sorted(o.tokens & full_tokens) + whole_app_reads(o.text, tables, ids)
        if hit and not reads_same_rows(o.path, tree.texts[o.path], config):
            out.append('%s: %s names %s, it reads the metadata of the whole app (%s)' % (o.path, o.label(), ', '.join(hit), why))
    return sorted(out)


def text_hash(text):
    return hashlib.sha256(text.encode('utf-8')).hexdigest()


def reads_same_rows(path, text, config):
    """True when `reviewed_reads` lists the file with the hash of exactly this text: a person checked that what it reads of a
    listing is the same in a slim app. Any edit of the file ends the exception."""
    entry = config.get('reviewed_reads', {}).get(path)
    return bool(entry) and entry.get('sha256') == text_hash(text)


COMMENT_OR_QUOTED = re.compile(r'''('(?:[^'\n]|'')*'|"[^"\n]*")|//[^\n]*|/\*.*?\*/''', re.S)


def known_losses(path, version):
    """{(codeunit id, test procedure)} that the file lists as without a result on this BC version: version, id, name, why."""
    out = set()
    with open(path, encoding='utf-8') as f:
        for line in f:
            if line.strip() and not line.startswith('#'):
                ver, cid, name, _why = line.rstrip('\n').split('\t')
                if ver in ('*', version):
                    out.add((int(cid), name))
    return out


def app_tests(texts, symbols):
    """{(codeunit id, test procedure)} of the [Test] procedures that {path: text} compiles with these preprocessor symbols."""
    out = set()
    for text in texts.values():
        live, stack = [], []
        # Comments go; a '/*' or '//' inside a string or a quoted name ('migration/*') is not one.
        for line in COMMENT_OR_QUOTED.sub(lambda m: m.group(1) or '\n' * m.group().count('\n') or ' ', text).splitlines():
            m =re.match(r'\s*#\s*(if|elif|else|endif)\b(.*)', line, re.I)
            if m:
                word, cond = m.group(1).lower(), m.group(2)
                if word == 'if':
                    value = condition(cond, symbols)
                    stack.append((value, value))
                elif word == 'endif':
                    stack.pop()
                else:
                    taken = stack[-1][1]
                    value = not taken and (word == 'else' or condition(cond, symbols))
                    stack[-1] = (value, taken or value)
            elif all(v for v, _ in stack):
                live.append(line)
        parts = re.split(r'(?im)^\s*codeunit\s+(\d+)\b', '\n'.join(live))
        for cid, body in zip(parts[1::2], parts[2::2]):
            for t in re.finditer(r'(?i)\[\s*Test\s*\][^;{]*?\bprocedure\s+("[^"]+"|\w+)', body):
                out.add((int(cid), t.group(1).strip('"')))
    return out


def condition(text, symbols):
    """The value of an AL #if condition (symbols, not, and, or, parentheses)."""
    words = re.findall(r'\(|\)|\w+', text)
    known = {x.lower() for x in symbols}
    expr = ' '.join(w if w in '()' else w.lower() if w.lower() in ('not', 'and', 'or') else str(w.lower() in known) for w in words)
    return bool(eval(expr, {'__builtins__': {}}))  # only True, False, not, and, or, ( )


def in_ranges(cid, ranges):
    # select-tests.py separates with `|` for the main app and with `,` for the side apps.
    for part in re.split(r'[|,]', ranges):
        lo, _, hi = part.strip().partition('..')
        if int(lo) <= cid <= int(hi or lo):
            return True
    return False


def missing_tests(texts, symbols, ranges, junit):
    """(expected number, sorted missing ones): the tests of the codeunits in `ranges` that the JUnit file has no case for."""
    import xml.etree.ElementTree as ET
    expected = {t for t in app_tests(texts, symbols) if in_ranges(t[0], ranges)}
    seen = set()
    for suite in ET.parse(junit).getroot().iter('testsuite'):
        m = re.search(r'\d+', suite.get('name') or '')
        for case in suite.findall('testcase'):
            if m:
                seen.add((int(m.group()), case.get('name')))
    return len(expected), sorted(expected - seen)


def always_paths(tree, config):
    out = {}
    for prefix, why in config.get('always_prefixes', {}).items():
        for p in tree.files:
            if p.startswith(prefix):
                out[p] = why
    return out


def read_app(root, app):
    texts = {}
    base = os.path.join(root, app)
    for d, _dirs, files in os.walk(base):
        for f in files:
            if f.endswith('.al'):
                full = os.path.join(d, f)
                with open(full, encoding='utf-8-sig', errors='replace') as fh:
                    texts[os.path.relpath(full, root).replace(os.sep, '/')] = fh.read()
    return texts


def full_path(why):
    return {'mode': 'full', 'reasons': why, 'keep': [], 'seeds': []}


def read_by_legs(root, app):
    """(the app folders that the test jobs of `app` compile or publish, the ones of every test job), read from ci.yml. A changed
    file of a folder that only the second set holds is not in any leg of `app` (tests/al-language-onprem: its own job)."""
    path = os.path.join(root, st.CI_YML)
    own, every = set(), set()
    if os.path.exists(path):
        with open(path, encoding='utf-8') as f:
            for job in st.parse_ci(f.read()):
                dirs = set(job['app_dirs']) | set(job['test_app_dirs'])
                every |= dirs
                if app in job['test_app_dirs']:
                    own |= dirs
    return own, every


# A report or page extension layout file. It has no effect of its own: it belongs to the objects that name it.
LAYOUT = re.compile(r'\.(docx|rdl|rdlc|xlsx)$', re.I)


def layout_owners(tree, path):
    """The files of `tree` with an object that names the layout file `path`, by its file name (as select-tests.py picks the tests of a
    changed non-AL file). Comments do not count."""
    name = path.rsplit('/', 1)[-1].lower()
    return sorted({o.path for o in tree.objs if name in o.text.lower()})


def global_effect(tree, path, git, base):
    """Why the file `path` of `tree`, or its version in `base`, has an effect that no test names; None when neither has one."""
    if path in tree.always:
        return 'changed file has a global effect (%s): %s' % (tree.always[path], path)
    old = git.read(base, [path]).get(path) if git is not None and base else None
    if old is not None:
        always = Tree({path: old}).always
        if path in always:
            return 'the base version of %s had a global effect (%s)' % (path, always[path])
    return None


def plan(root, config, selection, git=None, base=None):
    """The slim plan for a pull request. selection: the --json file of select-tests.py. git, base: to read the base
    version of changed files (to see a global-effect file that the change removes or edits)."""
    app = config['app']
    if selection.get('mode') != 'subset':
        return full_path(['the test selection is a full run'])
    changed = selection.get('changed_files', [])
    ignored = set(selection.get('ignored_files', []))
    texts = read_app(root, app)
    tree = Tree(texts)
    always = always_paths(tree, config)
    reasons = []
    seeds = set()
    own, every = read_by_legs(root, app)
    # The support apps are published whole in every leg, and the selection holds the tests that use a changed object of theirs.
    support = Tree({p: text for s in st.SUPPORT_APPS for p, text in read_app(root, s).items()})
    for f in changed:
        if f in ignored:  # no leg reads it (select-tests.py: check-only scripts, files of the Windows nightly, documentation)
            continue
        if own and st.app_of(f, sorted(every)) in every - own:
            continue
        if f.startswith('.github/'):
            reasons.append('CI file changed: %s' % f)
        elif f.endswith('.al') and st.app_of(f, st.SUPPORT_APPS):
            why = global_effect(support, f, git, base)
            if why:
                reasons.append(why)
        elif any(f.startswith(p) for p in config.get('always_prefixes', {})):
            reasons.append('shared fixture path changed: %s' % f)
        elif LAYOUT.search(f) and st.app_of(f, [app, *st.SUPPORT_APPS]):
            # The objects that name it stand for it: in the app they are compiled and count like changed files.
            owned = tree if f.startswith(app + '/') else support
            owners = layout_owners(owned, f)
            if not owners:
                reasons.append('no .al file names the changed layout: %s' % f)
            for o in owners:
                why = global_effect(owned, o, git, base)
                if why or (owned is tree and o in always):
                    reasons.append('%s (it names the changed layout %s)' % (why or 'shared fixture ' + o, f))
                elif owned is tree:
                    seeds.add(o)
        elif not f.startswith(app + '/') or not f.endswith('.al'):
            reasons.append('changed file is not an .al file of %s: %s' % (app, f))
        elif f in always and f not in tree.always:
            reasons.append('changed file has a global effect (%s): %s' % (always[f], f))
        else:
            if f in tree.files:
                seeds.add(f)
            why = global_effect(tree, f, git, base)
            if why:
                reasons.append(why)
    start = start_objects(tree, sorted(seeds), selection.get('apps', {}).get(app, {}).get('codeunits', []))
    seeds |= {o.path for o in start}
    if not seeds:
        reasons.append('no seed file: nothing to slim to')
    if len(seeds) > config.get('max_seeds', 400):
        reasons.append('%d seed files (more than %d)' % (len(seeds), config.get('max_seeds', 400)))
    bad = [s for s in seeds if not SAFE_PATH.match(s)]
    if bad:
        reasons.append('a seed path has an unusual character: %s' % bad[0])
    if reasons:
        return full_path(reasons)
    kept = closure(tree, seeds, always)
    runs = reached(tree, start)
    reasons += whole_app_reasons(tree, runs, config)
    # The selected tests may read a listing of the whole app through an object of a support app.
    used = [x for o in runs for t in o.tokens for x in support.by_key.get(t, ())]
    reasons += whole_app_reasons(support, reached(support, used), config)
    if reasons:
        return full_path(reasons)
    total = len(tree.files)
    if len(kept) > config.get('max_keep_ratio', 0.6) * total:
        return full_path(['the slim app would keep %d of %d files' % (len(kept), total)])
    return {'mode': 'slim', 'reasons': [], 'seeds': sorted(seeds), 'keep': sorted(kept), 'files_total': total,
            'files_kept': len(kept), 'why': kept}


def side_plan(root, config, side_app, tree=None, whole_files=False):
    """The slim plan for a test app that depends on the al-language app (OnPrem, OnPrem DotNet, Test Libraries, ...): the seeds are
    the files of al-language that declare an object the side app names (none is possible: the closure is then the always files),
    and the closure is the one of a pull request. The full
    path is taken, with the files that force it listed, when the side app or a file the seeds reach reads a listing of the whole
    app (the same rule as for a pull request: such a test would see another app). whole_files: the wider form (reached)."""
    tree = tree or Tree(read_app(root, config['app']))
    side = Tree(read_app(root, side_app))
    start = [x for o in side.objs for t in o.tokens for x in tree.by_key.get(t, ())]
    seeds = {x.path for x in start}
    always = always_paths(tree, config)
    reasons = []
    if len(seeds) > config.get('max_seeds', 400):
        reasons.append('%d seed files (more than %d)' % (len(seeds), config.get('max_seeds', 400)))
    bad = [s for s in seeds if not SAFE_PATH.match(s)]
    if bad:
        reasons.append('a seed path has an unusual character: %s' % bad[0])
    reasons += whole_app_reasons(side, dict.fromkeys(side.objs, 'side app'), config)  # the side app's own tests read the app they run beside
    if reasons:
        return full_path(reasons)
    kept = closure(tree, seeds, always)
    reasons += whole_app_reasons(tree, reached(tree, start, whole_files), config)
    if reasons:
        return full_path(reasons)
    return {'mode': 'slim', 'reasons': [], 'seeds': sorted(seeds), 'keep': sorted(kept), 'files_total': len(tree.files),
            'files_kept': len(kept), 'why': kept}


def apply(root, config, seeds):
    """Delete from the checkout every .al file of the app that the closure of the seeds does not keep. Raises on a
    seed that is not in the tree, so a mistake means a failed slim leg and thus the full leg."""
    app = config['app']
    tree = Tree(read_app(root, app))
    missing = [s for s in seeds if s not in tree.files]
    if missing:
        raise SystemExit('seed not in the tree: %s' % missing[0])
    kept = closure(tree, set(seeds), always_paths(tree, config))
    dropped = [p for p in tree.files if p not in kept]
    for p in dropped:
        os.remove(os.path.join(root, p))
    print('slim app: kept %d of %d .al files, removed %d' % (len(kept), len(tree.files), len(dropped)))
    return len(kept), len(dropped)


def _ci_shards():
    spec = importlib.util.spec_from_file_location('ci_shards', os.path.join(HERE, 'ci-shards.py'))
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def check_results(files, ranges):
    """(ok, text): the slim shards passed their jobs; do their results count? `files` are this run's JUnit files of the
    leg, oldest first, `ranges` the id range of each planned shard. A re-run lists the files of earlier attempts too, so
    per codeunit the newest result wins (ci-shards.py merge). ok: every shard's range has a test among these results (a
    shard that ran none must not decide the leg), and none of them has a failure or an error."""
    import xml.etree.ElementTree as ET
    shards = _ci_shards()
    for f in files:
        try:
            ET.parse(f)
        except (OSError, ET.ParseError) as e:
            return False, 'slim JUnit %s cannot be read: %s' % (f, e)
    _, suites = shards.newest_suites(files)
    bad = [s.get('name') for s in suites if int(s.get('failures') or 0) + int(s.get('errors') or 0) > 0]
    if bad:
        return False, 'slim run: the newest results have failures or errors: %s' % ', '.join(bad)
    ran = [int(m.group()) for s in suites if int(s.get('tests') or 0) > 0
           for m in [re.search(r'\d+', s.get('name') or '')] if m]
    for r in ranges:
        spans = shards.spans(r)
        if not any(not spans or any(lo <= i <= hi for lo, hi in spans) for i in ran):
            return False, 'slim run left no test result for the shard %s' % (r or '(all codeunits)')
    return True, 'slim run: %d JUnit files, every one of %d shards has a test result, no failure' % (len(files), len(ranges))


def red_tests(files, ranges, texts, symbols):
    """(failed tests or None, why): the slim shards failed their job; is it test failures and nothing else? Then the full
    app is not run and the leg is red (bc-leg.yml). Only when every shard's range has a test among the results, every [Test]
    of the ranges has one, no codeunit ended with an error (bc-linux writes <error> for that, <failure> for a failed test)
    and at least one test failed. None for anything else: the full app runs. `files` as in check_results."""
    import xml.etree.ElementTree as ET
    shards = _ci_shards()
    try:
        _, suites = shards.newest_suites(files)
    except (OSError, ET.ParseError) as e:
        return None, 'a slim JUnit file cannot be read: %s' % e
    failed, seen, ran = [], set(), []
    for suite in suites:
        m = re.search(r'\d+', suite.get('name') or '')
        if not m or int(suite.get('errors') or 0) or suite.find('testcase/error') is not None:
            return None, 'a codeunit did not run to its end: %s' % suite.get('name')
        cid = int(m.group())
        for case in suite.findall('testcase'):
            ran.append(cid)
            seen.add((cid, case.get('name')))
            if case.find('failure') is not None:
                failed.append('%d %s' % (cid, ' '.join((case.get('name') or '').split())))
    within = lambda cid, r: not r or in_ranges(cid, r)
    for r in ranges:
        if not any(within(cid, r) for cid in ran):
            return None, 'no test result for the shard %s' % (r or '(all codeunits)')
    missing = [t for t in app_tests(texts, symbols) if t not in seen and any(within(t[0], r) for r in ranges)]
    if missing:
        return None, '%d tests without a result, the first: codeunit %d %s' % ((len(missing),) + min(missing))
    if not failed:
        return None, 'no test failed'
    return failed, 'slim run: %d test failures, and every test has a result' % len(failed)


def app_symbols(root, app, symbols):
    with open(os.path.join(root, app, 'app.json'), encoding='utf-8-sig') as f:
        return symbols.split(',') + json.load(f).get('preprocessorSymbols', [])


def encode_seeds(seeds):
    return base64.b64encode(json.dumps(sorted(seeds)).encode()).decode()


def decode_seeds(text):
    seeds = json.loads(base64.b64decode(text).decode())
    if not isinstance(seeds, list) or not all(isinstance(s, str) and SAFE_PATH.match(s) for s in seeds):
        raise SystemExit('bad seeds')
    return seeds


def summary(p):
    if p['mode'] == 'full':
        return '## Slim app: full app\n\n' + '\n'.join('- %s' % r for r in p['reasons'][:20]) + '\n'
    out = ['## Slim app: %d of %d .al files\n' % (p['files_kept'], p['files_total']),
           '%d seed files; the leg builds the same app without the other files and runs the full app when the '
           'slim run fails for more than failed tests.\n' % len(p['seeds'])]
    why = collections.Counter(v.split(':')[0].split(' ')[0] if v.startswith('always') else v.split(' ')[0]
                              for v in p['why'].values())
    out.append('Kept because: ' + ', '.join('%s %d' % kv for kv in sorted(why.items())) + '\n')
    return '\n'.join(out)


def side_main(a, config):
    """One plan per side app. Output slim_side = {app folder: base64 seeds, or "" for the full app}; any error is the full app."""
    out, lines = {}, ['## Slim al-language for the side apps\n']
    try:
        tree = Tree(read_app(a.repo, config['app']))
    except Exception as e:  # noqa: BLE001
        tree = None
        lines.append('- slim-app.py failed: %s: %s (every side app takes the full app)' % (type(e).__name__, e))
    for app in [x for x in (a.apps or '').split(',') if x]:
        try:
            p = side_plan(a.repo, config, app, tree, a.event != 'pull_request') if tree else full_path(['no tree'])
        except Exception as e:  # noqa: BLE001 - any failure is the full path
            p = full_path(['slim-app.py failed: %s: %s' % (type(e).__name__, e)])
        out[app] = encode_seeds(p['seeds']) if p['mode'] == 'slim' else ''
        if p['mode'] == 'slim':
            lines.append('- `%s`: slim, %d of %d .al files of al-language (%d seeds)' % (app, p['files_kept'], p['files_total'], len(p['seeds'])))
        else:
            lines.append('- `%s`: full app. %s' % (app, '; '.join(p['reasons'][:3]) + (' (+%d more)' % (len(p['reasons']) - 3) if len(p['reasons']) > 3 else '')))
    text = '\n'.join(lines) + '\n'
    print(text)
    if a.json:
        with open(a.json, 'w', encoding='utf-8') as f:
            json.dump(out, f, indent=1)
    if a.github:
        if os.environ.get('GITHUB_STEP_SUMMARY'):
            with open(os.environ['GITHUB_STEP_SUMMARY'], 'a', encoding='utf-8') as f:
                f.write(text + '\n')
        if os.environ.get('GITHUB_OUTPUT'):
            with open(os.environ['GITHUB_OUTPUT'], 'a', encoding='utf-8') as f:
                f.write('slim_side=%s\n' % json.dumps(out, separators=(',', ':')))
    return 0


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('cmd', choices=['plan', 'apply', 'check', 'red', 'side', 'tests'])
    ap.add_argument('--repo', default='.')
    ap.add_argument('--config')
    ap.add_argument('--selection')
    ap.add_argument('--base')
    ap.add_argument('--git-repo', help='the git repository that holds BASE (default: --repo)')
    ap.add_argument('--head', default='HEAD')
    ap.add_argument('--json')
    ap.add_argument('--github', action='store_true')
    ap.add_argument('--seeds-b64')
    ap.add_argument('--apps', help='side: test app folders, comma separated')
    ap.add_argument('--event', help='side: the event of the run; any but pull_request takes the wider rule (whole files)')
    ap.add_argument('--shards', help="check: the leg's shard list as JSON ('null': one shard of --range)")
    ap.add_argument('--range', default='', help="check: the leg's codeunit ids when --shards is 'null'")
    ap.add_argument('--ranges', help='tests: codeunit ids, "a..b|c"')
    ap.add_argument('--symbols', default='', help='tests: preprocessor symbols of the leg')
    ap.add_argument('--known', help='tests: file of the tests known to have no result')
    ap.add_argument('--bc-version', default='', help='tests: BC version of the leg, for --known')
    ap.add_argument('files', nargs='*')
    a = ap.parse_args(argv)
    if a.cmd == 'check':
        shards = json.loads(a.shards)
        ok, text = check_results(a.files, [a.range] if shards is None else [x['range'] for x in shards])
        print(text)
        return 0 if ok else 1
    if a.cmd == 'red':
        shards = json.loads(a.shards)
        failed, text = red_tests(a.files, [a.range] if shards is None else [x['range'] for x in shards],
                                 read_app(a.repo, a.apps), app_symbols(a.repo, a.apps, a.symbols))
        print(text)
        if failed is None:
            return 1
        for name in failed:
            print('  failed: codeunit %s' % name)
        if a.github:
            line = ', '.join(failed[:20]) + (' and %d more (job slim_check lists all)' % (len(failed) - 20) if len(failed) > 20 else '')
            with open(os.environ['GITHUB_OUTPUT'], 'a', encoding='utf-8') as f:
                f.write('red=true\nfailed=%s\n' % line)
        return 0
    if a.cmd == 'tests':
        symbols = app_symbols(a.repo, a.apps, a.symbols)
        texts = read_app(a.repo, a.apps)
        total, missing = missing_tests(texts, symbols, a.ranges, a.files[0])
        known = known_losses(a.known, a.bc_version) if a.known else set()
        expected = {t for t in app_tests(texts, symbols) if in_ranges(t[0], a.ranges)}
        stale = sorted(known & expected - set(missing))
        listed = [t for t in missing if t in known]
        missing = [t for t in missing if t not in known]
        print('%s: %d tests expected from the source, %d without a result, %d more listed as known' % (a.apps, total, len(missing), len(listed)))
        for cid, name in missing[:20]:
            print('  no result: codeunit %d %s' % (cid, name))
        for cid, name in stale:
            print('  has a result now, remove its line from %s: codeunit %d %s' % (a.known, cid, name))
        return 1 if missing or stale or not total else 0
    config = load_config(a.config or os.path.join(a.repo, DEFAULT_CONFIG))
    if a.cmd == 'apply':
        apply(a.repo, config, decode_seeds(a.seeds_b64))
        return 0
    if a.cmd == 'side':
        return side_main(a, config)
    try:
        with open(a.selection, encoding='utf-8') as f:
            selection = json.load(f)
        git = st.Git(a.git_repo or a.repo) if a.base else None
        p = plan(a.repo, config, selection, git, a.base)
    except Exception as e:  # noqa: BLE001 - any failure is the full path
        p = full_path(['slim-app.py failed: %s: %s' % (type(e).__name__, e)])
    if a.json:
        with open(a.json, 'w', encoding='utf-8') as f:
            json.dump(p, f, indent=1)
    text = summary(p)
    print(text)
    if a.github:
        if os.environ.get('GITHUB_STEP_SUMMARY'):
            with open(os.environ['GITHUB_STEP_SUMMARY'], 'a', encoding='utf-8') as f:
                f.write(text + '\n')
        if os.environ.get('GITHUB_OUTPUT'):
            with open(os.environ['GITHUB_OUTPUT'], 'a', encoding='utf-8') as f:
                f.write('slim_seeds_b64=%s\n' % (encode_seeds(p['seeds']) if p['mode'] == 'slim' else ''))
    return 0


if __name__ == '__main__':
    sys.exit(main())
