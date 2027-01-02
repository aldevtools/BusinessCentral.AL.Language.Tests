// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-format-decimal-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), "LT DE Install" (62900)
// Probe: the de-DE leg itself. The cells are the ones that 2093 measured on a local BC 27.5.54899 whose session culture and profile
//   locale were de-DE: Format of a Decimal (decimal comma, group point) and Format of a Boolean (Ja / Nein). If this test fails on a leg, the
//   session is not de-DE and every other test of this app is void.
// BC versions: 27.5, 28.5, 29.0

codeunit 62901 "LT DE Session"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure De_SessionIsGerman()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('dec 1234.5', Format(1234.5));
        Observer.Observe('bool true', Format(true));
        Observer.Observe('bool false', Format(false));
        Observer.Expect('dec 1234.5', '1.234,5');
        Observer.Expect('bool true', 'Ja');
        Observer.Expect('bool false', 'Nein');
        Observer.Verify();
    end;
}
