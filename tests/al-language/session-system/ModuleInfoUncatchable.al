// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/moduleinfo/moduleinfo-data-type
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-integer-integer-string-table-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-isolated
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// What the error of a member read after a failed NavApp.GetModuleInfo does at boundaries other than asserterror, TryFunction and
// Codeunit.Run (ModuleInfoEmpty.al holds those). That read raises 'Unexpected CLR exception thrown.: System.NullReferenceException:
// Object reference not set to an instance of an object.'. Error('plain x') is the control beside it.
//   - A session StartSession started (tests N1, N2, R1; controls E1, E2, R2): it ends as with Error. StartSession returns true, the
//     starter has no last error, what the session wrote since its last Commit is gone and what it committed stays. The same with no
//     Record and with a Record handed over. StartSession in a test needs TestIsolation Disabled; BC 27 runs the test under 130450 and
//     refuses it (the #else branches, as RQ_D03 in codeunits/run-onrun/RqIsolationModes.al).
//   - An isolated event: Error is contained (test I1: the publisher goes on, the subscriber's write is undone). The NullReferenceException
//     is not contained. A page background task: Error goes to the task, the NullReferenceException reaches the test. A trapped
//     statement-form GetModuleInfo (asserterror, Codeunit.Run) leaves a variable whose later read raises it.
//     These end the test, so they are procedures without [Test] at the end of the codeunit: CI does not run them. Their results are
//     from a local BC 27.5, 28.5 and 29.0 on Linux, the same on all three.
//   - An isolated event traps the error of a statement-form GetModuleInfo; a ModuleInfo of a SingleInstance codeunit the
//     subscriber looked up into raises the NullReferenceException on a later read (StatementFormInIsolatedEvent).
//   - Number sequences, from a test with TransactionModel AutoCommit that fails by the read (same three versions; each is the
//     same when the test fails by Error instead):
//     S1 (SequenceDrawnThenNullReference): the test inserts a sequence (start 1, increment 1), draws twice and fails. The next
//        test's Next is 3.
//     S2 (SequenceRestartedThenNullReference): an earlier test inserted the sequence, drew three times and committed. The
//        test restarts it at 10, draws once and fails. The next test's Next is 11.
// Object ids: table 97979, page 97979, codeunits 97962, 97968, 97969, 97979, 97982 to 97984, 97986, 97992, 97994, 97995, 97999.
// BC versions: 27, 28, 29

table 97979 "LT MIU Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

codeunit 97994 "LT MIU Writes"
{
    procedure Add(RowCode: Code[20])
    var
        Row: Record "LT MIU Row";
    begin
        Row."Code" := RowCode;
        Row.Insert();
    end;

    procedure Has(RowCode: Code[20]): Text
    var
        Row: Record "LT MIU Row";
    begin
        exit(Format(Row.Get(RowCode)));
    end;

    procedure FailedRead()
    var
        Info: ModuleInfo;
    begin
        if NavApp.GetModuleInfo('{0D6F1E2A-0000-4000-8000-0000000000AB}', Info) then;
        if Info.Name() = '' then;
    end;
}

codeunit 97979 "LT MIU Session NRE"
{
    trigger OnRun()
    var
        Writes: Codeunit "LT MIU Writes";
    begin
        Writes.Add('N1-A');
        Writes.FailedRead();
    end;
}

codeunit 97982 "LT MIU Session NRE Commit"
{
    trigger OnRun()
    var
        Writes: Codeunit "LT MIU Writes";
    begin
        Writes.Add('N2-A');
        Commit();
        Writes.Add('N2-B');
        Writes.FailedRead();
    end;
}

codeunit 97983 "LT MIU Session Err"
{
    trigger OnRun()
    var
        Writes: Codeunit "LT MIU Writes";
    begin
        Writes.Add('E1-A');
        Error('plain x');
    end;
}

codeunit 97962 "LT MIU Session Same Text"
{
    trigger OnRun()
    begin
        // A plain Error that carries the text of the read's own error.
        Error('Unexpected CLR exception thrown.: System.NullReferenceException: Object reference not set to an instance of an object.');
    end;
}

codeunit 97984 "LT MIU Session Err Commit"
{
    trigger OnRun()
    var
        Writes: Codeunit "LT MIU Writes";
    begin
        Writes.Add('E2-A');
        Commit();
        Writes.Add('E2-B');
        Error('plain x');
    end;
}

codeunit 97986 "LT MIU Session Row"
{
    TableNo = "LT MIU Row";

    trigger OnRun()
    var
        Writes: Codeunit "LT MIU Writes";
    begin
        Writes.Add(CopyStr(Rec."Code" + '-A', 1, 20));
        Commit();
        Writes.Add(CopyStr(Rec."Code" + '-B', 1, 20));
        if Rec."Code" = 'R1' then
            Writes.FailedRead();
        Error('plain x');
    end;
}

codeunit 97995 "LT MIU Publisher"
{
    procedure Raise(UseRead: Boolean)
    begin
        OnIsolated(UseRead);
    end;

    [IntegrationEvent(false, false, true)]
    local procedure OnIsolated(UseRead: Boolean)
    begin
    end;

    procedure RaiseStatement()
    begin
        OnIsolatedStatement();
    end;

    [IntegrationEvent(false, false, true)]
    local procedure OnIsolatedStatement()
    begin
    end;
}

codeunit 97999 "LT MIU Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT MIU Publisher", 'OnIsolated', '', false, false)]
    local procedure FailAfterAWrite(UseRead: Boolean)
    var
        Writes: Codeunit "LT MIU Writes";
    begin
        Writes.Add('ISO');
        if UseRead then
            Writes.FailedRead();
        Error('plain x');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT MIU Publisher", 'OnIsolatedStatement', '', false, false)]
    local procedure LookUpInStatementForm()
    var
        Holder: Codeunit "LT MIU Holder";
    begin
        Holder.Lookup();
    end;
}

codeunit 97969 "LT MIU Holder"
{
    SingleInstance = true;

    var
        Info: ModuleInfo;

    procedure Lookup()
    begin
        NavApp.GetModuleInfo('{0D6F1E2A-0000-4000-8000-0000000000AB}', Info);
    end;

    procedure Read()
    begin
        if Info.Name() = '' then;
    end;
}

codeunit 97968 "LT MIU Task"
{
    trigger OnRun()
    var
        Writes: Codeunit "LT MIU Writes";
    begin
        Writes.FailedRead();
    end;
}

page 97979 "LT MIU Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT MIU Row";

    layout
    {
        area(Content)
        {
            field(RowCode; Rec."Code") { ApplicationArea = All; }
        }
    }
}

codeunit 97992 "LT MIU ModuleInfo Error Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure N1_SessionNullReference_RowRolledBack()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Clean();
        if Run(Codeunit::"LT MIU Session NRE", Observer) then begin
            Observer.Observe('row_a', Writes.Has('N1-A'));
        end;
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('row_a', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure N2_SessionNullReferenceAfterCommit_CommittedRowStays()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Clean();
        if Run(Codeunit::"LT MIU Session NRE Commit", Observer) then begin
            Observer.Observe('row_a', Writes.Has('N2-A'));
            Observer.Observe('row_b', Writes.Has('N2-B'));
        end;
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('row_a', 'Yes');
        Observer.Expect('row_b', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure E1_SessionError_RowRolledBack()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Clean();
        if Run(Codeunit::"LT MIU Session Err", Observer) then begin
            Observer.Observe('row_a', Writes.Has('E1-A'));
        end;
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('row_a', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure E2_SessionErrorAfterCommit_CommittedRowStays()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Clean();
        if Run(Codeunit::"LT MIU Session Err Commit", Observer) then begin
            Observer.Observe('row_a', Writes.Has('E2-A'));
            Observer.Observe('row_b', Writes.Has('E2-B'));
        end;
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('row_a', 'Yes');
        Observer.Expect('row_b', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure R1_SessionWithRecordNullReference_CommittedRowStays()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Clean();
        if RunWithRow('R1', Observer) then begin
            Observer.Observe('row_a', Writes.Has('R1-A'));
            Observer.Observe('row_b', Writes.Has('R1-B'));
        end;
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('row_a', 'Yes');
        Observer.Expect('row_b', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure R2_SessionWithRecordError_CommittedRowStays()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Clean();
        if RunWithRow('R2', Observer) then begin
            Observer.Observe('row_a', Writes.Has('R2-A'));
            Observer.Observe('row_b', Writes.Has('R2-B'));
        end;
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('row_a', 'Yes');
        Observer.Expect('row_b', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure I1_IsolatedEventError_PublisherGoesOn()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "LT MIU Publisher";
    begin
        Clean();
        ClearLastError();
        Publisher.Raise(false);
        Observer.Observe('last_error', GetLastErrorText());
        Observer.Observe('row', Writes.Has('ISO'));
        Observer.Expect('last_error', 'plain x');
        Observer.Expect('row', 'No');
        Observer.Verify();
    end;

    // The procedures below end the test that calls them, see the header.
    procedure IsolatedEventNullReference()
    var
        Publisher: Codeunit "LT MIU Publisher";
    begin
        Clean();
        Publisher.Raise(true);
    end;

    procedure PageBackgroundTaskNullReference(Enqueue: Boolean)
    var
        Card: TestPage "LT MIU Card";
        Parameters: Dictionary of [Text, Text];
        Results: Dictionary of [Text, Text];
    begin
        Card.OpenView();
        Results := Card.RunPageBackgroundTask(Codeunit::"LT MIU Task", Parameters, Enqueue);
    end;

    procedure StatementFormUnderAssertError()
    var
        Info: ModuleInfo;
    begin
        asserterror NavApp.GetModuleInfo('{0D6F1E2A-0000-4000-8000-0000000000AB}', Info);
        if Info.Name() = '' then;
    end;

    procedure StatementFormInIsolatedEvent()
    var
        Publisher: Codeunit "LT MIU Publisher";
        Holder: Codeunit "LT MIU Holder";
    begin
        Commit();
        Publisher.RaiseStatement();
        Holder.Read();
    end;

    // S1, to be called from a test with TransactionModel AutoCommit.
    procedure SequenceDrawnThenNullReference()
    var
        N: BigInteger;
    begin
        NumberSequence.Insert('LTMIU-S1', 1, 1);
        N := NumberSequence.Next('LTMIU-S1');
        N := NumberSequence.Next('LTMIU-S1');
        Writes.FailedRead();
    end;

    // S2, to be called from a test with TransactionModel AutoCommit, after 'LTMIU-S2' was inserted, drawn three times and committed.
    procedure SequenceRestartedThenNullReference()
    var
        N: BigInteger;
    begin
        NumberSequence.Restart('LTMIU-S2', 10);
        N := NumberSequence.Next('LTMIU-S2');
        Writes.FailedRead();
    end;

    [Test]
    procedure E3_SessionErrorWithTheReadsText_StarterSeesNothing()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Clean();
        Writes.Add('E3-SEED');
        Commit();
        if Run(Codeunit::"LT MIU Session Same Text", Observer) then begin
            Observer.Observe('last_error', GetLastErrorText());
            Observer.Observe('seed_row', Writes.Has('E3-SEED'));
        end;
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('last_error', '');
        Observer.Expect('seed_row', 'Yes');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    local procedure Clean()
    var
        Row: Record "LT MIU Row";
    begin
        Row.DeleteAll();
        Commit();
    end;

    local procedure Run(CodeunitId: Integer; var Observer: Codeunit "Probe Observer"): Boolean
    var
        SessionId: Integer;
        Started: Boolean;
    begin
        ClearLastError();
        Started := TryStart(SessionId, CodeunitId);
        exit(Finish(Started, SessionId, Observer));
    end;

    local procedure RunWithRow(RowCode: Code[20]; var Observer: Codeunit "Probe Observer"): Boolean
    var
        Row: Record "LT MIU Row";
        SessionId: Integer;
        Started: Boolean;
    begin
        Row."Code" := RowCode;
        ClearLastError();
        Started := TryStartWithRow(SessionId, Row);
        exit(Finish(Started, SessionId, Observer));
    end;

    [TryFunction]
    local procedure TryStart(var SessionId: Integer; CodeunitId: Integer)
    begin
        Session.StartSession(SessionId, CodeunitId);
    end;

    [TryFunction]
    local procedure TryStartWithRow(var SessionId: Integer; var Row: Record "LT MIU Row")
    begin
        Session.StartSession(SessionId, Codeunit::"LT MIU Session Row", CompanyName(), Row);
    end;

    // Waits up to 30 seconds for the session to end and observes what the starter sees.
    local procedure Finish(Started: Boolean; SessionId: Integer; var Observer: Codeunit "Probe Observer"): Boolean
    var
        Tries: Integer;
    begin
        Observer.Observe('start_ok', Format(Started));
        Observer.ObserveError('start');
        if not Started then
            exit(false);
        while Session.IsSessionActive(SessionId) and (Tries < 300) do begin
            Sleep(100);
            Tries += 1;
        end;
        SelectLatestVersion();
        Observer.Observe('session_ended', Format(not Session.IsSessionActive(SessionId)));
        exit(true);
    end;

    local procedure ExpectStartedAndEnded(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('start_ok', 'Yes');
        Observer.Expect('start|text', '');
        Observer.Expect('start|code', '');
        Observer.Expect('session_ended', 'Yes');
    end;

    local procedure ExpectRefused(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('start_ok', 'No');
        Observer.Expect('start|text', 'Sessions can only be started in tests that are run by a TestRunner that has TestIsolation set to Disabled.');
        Observer.Expect('start|code', 'TestStartSessionNotAllowed');
    end;

    var
        Writes: Codeunit "LT MIU Writes";
}
