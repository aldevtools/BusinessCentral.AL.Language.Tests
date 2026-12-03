// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), LT Y Helper (75500), LT Y Seen (75501), reports of YReports.al (75501-75519)
// Probe: observed values; every literal asserted below is what the BC tiers of the corpus matrix produced.
// Facts: see YReports.al. GlobalLanguage is set back to the language the test started with.
// BC versions: 27-29

codeunit 56735 "LT Y R AdditionalSearchTermsML"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Helper: Codeunit "LT Y Helper";

    [Test]
    procedure AdditionalSearchTermsML_Report_CompilesAndRuns()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('meta', Helper.ReportFacts(Report::"LT Y Rep Props"));
#if BC29PLUS
        Observer.Expect('meta', 'UseRequestPage=Yes;ProcessingOnly=No;EnableExternalImages=Yes;EnableExternalAssemblies=No;PaperSourceFirstPage=1;PaperSourceDefaultPage=2;PaperSourceLastPage=3;DefaultLayout=RDLC;DefaultLayoutName=PropsLayout;FormatRegion=;ExcelLayoutMultipleDataSheets=Yes;DefaultHeaderFooterPartName=;DefaultThemePartName=;');
#else
        Observer.Expect('meta', 'UseRequestPage=Yes;ProcessingOnly=No;EnableExternalImages=Yes;EnableExternalAssemblies=No;PaperSourceFirstPage=1;PaperSourceDefaultPage=2;PaperSourceLastPage=3;DefaultLayout=RDLC;DefaultLayoutName=PropsLayout;FormatRegion=;ExcelLayoutMultipleDataSheets=Yes;DefaultHeaderFooterPartName=absent;DefaultThemePartName=absent;');
#endif
        Observer.Verify();
    end;
}
