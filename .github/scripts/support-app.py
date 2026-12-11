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


def top_folder(path):
    rest = path[len(MAIN) + 1:]
    return rest.split('/')[0] if '/' in rest else '(root)'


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


def compute(root, min_folders=2, use_ids=True, prefixes=()):
    g = Graph(read_app(root, MAIN))
    deps = dependents(root)
    why = {}  # key -> reason
    order = []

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
    side_seed = {k: v for k, v in side_hits.items() if immovable(by_key[k]) is None}
    side_blocked = {k: v for k, v in side_hits.items() if immovable(by_key[k]) is not None}
    # seeds: shared (files of >= min_folders top folders name it; by name only)
    users = collections.defaultdict(set)
    for p, objs in g.files.items():
        toks = set().union(*[o.tokens for o in objs]) if objs else set()
        for t_ in toks:
            for x in g.by_name.get(t_, ()):
                if x.path != p:
                    users[key(x)].add(top_folder(p))
    shared_seed = {k: v for k, v in users.items() if len(v) >= min_folders and immovable(by_key[k]) is None}
    for o in g.objs:  # whole folders asked for (what-if: move all of _fixtures)
        if any(o.path.startswith(MAIN + '/' + pf) for pf in prefixes) and immovable(o) is None:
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
            r = immovable(x)
            if r is None:
                add(x, 'closure: named by %s' % label(o))
            else:
                edges.append({'from': label(o), 'to': label(x), 'why': r, 'strength': 'name'})
        for x in weak:
            r = immovable(x)
            if r is None:
                if add(x, 'closure (id token only): named by %s' % label(o)):
                    pass
            else:
                edges.append({'from': label(o), 'to': label(x), 'why': r, 'strength': 'id token only'})
    return g, deps, why, order, side_hits, side_blocked, shared_seed, edges


def cmd_members(a):
    g, deps, why, order, side_hits, side_blocked, shared_seed, edges = compute(a.repo, a.min_folders, not a.no_ids, a.seed_prefix)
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
            if key(x) not in members and immovable(x) is None:
                violations.append({'from': label(o), 'to': label(x)})
    kinds = collections.Counter(o.kind for o in order)
    reasons = collections.Counter(why[key(o)].split(':')[0].split(' (')[0] for o in order)
    subs = [label(o) for o in order if o.subscriptions and not (o.manual and not o.single)]
    singles = [label(o) for o in order if o.single]
    out = {
        'min_folders': a.min_folders, 'dependents': deps, 'objects_total_main': len(g.objs),
        'members': len(order), 'files': len(files), 'by_kind': dict(kinds), 'by_reason': dict(reasons),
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
    print('closure violations: %d, cycle edges: %d' % (len(violations), len(edges)))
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
    ap.add_argument('cmd', choices=['members', 'risks'])
    ap.add_argument('--repo', default='.')
    ap.add_argument('--min-folders', type=int, default=2)
    ap.add_argument('--no-ids', action='store_true', help='count only name tokens as references')
    ap.add_argument('--seed-prefix', action='append', default=[], help='what-if: also move every movable object under this folder of tests/al-language (e.g. _fixtures/)')
    ap.add_argument('--json')
    ap.add_argument('--tsv')
    a = ap.parse_args(argv)
    if a.cmd == 'members':
        return cmd_members(a)
    return cmd_risks(a)


if __name__ == '__main__':
    sys.exit(main())
