// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained codeunit 70020
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Text.ToLower, ToUpper, Trim, TrimStart, TrimEnd with and without a character set; culture and unicode behaviour.
// BC versions: 29 (27 and 28 by CI)

codeunit 56958 "LT TxA Case Trim 1 TrimStart"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure TrimStart_TrimEnd_CharSet()
    var
        Observer: Codeunit "Probe Observer";
        T: Text;
        E: Text;
    begin
        T := 'xxabcxx';
        Observer.Observe('ts_x', T.TrimStart('x'));
        Observer.Observe('te_x', T.TrimEnd('x'));
        Observer.Observe('ts_xa', T.TrimStart('xa'));
        Observer.Observe('te_xc', T.TrimEnd('xc'));
        Observer.Observe('te_cx_order', T.TrimEnd('cx'));
        Observer.Observe('ts_abcx', T.TrimStart('abcx') + '|');
        Observer.Observe('te_abcx', T.TrimEnd('abcx') + '|');
        Observer.Observe('ts_none', T.TrimStart('z'));
        Observer.Observe('te_none', T.TrimEnd('z'));
        Observer.Observe('ts_case', T.TrimStart('X'));
        Observer.Observe('te_case', T.TrimEnd('X'));
        Observer.Observe('ts_empty_set', T.TrimStart(''));
        Observer.Observe('te_empty_set', T.TrimEnd(''));
        Observer.Observe('ts_empty_text', E.TrimStart('x') + '|');
        Observer.Observe('te_empty_text', E.TrimEnd('x') + '|');
        Observer.Observe('ts_empty_both', E.TrimStart('') + '|');
        Observer.Observe('ts_inner_stop', 'xaxbx'.TrimStart('x'));
        Observer.Observe('te_inner_stop', 'xaxbx'.TrimEnd('x'));
        Observer.Observe('ts_multi_char_set_is_set', 'abbaabc'.TrimStart('ab'));
        Observer.Observe('te_multi_char_set_is_set', 'cbaabba'.TrimEnd('ab'));
        Observer.Observe('ts_space_default', '[' + '  a '.TrimStart(' ') + ']');
        Observer.Observe('ts_uml', 'ääxä'.TrimStart('ä'));
        Observer.Observe('te_uml', 'äxää'.TrimEnd('ä'));
        Observer.Expect('ts_x', 'abcxx');
        Observer.Expect('te_x', 'xxabc');
        Observer.Expect('ts_xa', 'bcxx');
        Observer.Expect('te_xc', 'xxab');
        Observer.Expect('te_cx_order', 'xxab');
        Observer.Expect('ts_abcx', '|');
        Observer.Expect('te_abcx', '|');
        Observer.Expect('ts_none', 'xxabcxx');
        Observer.Expect('te_none', 'xxabcxx');
        Observer.Expect('ts_case', 'xxabcxx');
        Observer.Expect('te_case', 'xxabcxx');
        Observer.Expect('ts_empty_set', 'xxabcxx');
        Observer.Expect('te_empty_set', 'xxabcxx');
        Observer.Expect('ts_empty_text', '|');
        Observer.Expect('te_empty_text', '|');
        Observer.Expect('ts_empty_both', '|');
        Observer.Expect('ts_inner_stop', 'axbx');
        Observer.Expect('te_inner_stop', 'xaxb');
        Observer.Expect('ts_multi_char_set_is_set', 'c');
        Observer.Expect('te_multi_char_set_is_set', 'c');
        Observer.Expect('ts_space_default', '[a ]');
        Observer.Expect('ts_uml', 'xä');
        Observer.Expect('te_uml', 'äx');
        Observer.Verify();
    end;

    [Test]
    procedure TrimStart_TrimEnd_WhitespaceDefault()
    var
        Observer: Codeunit "Probe Observer";
        Tab: Text[1];
        T: Text;
    begin
        Tab[1] := 9;
        T := '  a  ';
        Observer.Observe('ts_ws_set', '[' + T.TrimStart(' ' + Tab) + ']');
        Observer.Observe('te_ws_set', '[' + T.TrimEnd(' ' + Tab) + ']');
        Observer.Observe('ts_tab_not_in_set', Format(StrLen((Tab + ' a').TrimStart(' '))));
        Observer.Observe('te_tab_not_in_set', Format(StrLen(('a ' + Tab).TrimEnd(' '))));
        Observer.Observe('trim_start_chain', '[' + T.TrimStart(' ').TrimEnd(' ') + ']');
        Observer.Expect('ts_ws_set', '[a  ]');
        Observer.Expect('te_ws_set', '[  a]');
        Observer.Expect('ts_tab_not_in_set', '3');
        Observer.Expect('te_tab_not_in_set', '3');
        Observer.Expect('trim_start_chain', '[a]');
        Observer.Verify();
    end;
}
