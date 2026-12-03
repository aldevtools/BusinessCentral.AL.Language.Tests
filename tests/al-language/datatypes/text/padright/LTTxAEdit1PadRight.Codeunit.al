// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained codeunit 70010
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Text.PadLeft, PadRight, Replace, Remove, Substring on variables and literals, including out-of-range arguments.
// BC versions: 29 (27 and 28 by CI)

codeunit 56962 "LT TxA Edit 1 PadRight"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure L(Value: Text): Text
    begin
        exit(Value);
    end;

    [Test]
    procedure PadRight_Basic()
    var
        Observer: Codeunit "Probe Observer";
        T: Text;
        E: Text;
    begin
        T := 'abc';
        Observer.Observe('pr_6', T.PadRight(6) + '|');
        Observer.Observe('pr_6_x', T.PadRight(6, 'x'));
        Observer.Observe('pr_3_x', T.PadRight(3, 'x'));
        Observer.Observe('pr_2_x', T.PadRight(2, 'x'));
        Observer.Observe('pr_0_x', T.PadRight(0, 'x'));
        Observer.Observe('pr_1_x', T.PadRight(1, 'x'));
        Observer.Observe('pr_4_x', T.PadRight(4, 'x'));
        Observer.Observe('pr_empty_3', E.PadRight(3, '*'));
        Observer.Observe('pr_empty_0', E.PadRight(0, '*') + '|');
        Observer.Observe('pr_lit', 'ab'.PadRight(5, '-'));
        Observer.Observe('pr_lit_empty', ''.PadRight(2, '-'));
        Observer.Observe('pr_lit_len', Format(StrLen('ab'.PadRight(5))));
        Observer.Observe('pr_uml', L('ä').PadRight(3, 'ö'));
        Observer.Observe('pr_len_1000', Format(StrLen(L('a').PadRight(1000, 'z'))));
        Observer.Observe('pr_len_10000', Format(StrLen(L('a').PadRight(10000, 'z'))));
        asserterror Observer.Observe('pr_neg', T.PadRight(-1, 'x'));
        Observer.ObserveError('pr_neg_err');
        asserterror Observer.Observe('pr_neg5', T.PadRight(-5));
        Observer.ObserveError('pr_neg5_err');
        Observer.Expect('pr_6', 'abc   |');
        Observer.Expect('pr_6_x', 'abcxxx');
        Observer.Expect('pr_3_x', 'abc');
        Observer.Expect('pr_2_x', 'abc');
        Observer.Expect('pr_0_x', 'abc');
        Observer.Expect('pr_1_x', 'abc');
        Observer.Expect('pr_4_x', 'abcx');
        Observer.Expect('pr_empty_3', '***');
        Observer.Expect('pr_empty_0', '|');
        Observer.Expect('pr_lit', 'ab---');
        Observer.Expect('pr_lit_empty', '--');
        Observer.Expect('pr_lit_len', '5');
        Observer.Expect('pr_uml', 'äöö');
        Observer.Expect('pr_len_1000', '1000');
        Observer.Expect('pr_len_10000', '10000');
        Observer.Expect('pr_neg_err|text', 'totalWidth (''-1'') must be a non-negative value. (Parameter ''totalWidth'')\Actual value was -1.');
        Observer.Expect('pr_neg_err|code', 'ArgumentOutOfRange');
        Observer.Expect('pr_neg5_err|text', 'totalWidth (''-5'') must be a non-negative value. (Parameter ''totalWidth'')\Actual value was -5.');
        Observer.Expect('pr_neg5_err|code', 'ArgumentOutOfRange');
        Observer.Verify();
    end;
}
