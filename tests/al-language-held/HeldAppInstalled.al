// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/navapp/navapp-getcurrentmoduleinfo-method
// Scope: in-scope
// Fixtures used: none
// Facts: the held-objects app (tests/al-language-held) is installed next to al-language. The held objects in this app are never run (Y31ConvHeldAr.al,
//   Y31ConvHeldSus.al, Y81LabelVariantHeld.al); this is the one test of its CI job (test-held-objects), so that the job has a test result like every other job.
// BC versions: 27 - 29
codeunit 94260 "LT Held App Installed"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure HeldApp_IsInstalled()
    var
        Info: ModuleInfo;
    begin
        NavApp.GetCurrentModuleInfo(Info);
        if Info.Name <> 'AL Language Coverage Tests (Held Objects)' then
            Error('The current app is %1', Info.Name);
    end;
}
