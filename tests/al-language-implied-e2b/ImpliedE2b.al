// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-json-files
// Scope: in-scope
// Fixture app E2b of the implied Application dependency probe (al-runner issue 10121, review matrix of al-runner PR 10138).
// Role: form E with `application` 24.0.0.0, below `platform`.
// Read by tests/al-language-implied-app/ImpliedAppTests.al: NavApp.GetModuleInfo(<this app>).Dependencies, the order of the
//   OnPing subscribers across the apps, and the values of the procedures below. Published only by the CI job test-implied-app.
// Probe: written against BC 29.0, 28.5 and 27.5 as standalone apps first (compile, publish, run), then translated.
// BC versions: 27 - 29

codeunit 62815 "IA E2b Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"IA A Pub", 'OnPing', '', false, false)]
    local procedure OnPing(var Log: Text)
    begin
        Log += 'E2b;';
    end;
}

codeunit 62816 "IA E2b Use"
{
    procedure UseBase(): Text
    var
        CompanyInformation: Record "Company Information";
    begin
        exit(Format(CompanyInformation.TableCaption()));
    end;
}
