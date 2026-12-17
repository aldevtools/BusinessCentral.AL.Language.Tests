#!/usr/bin/env python3
"""Compute which objects of tests/al-language move into the shared support app, and check that the support app closes.

    support-app.py members [--repo DIR] [--min-folders N] [--json FILE] [--tsv FILE]
    support-app.py risks   [--repo DIR] [--json FILE]

Design: plans/corpus-support-app.md (orchestration folder). This is a read-only analysis; nothing in the tree is changed.

THE MEMBERSHIP RULE (an object is a MEMBER when one of these holds, then its closure joins):
  side    a test app that depends on tests/al-language (app.json) names it. These apps are the ones that today have to
          publish the whole al-language app (OnPrem, OnPrem DotNet, Test Libraries, Try Writes, Install Session, Login
          Session, Implied Application).
  shared  files of at least --min-folders (default 2) top folders of tests/al-language name it. A subject that only one
          folder uses stays beside its tests. A test codeunit is never a seed.
  closure everything a member names (forward, by name or id token, as select-tests.py reads them), so the support app compiles
          alone. A member that names an object that cannot move (below) is a CYCLE EDGE and is reported, not followed.
CANNOT MOVE (stay in al-language): test codeunits (Subtype = Test), Install / Upgrade / TestRunner codeunits, permission
sets, permission set extensions, entitlements and profiles (app-wide effect), and extension objects (they extend a member
from the main app, which is allowed: al-language depends on the support app).
A reference is a name or id token of the object text, so the scan over-includes (a literal 60000 names table 60000). The
report lists what only an id token reaches ("weak") so the owner can check them.
"""
import argparse
import re
import shutil
import collections
import importlib.util
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
_spec = importlib.util.spec_from_file_location('select_tests', os.path.join(HERE, 'select-tests.py'))
st = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(st)

MAIN = 'tests/al-language'
NOT_MOVABLE_SUBTYPES = ('test', 'install', 'upgrade', 'testrunner')


def read_app(root, app):
    out = {}
    base = os.path.join(root, app)
    for d, _dirs, files in os.walk(base):
        for f in sorted(files):
            if f.endswith('.al'):
                full = os.path.join(d, f)
                with open(full, encoding='utf-8-sig', errors='replace') as fh:
                    out[os.path.relpath(full, root).replace(os.sep, '/')] = fh.read()
    return out


def dependents(root):
    """The test apps whose app.json depends on tests/al-language: [folder]."""
    with open(os.path.join(root, MAIN, 'app.json'), encoding='utf-8-sig') as f:
        main_id = json.load(f)['id']
    out = []
    for name in sorted(os.listdir(os.path.join(root, 'tests'))):
        p = os.path.join(root, 'tests', name, 'app.json')
        if name == 'al-language' or not os.path.isfile(p):
            continue
        with open(p, encoding='utf-8-sig') as f:
            if any(d.get('id') == main_id for d in json.load(f).get('dependencies', [])):
                out.append('tests/' + name)
    return out


PLANNED = {}  # path -> chapter a test file is planned for (--planned); a file not in it counts under its own top folder


def top_folder(path):
    if path in PLANNED:
        return PLANNED[path]
    rest = path[len(MAIN) + 1:]
    return rest.split('/')[0] if '/' in rest else '(root)'


ONLY = None  # (path, kind, name) of the shared seeds to move now (--only); None = every shared seed


def load_only(path):
    """Read the seeds to move from a `members.tsv`-style file: path, kind, id, name (tab separated; `#` lines are comments)."""
    global ONLY
    ONLY = set()
    with open(path, encoding='utf-8') as f:
        for line in f:
            if line.strip() and not line.startswith('#'):
                p, kind, _id, name = line.rstrip('\n').split('\t')[:4]
                ONLY.add((p, kind, name.lower()))


def load_planned(path):
    """Read `path<TAB>chapter` lines. Test files that the restructure has not moved yet are counted under the chapter
    they are planned for, so an object used from two chapters is a shared object before every file has moved."""
    with open(path, encoding='utf-8') as f:
        for line in f:
            if line.strip() and not line.startswith('#'):
                p, chapter = line.rstrip('\n').split('\t')[:2]
                PLANNED[p] = chapter


def immovable(o):
    if o.kind is None:
        return 'object the scan cannot read'
    if o.subtype in NOT_MOVABLE_SUBTYPES:
        return 'Subtype = %s codeunit' % o.subtype
    if o.kind in st.PERMISSION_KINDS or o.kind == 'profile':
        return '%s (app-wide effect)' % o.kind
    if o.kind in st.EXTENSION_KINDS:
        return 'extension object (stays, extends a member from the main app)'
    if o.kind == 'dotnet':
        return 'dotnet declaration'
    return None


class Graph:
    def __init__(self, texts):
        self.files = {p: st.parse_al(p, t) for p, t in texts.items()}
        self.objs = [o for p in sorted(self.files) for o in self.files[p]]
        self.by_name = collections.defaultdict(list)
        self.by_id = collections.defaultdict(list)  # (kind, id) -> objects
        for o in self.objs:
            for k in {o.name, *o.aliases} - {None}:
                self.by_name[k].append(o)
            if o.id:
                self.by_id[(o.kind, o.id)].append(o)

    def refs(self, o, ids=True):
        """Objects a given object names: (by name token, by typed id such as `Codeunit 60021` or `Page::60021`)."""
        strong, weak = [], []
        for t in o.tokens:
            for x in self.by_name.get(t, ()):
                if x is not o:
                    strong.append(x)
        if ids:
            for kind, num in typed_ids(o.text):
                for x in self.by_id.get((kind, num), ()):
                    if x is not o and x not in strong:
                        weak.append(x)
        return strong, weak


TYPED_ID = re.compile(r'\b(table|record|codeunit|page|testpage|report|query|xmlport|enum|interface|tableextension|'
                      r'pageextension)\s*(?:::)?\s*(\d{3,})\b', re.I)
KIND_OF = {'record': 'table', 'testpage': 'page'}


def typed_ids(text):
    """(object kind, id) pairs the text names with a kind word right before the id."""
    return {(KIND_OF.get(k.lower(), k.lower()), n) for k, n in TYPED_ID.findall(text)}


def key(o):
    return (o.path, o.kind, o.id, o.name)


def label(o):
    return '%s %s "%s" (%s)' % (o.kind, o.id, o.display, o.path[len(MAIN) + 1:])


def compute(root, min_folders=2, use_ids=True, prefixes=(), keep=None):
    """keep: {object key: reason}; those objects stay in al-language (they are treated like a test codeunit)."""
    keep = keep or {}
    g = Graph(read_app(root, MAIN))
    deps = dependents(root)
    why = {}  # key -> reason
    order = []

    def cannot_move(o):
        return immovable(o) or keep.get(key(o))

    def add(o, reason):
        if key(o) not in why:
            why[key(o)] = reason
            order.append(o)
            return True
        return False

    # seeds: side
    side_hits = collections.defaultdict(set)  # object key -> apps
    for app in deps:
        for p, t in read_app(root, app).items():
            for o in st.parse_al(p, t):
                for t_ in o.tokens:
                    for x in g.by_name.get(t_, ()):
                        side_hits[key(x)].add(app[len('tests/'):])
                if use_ids:
                    for kind, num in typed_ids(o.text):
                        for x in g.by_id.get((kind, num), ()):
                            side_hits[key(x)].add(app[len('tests/'):] + ' (typed id)')
    by_key = {key(o): o for o in g.objs}
    side_seed = {k: v for k, v in side_hits.items() if cannot_move(by_key[k]) is None}
    side_blocked = {k: v for k, v in side_hits.items() if cannot_move(by_key[k]) is not None}
    # seeds: shared (files of >= min_folders top folders name it; by name only)
    users = collections.defaultdict(set)
    for p, objs in g.files.items():
        toks = set().union(*[o.tokens for o in objs]) if objs else set()
        for t_ in toks:
            for x in g.by_name.get(t_, ()):
                if x.path != p:
                    users[key(x)].add(top_folder(p))
        if p in PLANNED:  # a planned test file also uses the objects it declares: its own chapter counts
            for o in objs:
                for t_ in o.tokens:
                    for x in g.by_name.get(t_, ()):
                        if x.path == p and x is not o:
                            users[key(x)].add(top_folder(p))
    shared_seed = {k: v for k, v in users.items() if len(v) >= min_folders and cannot_move(by_key[k]) is None}
    if ONLY is not None:
        shared_seed = {k: v for k, v in shared_seed.items() if (k[0], k[1], str(k[3]).lower()) in ONLY}
    for o in g.objs:  # whole folders asked for (what-if: move all of _fixtures)
        if any(o.path.startswith(MAIN + '/' + pf) for pf in prefixes) and cannot_move(o) is None:
            add(o, 'prefix')
    for k in sorted(side_seed):
        add(by_key[k], 'side: ' + ', '.join(sorted(side_seed[k])))
    for k in sorted(shared_seed):
        add(by_key[k], 'shared: %d folders' % len(shared_seed[k]))
    # closure
    edges = []  # (member, target, kind) where target cannot move or is a weak id edge
    i = 0
    while i < len(order):
        o = order[i]
        i += 1
        strong, weak = g.refs(o, use_ids)
        for x in strong:
            r = cannot_move(x)
            if r is None:
                add(x, 'closure: named by %s' % label(o))
            else:
                edges.append({'from': label(o), 'to': label(x), 'why': r, 'strength': 'name', 'from_key': key(o)})
        for x in weak:
            r = cannot_move(x)
            if r is None:
                if add(x, 'closure (id token only): named by %s' % label(o)):
                    pass
            else:
                edges.append({'from': label(o), 'to': label(x), 'why': r, 'strength': 'id token only', 'from_key': key(o)})
    return g, deps, why, order, side_hits, side_blocked, shared_seed, edges


STRING = re.compile(r"'(?:[^']|'')*'")
FRAME = re.compile(r'\(\s*(?:codeunit|table|page|report|query|xmlport|enum)\s+(\d+)\s*\)([^\']*?\bline\s+\d+)?', re.I)
ORDER_WORDS = re.compile(r'install\s*order|subscriber\s*order|app\s*order', re.I)
UBIQUITOUS = 20  # an object that more files than this name is judged by what its literals say, not by who names it


def all_texts(root):
    """Every .al file of every test app: path -> text."""
    out = {}
    for name in sorted(os.listdir(os.path.join(root, 'tests'))):
        if os.path.isfile(os.path.join(root, 'tests', name, 'app.json')):
            out.update(read_app(root, 'tests/' + name))
    return out


def literals(text):
    """The string literals of an AL text, comments left out, lower-cased."""
    return [m.group(0).lower() for m in STRING.finditer(strip_comments(text))]


def names_in(o, lits):
    """True when one of the literals names the object: its name as a whole phrase, or its id as a whole number."""
    pat = []
    if o.display:
        pat.append(r'(?<![\w])' + re.escape(o.display.lower()) + r'(?![\w])')
    if o.id:
        pat.append(r'(?<!\d)' + o.id + r'(?!\d)')
    rx = re.compile('|'.join(pat)) if pat else None
    return [l for l in lits if rx and rx.search(l)]


XLF_NOTE = re.compile(r'<note\b[^>]*from="Xliff Generator"[^>]*>\s*(\w+) ([^<]*?) - ', re.I)


def translated_objects(root):
    """{(kind, name)} lower-cased: the objects a translation file of any test app has a unit for (a unit's note reads
    `Enum RX Xl Status - EnumValue Draft - Property Caption`)."""
    out = set()
    for d, _dirs, files in os.walk(os.path.join(root, 'tests')):
        for f in files:
            if f.endswith('.xlf'):
                with open(os.path.join(d, f), encoding='utf-8-sig', errors='replace') as fh:
                    out.update((k.lower(), n.strip().lower()) for k, n in XLF_NOTE.findall(fh.read()))
    return out


def risk_keep(g, order, texts, translated=()):
    """Members that must stay in al-language, because a test could see a different result when they move: {key: reason}.
    The risk classes are the ones of the design note (corpus-support-app.md section 5), checked by what a test asserts:
      app-name    a file whose literals name an app ('AL Language ...') and also name the member, or that names a member
                  that fewer than UBIQUITOUS files name. BC prints the owning app in permission and call-stack texts.
      call-stack  a literal that has the shape of a frame of the member: Name(CodeUnit 123).Proc line 7
      order       a file that tests install order or subscriber order and names the member in a literal
      subscribers the member has an automatic event subscriber (its place in the subscriber order would change)
      translation the app ships a translation unit for it (BC resolves a caption or label translation through the app that owns the
                  object, and the unit stays in the al-language file)
      dependency-list  a consumer app reads its own dependency list (see self_reading_apps): it cannot gain the support app
      lines       the member shares a file with test code that asserts a frame with a line number
                  (the file would lose lines, and the line numbers of the staying code would shift)"""
    keep = {}
    per_file = {}
    for p, t in texts.items():
        lits = literals(t)
        has_app = any('al language' in l for l in lits)
        has_order = bool(ORDER_WORDS.search(strip_comments(t)))
        per_file[p] = (lits, has_app, has_order)
    named_by = collections.defaultdict(set)
    for p, t in texts.items():
        toks = set().union(*[o.tokens for o in st.parse_al(p, t)] or [set()])
        for o in order:
            if o.name in toks:
                named_by[key(o)].add(p)
    members = {key(o) for o in order}
    for o in order:
        k = key(o)
        if o.subscriptions and not (o.manual and not o.single):
            keep[k] = 'subscribers: has an automatic event subscriber'
            continue
        if (o.kind, (o.display or '').lower()) in translated:
            keep[k] = 'translation: a translation file has a unit for it'
            continue
        for p, (lits, has_app, has_order) in per_file.items():
            if not (has_app or has_order or any(FRAME.search(l) for l in lits)):
                continue
            frames = [l for l in lits if any(m.group(1) == o.id for m in FRAME.finditer(l))] if o.id else []
            hits = names_in(o, lits)
            if hits and has_app:
                keep[k] = 'app-name: %s names it in a literal and also names an app' % p[len('tests/'):]
            elif frames:
                keep[k] = 'call-stack: %s has a frame text that names it' % p[len('tests/'):]
            elif hits and has_order:
                keep[k] = 'order: %s tests an order and names it in a literal' % p[len('tests/'):]
            elif has_app and p != o.path and p in named_by[k] and len(named_by[k]) <= UBIQUITOUS:
                keep[k] = 'app-name: %s names an app and uses it' % p[len('tests/'):]
            if k in keep:
                break
    for p in sorted({o.path for o in order}):
        staying = [x for x in g.files[p] if key(x) not in members]
        if not staying:
            continue
        if any(m.group(2) for l in literals(texts[p]) for m in FRAME.finditer(l)):
            for o in order:
                if o.path == p and key(o) not in keep:
                    keep[key(o)] = 'lines: %s keeps test code that asserts a frame with a line number' % p[len('tests/'):]
    return keep


def self_reading_apps(root, deps, texts):
    """Dependents that read their own dependency list (their app id is in a file that reads Dependencies): they cannot gain
    a dependency on the support app without a different result. Their short names, e.g. al-language-implied-app."""
    out = set()
    for app in deps:
        with open(os.path.join(root, app, 'app.json'), encoding='utf-8-sig') as f:
            app_id = json.load(f)['id']
        if any(app_id in t and re.search(r'Dependenc', t) for t in texts.values()):
            out.add(app[len('tests/'):])
    return out


def plan(root, min_folders=2, use_ids=True, prefixes=(), keepback=True):
    """compute() plus the keep-back fixed point: a member with a risk stays, and so does every member that names it."""
    keep = {}
    texts = all_texts(root) if keepback else {}
    readers = self_reading_apps(root, dependents(root), texts) if keepback else set()
    translated = translated_objects(root) if keepback else set()
    while True:
        res = compute(root, min_folders, use_ids, prefixes, keep)
        g, order, edges = res[0], res[3], res[7]
        new = risk_keep(g, order, texts, translated) if keepback else {}
        if keepback:
            for o in order:
                apps = sorted(x.split(' ')[0] for x in res[4].get(key(o), ()) if x.split(' ')[0] in readers)
                if apps and key(o) not in new:
                    new[key(o)] = 'dependency-list: %s reads its own dependency list and would gain a dependency' % ', '.join(apps)
        for e in edges:
            new.setdefault(e['from_key'], 'names a kept-back object: ' + e['to'])
        new = {k: v for k, v in new.items() if k not in keep}
        if not new:
            return res, keep
        keep.update(new)


SUPPORT = 'tests/al-language-support'


def object_spans(text):
    """[(start, end)] of the top-level objects of one .al file, as offsets into the text.
    An object starts at its first token (an attribute or the keyword) and ends after its closing brace. Comments
    right before it (no blank line between) belong to it; any other text between two objects stays with the first one."""
    spans = []
    depth = 0
    start = None
    prev_end = 0
    for m in st.LEX.finditer(text):
        t = m.group(0)
        if t.startswith('//') or t.startswith('/*'):
            continue
        if depth == 0:
            if t == '{':
                depth = 1
            elif start is None and t.strip():
                start = m.start() + (len(t) - len(t.lstrip()))
            continue
        if t == '{':
            depth += 1
        elif t == '}':
            depth -= 1
            if depth == 0:
                spans.append((start, m.end()))
                start = None
    # pull the comment block right before each object into it
    out = []
    prev_end = 0
    for a, b in spans:
        gap = text[prev_end:a]
        cut = gap.rfind('\n\n')
        a2 = prev_end + (cut + 2 if cut >= 0 else (0 if prev_end == 0 else gap.find('\n') + 1 if '\n' in gap else len(gap)))
        out.append((a2, b))
        prev_end = b
    return out


def tidy(moved):
    """The moved text of a split file: no blank lines in front, one line end at the end."""
    return moved.lstrip('\r\n').rstrip() + '\n'


def split_file(text, spans, moving):
    """(staying text, moving text) of one file; moving is a set of span indexes. Every byte goes to exactly one side;
    the file header stays."""
    stay, move, pos = [], [], 0
    for i, (a, b) in enumerate(spans):
        # the text before the first object (the file header) stays with the test code
        (move if i in moving and i > 0 else stay).append(text[pos:a])
        (move if i in moving else stay).append(text[a:b])
        pos = b
    tail = text[pos:]
    stay.append(tail)
    return ''.join(stay), ''.join(move)


LAYOUT = re.compile(r"(?:LayoutFile|RDLCLayout|WordLayout|ExcelLayout)\s*=\s*'([^']+)'", re.I)


def place(target, text):
    """Write text into the support app. A file that an earlier run already moved objects of gets the new objects appended."""
    if os.path.exists(target):
        with open(target, encoding='utf-8', newline='') as f:
            text = f.read().rstrip() + '\n\n' + text.lstrip('\r\n')
    with open(target, 'w', encoding='utf-8', newline='') as f:
        f.write(text)


def cmd_split(a):
    """Move the members into tests/al-language-support (the files of the working tree change; run it once)."""
    (g, deps, why, order, _sh, _sb, _ss, edges), keep = plan(a.repo, a.min_folders, not a.no_ids, a.seed_prefix, not a.no_keepback)
    if edges:
        print('cycle edges: nothing moved')
        return 1
    members = {key(o) for o in order}
    by_file = collections.defaultdict(list)
    for o in order:
        by_file[o.path].append(o)
    texts = read_app(a.repo, MAIN)
    layouts = set()
    for path, objs in sorted(by_file.items()):
        text = open(os.path.join(a.repo, path), encoding='utf-8', newline='').read()
        spans = object_spans(text)
        parsed = st.parse_al(path, text)
        if len(parsed) != len(spans):
            raise SystemExit('%s: %d objects but %d spans' % (path, len(parsed), len(spans)))
        moving = {i for i, o in enumerate(parsed) if key(o) in members}
        rel = path[len(MAIN) + 1:]
        target = os.path.join(a.repo, SUPPORT, rel)
        os.makedirs(os.path.dirname(target), exist_ok=True)
        if len(moving) == len(parsed):
            with open(os.path.join(a.repo, path), encoding='utf-8', newline='') as f:
                place(target, f.read())
            os.remove(os.path.join(a.repo, path))
            layouts.update(m for o in objs for m in LAYOUT.findall(o.text))
            continue
        stay, move = split_file(text, spans, moving)
        for i in moving:
            layouts.update(LAYOUT.findall(parsed[i].text))
        place(target, tidy(move))
        with open(os.path.join(a.repo, path), 'w', encoding='utf-8', newline='') as f:
            f.write(stay)
    for lay in sorted(layouts):
        src = os.path.join(a.repo, MAIN, lay.lstrip('./'))
        dst = os.path.join(a.repo, SUPPORT, lay.lstrip('./'))
        if not os.path.exists(src):
            print('layout file not found: ' + lay)
            continue
        users = [p for p, t in texts.items() if lay in t and not any(key(o) in members for o in g.files[p] if lay in o.text) and p not in by_file]
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        if users:
            print('layout %s is also used by %s: copied' % (lay, users))
            shutil.copy(src, dst)
        else:
            os.rename(src, dst)
    print('moved %d objects of %d files; layout files %d' % (len(order), len(by_file), len(layouts)))
    return 0


def cmd_check(a):
    """The support app compiles alone: no object of tests/al-language-support names an object of tests/al-language (exit 1).
    Names and typed ids are read the way select-tests.py reads them, so a hit can be a false alarm: rename the object."""
    sup = Graph(read_app(a.repo, SUPPORT))
    main = Graph(read_app(a.repo, MAIN))
    bad = set()
    for o in sup.objs:
        strong, weak = main.refs(o, True)
        for x in strong + weak:
            bad.add('%s names %s' % (label_in(o, SUPPORT), label(x)))
    for o in sup.objs:
        if o.id and main.by_id.get((o.kind, o.id)):
            bad.add('%s %s is declared in both apps' % (o.kind, o.id))
    with open(os.path.join(a.repo, SUPPORT, 'app.json'), encoding='utf-8-sig') as f:
        sup_publisher = json.load(f).get('publisher')
    with open(os.path.join(a.repo, MAIN, 'app.json'), encoding='utf-8-sig') as f:
        if sup_publisher and sup_publisher == json.load(f).get('publisher'):
            bad.add('the support app has the publisher of al-language: tests that count the installed apps of a publisher '
                    '(NAV App Installed App, R7169) would count it')
    for b in sorted(bad):
        print('support app edge back into al-language: ' + b)
    pins = identity_pins(a.repo, sup.objs)
    for p, o in pins:
        print('app identity pin: %s reads an app identity and names %s of the support app: keep the object beside it, or list the pair in %s after reading the test' % (p, o, IDENTITY_REVIEWED))
    print('support app: %d objects in %d files; edges back into al-language: %d; app identity pins: %d' % (len(sup.objs), len(sup.files), len(bad), len(pins)))
    return 1 if bad or pins else 0


IDENTITY_READ = re.compile(r'App\s+(?:Runtime\s+)?Package\s+ID|Runtime\s+Package\s+ID|GetCurrentModuleInfo|GetCallerModuleInfo|GetModuleInfo', re.I)
IDENTITY_REVIEWED = '.github/restructure/identity-reviewed.tsv'


def load_identity_reviewed(root):
    """{(path, object name lower)}: pairs a person read and found that the test does not compare the object's app with another app."""
    out = set()
    p = os.path.join(root, IDENTITY_REVIEWED)
    if os.path.isfile(p):
        with open(p, encoding='utf-8') as f:
            for line in f:
                if line.strip() and not line.startswith('#'):
                    path, name = line.rstrip('\n').split('\t')[:2]
                    out.add((path, name.lower()))
    return out


def identity_pins(root, sup_objs):
    """Files of the other test apps that read an app identity (an App Package ID column, ModuleInfo, NavApp ...) and name an
    object of the support app: [(path, object)]. Such a test may assert that the object belongs to the app of the test (the
    same App Runtime Package ID as a table of the test app), so the object must stay in that app. An object that more than
    UBIQUITOUS of these files name is a helper, not a subject, and is not listed. A pair in IDENTITY_REVIEWED is skipped."""
    reviewed = load_identity_reviewed(root)
    texts = all_texts(root)
    named = collections.defaultdict(set)
    hits = []
    for p, t in texts.items():
        if p.startswith(SUPPORT + '/'):
            continue
        code = strip_comments(t)
        if not IDENTITY_READ.search(code):
            continue
        lits = literals(t)
        toks = set().union(*[o.tokens for o in st.parse_al(p, t)] or [set()])
        for o in sup_objs:
            if o.name in toks or (o.id and o.id in toks) or names_in(o, lits):
                named[key(o)].add(p)
                if p != o.path:
                    hits.append((p, o))
    return sorted((p, label(o)) for p, o in hits
                  if len(named[key(o)]) <= UBIQUITOUS and (p, (o.display or '').lower()) not in reviewed)


def label_in(o, base):
    return '%s %s "%s" (%s)' % (o.kind, o.id, o.display, o.path[len(base) + 1:])


def cmd_members(a):
    (g, deps, why, order, side_hits, side_blocked, shared_seed, edges), keep = plan(a.repo, a.min_folders, not a.no_ids, a.seed_prefix, not a.no_keepback)
    files = sorted({o.path for o in order})
    mixed = []
    members = {key(o) for o in order}
    for p in files:
        if any(key(o) not in members for o in g.files[p]):
            mixed.append(p)
    # the closure check: no member names a movable object that is not a member (the support app would need al-language)
    violations = []
    for o in order:
        strong, weak = g.refs(o, not a.no_ids)
        for x in strong + weak:
            if key(x) not in members and immovable(x) is None and key(x) not in keep:
                violations.append({'from': label(o), 'to': label(x)})
    kinds = collections.Counter(o.kind for o in order)
    reasons = collections.Counter(why[key(o)].split(':')[0].split(' (')[0] for o in order)
    subs = [label(o) for o in order if o.subscriptions and not (o.manual and not o.single)]
    singles = [label(o) for o in order if o.single]
    out = {
        'min_folders': a.min_folders, 'dependents': deps, 'objects_total_main': len(g.objs),
        'members': len(order), 'files': len(files), 'by_kind': dict(kinds), 'by_reason': dict(reasons),
        'kept_back': [{'object': k[1] + ' ' + str(k[2]) + ' "' + str(k[3]) + '"', 'path': k[0], 'reason': v} for k, v in sorted(keep.items(), key=lambda kv: kv[0][0])],
        'files_mixed_need_split': mixed, 'cycle_edges': edges, 'closure_violations': violations,
        'side_blocked_by_immovable': [[label(by) if False else k[0], k[3], sorted(v)] for k, v in sorted(side_blocked.items())],
        'automatic_subscribers_in_members': subs, 'single_instance_in_members': singles,
        'rows': [{'path': o.path, 'kind': o.kind, 'id': o.id, 'name': o.display, 'why': why[key(o)]} for o in order],
    }
    if a.json:
        with open(a.json, 'w', encoding='utf-8') as f:
            json.dump(out, f, indent=1)
    if a.tsv:
        with open(a.tsv, 'w', encoding='utf-8') as f:
            f.write('path\tkind\tid\tname\twhy\n')
            for r in out['rows']:
                f.write('\t'.join(str(r[k] or '') for k in ('path', 'kind', 'id', 'name', 'why')) + '\n')
    print('min_folders=%d ids=%s: %d member objects in %d files of %d objects; mixed files %d; cycle edges %d' % (
        a.min_folders, not a.no_ids, len(order), len(files), len(g.objs), len(mixed), len(edges)))
    print('by reason:', dict(reasons))
    print('by kind:', dict(kinds))
    # which dependents can switch: those that name nothing that stays in al-language
    for app in deps:
        short = app[len('tests/'):]
        blockers = sorted({'%s %s "%s"' % (k[1], k[2], k[3]) for k, apps in side_blocked.items()
                           if any(x.split(' ')[0] == short for x in apps)})
        print('dependent %-34s %s' % (short, 'can switch' if not blockers else 'stays on al-language, names: ' + ', '.join(blockers)))
    print('closure violations: %d, cycle edges: %d; kept back in al-language: %d' % (len(violations), len(edges), len(keep)))
    for k, v in sorted(keep.items(), key=lambda kv: (kv[0][0], str(kv[0][2]))):
        print('  kept back: %s %s "%s": %s' % (k[1], k[2], k[3], v))
    for e in edges[:20]:
        print('  cycle edge: %(from)s -> %(to)s [%(why)s, %(strength)s]' % e)
    return 1 if violations or edges else 0


RISKS = [
    # (id, what changes when the object lives in another app, regex over the .al text without comments, scope)
    # scope: all = every matching file can change (the whole app's objects or apps are read);
    #        code = matching files that name a member with code (a frame, a caller module or a grant of it);
    #        named = matching files that name any member; member = only the member files themselves (their own text moves).
    ('subscriber-listing', 'tests that read the list of subscribers or count them (Event Subscription table)',
     r'event\s+subscription|EventSubscription', 'all'),
    ('installed-apps-module-info', 'tests that read installed apps, their count or the module info of the running or calling app',
     r'NavApp\s*\.|ModuleInfo|Published\s+Application|NAV\s+App\s+Installed\s+App|Installed\s+Application|'
     r'Extension\s+Management|Dependency\s+Mgt|Application\s+Dependency', 'all'),
    ('object-metadata-listing', 'tests that list the objects of the whole app or read app-wise object metadata',
     r'AllObj|Application\s+Object\s+Metadata|(?:Table|Codeunit|Page|Report|Query|XMLport)\s+Metadata|System\s+Object|'
     r'App\s+Package\s+ID|Object\s+Metadata', 'all'),
    ('call-stack-text', 'tests that read call stacks (frames carry the object name and the app name)',
     r'GetLastErrorCallStack|Callstack|CallStack|SessionInformation', 'code'),
    ('app-name-literal', 'tests whose expected text holds the name or id of the main app: a moved object may report the support app instead',
     r'AL\s+Language\s+Coverage\s+Tests(?!\s*\()|a1b2c3d4-e5f6-7890-abcd-ef1234567890', 'named'),
    ('permissions', 'tests that assign or read permissions of objects (grants name an object of another app)',
     r'(?<!Test)(?<!Inherent)Permissions\s*=|InherentPermissions|InherentEntitlements|permissionset|'
     r'Permission\s+Mock|Access\s+Control|Effective\s+Permission', 'code'),
    ('access-internal', 'files with Access = Internal (visible only inside one app, or to apps in internalsVisibleTo)',
     r'Access\s*=\s*Internal', 'member'),
    ('subscriber-order', 'tests of the order in which subscribers of different apps run',
     r'subscriber\s*order|SubscriberOrder|app\s*order|AppOrder', 'all'),
    ('layout-resource-file', 'reports and xmlports with layout files, resources, labels read by app resource',
     r'RDLCLayout|WordLayout|ExcelLayout|\.rdlc?\b|\.docx|\.xlsx|GetResource|ListResources|LayoutFile|DefaultRenderingLayout', 'member'),
    ('conditional-compilation', 'files with #if (the support app must get the same preprocessor symbols)',
     r'^\s*#\s*if\b', 'member'),
]


def strip_comments(text):
    return ''.join(m.group(0) for m in st.LEX.finditer(text) if not (m.group(0).startswith('//') or m.group(0).startswith('/*')))


def cmd_risks(a):
    import re
    g, deps, why, order, side_hits, side_blocked, shared_seed, edges = compute(a.repo, a.min_folders, not a.no_ids, a.seed_prefix)
    members = {key(o) for o in order}
    member_keys = set()
    for o in order:
        member_keys.update(k for k in (o.name, o.id) if k)
    member_files = {o.path for o in order}
    mixed = sorted(p for p in member_files if any(key(o) not in members for o in g.files[p]))
    texts = dict(read_app(a.repo, MAIN))
    for app in deps:
        texts.update(read_app(a.repo, app))
    out = {'members': len(order), 'files_with_members': len(member_files), 'mixed_files': mixed, 'risks': {}}
    file_tokens = {}
    for p, t in texts.items():
        file_tokens[p] = set().union(*[o.tokens for o in st.parse_al(p, t)] or [set()])
    name_keys = {o.name for o in order if o.name}
    code_keys = {o.name for o in order if o.name and ('procedure ' in o.text or 'trigger ' in o.text)}
    for rid, what, rx, scope in RISKS:
        pat = re.compile(rx, re.I | re.M)
        hit_all, hit_member_files, hit_names_member, hit_named_any = [], [], [], []
        for p, t in sorted(texts.items()):
            body = strip_comments(t)
            if not pat.search(body):
                continue
            hit_all.append(p)
            if p in member_files:
                hit_member_files.append(p)
            if p not in member_files and (file_tokens[p] & name_keys):
                hit_named_any.append(p)
            if p not in member_files and (file_tokens[p] & code_keys):
                hit_names_member.append(p)
        affected = {'all': hit_all, 'member': hit_member_files, 'code': sorted(set(hit_member_files) | set(hit_names_member)),
                    'named': sorted(set(hit_member_files) | set(hit_named_any))}[scope]
        out['risks'][rid] = {'what': what, 'scope': scope, 'files_matching': len(hit_all), 'affected_files': affected,
                             'member_files_matching': hit_member_files,
                             'files_matching_and_naming_a_code_member': hit_names_member}
    # extension objects of members that stay in the main app: do member bodies use the fields they add?
    ext_hazard = []
    ext_of = collections.defaultdict(list)
    for o in g.objs:
        if o.kind in st.EXTENSION_KINDS and o.target:
            ext_of[o.target].append(o)
    for o in order:
        for e in ext_of.get(o.name, []):
            if key(e) in members:
                continue
            added = {m.lower() for m in re.findall(r'\bfield\s*\(\s*\d+\s*;\s*("[^"]+"|\w+)', texts[e.path], re.I)}
            added = {x.strip('"') for x in added}
            used = sorted(added & o.tokens) if added else []
            ext_hazard.append({'member': label(o), 'extension_stays': label(e), 'member_names_added_fields': used,
                               'other_members_naming_added_fields': []})
    out['extensions_of_members'] = ext_hazard
    out['extension_hazards_member_uses_added_field'] = [x for x in ext_hazard if x['member_names_added_fields']]
    # subscribers
    pub_keys = {k for o in order if o.kind in st.PUBLISHER_KINDS.values() for k in (o.name, o.id) if k}
    sub_in_members = [label(o) for o in order if o.subscriptions and not (o.manual and not o.single)]
    sub_of_member_pub = []
    for o in g.objs:
        if key(o) in members or not o.subscriptions:
            continue
        for s in o.subscriptions:
            if s and s[1] in pub_keys:
                sub_of_member_pub.append(label(o))
                break
    out['automatic_subscribers_inside_members'] = sub_in_members
    out['subscribers_in_main_to_member_publishers'] = sub_of_member_pub
    out['single_instance_members'] = [label(o) for o in order if o.single]
    # line-sensitive and name-in-literal files (restructure sensitive-files.tsv)
    sens = {}
    sp = os.path.join(a.repo, '.github/restructure/sensitive-files.tsv')
    if os.path.isfile(sp):
        for line in open(sp, encoding='utf-8'):
            if '\t' in line and not line.startswith('path\t'):
                path, pats = line.rstrip('\n').split('\t', 1)
                sens[path] = pats
    out['sensitive_files_losing_lines'] = [{'path': p, 'patterns': sens[p]} for p in mixed if p in sens]
    out['sensitive_files_moving_whole'] = [{'path': p, 'patterns': sens[p]} for p in sorted(member_files - set(mixed)) if p in sens]
    out['sensitive_files_naming_a_member'] = [{'path': p, 'patterns': sens[p]} for p in sorted(sens) if p in file_tokens
                                              and p not in member_files and (file_tokens[p] & name_keys)]
    # members that name objects of the fixture and cross-app fixtures
    fix = collections.defaultdict(set)
    other = {}
    for name in sorted(os.listdir(os.path.join(a.repo, 'tests'))):
        d = 'tests/' + name
        if d == MAIN or d in deps or not os.path.isfile(os.path.join(a.repo, d, 'app.json')) or name == 'must-not-compile':
            continue
        for p, t in read_app(a.repo, d).items():
            for o in st.parse_al(p, t):
                for k in {o.name, *o.aliases} - {None}:
                    other.setdefault(k, set()).add(name)
    for o in order:
        for t in o.tokens:
            for app in other.get(t, ()):
                fix[app].add(o.display)
    out['members_naming_other_apps'] = {k: sorted(v) for k, v in sorted(fix.items())}
    # member files with Access = Internal declared
    out['member_objects_with_access_internal'] = [label(o) for o in order if re.search(r'Access\s*=\s*Internal', texts[o.path])]
    if a.json:
        with open(a.json, 'w', encoding='utf-8') as f:
            json.dump(out, f, indent=1)
    print('members %d in %d files (%d mixed)' % (len(order), len(member_files), len(mixed)))
    for rid, r in out['risks'].items():
        print('%-28s scope %-6s matching %4d | affected %4d | member files %3d' % (
            rid, r['scope'], r['files_matching'], len(r['affected_files']), len(r['member_files_matching'])))
    for k in ('extensions_of_members', 'extension_hazards_member_uses_added_field', 'automatic_subscribers_inside_members',
              'subscribers_in_main_to_member_publishers', 'single_instance_members', 'sensitive_files_losing_lines',
              'sensitive_files_moving_whole', 'sensitive_files_naming_a_member', 'member_objects_with_access_internal'):
        print('%-45s %d' % (k, len(out[k])))
    print('members naming other apps:', {k: len(v) for k, v in out['members_naming_other_apps'].items()})
    return 0


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('cmd', choices=['members', 'risks', 'split', 'check'])
    ap.add_argument('--repo', default='.')
    ap.add_argument('--min-folders', type=int, default=2)
    ap.add_argument('--no-ids', action='store_true', help='count only name tokens as references')
    ap.add_argument('--seed-prefix', action='append', default=[], help='what-if: also move every movable object under this folder of tests/al-language (e.g. _fixtures/)')
    ap.add_argument('--no-keepback', action='store_true', help='skip the risk scan: every member of the rule moves')
    ap.add_argument('--planned', help='TSV `path<TAB>chapter`: the chapter an unmoved test file is planned for (see top_folder)')
    ap.add_argument('--only', help='TSV `path<TAB>kind<TAB>id<TAB>name`: move only these shared seeds (and what they need)')
    ap.add_argument('--json')
    ap.add_argument('--tsv')
    a = ap.parse_args(argv)
    global ONLY
    ONLY = None
    if a.only:
        load_only(a.only)
    PLANNED.clear()
    if a.planned:
        load_planned(a.planned)
    if a.cmd == 'members':
        return cmd_members(a)
    if a.cmd == 'split':
        return cmd_split(a)
    if a.cmd == 'check':
        return cmd_check(a)
    return cmd_risks(a)


if __name__ == '__main__':
    sys.exit(main())
