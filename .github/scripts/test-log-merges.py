#!/usr/bin/env python3
"""Self-test for check-log-merges.py, and the run of it over the change against origin/master.

ci.yml runs every `.github/scripts/test-*.py`, so the check gates without a workflow edit. The
synthetic cases run first: a check that stopped parsing AL would report "0 findings" on the real
change for the wrong reason. About a second, no network. The run over the real change is skipped
when the checkout has no origin/master to compare with.
"""
import importlib.util
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("clm", HERE / "check-log-merges.py")
clm = importlib.util.module_from_spec(spec)
spec.loader.exec_module(clm)

LOG = """codeunit 1 "Priv Log"
{
    SingleInstance = true;
    var
        Lines: Text;
    procedure Add(Line: Text)
    begin
        Lines += Line + '; ';
    end;
    procedure Take(): Text
    begin
        exit(Lines);
    end;
}
"""
TESTS_OLD = """codeunit 2 "Priv Tests"
{
    Subtype = Test;
    var
        Log: Codeunit "Priv Log";
    [Test]
    procedure A()
    begin
        Log.Add('x');
    end;
}
"""
TESTS_NEW = """codeunit 2 "Priv Tests"
{
    Subtype = Test;
    var
        Log: Codeunit "SH Trace";
    [Test]
    procedure A()
    begin
        Log.Reset();
        Log.SetSeparator('; ', false);
        Log.Add('x');
    end;
    [Test]
    procedure B_Read()
    begin
        Observer.Observe('log', Log.Take());
    end;
}
"""
failures = []


def expect(name, findings, needle):
    hit = any(needle in f for f in findings)
    if needle is None:
        hit = not findings
    if not hit:
        failures.append(f'{name}: wanted {needle!r}, got {findings}')


def run(old, new):
    return clm.check(old, new)


# clean conversion: separator set, Reset present, the reader does not reset
expect('clean', run({'a.al': LOG + TESTS_OLD}, {'a.al': TESTS_NEW}), None)
# separator missing
expect('separator', run({'a.al': LOG + TESTS_OLD}, {'a.al': TESTS_NEW.replace("        Log.SetSeparator('; ', false);\n", '')}),
       "no SetSeparator('; ', false)")
# the default format needs nothing
expect('default format', run({'a.al': LOG.replace("'; '", "';'") + TESTS_OLD},
                             {'a.al': TESTS_NEW.replace("        Log.SetSeparator('; ', false);\n", '')}), None)
# separator between the lines
between = LOG.replace("Lines += Line + '; ';", "if Lines <> '' then\n            Lines += ' | ';\n        Lines += Line;")
expect('between', run({'a.al': between + TESTS_OLD}, {'a.al': TESTS_NEW}), "SetSeparator(' | ', true)")
# a cut text
expect('limit', run({'a.al': LOG.replace('Lines: Text;', 'Lines: Text[250];') + TESTS_OLD}, {'a.al': TESTS_NEW}), 'cuts its text')
# no Reset in a test codeunit that binds the trace
expect('no reset', run({'a.al': LOG + TESTS_OLD},
                       {'a.al': TESTS_NEW.replace('        Log.Reset();\n', '')}), 'never calls Reset()')
# a reader that resets
expect('reader reset', run({'a.al': LOG + TESTS_OLD},
                           {'a.al': TESTS_NEW.replace("    begin\n        Observer.Observe('log', Log.Take());",
                                                      "    begin\n        Log.Reset();\n        Observer.Observe('log', Log.Take());")}),
       'B_Read reads what the test before it left')
# a table replaced by a copy in a test that is about first use
TAB = 'table 3 "Row"\n{\n}\n'
T_OLD = TAB + 'codeunit 4 "T"\n{\n    Subtype = Test;\n    // the first write of a table in the session asks for the setup\n}\n'
T_NEW = 'codeunit 4 "T"\n{\n    Subtype = Test;\n    // the first write of a table in the session asks for the setup\n}\n'
expect('identity', run({'t.al': T_OLD}, {'t.al': T_NEW}), 'observes the object itself')
# the Global Triggers setup of a table is asked once per table and session: a table the test observes is never replaced
T_GT_OLD = TAB + 'codeunit 4 "T"\n{\n    Subtype = Test;\n    // the Global Triggers setup of the table\n}\n'
T_GT_NEW = 'codeunit 4 "T"\n{\n    Subtype = Test;\n    // the Global Triggers setup of the table\n}\n'
expect('identity: global triggers', run({'t.al': T_GT_OLD}, {'t.al': T_GT_NEW}), 'observes the object itself')
expect('identity not asked', run({'t.al': T_OLD.replace('first write', 'write')}, {'t.al': T_NEW.replace('first write', 'write')}), None)
# a report extension is never merged
expect('report extension', run({'r.al': 'reportextension 5 "E" extends "R"\n{\n}\n'}, {}), 'report extension "E" removed')
# the log of a file that the change does not touch is not looked at
expect('unchanged', clm.check({'a.al': LOG + TESTS_OLD}, {'a.al': TESTS_NEW}, set()), None)

if failures:
    print('\n'.join(failures))
    sys.exit(1)
print('check-log-merges self-test: ok')

# the change itself
base = (clm.git('merge-base', 'HEAD', 'origin/master') or '').strip()
if not base:
    print('no origin/master: the change is not checked')
    sys.exit(0)
sys.exit(clm.main(['check-log-merges.py', base]))
