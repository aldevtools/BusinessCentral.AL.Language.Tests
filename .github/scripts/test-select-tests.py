#!/usr/bin/env python3
"""Self-test for select-tests.py: builds small git repos and checks which test codeunits it selects and when it falls
back to a full run. Also checks that the real ci.yml wires every test job to the selection."""
import contextlib
import importlib.util
import io
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location('select_tests', HERE / 'select-tests.py')
st = importlib.util.module_from_spec(spec)
spec.loader.exec_module(st)

CI = """name: t
on: [pull_request]
jobs:
  prepare:
    runs-on: ubuntu-latest
  test:
    name: BC ${{ matrix.bc_version }}
    uses: x/y/.github/workflows/bc-test-from-source.yml@master
    with:
      app_dirs:             "tests/fixture"
      test_app_dirs:        "tests/main"
      codeunit_range:       ${{ fromJson(needs.prepare.outputs.subset)['tests/main'] || '50000..50099|50200..50299' }}
  test-onprem:
    name: BC OnPrem ${{ matrix.bc_version }}
    uses: x/y/.github/workflows/bc-test-from-source.yml@master
    with:
      app_dirs: |
        tests/fixture
        tests/main
      test_app_dirs:        "tests/onprem"
      codeunit_range:       ${{ fromJson(needs.prepare.outputs.subset)['tests/onprem'] || '60000..60099' }}
"""

def fake_app(names):
    """A symbol package: the 40-byte NAVX header, then a zip with SymbolReference.json."""
    import io
    import zipfile
    buf = io.BytesIO()
    with zipfile.ZipFile(buf, 'w') as z:
        z.writestr('SymbolReference.json', json.dumps({'Namespaces': [{'Tables': [{'Id': 18, 'Name': n} for n in names]}]}))
    return b'NAVX' + b' ' * 36 + buf.getvalue()


BASE_FILES = {
    '.github/workflows/ci.yml': CI,
    'README.md': '# corpus\n',
    'tests/fixture/app.json': '{}',
    'tests/fixture/Fix.al': 'codeunit 70000 "Fix Helper"\n{\n}\n',
    'tests/main/app.json': json.dumps({'resourceFolders': ['res']}),
    'tests/main/.alpackages/Base Application.app': fake_app(['Some Microsoft Table']),
    'tests/main/res/a.txt': 'hello',
    'tests/main/Assert.al': 'codeunit 50000 Assert\n{\n    procedure IsTrue(b: Boolean) begin end;\n}\n',
    'tests/main/Probe.Table.al': 'table 50001 "Probe Rec"\n{\n    fields { field(1; "No."; Integer) { } }\n}\n',
    'tests/main/Helper.al': ('codeunit 50002 "Probe Helper"\n{\n    procedure Make()\n    var R: Record "Probe Rec";\n'
                             '    begin R.Insert(); end;\n}\n'),
    'tests/main/T1.al': ('codeunit 50010 "Uses Table"\n{\n    Subtype = Test;\n    [Test]\n    procedure A()\n'
                         '    var R: Record "Probe Rec";\n    begin end;\n}\n'),
    'tests/main/T2.al': ('codeunit 50011 "Uses Helper"\n{\n    Subtype = Test;\n    [Test]\n    procedure A()\n'
                         '    var H: Codeunit "Probe Helper";\n    begin H.Make(); end;\n}\n'),
    'tests/main/T3.al': ('// mentions [EventSubscriber( only in a comment; "Probe Rec" too\n'
                         'codeunit 50012 Unrelated\n{\n    Subtype = Test;\n    [Test]\n    procedure A()\n    begin\n'
                         "        Message('{ not a brace }');\n    end;\n    [Test]\n    procedure B() begin end;\n}\n"),
    'tests/main/NoTests.al': 'codeunit 50013 "Fixture Only"\n{\n    Subtype = Test;\n    var R: Record "Probe Rec";\n}\n',
    'tests/main/OutOfRange.al': ('codeunit 50150 "Out Of Range"\n{\n    Subtype = Test;\n    [Test]\n    procedure A()\n'
                                 '    var R: Record "Probe Rec";\n    begin end;\n}\n'),
    'tests/main/Cust.al': ('codeunit 50014 "Uses Customer"\n{\n    Subtype = Test;\n    [Test]\n    procedure A()\n'
                           '    var C: Record Customer;\n    begin end;\n}\n'),
    'tests/main/CustExt.al': ('namespace Corpus.Ext;\nusing Microsoft.Sales.Customer;\n'
                              'tableextension 50003 "Cust Ext" extends Microsoft.Sales.Customer.Customer\n{\n}\n'),
    'tests/main/Rep.al': ("report 50004 \"Probe Report\"\n{\n    RDLCLayout = 'Layout.rdlc';\n}\n"
                          'codeunit 50015 "Runs Report"\n{\n    Subtype = Test;\n    [Test]\n    procedure A()\n'
                          '    begin Report.Run(Report::"Probe Report"); end;\n}\n'),
    'tests/main/Layout.rdlc': '<Report/>',
    'tests/main/Orphan.al': 'codeunit 50005 "Nobody Calls Me"\n{\n}\n',
    'tests/onprem/app.json': '{}',
    'tests/onprem/O1.al': ('codeunit 60010 "OnPrem Uses Table"\n{\n    Subtype = Test;\n    [Test]\n    procedure A()\n'
                           '    var R: Record "Probe Rec";\n    begin end;\n}\n'),
    'tests/onprem/O2.al': 'codeunit 60011 "OnPrem Other"\n{\n    Subtype = Test;\n    [Test]\n    procedure A() begin end;\n}\n',
}


def git(repo, *a):
    return subprocess.run(['git', '-C', repo, '-c', 'user.name=t', '-c', 'user.email=t@t', '-c', 'commit.gpgsign=false']
                          + list(a), check=True, capture_output=True, text=True).stdout.strip()


def make(changes, base_files=None):
    """A repo with BASE_FILES committed, then `changes` ({path: text or None to delete}) committed on top."""
    repo = tempfile.mkdtemp(prefix='repo-', dir=ROOT)
    git(repo, 'init', '-q', '-b', 'main')
    for p, t in (base_files or BASE_FILES).items():
        f = Path(repo, p)
        f.parent.mkdir(parents=True, exist_ok=True)
        f.write_bytes(t) if isinstance(t, bytes) else f.write_text(t)
    git(repo, 'add', '-A')
    git(repo, 'commit', '-q', '-m', 'base')
    base = git(repo, 'rev-parse', 'HEAD')
    for p, t in changes.items():
        f = Path(repo, p)
        if t is None:
            f.unlink()
        else:
            f.parent.mkdir(parents=True, exist_ok=True)
            f.write_bytes(t) if isinstance(t, bytes) else f.write_text(t)
    git(repo, 'add', '-A')
    git(repo, 'commit', '-q', '--allow-empty', '-m', 'change')
    return st.select(st.Git(repo), base, 'HEAD')


def ids(result, app):
    return [c['id'] for c in result['apps'][app]['codeunits'] if not c.get('sentinel')]


def sentinels(result, app):
    return [c['id'] for c in result['apps'][app]['codeunits'] if c.get('sentinel')]


def subscriber(cid, publisher, event='OnAfterInsertEvent', props='', body='', name=None):
    return ('codeunit %d "%s"\n{\n%s    [EventSubscriber(ObjectType::%s, \'%s\', \'\', false, false)]\n'
            '    local procedure X() begin %s end;\n}\n') % (cid, name or 'Subs %d' % cid, props, publisher, event, body)


def binder(cid, sub_name):
    return ('codeunit %d "Binds %d"\n{\n    Subtype = Test;\n    [Test]\n    procedure A()\n    var S: Codeunit "%s";\n'
            '    begin BindSubscription(S); end;\n}\n') % (cid, cid, sub_name)


def subscribers():
    """[EventSubscriber]: a subscriber runs in the tests that can raise its publisher's event, unless that is any test."""
    own = 'Table, Database::"Probe Rec"'
    r = make({'tests/main/Subs.al': subscriber(50020, own)})
    check('subscriber to a table of the test apps: the tests that use the table', r['mode'] == 'subset'
          and ids(r, 'tests/main') == [50010, 50011] and ids(r, 'tests/onprem') == [60010], r.get('reasons') or r['apps'])
    r = make({'tests/main/Subs.al': subscriber(50020, 'Codeunit, Codeunit::"Probe Helper"', 'OnMake')})
    check('subscriber to a codeunit of the test apps: the tests that use the codeunit', r['mode'] == 'subset'
          and ids(r, 'tests/main') == [50011], r.get('reasons') or r['apps'])
    r = make({'tests/main/Subs.al': subscriber(50020, 'Table, 50001')})
    check('publisher named by id', r['mode'] == 'subset' and ids(r, 'tests/main') == [50010, 50011], r.get('reasons') or r['apps'])

    manual = dict(BASE_FILES)
    manual['tests/main/Man.al'] = subscriber(50024, 'Codeunit, Codeunit::"Caption Class"', 'OnResolveCaptionClass',
                                             '    EventSubscriberInstance = Manual;\n', name='Man Sub')
    manual['tests/main/Binder.al'] = binder(50025, 'Man Sub')
    r = make({'tests/main/Man.al': manual['tests/main/Man.al'].replace('begin  end', 'begin Message(\'x\'); end')}, manual)
    check('manual subscriber, even to a platform publisher: the tests that bind it', r['mode'] == 'subset'
          and ids(r, 'tests/main') == [50025], r.get('reasons') or r['apps'])
    single = manual['tests/main/Man.al'].replace('Manual;\n', 'Manual;\n    SingleInstance = true;\n')
    r = make({'tests/main/Man.al': single}, manual)
    check('manual SingleInstance subscriber stays bound into later codeunits: like an automatic one (full run here)',
          r['mode'] == 'full' and any('not an object of the test apps' in x for x in r['reasons']), r['reasons'])

    fulls = {
        'subscriber to a Base Application table': (subscriber(50020, 'Table, Database::Customer'), 'not an object of the test apps'),
        'subscriber to Global Triggers': (subscriber(50020, 'Codeunit, Codeunit::"Global Triggers"', 'GetGlobalTableTriggerMask'),
                                          'install, upgrade or every session'),
        'subscriber to an install event': (subscriber(50020, 'Codeunit, Codeunit::"Probe Helper"', 'OnInstallAppPerCompany'),
                                           'install, upgrade or every session'),
        'subscriber whose publisher cannot be read': (subscriber(50020, 'Table, Some.Expression()'), 'cannot read'),
        'subscriber to an object that does not exist': (subscriber(50020, 'Table, Database::"No Such Table"'),
                                                        'not an object of the test apps'),
    }
    for name, (text, needle) in fulls.items():
        r = make({'tests/main/Subs.al': text})
        check('full run: %s' % name, r['mode'] == 'full' and any(needle in x for x in r['reasons']), r['reasons'])

    saved = st.MAX_PUBLISHER_USERS
    st.MAX_PUBLISHER_USERS = 1
    try:
        r = make({'tests/main/Subs.al': subscriber(50020, own)})
    finally:
        st.MAX_PUBLISHER_USERS = saved
    check('full run: subscriber to a publisher used by more than MAX_PUBLISHER_USERS test codeunits', r['mode'] == 'full'
          and any('test codeunits use (more than 1)' in x for x in r['reasons']), r['reasons'])

    # A file with a namespace: the plain name may mean an object of another namespace, so the Microsoft symbols decide.
    scoped = 'namespace Corpus.Subs;\n' + subscriber(50020, own)
    named = dict(BASE_FILES)
    named['tests/main/.alpackages/Base Application.app'] = fake_app(['Probe Rec'])
    r = make({'tests/main/Subs.al': scoped}, named)
    check('full run: a Microsoft object has the publisher\'s name too', r['mode'] == 'full'
          and any('a Microsoft object has that name too' in x for x in r['reasons']), r['reasons'])
    nopkg = {p: t for p, t in BASE_FILES.items() if '/.alpackages/' not in p}
    r = make({'tests/main/Subs.al': scoped}, nopkg)
    check('full run: no symbol packages in the tree', r['mode'] == 'full'
          and any('no Microsoft symbol packages in the tree' in x for x in r['reasons']), r['reasons'])
    named['tests/main/.alpackages/Base Application.app'] = 'not a package'
    r = make({'tests/main/Subs.al': scoped}, named)
    check('full run: symbol packages that cannot be read', r['mode'] == 'full'
          and any('could not be read' in x for x in r['reasons']), r['reasons'])

    # an existing subscriber that may run any time: whatever it uses counts as used by every test
    global_sub = dict(BASE_FILES)
    global_sub['tests/main/GSub.al'] = subscriber(50026, 'Table, Database::Customer', body='Helper.Make();',
                                                  name='Cust Sub').replace('local procedure X()', 'local procedure X()\n    var Helper: Codeunit "Probe Helper";')
    r = make({'tests/main/Helper.al': BASE_FILES['tests/main/Helper.al'].replace('R.Insert();', 'R.Insert(true);')}, global_sub)
    check('full run: a changed object that an existing subscriber to a Base Application table uses', r['mode'] == 'full'
          and any('it can run codeunit 50026' in x for x in r['reasons']), r['reasons'])
    r = make(touch('tests/main/Helper.al'), global_sub)
    check('... but not when only a comment changed', r['mode'] == 'subset' and ids(r, 'tests/main') == [50011],
          r.get('reasons') or r['apps'])

    # an event chain: test -> table -> subscriber -> changed codeunit
    chain = dict(BASE_FILES)
    chain['tests/main/Chain.al'] = subscriber(50027, own, body='Helper2.Go();', name='Chain Sub').replace(
        'local procedure X()', 'local procedure X()\n    var Helper2: Codeunit "Chain Helper";')
    chain['tests/main/ChainHelper.al'] = 'codeunit 50028 "Chain Helper"\n{\n    procedure Go() begin end;\n}\n'
    r = make({'tests/main/ChainHelper.al': chain['tests/main/ChainHelper.al'].replace('begin end', 'begin Message(\'x\'); end')},
             chain)
    check('changed codeunit that only a subscriber calls: the tests that raise the subscriber\'s event', r['mode'] == 'subset'
          and ids(r, 'tests/main') == [50010, 50011] and ids(r, 'tests/onprem') == [60010], r.get('reasons') or r['apps'])

    # only the objects that changed count, not every object of a changed file
    mixed = dict(BASE_FILES)
    mixed['tests/main/Mixed.al'] = (subscriber(50029, 'Table, Database::Customer', name='Mixed Sub')
                                    + 'table 50030 "Mixed Row"\n{\n    fields { field(1; "No."; Integer) { } }\n}\n'
                                    + 'codeunit 50031 "Uses Mixed"\n{\n    Subtype = Test;\n    [Test]\n    procedure A()\n'
                                      '    var R: Record "Mixed Row";\n    begin end;\n}\n')
    grown = mixed['tests/main/Mixed.al'].replace('field(1; "No."; Integer) { }', 'field(1; "No."; Integer) { } field(2; Two; Integer) { }')
    r = make({'tests/main/Mixed.al': grown}, mixed)
    check('unchanged subscriber in a changed file: no full run', r['mode'] == 'subset' and ids(r, 'tests/main') == [50031],
          r.get('reasons') or r['apps'])
    r = make({'tests/main/Mixed.al': mixed['tests/main/Mixed.al'] + '// a comment\n'}, mixed)
    check('comment added to a file with a subscriber: no full run', r['mode'] == 'subset' and ids(r, 'tests/main') == [50031],
             r.get('reasons') or r['apps'])
    r = make({'tests/main/Mixed.al': 'using Some.Namespace;\n' + grown}, mixed)
    check('full run: using added to a file with a subscriber (every object of the file counts as changed)',
          r['mode'] == 'full' and any('codeunit 50029' in x for x in r['reasons']), r['reasons'])
    r = make({'tests/main/Mixed.al': grown.replace('Database::Customer', 'Database::"Mixed Row"')}, mixed)
    check('full run: subscriber moved off a Base Application table (it ran in any test before)', r['mode'] == 'full'
          and any('before this change' in x for x in r['reasons']), r['reasons'])
    r = make({'tests/main/Mixed.al': None, 'tests/main/T1.al': BASE_FILES['tests/main/T1.al'] + '\n'}, mixed)
    check('full run: subscriber to a Base Application table removed', r['mode'] == 'full'
          and any('before this change' in x for x in r['reasons']), r['reasons'])
    gone = dict(BASE_FILES)
    gone['tests/main/Subs.al'] = subscriber(50020, own)
    r = make({'tests/main/Subs.al': None}, gone)
    check('subscriber to a table of the test apps removed: the tests that use the table', r['mode'] == 'subset'
          and ids(r, 'tests/main') == [50010, 50011], r.get('reasons') or r['apps'])

    # an object's own id is not a reference: table 50036 and codeunit 50036 are different objects
    same_id = dict(BASE_FILES)
    same_id['tests/main/CollRow.al'] = 'table 50036 "Coll Row"\n{\n    fields { field(1; "No."; Integer) { } }\n}\n'
    same_id['tests/main/CollHelper.al'] = 'codeunit 50036 "Coll Helper"\n{\n    procedure A() begin end;\n}\n'
    same_id['tests/main/UsesRow.al'] = ('codeunit 50037 "Uses Coll Row"\n{\n    Subtype = Test;\n    [Test]\n    procedure A()\n'
                                        '    var R: Record "Coll Row";\n    begin end;\n}\n')
    same_id['tests/main/UsesHelper.al'] = ('codeunit 50038 "Uses Coll Helper"\n{\n    Subtype = Test;\n    [Test]\n'
                                           '    procedure A()\n    var H: Codeunit "Coll Helper";\n    begin H.A(); end;\n}\n')
    r = make({'tests/main/CollHelper.al': same_id['tests/main/CollHelper.al'].replace('begin end', "begin Message('x'); end")},
             same_id)
    check("an object's own id in its header is not a reference to another kind's object with that id",
          r['mode'] == 'subset' and ids(r, 'tests/main') == [50038], r.get('reasons') or r['apps'])


def given_cases():
    """--codeunits / select_codeunits: a selection given as input (the corpus CI batcher's union of the selections of
    the branches it merged) is used as it is; no diff is read."""
    repo = tempfile.mkdtemp(prefix='repo-', dir=ROOT)
    git(repo, 'init', '-q', '-b', 'main')
    for p, t in BASE_FILES.items():
        f = Path(repo, p)
        f.parent.mkdir(parents=True, exist_ok=True)
        f.write_bytes(t) if isinstance(t, bytes) else f.write_text(t)
    git(repo, 'add', '-A')
    git(repo, 'commit', '-q', '-m', 'base')
    g = st.Git(repo)

    r = st.given(g, 'HEAD', '{"tests/main":"50010,50011..50012"}')
    check('given: ids and ranges are used as they are; no diff is read', r['mode'] == 'subset' and r.get('given')
          and ids(r, 'tests/main') == [50010, 50011, 50012] and r['changed_files'] == [], r)
    check('given: an app the input leaves out runs only its sentinel', r['apps']['tests/onprem'].get('sentinel')
          and ids(r, 'tests/onprem') == [] and sentinels(r, 'tests/onprem') == [60011], r['apps'].get('tests/onprem'))
    check('given: the sentinel is added when the input lacks it', sentinels(r, 'tests/main') == [50014], r['apps']['tests/main'])
    check('given: subset output lists every id (a range is expanded)',
          st.subset_output(r) == {'tests/main': '50010,50011,50012,50014', 'tests/onprem': '60011'}, st.subset_output(r))

    r = st.given(g, 'HEAD', '{"tests/main":"50010..50015|50150|50999", "tests/onprem":"60010"}')
    check('given: a range keeps only runnable test codeunits of the job range (no [Test] fixture, nothing out of range)',
          r['mode'] == 'subset' and ids(r, 'tests/main') == [50010, 50011, 50012, 50014, 50015]
          and ids(r, 'tests/onprem') == [60010] and sentinels(r, 'tests/onprem') == [60011], r)
    check('given: listed ids that are no runnable test codeunit are reported', r['apps']['tests/main'].get('dropped') == [50150, 50999],
          r['apps']['tests/main'])
    check('given: the summary says the selection was given', 'select_codeunits' in st.summary(r), st.summary(r))

    for name, text, needle in (
            ('not JSON', '50010,50011', 'not valid'),
            ('not an object', '["tests/main"]', 'not valid'),
            ('empty object', '{}', 'not valid'),
            ('bad id', '{"tests/main":"50010,abc"}', 'not valid'),
            ('reversed range', '{"tests/main":"50012..50010"}', 'not valid'),
            ('unknown app', '{"tests/main":"50010","tests/nope":"1"}', 'tests/nope')):
        r = st.given(g, 'HEAD', text)
        check('given: full run when the input is %s' % name, r['mode'] == 'full' and any(needle in x for x in r['reasons']),
              r['reasons'])

    out, summ = Path(ROOT, 'given-out.txt'), Path(ROOT, 'given-summary.md')
    old = dict(os.environ)
    os.environ.update(GITHUB_OUTPUT=str(out), GITHUB_STEP_SUMMARY=str(summ))
    try:
        with contextlib.redirect_stdout(io.StringIO()):
            st.main(['--repo', repo, '--codeunits', '{"tests/main":"50011"}', '--github'])
    finally:
        os.environ.clear()
        os.environ.update(old)
    check('given: --codeunits --github writes the job output subset',
          out.read_text().strip() == 'subset=' + json.dumps({'tests/main': '50011,50014', 'tests/onprem': '60011'},
                                                            separators=(',', ':')), out.read_text())

    # the real ci.yml hands the dispatch input to the script unchanged, through the environment (not inlined in the shell)
    real = (HERE.parent / 'workflows' / 'ci.yml').read_text()
    check('real ci.yml: workflow_dispatch input select_codeunits', '      select_codeunits:\n' in real, 'input missing')
    check('real ci.yml: the prepare job passes select_codeunits to --codeunits',
          'SELECT_CODEUNITS: ${{ github.event.inputs.select_codeunits }}' in real and '--codeunits "$SELECT_CODEUNITS"' in real,
          'prepare job does not use the input')


def fixture_cases():
    """Shared fixtures (CONTRIBUTING.md, standing rule 3): every in-place edit of a file under tests/<app>/_fixtures/ (a
    change, a deletion, a move out) is a full run of kind fixture-edit; a new fixture file is selected as usual."""
    fx = dict(BASE_FILES)
    fx['tests/main/_fixtures/FxTab.al'] = ('table 50006 "Fx Tab"\n{\n    fields\n    {\n        field(1; "No."; Integer) { }\n'
                                           '    }\n}\n')
    fx['tests/main/FxUser.al'] = ('codeunit 50030 "Uses Fx"\n{\n    Subtype = Test;\n    [Test]\n    procedure A()\n'
                                  '    var R: Record "Fx Tab";\n    begin end;\n}\n')
    fx['tests/main/_fixtures/README.md'] = '# Fixtures\n'
    tab = fx['tests/main/_fixtures/FxTab.al']
    field = tab.replace('(1; "No."; Integer) { }\n', '(1; "No."; Integer) { }\n        field(2; Note; Text[20]) { }\n')
    for name, changes in (('a field added', {'tests/main/_fixtures/FxTab.al': field}),
                          ('a field type changed', {'tests/main/_fixtures/FxTab.al': tab.replace('Integer', 'Code[20]')}),
                          ('only a comment added', {'tests/main/_fixtures/FxTab.al': tab + '// note\n'}),
                          ('the file deleted', {'tests/main/_fixtures/FxTab.al': None}),
                          ('the file moved out of _fixtures', {'tests/main/_fixtures/FxTab.al': None,
                                                               'tests/main/FxTab.al': tab})):
        r = make(changes, fx)
        check('fixture edit, %s: full run of kind fixture-edit' % name, r['mode'] == 'full'
              and 'fixture-edit' in r['reason_kinds'], [r['reason_kinds'], r['reasons']])
    r = make({'tests/main/_fixtures/FxNew.al': 'table 50007 "Fx New"\n{\n}\n',
              'tests/main/FxNewUser.al': ('codeunit 50031 "Uses Fx New"\n{\n    Subtype = Test;\n    [Test]\n'
                                          '    procedure A()\n    var R: Record "Fx New";\n    begin end;\n}\n')}, fx)
    check('a new fixture file is no in-place edit: selected as usual', r['mode'] == 'subset'
          and ids(r, 'tests/main') == [50031], r.get('reasons') or r['apps'])
    r = make({'tests/main/FxUser.al': fx['tests/main/FxUser.al'] + '\n', 'tests/main/_fixtures/README.md': '# Fixtures.\n'}, fx)
    check('a user of a fixture and an ignored file under _fixtures: selected as usual', r['mode'] == 'subset'
          and ids(r, 'tests/main') == [50030], r.get('reasons') or r['apps'])
    return fx


def corpus_publishers():
    """A subscriber whose publisher is a corpus object of its own app or of an app it depends on, named by plain name in a
    file without namespace or using, or by id: the corpus object is meant, whatever the Microsoft symbols hold (a Microsoft
    twin would be ambiguous, AL0275), so no symbol packages are needed. Every other shape still needs them."""
    nopkg = {p: t for p, t in BASE_FILES.items() if '/.alpackages/' not in p}
    own = 'Table, Database::"Probe Rec"'
    r = make({'tests/main/Subs.al': subscriber(50020, own)}, nopkg)
    check('corpus publisher of its own app by plain name, no symbol packages: the tests that use it',
          r['mode'] == 'subset' and ids(r, 'tests/main') == [50010, 50011], r.get('reasons') or r['apps'])
    named = dict(BASE_FILES)
    named['tests/main/.alpackages/Base Application.app'] = fake_app(['Probe Rec'])
    r = make({'tests/main/Subs.al': subscriber(50020, own)}, named)
    check('corpus publisher by plain name in a file without namespace: a Microsoft twin cannot be meant',
          r['mode'] == 'subset' and ids(r, 'tests/main') == [50010, 50011], r.get('reasons') or r['apps'])
    r = make({'tests/main/Subs.al': subscriber(50020, 'Table, 50001')}, nopkg)
    check('corpus publisher by id, no symbol packages: the tests that use it', r['mode'] == 'subset'
          and ids(r, 'tests/main') == [50010, 50011], r.get('reasons') or r['apps'])
    for name, text in (('a using', 'using Microsoft.Sales.Customer;\n' + subscriber(50020, own)),
                       ('a namespace', 'namespace Corpus.Subs;\n' + subscriber(50020, own)),
                       ('a namespace-qualified publisher', subscriber(50020, 'Table, Database::Corpus.X."Probe Rec"'))):
        r = make({'tests/main/Subs.al': text}, nopkg)
        check('full run without symbol packages: subscriber file with %s' % name, r['mode'] == 'full'
              and any('no Microsoft symbol packages' in x for x in r['reasons']), r['reasons'])

    # a publisher in another app: only an app the subscriber's app depends on counts
    deps = dict(nopkg)
    deps['tests/fixture/app.json'] = json.dumps({'id': 'f1'})
    deps['tests/main/app.json'] = json.dumps({'id': 'm1', 'resourceFolders': ['res'], 'dependencies': [{'id': 'f1'}]})
    deps['tests/main/UsesFix.al'] = ('codeunit 50032 "Uses Fix"\n{\n    Subtype = Test;\n    [Test]\n    procedure A()\n'
                                     '    var F: Codeunit "Fix Helper";\n    begin end;\n}\n')
    sub = subscriber(50020, 'Codeunit, Codeunit::"Fix Helper"', 'OnFix')
    r = make({'tests/main/Subs.al': sub}, deps)
    check('corpus publisher in an app the subscriber\'s app depends on: the tests that use it', r['mode'] == 'subset'
          and ids(r, 'tests/main') == [50032], r.get('reasons') or r['apps'])
    nodep = dict(deps)
    nodep['tests/main/app.json'] = json.dumps({'id': 'm1', 'resourceFolders': ['res']})
    r = make({'tests/main/Subs.al': sub}, nodep)
    check('full run without symbol packages: publisher in an app the subscriber\'s app does not depend on',
          r['mode'] == 'full' and any('no Microsoft symbol packages' in x for x in r['reasons']), r['reasons'])


DEP_BASE = dict(BASE_FILES)
DEP_BASE['tests/fixture/app.json'] = json.dumps({'id': 'f1', 'name': 'Fix', 'idRanges': [{'from': 70000, 'to': 70009}]})
DEP_BASE['tests/main/PkgCount.al'] = ('codeunit 50033 "Counts Packages"\n{\n    Subtype = Test;\n    [Test]\n    procedure A()\n'
                                      '    var O: Record AllObj;\n    begin O.SetRange("App Package ID", O."App Package ID"); '
                                      'O.Count(); end;\n}\n')
NEW_DEP = 'codeunit 70001 "Fix New"\n{\n    procedure Go() begin end;\n}\n'
NEW_USER = ('codeunit 50034 "Uses Fix New"\n{\n    Subtype = Test;\n    [Test]\n    procedure A()\n'
            '    var F: Codeunit "Fix New";\n    begin F.Go(); end;\n}\n')


def dependency_additions():
    """A dependency app that only gains objects (new .al files, new idRanges entries) is selected like a test app: the
    users of the new objects run, plus the tests that list objects by package id. Anything else there is a full run."""
    def dep(changes):
        return make(changes, DEP_BASE)
    more_ranges = json.dumps({'id': 'f1', 'name': 'Fix', 'idRanges': [{'from': 70000, 'to': 70009}, {'from': 70010, 'to': 70019}]})
    r = dep({'tests/fixture/New.al': NEW_DEP, 'tests/main/NewUser.al': NEW_USER, 'tests/fixture/app.json': more_ranges})
    check('dependency app gains a file and an idRanges entry: the users of the new objects and the package readers',
          r['mode'] == 'subset' and ids(r, 'tests/main') == [50033, 50034]
          and r.get('dependency_additions') == ['tests/fixture/New.al', 'tests/fixture/app.json'],
          r.get('reasons') or r['apps'])
    r = dep({'tests/fixture/New.al': NEW_DEP + subscriber(70002, 'Table, Database::"Probe Rec"'),
             'tests/main/NewUser.al': NEW_USER})
    check('dependency app gains a subscriber to a corpus table: the tests that use the table run too',
          r['mode'] == 'subset' and ids(r, 'tests/main') == [50010, 50011, 50033, 50034], r.get('reasons') or r['apps'])
    fulls = {
        'an existing file edited': ({'tests/fixture/Fix.al': DEP_BASE['tests/fixture/Fix.al'] + '\n// changed\n'},
                                    'changed, deleted or moved'),
        'a file deleted': ({'tests/fixture/Fix.al': None}, 'changed, deleted or moved'),
        'a file moved': ({'tests/fixture/Fix.al': None, 'tests/fixture/sub/Fix.al': DEP_BASE['tests/fixture/Fix.al']},
                         'changed, deleted or moved'),
        'a new file that is not AL code': ({'tests/fixture/Layout.rdlc': '<Report/>'}, 'not AL code'),
        'a symbol package': ({'tests/fixture/.alpackages/X.app': b'x'}, 'symbols or resource'),
        'an app.json key other than idRanges': ({'tests/fixture/app.json': json.dumps(
            {'id': 'f1', 'name': 'Fix 2', 'idRanges': [{'from': 70000, 'to': 70009}]})}, 'a key other than idRanges'),
        'an idRanges entry changed': ({'tests/fixture/app.json': json.dumps(
            {'id': 'f1', 'name': 'Fix', 'idRanges': [{'from': 70000, 'to': 70019}]})}, 'changed or was removed'),
        'a new object no test uses': ({'tests/fixture/New.al': NEW_DEP}, 'effect is unknown'),
        'a new install codeunit': ({'tests/fixture/I.al': 'codeunit 70003 Inst\n{\n    Subtype = Install;\n}\n',
                                    'tests/main/NewUser.al': NEW_USER.replace('"Fix New"', 'Inst')}, 'Subtype = Install'),
        'a new permission set': ({'tests/fixture/P.al': 'permissionset 70004 "Fix PS"\n{\n}\n'}, 'permissionset'),
        'a new subscriber to a platform object': ({'tests/fixture/New.al': NEW_DEP + subscriber(70002, 'Table, Database::Customer'),
                                                   'tests/main/NewUser.al': NEW_USER}, 'not an object of the test apps'),
    }
    for name, (changes, needle) in fulls.items():
        r = dep(changes)
        check('dependency app, full run: %s' % name, r['mode'] == 'full' and any(needle in x for x in r['reasons']),
              [r['reason_kinds'], r['reasons']])


def unit(cid, name, var, body, test=True):
    """A codeunit with one procedure A (a [Test] in a Subtype = Test codeunit when test) declaring var, running body."""
    return ('codeunit %d "%s"\n{\n%s    procedure A()\n    var %s;\n    begin %s end;\n}\n'
            % (cid, name, '    Subtype = Test;\n    [Test]\n' if test else '', var, body))


META_BASE = dict(BASE_FILES)
META_BASE.update({
    'tests/fixture/app.json': json.dumps({'id': 'f1', 'name': 'Fix'}),
    'tests/main/Meta.al': (
        unit(50040, 'Counts Objects', 'O: Record AllObj', 'O.SetRange("Object Type", O."Object Type"::Codeunit); O.Count();')
        + unit(50041, 'Gets One Object', 'O: Record AllObj', 'O.Get(O."Object Type"::Codeunit, Codeunit::"Probe Helper");')
        + unit(50042, 'Pins Then Finds', 'O: Record AllObj', 'O.SetRange("Object ID", 50002); O.FindFirst();')
        + unit(50043, 'Lists Pages', 'P: Record "Page Metadata"', 'P.FindSet();')
        + unit(50044, 'Pin Reset', 'O: Record AllObj', 'O.SetRange("Object ID", 50002); O.Reset(); O.FindFirst();')
        + unit(50006, 'Field Lister', 'F: Record Field', 'F.FindSet();', test=False)
        + unit(50045, 'Uses Field Lister', 'L: Codeunit "Field Lister"', 'L.A();')
        + unit(50046, 'Temp Rows', 'O: Record AllObj temporary', 'O.FindSet();')
        + unit(50047, 'Reads Inst Log', 'L: Record "Inst Log"', 'L.FindFirst();')
        + unit(50050, 'Lists Apps', 'A: Record "Published Application"', 'A.FindSet();')
        + unit(50051, 'Pins A Variable', 'O: Record AllObj; Id: Integer', 'O.SetRange("Object ID", Id); O.FindFirst();')),
    'tests/fixture/Inst.al': (
        'table 70005 "Inst Log"\n{\n    fields { field(1; N; Integer) { } }\n}\n'
        'codeunit 70006 "Inst Counter"\n{\n    Subtype = Install;\n    trigger OnInstallAppPerDatabase()\n'
        '    var O: Record AllObj; L: Record "Inst Log";\n    begin L.N := O.Count(); L.Insert(); end;\n}\n'),
})
NEW_CODEUNIT_TEST = unit(50048, 'New Probe', 'H: Codeunit "Probe Helper"', 'H.Make();')


def metadata_listings_cases():
    """A test that lists object metadata (AllObj, Field, ...) without a filter that pins its rows to named objects sees an
    object a change adds or removes without naming it. Such tests run when a change touches an object of a kind whose
    rows the table holds, and so do the tests that read what an install codeunit that lists metadata writes."""
    r = make({'tests/main/New.al': NEW_CODEUNIT_TEST}, META_BASE)
    check('metadata: a new codeunit runs the AllObj listings, a pin reset by Reset() or set to a variable, and the '
          'install log readers; '
          'not a Get or a pin on a named object, not Page Metadata, not Field, not a temporary record, not an app table',
          r['mode'] == 'subset' and ids(r, 'tests/main') == [50040, 50044, 50047, 50048, 50051], r.get('reasons') or r['apps'])
    r = make({'tests/main/NewTable.al': 'table 50007 "New Rows"\n{\n    fields { field(1; N; Integer) { } }\n}\n'
              + unit(50049, 'Uses New Rows', 'R: Record "New Rows"', 'R.Insert();')}, META_BASE)
    check('metadata: a new table also runs the users of a Field listing in a helper', r['mode'] == 'subset'
          and ids(r, 'tests/main') == [50040, 50044, 50045, 50047, 50049, 50051], r.get('reasons') or r['apps'])
    r = make({'tests/main/T1.al': BASE_FILES['tests/main/T1.al'] + '\n// only a comment\n'}, META_BASE)
    check('metadata: a comment-only change runs no listing', r['mode'] == 'subset' and ids(r, 'tests/main') == [50010],
          r.get('reasons') or r['apps'])
    ref = dict(META_BASE)
    ref['tests/fixture/Inst.al'] = META_BASE['tests/fixture/Inst.al'].replace(
        'L: Record "Inst Log";\n    begin L.N := O.Count(); L.Insert(); end;',
        'R: RecordRef;\n    begin R.Open(Database::"Inst Log"); R.Insert(); O.FindSet(); end;')
    r = make({'tests/main/New.al': NEW_CODEUNIT_TEST}, ref)
    check('metadata: an install codeunit that lists metadata and writes through a RecordRef is a full run',
          r['mode'] == 'full' and r['reason_kinds'] == ['metadata-escape'], r['reasons'])


def no_bc_input():
    """A change that no BC leg reads (docs, scripts only the light jobs run, an app no BC leg builds): every leg runs its
    sentinel only, so no BC container starts. A script the prepare job or a BC leg runs is still a full run."""
    isol = dict(BASE_FILES)
    isol['tests/isol/app.json'] = '{}'
    isol['tests/isol/X.al'] = 'codeunit 61300 "Isol Probe"\n{\n}\n'
    for name, changes in (('docs only', {'README.md': '# changed\n', 'docs/a.md': 'x'}),
                          ('light-job scripts', {'.github/scripts/facts.py': 'x', '.github/scripts/test-facts.py': 'x',
                                                 '.github/scripts/check-id-ranges.py': 'x'}),
                          ('the pull request template', {'.github/pull_request_template.md': 'x'}),
                          ('an app no CI job builds', {'tests/isol/X.al': isol['tests/isol/X.al'] + '\n// changed\n'})):
        r = make(changes, isol)
        check('no BC input (%s): every app runs its sentinel only' % name, r['mode'] == 'subset' and r.get('no_bc_input')
              and all(e['sentinel'] for e in r['apps'].values()) and sorted(r['apps']) == ['tests/main', 'tests/onprem'],
              r.get('reasons') or r['apps'])
    for script in ('select-tests.py', 'ci-shards.py', 'provenance.py', 'run-artifacts.sh', 'x.py'):
        r = make({'.github/scripts/' + script: 'x'})
        check('full run: %s changed' % script, r['mode'] == 'full' and r['reason_kinds'] == ['ci-config'], r['reasons'])


def light_job_scripts_are_not_read_by_bc_legs():
    """The scripts LIGHT_JOB_SCRIPTS ignores are run only by the light jobs of ci.yml (script-self-tests, object-ids,
    coverage-facts): no other job of ci.yml, no step of bc-leg.yml and no other script names them."""
    light_jobs = {'script-self-tests', 'object-ids', 'coverage-facts'}
    wf = HERE.parent / 'workflows'
    scripts = sorted(p.name for p in HERE.iterdir() if p.is_file())
    light = [n for n in scripts if st.LIGHT_JOB_SCRIPTS.match('.github/scripts/' + n)]
    check('LIGHT_JOB_SCRIPTS matches existing scripts', len(light) >= 5, light)
    jobs, cur = {}, None
    for line in (wf / 'ci.yml').read_text().split('\n'):
        m = re.match(r'^  ([A-Za-z0-9_-]+):\s*$', line)
        if m:
            cur = m.group(1)
        elif cur and not line.lstrip().startswith('#'):
            jobs[cur] = jobs.get(cur, '') + line + '\n'
    readers = {'ci.yml job ' + j: t for j, t in jobs.items() if j not in light_jobs}
    readers['bc-leg.yml'] = '\n'.join(l for l in (wf / 'bc-leg.yml').read_text().split('\n') if not l.lstrip().startswith('#'))
    for n in scripts:
        if n not in light:
            readers[n] = (HERE / n).read_text(errors='replace')
    # a script is run or loaded by a path or a quoted file name: scripts/facts.py, 'facts.py', with_name('facts.py')
    loads = {n: re.compile(r'''[/'"]%s\b''' % re.escape(n)) for n in light}
    bad = sorted('%s loads %s' % (who, n) for who, t in readers.items() for n in light if loads[n].search(t))
    check('no BC leg, prepare step or other script loads a light-job script', not bad, bad)


def reason_kinds():
    for name, changes, kind in (('more than MAX_FILES', {'tests/main/gen/T%d.al' % i: 'codeunit %d "G%d"\n{\n}\n' % (50100 + i, i)
                                                         for i in range(st.MAX_FILES + 1)}, 'file-cap'),
                                ('CI file', {'.github/scripts/x.py': 'print(1)'}, 'ci-config'),
                                ('empty diff', {}, 'no-changed-files')):
        r = make(changes)
        check('reason kind: %s is %s' % (name, kind), kind in r['reason_kinds']
              and len(r['reason_kinds']) == len(r['reasons']), (r['reason_kinds'], r['reasons']))
    r = make(touch('tests/main/T1.al'))
    check('subset: no reason kinds', r['reason_kinds'] == [], r)


def reuse_cases(fx):
    """--check-reuse: a reused result of codeunit K from commit S stays valid at HEAD only when the selection of S..HEAD
    is a subset without K; the file cap and "nothing to select" do not count."""
    repo = tempfile.mkdtemp(prefix='repo-', dir=ROOT)
    git(repo, 'init', '-q', '-b', 'main')

    def commit(files, msg):
        for p_, t in files.items():
            f = Path(repo, p_)
            f.parent.mkdir(parents=True, exist_ok=True)
            f.write_bytes(t) if isinstance(t, bytes) else f.write_text(t)
        git(repo, 'add', '-A')
        git(repo, 'commit', '-q', '--allow-empty', '-m', msg)
        return git(repo, 'rev-parse', 'HEAD')
    s0 = commit(fx, 'base')
    s1 = commit(touch('tests/main/Probe.Table.al'), 'table')
    s2 = commit({'tests/main/gen/G%d.al' % i: ('codeunit %d "G%d"\n{\n    Subtype = Test;\n    [Test]\n'
                                                '    procedure A() begin end;\n}\n') % (50200 + i, i)
                 for i in range(st.MAX_FILES + 1)}, 'more test codeunits than MAX_FILES')
    s3 = commit({'README.md': '# changed\n'}, 'docs')
    s4 = commit({'.github/scripts/x.py': 'print(1)'}, 'ci')

    def run(given, head):
        buf = io.StringIO()
        with contextlib.redirect_stdout(buf):
            code = st.main(['--repo', repo, '--check-reuse', json.dumps(given), '--head', head])
        return code, buf.getvalue()
    code, out = run({s0: {'tests/main': '50010'}}, s1)
    check('check-reuse: a reused codeunit the span selects is refused', code == 1 and '50010' in out, out)
    code, out = run({s0: {'tests/main': '50012,50030', 'tests/onprem': '60011'}}, s1)
    check('check-reuse: codeunits the span does not select are kept', code == 0, out)
    code, out = run({s1: {'tests/main': '50012'}}, s3)
    check('check-reuse: more than MAX_FILES files in the span does not count', code == 0, out)
    code, out = run({s0: {'tests/main': '50010'}}, s3)
    check('check-reuse: the file cap does not hide a selected codeunit', code == 1 and '50010' in out, out)
    code, out = run({s3: {'tests/main': '50012'}}, s3)
    check('check-reuse: no changed files does not count', code == 0, out)
    code, out = run({s2: {'tests/main': '50012'}}, s3)
    check('check-reuse: nothing to select does not count', code == 0, out)
    code, out = run({s3: {'tests/main': '50012'}}, s4)
    check('check-reuse: a span with any other full-run reason is refused', code == 1 and 'ci-config' in out, out)
    code, out = run({s0: {'tests/main': '50010,50011'}, s1: {'tests/main': '50012'}}, s3)
    check('check-reuse: every refusal is printed', code == 1 and 'codeunit 50010' in out and 'codeunit 50011' in out
          and out.count('refused:') == 2, out)
    code, out = run('not json', s4)
    check('check-reuse: an input that cannot be read is refused', code == 1, out)
    code, out = run({s0: {'tests/mian': '50012'}}, s1)
    check('check-reuse: an app dir that is no test app reading the selection is refused', code == 1
          and 'tests/mian' in out, out)
    code, out = run({s0: {'tests/main': '50012,59999'}}, s1)
    check('check-reuse: an id that is no runnable test codeunit at HEAD is refused', code == 1
          and '59999' in out and '50012' not in out, out)
    code, out = run({s0: {'tests/main': '50012,59999'}}, s3)
    check('check-reuse: an unknown id is refused also when the span is a full run of a kind that does not count',
          code == 1 and '59999' in out, out)
    one = st.Head(st.Git(repo), git(repo, 'rev-parse', s3))
    a, b = st.select(st.Git(repo), s0, s3, False, loaded=one), st.select(st.Git(repo), s0, s3, False)
    check('select with a loaded head gives the same result as without', a == b, (a, b))


FAILED = []
ROOT = tempfile.mkdtemp(prefix='select-tests-')


def check(name, cond, detail=''):
    print('%s %s%s' % ('ok  ' if cond else 'FAIL', name, '' if cond else ': %s' % detail))
    if not cond:
        FAILED.append(name)


def touch(path):
    return {path: BASE_FILES[path] + '\n// changed\n'}


def main():
    r = make(touch('tests/main/T1.al'))
    check('changed test codeunit runs alone', r['mode'] == 'subset' and ids(r, 'tests/main') == [50010], r)
    check('app with nothing selected runs only its sentinel', r['apps']['tests/onprem'].get('sentinel')
          and ids(r, 'tests/onprem') == [] and sentinels(r, 'tests/onprem') == [60011], r['apps'].get('tests/onprem'))
    check('every app also runs one sentinel: the smallest codeunit with one test and no #if',
          sentinels(r, 'tests/main') == [50014], r['apps']['tests/main'])
    check('subset output is {app: "ids"}', st.subset_output(r) == {'tests/main': '50010,50014', 'tests/onprem': '60011'},
          st.subset_output(r))

    with_if = dict(BASE_FILES)
    with_if['tests/main/Tiny.al'] = '#if BC29PLUS\ncodeunit 50016 Tiny\n{\n    Subtype = Test;\n    [Test]\n    procedure A() begin end;\n}\n#endif\n'
    r = make(touch('tests/main/T1.al'), with_if)
    check('a codeunit in #if is never the sentinel', sentinels(r, 'tests/main') == [50014], r['apps']['tests/main'])

    comment_only = dict(BASE_FILES)
    comment_only['tests/main/Notes.al'] = '// placeholder, no object yet\n'
    r = make({'tests/main/Notes.al': '// placeholder, still no object\n', 'tests/main/T1.al': BASE_FILES['tests/main/T1.al'] + '\n'},
             comment_only)
    check('a file with only comments selects nothing and is no reason for a full run', r['mode'] == 'subset'
          and ids(r, 'tests/main') == [50010], r['reasons'])

    r = make(touch('tests/main/Probe.Table.al'))
    check('changed table: users, users through a helper, other apps; not out of range, not without [Test], '
          'not a mention in a comment', r['mode'] == 'subset' and ids(r, 'tests/main') == [50010, 50011]
          and ids(r, 'tests/onprem') == [60010], r)

    r = make(touch('tests/main/CustExt.al'))
    check('table extension: tests that use the extended table', r['mode'] == 'subset'
          and ids(r, 'tests/main') == [50014], r)

    r = make(touch('tests/main/Layout.rdlc'))
    check('layout file: tests that use the report that names it', r['mode'] == 'subset'
          and ids(r, 'tests/main') == [50015], r)

    r = make({'tests/main/Orphan.al': None, 'tests/main/T1.al': BASE_FILES['tests/main/T1.al'] + '\n'})
    check('removed object does not force a full run', r['mode'] == 'subset' and ids(r, 'tests/main') == [50010], r)

    r = make({'tests/main/T3.al': BASE_FILES['tests/main/T3.al'] + '\n'})
    check('[EventSubscriber( in a comment is not a subscriber', r['mode'] == 'subset', r['reasons'])

    subscribers()
    corpus_publishers()
    dependency_additions()
    metadata_listings_cases()
    no_bc_input()
    light_job_scripts_are_not_read_by_bc_legs()
    given_cases()
    reason_kinds()
    reuse_cases(fixture_cases())

    fulls = {
        'install codeunit': ({'tests/main/I.al': 'codeunit 50021 Inst\n{\n    Subtype = Install;\n}\n'}, 'Subtype = Install'),
        'permission set': ({'tests/main/P.al': 'permissionset 50022 "PS"\n{\n}\n'}, 'permissionset'),
        'app.json': ({'tests/main/app.json': '{"x": 1}'}, 'manifest'),
        'resource': ({'tests/main/res/a.txt': 'changed'}, 'resource'),
        'CI file': ({'.github/scripts/x.py': 'print(1)'}, 'CI configuration'),
        'dependency app': (touch('tests/fixture/Fix.al'), 'dependency app'),
        'unknown file outside the apps': ({'tools/x.sh': 'echo'}, 'outside the test apps'),
        'empty diff': ({}, 'no changed files'),
        'orphan object': (touch('tests/main/Orphan.al'), 'effect is unknown'),
        'more than MAX_FILES': ({'tests/main/gen/T%d.al' % i: 'codeunit %d "G%d"\n{\n}\n' % (50100 + i, i)
                                 for i in range(st.MAX_FILES + 1)}, 'more than'),
    }
    r = make(dict(touch('tests/main/T1.al'), **{'.github/nightly-windows/run.ps1': 'x',
                                                '.github/workflows/nightly-windows.yml': 'on: push'}))
    check('nightly-windows files are ignored', r['mode'] == 'subset' and ids(r, 'tests/main') == [50010]
          and sorted(r['ignored_files']) == ['.github/nightly-windows/run.ps1', '.github/workflows/nightly-windows.yml'], r)
    for name, (changes, needle) in fulls.items():
        r = make(changes)
        check('full run: %s' % name, r['mode'] == 'full' and any(needle in x for x in r['reasons']), r['reasons'])
    with_upgrade = dict(BASE_FILES)
    with_upgrade['tests/main/U.al'] = 'codeunit 50023 Upg\n{\n    Subtype = Upgrade;\n}\n'
    r = make({'tests/main/U.al': None}, with_upgrade)
    check('full run: upgrade codeunit removed', r['mode'] == 'full'
          and any('Subtype = Upgrade' in x for x in r['reasons']), r['reasons'])

    # a job whose codeunit_range is a plain string keeps its full range and is listed as such
    plain = dict(BASE_FILES)
    plain['.github/workflows/ci.yml'] = CI.replace(
        "${{ fromJson(needs.prepare.outputs.subset)['tests/onprem'] || '60000..60099' }}", '"60000..60099"')
    r = make(touch('tests/main/T1.al'), plain)
    check('unwired job runs its full range', r['mode'] == 'subset' and 'tests/onprem' not in r['apps']
          and r['unwired_jobs'] == ['test-onprem'], r)

    # a ci.yml change that only edits codeunit_range values (a "CI range edit") is selected as usual, not a full run
    wider = CI.replace("'50000..50099|50200..50299'", "'50000..50099|50200..50299|50300..50399'")
    r = make(dict(touch('tests/main/T1.al'), **{'.github/workflows/ci.yml': wider}))
    check('CI range edit: selected as usual', r['mode'] == 'subset' and ids(r, 'tests/main') == [50010]
          and r.get('ci_range_edit') == ['.github/workflows/ci.yml'], r)
    into_range = CI.replace("'50000..50099|50200..50299'", "'50000..50199|50200..50299'")
    r = make(dict(touch('tests/main/T1.al'), **{'.github/workflows/ci.yml': into_range}))
    check('CI range edit: a test codeunit the edit brings into the range runs too', r['mode'] == 'subset'
          and ids(r, 'tests/main') == [50010, 50150], r)
    r = make({'.github/workflows/ci.yml': wider})
    check('CI range edit alone that brings no test codeunit into a range: full run (nothing selected)', r['mode'] == 'full'
          and r['reason_kinds'] == ['nothing-to-select'], r['reasons'])
    r = make({'.github/workflows/ci.yml': into_range})
    check('CI range edit alone: the test codeunits it brings into the range run', r['mode'] == 'subset'
          and ids(r, 'tests/main') == [50150] and not r.get('no_bc_input'), r.get('reasons') or r['apps'])
    more = wider.replace('  test-onprem:\n', '  # a comment\n  test-onprem:\n')
    r = make(dict(touch('tests/main/T1.al'), **{'.github/workflows/ci.yml': more}))
    check('ci.yml edit beyond codeunit_range lines: full run', r['mode'] == 'full'
          and any('CI configuration' in x for x in r['reasons']), r['reasons'])
    rewired = CI.replace("['tests/onprem'] || '60000..60099'", "['tests/main'] || '60000..60099'")
    r = make(dict(touch('tests/main/T1.al'), **{'.github/workflows/ci.yml': rewired}))
    check('codeunit_range edit that changes the subset key: full run', r['mode'] == 'full'
          and any('CI configuration' in x for x in r['reasons']), r['reasons'])
    other_key = CI.replace('      test_app_dirs:        "tests/onprem"', '      test_app_dirs:        "tests/other"')
    r = make(dict(touch('tests/main/T1.al'), **{'.github/workflows/ci.yml': other_key}))
    check('ci.yml edit of another with: key: full run', r['mode'] == 'full'
          and any('CI configuration' in x for x in r['reasons']), r['reasons'])

    # the parser: several objects per file, braces in strings, quoted and namespaced names
    objs = st.parse_al('x.al', BASE_FILES['tests/main/Rep.al'] + BASE_FILES['tests/main/CustExt.al'])
    check('parse_al reads every object', [(o.kind, o.id, o.name, o.target) for o in objs] == [
        ('report', '50004', 'probe report', None), ('codeunit', '50015', 'runs report', None),
        ('tableextension', '50003', 'cust ext', 'customer')], [(o.kind, o.id, o.name, o.target) for o in objs])
    stray = st.parse_al('s.al', '#if NEVER\nreport 98103, test codeunit 98104\n\nreport 98103 "Save Report"\n{\n}\n'
                                'codeunit 98105 "Impl" implements "Some Iface", Other\n{\n}\n#endif\n')
    check('parse_al takes the declaration right before the brace', [(o.kind, o.id, o.name) for o in stray] == [
        ('report', '98103', 'save report'), ('codeunit', '98105', 'impl')], [(o.kind, o.id, o.name) for o in stray])
    t3 = st.parse_al('t3.al', BASE_FILES['tests/main/T3.al'])
    check('comments are not tokens, strings are', len(t3) == 1 and 'probe rec' not in t3[0].tokens
          and '{ not a brace }' in t3[0].tokens and t3[0].tests == 2, [(o.name, sorted(o.tokens)) for o in t3])

    subs = st.parse_al('s.al', subscriber(1, 'Codeunit, Codeunit::Microsoft.Foo."Gen. Jnl.-Post"', 'OnX')
                       + subscriber(2, 'Table, 18', 'x').replace("'x'", 'OnAfterInsertEvent')
                       + subscriber(3, 'Table, Rec.TableNo()'))
    check('parse_al reads subscriptions: dotted quoted names, ids, unreadable ones',
          [o.subscriptions for o in subs] == [[('codeunit', 'gen. jnl.-post', 'onx')], [('table', '18', 'onafterinsertevent')],
                                               [None]], [o.subscriptions for o in subs])

    # a branch cut from an older base: only what the branch changed counts (merge base, three dots), not what the base
    # branch changed after the branch left it; also from a shallow clone that lacks the merge base
    repo = tempfile.mkdtemp(prefix='repo-', dir=ROOT)
    git(repo, 'init', '-q', '-b', 'main')
    for p_, t in BASE_FILES.items():
        f = Path(repo, p_)
        f.parent.mkdir(parents=True, exist_ok=True)
        f.write_bytes(t) if isinstance(t, bytes) else f.write_text(t)
    git(repo, 'add', '-A')
    git(repo, 'commit', '-q', '-m', 'base')
    git(repo, 'checkout', '-q', '-b', 'topic')
    Path(repo, 'tests/onprem/O2.al').write_text(BASE_FILES['tests/onprem/O2.al'].replace('begin end', 'begin Sleep(1); end'))
    git(repo, 'commit', '-q', '-am', 'topic change')
    git(repo, 'checkout', '-q', 'main')
    Path(repo, 'tests/main/Probe.Table.al').write_text(BASE_FILES['tests/main/Probe.Table.al'].replace('Integer', 'Code[20]'))
    git(repo, 'commit', '-q', '-am', 'base moved on')
    r = st.select(st.Git(repo), 'main', 'topic')
    check('branch behind its base: only the branch change is selected', r['mode'] == 'subset'
          and ids(r, 'tests/onprem') == [60011] and ids(r, 'tests/main') == [], r)
    clone = tempfile.mkdtemp(prefix='clone-', dir=ROOT)
    git(clone, 'init', '-q')
    git(clone, 'remote', 'add', 'origin', 'file://' + repo)
    git(clone, 'fetch', '-q', '--depth=1', 'origin', 'topic:refs/remotes/origin/topic', 'main:refs/remotes/origin/main')
    r = st.select(st.Git(clone), 'origin/main', 'origin/topic')
    check('shallow clone: the merge base is fetched, only the branch change is selected', r['mode'] == 'subset'
          and ids(r, 'tests/onprem') == [60011] and ids(r, 'tests/main') == [], r)

    # the real ci.yml: every job that runs BC tests reads the selection under its own test app dir
    real = st.parse_ci((HERE.parent / 'workflows' / 'ci.yml').read_text())
    check('real ci.yml has test jobs', len(real) >= 3, real)
    for j in real:
        check('real ci.yml job %s reads the selection for its test app' % j['job'],
              j['key'] is not None and j['test_app_dirs'] == [j['key']] and st.spans(j['range']), j)
    # test-testlibraries (the job that installs Tests-TestLibraries and Data Archive) keeps its own id block as full range
    tl = [j for j in real if j['job'] == 'test-testlibraries']
    check('real ci.yml job test-testlibraries runs 81550..81649 in full', len(tl) == 1
          and tl[0]['key'] == 'tests/al-language-testlibraries' and st.spans(tl[0]['range']) == [(81550, 81649)], tl)

    if FAILED:
        print('%d failed: %s' % (len(FAILED), ', '.join(FAILED)))
        return 1
    print('all passed')
    return 0


if __name__ == '__main__':
    try:
        code = main()
    finally:
        shutil.rmtree(ROOT, ignore_errors=True)
    sys.exit(code)
