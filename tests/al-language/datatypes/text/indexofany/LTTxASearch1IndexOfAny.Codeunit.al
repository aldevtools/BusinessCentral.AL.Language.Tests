// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained codeunit 70000
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Text.Contains, StartsWith, EndsWith, IndexOf, LastIndexOf, IndexOfAny on variables and literals.
// BC versions: 29 (27 and 28 by CI)

codeunit 56965 "LT TxA Search 1 IndexOfAny"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure IndexOfAny_Basic()
    var
        Observer: Codeunit "Probe Observer";
        T: Text;
        E: Text;
        Chars: List of [Char];
        NoChars: List of [Char];
        C: Char;
    begin
        T := 'Hello World';
        C := 'o';
        Chars.Add(C);
        Observer.Observe('any_o', Format(T.IndexOfAny(Chars)));
        C := 'W';
        Chars.Add(C);
        Observer.Observe('any_oW', Format(T.IndexOfAny(Chars)));
        C := 'l';
        Clear(Chars);
        Chars.Add(C);
        Observer.Observe('any_l', Format(T.IndexOfAny(Chars)));
        C := 'x';
        Clear(Chars);
        Chars.Add(C);
        Observer.Observe('any_missing', Format(T.IndexOfAny(Chars)));
        C := 'h';
        Clear(Chars);
        Chars.Add(C);
        Observer.Observe('any_case', Format(T.IndexOfAny(Chars)));
        Observer.Observe('any_nochars', Format(T.IndexOfAny(NoChars)));
        Observer.Observe('empty_any_nochars', Format(E.IndexOfAny(NoChars)));
        Observer.Observe('empty_any_h', Format(E.IndexOfAny(Chars)));
        Observer.Observe('lit_any_nochars', Format('abc'.IndexOfAny(NoChars)));
        C := 'c';
        Clear(Chars);
        Chars.Add(C);
        C := 'b';
        Chars.Add(C);
        Observer.Observe('lit_any_cb', Format('abc'.IndexOfAny(Chars)));
        Observer.Expect('any_o', '5');
        Observer.Expect('any_oW', '5');
        Observer.Expect('any_l', '3');
        Observer.Expect('any_missing', '0');
        Observer.Expect('any_case', '0');
        Observer.Expect('any_nochars', '0');
        Observer.Expect('empty_any_nochars', '0');
        Observer.Expect('empty_any_h', '0');
        Observer.Expect('lit_any_nochars', '0');
        Observer.Expect('lit_any_cb', '2');
        Observer.Verify();
    end;

    [Test]
    procedure IndexOfAny_StartIndex()
    var
        Observer: Codeunit "Probe Observer";
        T: Text;
        Chars: List of [Char];
        C: Char;
    begin
        T := 'Hello World';
        C := 'o';
        Chars.Add(C);
        Observer.Observe('any_start1', Format(T.IndexOfAny(Chars, 1)));
        Observer.Observe('any_start5', Format(T.IndexOfAny(Chars, 5)));
        Observer.Observe('any_start6', Format(T.IndexOfAny(Chars, 6)));
        Observer.Observe('any_start8', Format(T.IndexOfAny(Chars, 8)));
        Observer.Observe('any_start11', Format(T.IndexOfAny(Chars, 11)));
        Observer.Observe('any_start12', Format(T.IndexOfAny(Chars, 12)));
        Observer.Observe('any_start12_err', 'no error');
        Observer.Expect('any_start1', '5');
        Observer.Expect('any_start5', '5');
        Observer.Expect('any_start6', '8');
        Observer.Expect('any_start8', '8');
        Observer.Expect('any_start11', '0');
        Observer.Expect('any_start12', '0');
        Observer.Expect('any_start12_err', 'no error');
        Observer.Verify();
    end;
}
