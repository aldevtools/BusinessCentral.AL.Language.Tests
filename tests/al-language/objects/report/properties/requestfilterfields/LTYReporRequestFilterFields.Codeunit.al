// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-extension-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), LT Y Helper (75500); own reports 75520-75523, report extensions 75524-75527
// Probe: observed values; every literal asserted below is what the BC tiers of the corpus matrix produced.
// Facts: a report extension that sets RDLCLayout, WordLayout or ExcelLayout on a base report without layouts: the layout the base report then has (Report.DefaultLayout, Report Layout List),
// the layout stream the Report.RdlcLayout / WordLayout / ExcelLayout calls return, and what SaveAs Pdf, Word and Excel and Report.Run render.
// A report extension that adds RequestFilterFields to a base data item with modify(): the request page of the base report.
// BC versions: 27-29

codeunit 56732 "LT Y Repor RequestFilterFields"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Helper: Codeunit "LT Y Helper";

    [Test]
    procedure ReportExtension_ModifyRequestFilterFields_AddsTheFieldToTheDataItem()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('data_items', Helper.DataItemRows(Report::"LT Y Ext Base Filter"));
        Observer.Expect('data_items', '[Row filter_fields=1 view=WHERE(Field1=0(1))]');
        Observer.Verify();
    end;
}
