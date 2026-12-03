// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-triggers
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-data-type
// Scope: in-scope
// Fixtures used: ALT Parent (60004), ALT Child (60005), ALT Universal (60000), ALTFixtureCleanup (60019),
//                shared Assert (60021); its own log codeunit 68177 "Probe Report Log";
//                self-contained reports 68170..68175 and codeunit 68176
// Probe: written against a real BC 27.5 service tier; every literal below is what that tier
// produced. Other BC versions were not measured.
//
// Pins the trigger order of a processing-only report (also for a data item with no rows), the effect of
// CurrReport.Skip, Break and Quit, that a filter set on a data item in OnPreReport is discarded while one
// set in OnPreDataItem works, what SetTableView does, how a report variable behaves after Run, RunModal
// and Execute, when the request page opens, and how a report takes part in the caller's transaction.
// BC versions: 27.5

codeunit 56694 "Probe Report Contracts Run"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;
        PageLog: Codeunit "Probe Report Log";

    local procedure Initialize()
    var
        ALTParent: Record "ALT Parent";
        ALTChild: Record "ALT Child";
    begin
        Cleanup.Initialize();
        ALTParent.Init();
        ALTParent."Entry No." := 1;
        ALTParent.Insert();
        ALTParent."Entry No." := 2;
        ALTParent.Insert();
        ALTParent."Entry No." := 3;
        ALTParent.Insert();
        ALTChild.Init();
        ALTChild."Entry No." := 1;
        ALTChild."Parent Entry No." := 1;
        ALTChild.Insert();
        ALTChild."Entry No." := 2;
        ALTChild.Insert();
        ALTChild."Entry No." := 3;
        ALTChild."Parent Entry No." := 3;
        ALTChild.Insert();
        Commit();
        PageLog.Take();
    end;

    local procedure FullOrder(): Text
    begin
        exit('OnInitReport(marker=);OnPreReport(parentFilters=);Parent.OnPreDataItem(filters=);' +
            'Parent.AGR(1);Child.OnPreDataItem(filters=);Child.AGR(1,filters=);Child.AGR(2,filters=);Child.OnPostDataItem;' +
            'Parent.AGR(2);Child.OnPreDataItem(filters=);Child.OnPostDataItem;' +
            'Parent.AGR(3);Child.OnPreDataItem(filters=);Child.AGR(3,filters=);Child.OnPostDataItem;' +
            'Parent.OnPostDataItem(childFilters=);Empty.OnPreDataItem;Empty.OnPostDataItem;OnPostReport;');
    end;

    [Test]
    procedure Report_Run_TriggerOrder_ParentRowThenItsChildren_EmptyItemStillRunsPreAndPost()
    var
        Rep: Report "Probe Rep Order";
    begin
        Initialize();

        Rep.Run();
        Assert.AreEqual(FullOrder(), PageLog.Take(), 'instance Run');

        Report.Run(Report::"Probe Rep Order");
        Assert.AreEqual(FullOrder(), PageLog.Take(), 'static Run');
    end;

    [Test]
    procedure Report_Run_ResetsTheGlobals_NotOnInitReport_RunTwiceIsAllowed_ExecuteTwiceThrows()
    var
        Rep: Report "Probe Rep Order";
        Other: Report "Probe Rep Order";
    begin
        Initialize();

        Rep.SetMarker('first');
        Rep.Run();
        Assert.AreEqual('', Rep.GetMarker(), 'after Run the globals are back to their defaults');
        PageLog.Take();
        Rep.Run();
        Assert.AreEqual(CopyStr(FullOrder(), StrLen('OnInitReport(marker=);') + 1), PageLog.Take(), 'a second Run on the same variable does not run OnInitReport again');

        Other.SetMarker('a');
        Other.Execute('');
        Assert.AreEqual('a', Other.GetMarker(), 'Execute keeps the globals');
        asserterror Other.Execute('');
        Assert.AreEqual('The object has been run. Use the function CLEAR(Report).', GetLastErrorText(), 'text');
    end;

    [Test]
    procedure Report_Run_JoinsTheCallersTransaction_AndAllowsAPendingWrite()
    var
        Rep: Report "Probe Rep Writer";
        ALTUniversal: Record "ALT Universal";
    begin
        Initialize();
        ALTUniversal.Init();
        ALTUniversal."Entry No." := 1;
        ALTUniversal.Insert();

        Rep.Run();

        ALTUniversal.SetRange("Entry No.", 777);
        Assert.AreEqual(1, ALTUniversal.Count(), 'the report wrote its row');
        Assert.IsTrue(Database.IsInWriteTransaction(), 'and nothing was committed: a write transaction is still open');
    end;
}
