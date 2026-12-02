// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained codeunit 70010
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Text.PadLeft, PadRight, Replace, Remove, Substring on variables and literals, including out-of-range arguments.
// BC versions: 29 (27 and 28 by CI)

codeunit 56959 "LT TxA Edit 1 Replace"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Replace_Basic()
    var
        Observer: Codeunit "Probe Observer";
        T: Text;
        E: Text;
    begin
        T := 'abcabcabc';
        Observer.Observe('rep_b_X', T.Replace('b', 'X'));
        Observer.Observe('rep_abc_X', T.Replace('abc', 'X'));
        Observer.Observe('rep_abc_empty', T.Replace('abc', '') + '|');
        Observer.Observe('rep_missing', T.Replace('x', 'Y'));
        Observer.Observe('rep_case', T.Replace('B', 'Y'));
        Observer.Observe('rep_self', T.Replace(T, 'Z'));
        Observer.Observe('rep_grow', T.Replace('b', 'bbb'));
        Observer.Observe('rep_bc_cb', T.Replace('bc', 'cb'));
        Observer.Observe('rep_nonoverlap', 'aaaa'.Replace('aa', 'b'));
        Observer.Observe('rep_nonoverlap3', 'aaaaa'.Replace('aa', 'b'));
        Observer.Observe('rep_recursive', 'aab'.Replace('ab', 'a'));
        Observer.Observe('rep_empty_src', E.Replace('a', 'b') + '|');
        asserterror Observer.Observe('rep_empty_src_empty_old', E.Replace('', 'b') + '|');
        Observer.ObserveError('af116');
        Observer.Observe('rep_lit_space', 'a b c'.Replace(' ', ''));
        Observer.Observe('rep_lit_dollar', 'a.b.c'.Replace('.', '$1'));
        Observer.Observe('rep_lit_regexchars', 'a.b*c'.Replace('.*', '-'));
        Observer.Observe('rep_lit_star', 'a.b*c'.Replace('*', '-'));
        Observer.Observe('rep_uml', 'Straße'.Replace('ß', 'ss'));
        Observer.Observe('rep_uml_upper', 'ÄÖÜ'.Replace('ä', 'a'));
        Observer.Expect('rep_b_X', 'aXcaXcaXc');
        Observer.Expect('rep_abc_X', 'XXX');
        Observer.Expect('rep_abc_empty', '|');
        Observer.Expect('rep_missing', 'abcabcabc');
        Observer.Expect('rep_case', 'abcabcabc');
        Observer.Expect('rep_self', 'Z');
        Observer.Expect('rep_grow', 'abbbcabbbcabbbc');
        Observer.Expect('rep_bc_cb', 'acbacbacb');
        Observer.Expect('rep_nonoverlap', 'bb');
        Observer.Expect('rep_nonoverlap3', 'bba');
        Observer.Expect('rep_recursive', 'aa');
        Observer.Expect('rep_empty_src', '|');
        Observer.Expect('af116|text', 'The value cannot be an empty string. (Parameter ''oldValue'')');
        Observer.Expect('af116|code', 'Argument');
        Observer.Expect('rep_lit_space', 'abc');
        Observer.Expect('rep_lit_dollar', 'a$1b$1c');
        Observer.Expect('rep_lit_regexchars', 'a.b*c');
        Observer.Expect('rep_lit_star', 'a.b-c');
        Observer.Expect('rep_uml', 'Strasse');
        Observer.Expect('rep_uml_upper', 'ÄÖÜ');
        Observer.Verify();
    end;

    [Test]
    procedure Replace_EmptyOldValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        asserterror Observer.Observe('rep_emptyold', 'abc'.Replace('', 'X'));
        Observer.ObserveError('rep_emptyold_err');
        asserterror Observer.Observe('rep_emptyold_both', 'abc'.Replace('', ''));
        Observer.ObserveError('rep_emptyold_both_err');
        asserterror Observer.Observe('rep_emptyold_emptysrc', ''.Replace('', 'X'));
        Observer.ObserveError('rep_emptyold_emptysrc_err');
        Observer.Observe('rep_newempty', 'abc'.Replace('b', '') + '|');
        Observer.Observe('rep_char_in_new', 'abc'.Replace('b', 'b'));
        Observer.Expect('rep_emptyold_err|text', 'The value cannot be an empty string. (Parameter ''oldValue'')');
        Observer.Expect('rep_emptyold_err|code', 'Argument');
        Observer.Expect('rep_emptyold_both_err|text', 'The value cannot be an empty string. (Parameter ''oldValue'')');
        Observer.Expect('rep_emptyold_both_err|code', 'Argument');
        Observer.Expect('rep_emptyold_emptysrc_err|text', 'The value cannot be an empty string. (Parameter ''oldValue'')');
        Observer.Expect('rep_emptyold_emptysrc_err|code', 'Argument');
        Observer.Expect('rep_newempty', 'ac|');
        Observer.Expect('rep_char_in_new', 'abc');
        Observer.Verify();
    end;
}
