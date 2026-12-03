// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-object
// Scope: in-scope
// Probe: written against BC 29 (observation only; the literals are measured later). Tag P91 (GitHub issue 91).
// BC versions: 29
// Fixtures used: tables and helper of P91Fix.al; SingleInstance log 71594 is used only by test codeunit 71610
// Facts: report instance members used from report triggers (CreateTotals, TotalsCausedBy, NewPage, ShowOutput, PrintOnlyIfDetail) and Run / RunModal on a report variable

codeunit 56713 "LT P91 Inst Tests NewPage"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        L: Codeunit "LT P91 Inst Log";
        Helper: Codeunit "LT P91 Helper";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure NewPage_ShowOutput_PrintOnlyIfDetail()
    var
        Rpt: Report "LT P91 NewPage";
    begin
        Helper.Seed();
        L.Take();
        Rpt.Run();
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'showoutput=No;showoutput=No;printonlyifdetail=No;printonlyifdetail=Yes;row 1 pageno=1;row 2 pageno=1;row 3 pageno=1;row 4 pageno=1;');
        Observer.Verify();
    end;

    [Test]
    procedure NewPage_RunTwice_PageNoRestarts()
    var
        Rpt: Report "LT P91 NewPage";
    begin
        Helper.Seed();
        L.Take();
        Rpt.Run();
        Observer.Observe('first', L.Take());
        Rpt.Run();
        Observer.Observe('second', L.Take());
        Observer.Expect('first', 'showoutput=No;showoutput=No;printonlyifdetail=No;printonlyifdetail=Yes;row 1 pageno=1;row 2 pageno=1;row 3 pageno=1;row 4 pageno=1;');
        Observer.Expect('second', 'showoutput=No;showoutput=No;printonlyifdetail=No;printonlyifdetail=Yes;row 1 pageno=1;row 2 pageno=1;row 3 pageno=1;row 4 pageno=1;');
        Observer.Verify();
    end;
}
