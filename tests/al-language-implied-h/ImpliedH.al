// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-json-files
// Scope: in-scope
// Fixture app H of the implied Application dependency probe (al-runner issue 10121, review matrix of al-runner PR 10138).
// Role: declares System Application + Base Application, no `application` (the form of XHandler Lib).
// Read by tests/al-language-implied-app/ImpliedAppTests.al: NavApp.GetModuleInfo(<this app>).Dependencies, the order of the
//   OnPing subscribers across the apps, and the values of the procedures below. Published only by the CI job test-implied-app.
// Probe: written against BC 29.0, 28.5 and 27.5 as standalone apps first (compile, publish, run), then translated.
// BC versions: 27 - 29

codeunit 62796 "IA H Lib"
{
    procedure Hi(): Text
    begin
        exit('H');
    end;
}
