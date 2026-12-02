// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/bigtext/bigtext-data-type
// Scope: in-scope
// Fixtures used: table 74200, codeunit 69160 "Probe Observer"
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 56814 "LT StT BigText TextPos"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure TextPosForms()
    var
        Big: BigText;
        Observer: Codeunit "Probe Observer";
    begin
        Big.AddText('abcabcABC');
        Observer.Observe('bc', Format(Big.TextPos('bc')));
        Observer.Observe('abc', Format(Big.TextPos('abc')));
        Observer.Observe('upper', Format(Big.TextPos('ABC')));
        Observer.Observe('lower-vs-upper', Format(Big.TextPos('aBc')));
        Observer.Observe('missing', Format(Big.TextPos('zzz')));
        Observer.Observe('empty', Format(Big.TextPos('')));
        Observer.Observe('whole', Format(Big.TextPos('abcabcABC')));
        Observer.Observe('longer', Format(Big.TextPos('abcabcABCx')));
        Observer.Observe('last', Format(Big.TextPos('C')));
        Observer.Expect('bc', '2');
        Observer.Expect('abc', '1');
        Observer.Expect('upper', '7');
        Observer.Expect('lower-vs-upper', '0');
        Observer.Expect('missing', '0');
        Observer.Expect('empty', '0');
        Observer.Expect('whole', '1');
        Observer.Expect('longer', '0');
        Observer.Expect('last', '9');
        Observer.Verify();
    end;
}
