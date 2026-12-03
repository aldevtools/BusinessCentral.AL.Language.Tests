// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-json-files
// Scope: in-scope
// Fixture app E6 of the implied Application dependency probe (al-runner issue 10121, review matrix of al-runner PR 10138).
// Role: form E over H, an app that declares Base Application itself.
// Read by tests/al-language-implied-app/ImpliedAppTests.al: NavApp.GetModuleInfo(<this app>).Dependencies, the order of the
//   OnPing subscribers across the apps, and the values of the procedures below. Published only by the CI job test-implied-app.
// Probe: written against BC 29.0, 28.5 and 27.5 as standalone apps first (compile, publish, run), then translated.
// BC versions: 27 - 29

codeunit 62801 "IA E6 Use"
{
    procedure UseBase(): Text
    var
        CompanyInformation: Record "Company Information";
    begin
        exit(Format(CompanyInformation.TableCaption()));
    end;

    procedure UseFoundation(): Text
    var
        NoSeries: Codeunit "No. Series";
        NoSeriesRec: Record "No. Series";
    begin
        exit(NoSeriesRec.TableCaption() + '|' + Format(NoSeries.IsAutomatic('')));
    end;

    procedure UseSystem(): Text
    var
        AllObj: Record AllObj;
        Base64: Codeunit "Base64 Convert";
    begin
        exit(AllObj.TableCaption() + '|' + Base64.ToBase64('a'));
    end;
}
