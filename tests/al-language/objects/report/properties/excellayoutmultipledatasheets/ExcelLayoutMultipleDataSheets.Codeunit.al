// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), LT Y Helper (75500), LT Y Seen (75501), reports of YReports.al (75501-75519)
// Probe: observed values; every literal asserted below is what the BC tiers of the corpus matrix produced.
// Facts: see YReports.al. GlobalLanguage is set back to the language the test started with.
// BC versions: 27-29

codeunit 56733 " ExcelLayoutMultipleDataSheets"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Helper: Codeunit "LT Y Helper";

    [Test]
    procedure ExcelLayoutMultipleDataSheets_Multi_Workbook()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ExcelFacts(Observer, Report::"LT Y Rep Excel Multi");
        Observer.Expect('default_layout', 'Excel');
#if BC29PLUS
        Observer.Expect('meta', 'UseRequestPage=Yes;ProcessingOnly=No;EnableExternalImages=No;EnableExternalAssemblies=No;PaperSourceFirstPage=0;PaperSourceDefaultPage=0;PaperSourceLastPage=0;DefaultLayout=Excel;DefaultLayoutName=XlLayout;FormatRegion=;ExcelLayoutMultipleDataSheets=Yes;DefaultHeaderFooterPartName=;DefaultThemePartName=;');
#else
        Observer.Expect('meta', 'UseRequestPage=Yes;ProcessingOnly=No;EnableExternalImages=No;EnableExternalAssemblies=No;PaperSourceFirstPage=0;PaperSourceDefaultPage=0;PaperSourceLastPage=0;DefaultLayout=Excel;DefaultLayoutName=XlLayout;FormatRegion=;ExcelLayoutMultipleDataSheets=Yes;DefaultHeaderFooterPartName=absent;DefaultThemePartName=absent;');
#endif
        Observer.Expect('layouts', '[XlLayout Excel multi=0]');
        Observer.Expect('excel_layout', 'Yes eos=No');
        Observer.Expect('workbook', 'worksheet_entries=5 sheets=TranslationData,CaptionData,Aggregated Metadata,First,Second,');
        Observer.Verify();
    end;

    [Test]
    procedure ExcelLayoutMultipleDataSheets_Single_Workbook()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ExcelFacts(Observer, Report::"LT Y Rep Excel Single");
        Observer.Expect('default_layout', 'Excel');
#if BC29PLUS
        Observer.Expect('meta', 'UseRequestPage=Yes;ProcessingOnly=No;EnableExternalImages=No;EnableExternalAssemblies=No;PaperSourceFirstPage=0;PaperSourceDefaultPage=0;PaperSourceLastPage=0;DefaultLayout=Excel;DefaultLayoutName=XlLayout;FormatRegion=;ExcelLayoutMultipleDataSheets=No;DefaultHeaderFooterPartName=;DefaultThemePartName=;');
#else
        Observer.Expect('meta', 'UseRequestPage=Yes;ProcessingOnly=No;EnableExternalImages=No;EnableExternalAssemblies=No;PaperSourceFirstPage=0;PaperSourceDefaultPage=0;PaperSourceLastPage=0;DefaultLayout=Excel;DefaultLayoutName=XlLayout;FormatRegion=;ExcelLayoutMultipleDataSheets=No;DefaultHeaderFooterPartName=absent;DefaultThemePartName=absent;');
#endif
        Observer.Expect('layouts', '[XlLayout Excel multi=0]');
        Observer.Expect('excel_layout', 'Yes eos=No');
        Observer.Expect('workbook', 'worksheet_entries=4 sheets=Data,TranslationData,CaptionData,Aggregated Metadata,');
        Observer.Verify();
    end;

    [Test]
    procedure ExcelLayoutMultipleDataSheets_Unset_Workbook()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ExcelFacts(Observer, Report::"LT Y Rep Excel Unset");
        Observer.Expect('default_layout', 'Excel');
#if BC29PLUS
        Observer.Expect('meta', 'UseRequestPage=Yes;ProcessingOnly=No;EnableExternalImages=No;EnableExternalAssemblies=No;PaperSourceFirstPage=0;PaperSourceDefaultPage=0;PaperSourceLastPage=0;DefaultLayout=Excel;DefaultLayoutName=XlLayout;FormatRegion=;ExcelLayoutMultipleDataSheets=No;DefaultHeaderFooterPartName=;DefaultThemePartName=;');
#else
        Observer.Expect('meta', 'UseRequestPage=Yes;ProcessingOnly=No;EnableExternalImages=No;EnableExternalAssemblies=No;PaperSourceFirstPage=0;PaperSourceDefaultPage=0;PaperSourceLastPage=0;DefaultLayout=Excel;DefaultLayoutName=XlLayout;FormatRegion=;ExcelLayoutMultipleDataSheets=No;DefaultHeaderFooterPartName=absent;DefaultThemePartName=absent;');
#endif
        Observer.Expect('layouts', '[XlLayout Excel multi=0]');
        Observer.Expect('excel_layout', 'Yes eos=No');
        Observer.Expect('workbook', 'worksheet_entries=4 sheets=Data,TranslationData,CaptionData,Aggregated Metadata,');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryWorkbookFacts(ReportId: Integer; var Result: Text)
    begin
        Result := Helper.WorkbookFacts(ReportId);
    end;

    [TryFunction]
    local procedure TryExcelLayout(ReportId: Integer; var Result: Text)
    var
        InS: InStream;
        Found: Boolean;
    begin
        Found := Report.ExcelLayout(ReportId, InS);
        Result := Format(Found) + ' eos=' + Format(InS.EOS());
    end;

    local procedure ExcelFacts(var Observer: Codeunit "Probe Observer"; ReportId: Integer)
    var
        Text1: Text;
    begin
        Observer.Observe('default_layout', Format(Report.DefaultLayout(ReportId)));
        Observer.Observe('meta', Helper.ReportFacts(ReportId));
        Observer.Observe('layouts', Helper.LayoutFacts(ReportId));
        if TryExcelLayout(ReportId, Text1) then
            Observer.Observe('excel_layout', Text1)
        else
            Observer.Observe('excel_layout', Helper.Failed());
        if TryWorkbookFacts(ReportId, Text1) then
            Observer.Observe('workbook', Text1)
        else
            Observer.Observe('workbook', Helper.Failed());
    end;
}
