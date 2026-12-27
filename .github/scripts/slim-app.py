#!/usr/bin/env python3
"""Build a slim variant of the al-language app for a pull request, so that a BC leg publishes a few hundred objects
instead of about 24,000 (the publish step is most of a leg's time).

    slim-app.py plan  [--repo DIR] --selection FILE [--base REV] [--config FILE] [--json FILE] [--github]
    slim-app.py apply [--repo DIR] --seeds-b64 TEXT [--config FILE]
    slim-app.py side  [--repo DIR] --apps DIR[,DIR...] [--config FILE] [--json FILE] [--github]
    slim-app.py check --shards JSON [--range R] JUNIT_FILE...
    slim-app.py tests [--repo DIR] --apps DIR --ranges R [--symbols A,B] JUNIT_FILE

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
  the selection is not a subset run; a changed file is outside the app, is not .al, is app.json, is under .github/ or
  is under an `always_prefixes` path; a changed file (head or base version) is an always file; a kept file names
  something in `full_tokens`, or uses a table of `full_tables` as a Record or Database:: type, or holds a number
  literal of a platform system table in `platform_ids` (a test that reads a listing of the whole app: object metadata,
  event subscribers, fields, keys, relations, report layouts, page actions; the ids are the tables pinned to list
  the app (LTPIListsApp, tests/al-language-onprem/platform/system-tables), the ones measured to list it only standalone,
  and the ones that cannot be read; every other table of 2000000000..2000000999 reads the same in a slim app); more than `max_seeds` seeds; the slim
  app would keep more than `max_keep_ratio` of the files. Any error in this script also means the full path.

The leg compiles the slim app; if the slim leg fails for any reason, bc-leg.yml runs the full app in the same leg and
its result is the leg's result, provided it ran at least one test per shard (`slim-app.py check`, job slim_check). A missed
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
        self.by_key = collections.defaultdict(set)  # name, id or alias -> files declaring it
        self.ext_by_target = collections.defaultdict(set)  # extension target -> files
        self.sub_by_publisher = collections.defaultdict(set)  # publisher name or id -> files of automatic subscribers
        self.always = {}  # file -> reason
        for o in self.objs:
            if o.kind in st.PUBLISHER_KINDS.values():
                for k in (o.name, o.id):
                    if k:
                        self.corpus.add((o.kind, k))
        for o in self.objs:
            for k in (o.name, o.id, *o.aliases):
                if k:
                    self.by_key[k].add(o.path)
            if o.kind in st.EXTENSION_KINDS and o.target:
                self.ext_by_target[o.target].add(o.path)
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
                    why = 'event subscriber whose publisher the scan cannot read'
                    break
                kind, name, _event = s
                if (st.PUBLISHER_KINDS.get(kind), name) not in self.corpus:
                    why = 'event subscriber to a publisher outside this app (%s %s): can run in any test' % (kind, name)
                    break
                self.sub_by_publisher[name].add(o.path)
        if why and o.path not in self.always:
            self.always[o.path] = why


def closure(tree, seeds, always_paths, with_always=True):
    """{file: why}: how each kept file got into the slim app. with_always=False leaves the always files out as a start: what
    the seeds reach by themselves (an always file is in it only when something reached names it)."""
    kept = {}
    work = []
    keys, tokens = set(), set()

    def keep(path, why):
        if path in kept or path not in tree.files:
            return
        kept[path] = why
        work.append(path)

    for p in sorted(seeds):
        keep(p, 'seed')
    if with_always:
        for p in sorted(tree.always):
            keep(p, 'always: ' + tree.always[p])
        for p in sorted(always_paths):
            keep(p, 'always: ' + always_paths[p])
    while work:
        path = work.pop()
        for o in tree.files[path]:
            new_keys = {k for k in o.keys()}
            keys |= new_keys
            tokens |= o.tokens
            for k in new_keys:  # reverse: subscribers of this publisher
                for f in tree.sub_by_publisher.get(k, ()):
                    keep(f, 'subscribes to %s (kept in %s)' % (k, path))
            for t in o.tokens:  # forward: what this object names
                for f in tree.by_key.get(t, ()):
                    keep(f, 'named by %s' % path)
                for f in tree.ext_by_target.get(t, ()):  # reverse: extensions of what a kept file names
                    keep(f, 'extends %s (named in %s)' % (t, path))
            for k in new_keys:
                for f in tree.ext_by_target.get(k, ()):
                    keep(f, 'extends %s (kept in %s)' % (k, path))
    return kept


PLATFORM_ID = re.compile(r'(?<![\w.])2000000\d{3}(?![\w.])')


def platform_ids(config):
    """The platform system table ids (numbers) whose rows depend on the objects of the app: the ones a corpus test pins as
    listing it (LTPIListsApp), the ones only measured standalone (kept on the full app until a test pins them) and the ones
    that cannot be read (treated as listing)."""
    ids = config.get('platform_ids', {})
    return {int(i) for key in ('pinned', 'kept_unpinned', 'unknown') for i in ids.get(key, [])}


def whole_app_reads(text, tables, ids=()):
    """What in a file's text reads a listing of the whole app: a Record or Database:: use of a table of `tables`, or a number
    literal that is one of the platform system table `ids` (RecordRef.Open(2000000141)). A slim app lists fewer objects, so
    such a test sees another app."""
    text = re.sub(r"//[^\n]*|/\*.*?\*/", ' ', text, flags=re.S)
    hits = set()
    for t in tables:
        if re.search(r'(?:\bRecord\s+|\bDatabase\s*::\s*)("%s"|%s\b)' % (re.escape(t), re.escape(t)), text, re.I):
            hits.add(t)
    for m in PLATFORM_ID.finditer(text):
        if int(m.group()) in ids:
            hits.add('a platform system table number that lists the app (%s)' % m.group())
    return sorted(hits)


def whole_app_reasons(tree, paths, config):
    """One reason per file of `paths` (files of `tree`) that reads a listing of the whole app (full_tokens, full_tables, a number of
    `platform_ids`): a slim app would list fewer objects, so such a test sees another app."""
    full_tokens = set(config.get('full_tokens', []))
    tables, ids = config.get('full_tables', []), platform_ids(config)
    out = []
    for p in sorted(paths):
        hit = sorted({t for o in tree.files[p] for t in o.tokens} & full_tokens)
        hit += whole_app_reads(tree.texts[p], tables, ids)
        if hit and not reads_same_rows(p, tree.texts[p], config):
            out.append('%s names %s: it reads the metadata of the whole app' % (p, ', '.join(hit)))
    return out


def text_hash(text):
    return hashlib.sha256(text.encode('utf-8')).hexdigest()


def reads_same_rows(path, text, config):
    """True when `reviewed_reads` lists the file with the hash of exactly this text: a person checked that what it reads of a
    listing is the same in a slim app. Any edit of the file ends the exception."""
    entry = config.get('reviewed_reads', {}).get(path)
    return bool(entry) and entry.get('sha256') == text_hash(text)


def app_tests(texts, symbols):
    """{(codeunit id, test procedure)} of the [Test] procedures that {path: text} compiles with these preprocessor symbols."""
    out = set()
    for text in texts.values():
        live, stack = [], []
        for line in re.sub(r'/\*.*?\*/', ' ', text, flags=re.S).splitlines():
            line = line.split('//')[0]
            m = re.match(r'\s*#\s*(if|elif|else|endif)\b(.*)', line, re.I)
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
    for f in changed:
        if f in ignored and not f.startswith('.github/'):
            continue
        if f.startswith('.github/'):
            reasons.append('CI file changed: %s' % f)
        elif not f.startswith(app + '/') or not f.endswith('.al'):
            reasons.append('changed file is not an .al file of %s: %s' % (app, f))
        elif any(f.startswith(p) for p in config.get('always_prefixes', {})):
            reasons.append('shared fixture path changed: %s' % f)
        elif f in tree.always or f in always:
            reasons.append('changed file has a global effect (%s): %s' % (tree.always.get(f, always.get(f)), f))
        else:
            if f in tree.files:
                seeds.add(f)
            if git is not None and base:
                old = git.read(base, [f]).get(f)
                if old is not None:
                    t = Tree({f: old})
                    if f in t.always:
                        reasons.append('the base version of %s had a global effect (%s)' % (f, t.always[f]))
    for c in selection.get('apps', {}).get(app, {}).get('codeunits', []):
        if c.get('file') in tree.files:
            seeds.add(c['file'])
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
    # What a test can read is what the seeds reach. An always file that nothing reached is kept only for its global effect;
    # a subscriber in it runs only when its event is raised, by a test that names the publisher.
    reasons += whole_app_reasons(tree, closure(tree, seeds, always, with_always=False), config)
    if reasons:
        return full_path(reasons)
    total = len(tree.files)
    if len(kept) > config.get('max_keep_ratio', 0.6) * total:
        return full_path(['the slim app would keep %d of %d files' % (len(kept), total)])
    return {'mode': 'slim', 'reasons': [], 'seeds': sorted(seeds), 'keep': sorted(kept), 'files_total': total,
            'files_kept': len(kept), 'why': kept}


def side_plan(root, config, side_app, tree=None):
    """The slim plan for a test app that depends on the al-language app (OnPrem, OnPrem DotNet, Test Libraries, ...): the seeds are
    the files of al-language that declare an object the side app names (none is possible: the closure is then the always files),
    and the closure is the one of a pull request. The full
    path is taken, with the files that force it listed, when the side app or a file the seeds reach reads a listing of the whole
    app (the same rule as for a pull request: such a test would see another app)."""
    tree = tree or Tree(read_app(root, config['app']))
    side = Tree(read_app(root, side_app))
    seeds = {f for o in side.objs for t in o.tokens for f in tree.by_key.get(t, ())}
    always = always_paths(tree, config)
    reasons = []
    if len(seeds) > config.get('max_seeds', 400):
        reasons.append('%d seed files (more than %d)' % (len(seeds), config.get('max_seeds', 400)))
    bad = [s for s in seeds if not SAFE_PATH.match(s)]
    if bad:
        reasons.append('a seed path has an unusual character: %s' % bad[0])
    reasons += whole_app_reasons(side, side.files, config)  # the side app's own tests read the app they run beside
    if reasons:
        return full_path(reasons)
    kept = closure(tree, seeds, always)
    reasons += whole_app_reasons(tree, closure(tree, seeds, always, with_always=False), config)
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
           '%d seed files; the leg builds the same app without the other files and falls back to the full app when the '
           'slim leg fails.\n' % len(p['seeds'])]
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
            p = side_plan(a.repo, config, app, tree) if tree else full_path(['no tree'])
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
    ap.add_argument('cmd', choices=['plan', 'apply', 'check', 'side', 'tests'])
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
    ap.add_argument('--shards', help="check: the leg's shard list as JSON ('null': one shard of --range)")
    ap.add_argument('--range', default='', help="check: the leg's codeunit ids when --shards is 'null'")
    ap.add_argument('--ranges', help='tests: codeunit ids, "a..b|c"')
    ap.add_argument('--symbols', default='', help='tests: preprocessor symbols of the leg')
    ap.add_argument('files', nargs='*')
    a = ap.parse_args(argv)
    if a.cmd == 'check':
        shards = json.loads(a.shards)
        ok, text = check_results(a.files, [a.range] if shards is None else [x['range'] for x in shards])
        print(text)
        return 0 if ok else 1
    if a.cmd == 'tests':
        with open(os.path.join(a.repo, a.apps, 'app.json'), encoding='utf-8-sig') as f:
            symbols = a.symbols.split(',') + json.load(f).get('preprocessorSymbols', [])
        total, missing = missing_tests(read_app(a.repo, a.apps), symbols, a.ranges, a.files[0])
        print('%s: %d tests expected from the source, %d without a result' % (a.apps, total, len(missing)))
        for cid, name in missing[:20]:
            print('  no result: codeunit %d %s' % (cid, name))
        return 1 if missing or not total else 0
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
