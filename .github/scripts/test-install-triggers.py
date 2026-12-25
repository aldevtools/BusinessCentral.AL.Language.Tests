#!/usr/bin/env python3
import importlib.util, sys, tempfile
from pathlib import Path

spec = importlib.util.spec_from_file_location('chk', Path(__file__).with_name('check-install-triggers.py'))
chk = importlib.util.module_from_spec(spec)
spec.loader.exec_module(chk)

with tempfile.TemporaryDirectory() as d:
    root = Path(d).resolve()
    app = root / 'tests' / 'app1'
    (app / 'area').mkdir(parents=True)
    (app / 'app.json').write_text('{}')
    (app / 'a.al').write_text('codeunit 1 "A"\n{\n    Subtype = Install;\n}\n')
    (app / 'b.al').write_text('codeunit 2 "B"\n{\n    Subtype = Test;\n}\n')
    (app / 'area' / 'c.al').write_text('table 9 "T" { }\ncodeunit 3 "C"\n{\n    subtype = upgrade;\n}\n')
    keys = lambda bad: [k for _, k in bad]
    assert keys(chk.find(root, set())) == ['tests/app1 codeunit 1', 'tests/app1 codeunit 3'], chk.find(root, set())
    assert keys(chk.find(root, {'tests/app1 codeunit 1'})) == ['tests/app1 codeunit 3']
    # the key names the object: moving the file inside its app keeps it allowed
    (app / 'a.al').rename(app / 'area' / 'moved.al')
    assert keys(chk.find(root, {'tests/app1 codeunit 1', 'tests/app1 codeunit 3'})) == []
    # a second install codeunit in an allowed file needs its own key
    (app / 'area' / 'moved.al').write_text('codeunit 1 "A"\n{\n    Subtype = Install;\n}\ncodeunit 4 "D"\n{\n    Subtype = Install;\n}\n')
    assert keys(chk.find(root, {'tests/app1 codeunit 1', 'tests/app1 codeunit 3'})) == ['tests/app1 codeunit 4']
    # the same id in another app is another object
    other = root / 'tests' / 'app2'
    other.mkdir()
    (other / 'app.json').write_text('{}')
    (other / 'e.al').write_text('codeunit 1 "E"\n{\n    Subtype = Install;\n}\n')
    assert 'tests/app2 codeunit 1' in keys(chk.find(root, {'tests/app1 codeunit 1'}))
    # a Subtype line without a codeunit header above it is reported, never skipped
    (other / 'e.al').write_text('    Subtype = Install;\n')
    assert (('tests/app2/e.al', None)) in chk.find(root, set())
with tempfile.TemporaryDirectory() as d:
    root = Path(d).resolve()
    app = root / 'tests' / 'app1'
    app.mkdir(parents=True)
    (app / 'app.json').write_text('{}')
    sub = '    [EventSubscriber(ObjectType::Codeunit, %s, %s, \'\', false, false)]\n    local procedure P()\n    begin\n    end;\n'
    names = ['Codeunit::"Extension Triggers"', 'codeunit::system.environment.configuration."Extension Triggers"', '2000000008']
    for n, pub in enumerate(names):
        (app / ('s%d.al' % n)).write_text('codeunit %d "S"\n{\n%s%s}\n' % (10 + n, sub % (pub, "'OnInstallAppPerCompany'"), sub % (pub, 'OnUpgradeAppPerDatabase')))
    # another publisher and a commented-out attribute are not install subscribers
    (app / 'o.al').write_text('codeunit 20 "O"\n{\n' + sub % ('Codeunit::"Company Triggers"', "'OnCompanyOpenCompleted'") + '//' + (sub % (names[0], "'OnInstallAppPerCompany'")).lstrip() + '}\n')
    keys = [k for _, k in chk.find_subscribers(root, set())]
    assert keys == ['tests/app1 codeunit %d' % i for i in (10, 11, 12)], keys
    assert [k for _, k in chk.find_subscribers(root, {'tests/app1 codeunit 10', 'tests/app1 codeunit 11'})] == ['tests/app1 codeunit 12']
    assert chk.find(root, set()) == []
    # a codeunit that is allowed without triggers: a procedure and OnRun are fine, an install or upgrade trigger is reported, also after a line that starts
    # like an object, and never for the next object of the file. An install event subscriber of it is reported by find_subscribers.
    quiet = {'tests/app1 codeunit 5'}
    code = 'codeunit 5 "F"\n{\n    Subtype = Install;\n\n    trigger OnRun()\n    begin\nPage.Run(1);\n    end;\n%s}\n'
    last = 'codeunit 6 "G"\n{\n    trigger OnInstallAppPerCompany()\n    begin\n    end;\n}\n'
    (app / 'f.al').write_text(code % '' + last)
    assert [k for _, k in chk.find_triggers(root, quiet)] == [], chk.find_triggers(root, quiet)
    for name in ('OnInstallAppPerCompany', 'OnInstallAppPerDatabase', 'OnUpgradePerCompany', 'oncheckpreconditionsperdatabase', 'OnValidateUpgradePerCompany'):
        (app / 'f.al').write_text(code % ('\n    trigger %s()\n    begin\n    end;\n' % name) + last)
        assert [k for _, k in chk.find_triggers(root, quiet)] == ['tests/app1 codeunit 5'], name
# one key stands in one list only
assert not chk.ALLOWED_WITHOUT_TRIGGERS & (chk.ALLOWED | chk.ALLOWED_SUBSCRIBERS)
print('self-test OK')
