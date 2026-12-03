// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-object
// Scope: in-scope
// Probe: written against BC 29 (observation only; the literals are measured later). Tag P91 (GitHub issue 91).
// BC versions: 29
// Fixtures used: tables and helper of P91Fix.al; SingleInstance log 71599 is used only by test codeunit 71612
// Facts: Report.Run / RunModal / Execute static and on a variable: ids 0 and unknown, Execute with empty, garbage and XML parameters, Run twice, UseRequestPage

codeunit 56714 "LT P91 Run Tests Execute"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        L: Codeunit "LT P91 Run Log";
        Helper: Codeunit "LT P91 Helper";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure Execute_Parameters()
    begin
        Helper.Seed();
        L.Take();
        Report.Execute(Report::"LT P91 RunRep", '');
        Observer.Observe('empty', L.Take());
        Observer.Expect('empty', 'pre;row pre filter=[];row 1;row 2;row 3;row 4;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Execute_InvalidIds()
    begin
        asserterror Report.Execute(0, '');
        Observer.ObserveError('execute 0');
        asserterror Report.Execute(71999, '');
        Observer.ObserveError('execute unknown');
        Observer.Expect('execute 0|text', 'You tried to invoke the Report object with the ID 0 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('execute 0|code', 'AL:MetadataNotFound');
        Observer.Expect('execute unknown|text', 'You tried to invoke the Report object with the ID 71999 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('execute unknown|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Execute_WithRecord()
    var
        Row: Record "LT P91 Row";
    begin
        Helper.Seed();
        Row.SetRange(Grp, 1);
        L.Take();
        Report.Execute(Report::"LT P91 RunRep", '', Row);
        Observer.Observe('with row', L.Take());
        Observer.Expect('with row', 'pre;row pre filter=[];row 1;row 2;post;');
        Observer.Verify();
    end;
}
