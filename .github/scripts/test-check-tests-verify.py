#!/usr/bin/env python3
"""Self-test of check-tests-verify.py."""
import importlib.util
import sys
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
SPEC = importlib.util.spec_from_file_location("check_tests_verify", HERE / "check-tests-verify.py")
check = importlib.util.module_from_spec(SPEC)
sys.modules[SPEC.name] = check
SPEC.loader.exec_module(check)

OBSERVER = '''
codeunit 1 "Any Name"
{
    procedure Observe(N: Text) begin Got += N; end;
    procedure Expect(N: Text) begin Want += N; end;
    procedure Verify()
    begin
        if Got <> Want then
            Error('differs');
    end;
    var Got: Text; Want: Text;
}
'''


def findings(body, *others):
    """-> (names of unverified tests, names of tests without any assertion)."""
    test = 'codeunit 2 T\n{\n    Subtype = Test;\n    var Obs: Codeunit "Any Name";\n' + body + '\n}\n'
    files = [(f"{i}.al", "app", text) for i, text in enumerate((OBSERVER, test, *others))]
    unverified, silent, _, _, _ = check.check(files)
    return sorted(k[2] for k in unverified), sorted(k[2] for k in silent)


class Red(unittest.TestCase):
    def assert_unverified(self, body, *others):
        self.assertEqual(findings(body, *others)[0], ["A"])

    def test_no_verify(self):
        self.assert_unverified("[Test] procedure A() begin Obs.Expect('x'); end;")

    def test_verify_in_one_branch_helper_only(self):
        self.assert_unverified('''
            [Test] procedure A()
            begin
                Obs.Expect('x');
                if Format(1) = '1' then Check() else Skip();
            end;
            local procedure Check() begin Obs.Verify(); end;
            local procedure Skip() begin end;''')

    def test_expect_after_verify(self):
        self.assert_unverified("[Test] procedure A() begin Obs.Verify(); Obs.Expect('x'); end;")

    def test_exit_before_verify(self):
        self.assert_unverified('''
            [Test] procedure A()
            begin
                Obs.Expect('x');
                if Format(1) = '1' then
                    exit;
                Obs.Verify();
            end;''')

    def test_expect_in_another_object(self):
        helper = '''codeunit 3 Helper
        { procedure Fill(var O: Codeunit "Any Name") begin O.Expect('x'); end; }'''
        self.assert_unverified("[Test] procedure A() var H: Codeunit Helper; begin H.Fill(Obs); end;", helper)

    def test_case_arm_without_verify(self):
        self.assert_unverified('''
            [Test] procedure A()
            begin
                Obs.Expect('x');
                case Format(1) of
                    '1': Obs.Verify;
                    '2': ;
                end;
            end;''')


class Green(unittest.TestCase):
    def assert_verified(self, body, *others):
        self.assertEqual(findings(body, *others), ([], []))

    def test_verify_in_a_shared_go(self):
        self.assert_verified('''
            [Test] procedure A() begin Obs.Expect('x'); Go(); end;
            local procedure Go() begin Obs.Observe('x'); Obs.Verify(); end;''')

    def test_verify_in_another_object(self):
        helper = '''codeunit 3 Helper
        { procedure Done(var O: Codeunit "Any Name") begin O.Verify(); end; }'''
        self.assert_verified(
            "[Test] procedure A() var H: Codeunit Helper; begin Obs.Expect('x'); H.Done(Obs); end;", helper)

    def test_wrapper_codeunit(self):
        wrapper = '''codeunit 3 Wrap
        {
            var O: Codeunit "Any Name";
            procedure Expect(N: Text) begin O.Expect(N); end;
            procedure Verify() begin O.Verify(); end;
        }'''
        self.assert_verified(
            "[Test] procedure A() var W: Codeunit Wrap; begin W.Expect('x'); W.Verify(); end;", wrapper)

    def test_preprocessor_branches(self):
        self.assert_verified('''
            [Test] procedure A()
            begin
                Obs.Expect('x');
#if not CLEAN
                Obs.Verify();
#else
                Obs.Verify();
#endif
            end;''')

    def test_words_in_comments_and_strings(self):
        self.assert_verified('''
            [Test] procedure A() begin
                // Obs.Expect('x');
                Error('Obs.Expect(begin');
            end;''')


class Silent(unittest.TestCase):
    def test_no_assertion_is_a_warning(self):
        self.assertEqual(findings("[Test] procedure A() begin Obs.Observe('x'); end;"), ([], ["A"]))

    def test_assertions(self):
        self.assertEqual(findings('''
            [Test] procedure A() begin asserterror Obs.Observe('x'); end;
            [Test] procedure B() begin Helper(); end;
            local procedure Helper() var R: Record X; begin R.TestField(Y); end;
            [Test] [HandlerFunctions('H')] procedure C() begin end;
            [MessageHandler] procedure H(M: Text[1024]) begin Error(M); end;'''), ([], []))


class EmptyTestCodeunit(unittest.TestCase):
    def test_a_test_codeunit_without_a_test(self):
        source = '''
            codeunit 2 "Empty" { Subtype = Test; TestPermissions = Disabled; }
            codeunit 3 "Has One" { Subtype = Test; [Test] procedure A() begin end; }
            codeunit 4 "Plain" { procedure B() begin end; }
            codeunit 5 "Data Driven" { Subtype = Test; [TestDataSource(6, 'Set')] procedure C() begin end; }
            codeunit 75020 "LT X Iso None" { Subtype = Test; }'''
        self.assertEqual({name for _, _, name in check.check([("a.al", "app", source)])[4]}, {"Empty"})


if __name__ == "__main__":
    unittest.main()
