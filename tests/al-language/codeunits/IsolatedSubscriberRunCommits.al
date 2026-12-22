// Probe: commits inside a failing isolated event subscriber that are not an AL Commit() statement (AL Runner issue 10987, pull request
//   10992)
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-isolated
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/codeunit/codeunit-run-integer-table-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/
//   session-startsession-integer-integer-string-table-method
// Scope: in-scope
// Fixtures used: table 69622 "TxB Row" (events/isolated-events/IsolatedCommitBoundaries.al); codeunits 69641 and 69642 (tests), 69643
//   (publisher), 69644 (subscriber), 69645..69649 (the codeunits the subscriber runs), 69652 (what the subscriber saw of a session); Probe
//   Observer (69160)
//
// codeunits/IsolatedSubscriberWriteKinds.al and events/isolated-events/IsolatedCommitBoundaries.al measure an isolated subscriber whose commit
// is an AL Commit(). Here the commit is a Codeunit.Run whose return value is used, or a background session the subscriber starts.
// Every cell starts with rows 1, 2 and 3 committed by the caller (Source 'caller') and no pending write at the raise. "rows" lists the
// rows the cell can leave (1, 2, 3, 10, 20, 30, 31) that exist, each with its Source. "X30" is a codeunit that inserts row 30.
//   R cells: "used" is `if Codeunit.Run(..) then;`, "statement" is `Codeunit.Run(..);`. K1 and K3 are R1 and R3 without the Error.
//   S cells: the subscriber starts a session that runs X30, waits until it ended, and goes on. As in
//   session-system/background-session/BgSessionBoundaries.al: StartSession needs TestIsolation = Disabled, and BC 27 refuses it in this
//   harness (TestStartSessionNotAllowed).
// PREDICTED, not measured yet: every commit is durable, the one of a used Codeunit.Run too, and an error undoes only the writes since the
//   last one. In R10 and R11 nothing has committed, so everything the subscriber did is undone.
// Not here: a used Codeunit.Run with a write pending before it, which raises an error of its own.
// BC versions: 27.5, 28.5, 29.0

// local object: the isolated event.
codeunit 69643 "TxB Run Publisher"
{
    procedure Raise(Scenario: Code[10])
    begin
        OnRunCell(Scenario);
    end;

    [IntegrationEvent(false, false, true)]
    local procedure OnRunCell(Scenario: Code[10])
    begin
    end;
}

// local object: the subscriber under test.
codeunit 69644 "TxB Run Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"TxB Run Publisher", 'OnRunCell', '', false, false)]
    local procedure OnRunCell(Scenario: Code[10])
    begin
        case Scenario of
            'R1':
                begin
                    if Codeunit.Run(Codeunit::"TxB Run X30") then;
                    Fail();
                end;
            'R2':
                begin
                    if Codeunit.Run(Codeunit::"TxB Run Nothing") then;
                    Ins(20);
                    Fail();
                end;
            'R3':
                begin
                    Ins(10);
                    Commit();
                    if Codeunit.Run(Codeunit::"TxB Run X30") then;
                    Ins(20);
                    Fail();
                end;
            'R4':
                begin
                    Ins(10);
                    Commit();
                    if Codeunit.Run(Codeunit::"TxB Run Nothing") then;
                    Ins(20);
                    Fail();
                end;
            'R5':
                begin
                    if Codeunit.Run(Codeunit::"TxB Run X30 Fail") then;
                    Ins(20);
                    Fail();
                end;
            'R6':
                begin
                    Ins(10);
                    Commit();
                    if Codeunit.Run(Codeunit::"TxB Run X30 Fail") then;
                    Ins(20);
                    Fail();
                end;
            'R7':
                begin
                    if Codeunit.Run(Codeunit::"TxB Run X30") then;
                    if Codeunit.Run(Codeunit::"TxB Run X31") then;
                    Fail();
                end;
            'R8':
                begin
                    if Codeunit.Run(Codeunit::"TxB Run Commits") then;
                    Fail();
                end;
            'R9':
                begin
                    RunOneDown();
                    Fail();
                end;
            'R10':
                begin
                    Codeunit.Run(Codeunit::"TxB Run X30");
                    Fail();
                end;
            'R11':
                begin
                    Ins(10);
                    Codeunit.Run(Codeunit::"TxB Run X30");
                    Fail();
                end;
            'K1':
                begin
                    if Codeunit.Run(Codeunit::"TxB Run X30") then;
                end;
            'K3':
                begin
                    Ins(10);
                    Commit();
                    if Codeunit.Run(Codeunit::"TxB Run X30") then;
                    Ins(20);
                end;
            'S1':
                begin
                    RunSession();
                    Fail();
                end;
            'S2':
                begin
                    Ins(10);
                    Commit();
                    RunSession();
                    Ins(20);
                    Fail();
                end;
            'S3':
                begin
                    RunSession();
                end;
            else
                Error('unknown scenario %1', Scenario);
        end;
    end;

    local procedure RunOneDown()
    begin
        RunTwoDown();
    end;

    local procedure RunTwoDown()
    begin
        if Codeunit.Run(Codeunit::"TxB Run X30") then;
    end;

    // Starts the session, waits up to 30 seconds for its end, and keeps what it saw for the test.
    local procedure RunSession()
    var
        Seen: Codeunit "TxB Run Seen";
        SessionId: Integer;
        Tries: Integer;
    begin
        if not TryStart(SessionId) then begin
            Seen.Keep('No', 'not started', GetLastErrorCode());
            ClearLastError();
            exit;
        end;
        while Session.IsSessionActive(SessionId) and (Tries < 300) do begin
            Sleep(100);
            Tries += 1;
        end;
        Seen.Keep('Yes', Format(not Session.IsSessionActive(SessionId)), '');
    end;

    [TryFunction]
    local procedure TryStart(var SessionId: Integer)
    begin
        Session.StartSession(SessionId, Codeunit::"TxB Run X30", CompanyName());
    end;

    local procedure Fail()
    begin
        Error('txb run subscriber fails');
    end;

    local procedure Ins(EntryNo: Integer)
    var
        Row: Record "TxB Row";
    begin
        Row."Entry No." := EntryNo;
        Row.Source := 'subscriber';
        Row.Insert();
    end;
}

// local object: inserts row 30.
codeunit 69645 "TxB Run X30"
{
    trigger OnRun()
    var
        Row: Record "TxB Row";
    begin
        Row."Entry No." := 30;
        Row.Source := 'run';
        Row.Insert();
    end;
}

// local object: writes nothing.
codeunit 69646 "TxB Run Nothing"
{
    trigger OnRun()
    begin
    end;
}

// local object: inserts row 30 and raises.
codeunit 69647 "TxB Run X30 Fail"
{
    trigger OnRun()
    var
        Row: Record "TxB Row";
    begin
        Row."Entry No." := 30;
        Row.Source := 'run';
        Row.Insert();
        Error('txb run codeunit fails');
    end;
}

// local object: inserts row 31.
codeunit 69648 "TxB Run X31"
{
    trigger OnRun()
    var
        Row: Record "TxB Row";
    begin
        Row."Entry No." := 31;
        Row.Source := 'run';
        Row.Insert();
    end;
}

// local object: inserts row 30, commits, inserts row 31.
codeunit 69649 "TxB Run Commits"
{
    trigger OnRun()
    var
        Row: Record "TxB Row";
    begin
        Row."Entry No." := 30;
        Row.Source := 'run';
        Row.Insert();
        Commit();
        Row."Entry No." := 31;
        Row.Source := 'run';
        Row.Insert();
    end;
}

// local object: what the subscriber saw of the session it started; a single instance, so it outlives the subscriber's error.
codeunit 69652 "TxB Run Seen"
{
    SingleInstance = true;

    var
        StartedText: Text;
        EndedText: Text;
        CodeText: Text;

    procedure Keep(Started: Text; Ended: Text; ErrorCode: Text)
    begin
        StartedText := Started;
        EndedText := Ended;
        CodeText := ErrorCode;
    end;

    procedure Report(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('start_ok', StartedText);
        Observer.Observe('session_ended', EndedText);
        Observer.Observe('start|code', CodeText);
    end;
}

codeunit 69641 "TxB Run Commit Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure IsolatedSubscriber_UsedRun_NothingBefore()
    // CLAIM: (R1) A used Run of X30 with nothing written before, then Error: row 30 stays.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RaiseAndObserve('R1', Observer);
        Observer.Expect('last error', 'txb run subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,30=run');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_UsedRunThatWritesNothing_InsertThenError()
    // CLAIM: (R2) A used Run of a codeunit that writes nothing, insert row 20, Error: row 20 is rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RaiseAndObserve('R2', Observer);
        Observer.Expect('last error', 'txb run subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_CommitThenUsedRun()
    // CLAIM: (R3) Insert 10, Commit, a used Run of X30, insert 20, Error: rows 10 and 30 stay and row 20 is rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RaiseAndObserve('R3', Observer);
        Observer.Expect('last error', 'txb run subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,10=subscriber,30=run');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_CommitThenUsedRunThatWritesNothing()
    // CLAIM: (R4) Insert 10, Commit, a used Run of a codeunit that writes nothing, insert 20, Error: row 10 stays.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RaiseAndObserve('R4', Observer);
        Observer.Expect('last error', 'txb run subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,10=subscriber');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_UsedRunThatFails()
    // CLAIM: (R5) A used Run that inserts row 30 and raises, insert row 20, Error: neither row stays.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RaiseAndObserve('R5', Observer);
        Observer.Expect('last error', 'txb run subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_CommitThenUsedRunThatFails()
    // CLAIM: (R6) Insert 10, Commit, a used Run that inserts 30 and raises, insert 20, Error: only row 10 stays of the three.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RaiseAndObserve('R6', Observer);
        Observer.Expect('last error', 'txb run subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,10=subscriber');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_TwoUsedRuns()
    // CLAIM: (R7) A used Run that inserts row 30, a used Run that inserts row 31, Error: both rows stay.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RaiseAndObserve('R7', Observer);
        Observer.Expect('last error', 'txb run subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,30=run,31=run');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_CommitInsideUsedRun()
    // CLAIM: (R8) A used Run of a codeunit that inserts 30, commits and inserts 31, then Error: both rows stay.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RaiseAndObserve('R8', Observer);
        Observer.Expect('last error', 'txb run subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,30=run,31=run');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_UsedRunTwoHelpersDown()
    // CLAIM: (R9) The used Run of X30 two helper levels below the subscriber, then Error: row 30 stays.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RaiseAndObserve('R9', Observer);
        Observer.Expect('last error', 'txb run subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,30=run');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_StatementRun_NothingBefore()
    // CLAIM: (R10) A Run of X30 as a statement with nothing written before, then Error: row 30 is rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RaiseAndObserve('R10', Observer);
        Observer.Expect('last error', 'txb run subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_InsertThenStatementRun()
    // CLAIM: (R11) Insert 10 without a Commit, a Run of X30 as a statement, Error: rows 10 and 30 are rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RaiseAndObserve('R11', Observer);
        Observer.Expect('last error', 'txb run subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_UsedRunWithoutError_Control()
    // CLAIM: (K1) The control of R1 without the Error: row 30 stays and there is no last error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RaiseAndObserve('K1', Observer);
        Observer.Expect('last error', '');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,30=run');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_CommitThenUsedRunWithoutError_Control()
    // CLAIM: (K3) The control of R3 without the Error: rows 10, 20 and 30 stay and there is no last error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        RaiseAndObserve('K3', Observer);
        Observer.Expect('last error', '');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,10=subscriber,20=subscriber,30=run');
        Observer.Verify();
    end;

    // Rows 1, 2 and 3 committed, then the raise; observes the last error and the rows.
    local procedure RaiseAndObserve(Scenario: Code[10]; var Observer: Codeunit "Probe Observer")
    var
        Publisher: Codeunit "TxB Run Publisher";
    begin
        Seed();
        Publisher.Raise(Scenario);
        Observer.Observe('last error', GetLastErrorText());
        Observer.Observe('rows', Rows());
    end;

    local procedure Seed()
    var
        Row: Record "TxB Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := 1 to 3 do begin
            Row."Entry No." := i;
            Row.Source := 'caller';
            Row.Insert();
        end;
        Commit();
        ClearLastError();
    end;

    local procedure Rows(): Text
    var
        Listed: Text;
    begin
        AddRow(Listed, 1);
        AddRow(Listed, 2);
        AddRow(Listed, 3);
        AddRow(Listed, 10);
        AddRow(Listed, 20);
        AddRow(Listed, 30);
        AddRow(Listed, 31);
        exit(Listed);
    end;

    local procedure AddRow(var Listed: Text; EntryNo: Integer)
    var
        Row: Record "TxB Row";
    begin
        if not Row.Get(EntryNo) then
            exit;
        if Listed <> '' then
            Listed += ',';
        Listed += Format(EntryNo) + '=' + Row.Source;
    end;
}

codeunit 69642 "TxB Run Session Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure IsolatedSubscriber_StartSession_NothingBefore()
    // CLAIM: (S1) Nothing written before, a session that inserts row 30, waited for, then Error: row 30 stays. That is BC 28 and later; BC
    //   27 refuses the StartSession, so no row 30 there.
    var
        Observer: Codeunit "Probe Observer";
        Seen: Codeunit "TxB Run Seen";
    begin
        RaiseAndObserve('S1', Observer);
        Seen.Report(Observer);
        Observer.Expect('last error', 'txb run subscriber fails');
#if BC28PLUS
        Observer.Expect('start_ok', 'Yes');
        Observer.Expect('session_ended', 'Yes');
        Observer.Expect('start|code', '');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,30=run');
#else
        Observer.Expect('start_ok', 'No');
        Observer.Expect('session_ended', 'not started');
        Observer.Expect('start|code', 'TestStartSessionNotAllowed');
        Observer.Expect('rows', '1=caller,2=caller,3=caller');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_CommitThenStartSession()
    // CLAIM: (S2) Insert 10, Commit, the session of S1, insert row 20, Error: rows 10 and 30 stay and row 20 is rolled back. That is BC 28
    //   and later; BC 27 refuses the StartSession, so no row 30 there.
    var
        Observer: Codeunit "Probe Observer";
        Seen: Codeunit "TxB Run Seen";
    begin
        RaiseAndObserve('S2', Observer);
        Seen.Report(Observer);
        Observer.Expect('last error', 'txb run subscriber fails');
#if BC28PLUS
        Observer.Expect('start_ok', 'Yes');
        Observer.Expect('session_ended', 'Yes');
        Observer.Expect('start|code', '');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,10=subscriber,30=run');
#else
        Observer.Expect('start_ok', 'No');
        Observer.Expect('session_ended', 'not started');
        Observer.Expect('start|code', 'TestStartSessionNotAllowed');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,10=subscriber');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_StartSessionWithoutError_Control()
    // CLAIM: (S3) The control of S1 without the Error: row 30 stays. That is BC 28 and later; BC 27 refuses the StartSession, so no row 30
    //   there.
    var
        Observer: Codeunit "Probe Observer";
        Seen: Codeunit "TxB Run Seen";
    begin
        RaiseAndObserve('S3', Observer);
        Seen.Report(Observer);
        Observer.Expect('last error', '');
#if BC28PLUS
        Observer.Expect('start_ok', 'Yes');
        Observer.Expect('session_ended', 'Yes');
        Observer.Expect('start|code', '');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,30=run');
#else
        Observer.Expect('start_ok', 'No');
        Observer.Expect('session_ended', 'not started');
        Observer.Expect('start|code', 'TestStartSessionNotAllowed');
        Observer.Expect('rows', '1=caller,2=caller,3=caller');
#endif
        Observer.Verify();
    end;

    // Rows 1, 2 and 3 committed, then the raise; observes the last error and the rows.
    local procedure RaiseAndObserve(Scenario: Code[10]; var Observer: Codeunit "Probe Observer")
    var
        Publisher: Codeunit "TxB Run Publisher";
        Seen: Codeunit "TxB Run Seen";
    begin
        Seed();
        Seen.Keep('', '', '');
        Publisher.Raise(Scenario);
        Observer.Observe('last error', GetLastErrorText());
        Observer.Observe('rows', Rows());
    end;

    local procedure Seed()
    var
        Row: Record "TxB Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := 1 to 3 do begin
            Row."Entry No." := i;
            Row.Source := 'caller';
            Row.Insert();
        end;
        Commit();
        ClearLastError();
    end;

    local procedure Rows(): Text
    var
        Listed: Text;
    begin
        AddRow(Listed, 1);
        AddRow(Listed, 2);
        AddRow(Listed, 3);
        AddRow(Listed, 10);
        AddRow(Listed, 20);
        AddRow(Listed, 30);
        AddRow(Listed, 31);
        exit(Listed);
    end;

    local procedure AddRow(var Listed: Text; EntryNo: Integer)
    var
        Row: Record "TxB Row";
    begin
        if not Row.Get(EntryNo) then
            exit;
        if Listed <> '' then
            Listed += ',';
        Listed += Format(EntryNo) + '=' + Row.Source;
    end;
}
