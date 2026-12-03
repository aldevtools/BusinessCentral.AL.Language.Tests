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

codeunit 56695 "Probe Report Con UsageCategory"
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

    // Writer BP (corpus issue 664): the two reports with UsageCategory in the wrong case are published and run.
    [Test]
    procedure Report_UsageCategoryInWrongCase_PublishesAndRuns_BP()
    begin
        Initialize();
        Report.Run(Report::"LT BP Usage Lower None");
        Report.Run(Report::"LT BP Usage Mixed Case");
        Assert.AreEqual('lower none row 1;mixed case row 1;', PageLog.Take(), 'both reports ran their one row');
    end;
}
