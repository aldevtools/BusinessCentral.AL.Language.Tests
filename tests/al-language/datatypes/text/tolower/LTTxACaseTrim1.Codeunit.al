// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained codeunit 70020
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Text.ToLower, ToUpper, Trim, TrimStart, TrimEnd with and without a character set; culture and unicode behaviour.
// BC versions: 29 (27 and 28 by CI)

codeunit 70020 "LT TxA Case Trim 1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure L(Value: Text): Text
    begin
        exit(Value);
    end;

    [Test]
    procedure ToLower_ToUpper_Ascii()
    var
        Observer: Codeunit "Probe Observer";
        T: Text;
        E: Text;
    begin
        T := 'Hello World 123 _-!';
        Observer.Observe('lower', T.ToLower());
        Observer.Observe('upper', T.ToUpper());
        Observer.Observe('lower_empty', E.ToLower() + '|');
        Observer.Observe('upper_empty', E.ToUpper() + '|');
        Observer.Observe('lit_lower', 'ABC'.ToLower());
        Observer.Observe('lit_upper', 'abc'.ToUpper());
        Observer.Observe('lit_lower_empty', ''.ToLower() + '|');
        Observer.Observe('upper_len', Format(StrLen(T.ToUpper())));
        Observer.Observe('lower_idempotent', Format(T.ToLower().ToLower() = T.ToLower()));
        Observer.Observe('spaces', '[' + '  a  '.ToUpper() + ']');
        Observer.Expect('lower', 'hello world 123 _-!');
        Observer.Expect('upper', 'HELLO WORLD 123 _-!');
        Observer.Expect('lower_empty', '|');
        Observer.Expect('upper_empty', '|');
        Observer.Expect('lit_lower', 'abc');
        Observer.Expect('lit_upper', 'ABC');
        Observer.Expect('lit_lower_empty', '|');
        Observer.Expect('upper_len', '19');
        Observer.Expect('lower_idempotent', 'Yes');
        Observer.Expect('spaces', '[  A  ]');
        Observer.Verify();
    end;

    [Test]
    procedure ToLower_ToUpper_Unicode()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('upper_uml', 'äöüß'.ToUpper());
        Observer.Observe('lower_uml', 'ÄÖÜ'.ToLower());
        Observer.Observe('upper_sz_len', Format(StrLen(L('ß').ToUpper())));
        Observer.Observe('upper_e_acute', L('é').ToUpper());
        Observer.Observe('lower_E_acute', L('É').ToLower());
        Observer.Observe('upper_greek', 'αβγ'.ToUpper());
        Observer.Observe('lower_greek_sigma', 'ΣΑΣ'.ToLower());
        Observer.Observe('upper_cyrillic', 'привет'.ToUpper());
        Observer.Observe('upper_turkish_i', L('i').ToUpper());
        Observer.Observe('lower_turkish_I', L('I').ToLower());
        Observer.Observe('lower_turkish_dotted_I', L('İ').ToLower());
        Observer.Observe('lower_turkish_dotted_I_len', Format(StrLen(L('İ').ToLower())));
        Observer.Observe('upper_dotless_i', L('ı').ToUpper());
        Observer.Observe('upper_long_s', L('ſ').ToUpper());
        Observer.Observe('lower_kelvin', L('K').ToLower());
        Observer.Observe('upper_cjk', '日本語'.ToUpper());
        Observer.Observe('upper_fi_ligature', L('ﬁ').ToUpper());
        Observer.Expect('upper_uml', 'ÄÖÜß');
        Observer.Expect('lower_uml', 'äöü');
        Observer.Expect('upper_sz_len', '1');
        Observer.Expect('upper_e_acute', 'É');
        Observer.Expect('lower_E_acute', 'é');
        Observer.Expect('upper_greek', 'ΑΒΓ');
        Observer.Expect('lower_greek_sigma', 'σασ');
        Observer.Expect('upper_cyrillic', 'ПРИВЕТ');
        Observer.Expect('upper_turkish_i', 'I');
        Observer.Expect('lower_turkish_I', 'i');
        Observer.Expect('lower_turkish_dotted_I', 'İ');
        Observer.Expect('lower_turkish_dotted_I_len', '1');
        Observer.Expect('upper_dotless_i', 'ı');
        Observer.Expect('upper_long_s', 'S');
        Observer.Expect('lower_kelvin', 'k');
        Observer.Expect('upper_cjk', '日本語');
        Observer.Expect('upper_fi_ligature', 'ﬁ');
        Observer.Verify();
    end;
}
