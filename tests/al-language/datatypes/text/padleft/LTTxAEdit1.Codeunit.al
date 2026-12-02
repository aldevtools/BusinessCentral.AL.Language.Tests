// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained codeunit 70010
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Text.PadLeft, PadRight, Replace, Remove, Substring on variables and literals, including out-of-range arguments.
// BC versions: 29 (27 and 28 by CI)

codeunit 70010 "LT TxA Edit 1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure L(Value: Text): Text
    begin
        exit(Value);
    end;

    [Test]
    procedure PadLeft_Basic()
    var
        Observer: Codeunit "Probe Observer";
        T: Text;
        E: Text;
    begin
        T := 'abc';
        Observer.Observe('pl_6', T.PadLeft(6) + '|');
        Observer.Observe('pl_6_x', T.PadLeft(6, 'x'));
        Observer.Observe('pl_3_x', T.PadLeft(3, 'x'));
        Observer.Observe('pl_2_x', T.PadLeft(2, 'x'));
        Observer.Observe('pl_0_x', T.PadLeft(0, 'x'));
        Observer.Observe('pl_1_x', T.PadLeft(1, 'x'));
        Observer.Observe('pl_4_x', T.PadLeft(4, 'x'));
        Observer.Observe('pl_empty_3', E.PadLeft(3, '*'));
        Observer.Observe('pl_empty_0', E.PadLeft(0, '*') + '|');
        Observer.Observe('pl_lit', 'ab'.PadLeft(5, '-'));
        Observer.Observe('pl_lit_empty', ''.PadLeft(2, '-'));
        Observer.Observe('pl_lit_zero_char', Format(StrLen('ab'.PadLeft(5))));
        Observer.Observe('pl_uml', L('ä').PadLeft(3, 'ö'));
        Observer.Observe('pl_len_1000', Format(StrLen(L('a').PadLeft(1000, 'z'))));
        Observer.Observe('pl_len_10000', Format(StrLen(L('a').PadLeft(10000, 'z'))));
        asserterror Observer.Observe('pl_neg', T.PadLeft(-1, 'x'));
        Observer.ObserveError('pl_neg_err');
        asserterror Observer.Observe('pl_neg5', T.PadLeft(-5));
        Observer.ObserveError('pl_neg5_err');
        Observer.Expect('pl_6', '   abc|');
        Observer.Expect('pl_6_x', 'xxxabc');
        Observer.Expect('pl_3_x', 'abc');
        Observer.Expect('pl_2_x', 'abc');
        Observer.Expect('pl_0_x', 'abc');
        Observer.Expect('pl_1_x', 'abc');
        Observer.Expect('pl_4_x', 'xabc');
        Observer.Expect('pl_empty_3', '***');
        Observer.Expect('pl_empty_0', '|');
        Observer.Expect('pl_lit', '---ab');
        Observer.Expect('pl_lit_empty', '--');
        Observer.Expect('pl_lit_zero_char', '5');
        Observer.Expect('pl_uml', 'ööä');
        Observer.Expect('pl_len_1000', '1000');
        Observer.Expect('pl_len_10000', '10000');
        Observer.Expect('pl_neg_err|text', 'totalWidth (''-1'') must be a non-negative value. (Parameter ''totalWidth'')\Actual value was -1.');
        Observer.Expect('pl_neg_err|code', 'ArgumentOutOfRange');
        Observer.Expect('pl_neg5_err|text', 'totalWidth (''-5'') must be a non-negative value. (Parameter ''totalWidth'')\Actual value was -5.');
        Observer.Expect('pl_neg5_err|code', 'ArgumentOutOfRange');
        Observer.Verify();
    end;

    [Test]
    procedure PadLeft_SpaceAndNumbers()
    var
        Observer: Codeunit "Probe Observer";
        Nine: Text;
        I: Integer;
    begin
        I := 42;
        Observer.Observe('pl_int_zero', Format(I).PadLeft(6, '0'));
        Observer.Observe('pl_int_space', '[' + Format(I).PadLeft(6) + ']');
        Observer.Observe('pl_int_neg', Format(-I).PadLeft(6, '0'));
        Nine := 'x';
        Observer.Observe('pl_chain', Nine.PadLeft(3, 'a').PadLeft(5, 'b'));
        Observer.Observe('pl_pad_space_char', '[' + Nine.PadLeft(3, ' ') + ']');
        Observer.Observe('pl_text_max', Format(StrLen(CopyStr('abc', 1, 2).PadLeft(10, '.'))));
        Observer.Expect('pl_int_zero', '000042');
        Observer.Expect('pl_int_space', '[    42]');
        Observer.Expect('pl_int_neg', '000-42');
        Observer.Expect('pl_chain', 'bbaax');
        Observer.Expect('pl_pad_space_char', '[  x]');
        Observer.Expect('pl_text_max', '10');
        Observer.Verify();
    end;
}
