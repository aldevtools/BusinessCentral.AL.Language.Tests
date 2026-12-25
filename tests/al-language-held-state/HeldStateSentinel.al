// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/navapp/navapp-getmoduleinfo-method
// Scope: in-scope
// Fixtures used: none
// The one test codeunit of this app that every BC version builds. The held-state cells exist on BC 28+ only, and a CI leg that
// runs no test fails; the test selection also needs such a codeunit as the app's sentinel.
// It checks what publishing this app already requires: the login app it depends on is installed.
// Object id 87259.
// BC versions: 27.5, 28.5, 29.0

codeunit 87259 "HLS Login App Installed"
{
    Subtype = Test;

    [Test]
    procedure HLS_LoginAppIsInstalled()
    var
        LoginApp: ModuleInfo;
    begin
        if not NavApp.GetModuleInfo('9a11d7b0-1b90-53af-80e0-645cbc57f3e8', LoginApp) then
            Error('The app AL Language Held State Login is not installed.');
    end;
}
