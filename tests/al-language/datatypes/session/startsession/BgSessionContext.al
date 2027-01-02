// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-getexecutioncontext-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-getcurrentmoduleexecutioncontext-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-integer-integer-string-table-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (al-runner issue 12176): what Session.GetExecutionContext() and Session.GetCurrentModuleExecutionContext() answer in a session
//   that Session.StartSession started, in company-open subscribers and in OnRun of the started codeunit; the test session is the control.
//   Each log line reads: place = execution context|current module execution context|client type.
// BC behavior:
//   - Both calls answer Normal everywhere: in the test session and in the started session.
//   - The started session runs, in this order, Company Triggers OnCompanyOpen, System Initialization OnAfterLogin, Company Triggers
//     OnCompanyOpenCompleted and then OnRun. Its client type is Background.
// Harness (see BgSessionRollback.al): StartSession in a test needs TestIsolation = Disabled, so the StartSession test is BC 28+.
// The subscribers write only while the row "ON" of "LT ECX Arm" exists, which only these tests insert.
// Not measured: a job queue or task scheduler session; a web service or API session; install and upgrade.
// Object ids 90850-90857.
// BC versions: 27.5, 28.5, 29.0

// local object: rows written by another session.
table 90850 "LT ECX Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; "Session"; Integer) { }
        field(3; "At"; Text[50]) { }
        field(4; "Values"; Text[100]) { }
    }
    keys { key(PK; "Entry No.") { Clustered = true; } }
}

table 90851 "LT ECX Arm"
{
    DataClassification = SystemMetadata;
    fields { field(1; "Key"; Code[10]) { } }
    keys { key(PK; "Key") { Clustered = true; } }
}

codeunit 90852 "LT ECX Note"
{
    procedure Values(): Text
    begin
        exit(Format(Session.GetExecutionContext()) + '|' + Format(Session.GetCurrentModuleExecutionContext()) + '|' + Format(Session.CurrentClientType()));
    end;

    procedure Note(At: Text)
    var
        Arm: Record "LT ECX Arm";
        Row: Record "LT ECX Row";
    begin
        // a session without permission on these tables writes nothing
        if not (Arm.ReadPermission() and Row.WritePermission()) then
            exit;
        if not Arm.Get('ON') then
            exit;
        Row."Session" := SessionId();
        Row."At" := CopyStr(At, 1, 50);
        Row."Values" := CopyStr(Values(), 1, 100);
        Row.Insert();
    end;
}

codeunit 90853 "LT ECX Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpen', '', false, false)]
    local procedure Open()
    var
        N: Codeunit "LT ECX Note";
    begin
        N.Note('OnCompanyOpen');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpenCompleted', '', false, false)]
    local procedure OpenCompleted()
    var
        N: Codeunit "LT ECX Note";
    begin
        N.Note('OnCompanyOpenCompleted');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure AfterLogin()
    var
        N: Codeunit "LT ECX Note";
    begin
        N.Note('OnAfterLogin');
    end;
}

codeunit 90854 "LT ECX Target"
{
    trigger OnRun()
    var
        N: Codeunit "LT ECX Note";
    begin
        N.Note('OnRun');
    end;
}

codeunit 90857 "LT ECX Harness"
{
    procedure Arm()
    var
        ArmRow: Record "LT ECX Arm";
        Row: Record "LT ECX Row";
    begin
        Row.DeleteAll();
        ArmRow.DeleteAll();
        ArmRow."Key" := 'ON';
        ArmRow.Insert();
        Commit();
    end;

    // The rows that the given session wrote, in the order it wrote them; disarms the subscribers.
    procedure ObserveRows(Id: Integer; var Observer: Codeunit "Probe Observer")
    var
        ArmRow: Record "LT ECX Arm";
        Row: Record "LT ECX Row";
        Number: Integer;
    begin
        SelectLatestVersion();
        ArmRow.DeleteAll();
        Commit();
        Row.SetRange("Session", Id);
        if Row.FindSet() then
            repeat
                Number += 1;
                Observer.Observe('l' + Format(Number), Row."At" + ' = ' + Row."Values");
            until Row.Next() = 0;
        Observer.Observe('lines', Format(Number));
    end;
}

codeunit 90855 "LT ECX Tests"
{
    Subtype = Test;

    [Test]
    procedure ExecutionContext_TestSession()
    var
        Harness: Codeunit "LT ECX Harness";
        Note: Codeunit "LT ECX Note";
        Observer: Codeunit "Probe Observer";
    begin
        Harness.Arm();
        Observer.Observe('direct', Note.Values());
        Codeunit.Run(Codeunit::"LT ECX Target");
        Harness.ObserveRows(SessionId(), Observer);
        Observer.Expect('direct', 'Normal|Normal|Web');
        Observer.Expect('l1', 'OnRun = Normal|Normal|Web');
        Observer.Expect('lines', '1');
        Observer.Verify();
    end;
}

#if BC28PLUS // BC 27 legs have no TestRunnerHub, and StartSession is refused under 130450 (BgSessionRollback.al)
codeunit 90856 "LT ECX Started Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure ExecutionContext_StartedSession()
    var
        Harness: Codeunit "LT ECX Harness";
        Observer: Codeunit "Probe Observer";
        Id: Integer;
        Waits: Integer;
    begin
        Harness.Arm();
        Observer.Observe('started', Format(Session.StartSession(Id, Codeunit::"LT ECX Target")));
        while Session.IsSessionActive(Id) and (Waits < 60) do begin
            Sleep(500);
            Waits += 1;
        end;
        Observer.Observe('active', Format(Session.IsSessionActive(Id)));
        Harness.ObserveRows(Id, Observer);
        Observer.Expect('started', 'Yes');
        Observer.Expect('active', 'No');
        Observer.Expect('l1', 'OnCompanyOpen = Normal|Normal|Background');
        Observer.Expect('l2', 'OnAfterLogin = Normal|Normal|Background');
        Observer.Expect('l3', 'OnCompanyOpenCompleted = Normal|Normal|Background');
        Observer.Expect('l4', 'OnRun = Normal|Normal|Background');
        Observer.Expect('lines', '4');
        Observer.Verify();
    end;
}
#endif
