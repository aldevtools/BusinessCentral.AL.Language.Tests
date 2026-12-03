// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-object
// Scope: in-scope
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)
// Fixtures used: tables and helper of P105Fix.al; SingleInstance log 72236 is used only by test codeunit 72238
// Facts: Report.Run / RunModal (static with Integer id, instance) with the request page: OK and Cancel, RequestWindow false, record filter, UseRequestPage on an instance; each declared handler is started by the Run in the same test

codeunit 56708 "LT P105 Run Tests General"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        L: Codeunit "LT P105 RunLog";
        Helper: Codeunit "LT P105 Helper";

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure P105_RunStatic_RequestPageOk()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Seed();
        L.Take();
        Report.Run(Report::"LT P105 RunRep");
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'open int=0;pre int=0;rows filter=[] count=4;post;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure P105_RunStatic_WithRecordFilter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT P105 Row";
    begin
        Helper.Seed();
        Row.SetFilter(Id, '2..3');
        L.Take();
        Report.Run(Report::"LT P105 RunRep", true, false, Row);
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'open int=0;pre int=0;rows filter=[2..3] count=2;post;');
        Observer.Verify();
    end;

    [Test]
    procedure P105_RunStatic_RequestWindowFalse()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Seed();
        L.Take();
        Report.Run(Report::"LT P105 RunRep", false, false);
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'pre int=0;rows filter=[] count=4;post;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure OkHandler(var RP: TestRequestPage "LT P105 RunRep")
    begin
        RP.OK().Invoke();
    end;
}
