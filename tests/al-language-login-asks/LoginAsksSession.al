// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
//   (GetDatabaseTableTriggerSetup of codeunit "Global Triggers"; OnCompanyOpen of codeunit "Company Triggers"; OnAfterLogin of
//   codeunit "System Initialization")
// Scope: in-scope
// Fixtures used: tests/al-language-login-asks-fixture (its subscribers, log and tables).
// Probe: al-runner issue 10624. When BC makes the asks of the first login relative to OnCompanyOpen, and what the writes of a
//   subscriber leave that runs inside an ask.
// Cells: R1 the ask for 2000000073 runs before OnCompanyOpen, the 15 others after it and before OnAfterLogin and
//   OnCompanyOpenCompleted; R2 a work date set in the 2000000073 ask is lost, one set in the 472 ask stays; R3 an insert inside
//   an ask asks no setup for its table, and the row stays; R4 a manual binding and a SingleInstance write made inside an ask stay.
// Measured on BC 28.5 outside CI (standalone app with the same Microsoft apps), with the subscribers in the app of the tests.
//   This job is the first measurement with them in a dependency app, and on BC 27.5 and 29.0.
// Not measured: a database without System Application Test Library (the job test-login-holders asserts the list of asks there);
//   Tests-TestLibraries or other Microsoft apps installed; whether a later write to the table of R3 asks; a work date set in the
//   472 ask as a test sees it (OnCompanyOpenCompleted sets another one here); a second session.
// BC versions: 27 - 29

codeunit 98330 "LAE T First Session"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure T01_AskForUserPersonalizationRunsBeforeCompanyOpen()
    var
        Log: Codeunit "LAE Log";
    begin
        Check('logins', Format(Log.Count('login')), '1');
        Check('company opens', Format(Log.Count('open-begin')), '1');
        Check('asked before OnCompanyOpen', Log.AsksBefore('open-begin'), '2000000073');
    end;

    [Test]
    procedure T02_OtherAsksRunAfterCompanyOpenBeforeTheLogin()
    var
        Log: Codeunit "LAE Log";
    begin
        Check('asked before the login', Log.AsksBefore('login'), '2000000073,9008,9150,9152,9151,9153,472,2000000175,2000000184,2000000185,1990,3712,1997,1991,1992,1996');
        CheckOrder(Log.Position('open-end'), Log.Position('ask 9008'), 'OnCompanyOpen ends before the ask for 9008');
        CheckOrder(Log.Position('ask 1996'), Log.Position('login'), 'the last ask runs before OnAfterLogin');
        CheckOrder(Log.Position('login'), Log.Position('done-begin'), 'OnAfterLogin runs before OnCompanyOpenCompleted');
    end;

    [Test]
    procedure T03_WorkDateSetInTheAskForUserPersonalizationIsLost()
    var
        Log: Codeunit "LAE Log";
    begin
        Check('work date the ask sees', Format(Log.WorkDateAt('ask 2000000073'), 0, 9), Format(Today(), 0, 9));
        Check('work date at the end of the ask', Format(Log.WorkDateAt('inA-end'), 0, 9), '2020-01-01');
        Check('work date of the ask is still there at OnCompanyOpen', Format(Log.WorkDateAt('open-begin') = 20200101D, 0, 9), 'false');
    end;

    [Test]
    procedure T04_WorkDateSetInTheAskForJobQueueStays()
    var
        Log: Codeunit "LAE Log";
    begin
        Check('work date at OnAfterLogin', Format(Log.WorkDateAt('login'), 0, 9), '2020-02-02');
    end;

    [Test]
    procedure T05_InsertInsideAnAskAsksNothingAndStays()
    var
        Log: Codeunit "LAE Log";
        A: Record "LAE Inserted A";
        B: Record "LAE Inserted B";
    begin
        Check('inserts inside the asks', Format(Log.Count('inA-insert=true') + Log.Count('inB-insert=true')), '2');
        Check('asks for the table inserted in the 2000000073 ask', Format(Log.Count('ask 98320')), '0');
        Check('asks for the table inserted in the 472 ask', Format(Log.Count('ask 98321')), '0');
        Check('rows the test reads', Format(A.Count()) + Format(B.Count()), '11');
    end;

    [Test]
    procedure T06_BindingMadeInAnAskStays()
    var
        Log: Codeunit "LAE Log";
        Late: Record "LAE Written Late";
    begin
        Check('binds inside the asks', Format(Log.Count('inA-bind=true') + Log.Count('inB-bind=true')), '2');
        Check('binding of the 2000000073 ask hears the ask for 9008', Format(Log.Count('bound A 9008')), '1');
        Late."No." := 1;
        Late.Insert();
        Check('asks for the table the test writes', Format(Log.Count('ask 98324')), '1');
        Check('binding of the 2000000073 ask hears it', Format(Log.Count('bound A 98324')), '1');
        Check('binding of the 472 ask hears it', Format(Log.Count('bound B 98324')), '1');
    end;

    [Test]
    procedure T07_SingleInstanceWritesMadeInTheAsksStay()
    var
        Written: Codeunit "LAE Written";
    begin
        Check('value the test reads', Written.Get(), 'AB');
    end;

    local procedure Check(Cell: Text; Actual: Text; Expected: Text)
    begin
        if Actual <> Expected then
            Error('%1: expected <%2>, got <%3>.', Cell, Expected, Actual);
    end;

    local procedure CheckOrder(Earlier: Integer; Later: Integer; Cell: Text)
    begin
        if (Earlier = 0) or (Earlier >= Later) then
            Error('%1: got positions %2 and %3.', Cell, Earlier, Later);
    end;
}
