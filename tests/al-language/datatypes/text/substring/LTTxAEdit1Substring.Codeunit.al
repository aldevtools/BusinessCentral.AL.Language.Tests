// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained codeunit 70010
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Text.PadLeft, PadRight, Replace, Remove, Substring on variables and literals, including out-of-range arguments.
// BC versions: 29 (27 and 28 by CI)

codeunit 56961 "LT TxA Edit 1 Substring"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Substring_OneArg()
    var
        Observer: Codeunit "Probe Observer";
        T: Text;
        E: Text;
    begin
        T := 'abcdef';
        Observer.Observe('ss_1', T.Substring(1));
        Observer.Observe('ss_2', T.Substring(2));
        Observer.Observe('ss_6', T.Substring(6));
        Observer.Observe('ss_7', T.Substring(7) + '|');
        Observer.Observe('ss_7_err', 'no error');
        asserterror Observer.Observe('ss_8', T.Substring(8));
        Observer.ObserveError('ss_8_err');
        asserterror Observer.Observe('ss_0', T.Substring(0));
        Observer.ObserveError('ss_0_err');
        asserterror Observer.Observe('ss_neg', T.Substring(-1));
        Observer.ObserveError('ss_neg_err');
        Observer.Observe('ss_empty_1', E.Substring(1) + '|');
        Observer.Observe('ss_empty_1_err', 'no error');
        asserterror Observer.Observe('ss_empty_0', E.Substring(0));
        Observer.ObserveError('ss_empty_0_err');
        Observer.Observe('ss_lit', 'hello'.Substring(3));
        Observer.Observe('ss_lit_6', 'hello'.Substring(6) + '|');
        Observer.Observe('ss_lit_6_err', 'no error');
        Observer.Expect('ss_1', 'abcdef');
        Observer.Expect('ss_2', 'bcdef');
        Observer.Expect('ss_6', 'f');
        Observer.Expect('ss_7', '|');
        Observer.Expect('ss_7_err', 'no error');
        Observer.Expect('ss_8_err|text', 'startIndex cannot be larger than length of string. (Parameter ''startIndex'')');
        Observer.Expect('ss_8_err|code', 'ArgumentOutOfRange');
        Observer.Expect('ss_0_err|text', 'startIndex (''-1'') must be a non-negative value. (Parameter ''startIndex'')\Actual value was -1.');
        Observer.Expect('ss_0_err|code', 'ArgumentOutOfRange');
        Observer.Expect('ss_neg_err|text', 'startIndex (''-2'') must be a non-negative value. (Parameter ''startIndex'')\Actual value was -2.');
        Observer.Expect('ss_neg_err|code', 'ArgumentOutOfRange');
        Observer.Expect('ss_empty_1', '|');
        Observer.Expect('ss_empty_1_err', 'no error');
        Observer.Expect('ss_empty_0_err|text', 'startIndex (''-1'') must be a non-negative value. (Parameter ''startIndex'')\Actual value was -1.');
        Observer.Expect('ss_empty_0_err|code', 'ArgumentOutOfRange');
        Observer.Expect('ss_lit', 'llo');
        Observer.Expect('ss_lit_6', '|');
        Observer.Expect('ss_lit_6_err', 'no error');
        Observer.Verify();
    end;

    [Test]
    procedure Substring_TwoArgs()
    var
        Observer: Codeunit "Probe Observer";
        T: Text;
        E: Text;
    begin
        T := 'abcdef';
        Observer.Observe('ss_1_1', T.Substring(1, 1));
        Observer.Observe('ss_1_6', T.Substring(1, 6));
        Observer.Observe('ss_2_3', T.Substring(2, 3));
        Observer.Observe('ss_6_1', T.Substring(6, 1));
        Observer.Observe('ss_3_0', T.Substring(3, 0) + '|');
        Observer.Observe('ss_6_0', T.Substring(6, 0) + '|');
        Observer.Observe('ss_7_0', T.Substring(7, 0));
        Observer.Observe('ss_7_0_err', 'no error');
        Observer.Observe('ss_1_7', T.Substring(1, 7));
        Observer.Observe('ss_1_7_err', 'no error');
        Observer.Observe('ss_4_4', T.Substring(4, 4));
        Observer.Observe('ss_4_4_err', 'no error');
        asserterror Observer.Observe('ss_0_1', T.Substring(0, 1));
        Observer.ObserveError('ss_0_1_err');
        asserterror Observer.Observe('ss_neg_1', T.Substring(-1, 1));
        Observer.ObserveError('ss_neg_1_err');
        asserterror Observer.Observe('ss_2_neg', T.Substring(2, -1));
        Observer.ObserveError('ss_2_neg_err');
        Observer.Observe('ss_empty_1_0', E.Substring(1, 0));
        Observer.Observe('ss_empty_1_0_err', 'no error');
        Observer.Observe('ss_empty_1_1', E.Substring(1, 1));
        Observer.Observe('ss_empty_1_1_err', 'no error');
        Observer.Observe('ss_lit', 'hello'.Substring(2, 3));
        Observer.Observe('ss_lit_err', 'hello'.Substring(2, 5));
        Observer.Observe('ss_lit_err_err', 'no error');
        Observer.Observe('ss_uml', 'Straße'.Substring(5, 2));
        Observer.Expect('ss_1_1', 'a');
        Observer.Expect('ss_1_6', 'abcdef');
        Observer.Expect('ss_2_3', 'bcd');
        Observer.Expect('ss_6_1', 'f');
        Observer.Expect('ss_3_0', '|');
        Observer.Expect('ss_6_0', '|');
        Observer.Expect('ss_7_0', '');
        Observer.Expect('ss_7_0_err', 'no error');
        Observer.Expect('ss_1_7', 'abcdef');
        Observer.Expect('ss_1_7_err', 'no error');
        Observer.Expect('ss_4_4', 'def');
        Observer.Expect('ss_4_4_err', 'no error');
        Observer.Expect('ss_0_1_err|text', 'startIndex (''-1'') must be a non-negative value. (Parameter ''startIndex'')\Actual value was -1.');
        Observer.Expect('ss_0_1_err|code', 'ArgumentOutOfRange');
        Observer.Expect('ss_neg_1_err|text', 'startIndex (''-2'') must be a non-negative value. (Parameter ''startIndex'')\Actual value was -2.');
        Observer.Expect('ss_neg_1_err|code', 'ArgumentOutOfRange');
        Observer.Expect('ss_2_neg_err|text', 'length (''-1'') must be a non-negative value. (Parameter ''length'')\Actual value was -1.');
        Observer.Expect('ss_2_neg_err|code', 'ArgumentOutOfRange');
        Observer.Expect('ss_empty_1_0', '');
        Observer.Expect('ss_empty_1_0_err', 'no error');
        Observer.Expect('ss_empty_1_1', '');
        Observer.Expect('ss_empty_1_1_err', 'no error');
        Observer.Expect('ss_lit', 'ell');
        Observer.Expect('ss_lit_err', 'ello');
        Observer.Expect('ss_lit_err_err', 'no error');
        Observer.Expect('ss_uml', 'ße');
        Observer.Verify();
    end;
}
