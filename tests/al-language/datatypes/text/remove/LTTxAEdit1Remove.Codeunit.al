// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained codeunit 70010
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Text.PadLeft, PadRight, Replace, Remove, Substring on variables and literals, including out-of-range arguments.
// BC versions: 29 (27 and 28 by CI)

codeunit 56960 "LT TxA Edit 1 Remove"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Remove_OneArg()
    var
        Observer: Codeunit "Probe Observer";
        T: Text;
        E: Text;
    begin
        T := 'abcdef';
        Observer.Observe('rm_1', T.Remove(1) + '|');
        Observer.Observe('rm_2', T.Remove(2));
        Observer.Observe('rm_6', T.Remove(6));
        Observer.Observe('rm_3', T.Remove(3));
        Observer.Observe('rm_7', T.Remove(7));
        Observer.Observe('rm_7_err', 'no error');
        asserterror Observer.Observe('rm_8', T.Remove(8));
        Observer.ObserveError('rm_8_err');
        asserterror Observer.Observe('rm_0', T.Remove(0));
        Observer.ObserveError('rm_0_err');
        asserterror Observer.Observe('rm_neg', T.Remove(-1));
        Observer.ObserveError('rm_neg_err');
        Observer.Observe('rm_empty_1', E.Remove(1));
        Observer.Observe('rm_empty_1_err', 'no error');
        asserterror Observer.Observe('rm_empty_0', E.Remove(0));
        Observer.ObserveError('rm_empty_0_err');
        Observer.Observe('rm_lit', 'hello'.Remove(3));
        Observer.Observe('rm_lit_6', 'hello'.Remove(6));
        Observer.Observe('rm_lit_6_err', 'no error');
        Observer.Expect('rm_1', '|');
        Observer.Expect('rm_2', 'a');
        Observer.Expect('rm_6', 'abcde');
        Observer.Expect('rm_3', 'ab');
        Observer.Expect('rm_7', 'abcdef');
        Observer.Expect('rm_7_err', 'no error');
        Observer.Expect('rm_8_err|text', 'startIndex cannot be larger than length of string. (Parameter ''startIndex'')');
        Observer.Expect('rm_8_err|code', 'ArgumentOutOfRange');
        Observer.Expect('rm_0_err|text', 'StartIndex cannot be less than 1. (Parameter ''startIndex'')');
        Observer.Expect('rm_0_err|code', 'ArgumentOutOfRange');
        Observer.Expect('rm_neg_err|text', 'StartIndex cannot be less than 1. (Parameter ''startIndex'')');
        Observer.Expect('rm_neg_err|code', 'ArgumentOutOfRange');
        Observer.Expect('rm_empty_1', '');
        Observer.Expect('rm_empty_1_err', 'no error');
        Observer.Expect('rm_empty_0_err|text', 'StartIndex cannot be less than 1. (Parameter ''startIndex'')');
        Observer.Expect('rm_empty_0_err|code', 'ArgumentOutOfRange');
        Observer.Expect('rm_lit', 'he');
        Observer.Expect('rm_lit_6', 'hello');
        Observer.Expect('rm_lit_6_err', 'no error');
        Observer.Verify();
    end;

    [Test]
    procedure Remove_TwoArgs()
    var
        Observer: Codeunit "Probe Observer";
        T: Text;
        E: Text;
    begin
        T := 'abcdef';
        Observer.Observe('rm_1_1', T.Remove(1, 1));
        Observer.Observe('rm_1_6', T.Remove(1, 6) + '|');
        Observer.Observe('rm_2_3', T.Remove(2, 3));
        Observer.Observe('rm_6_1', T.Remove(6, 1));
        Observer.Observe('rm_3_0', T.Remove(3, 0));
        Observer.Observe('rm_1_0', T.Remove(1, 0));
        Observer.Observe('rm_6_0', T.Remove(6, 0));
        Observer.Observe('rm_7_0', T.Remove(7, 0));
        Observer.Observe('rm_7_0_err', 'no error');
        asserterror Observer.Observe('rm_1_7', T.Remove(1, 7));
        Observer.ObserveError('rm_1_7_err');
        asserterror Observer.Observe('rm_4_4', T.Remove(4, 4));
        Observer.ObserveError('rm_4_4_err');
        asserterror Observer.Observe('rm_6_2', T.Remove(6, 2));
        Observer.ObserveError('rm_6_2_err');
        asserterror Observer.Observe('rm_0_1', T.Remove(0, 1));
        Observer.ObserveError('rm_0_1_err');
        asserterror Observer.Observe('rm_neg_1', T.Remove(-1, 1));
        Observer.ObserveError('rm_neg_1_err');
        asserterror Observer.Observe('rm_2_neg', T.Remove(2, -1));
        Observer.ObserveError('rm_2_neg_err');
        Observer.Observe('rm_empty_1_0', E.Remove(1, 0));
        Observer.Observe('rm_empty_1_0_err', 'no error');
        asserterror Observer.Observe('rm_empty_1_1', E.Remove(1, 1));
        Observer.ObserveError('rm_empty_1_1_err');
        Observer.Observe('rm_lit', 'hello'.Remove(2, 3));
        asserterror Observer.Observe('rm_lit_err', 'hello'.Remove(2, 5));
        Observer.ObserveError('rm_lit_err_err');
        Observer.Expect('rm_1_1', 'bcdef');
        Observer.Expect('rm_1_6', '|');
        Observer.Expect('rm_2_3', 'aef');
        Observer.Expect('rm_6_1', 'abcde');
        Observer.Expect('rm_3_0', 'abcdef');
        Observer.Expect('rm_1_0', 'abcdef');
        Observer.Expect('rm_6_0', 'abcdef');
        Observer.Expect('rm_7_0', 'abcdef');
        Observer.Expect('rm_7_0_err', 'no error');
        Observer.Expect('rm_1_7_err|text', 'count (''7'') must be less than or equal to ''6''. (Parameter ''count'')\Actual value was 7.');
        Observer.Expect('rm_1_7_err|code', 'ArgumentOutOfRange');
        Observer.Expect('rm_4_4_err|text', 'count (''4'') must be less than or equal to ''3''. (Parameter ''count'')\Actual value was 4.');
        Observer.Expect('rm_4_4_err|code', 'ArgumentOutOfRange');
        Observer.Expect('rm_6_2_err|text', 'count (''2'') must be less than or equal to ''1''. (Parameter ''count'')\Actual value was 2.');
        Observer.Expect('rm_6_2_err|code', 'ArgumentOutOfRange');
        Observer.Expect('rm_0_1_err|text', 'startIndex (''-1'') must be a non-negative value. (Parameter ''startIndex'')\Actual value was -1.');
        Observer.Expect('rm_0_1_err|code', 'ArgumentOutOfRange');
        Observer.Expect('rm_neg_1_err|text', 'startIndex (''-2'') must be a non-negative value. (Parameter ''startIndex'')\Actual value was -2.');
        Observer.Expect('rm_neg_1_err|code', 'ArgumentOutOfRange');
        Observer.Expect('rm_2_neg_err|text', 'count (''-1'') must be a non-negative value. (Parameter ''count'')\Actual value was -1.');
        Observer.Expect('rm_2_neg_err|code', 'ArgumentOutOfRange');
        Observer.Expect('rm_empty_1_0', '');
        Observer.Expect('rm_empty_1_0_err', 'no error');
        Observer.Expect('rm_empty_1_1_err|text', 'count (''1'') must be less than or equal to ''0''. (Parameter ''count'')\Actual value was 1.');
        Observer.Expect('rm_empty_1_1_err|code', 'ArgumentOutOfRange');
        Observer.Expect('rm_lit', 'ho');
        Observer.Expect('rm_lit_err_err|text', 'count (''5'') must be less than or equal to ''4''. (Parameter ''count'')\Actual value was 5.');
        Observer.Expect('rm_lit_err_err|code', 'ArgumentOutOfRange');
        Observer.Verify();
    end;
}
