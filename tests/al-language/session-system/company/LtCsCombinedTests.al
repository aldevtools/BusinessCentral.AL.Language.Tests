// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-copycompany-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); objects of LtCsObjects.al
// Probe (al-runner issue 9687): which insert subscribers Database.CopyCompany raises, with a static subscriber, one manual subscriber codeunit and
//   three. The Company table insert events in the shapes no parameter, Rec, Rec and RunTrigger, Before and After, and the same events of a per company
//   table the copy carries along. Every observation is one call of a subscriber, in call order: the subscriber, the company the session is in (cn),
//   the Name of the Rec it got (rec), whether Rec.Id was still empty (id) and RunTrigger (rt). "session" is the company the test runs in.
//   One copy per test codeunit (a second copy in one session did not complete on BC 29.0, see Y22CopyCompany.al), with company names no other test uses.
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (standalone app, same values on all three); the corpus CI matrix checks them again.
// Facts, in plain words:
//   Database.CopyCompany raises the Company OnBeforeInsertEvent and then the OnAfterInsertEvent for the new company, once each, for every subscriber:
//   static ones first, then the bound manual ones in the order they were bound, the subscribers of one codeunit in declaration order, all Before before
//   all After. A subscriber without parameters, with Rec, and with Rec and RunTrigger is called alike. RunTrigger is true (a plain Company.Insert()
//   in the same session gives false). The session stays in its own company: CompanyName() is the session company, Rec.Name is the new company. Rec.Id
//   is empty in the Before event and set in the After event. The insert events of the copied LT CS Row table (Before and After, any shape) are not raised.
//   The call without a codeunit run, the same call through the Copy Company report, and the bound subscribers behave the same way.
// BC versions: 27 - 29

codeunit 80283 "LT CS Combined Steps"
{
    var
        Helper: Codeunit "LT CS Helper";
        Log: Codeunit "LT CS Event Log";

    procedure Prepare(Source: Text; Destination: Text)
    begin
        Helper.DropCompany(Source);
        Helper.DropCompany(Destination);
        Log.Start(CompanyName());
        Helper.MakeSource(Source);
        Commit();
    end;

    procedure Finish(Source: Text; Destination: Text)
    begin
        Helper.DropCompany(Source);
        Helper.DropCompany(Destination);
        Commit();
    end;

    procedure SetupLog(var Observer: Codeunit "Probe Observer")
    begin
        ObserveLines(Observer, 'setup log', Log.Take());
    end;

    procedure CopyLog(var Observer: Codeunit "Probe Observer")
    begin
        ObserveLines(Observer, 'copy log', Log.Take());
    end;

    // One observation per logged call, so the order of the calls is the order of the observations.
    local procedure ObserveLines(var Observer: Codeunit "Probe Observer"; Name: Text; Lines: Text)
    var
        Line: Text;
        Index: Integer;
    begin
        foreach Line in Lines.Split(';') do
            if Line <> '' then begin
                Index += 1;
                Observer.Observe(Name + ' ' + Format(Index), Line);
            end;
        Observer.Observe(Name + ' count', Format(Index));
    end;

    procedure Copy(var Observer: Codeunit "Probe Observer"; Source: Text; Destination: Text)
    begin
        if Helper.CopyIt(Source, Destination) then
            Observer.Observe('copy', 'no error')
        else
            Observer.ObserveError('copy');
    end;

    procedure Describe(var Observer: Codeunit "Probe Observer"; Destination: Text)
    var
        Company: Record Company;
    begin
        Observer.Observe('destination exists', Format(Company.Get(Destination)));
        Observer.Observe('destination rows', Format(Helper.RowsOf(Destination)));
    end;
}

// Only the static subscribers: nothing is bound.
codeunit 80260 "LT CS Combined Static"
{
    Subtype = Test;

    [Test]
    procedure CopyCompany_StaticSubscribers_NothingBound()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS Combined Steps";
    begin
        Steps.Prepare('LT CS A Src', 'LT CS A Dst');
        Steps.SetupLog(Observer);
        Steps.Copy(Observer, 'LT CS A Src', 'LT CS A Dst');
        Steps.CopyLog(Observer);
        Steps.Describe(Observer, 'LT CS A Dst');
        Steps.Finish('LT CS A Src', 'LT CS A Dst');
        Observer.Expect('setup log 1', 'static before0 cn=session');
        Observer.Expect('setup log 2', 'static before1 cn=session rec=LT CS A Src id=Yes');
        Observer.Expect('setup log 3', 'static before2 cn=session rec=LT CS A Src id=Yes rt=No');
        Observer.Expect('setup log 4', 'static after0 cn=session');
        Observer.Expect('setup log 5', 'static after1 cn=session rec=LT CS A Src id=No');
        Observer.Expect('setup log 6', 'static after2 cn=session rec=LT CS A Src id=No rt=No');
        Observer.Expect('setup log 7', 'static row before0 cn=session');
        Observer.Expect('setup log 8', 'static row before1 cn=session no=1');
        Observer.Expect('setup log 9', 'static row before2 cn=session no=1 rt=No');
        Observer.Expect('setup log 10', 'static row after0 cn=session');
        Observer.Expect('setup log 11', 'static row after1 cn=session no=1');
        Observer.Expect('setup log 12', 'static row after2 cn=session no=1 rt=No');
        Observer.Expect('setup log count', '12');
        Observer.Expect('copy', 'no error');
        Observer.Expect('copy log 1', 'static before0 cn=session');
        Observer.Expect('copy log 2', 'static before1 cn=session rec=LT CS A Dst id=Yes');
        Observer.Expect('copy log 3', 'static before2 cn=session rec=LT CS A Dst id=Yes rt=Yes');
        Observer.Expect('copy log 4', 'static after0 cn=session');
        Observer.Expect('copy log 5', 'static after1 cn=session rec=LT CS A Dst id=No');
        Observer.Expect('copy log 6', 'static after2 cn=session rec=LT CS A Dst id=No rt=Yes');
        Observer.Expect('copy log count', '6');
        Observer.Expect('destination exists', 'Yes');
        Observer.Expect('destination rows', '1');
        Observer.Verify();
    end;
}

// Static subscribers and three manual subscriber codeunits (A has every shape and two subscribers for one event).
codeunit 80261 "LT CS Combined Three Manual"
{
    Subtype = Test;

    [Test]
    procedure CopyCompany_ManualSubscribers_ThreeBound()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS Combined Steps";
        A: Codeunit "LT CS Manual A";
        B: Codeunit "LT CS Manual B";
        C: Codeunit "LT CS Manual C";
    begin
        Steps.Prepare('LT CS B Src', 'LT CS B Dst');
        BindSubscription(A);
        BindSubscription(B);
        BindSubscription(C);
        Steps.SetupLog(Observer);
        Steps.Copy(Observer, 'LT CS B Src', 'LT CS B Dst');
        Steps.CopyLog(Observer);
        UnbindSubscription(A);
        UnbindSubscription(B);
        UnbindSubscription(C);
        Steps.Describe(Observer, 'LT CS B Dst');
        Steps.Finish('LT CS B Src', 'LT CS B Dst');
        Observer.Expect('setup log 1', 'static before0 cn=session');
        Observer.Expect('setup log 2', 'static before1 cn=session rec=LT CS B Src id=Yes');
        Observer.Expect('setup log 3', 'static before2 cn=session rec=LT CS B Src id=Yes rt=No');
        Observer.Expect('setup log 4', 'static after0 cn=session');
        Observer.Expect('setup log 5', 'static after1 cn=session rec=LT CS B Src id=No');
        Observer.Expect('setup log 6', 'static after2 cn=session rec=LT CS B Src id=No rt=No');
        Observer.Expect('setup log 7', 'static row before0 cn=session');
        Observer.Expect('setup log 8', 'static row before1 cn=session no=1');
        Observer.Expect('setup log 9', 'static row before2 cn=session no=1 rt=No');
        Observer.Expect('setup log 10', 'static row after0 cn=session');
        Observer.Expect('setup log 11', 'static row after1 cn=session no=1');
        Observer.Expect('setup log 12', 'static row after2 cn=session no=1 rt=No');
        Observer.Expect('setup log count', '12');
        Observer.Expect('copy', 'no error');
        Observer.Expect('copy log 1', 'static before0 cn=session');
        Observer.Expect('copy log 2', 'static before1 cn=session rec=LT CS B Dst id=Yes');
        Observer.Expect('copy log 3', 'static before2 cn=session rec=LT CS B Dst id=Yes rt=Yes');
        Observer.Expect('copy log 4', 'manualA before0 cn=session');
        Observer.Expect('copy log 5', 'manualA before1 cn=session rec=LT CS B Dst id=Yes');
        Observer.Expect('copy log 6', 'manualA before2 cn=session rec=LT CS B Dst id=Yes rt=Yes');
        Observer.Expect('copy log 7', 'manualA before2 again cn=session rec=LT CS B Dst id=Yes rt=Yes');
        Observer.Expect('copy log 8', 'manualB before2 cn=session rec=LT CS B Dst id=Yes rt=Yes');
        Observer.Expect('copy log 9', 'manualC before2 cn=session rec=LT CS B Dst id=Yes rt=Yes');
        Observer.Expect('copy log 10', 'static after0 cn=session');
        Observer.Expect('copy log 11', 'static after1 cn=session rec=LT CS B Dst id=No');
        Observer.Expect('copy log 12', 'static after2 cn=session rec=LT CS B Dst id=No rt=Yes');
        Observer.Expect('copy log 13', 'manualA after0 cn=session');
        Observer.Expect('copy log 14', 'manualA after1 cn=session rec=LT CS B Dst id=No');
        Observer.Expect('copy log 15', 'manualA after2 cn=session rec=LT CS B Dst id=No rt=Yes');
        Observer.Expect('copy log 16', 'manualA after2 again cn=session rec=LT CS B Dst id=No rt=Yes');
        Observer.Expect('copy log 17', 'manualB after2 cn=session rec=LT CS B Dst id=No rt=Yes');
        Observer.Expect('copy log 18', 'manualC after2 cn=session rec=LT CS B Dst id=No rt=Yes');
        Observer.Expect('copy log count', '18');
        Observer.Expect('destination exists', 'Yes');
        Observer.Expect('destination rows', '1');
        Observer.Verify();
    end;
}

// Static subscribers and one manual subscriber codeunit.
codeunit 80262 "LT CS Combined One Manual"
{
    Subtype = Test;

    [Test]
    procedure CopyCompany_ManualSubscribers_OneBound()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS Combined Steps";
        A: Codeunit "LT CS Manual A";
    begin
        Steps.Prepare('LT CS C Src', 'LT CS C Dst');
        BindSubscription(A);
        Steps.SetupLog(Observer);
        Steps.Copy(Observer, 'LT CS C Src', 'LT CS C Dst');
        Steps.CopyLog(Observer);
        UnbindSubscription(A);
        Steps.Describe(Observer, 'LT CS C Dst');
        Steps.Finish('LT CS C Src', 'LT CS C Dst');
        Observer.Expect('setup log 1', 'static before0 cn=session');
        Observer.Expect('setup log 2', 'static before1 cn=session rec=LT CS C Src id=Yes');
        Observer.Expect('setup log 3', 'static before2 cn=session rec=LT CS C Src id=Yes rt=No');
        Observer.Expect('setup log 4', 'static after0 cn=session');
        Observer.Expect('setup log 5', 'static after1 cn=session rec=LT CS C Src id=No');
        Observer.Expect('setup log 6', 'static after2 cn=session rec=LT CS C Src id=No rt=No');
        Observer.Expect('setup log 7', 'static row before0 cn=session');
        Observer.Expect('setup log 8', 'static row before1 cn=session no=1');
        Observer.Expect('setup log 9', 'static row before2 cn=session no=1 rt=No');
        Observer.Expect('setup log 10', 'static row after0 cn=session');
        Observer.Expect('setup log 11', 'static row after1 cn=session no=1');
        Observer.Expect('setup log 12', 'static row after2 cn=session no=1 rt=No');
        Observer.Expect('setup log count', '12');
        Observer.Expect('copy', 'no error');
        Observer.Expect('copy log 1', 'static before0 cn=session');
        Observer.Expect('copy log 2', 'static before1 cn=session rec=LT CS C Dst id=Yes');
        Observer.Expect('copy log 3', 'static before2 cn=session rec=LT CS C Dst id=Yes rt=Yes');
        Observer.Expect('copy log 4', 'manualA before0 cn=session');
        Observer.Expect('copy log 5', 'manualA before1 cn=session rec=LT CS C Dst id=Yes');
        Observer.Expect('copy log 6', 'manualA before2 cn=session rec=LT CS C Dst id=Yes rt=Yes');
        Observer.Expect('copy log 7', 'manualA before2 again cn=session rec=LT CS C Dst id=Yes rt=Yes');
        Observer.Expect('copy log 8', 'static after0 cn=session');
        Observer.Expect('copy log 9', 'static after1 cn=session rec=LT CS C Dst id=No');
        Observer.Expect('copy log 10', 'static after2 cn=session rec=LT CS C Dst id=No rt=Yes');
        Observer.Expect('copy log 11', 'manualA after0 cn=session');
        Observer.Expect('copy log 12', 'manualA after1 cn=session rec=LT CS C Dst id=No');
        Observer.Expect('copy log 13', 'manualA after2 cn=session rec=LT CS C Dst id=No rt=Yes');
        Observer.Expect('copy log 14', 'manualA after2 again cn=session rec=LT CS C Dst id=No rt=Yes');
        Observer.Expect('copy log count', '14');
        Observer.Expect('destination exists', 'Yes');
        Observer.Expect('destination rows', '1');
        Observer.Verify();
    end;
}

// The call without a codeunit run around it, the subscribers B and C bound.
codeunit 80263 "LT CS Combined Direct"
{
    Subtype = Test;

    [Test]
    procedure CopyCompany_DirectCall_TwoManualBound()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS Combined Steps";
        B: Codeunit "LT CS Manual B";
        C: Codeunit "LT CS Manual C";
    begin
        Steps.Prepare('LT CS D Src', 'LT CS D Dst');
        BindSubscription(B);
        BindSubscription(C);
        Steps.SetupLog(Observer);
        Observer.Observe('copy', Format(Database.CopyCompany('LT CS D Src', 'LT CS D Dst')));
        Steps.CopyLog(Observer);
        UnbindSubscription(B);
        UnbindSubscription(C);
        Steps.Describe(Observer, 'LT CS D Dst');
        Steps.Finish('LT CS D Src', 'LT CS D Dst');
        Observer.Expect('setup log 1', 'static before0 cn=session');
        Observer.Expect('setup log 2', 'static before1 cn=session rec=LT CS D Src id=Yes');
        Observer.Expect('setup log 3', 'static before2 cn=session rec=LT CS D Src id=Yes rt=No');
        Observer.Expect('setup log 4', 'static after0 cn=session');
        Observer.Expect('setup log 5', 'static after1 cn=session rec=LT CS D Src id=No');
        Observer.Expect('setup log 6', 'static after2 cn=session rec=LT CS D Src id=No rt=No');
        Observer.Expect('setup log 7', 'static row before0 cn=session');
        Observer.Expect('setup log 8', 'static row before1 cn=session no=1');
        Observer.Expect('setup log 9', 'static row before2 cn=session no=1 rt=No');
        Observer.Expect('setup log 10', 'static row after0 cn=session');
        Observer.Expect('setup log 11', 'static row after1 cn=session no=1');
        Observer.Expect('setup log 12', 'static row after2 cn=session no=1 rt=No');
        Observer.Expect('setup log count', '12');
        Observer.Expect('copy', 'Yes');
        Observer.Expect('copy log 1', 'static before0 cn=session');
        Observer.Expect('copy log 2', 'static before1 cn=session rec=LT CS D Dst id=Yes');
        Observer.Expect('copy log 3', 'static before2 cn=session rec=LT CS D Dst id=Yes rt=Yes');
        Observer.Expect('copy log 4', 'manualB before2 cn=session rec=LT CS D Dst id=Yes rt=Yes');
        Observer.Expect('copy log 5', 'manualC before2 cn=session rec=LT CS D Dst id=Yes rt=Yes');
        Observer.Expect('copy log 6', 'static after0 cn=session');
        Observer.Expect('copy log 7', 'static after1 cn=session rec=LT CS D Dst id=No');
        Observer.Expect('copy log 8', 'static after2 cn=session rec=LT CS D Dst id=No rt=Yes');
        Observer.Expect('copy log 9', 'manualB after2 cn=session rec=LT CS D Dst id=No rt=Yes');
        Observer.Expect('copy log 10', 'manualC after2 cn=session rec=LT CS D Dst id=No rt=Yes');
        Observer.Expect('copy log count', '10');
        Observer.Expect('destination exists', 'Yes');
        Observer.Expect('destination rows', '1');
        Observer.Verify();
    end;
}

// The Copy Company report is the page route to the same copy; the subscriber B bound.
codeunit 80264 "LT CS Combined Report"
{
    Subtype = Test;

    var
        Messages: Text;

    [Test]
    [HandlerFunctions('MessageHandler')]
    procedure CopyCompany_ThroughCopyCompanyReport()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "LT CS Combined Steps";
        B: Codeunit "LT CS Manual B";
        Parameters: Text;
    begin
        Steps.Prepare('LT CS E Src', 'LT CS E Dst');
        BindSubscription(B);
        Steps.SetupLog(Observer);
        Parameters := '<?xml version="1.0" standalone="yes"?><ReportParameters name="Copy Company" id="357"><Options><Field name="NewCompanyName">' +
            'LT CS E Dst</Field></Options><DataItems><DataItem name="Company">VERSION(1) SORTING(Field1) WHERE(Field1=1(' + 'LT CS E Src' +
            '))</DataItem></DataItems></ReportParameters>';
        Report.Execute(Report::"Copy Company", Parameters);
        Steps.CopyLog(Observer);
        UnbindSubscription(B);
        Steps.Describe(Observer, 'LT CS E Dst');
        Steps.Finish('LT CS E Src', 'LT CS E Dst');
        Observer.Expect('setup log 1', 'static before0 cn=session');
        Observer.Expect('setup log 2', 'static before1 cn=session rec=LT CS E Src id=Yes');
        Observer.Expect('setup log 3', 'static before2 cn=session rec=LT CS E Src id=Yes rt=No');
        Observer.Expect('setup log 4', 'static after0 cn=session');
        Observer.Expect('setup log 5', 'static after1 cn=session rec=LT CS E Src id=No');
        Observer.Expect('setup log 6', 'static after2 cn=session rec=LT CS E Src id=No rt=No');
        Observer.Expect('setup log 7', 'static row before0 cn=session');
        Observer.Expect('setup log 8', 'static row before1 cn=session no=1');
        Observer.Expect('setup log 9', 'static row before2 cn=session no=1 rt=No');
        Observer.Expect('setup log 10', 'static row after0 cn=session');
        Observer.Expect('setup log 11', 'static row after1 cn=session no=1');
        Observer.Expect('setup log 12', 'static row after2 cn=session no=1 rt=No');
        Observer.Expect('setup log count', '12');
        Observer.Expect('copy log 1', 'static before0 cn=session');
        Observer.Expect('copy log 2', 'static before1 cn=session rec=LT CS E Dst id=Yes');
        Observer.Expect('copy log 3', 'static before2 cn=session rec=LT CS E Dst id=Yes rt=Yes');
        Observer.Expect('copy log 4', 'manualB before2 cn=session rec=LT CS E Dst id=Yes rt=Yes');
        Observer.Expect('copy log 5', 'static after0 cn=session');
        Observer.Expect('copy log 6', 'static after1 cn=session rec=LT CS E Dst id=No');
        Observer.Expect('copy log 7', 'static after2 cn=session rec=LT CS E Dst id=No rt=Yes');
        Observer.Expect('copy log 8', 'manualB after2 cn=session rec=LT CS E Dst id=No rt=Yes');
        Observer.Expect('copy log count', '8');
        Observer.Expect('destination exists', 'Yes');
        Observer.Expect('destination rows', '1');
        Observer.Verify();
    end;

    [MessageHandler]
    procedure MessageHandler(Text: Text[1024])
    begin
        Messages += Text + ';';
    end;
}
