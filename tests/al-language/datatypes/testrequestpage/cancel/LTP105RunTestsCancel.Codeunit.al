// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-object
// Scope: in-scope
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)
// Fixtures used: tables and helper of P105Fix.al; SingleInstance log 72236 is used only by test codeunit 72238
// Facts: Report.Run / RunModal (static with Integer id, instance) with the request page: OK and Cancel, RequestWindow false, record filter, UseRequestPage on an instance; each declared handler is started by the Run in the same test

codeunit 56709 "LT P105 Run Tests Cancel"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        L: Codeunit "LT P105 RunLog";
        Helper: Codeunit "LT P105 Helper";

    [Test]
    [HandlerFunctions('CancelHandler')]
    procedure P105_RunStatic_RequestPageCancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Seed();
        L.Take();
        Report.Run(Report::"LT P105 RunRep");
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'open int=0;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CancelHandler')]
    procedure P105_RunModalStatic_Cancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Helper.Seed();
        L.Take();
        Report.RunModal(Report::"LT P105 RunRep", true, false);
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'open int=0;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CancelHandler')]
    procedure P105_RunModalInstance_Cancel()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT P105 RunRep";
    begin
        Helper.Seed();
        L.Take();
        Rpt.RunModal();
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'open int=0;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure CancelHandler(var RP: TestRequestPage "LT P105 RunRep")
    begin
        RP.Cancel().Invoke();
    end;
}
