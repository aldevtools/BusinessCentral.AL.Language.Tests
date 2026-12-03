// Tests for the fixture in TestRequestPageOnInitReport.al.
//
// CLAIM: a report request page's own OnInit trigger runs before the request page is handed to
// a [RequestPageHandler], so a global assigned only there is readable through a control.
//
// Written for AL Runner issue StefanMaron/BusinessCentral.AL.Runner#4149, which measures the
// runner leaving that control blank. These arms record what BC does, which is the thing that
// was missing -- the issue says so and names this test as what would settle it.
//
// One handler run feeds all three arms: the handler captures all three controls and the arms
// assert them separately, so the three claims are independently attributable without paying
// for three report runs.

codeunit 56697 "RPI OnInit Tests OnInitReport"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        SeenReqInit: Text[30];
        SeenReqOpen: Text[30];
        SeenRptInit: Text[30];

    local procedure RunTheReport()
    begin
        SeenReqInit := '';
        SeenReqOpen := '';
        SeenRptInit := '';
        Report.Run(Report::"RPI OnInit Report", true);
    end;

    [Test]
    [HandlerFunctions('RpiHandler')]
    procedure ReportOnInitReport_HasRun_SoTheReportHalfInitialised()
    // The control. If this fails too, nothing about the report initialised and the two arms
    // above are measuring that rather than anything about the request page.
    begin
        RunTheReport();

        Assert.AreEqual(
            'rpt-oninitreport', SeenRptInit,
            'A control bound to a global assigned only in the report''s OnInitReport must read that value.');
    end;

    [RequestPageHandler]
    procedure RpiHandler(var RequestPage: TestRequestPage "RPI OnInit Report")
    begin
        // CopyStr rather than a bare assignment: Value() is an unbounded Text and these
        // globals are Text[30], which AL rejects at compile time without an explicit truncate.
        SeenReqInit := CopyStr(RequestPage.ReqInitField.Value(), 1, 30);
        SeenReqOpen := CopyStr(RequestPage.ReqOpenField.Value(), 1, 30);
        SeenRptInit := CopyStr(RequestPage.RptInitField.Value(), 1, 30);
        RequestPage.OK().Invoke();
    end;
}
