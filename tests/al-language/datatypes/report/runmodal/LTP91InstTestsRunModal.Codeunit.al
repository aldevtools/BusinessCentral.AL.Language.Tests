// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-object
// Scope: in-scope
// Probe: written against BC 29 (observation only; the literals are measured later). Tag P91 (GitHub issue 91).
// BC versions: 29
// Fixtures used: tables and helper of P91Fix.al; SingleInstance log 71594 is used only by test codeunit 71610
// Facts: report instance members used from report triggers (CreateTotals, TotalsCausedBy, NewPage, ShowOutput, PrintOnlyIfDetail) and Run / RunModal on a report variable

codeunit 56712 "LT P91 Inst Tests RunModal"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        L: Codeunit "LT P91 Inst Log";
        Helper: Codeunit "LT P91 Helper";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure Totals_RunModalViaVariable()
    var
        Rpt: Report "LT P91 Totals";
    begin
        Helper.Seed();
        L.Take();
        Rpt.RunModal();
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'pre;pre showoutput=No;row 1 tc=0 showoutput=No;row 2 tc=0 showoutput=No;row 3 tc=0 showoutput=No;row 4 tc=0 showoutput=No;post tc=0;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Totals_StaticRunAndRunModal()
    begin
        Helper.Seed();
        L.Take();
        Report.Run(Report::"LT P91 Totals");
        Observer.Observe('run', L.Take());
        Report.RunModal(Report::"LT P91 Totals");
        Observer.Observe('runmodal', L.Take());
        Observer.Expect('run', 'pre;pre showoutput=No;row 1 tc=0 showoutput=No;row 2 tc=0 showoutput=No;row 3 tc=0 showoutput=No;row 4 tc=0 showoutput=No;post tc=0;post;');
        Observer.Expect('runmodal', 'pre;pre showoutput=No;row 1 tc=0 showoutput=No;row 2 tc=0 showoutput=No;row 3 tc=0 showoutput=No;row 4 tc=0 showoutput=No;post tc=0;post;');
        Observer.Verify();
    end;
}
