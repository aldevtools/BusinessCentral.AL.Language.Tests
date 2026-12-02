// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-copycompany-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); objects of LtCsObjects.al
// Probe (al-runner issue 9687): which insert subscribers Database.CopyCompany raises, with a static subscriber, one manual subscriber codeunit and
//   three. The Company table insert events in the shapes no parameter, Rec, Rec and RunTrigger, Before and After, and the same events of a per company
//   table the copy carries along. Every observation is the log of the subscribers in call order: the subscriber, the company the session is in (cn),
//   the Name of the Rec it got (rec), whether Rec.Id was still empty (id) and RunTrigger (rt). "session" is the company the test runs in.
//   One copy per test codeunit (a second copy in one session did not complete on BC 29.0, see Y22CopyCompany.al), with company names no other test uses.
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
        Observer.Observe('setup log', Log.Take());
    end;

    procedure CopyLog(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('copy log', Log.Take());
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
    end;

    [MessageHandler]
    procedure MessageHandler(Text: Text[1024])
    begin
        Messages += Text + ';';
    end;
}
