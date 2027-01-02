// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-integer-integer-string-table-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-commit-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (AL Runner issue 10894, transaction-end events): what Business Central keeps of the database writes of a background
// session (Session.StartSession) that fails with an error, next to one that ends cleanly. The starter test commits its own setup,
// starts the session, waits up to 30 seconds for it to end and then reads the table.
//
// Lever and harness: the same as testing/requiredtestisolation/RqIsolationModes.al ("LT RQ Disabled A", RQ_D03). Session.StartSession inside a
// test is allowed only under TestIsolation = Disabled. On BC 28 and later the Linux legs run a test codeunit without
// [HandlerFunctions] and with TestPermissions = Disabled through the TestRunnerHub, which takes the isolation from
// RequiredTestIsolation; on BC 27 every codeunit runs under "Test Runner - Isol. Codeunit" (130450), which refuses StartSession
// with "Sessions can only be started in tests that are run by a TestRunner that has TestIsolation set to Disabled."
// (TestStartSessionNotAllowed), pinned by RQ_D03's #else branch. The BC28PLUS guards mark that difference of the test HARNESS.
//
// Cells (the scenario key the session gets in its record decides what "SES BgRollback Worker" does):
//   BR01 control: inserts a row, Commit, ends cleanly.
//   BR02 inserts a row and ends cleanly with no Commit (the implicit commit at the end of the session). The same shape as RQ_D03,
//        whose session row is seen by the test after the session ended (BC 28+).
//   BR03 inserts a row, then fails with Error: is the row there after the session ended?
//   BR04 inserts row A, Commit, inserts row B, then fails with Error: are A and B there?
//   BR05 modifies a row the starter committed, then fails with Error: which value does the row hold?
//   BR06 deletes a row the starter committed, then fails with Error: is the row there?
// All cells are asserted. BR01 and BR02 as predicted (BR02 is pinned by RQ_D03; BR01 reads a row its session committed).
// BR03 to BR06 assert what BC 28.5 and 29.0 gave, the same on both (the readings are cited in the pull request): a failed
// session's writes since its last Commit are rolled back (BR03 no row, BR05 the value STARTER, BR06 the row back) and what it
// committed stays (BR04 A there, B not). On BC 27 every cell asserts the refusal of RQ_D03.
// Not asked: the starter holding an uncommitted write of its own while the session runs. No corpus test shows a background session
// running while the test that started it holds an open write transaction (RQ_D03 and "LT SD Isol StartSession" start it with none),
// and a session that touches the same table could wait on the starter's lock while the starter waits for the session.
// Object ids 67910-67912.
// BC versions: 27.5, 28.5, 29.0

// local object: the rows are written and committed by another session.
table 67910 "SES BgRollback Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key"; Code[30]) { }
        field(2; Value; Text[30]) { }
    }

    keys
    {
        key(PK; "Key") { Clustered = true; }
    }
}

// local object: runs in the background session; the record's Key names the scenario.
codeunit 67911 "SES BgRollback Worker"
{
    TableNo = "SES BgRollback Row";

    trigger OnRun()
    var
        Row: Record "SES BgRollback Row";
    begin
        case Rec."Key" of
            'BR01':
                begin
                    Put('BR01-ROW');
                    Commit();
                end;
            'BR02':
                Put('BR02-ROW');
            'BR03':
                begin
                    Put('BR03-ROW');
                    Error('BR03 session fails on purpose after an insert');
                end;
            'BR04':
                begin
                    Put('BR04-A');
                    Commit();
                    Put('BR04-B');
                    Error('BR04 session fails on purpose after Commit and an insert');
                end;
            'BR05':
                begin
                    Row.Get('BR05-ROW');
                    Row.Value := 'SESSION';
                    Row.Modify();
                    Error('BR05 session fails on purpose after a modify');
                end;
            'BR06':
                begin
                    Row.Get('BR06-ROW');
                    Row.Delete();
                    Error('BR06 session fails on purpose after a delete');
                end;
            else
                Error('unknown scenario %1', Rec."Key");
        end;
    end;

    local procedure Put(RowKey: Code[30])
    var
        Row: Record "SES BgRollback Row";
    begin
        Row."Key" := RowKey;
        Row.Value := 'SESSION';
        Row.Insert();
    end;
}

codeunit 67912 "SES BgRollback Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure BR01_StartSession_InsertCommitThenEnd_RowKept()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Clean('BR01-ROW');
        if StartAndWait('BR01', Observer) then
            Observer.Observe('row', Has('BR01-ROW'));
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('row', 'Yes');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure BR02_StartSession_InsertNoCommitThenEnd_RowKept()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Clean('BR02-ROW');
        if StartAndWait('BR02', Observer) then
            Observer.Observe('row', Has('BR02-ROW'));
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('row', 'Yes');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure BR03_StartSession_InsertThenError_RowAfterSession()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Clean('BR03-ROW');
        if StartAndWait('BR03', Observer) then
            Observer.Observe('row', Has('BR03-ROW'));
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('row', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure BR04_StartSession_InsertCommitInsertThenError_RowsAfterSession()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Clean('BR04-A');
        Clean('BR04-B');
        if StartAndWait('BR04', Observer) then begin
            Observer.Observe('row_a', Has('BR04-A'));
            Observer.Observe('row_b', Has('BR04-B'));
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
    procedure BR05_StartSession_ModifyThenError_ValueAfterSession()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed('BR05-ROW');
        if StartAndWait('BR05', Observer) then
            Observer.Observe('value', ValueOf('BR05-ROW'));
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('value', 'STARTER');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure BR06_StartSession_DeleteThenError_RowAfterSession()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed('BR06-ROW');
        if StartAndWait('BR06', Observer) then
            Observer.Observe('row', Has('BR06-ROW'));
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('row', 'Yes');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    // Removes the row and commits, so the session starts with no open write transaction in the starter.
    local procedure Clean(RowKey: Code[30])
    var
        Row: Record "SES BgRollback Row";
    begin
        if Row.Get(RowKey) then
            Row.Delete();
        Commit();
    end;

    // Puts the row back with the value STARTER and commits.
    local procedure Seed(RowKey: Code[30])
    var
        Row: Record "SES BgRollback Row";
    begin
        if Row.Get(RowKey) then
            Row.Delete();
        Row."Key" := RowKey;
        Row.Value := 'STARTER';
        Row.Insert();
        Commit();
    end;

    local procedure Has(RowKey: Code[30]): Text
    var
        Row: Record "SES BgRollback Row";
    begin
        exit(Format(Row.Get(RowKey)));
    end;

    local procedure ValueOf(RowKey: Code[30]): Text
    var
        Row: Record "SES BgRollback Row";
    begin
        if not Row.Get(RowKey) then
            exit('<no row>');
        exit(Row.Value);
    end;

    // Starts "SES BgRollback Worker" with the scenario key, waits up to 30 seconds for the session to end and observes start_ok,
    // start|text, start|code, session_id_positive and, when it started, session_ended.
    local procedure StartAndWait(Scenario: Code[30]; var Observer: Codeunit "Probe Observer"): Boolean
    var
        Row: Record "SES BgRollback Row";
        SessionId: Integer;
        Started: Boolean;
        Tries: Integer;
    begin
        Row."Key" := Scenario;
        ClearLastError();
        Started := TryStart(SessionId, Row);
        Observer.Observe('start_ok', Format(Started));
        Observer.ObserveError('start');
        Observer.Observe('session_id_positive', Format(SessionId > 0));
        if not Started then
            exit(false);
        while Session.IsSessionActive(SessionId) and (Tries < 300) do begin
            Sleep(100);
            Tries += 1;
        end;
        Observer.Observe('session_ended', Format(not Session.IsSessionActive(SessionId)));
        exit(true);
    end;

    [TryFunction]
    local procedure TryStart(var SessionId: Integer; var Row: Record "SES BgRollback Row")
    begin
        Session.StartSession(SessionId, Codeunit::"SES BgRollback Worker", CompanyName(), Row);
    end;

    // RQ_D03 (testing/requiredtestisolation/RqIsolationModes.al), BC 28+: the session starts and ends within the wait.
    local procedure ExpectStartedAndEnded(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('start_ok', 'Yes');
        Observer.Expect('start|text', '');
        Observer.Expect('start|code', '');
        Observer.Expect('session_id_positive', 'Yes');
        Observer.Expect('session_ended', 'Yes');
    end;

    // RQ_D03's #else branch (testing/requiredtestisolation/RqIsolationModes.al), BC 27 under 130450: StartSession is refused.
    local procedure ExpectRefused(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('start_ok', 'No');
        Observer.Expect('start|text', 'Sessions can only be started in tests that are run by a TestRunner that has TestIsolation set to Disabled.');
        Observer.Expect('start|code', 'TestStartSessionNotAllowed');
        Observer.Expect('session_id_positive', 'No');
    end;
}
