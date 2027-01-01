#!/usr/bin/env python3
"""Self-test for select-tests.py: builds small git repos and checks which test codeunits it selects and when it falls
back to a full run. Also checks that the real ci.yml wires every test job to the selection."""
import contextlib
import fnmatch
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

def fake_app(names, kind='Tables'):
    """A symbol package: the 40-byte NAVX header, then a zip with SymbolReference.json."""
    import io
    import zipfile
    buf = io.BytesIO()
    with zipfile.ZipFile(buf, 'w') as z:
        z.writestr('SymbolReference.json', json.dumps({'Namespaces': [{kind: [{'Id': 18, 'Name': n} for n in names]}]}))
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


def make(changes, base_files=None, ms_names=None):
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
    names = None
    if ms_names is not None:  # text of the names file, or Ellipsis for a path with no file
        names = os.path.join(repo + '-names.txt')
        if ms_names is not Ellipsis:
            Path(names).write_text(ms_names)
    make.repo = repo
    return st.select(st.Git(repo), base, 'HEAD', ms_names_file=names)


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

    # The second argument is only a number: ObjectType::Codeunit, Report::"Probe Report" is the codeunit with the report's id.
    other = 'Codeunit, Report::"Probe Report"'
    twin = dict(BASE_FILES)
    twin['tests/main/Twin.al'] = ('codeunit 50004 "Id Twin"\n{\n}\ncodeunit 50016 "Uses Id Twin"\n{\n    Subtype = Test;\n    [Test]\n'
                                  '    procedure A()\n    var T: Codeunit "Id Twin";\n    begin end;\n}\n')
    r = make({'tests/main/Subs.al': subscriber(50020, other, 'OnX')}, twin)
    check('subscriber with the kind word of another kind: the tests that use the named object or the one with its id',
          r['mode'] == 'subset' and ids(r, 'tests/main') == [50015, 50016], r.get('reasons') or r['apps'])
    r = make({'tests/main/Subs.al': subscriber(50020, other, 'OnX')})
    check('full run: another kind word, and no object of the ObjectType kind has that id', r['mode'] == 'full'
          and any('no codeunit of the test apps has the id of report "probe report"' in x for x in r['reasons']), r['reasons'])
    r = make({'tests/main/Subs.al': subscriber(50020, 'Codeunit, Report::"Customer - List"', 'OnX')}, twin)
    check('full run: another kind word, and the named object is not in the test apps', r['mode'] == 'full'
          and any('subscribes to report "customer - list" event onx, which is not an object' in x for x in r['reasons']), r['reasons'])
    held = dict(twin, **{'tests/main/Subs.al': subscriber(50020, other, 'OnX')})
    r = make({'tests/main/Rep.al': BASE_FILES['tests/main/Rep.al'].replace('report 50004', 'report 50024')}, held)
    check('full run: the object that such a subscriber names gets another id, so its publisher before the change is another one',
          r['mode'] == 'full' and any('has another id than before' in x for x in r['reasons']), r['reasons'])
    clash = dict(twin)
    clash['tests/main/.alpackages/Base Application.app'] = fake_app(['Probe Report'], 'Reports')
    r = make({'tests/main/Subs.al': subscriber(50020, other, 'OnX')}, clash)
    check('full run: another kind word, and a Microsoft object of that kind has the name too', r['mode'] == 'full'
          and any('a Microsoft object has that name too' in x for x in r['reasons']), r['reasons'])

    named = dict(BASE_FILES)
    named['tests/main/.alpackages/Base Application.app'] = fake_app(['Probe Rec'])
    r = make({'tests/main/Subs.al': subscriber(50020, own)}, named)
    check('full run: a Microsoft object has the publisher\'s name too', r['mode'] == 'full'
          and any('a Microsoft object has that name too' in x for x in r['reasons']), r['reasons'])
    nopkg = {p: t for p, t in BASE_FILES.items() if '/.alpackages/' not in p}
    r = make({'tests/main/Subs.al': subscriber(50020, own)}, nopkg)
    check('full run: no symbol packages in the tree', r['mode'] == 'full'
          and any('no Microsoft symbol packages in the tree' in x for x in r['reasons']), r['reasons'])
    named['tests/main/.alpackages/Base Application.app'] = 'not a package'
    r = make({'tests/main/Subs.al': subscriber(50020, own)}, named)
    check('full run: symbol packages that cannot be read', r['mode'] == 'full'
          and any('could not be read' in x for x in r['reasons']), r['reasons'])

    # the names file (--ms-names): the prepare checkout has no symbol packages, the file stands in for them
    sub = {'tests/main/Subs.al': subscriber(50020, own)}
    r = make(sub, nopkg, counted('# header line\ntable\tsome microsoft table\ncodeunit\tsome microsoft codeunit\n'))
    check('names file without packages: a subscriber to a corpus table resolves to the tests that use it',
          r['mode'] == 'subset' and ids(r, 'tests/main') == [50010, 50011] and ids(r, 'tests/onprem') == [60010],
          r.get('reasons') or r['apps'])
    r = make({'tests/main/Subs.al': subscriber(50020, 'Table, Database::Customer')}, nopkg, counted('table\tsome microsoft table\n'))
    check('names file without packages: a subscriber to an object that is no corpus object is still a full run',
          r['mode'] == 'full' and any('not an object of the test apps' in x for x in r['reasons']), r['reasons'])
    r = make(sub, nopkg, counted('table\tprobe rec\n'))
    check('names file: a Microsoft object has the publisher\'s name too', r['mode'] == 'full'
          and any('a Microsoft object has that name too' in x for x in r['reasons']), r['reasons'])
    r = make(sub, BASE_FILES, counted('table\tprobe rec\n'))
    check('names file and packages together: a name in the file is a full run', r['mode'] == 'full'
          and any('a Microsoft object has that name too' in x for x in r['reasons']), r['reasons'])
    pk = dict(BASE_FILES)
    pk['tests/main/.alpackages/Base Application.app'] = fake_app(['Probe Rec'])
    r = make(sub, pk, counted('table\tunrelated\n'))
    check('names file and packages together: a name only in the packages is a full run', r['mode'] == 'full'
          and any('a Microsoft object has that name too' in x for x in r['reasons']), r['reasons'])
    for bad in ('not a names line\n', 'view\tprobe rec\n', 'table\tProbe Rec\n', '',
                'table\tprobe rec\n',  # no count line
                '# count: 2\ntable\tprobe rec\n',  # cut short
                '# count: 1\n# count: 1\ntable\tprobe rec\n'):
        r = make(sub, nopkg, bad)
        check('names file that cannot be read (%r): a full run' % bad, r['mode'] == 'full'
              and any('could not be read' in x for x in r['reasons']), r['reasons'])
    r = make(sub, nopkg, Ellipsis)
    check('names file that does not exist: a full run', r['mode'] == 'full'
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


def counted(text):
    """A names file text with the "# count: N" line the reader requires."""
    n = len([l for l in text.splitlines() if l.strip() and not l.startswith('#')])
    return '# count: %d\n%s' % (n, text)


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


def check_only_cases():
    """Scripts that only check or report (st.CHECK_ONLY_SCRIPTS) change no test: the BC legs run the sentinels only."""
    for name in ('.github/scripts/check-id-ranges.py', '.github/scripts/test-facts.py', '.github/scripts/test-brand-new.py',
                 '.github/scripts/compare-results.py'):
        r = make({name: 'print(1)\n'})
        check('check-only script %s: sentinels only, no full run' % name, r['mode'] == 'subset' and ids(r, 'tests/main') == []
              and ids(r, 'tests/onprem') == [] and all(e['sentinel'] for e in r['apps'].values())
              and r.get('check_only_files') == [name] and r['reasons'] == [], r.get('reasons') or r)
    r = make({'.github/scripts/check-id-ranges.py': 'print(1)\n', 'docs/a.md': 'x', 'README.md': '# changed\n'})
    check('check-only script with docs: sentinels only', r['mode'] == 'subset' and ids(r, 'tests/main') == [], r.get('reasons') or r)
    r = make(dict(touch('tests/main/T1.al'), **{'.github/scripts/check-id-ranges.py': 'print(1)\n'}))
    check('check-only script with a test change: the usual selection', r['mode'] == 'subset'
          and ids(r, 'tests/main') == [50010], r.get('reasons') or r)
    for name, extra in (('a script a BC leg calls', {'.github/scripts/slim-app.py': 'x'}),
                        ('select-tests.py itself', {'.github/scripts/select-tests.py': 'x'}),
                        ('an unlisted file of .github', {'.github/new-thing.json': '{}'}),
                        ('bc-leg.yml', {'.github/workflows/bc-leg.yml': 'x'}),
                        ('an app manifest', {'tests/main/app.json': '{"x": 1}'}),
                        ('a resource', {'tests/main/res/a.txt': 'changed'}),
                        ('a file outside the apps', {'tools/x.sh': 'echo'})):
        r = make(dict(extra, **{'.github/scripts/check-id-ranges.py': 'print(1)\n'}))
        check('check-only script with %s: still a full run' % name, r['mode'] == 'full', r.get('apps'))
    r = make({'.github/scripts/check-id-ranges.py': None}, dict(BASE_FILES, **{'.github/scripts/check-id-ranges.py': 'print(1)\n'}))
    check('a deleted check-only script is a check-only change too', r['mode'] == 'subset', r.get('reasons'))
    # the allow-list stays honest: no listed script is read by a job that builds or runs tests, or loaded by a script that
    # such a job calls
    gh = HERE.parent
    check('the allow-list is not empty and names real scripts', st.CHECK_ONLY_SCRIPTS and all(
        any(fnmatch.fnmatch(p.name, pat) for p in HERE.iterdir()) for pat in st.CHECK_ONLY_SCRIPTS),
          [pat for pat in st.CHECK_ONLY_SCRIPTS if not any(fnmatch.fnmatch(p.name, pat) for p in HERE.iterdir())])
    for rel in ('select-tests.py', 'slim-app.py', 'ci-shards.py', 'provenance.py'):
        check('%s is not in the allow-list' % rel, not st.check_only('.github/scripts/' + rel))
    leg_text = (gh / 'workflows' / 'bc-leg.yml').read_text()
    ci_text = (gh / 'workflows' / 'ci.yml').read_text()
    scanned = {'bc-leg.yml': leg_text}
    for key, body in job_blocks(ci_text).items():
        if key == 'prepare' or key.startswith('test') or 'bc-leg.yml' in body or 'bc-test-from-source' in body:
            scanned['ci.yml job ' + key] = body
    check('the scan sees the test jobs of ci.yml', 'ci.yml job test' in scanned and 'ci.yml job prepare' in scanned, list(scanned))
    for where, text in scanned.items():
        code = '\n'.join(l for l in text.splitlines() if not l.lstrip().startswith('#'))
        for ref in sorted(set(re.findall(r'\.github/scripts/([\w.*-]+)', code))):
            check('%s does not read the check-only candidate %s' % (where, ref), not st.check_only('.github/scripts/' + ref))
    # the scripts the legs reach: those a scanned workflow names, and what each of them loads, to any depth. None of them
    # names a listed script. A script no leg reaches (restructure-move.py imports facts) may use a listed one.
    code_of = lambda text: '\n'.join(l for l in text.splitlines() if not l.lstrip().startswith('#'))
    no_docs = lambda text: re.sub(r'("""|\'\'\').*?\1', '', text, flags=re.S)  # a docstring names scripts without loading them
    names_of = {p.name: no_docs(code_of(p.read_text())) for p in sorted(HERE.iterdir()) if p.is_file() and p.suffix in ('.py', '.sh')}
    listed = [n for n in names_of if st.check_only('.github/scripts/' + n)]
    reached, todo = set(), [n for n in names_of if any(script_refers(code_of(t), n) for t in scanned.values())]
    while todo:
        n = todo.pop()
        if n in reached:
            continue
        reached.add(n)
        # select-tests.py holds the list itself
        todo += [m for m in names_of if m != n and n != 'select-tests.py' and script_refers(names_of[n], m)]
    check('the legs reach the scripts they call and what those load', {'select-tests.py', 'slim-app.py', 'ci-shards.py',
          'provenance.py', 'ms-object-names.py'} <= reached and 'restructure-move.py' not in reached, sorted(reached))
    for n in sorted(reached - set(listed)):
        if n != 'select-tests.py':
            hit = [m for m in listed if script_refers(names_of[n], m)]
            check('script %s, reached by a leg, does not load a check-only script' % n, not hit, hit)
    for where, text in scanned.items():
        hit = [m for m in listed if script_refers(code_of(text), m)]
        check('%s does not name a check-only script, with or without the suffix' % where, not hit, hit)
    # the Windows nightly's own files (st.NIGHTLY_ONLY) stay its own: nothing a leg reads names one
    named = [w for w, t in list(scanned.items()) + [(n, names_of[n]) for n in sorted(reached - {'select-tests.py'})]
             if 'nightly-windows' in code_of(t) or 'expected-failures' in code_of(t)]
    check('no workflow job or script of a BC leg names a file of the Windows nightly', not named, named)
    for d, sub in ((gh / 'actions', 'actions'), (gh / 'workflows', 'workflows')):
        for f in sorted(p for p in d.rglob('*') if p.is_file()):
            rel = '.github/' + f.relative_to(gh).as_posix()
            if rel != st.CI_YML and not any(p.search(rel) for p in st.NIGHTLY_ONLY):
                check('%s does not use a file of the Windows nightly' % rel, 'nightly-windows' not in code_of(f.read_text()))
    script_refers_cases()


def nightly_cases():
    """Files that only the Windows nightly reads (st.NIGHTLY_ONLY): the BC legs run the sentinels only."""
    nightly = {'.github/actions/nightly-windows-container/action.yml': 'x', '.github/nightly-windows/check-shards.py': 'x',
               '.github/nightly-windows/shards.json': '{}', '.github/nightly-windows/runner/app.json': '{}',
               '.github/nightly-windows/runner/src/Runner.al': 'codeunit 50099 "R"\n{\n    Subtype = TestRunner;\n}\n',
               '.github/workflows/nightly-windows.yml': 'on: push', '.github/expected-failures/a.json': '{}'}
    sentinels = lambda r: r['mode'] == 'subset' and r['reasons'] == [] and r['apps'] and all(
        e['sentinel'] and all(c.get('sentinel') for c in e['codeunits']) for e in r['apps'].values())
    for name, changes in [(f, {f: t}) for f, t in nightly.items()] + [
            ('all of them', nightly),
            ('with their self-tests', dict(nightly, **{'.github/scripts/test-nightly-windows-run.py': 'x', '.github/scripts/test-ci-shards.py': 'x'})),
            ('with documentation', dict(nightly, **{'README.md': '# changed\n', 'docs/a.md': 'x'}))]:
        r = make(changes)
        check('nightly only, %s: sentinels only' % name, sentinels(r), r.get('reasons') or r['apps'])
    r = make({'.github/nightly-windows/run.ps1': None}, dict(BASE_FILES, **{'.github/nightly-windows/run.ps1': 'x'}))
    check('nightly only, a deleted file: sentinels only', sentinels(r), r.get('reasons') or r['apps'])
    r = make(dict(touch('tests/main/T1.al'), **nightly))
    check('nightly files with a test change: the usual selection', r['mode'] == 'subset' and ids(r, 'tests/main') == [50010], r.get('reasons') or r)
    for name, extra in (('another action', {'.github/actions/setup-bc/action.yml': 'x'}),
                        ('a file next to the actions', {'.github/actions/nightly-windows.yml': 'x'}),
                        ('a workflow with a longer name', {'.github/workflows/nightly-windows-legs.yml': 'x'}),
                        ('bc-leg.yml', {'.github/workflows/bc-leg.yml': 'x'}),
                        ('ci.yml', {'.github/workflows/ci.yml': 'x'}),
                        ('the shard script of both workflows', {'.github/scripts/ci-shards.py': 'x'}),
                        ('the shards of the Linux legs', {'.github/ci-shards.json': '{}'}),
                        ('an app manifest', {'tests/main/app.json': '{"x": 1}'})):
        r = make(dict(nightly, **extra))
        check('nightly files with %s: still a full run' % name, r['mode'] == 'full', r.get('apps'))


def number_cases():
    """Which numbers of an object are read as object ids: every one, except a character code and the id of a declared field or
    enum value."""
    def nums(body, decl='codeunit 50060 X'):
        o = st.parse_al('n.al', '%s\n{\n%s\n}\n' % (decl, body))[0]
        return {t for t in o.tokens if t.isdigit() and int(t) >= 1000}

    def proc(code, var="Code: Integer;", params='Value: Text; Id: Integer; Rec: Record "Probe Rec"'):
        return '    procedure P(%s)\n    var\n        i: Integer;\n        %s\n    begin\n        %s\n    end;' % (params, var, code)

    escape = ('for i := 1 to StrLen(Value) do begin\n Code := Value[i];\n if (Code < 32) or (Code = 65534) or ((Code >= 55296) and (Code <= 57343)) then\n'
              " Out += '\\u' + CopyStr(Hex, (Code div 4096) + 1, 1)\n else\n Out += CopyStr(Value, i, 1);\n end;")
    got = nums(proc(escape))
    check('a number compared with a character of a text is no object id', got == {'4096'}, got)
    got = nums(proc(escape + '\n Page.Run(65534);'))
    check('the same number in an object call of that codeunit stays one', '65534' in got and '55296' not in got, got)

    got = nums(proc(escape, params='Value: Text; Key: Code[20]') + '\n' + proc('Log(Key);', params='Key: Code[10]').replace('P(', 'Q('))
    check('the type Code[20] is not the variable Code', got == {'4096'}, got)

    # every other place of a number stays a reference: a codeunit left out is worse than one too many
    for name, body in {
            'object call': proc('Page.Run(65534);'),
            'RecordRef.Open': proc('Ref.Open(65534);'),
            'assignment': proc('Id := 65534;'),
            'assignment to the character variable': proc('Code := Value[i]; Code := 65534;'),
            'filter': proc('Obj.SetRange("Object ID", 65534);'),
            'case label': proc('Code := Value[i]; case Code of 65534: exit; end;'),
            'property': '    TableNo = 65534;',
            'link constant': '    SubPageLink = "Table No." = const(65534);',
            'variable type': '    var R: Record 65534;',
            'subscriber argument': "    [EventSubscriber(ObjectType::Table, 65534, 'OnAfterInsertEvent', '', false, false)]\n" + proc(''),
            'compared parameter': proc('if (Id = 65534) then Hits += 1;'),
            'compared parameter that is run': proc('if Id = 65534 then Page.Run(Id);'),
            'compared field': proc('if Rec."Object ID" = 65534 then Hits += 1;'),
            'compared call': proc('if Ref.Number() = 65534 then Hits += 1;'),
            'id from a loop over the objects': proc('Code := Obj."Object ID"; if Code = 65534 then Page.Run(Code);'),
            'number of a loop': proc('for Code := 65530 to 65540 do if Code = 65534 then Page.Run(Code);'),
            'character and other source': proc('Code := Value[i]; if Value = \'\' then Code := Id; if Code = 65534 then exit;'),
            'character variable that is run': proc('Code := Value[i]; if Code = 65534 then Page.Run(Code);'),
            'character variable that is copied': proc('Code := Value[i]; if Code = 65534 then Id := Code;'),
            'character variable that a call can set': proc('Code := Value[i]; Find(Code, Value); if Code = 65534 then exit;'),
            'element of a list of numbers': proc('Code := Value[i]; if (Code = 65534) then exit;', params='Value: List of [Integer]'),
            'element of an array of numbers': proc('Code := Value[i]; if (Code = 65534) then exit;', params='Value: array[9] of Integer'),
            'name that is a text in one procedure only': proc('Code := Value[i]; if (Code = 65534) then exit;')
            + '\n' + proc('Code := Value[i];', params='Value: List of [Integer]').replace('P(', 'Q('),
            'named return value': proc('Code := Value[i]; if (Code = 65534) then exit;')
            + '\n    procedure R(Value: Text) Code: Integer\n    begin\n        Code := Value[1];\n    end;',
            'array of characters': proc('Code := Value[i]; if (Code = 65534) then exit;')
            + '\n' + proc('Page.Run(Code[1]);', var='Code: array[3] of Integer;').replace('P(', 'Q('),
            'name that is also a parameter': proc('Code := Value[i]; if (Code = 65534) then exit;')
            + '\n' + proc('if Code = 65534 then exit;', var='', params='Code: Integer').replace('P(', 'Q('),
    }.items():
        got = nums(body)
        check('a number stays an object id: %s' % name, '65534' in got, got)

    ext = 'tableextension 50061 E extends "Probe Rec"'
    got = nums('    fields\n    {\n        field(60250; "My Field"; Integer) { TableRelation = 60251; }\n        FIELD( 60252 ;Other; Code[10]) { }\n    }', ext)
    check('the id of a declared field is no object id, its properties are read', got == {'60251'}, got)
    got = nums('    value(60250; "My Value") { Implementation = I = "Impl"; }', 'enumextension 50062 V extends "Some Enum"')
    check('the id of a declared enum value is no object id', got == set(), got)
    got = nums(proc('Ref.Field(60250).Value(60251);'))
    check('Field(N) and Value(N) in code are read as before', got == {'60250', '60251'}, got)

    # the whole path: a shared codeunit compares characters, and a new object has that number as its id
    observer = {'tests/main/Observer.al': 'codeunit 50063 "Observer"\n{\n%s\n}\n' % proc(escape),
                'tests/main/TO.al': ('codeunit 50064 "Uses Observer"\n{\n    Subtype = Test;\n    [Test]\n    procedure A()\n'
                                     '    var O: Codeunit Observer;\n    begin end;\n}\n')}
    r = make({'tests/main/New.al': 'page 65534 "New Page"\n{\n}\n',
              'tests/main/TN.al': ('codeunit 50065 "Uses New Page"\n{\n    Subtype = Test;\n    [Test]\n    procedure A()\n'
                                   '    begin Page.Run(65534); end;\n}\n')}, base_files=dict(BASE_FILES, **observer))
    check('a new object with the number of a character code selects no user of the shared codeunit',
          r['mode'] == 'subset' and ids(r, 'tests/main') == [50065], r)


def script_refers(code, name):
    """True when code (Python, shell or YAML, comments dropped) names the script file `name` of .github/scripts: by its
    file name, by a path without the suffix, as a Python module (import, from ... import, importlib, __import__) or as a
    quoted string equal to its name or module name."""
    stem = name.rsplit('.', 1)[0]
    mod = stem.replace('-', '_')
    pats = [r'(?<![\w.-])%s(?![\w-])' % re.escape(name),
            r'\.github/scripts/%s(?![\w.-])' % re.escape(stem),
            r'^\s*(?:from|import)\s+(?:[\w.]+\s*,\s*)*%s\b' % re.escape(mod),
            r'[\'"]%s(?:\.py)?[\'"]' % re.escape(stem),
            r'[\'"]%s[\'"]' % re.escape(mod)]
    return any(re.search(p, code, re.M) for p in pats)


def script_refers_cases():
    """The matcher itself: what it must see, and what is only a word in prose or a longer name."""
    for code, name in (('from facts import strip', 'facts.py'), ('import facts', 'facts.py'), ('import os, facts', 'facts.py'),
                       ("importlib.import_module('facts')", 'facts.py'), ('__import__("facts")', 'facts.py'),
                       ("spec_from_file_location('facts', p)", 'facts.py'),
                       ('python3 .github/scripts/facts map a b', 'facts.py'), ('python3 scripts/facts.py map', 'facts.py'),
                       ("load('support-app')", 'support-app.py'), ('import support_app', 'support-app.py'),
                       ('bash .github/scripts/run-artifacts', 'run-artifacts.sh')):
        check('the scan sees: %s' % code, script_refers(code, name))
    for code in ('print("the facts are clear")', 'x = facts_of(y)', 'from facts_other import z', 'import my_facts',
                 'python3 .github/scripts/facts-extra.py'):
        check('the scan ignores: %s' % code, not script_refers(code, 'facts.py'))


def job_blocks(text):
    """{job key: its text} of the jobs: section of a workflow file."""
    body = text.split('\njobs:\n', 1)[1]
    parts = re.split(r'^  ([A-Za-z0-9_-]+):[ \t]*$', body, flags=re.M)
    return {parts[i]: parts[i + 1] for i in range(1, len(parts) - 1, 2)}


def prepare_wiring_cases():
    """The steps of ci.yml's prepare job that make the names file: the order and the key are what keep a stale or missing file
    from narrowing a selection without notice."""
    body = job_blocks((HERE.parent / 'workflows' / 'ci.yml').read_text())['prepare']
    steps = {}
    for chunk in re.split(r'^      - ', body, flags=re.M)[1:]:
        m = re.match(r'(?:id: (\S+)|name: (.+)|uses: .+)', chunk)
        key = (m.group(1) or '') if m else ''
        if not key:
            n = re.search(r'^\s+id: (\S+)', chunk, re.M)
            key = n.group(1) if n else (m.group(2) if m and m.group(2) else chunk.split('\n', 1)[0])
        steps[key] = chunk
    order = list(steps)
    need = ('set', 'msnames-key', 'msnames-cache', 'msnames-fetch', 'select')
    check('prepare has the steps set, key, cache, fetch and select', all(k in steps for k in need), order)
    if not all(k in steps for k in need):
        return
    check('prepare: set runs before the key, cache and fetch steps, and before select',
          [order.index(k) for k in need] == sorted(order.index(k) for k in need), order)
    key = steps['msnames-key']
    check('the key step needs the matrix of set', 'steps.set.outputs.matrix' in key, key)
    check('the key includes the build list', 'bc_build' in key and 'sorted(' in key, key)
    check('the key includes the scripts that shape the file', re.search(
        r"hashFiles\('\.github/scripts/ms-object-names\.py',\s*'\.github/scripts/select-tests\.py'\)", key), key)
    cond = re.search(r'^\s+if: (.+)$', key, re.M)
    check('the key step runs on pull_request and workflow_dispatch, never on schedule', cond and
          "github.event_name == 'pull_request'" in cond.group(1) and "github.event_name == 'workflow_dispatch'" in cond.group(1)
          and 'schedule' not in cond.group(1), cond and cond.group(1))
    check('the cache step is gated on the key step and caches the names file by that key',
          "steps.msnames-key.outcome == 'success'" in steps['msnames-cache'] and 'ms-object-names.txt' in steps['msnames-cache']
          and 'steps.msnames-key.outputs.key' in steps['msnames-cache'], steps['msnames-cache'])
    fetch = steps['msnames-fetch']
    check('the fetch step runs only on a cache miss, writes the file the select step reads, is bounded and cannot fail the job',
          "steps.msnames-cache.outputs.cache-hit != 'true'" in fetch and 'ms-object-names.txt' in fetch
          and re.search(r'^\s+timeout-minutes: \d+', fetch, re.M) and 'continue-on-error: true' in fetch, fetch)
    check('the select step reads the file the cache and fetch steps use',
          '$RUNNER_TEMP/ms-object-names.txt' in steps['select'] and '--ms-names' in steps['select'], steps['select'])


def reason_kinds():
    for name, changes, kind in (('more than MAX_FILES', {'tests/main/gen/T%d.al' % i: 'codeunit %d "G%d"\n{\n}\n' % (50100 + i, i)
                                                         for i in range(st.MAX_FILES + 1)}, 'file-cap'),
                                ('CI file', {'.github/scripts/x.py': 'print(1)'}, 'ci-config'),
                                ('docs only', {'README.md': '# changed\n'}, 'nothing-to-select'),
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


def support_app_cases():
    """The support app is in the reference graph: a change selects the users of its objects, not a full run."""
    files = dict(BASE_FILES)
    files['.github/workflows/ci.yml'] = CI.replace('app_dirs:             "tests/fixture"',
                                                   'app_dirs: |\n        tests/fixture\n        tests/al-language-support')
    files['tests/al-language-support/app.json'] = '{}'
    files['tests/al-language-support/Sup.al'] = 'codeunit 70010 "Support Helper"\n{\n    procedure Help() begin end;\n}\n'
    files['tests/main/T4.al'] = ('codeunit 50016 "Uses Support"\n{\n    Subtype = Test;\n    [Test]\n    procedure A()\n'
                                 '    var H: Codeunit "Support Helper";\n    begin H.Help(); end;\n}\n')
    r = make({'tests/al-language-support/Sup.al': files['tests/al-language-support/Sup.al'].replace('Help()', 'Help2()')}, files)
    check('support app: a changed object selects the codeunits that name it', r['mode'] == 'subset'
          and ids(r, 'tests/main') == [50016], r['reasons'])
    r = make({'tests/al-language-support/app.json': '{"x": 1}'}, files)
    check('support app: a changed manifest is a full run', r['mode'] == 'full'
          and any('manifest' in x for x in r['reasons']), r['reasons'])
    r = make(touch('tests/fixture/Fix.al'), files)
    check('support app: another dependency app is still a full run', r['mode'] == 'full'
          and any('dependency app' in x for x in r['reasons']), r['reasons'])


WS_JOB_TEXT = """  test-webservice:
    name: BC WebService
    runs-on: ubuntu-latest
    steps:
      - name: Run the web-service tests
        env:
          BC_VERSION: x
          WS_TEST_APPS: |
            tests/al-language-webservice-probe 97880..97899
            tests/al-language-isolation-probe 93111..93159 61300
            tests/al-language-isolation-probe 65562 61300
        run: bash x.sh
"""
WS_CI = CI + WS_JOB_TEXT
ISO = '            tests/al-language-isolation-probe '


def blind_cases():
    """Changes that no BC leg of a keyed job reads run the sentinels only, not a full run (CONTRIBUTING.md, "When everything
    runs"). Each near-miss next to them stays a full run."""
    only = lambda r: r['mode'] == 'subset' and ids(r, 'tests/main') == [] and ids(r, 'tests/onprem') == [] \
        and all(e['sentinel'] for e in r['apps'].values())
    mnc = {'tests/must-not-compile/c/x.al': 'codeunit 1 X\n{\n}\n', 'tests/must-not-compile/README.md': 'x\n',
           'tests/must-not-compile/areas.tsv': 'a\tb\n'}
    # corpus PR 2416: must-not-compile cases and two README files
    r = make(dict(mnc, **{'tests/main/README.md': '# x\n', 'README.md': '# y\n'}))
    check('must-not-compile cases and READMEs: sentinels only', only(r) and r['reasons'] == [] and set(mnc) <= set(r['blind_files']),
          r.get('reasons') or r)
    r = make(dict(touch('tests/main/T1.al'), **mnc))
    check('must-not-compile cases with a test change: the usual selection', r['mode'] == 'subset'
          and ids(r, 'tests/main') == [50010], r.get('reasons') or r)
    r = make({'README.md': '# changed\n', 'docs/a.md': 'x'})
    check('documentation alone is still nothing to select', r['mode'] == 'full' and r['reason_kinds'] == ['nothing-to-select'], r)
    for name, extra in (('a .py file inside an app', {'tests/main/x.py': 'x'}),
                        ('al-surface.json', {'tests/al-surface.json': '{}'}),
                        ('a file outside the apps', {'tools/x.sh': 'echo'}),
                        ('an app manifest', {'tests/main/app.json': '{"x": 1}'}),
                        ('a resource', {'tests/main/res/a.txt': 'changed'}),
                        ('a dependency app edit', touch('tests/fixture/Fix.al')),
                        ('a file under .github', {'.github/new-thing.json': '{}'}),
                        ('a test codeunit that is edited out of range', {'tests/main/gen/New.al': 'not al\n'})):
        r = make(dict(mnc, **extra))
        check('must-not-compile cases with %s: not sentinels only' % name, not only(r), r.get('reasons') or r.get('apps'))
    # an app under tests/ that no keyed job builds (the isolation probe, the web-service apps)
    outside = dict(BASE_FILES)
    outside['tests/al-language-isolation-probe/app.json'] = '{}'
    outside['tests/al-language-isolation-probe/A.al'] = 'codeunit 93111 "Sq A"\n{\n}\n'
    r = make({'tests/al-language-isolation-probe/A.al': 'codeunit 93111 "Sq A"\n{\n    // x\n}\n'}, outside)
    check('a change of an app that no keyed job builds: sentinels only', only(r), r.get('reasons') or r)


def ws_edit_cases():
    """A ci.yml change that only adds, removes or edits isolation probe lines of the job test-webservice is selected as
    usual (sentinels only when nothing else changed): that job runs for every ci.yml change and reads the lines itself."""
    only = lambda r: r['mode'] == 'subset' and ids(r, 'tests/main') == [] and all(e['sentinel'] for e in r['apps'].values())
    base = dict(BASE_FILES, **{'.github/workflows/ci.yml': WS_CI})
    probe = {'tests/al-language-isolation-probe/app.json': '{}', 'tests/al-language-isolation-probe/A.al': 'codeunit 93111 "Sq A"\n{\n}\n'}
    base.update(probe)
    ci = lambda text: {'.github/workflows/ci.yml': text}
    added = WS_CI.replace(ISO + '65562 61300\n', ISO + '65562 61300\n' + ISO + '55752..55764|55765 61300\n' + ISO + '55766 61300\n')
    # corpus PRs 2379, 2414, 2286, 2342: lines edited and added, new probe objects, README, app.json of the probe
    pr = dict(ci(added.replace('93111..93159', '64404..64499|64504..64598|93111..93159')), **{
        'tests/al-language-isolation-probe/B.al': 'codeunit 93112 "Sq B"\n{\n}\n', 'tests/al-language-isolation-probe/app.json': '{"v": 2}',
        'README.md': '# y\n'})
    r = make(pr, base)
    check('isolation probe lines edited and added: sentinels only', only(r) and r.get('ci_ws_edit') == ['.github/workflows/ci.yml']
          and r['reasons'] == [] and r.get('ci_range_edit') is None, r.get('reasons') or r)
    r = make(ci(WS_CI.replace(ISO + '65562 61300\n', '')), base)
    check('an isolation probe line removed: sentinels only', only(r), r.get('reasons') or r)
    r = make(ci(WS_CI.replace('93111..93159 61300', '93111..93160 61300')), base)
    check('an isolation probe line edited: sentinels only', only(r), r.get('reasons') or r)
    r = make(dict(touch('tests/main/T1.al'), **ci(added)), base)
    check('isolation probe lines with a test change: the usual selection', r['mode'] == 'subset'
          and ids(r, 'tests/main') == [50010] and r.get('ci_ws_edit') == ['.github/workflows/ci.yml'], r.get('reasons') or r)
    both = added.replace("'50000..50099|50200..50299'", "'50000..50099|50200..50299|50300..50399'")
    r = make(ci(both), base)
    check('isolation probe lines and a codeunit_range edit together: sentinels only', only(r)
          and r.get('ci_range_edit') and r.get('ci_ws_edit'), r.get('reasons') or r)
    # near-misses: anything else in ci.yml next to a list line is a full run
    near = {
        'a comment next to a list line': WS_CI.replace(ISO + '65562 61300\n', ISO + '65562 61300\n            # why\n'),
        'a list line of another app': WS_CI.replace('97880..97899', '97880..97900'),
        'a new list line of another app': WS_CI.replace(ISO + '65562 61300\n', ISO + '65562 61300\n            tests/x 1\n'),
        'another key of the job': WS_CI.replace('BC_VERSION: x', 'BC_VERSION: y'),
        'the run command': WS_CI.replace('bash x.sh', 'bash y.sh'),
        'a line of another form': WS_CI.replace(ISO + '65562 61300\n', ISO + '65562 61300 extra\n'),
        'a different indentation': WS_CI.replace(ISO + '65562 61300\n', '          ' + ISO.lstrip() + '65562 61300\n'),
        'an isolation line in another job': WS_CI + '  other:\n    runs-on: x\n    steps:\n      - env:\n          L: |\n' + ISO + '1 61300\n',
        'a list line plus a comment elsewhere': added.replace('  test-onprem:\n', '  # c\n  test-onprem:\n'),
        'a list line plus a codeunit_range subset key': added.replace("['tests/onprem'] || '60000..60099'", "['tests/main'] || '60000..60099'"),
    }
    for name, text in near.items():
        r = make(dict(touch('tests/main/T1.al'), **ci(text)), base)
        check('ci.yml edit of %s: full run' % name, r['mode'] == 'full' and 'ci-config' in r['reason_kinds'], r.get('reasons') or r)
    r = make(dict(ci(added), **{'tests/main/app.json': '{"x": 1}'}), base)
    check('isolation probe lines with an app manifest change: full run', r['mode'] == 'full' and 'manifest' in r['reason_kinds'], r)
    r = make(dict(ci(added), **{'.github/scripts/slim-app.py': 'x'}), base)
    check('isolation probe lines with a script a leg calls: full run', r['mode'] == 'full' and 'ci-config' in r['reason_kinds'], r)
    # the real ci.yml: nothing but the job test-webservice reads the probe app, and its step runs the job for a ci.yml change
    real = (HERE.parent / 'workflows' / 'ci.yml').read_text()
    rest, lines = st.split_ws_lines(real)
    left = [l for l in rest.split('\n') if 'al-language-isolation-probe' in l]
    check('real ci.yml: the isolation probe is read only by its list lines and the step webservice', len(lines) >= 4
          and len(left) == 1 and 'grep -qE' in left[0], left)
    check('real ci.yml: the step webservice of prepare runs the job test-webservice for every change to ci.yml',
          r'\.github/workflows/ci\.yml$' in left[0], left)
    check('real ci.yml: a new isolation line is a ws edit', st.ci_edit(real, real.replace(
        '            tests/al-language-isolation-probe 65562 61300\n',
        '            tests/al-language-isolation-probe 65562 61300\n            tests/al-language-isolation-probe 1..2 61300\n')) == (False, True))
    check('real ci.yml: a new line in another job is no ws edit', st.ci_edit(real, real.replace(
        '  test-install-session:\n', '  test-install-session:\n            tests/al-language-isolation-probe 1..2 61300\n')) is None)


def dependency_cases():
    """A dependency app that only ADDS plain new objects (and idRanges) is selected by reference, as the support app is
    (PR 2422). An edited object, a subscriber, an install codeunit, an extension or any other manifest change stays full."""
    manifest = {'id': 'a', 'name': 'Fixture', 'publisher': 'p', 'version': '1.0.0.0', 'runtime': '18.0',
                'dependencies': [], 'resourceFolders': ['res'], 'idRanges': [{'from': 70000, 'to': 70009}]}
    base = dict(BASE_FILES)
    base['tests/fixture/app.json'] = json.dumps(manifest, indent=2)
    base['tests/fixture/res/old.txt'] = 'x'
    base['tests/main/T5.al'] = ('codeunit 50017 "Uses New"\n{\n    Subtype = Test;\n    [Test]\n    procedure A()\n'
                                '    var H: Codeunit "Fix New";\n    begin H.P(); end;\n}\n')
    base['tests/main/T5.al'] = base['tests/main/T5.al'].replace('Codeunit "Fix New"', 'Codeunit "Fix Helper"')  # base: uses the old object
    new_obj = 'codeunit 70001 "Fix New"\n{\n    procedure P() begin end;\n}\n'
    user = ('codeunit 50017 "Uses New"\n{\n    Subtype = Test;\n    [Test]\n    procedure A()\n'
            '    var H: Codeunit "Fix New";\n    begin H.P(); end;\n}\n')
    wider = dict(manifest, idRanges=manifest['idRanges'] + [{'from': 70010, 'to': 70019}])
    with_manifest = lambda m: {'tests/fixture/app.json': json.dumps(m, indent=2)}
    ok = lambda r: r['mode'] == 'subset' and ids(r, 'tests/main') == [50017]
    r = make({'tests/fixture/New.al': new_obj, 'tests/main/T5.al': user}, base)
    check('dependency app: a new plain object is selected by reference', ok(r), r.get('reasons') or r)
    r = make(dict(with_manifest(wider), **{'tests/fixture/New.al': new_obj, 'tests/main/T5.al': user}), base)
    check('dependency app: a new object and an added id range', ok(r), r.get('reasons') or r)
    r = make(dict(with_manifest(dict(reversed(list(wider.items())))), **{'tests/fixture/New.al': new_obj, 'tests/main/T5.al': user}), base)
    check('dependency app: key order in app.json does not matter', ok(r), r.get('reasons') or r)
    for kind, text in (('table', 'table 70002 "Fix New"\n{\n    fields { field(1; "No."; Integer) { } }\n}\n'),
                       ('enum', 'enum 70003 "Fix New"\n{\n    value(0; A) { }\n}\n'),
                       ('interface', 'interface "Fix New"\n{\n}\n')):
        users = user.replace('Codeunit "Fix New"', {'table': 'Record "Fix New"', 'enum': 'Enum "Fix New"', 'interface': 'Interface "Fix New"'}[kind]).replace('begin H.P(); end', 'begin end')
        r = make({'tests/fixture/New.al': text, 'tests/main/T5.al': users}, base)
        check('dependency app: a new %s is selected by reference' % kind, ok(r), r.get('reasons') or r)
    # a layout file named by a new report
    rep = 'report 70004 "Fix New"\n{\n    RDLCLayout = \'New.rdl\';\n}\n'
    r = make({'tests/fixture/New.al': rep, 'tests/fixture/New.rdl': '<x/>', 'tests/main/T5.al': user.replace('Codeunit "Fix New"', 'Report "Fix New"').replace('begin H.P(); end', 'begin end')}, base)
    check('dependency app: a new report with its layout file is selected by reference', ok(r), r.get('reasons') or r)
    # only the manifest: an id range added alone changes nothing a test can see
    r = make(with_manifest(wider), base)
    check('dependency app: an added id range alone runs the sentinels only', r['mode'] == 'subset' and ids(r, 'tests/main') == []
          and all(e['sentinel'] for e in r['apps'].values()), r.get('reasons') or r)
    near = {
        'an edited object': touch('tests/fixture/Fix.al'),
        'an edited object next to a new one': {'tests/fixture/Fix.al': base['tests/fixture/Fix.al'].replace('{\n}', '{\n    procedure X() begin end;\n}'), 'tests/fixture/New.al': new_obj},
        'a new object nobody uses': {'tests/fixture/Unused.al': 'codeunit 70005 "Fix Unused"\n{\n}\n'},
        'a new event subscriber': {'tests/fixture/Sub.al': ('codeunit 70006 "Fix Sub"\n{\n    [EventSubscriber(ObjectType::Table, Database::"Probe Rec", \'OnAfterInsertEvent\', \'\', false, false)]\n'
                                                          '    local procedure S() begin end;\n}\n')},
        'a new Manual event subscriber': {'tests/fixture/Sub.al': ('codeunit 70006 "Fix Sub"\n{\n    EventSubscriberInstance = Manual;\n    [EventSubscriber(ObjectType::Table, Database::"Probe Rec", \'OnAfterInsertEvent\', \'\', false, false)]\n'
                                                                 '    local procedure S() begin end;\n}\n')},
        'a new install codeunit': {'tests/fixture/Inst.al': 'codeunit 70007 "Fix Inst"\n{\n    Subtype = Install;\n    trigger OnInstallAppPerCompany() begin end;\n}\n'},
        'a new upgrade codeunit': {'tests/fixture/Up.al': 'codeunit 70008 "Fix Up"\n{\n    Subtype = Upgrade;\n    trigger OnUpgradePerCompany() begin end;\n}\n'},
        'a new test codeunit': {'tests/fixture/Tst.al': 'codeunit 70009 "Fix Tst"\n{\n    Subtype = Test;\n    [Test]\n    procedure A() begin end;\n}\n'},
        'a new extension object': {'tests/fixture/Ext.al': 'tableextension 70010 "Fix Ext" extends "Probe Rec"\n{\n}\n'},
        'a new page extension': {'tests/fixture/PExt.al': 'pageextension 70011 "Fix PExt" extends "Probe Page"\n{\n}\n'},
        'a new permission set': {'tests/fixture/Perm.al': 'permissionset 70012 "Fix Perm"\n{\n}\n'},
        'a new file with an object and a subscriber': {'tests/fixture/Two.al': new_obj + ('codeunit 70013 "Fix Sub2"\n{\n    [EventSubscriber(ObjectType::Table, Database::"Probe Rec", \'OnAfterInsertEvent\', \'\', false, false)]\n'
                                                                                         '    local procedure S() begin end;\n}\n')},
        'a deleted file': {'tests/fixture/Fix.al': None},
        'a new file no object names': {'tests/fixture/x.xlf': '<xliff/>'},
        'a new file in .alpackages': {'tests/fixture/.alpackages/A.app': 'x'},
        'a new resource': {'tests/fixture/res/new.txt': 'x'},
        'a new Markdown file': {'tests/fixture/README.md': 'x'},
        'an id range removed': with_manifest(dict(manifest, idRanges=[])),
        'an id range edited': with_manifest(dict(manifest, idRanges=[{'from': 70000, 'to': 70008}])),
        'a dependency added': with_manifest(dict(wider, dependencies=[{'id': 'b', 'name': 'B', 'publisher': 'p', 'version': '1.0.0.0'}])),
        'the runtime changed': with_manifest(dict(wider, runtime='15.0')),
        'the version changed': with_manifest(dict(wider, version='2.0.0.0')),
        'the name changed': with_manifest(dict(wider, name='Other')),
        'a key added': with_manifest(dict(wider, features=['x'])),
        'an app.json that is not JSON': {'tests/fixture/app.json': '{ not json'},
    }
    for name, extra in near.items():
        r = make(dict({'tests/main/T5.al': user, 'tests/fixture/New.al': new_obj}, **extra), base)
        check('dependency app with %s: full run' % name, r['mode'] == 'full' and ('dependency-app' in r['reason_kinds']
              or name in ('a new object nobody uses', 'a new file no object names')), r.get('reasons') or r)
    r = make({'tests/fixture/Unused.al': 'codeunit 70005 "Fix Unused"\n{\n}\n'}, base)
    check('dependency app: a new object nobody uses stays a full run (no user)', r['mode'] == 'full' and 'no-user' in r['reason_kinds'], r)
    r = make({'tests/fixture/x.xlf': '<xliff/>', 'tests/main/T5.al': user, 'tests/fixture/New.al': new_obj}, base)
    check('dependency app: a new file no object names stays a full run (unnamed file)', 'unnamed-file' in r['reason_kinds'], r)
    r = make({'tests/fixture/New.al': new_obj, 'tests/main/T5.al': user,
              'tests/fixture/Fix.al': base['tests/fixture/Fix.al'].replace('Fix Helper', 'Fix Renamed')}, base)
    check('dependency app: a renamed object next to a new one stays a full run', r['mode'] == 'full', r.get('reasons') or r)



def session_cases():
    """A test codeunit may read what an earlier one left in the session (issue 3261): the earlier ones of its file, and the
    ones a `// select-tests: needs` line names, run too, also through several steps. 50004x: one file; 50043: marked."""
    def tc(cid, extra=''):
        return ('codeunit %d "Step %d"\n{\n    Subtype = Test;\n    [Test]\n    procedure A()\n%s    begin end;\n}\n'
                % (cid, cid, extra))
    base = dict(BASE_FILES)
    base['tests/main/Steps.al'] = tc(50040) + tc(50041) + tc(50042, '    var H: Codeunit "Probe Helper";\n')
    base['tests/main/Far.al'] = '// select-tests: needs 50042\n' + tc(50043, '    var C: Record "Far Rec";\n')
    base['tests/main/FarRec.al'] = 'table 50044 "Far Rec"\n{\n    fields { field(1; "No."; Integer) { } }\n}\n'
    base['tests/main/Further.al'] = '// select-tests: needs 50043\n' + tc(50045)
    r = make({'tests/main/FarRec.al': base['tests/main/FarRec.al'] + '// changed\n'}, base)
    check('session: a marked codeunit brings the named one and what that one needs, through several steps',
          r['mode'] == 'subset' and ids(r, 'tests/main') == [50040, 50041, 50042, 50043], r['reasons'] or ids(r, 'tests/main'))
    g = st.Git(make.repo)
    for text, want in (('50042', [50040, 50041, 50042]), ('50045', [50040, 50041, 50042, 50043, 50045]), ('50040', [50040])):
        r = st.given(g, 'HEAD', json.dumps({'tests/main': text}))
        got = [c['id'] for c in r['apps']['tests/main']['codeunits'] if not c.get('sentinel')]
        check('session: given %s runs %s' % (text, want), got == want, got)
    r = st.given(g, 'HEAD', '{"tests/onprem":"60010"}')
    entry = r['apps']['tests/main']
    check('session: the sentinel is a codeunit that needs no earlier one', len(entry['codeunits']) == 1, entry)


def real_repo_case(jobs):
    """On the real tree a new test file selects only itself. A change that makes every pull request a full run (a new test
    app or job the selection cannot handle) fails here, in its own pull request."""
    repo = str(HERE.parent.parent)
    app = 'tests/al-language'
    text = '\n'.join(st.Git(repo).read('HEAD', [f for f in st.Git(repo).files('HEAD') if f.endswith('.al')]).values())
    used = set(re.findall(r'(?im)^\s*codeunit\s+(\d+)', text))
    span = next(st.spans(j['range']) for j in jobs if j['key'] == app)
    cid = next(i for lo, hi in span for i in range(hi, lo - 1, -1) if str(i) not in used)
    env = dict(os.environ, GIT_INDEX_FILE=os.path.join(ROOT, 'real-index'))

    def g(*a, stdin=None):
        return subprocess.run(['git', '-C', repo, '-c', 'user.name=t', '-c', 'user.email=t@t', '-c', 'commit.gpgsign=false']
                              + list(a), check=True, capture_output=True, text=True, input=stdin, env=env).stdout.strip()
    blob = g('hash-object', '-w', '--stdin', stdin='codeunit %d "Selection Self Test"\n{\n    Subtype = Test;\n    [Test]\n'
             '    procedure A() begin end;\n}\n' % cid)
    g('read-tree', 'HEAD')
    g('update-index', '--add', '--cacheinfo', '100644,%s,%s/SelectionSelfTest.al' % (blob, app))
    head = g('commit-tree', g('write-tree'), '-p', 'HEAD', '-m', 'self test')
    r = st.select(st.Git(repo), 'HEAD', head)
    check('real repo: a new test file runs alone, no full run', r['mode'] == 'subset' and ids(r, app) == [cid]
          and all(e['sentinel'] for a, e in r['apps'].items() if a != app), r['reasons'] or {a: ids(r, a)[:5] for a in r['apps']})


def real_session_cases():
    """The codeunits of the real tree that read what an earlier one left, and every `// select-tests: needs` line."""
    repo = str(HERE.parent.parent)
    g = st.Git(repo)
    for app, want in (('tests/al-language-login-session', [81795, 81796, 81797]), ('tests/al-language', [96122, 96123])):
        r = st.given(g, 'HEAD', json.dumps({app: str(want[-1])}))
        got = [c['id'] for c in r['apps'].get(app, {}).get('codeunits', []) if not c.get('sentinel')]
        check('real repo: selecting %d also selects %s' % (want[-1], want[:-1]), got == want, got or r['reasons'])
    files = [f for f in g.files('HEAD') if f.startswith('tests/') and f.endswith('.al')
             and not st.MUST_NOT_COMPILE.match(f)]
    texts = g.read('HEAD', files)
    tests ={int(o.id): f for f in files for o in st.parse_al(f, texts[f]) if o.subtype == 'test' and o.tests and o.id}
    bad = []
    for f in files:
        here = [i for i, x in tests.items() if x == f]
        for d in st.marked_needs(texts[f]) if 'select-tests:' in texts[f] else ():
            if not here or d >= min(here) or d not in tests or tests[d].split('/')[1] != f.split('/')[1]:
                bad.append((f, d))
        if 'select-tests:' in texts[f] and not st.marked_needs(texts[f]):
            bad.append((f, 'line not readable'))
    check('real repo: every select-tests line names lower test codeunits of its app', not bad, bad)


def header_cases():
    """A header may have no space before a quoted name; the AL compiler accepts it."""
    for head in ('page 92951"LT Y49 Blob Shared Card"', 'page 92951 "LT Y49 Blob Shared Card"',
                 'pageextension 92952"LT Y49 Ext" extends "LT Y49 Blob Shared Card"'):
        m = st.declaration(head + '\n')
        got = m and (m.group(1), m.group(2), m.group(3))
        want = (head.split()[0], head.split()[1].split('"')[0], '"%s"' % head.split('"')[1])
        check('object header read: %s' % head, got == want, got)


def main():
    support_app_cases()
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

    # Corpus PR 2402 added an app whose only test codeunit has an #if inside a procedure; every pull request then ran everything.
    body_if = {k: v for k, v in BASE_FILES.items() if k != 'tests/onprem/O2.al'}
    body_if['tests/onprem/O1.al'] = ('codeunit 60010 "OnPrem Body If"\n{\n    Subtype = Test;\n    [Test]\n    procedure A()\n    begin\n'
                                     '#if BC28PLUS\n        Sleep(1);\n#else\n        Sleep(2);\n#endif\n    end;\n}\n')
    r = make(touch('tests/main/T1.al'), body_if)
    check('an #if inside a procedure does not stop a codeunit from being the sentinel', r['mode'] == 'subset'
          and sentinels(r, 'tests/onprem') == [60010] and ids(r, 'tests/onprem') == [], r)

    for what, text in (('every codeunit in #if', '#if BC29PLUS\ncodeunit 60010 A\n{\n    Subtype = Test;\n    [Test]\n    procedure A() begin end;\n}\n#endif\n'),
                       ('the declaration in #if, the body outside', '#if BC29PLUS\ncodeunit 60010 A\n#else\ncodeunit 60010 B\n#endif\n{\n    Subtype = Test;\n    [Test]\n    procedure A() begin end;\n}\n'),
                       ('every [Test] in #if', 'codeunit 60010 A\n{\n    Subtype = Test;\n#if BC29PLUS\n    [Test]\n    procedure A() begin end;\n#endif\n}\n')):
        files = {k: v for k, v in BASE_FILES.items() if k != 'tests/onprem/O2.al'}
        files['tests/onprem/O1.al'] = text
        r = make(touch('tests/main/T1.al'), files)
        check('an app with no sentinel (%s) runs whole, the other apps do not' % what, r['mode'] == 'subset'
              and ids(r, 'tests/onprem') == [60010] and not r['apps']['tests/onprem']['sentinel']
              and ids(r, 'tests/main') == [50010], r)

    after_if = dict(BASE_FILES)
    after_if['tests/onprem/O2.al'] = ('#if BC29PLUS\ncodeunit 60012 A\n{\n}\n#endif\n' + BASE_FILES['tests/onprem/O2.al'])
    r = make(touch('tests/main/T1.al'), after_if)
    check('a codeunit after a closed #if can be the sentinel', sentinels(r, 'tests/onprem') == [60011], r['apps'].get('tests/onprem'))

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
    check_only_cases()
    prepare_wiring_cases()
    given_cases()
    session_cases()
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
        'docs only': ({'README.md': '# changed\n', 'docs/a.md': 'x'}, 'no changed file in the test apps'),
        'empty diff': ({}, 'no changed files'),
        'orphan object': (touch('tests/main/Orphan.al'), 'effect is unknown'),
        'more than MAX_FILES': ({'tests/main/gen/T%d.al' % i: 'codeunit %d "G%d"\n{\n}\n' % (50100 + i, i)
                                 for i in range(st.MAX_FILES + 1)}, 'more than'),
    }
    nightly_cases()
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
    check('CI range edit alone: full run (nothing in the test apps changed)', r['mode'] == 'full'
          and any('no changed file in the test apps' in x for x in r['reasons']), r['reasons'])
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

    # a job with one row per test app (matrix: set:): one entry per row, and a row's range edit is a CI range edit
    sets = CI + ("""  test-sets:
    strategy:
      matrix:
        leg: ${{ fromJson(needs.prepare.outputs.matrix).include }}
        set:
          # a comment
          - name: One
            app: tests/one
            range: 70000..70009
            settings: "A=1"
          - name: Two
            app: tests/two
            range: 70010..70019
            settings: ""
    uses: ./.github/workflows/bc-leg.yml
    with:
      app_dirs: |
        tests/lib
      test_app_dirs:        ${{ matrix.set.app }}
      codeunit_range:       ${{ fromJson(needs.prepare.outputs.subset)[matrix.set.app] || matrix.set.range }}
""")
    rows = [(j['key'], j['test_app_dirs'], j['range'], j['app_dirs']) for j in st.parse_ci(sets) if j['job'] == 'test-sets']
    check('parse_ci: one entry per row of matrix: set:', rows == [
        ('tests/one', ['tests/one'], '70000..70009', ['tests/lib']), ('tests/two', ['tests/two'], '70010..70019', ['tests/lib'])], rows)
    check('CI range edit: the range of a row', st.ci_range_edit(sets, sets.replace('70010..70019', '70010..70029')) is True)
    check('no CI range edit: the settings of a row', st.ci_range_edit(sets, sets.replace('"A=1"', '"A=2"')) is False)
    check('no CI range edit: the app of a row', st.ci_range_edit(sets, sets.replace('tests/two', 'tests/six')) is False)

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

    # a new file whose path has a space: the base does not have it, so git answers "<rev>:<path> missing"
    new = {'tests/onprem/New File.al': ('codeunit 60012 "OnPrem New"\n{\n    Subtype = Test;\n    [Test]\n'
                                        '    procedure A() begin end;\n}\n')}
    try:
        r = make(new)
        check('a new file with a space in its path is read, and selects its own codeunit', r['mode'] == 'subset'
              and ids(r, 'tests/onprem') == [60012] and ids(r, 'tests/main') == [], r)
    except Exception as e:
        check('a new file with a space in its path is read, and selects its own codeunit', False, repr(e))

    header_cases()
    blind_cases()
    number_cases()
    ws_edit_cases()
    dependency_cases()
    real_repo_case(real)
    real_session_cases()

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
