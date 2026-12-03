// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-json-files
// Scope: in-scope
// Fixture app E of the implied Application dependency probe (al-runner issue 10121, review matrix of al-runner PR 10138).
// Role: the form of corpus fixture Login E: `platform` and `application` 27.0.0.0, System Application + one corpus app (A).
// Read by tests/al-language-implied-app/ImpliedAppTests.al: NavApp.GetModuleInfo(<this app>).Dependencies, the order of the
//   OnPing subscribers across the apps, and the values of the procedures below. Published only by the CI job test-implied-app.
// Probe: written against BC 29.0, 28.5 and 27.5 as standalone apps first (compile, publish, run), then translated.
// BC versions: 27 - 29

codeunit 62765 "IA E Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"IA A Pub", 'OnPing', '', false, false)]
    local procedure OnPing(var Log: Text)
    begin
        Log += 'E;';
    end;
}

codeunit 62766 "IA E Use"
{
    procedure UseBase(): Text
    var
        CompanyInformation: Record "Company Information";
    begin
        exit(Format(CompanyInformation.TableCaption()));
    end;
}
