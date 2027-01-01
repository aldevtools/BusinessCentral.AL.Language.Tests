#!/usr/bin/env python3
"""Self-test for slim-app.py: the closure (forward references, extensions, subscribers), the always-kept files, every
reason for the full path, `apply` on a temporary tree, and the real tree against .github/slim-app.json."""
import pathlib
import importlib.util
import json
import os
import subprocess
import tempfile
import textwrap
from pathlib import Path

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location('slim_app', HERE / 'slim-app.py')
sa = importlib.util.module_from_spec(spec)
spec.loader.exec_module(sa)

FAILED = []


def check(name, cond, detail=''):
    print('%s %s%s' % ('ok  ' if cond else 'FAIL', name, '' if cond else ': %s' % detail))
    if not cond:
        FAILED.append(name)


APP = 'tests/app'
CONFIG = {'app': APP, 'max_seeds': 5, 'max_keep_ratio': 0.9,
          'always_prefixes': {APP + '/_fixtures/': 'shared fixtures'},
          'full_tokens': ['allobj'],
          'full_tables': ['Event Subscription', 'Field']}
CONFIG['platform_ids'] = sa.load_config(str(HERE.parent / 'slim-app.json'))['platform_ids']


def codeunit(id_, name, body='', attrs=''):
    return 'codeunit %d "%s"\n{\n%s\n    trigger OnRun()\n    begin\n%s\n    end;\n}\n' % (id_, name, attrs, body)


def table(id_, name):
    return 'table %d "%s"\n{\n    fields { field(1; Id; Integer) { } }\n}\n' % (id_, name)


TREE = {
    '_fixtures/Fix.al': codeunit(60001, 'Fix'),
    'a/Test.al': codeunit(50001, 'Test A', 'Rec.Run(); "Lib A".Run();', 'Subtype = Test;'),
    'a/LibA.al': codeunit(50002, 'Lib A', '"Table A".Init();'),
    'a/TableA.al': table(50003, 'Table A'),
    'a/ExtA.al': 'tableextension 50004 "Ext A" extends "Table A"\n{\n    fields { field(50004; X; Integer) { } }\n}\n',
    'a/SubA.al': codeunit(50005, 'Sub A', '', 'EventSubscriberInstance = StaticAutomatic;') +
                 'codeunit 50015 "Sub A2"\n{\n    [EventSubscriber(ObjectType::Table, Database::"Table A", \'OnAfterInsertEvent\', \'\', false, false)]\n'
                 '    local procedure X() begin end;\n}\n',
    'b/TestB.al': codeunit(50011, 'Test B', '"Lib B".Run();', 'Subtype = Test;'),
    'b/LibB.al': codeunit(50012, 'Lib B'),
    'b/TableB.al': table(50013, 'Table B'),
    'b/SubB.al': 'codeunit 50014 "Sub B"\n{\n    [EventSubscriber(ObjectType::Table, Database::"Table B", \'OnAfterInsertEvent\', \'\', false, false)]\n'
                 '    local procedure X() begin end;\n}\n',
    'b/ExtB.al': 'tableextension 50016 "Ext B" extends "Table B"\n{\n}\n',
    'g/PlatformSub.al': 'codeunit 50020 "Platform Sub"\n{\n    [EventSubscriber(ObjectType::Table, Database::Customer, \'OnAfterInsertEvent\', \'\', false, false)]\n'
                        '    local procedure X() begin end;\n}\n',
    'g/Install.al': codeunit(50021, 'Inst', '', 'Subtype = Install;'),
    'g/Perm.al': 'permissionset 50022 "Perm"\n{\n    Assignable = true;\n}\n',
    'g/ManualSub.al': 'codeunit 50023 "Manual Sub"\n{\n    EventSubscriberInstance = Manual;\n'
                      '    [EventSubscriber(ObjectType::Table, Database::Customer, \'OnAfterInsertEvent\', \'\', false, false)]\n'
                      '    local procedure X() begin end;\n}\n',
    'g/BaseExt.al': 'tableextension 50040 "Base Ext" extends Customer\n{\n    fields { field(50040; X; Integer) { } }\n}\n',
    'c/Unrelated.al': codeunit(50030, 'Unrelated'),
    'c/Meta.al': codeunit(50031, 'Meta', 'AllObj.FindFirst();', 'Subtype = Test;'),
}


def paths(prefix=APP + '/'):
    return {prefix + k: v for k, v in TREE.items()}


def tree():
    return sa.Tree(paths())


def kept(seeds):
    t = tree()
    return set(sa.closure(t, {APP + '/' + s for s in seeds}, sa.always_paths(t, CONFIG)))


def rel(s):
    return {p[len(APP) + 1:] for p in s}


# --- closure
k = rel(kept(['a/Test.al']))
check('forward: the test keeps what it names, transitively', {'a/Test.al', 'a/LibA.al', 'a/TableA.al'} <= k, k)
check('forward: an unrelated file is left out', 'c/Unrelated.al' not in k and 'b/TestB.al' not in k and 'b/LibB.al' not in k, k)
check('reverse: an extension of a kept table is kept', 'a/ExtA.al' in k, k)
check('reverse: a subscriber of a kept publisher is kept', 'a/SubA.al' in k, k)
check('reverse: the subscriber and extension of a table nobody kept stay out',
      'b/SubB.al' not in k and 'b/ExtB.al' not in k, k)
check('always: shared fixtures', '_fixtures/Fix.al' in k, k)
check('always: platform subscriber, install codeunit, permission set',
      {'g/PlatformSub.al', 'g/Install.al', 'g/Perm.al'} <= k, k)
check('a Manual subscriber that nothing names is left out', 'g/ManualSub.al' not in k, k)
check('a changed file in a second folder keeps its own closure', {'b/TestB.al', 'b/LibB.al'} <= rel(kept(['b/TestB.al'])))
t = tree()
check('classification: always reasons are named', all(t.always[APP + '/' + f] for f in
      ('g/PlatformSub.al', 'g/Install.al', 'g/Perm.al')))
check('classification: ordinary files are not always', not any(APP + '/' + f in t.always for f in
      ('a/Test.al', 'a/LibA.al', 'a/SubA.al', 'b/SubB.al', 'g/ManualSub.al')), sorted(t.always))


# --- plan
def selection(**kw):
    s = {'mode': 'subset', 'changed_files': [], 'ignored_files': [],
         'apps': {APP: {'codeunits': [{'id': 50001, 'file': APP + '/a/Test.al'}]}}}
    s.update(kw)
    return s


def plan(sel, config=CONFIG, texts=None):
    with tempfile.TemporaryDirectory() as d:
        for p, text in (texts or paths()).items():
            f = Path(d) / p
            f.parent.mkdir(parents=True, exist_ok=True)
            f.write_text(text, encoding='utf-8')
        return sa.plan(d, config, sel)


p = plan(selection(changed_files=[APP + '/a/Test.al']))
check('plan: a changed test is a slim app', p['mode'] == 'slim' and APP + '/a/LibA.al' in p['keep'], p)
check('plan: the slim app is smaller than the app', p['files_kept'] < p['files_total'], p)
check('plan: the seeds are the changed file and the selected files', p['seeds'] == [APP + '/a/Test.al'], p)
p2 = plan(selection(changed_files=[APP + '/b/LibB.al']))
check('plan: a selected test that is not a changed file is a seed', p2['mode'] == 'slim' and APP + '/a/Test.al' in p2['seeds'], p2)


def why_full(sel, text, **kw):
    p = plan(sel, **kw)
    check('full: ' + text, p['mode'] == 'full' and p['reasons'], p)
    return p


why_full(selection(mode='full'), 'the selection is a full run')
why_full(selection(changed_files=['.github/workflows/ci.yml']), 'a CI file changed')
why_full(selection(changed_files=[APP + '/app.json']), 'app.json changed')
why_full(selection(changed_files=[APP + '/_fixtures/Fix.al']), 'a shared fixture changed')
why_full(selection(changed_files=[APP + '/g/Install.al']), 'a file with a global effect changed')
why_full(selection(changed_files=[APP + '/g/PlatformSub.al']), 'a platform subscriber changed')
why_full(selection(changed_files=['tests/other/X.al']), 'a file outside the app changed')
why_full(selection(changed_files=[APP + '/session/res/x.json']), 'a resource of the app changed')
why_full(selection(changed_files=[APP + '/c/Meta.al'], apps={APP: {'codeunits': [{'id': 50031, 'file': APP + '/c/Meta.al'}]}}),
         'a kept file lists the objects of the app')
why_full(selection(changed_files=[APP + '/a/Test.al']), 'too many files kept',
         config=dict(CONFIG, max_keep_ratio=0.2))
why_full(selection(changed_files=[APP + '/a/Test.al']), 'too many seeds', config=dict(CONFIG, max_seeds=0))
why_full(selection(changed_files=[], apps={}), 'no seed file')
ig = plan(selection(changed_files=[APP + '/a/Test.al', 'docs/x.md'], ignored_files=['docs/x.md']))
check('plan: an ignored file outside the app is no reason', ig['mode'] == 'slim', ig)
# A changed file of the support app: every leg compiles that app whole, so only what the selected tests reach in it counts.
SUPPORT = sa.st.SUPPORT_APPS[0]


def with_support(uses, **files):
    texts = dict(paths())
    texts[APP + '/a/Test.al'] = codeunit(50001, 'Test A', '    procedure T() var L: Codeunit "%s"; begin end;' % uses)
    texts.update({SUPPORT + '/%s.al' % k: v for k, v in files.items()})
    return texts


helper = codeunit(70001, 'Sup Helper')
lister = codeunit(70002, 'Sup Lister', '    procedure L() var O: Record AllObj; begin end;')
sup = selection(changed_files=[SUPPORT + '/Helper.al'])
s1 = plan(sup, texts=with_support('Sup Helper', Helper=helper, Lister=lister))
check('plan: a changed file of the support app is a slim app', s1['mode'] == 'slim' and s1['seeds'] == [APP + '/a/Test.al'], s1)
why_full(sup, 'the selected test reaches a support object that lists the app', texts=with_support('Sup Lister', Helper=helper, Lister=lister))
why_full(selection(changed_files=[APP + '/a/Test.al']), 'the same with no change in the support app',
         texts=with_support('Sup Lister', Helper=helper, Lister=lister))
why_full(sup, 'a changed support file with a global effect', texts=with_support('Sup Helper', Lister=lister,
         Helper='tableextension 70003 "Sup Ext" extends Customer { fields { field(70003; X; Integer) { } } }'))
why_full(selection(changed_files=[SUPPORT + '/app.json']), 'app.json of the support app changed')
why_full(selection(changed_files=[SUPPORT + '/Gone.al'], apps={}), 'a support file that no selected test uses')
odd = dict(paths())
odd[APP + "/a/It's.al"] = codeunit(50040, 'Odd')
why_full(selection(changed_files=[APP + "/a/It's.al"]), 'a path with a quote is never put into a command', texts=odd)

# --- layouts: a layout belongs to the objects that name it
def report(id_, name, layout, body=''):
    return ('report %d "%s"\n{\n    rendering { layout(L) { Type = Word; LayoutFile = \'./a/%s\'; } }\n'
            '    trigger OnPreReport()\n    begin\n%s\n    end;\n}\n' % (id_, name, layout, body))


def with_layouts(**al):
    texts = dict(paths())
    texts.update({APP + '/a/%s.al' % k: v for k, v in al.items()})
    return texts


def layout(name, folder=APP):
    return selection(changed_files=['%s/a/%s' % (folder, name)])


for ext in ('docx', 'rdl', 'rdlc', 'xlsx'):
    lay = plan(layout('Y.' + ext), texts=with_layouts(Rep=report(50050, 'Rep', 'Y.' + ext)))
    check('plan: a changed .%s layout is a slim app that compiles the object naming it' % ext,
          lay['mode'] == 'slim' and APP + '/a/Rep.al' in lay['seeds'], lay)
why_full(layout('Y.docx'), 'a layout that no object names')
why_full(layout('Y.docx'), 'a layout named only in a comment', texts=with_layouts(Rep=codeunit(50050, 'Rep', '// Y.docx')))
why_full(layout('Y.docx'), 'a layout of an object that lists the app',
         texts=with_layouts(Rep=report(50050, 'Rep', 'Y.docx', 'if AllObj.FindFirst() then;')))
why_full(layout('Y.docx'), 'a layout of an object with a global effect',
         texts=with_layouts(Rep='reportextension 50050 "Rep Ext" extends "Detail Trial Balance"\n{\n    rendering { layout(L) { LayoutFile = \'./a/Y.docx\'; } }\n}\n'))
why_full(layout('Y.json'), 'a file that is no layout, also when an object names it', texts=with_layouts(Rep=report(50050, 'Rep', 'Y.json')))
sup_layout = plan(layout('Y.docx', SUPPORT), texts=with_support('Sup Helper', Helper=helper, **{'Rep': report(70004, 'Sup Rep', 'Y.docx')}))
check('plan: a changed layout of the support app is a slim app', sup_layout['mode'] == 'slim', sup_layout)
why_full(layout('Y.docx', SUPPORT), 'a support layout that no support object names', texts=with_support('Sup Helper', Helper=helper))

# --- apply
with tempfile.TemporaryDirectory() as d:
    for rp, text in paths().items():
        f = Path(d) / rp
        f.parent.mkdir(parents=True, exist_ok=True)
        f.write_text(text, encoding='utf-8')
    (Path(d) / APP / 'app.json').write_text('{}')
    (Path(d) / APP / 'res').mkdir()
    (Path(d) / APP / 'res' / 'x.json').write_text('{}')
    sa.apply(d, CONFIG, [APP + '/a/Test.al'])
    left = {str(f.relative_to(Path(d) / APP)) for f in (Path(d) / APP).rglob('*') if f.is_file()}
    check('apply: app.json and resources stay', {'app.json', 'res/x.json'} <= left, left)
    check('apply: kept files stay', {'a/Test.al', 'a/LibA.al', '_fixtures/Fix.al', 'g/Install.al'} <= left, left)
    check('apply: other files go', not ({'b/TestB.al', 'c/Unrelated.al'} & left), left)
    try:
        sa.apply(d, CONFIG, [APP + '/zzz.al'])
        check('apply: a seed that is not in the tree fails', False)
    except SystemExit:
        check('apply: a seed that is not in the tree fails', True)

# --- seeds
enc = sa.encode_seeds(['b.al', 'a.al'])
check('seeds: round trip, sorted', sa.decode_seeds(enc) == ['a.al', 'b.al'])
try:
    sa.decode_seeds(sa.encode_seeds(["x';rm -rf /;'.al"]))
    check('seeds: an unsafe path is refused', False)
except SystemExit:
    check('seeds: an unsafe path is refused', True)

# --- the two forms of the walk: per object (pull request) and per file (full master run)
two = {APP + '/h/Test.al': codeunit(50060, 'Two A', '"Two Helper".Run();'),
       APP + '/h/Helper.al': codeunit(50061, 'Two Helper') + codeunit(50062, 'Two Sibling', '"Two Far".Run();'),
       APP + '/h/Far.al': codeunit(50063, 'Two Far', 'AllObj.FindFirst();')}
t = sa.Tree(two)
start = t.files[APP + '/h/Test.al']
check('reached per object: the sibling of a named object does not run', sa.whole_app_reasons(t, sa.reached(t, start), CONFIG) == [])
r = sa.whole_app_reasons(t, sa.reached(t, start, whole_files=True), CONFIG)
check('reached per file: every object of a brought file counts, and what it names', len(r) == 1 and 'Two Far' in r[0], r)
r = sa.whole_app_reasons(t, sa.reached(t, t.files[APP + '/h/Helper.al'][:1], whole_files=True), CONFIG)
check('reached per file: every object of a start file counts', len(r) == 1 and 'Two Far' in r[0], r)

# --- the real tree and the real config
# --- whole-app listings (review r1, finding 2)
check('whole-app read: Record "Event Subscription"', sa.whole_app_reads('var R: Record "Event Subscription";', ['Event Subscription']) == ['Event Subscription'])
check('whole-app read: Database::Field and Record Field', sa.whole_app_reads('x := Database::Field; var F: Record Field;', ['Field']) == ['Field'])
check('whole-app read: a field(...) declaration is not a read', sa.whole_app_reads('fields { field(1; Id; Integer) { } }', ['Field']) == [])
check('whole-app read: a page, a report and an XMLport on the table', all(sa.whole_app_reads(t, ['Field']) == ['Field'] for t in
      ('SourceTable = Field;', 'dataitem(Row; Field) { }', 'tableelement(Row; "Field") { }')))
check('whole-app read: Record FieldX is another table', sa.whole_app_reads('var R: Record FieldX;', ['Field']) == [])
PIDS = sa.platform_ids(CONFIG)
check('whole-app read: a platform system table number that lists the app', bool(sa.whole_app_reads('RecRef.Open(2000000141);', [], PIDS)))
check('whole-app read: a platform table that cannot be read counts as listing', bool(sa.whole_app_reads('RecRef.Open(2000000043);', [], PIDS)))
check('whole-app read: a platform table that does not list the app is not one', sa.whole_app_reads('RecRef.Open(2000000071);', [], PIDS) == [])
check('whole-app read: an ordinary number is not one', sa.whole_app_reads('RecRef.Open(18); x := 12000000141;', [], PIDS) == [])
PCFG = CONFIG['platform_ids']
check('config: the platform ids are pinned, kept unpinned and unknown, no overlap', len(PIDS) == 28 + 7 + 17 and 2000000300 in PIDS and 2000000235 not in PIDS
      and len(PCFG['pinned']) + len(PCFG['kept_unpinned']) + len(PCFG['unknown']) == len(PIDS))
check('config: every table a corpus test cannot pin stays on the full app (73 169 178 181 208 231 234)',
      sorted(PCFG['kept_unpinned']) == [2000000000 + i for i in (73, 169, 178, 181, 208, 231, 234)] and all(i in PIDS for i in PCFG['kept_unpinned']))
texts = paths()
texts[APP + '/a/LibA.al'] = codeunit(50002, 'Lib A', '"Table A".Init(); EventSubscr.FindSet();').replace('{\n', '{\n    var EventSubscr: Record "Event Subscription";\n', 1)
p = plan(selection(changed_files=[APP + '/a/Test.al']), texts=texts)
check('full: a kept file reads a listing of the whole app (Record "Event Subscription")',
      p['mode'] == 'full' and any('Event Subscription' in r for r in p['reasons']), p)
texts = paths()
texts[APP + '/g/PlatformSub.al'] = texts[APP + '/g/PlatformSub.al'].replace('local procedure X() begin end;', 'local procedure X() var R: Record "Event Subscription"; begin end;')
p = plan(selection(changed_files=[APP + '/a/Test.al']), texts=texts)
check('slim: an always file nothing reached does not force the full app', p['mode'] == 'slim', p)

# --- a listing counts for the object that reads it, not for its file: the other objects of a compiled file do not run
LISTING = 'codeunit %d "%s"\n{\n    Subtype = Test;\n    trigger OnRun()\n    var\n        R: Record "Event Subscription";\n    begin\n        R.FindSet();\n    end;\n}\n'
MIXED = APP + '/m/Mixed.al'


def with_files(**kw):
    out = paths()
    for name, text in kw.items():
        out[{'mixed': MIXED, 'lib': APP + '/a/LibA.al', 'test': APP + '/a/Test.al'}[name]] = text
    return out


def reads(sel=None, **kw):
    return plan(sel or selection(changed_files=[APP + '/a/Test.al']), texts=with_files(**kw))


EXT = 'tableextension 50050 "Ext A2" extends "Table A"\n{\n    trigger OnAfterInsert()\n    %s\n    begin\n    end;\n}\n'
p = reads(mixed=EXT % '' + LISTING % (50051, 'Listing Test'))
check('slim: an object that is only in a compiled file does not count, and its file is compiled', p['mode'] == 'slim' and MIXED in p['keep'], p)
p = reads(mixed=EXT % 'var F: Record Field;' + codeunit(50051, 'Other'))
check('full: an extension of a table the test uses reads a listing', p['mode'] == 'full' and any('Ext A2' in r for r in p['reasons']), p)
p = reads(mixed=EXT % '' + LISTING % (50051, 'Listing Test'), lib=codeunit(50002, 'Lib A', 'Codeunit.Run(Codeunit::"Listing Test");'))
check('full: a test codeunit that a reached object names reads a listing', p['mode'] == 'full' and any('Listing Test' in r for r in p['reasons']), p)
p = reads(mixed=EXT % '' + LISTING % (50051, 'Listing Test'), lib=codeunit(50002, 'Lib A', 'Codeunit.Run(50051);'))
check('full: the same by its number', p['mode'] == 'full', p)
p = reads(mixed=codeunit(50050, 'Other') + 'codeunit 50051 "Sub A3"\n{\n    [EventSubscriber(ObjectType::Table, Database::"Table A", \'OnAfterInsertEvent\', \'\', false, false)]\n'
          '    local procedure X()\n    var\n        F: Record Field;\n    begin\n    end;\n}\n')
check('full: an automatic subscriber of a table the test uses reads a listing', p['mode'] == 'full' and any('Sub A3' in r for r in p['reasons']), p)
p = reads(mixed='codeunit 50051 "Sub A3"\n{\n    [EventSubscriber(ObjectType::Table, Database::Customer, \'OnAfterInsertEvent\', \'\', false, false)]\n    local procedure Y() begin end;\n'
          '    [EventSubscriber(ObjectType::Table, Database::"Table A", \'OnAfterInsertEvent\', \'\', false, false)]\n    local procedure X() var F: Record Field; begin end;\n}\n')
check('full: also when it subscribes to a table outside the app first', p['mode'] == 'full' and any('Sub A3' in r for r in p['reasons']), p)
p = reads(selection(changed_files=[APP + '/b/LibB.al']), test=TREE['a/Test.al'] + LISTING % (50051, 'Listing Test'))
check('slim: a selected codeunit counts, the other test codeunit of its file does not', p['mode'] == 'slim' and APP + '/a/Test.al' in p['keep'], p)
p = reads(test=TREE['a/Test.al'] + LISTING % (50051, 'Listing Test'))
check('full: every object of a changed file counts', p['mode'] == 'full', p)
p = reads(lib=codeunit(50002, 'Lib A', "Message('see http://x'); RecRef.Open(Database::Field);"))
check('full: a string with // does not hide the read after it', p['mode'] == 'full', p)
p = reads(lib=codeunit(50002, 'Lib A', '// RecRef.Open(Database::Field);\n/* F: Record Field */'))
check('slim: a comment is not a read', p['mode'] == 'slim', p)

# An object of a compiled file that runs without being named (Install, Upgrade, TestRunner, a subscriber to a publisher outside
# the app) stores what it read in that file's tables: it counts when the run reaches any object of the file.
for label, head, attrs in (('an install codeunit', '', 'Subtype = Install;'),
                           ('a platform subscriber', '    [EventSubscriber(ObjectType::Table, Database::Customer, \'OnAfterInsertEvent\', \'\', false, false)]\n'
                                                     '    local procedure X() begin end;\n', '')):
    runner = codeunit(50052, 'Silent Runner', '        AllObj.FindFirst();', attrs + '\n' + head)
    p = reads(mixed=runner + table(50053, 'Run Log'), lib=codeunit(50002, 'Lib A', '"Run Log".Init();'))
    check('full: %s beside a table the run reaches lists the app' % label, p['mode'] == 'full' and 'Silent Runner' in ' '.join(p['reasons']).title(), p)
    p = reads(mixed=runner + table(50053, 'Run Log'))
    check('slim: %s in a file the run does not reach' % label, p['mode'] == 'slim', p)

# --- changed files that the legs of the app do not read
CI = '''jobs:
  test:
    uses: ./.github/workflows/bc-leg.yml
    with:
      app_dirs: |
        tests/dep
      test_app_dirs: "tests/app"
      codeunit_range: "50000..59999"
  test-side:
    uses: ./.github/workflows/bc-leg.yml
    with:
      app_dirs: |
        tests/app
        tests/side-dep
      test_app_dirs: "tests/side"
      codeunit_range: "70000..79999"
'''
A, WITH_CI = APP + '/a/Test.al', dict(paths(), **{'.github/workflows/ci.yml': CI})
p = plan(selection(changed_files=[A, 'tests/side/T.al', 'tests/side-dep/D.al']), texts=WITH_CI)
check('slim: a changed file of an app that only the jobs of another test app build', p['mode'] == 'slim' and p['seeds'] == [A], p)
why_full(selection(changed_files=[A, 'tests/dep/D.al']), 'a changed file of an app that the job of this app builds', texts=WITH_CI)
why_full(selection(changed_files=[A, 'tests/unknown/D.al']), 'a changed file of an app that no job builds', texts=WITH_CI)
why_full(selection(changed_files=[A, 'tests/side/T.al']), 'no ci.yml to say which apps the legs build')
F = '.github/scripts/facts.py'
p = plan(selection(changed_files=[A, F], ignored_files=[F], check_only_files=[F]))
check('slim: a changed script that no leg reads (the selection ignores it)', p['mode'] == 'slim' and p['seeds'] == [A], p)
why_full(selection(changed_files=[A, '.github/scripts/slim-app.py'], ignored_files=[F]), 'a changed script that the selection does not ignore')

# --- extensions of objects outside the app (finding 3)
t = tree()
check('always: an extension of a Base Application object', APP + '/g/BaseExt.al' in t.always, sorted(t.always))
check('always: an extension of an object of this app is not always', APP + '/a/ExtA.al' not in t.always)
check('kept in every slim app: the extension of a Base Application object', 'g/BaseExt.al' in rel(kept(['b/TestB.al'])))

# --- the slim run must have run tests (finding 5); a re-run lists the earlier attempt's files too, oldest first
with tempfile.TemporaryDirectory() as d:
    def junit(name, *suites):
        """suites: (codeunit id, tests, failures, errors)."""
        f = Path(d) / name
        f.write_text('<testsuites>%s</testsuites>' % ''.join(
            '<testsuite name="Codeunit %d" tests="%d" failures="%d" errors="%d"/>' % x for x in suites), encoding='utf-8')
        return str(f)
    one, two = ['100..199'], ['100..199', '200|205..299']
    ok = lambda files, ranges: sa.check_results(files, ranges)[0]
    a = junit('a.xml', (100, 3, 0, 0))
    b = junit('b.xml', (200, 2, 0, 0))
    red_a = junit('red_a.xml', (100, 3, 1, 0))
    err_a = junit('err_a.xml', (100, 3, 0, 1))
    none = junit('none.xml', (100, 0, 0, 0))
    check('check: one attempt, one shard with tests', ok([a], one))
    check('check: one attempt, two shards', ok([a, b], two))
    check('check: one attempt, a shard with zero tests', not ok([none], one))
    check('check: one attempt, a shard without a file', not ok([a], two))
    check('check: no file at all', not ok([], one))
    check('check: one attempt, a failure', not ok([red_a], one))
    check('check: one attempt, an error', not ok([err_a], one))
    check('check: two attempts both green', ok([a, a], one))
    check('check: two attempts, attempt 1 red, attempt 2 green', ok([red_a, a], one))
    check('check: two attempts, attempt 1 green, attempt 2 red', not ok([a, red_a], one))
    check('check: attempt 2 without a result file, attempt 1 red stays red', not ok([red_a], one))
    check('check: attempt 2 without a result file, attempt 1 green stays', ok([a], one))
    check('check: two shards, only the red one ran again', ok([red_a, b, a], two))
    check('check: two shards, only the green one ran again, the red one stays', not ok([red_a, b, b], two))
    check('check: two shards, one never left a result, the other one twice', not ok([a, a], two))
    check('check: an old red result of another codeunit of the range stays', not ok([junit('r.xml', (150, 1, 1, 0)), a], one))
    check('check: ranges with commas, single ids and |', ok([a, b], ['100,101', '200|205..299']))
    check('check: no range given, any codeunit', ok([a], ['']))
    check('check: an unreadable file fails', not ok([str(Path(d) / 'missing.xml')], one))
    shards = json.dumps([{'n': '1 of 2', 'range': two[0]}, {'n': '2 of 2', 'range': two[1]}])
    check('check: command line, shards as JSON', sa.main(['check', '--shards', shards, a, b]) == 0
          and sa.main(['check', '--shards', shards, a]) == 1)
    check('check: command line, no shard list: the leg range', sa.main(['check', '--shards', 'null', '--range', '100', a]) == 0
          and sa.main(['check', '--shards', 'null', '--range', '101', a]) == 1)


# --- a slim run that is red with test failures and nothing else ends the leg red (bc-leg.yml); any other red runs the full app
with tempfile.TemporaryDirectory() as d:
    def junit(name, *suites):
        """suites: (codeunit id, [(test, '' | 'failure' | 'error')])."""
        f = Path(d) / name
        f.write_text('<testsuites>%s</testsuites>' % ''.join(
            '<testsuite name="Codeunit %d" tests="%d" failures="%d" errors="%d">%s</testsuite>' % (
                cid, len(cases), sum(k == 'failure' for _, k in cases), sum(k == 'error' for _, k in cases),
                ''.join('<testcase name="%s">%s</testcase>' % (n, '<%s message="m"/>' % k if k else '') for n, k in cases))
            for cid, cases in suites), encoding='utf-8')
        return str(f)
    texts = {'a.al': 'codeunit 100 "A"\n{\n    [Test]\n    procedure One()\n    begin\n    end;\n    [Test]\n    procedure Two()\n    begin\n    end;\n}\n'
                     'codeunit 200 "B"\n{\n    [Test]\n    procedure Three()\n    begin\n    end;\n}\n'}
    one, both = ['100'], ['100', '200']
    red = lambda files, ranges: sa.red_tests(files, ranges, texts, [])[0]
    a = junit('a.xml', (100, [('One', 'failure'), ('Two', '')]))
    b = junit('b.xml', (200, [('Three', '')]))
    b_red = junit('b_red.xml', (200, [('Three', 'failure')]))
    green = junit('g.xml', (100, [('One', ''), ('Two', '')]))
    check('red: the failed tests are named', red([a], one) == ['100 One'], red([a], one))
    check('red: every shard has results, the failures of all are named', red([a, b_red], both) == ['100 One', '200 Three'], red([a, b_red], both))
    check('red: a codeunit that did not run to its end is not a test failure',
          red([junit('e.xml', (100, [('One', 'failure'), ('Two', ''), ('(codeunit run)', 'error')]))], one) is None)
    check('red: a test without a result is not a test failure only', red([junit('m.xml', (100, [('One', 'failure')]))], one) is None)
    check('red: a codeunit of the range without a result', red([a], ['100|200']) is None)
    check('red: a shard without results', red([a], both) is None)
    check('red: no file', red([], one) is None)
    check('red: no failed test', red([green], one) is None)
    check('red: an unreadable file', red([str(Path(d) / 'missing.xml')], one) is None)
    check('red: the newest result of a codeunit counts', red([a, green], one) is None and red([green, a], one) == ['100 One'])
    check('red: no range given, every codeunit is expected', red([a], ['']) is None and red([a, b], ['']) == ['100 One'])
    check('red: ranges of the side apps', red([a, b], ['100, 200']) == ['100 One'])
    app = Path(d) / 'repo' / APP
    (app).mkdir(parents=True)
    (app / 'app.json').write_text('{}')
    (app / 'a.al').write_text(texts['a.al'])
    out = Path(d) / 'gh.txt'
    os.environ['GITHUB_OUTPUT'] = str(out)
    base = ['red', '--repo', str(Path(d) / 'repo'), '--apps', APP, '--shards', 'null', '--range', '100', '--github']
    check('red: command line, test failures: outputs for the leg', sa.main(base + [a]) == 0
          and out.read_text() == 'red=true\nfailed=100 One\n', out.read_text() if out.exists() else '')
    out.write_text('')
    check('red: command line, anything else: no output', sa.main(base + [green]) == 1 and out.read_text() == '')
    del os.environ['GITHUB_OUTPUT']

leg = (HERE.parent / 'workflows' / 'bc-leg.yml').read_text(encoding='utf-8')
job = lambda name: leg.split('\n  %s:\n' % name)[1].split('\n\n')[0]
check('leg: slim_check asks for red only after a failed slim job, on the first attempt, without per-shard seeds',
      '[ "$SLIM_RESULT" = "failure" ] && [ "$GITHUB_RUN_ATTEMPT" = "1" ] && [ "$PER_SHARD" != "true" ] || exit 0' in job('slim_check')
      and 'slim-app.py red ' in job('slim_check') and 'red: ${{ steps.check.outputs.red }}' in job('slim_check')
      and 'failed: ${{ steps.check.outputs.failed }}' in job('slim_check'))
for name in ('list_slim_results', 'shard'):
    cond = [x for x in job(name).splitlines() if x.startswith('    if: ')][0]
    check('leg: %s does not run when the slim run is red' % name, "needs.slim_check.outputs.red != 'true'" in cond, cond)
result = leg.split('      - name: Leg result\n')[1]
block = result.split('if [ "$SLIM_RED" = "true" ]; then\n')[1].split('\n          fi\n')[0]
check('leg: a red slim run fails the leg, names the tests and says how to get the full app',
      'exit 1' in block and 'exit 0' not in block and '$SLIM_FAILED' in block and 'Re-run failed jobs' in block
      and result.index('"$SLIM_RED"') < result.index('[ "$RESULT" = "success" ]'), block)
script = textwrap.dedent(result.split('        run: |\n')[1])
for name, env, want in (('a red slim run is never green, also with green shards', {'SLIM_RED': 'true', 'RESULT': 'success'}, 1),
                        ('a green slim run', {'SLIM_OK': 'true', 'RESULT': 'skipped'}, 0),
                        ('the full run decides otherwise', {'RESULT': 'success', 'SLIM_RESULT': 'success'}, 0)):
    base = {'PATH': os.environ['PATH'], 'GITHUB_STEP_SUMMARY': os.devnull, 'SLIM_OK': '', 'SLIM_RED': '', 'SLIM_FAILED': '',
            'SLIM_RESULT': '', 'SHARDS': 'null', 'BASE_DATABASE': '', 'BASE_RESULT': ''}
    run = subprocess.run(['bash', '-eo', 'pipefail', '-c', script], env={**base, **env}, capture_output=True, text=True)
    check('leg result: ' + name, run.returncode == want, (run.returncode, run.stdout, run.stderr))

# --- side apps (OnPrem, OnPrem DotNet, Test Libraries): the seeds are what the side app names
with tempfile.TemporaryDirectory() as d:
    root = Path(d)
    def put(rel_path, text):
        f = root / rel_path
        f.parent.mkdir(parents=True, exist_ok=True)
        f.write_text(text, encoding='utf-8')
    put(APP + '/x/Used.al', codeunit(50101, 'Used', 'Helper.Run();'))
    put(APP + '/x/Helper.al', codeunit(50102, 'Helper'))
    put(APP + '/x/Unused.al', codeunit(50103, 'Unused'))
    put(APP + '/_fixtures/Fix.al', codeunit(60001, 'Fix'))
    put('tests/side/T.al', codeunit(70001, 'Side Test', 'Used.Run();'))
    put('tests/side-meta/T.al', codeunit(70002, 'Side Meta', 'Used.Run(); AllObj.FindSet();').replace('{\n', '{\n    var AllObj: Record AllObj;\n', 1))
    put('tests/side-listing/T.al', codeunit(70003, 'Side Listing', 'RecRef.Open(2000000141); Used.Run();'))
    put('tests/side-other/T.al', codeunit(70005, 'Side Other', 'RecRef.Open(2000000071); Used.Run();'))
    put('tests/side-none/T.al', codeunit(70004, 'Side None', 'Message(\'x\');'))
    sp = sa.side_plan(str(root), CONFIG, 'tests/side')
    check('side: slim, the seed is the file of the named object', sp['mode'] == 'slim' and sp['seeds'] == [APP + '/x/Used.al'], sp)
    check('side: the closure follows what the seed names, and keeps the fixtures', sp['keep'] == [APP + '/_fixtures/Fix.al', APP + '/x/Helper.al', APP + '/x/Used.al'], sp.get('keep'))
    check('side: an unused object is left out', APP + '/x/Unused.al' not in sp['keep'])
    put(APP + '/x/Helper.al', codeunit(50102, 'Helper') + LISTING % (50104, 'Listing Test'))
    so = sa.side_plan(str(root), CONFIG, 'tests/side')
    check('side: slim when an object that nothing reached, in a compiled file, reads a listing', so['mode'] == 'slim' and APP + '/x/Helper.al' in so['keep'], so)
    (root / 'c.json').write_text(json.dumps(CONFIG))
    for event, want in (('pull_request', True), ('schedule', False), ('workflow_dispatch', False)):
        sa.main(['side', '--repo', str(root), '--config', str(root / 'c.json'), '--apps', 'tests/side', '--event', event, '--json', str(root / 'ev.json')])
        got = json.loads((root / 'ev.json').read_text())
        check('side: %s asks %s' % (event, 'per object' if want else 'per file, as a full master run does'), bool(got['tests/side']) == want, got)
    put(APP + '/x/Helper.al', codeunit(50102, 'Helper', '"Listing Test".Run();') + LISTING % (50104, 'Listing Test'))
    so = sa.side_plan(str(root), CONFIG, 'tests/side')
    check('side: full when a reached object reads a listing', so['mode'] == 'full', so)
    put(APP + '/x/Helper.al', codeunit(50102, 'Helper'))
    sm = sa.side_plan(str(root), CONFIG, 'tests/side-meta')
    check('side: full when a side file names the metadata of the whole app', sm['mode'] == 'full' and any('allobj' in r.lower() for r in sm['reasons']), sm)
    put(APP + '/x/Number.al', codeunit(50177, 'Number Twin'))
    put('tests/side-number/T.al', codeunit(70006, 'Side Number', "Expect('50177');"))
    sx = sa.side_plan(str(root), CONFIG, 'tests/side-number')
    check('side: a number seeds the object with that id', sx['mode'] == 'slim' and sx['seeds'] == [APP + '/x/Number.al'], sx)
    sx = sa.side_plan(str(root), dict(CONFIG, reviewed_numbers={'tests/side-number/T.al': {'numbers': ['50177'], 'why': 'w'}}), 'tests/side-number')
    check('side: a reviewed number seeds nothing', sx['mode'] == 'slim' and sx['seeds'] == [], sx)
    sl = sa.side_plan(str(root), CONFIG, 'tests/side-listing')
    check('side: full when a side file opens a platform system table', sl['mode'] == 'full' and any('platform system table' in r for r in sl['reasons']), sl)
    so = sa.side_plan(str(root), CONFIG, 'tests/side-other')
    check('side: slim when a side file opens a platform table that does not list the app', so['mode'] == 'slim', so)
    sn = sa.side_plan(str(root), CONFIG, 'tests/side-none')
    check('side: a side app that names nothing gets the always files only', sn['mode'] == 'slim' and sn['seeds'] == []
          and sn['keep'] == [APP + '/_fixtures/Fix.al'], sn)
    out = root / 'out.json'
    check('side: command line writes one entry per app', sa.main(['side', '--repo', str(root), '--config', str(root / 'c.json'), '--apps', 'tests/side,tests/side-meta', '--json', str(out)]) == 0 if (root / 'c.json').write_text(json.dumps(CONFIG)) is not None else False)
    got = json.loads(out.read_text())
    check('side: command line: slim seeds decode, the full app is ""', sa.decode_seeds(got['tests/side']) == [APP + '/x/Used.al'] and got['tests/side-meta'] == '', got)

src = ('codeunit 50001 "A"\n{\n    [Test]\n    procedure One()\n    begin\n    end;\n#if BC29PLUS\n    [Test]\n'
       '    [HandlerFunctions(\'H\')]\n    procedure Two()\n    begin\n    end;\n#else\n    [Test]\n    procedure Old()\n    begin\n    end;\n#endif\n'
       '    // [Test]\n}\ncodeunit 50009 "B"\n{\n    [Test]\n    procedure "Out Of Range"()\n    begin\n    end;\n}\n')
check('tests: #if, comments and attributes between', sa.app_tests({'a.al': src}, ['BC29PLUS']) == {(50001, 'One'), (50001, 'Two'), (50009, 'Out Of Range')})
with tempfile.TemporaryDirectory() as d:
    junit = os.path.join(d, 'j.xml')
    pathlib.Path(junit).write_text('<testsuites><testsuite name="Codeunit 50001 A"><testcase name="One"/></testsuite></testsuites>')
    got = sa.missing_tests({'a.al': src}, [], '50000..50005', junit)
    check('tests: a test without a result is named', got == (2, [(50001, 'Old')]), got)
    pathlib.Path(junit).write_text('<testsuites><testsuite name="Codeunit 50001 A"><testcase name="One"/><testcase name="Old"/></testsuite></testsuites>')
    got = sa.missing_tests({'a.al': src}, [], '50001', junit)
    check('tests: every test has a result', got == (2, []), got)
    got = sa.missing_tests({'a.al': src}, [], '61400,99447 | 50001, 50009', junit)
    check('tests: ranges separated by commas, as select-tests.py gives them for the side apps',
          got == (3, [(50009, 'Out Of Range')]), got)

entry = {'reviewed_reads': {'x.al': {'sha256': sa.text_hash('abc'), 'why': 'w'}}}
check('reviewed read: the reviewed text passes', sa.reads_same_rows('x.al', 'abc', entry))
check('reviewed read: an edited file takes the full app again', not sa.reads_same_rows('x.al', 'abcd', entry))

ROOT = HERE.parent.parent
cfg = sa.load_config(str(ROOT / '.github' / 'slim-app.json'))
app_dir = ROOT / cfg['app']
check('config: the app has an app.json', (app_dir / 'app.json').is_file())
for prefix in cfg['always_prefixes']:
    check('config: always prefix %s exists' % prefix, any(True for _ in (ROOT / prefix).glob('*.al')) or (ROOT / prefix).is_dir())
if app_dir.is_dir():
    for path, entry in cfg.get('reviewed_reads', {}).items():
        text = (ROOT / path).read_text(encoding='utf-8-sig')
        check('config: %s is unchanged since its reads were reviewed (check it again, then update sha256)' % path,
              sa.reads_same_rows(path, text, cfg))
    for path, entry in cfg.get('reviewed_numbers', {}).items():
        text = (ROOT / path).read_text(encoding='utf-8-sig')
        check('config: %s still holds its reviewed numbers' % path, entry['why'] and all(n in text for n in entry['numbers']), entry)
    real = sa.Tree(sa.read_app(str(ROOT), cfg['app']))
    for side in ('tests/al-language-onprem', 'tests/al-language-onprem-dotnet', 'tests/al-language-testlibraries'):
        for whole_files in (False, True):  # a pull request, a full run
            got = sa.side_plan(str(ROOT), cfg, side, real, whole_files)
            check('real tree: %s publishes a slim al-language (%s)' % (side, 'full run' if whole_files else 'pull request'),
                  got['mode'] == 'slim', got['reasons'][:3])
    check('real tree: every file is read', len(real.files) > 1000, len(real.files))
    check('real tree: global-effect files are found', 50 < len(real.always) < 600, len(real.always))
    reasons = set(r.split(':')[0].split(' (')[0] for r in real.always.values())
    check('real tree: install, permission and platform-subscriber reasons occur',
          any('Install' in r for r in real.always.values()) and any('permissionset' in r for r in real.always.values())
          and any('outside this app' in r for r in real.always.values()), reasons)
    always = sa.always_paths(real, cfg)
    seed = sorted(p for p in real.files if p not in always and p not in real.always)[:1]
    k = sa.closure(real, set(seed), always)
    check('real tree: a seed keeps every shared fixture', all(p in k for p in always), len(k))
    check('real tree: one seed keeps far less than the app', len(k) < 0.6 * len(real.files), (len(k), len(real.files)))

print('\n%d failed' % len(FAILED) if FAILED else '\nall passed')
raise SystemExit(1 if FAILED else 0)
