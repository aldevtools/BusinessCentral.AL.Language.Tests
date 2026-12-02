// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-object
// Scope: in-scope
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)
// Fixtures used: tables and helper of P105Fix.al; SingleInstance log 72236 is used only by test codeunit 72238
// Facts: Report.Run / RunModal (static with Integer id, instance) with the request page: OK and Cancel, RequestWindow false, record filter, UseRequestPage on an instance; each declared handler is started by the Run in the same test

codeunit 56710 "LT P105 Run Tes UseRequestPage"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        L: Codeunit "LT P105 RunLog";
        Helper: Codeunit "LT P105 Helper";

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure P105_RunInstance_UseRequestPageTrue()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT P105 RunRep";
    begin
        Helper.Seed();
        Observer.Observe('default use', Format(Rpt.UseRequestPage()));
        Rpt.UseRequestPage(true);
        L.Take();
        Rpt.Run();
        Observer.Observe('log', L.Take());
        Observer.Expect('default use', 'Yes');
        Observer.Expect('log', 'open int=0;pre int=0;rows filter=[] count=4;post;');
        Observer.Verify();
    end;

    [Test]
    procedure P105_RunInstance_UseRequestPageFalse()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT P105 RunRep";
    begin
        Helper.Seed();
        Rpt.UseRequestPage(false);
        Observer.Observe('use after set', Format(Rpt.UseRequestPage()));
        L.Take();
        Rpt.Run();
        Observer.Observe('log run', L.Take());
        asserterror Rpt.RunModal();
        Observer.Observe('log runmodal', L.Take());
        Observer.Expect('use after set', 'No');
        Observer.Expect('log run', 'pre int=0;rows filter=[] count=4;post;');
        Observer.Expect('log runmodal', '');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure OkHandler(var RP: TestRequestPage "LT P105 RunRep")
    begin
        RP.OK().Invoke();
    end;
}
