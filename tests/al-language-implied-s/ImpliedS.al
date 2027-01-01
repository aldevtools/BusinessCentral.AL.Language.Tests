// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/moduleinfo/moduleinfo-data-type
// Scope: in-scope
// Fixture app S of the ModuleInfo.Dependencies probe (al-runner issue 10062, readings first taken by SShadowS on BC 28.4).
// Role: `application` and System Application declared, nothing else.
// Read by tests/al-language-implied-app/ImpliedAppTests.al: NavApp.GetModuleInfo(<this app>).Dependencies, and the error text of
//   Codeunit.Run of the codeunit below (NavApp.GetCurrentModuleInfo inside this app; no compile-time dependency needed). Published only by the CI job test-implied-app.
// Probe: written against BC 29.0, 28.5 and 27.5 as standalone apps first (compile, publish, run), then translated.
// BC versions: 27 - 29

codeunit 62840 "IA S Deps"
{
    trigger OnRun()
    begin
        Error(CurrentDeps());
    end;

    local procedure CurrentDeps(): Text
    var
        Info: ModuleInfo;
        D: ModuleDependencyInfo;
        Out: Text;
    begin
        NavApp.GetCurrentModuleInfo(Info);
        foreach D in Info.Dependencies() do
            Out += D.Name() + ' (' + D.Publisher() + '); ';
        exit(Format(Info.Dependencies().Count()) + ': ' + Out);
    end;
}
