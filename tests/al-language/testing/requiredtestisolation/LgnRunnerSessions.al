// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-requiredtestisolation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-sessionid-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-issessionactive-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (AL Runner issue 9393): do the test codeunits that "Test Runner - Isol. Codeunit" (130450) runs after a Disabled hub
//   codeunit share one session? SessionId() at company open, at login, in OnRun and in the test; the Session and Active Session
//   rows a 130450 codeunit sees; IsSessionActive of the hub session and of the session an earlier 130450 codeunit used; the
//   LOGIN rows the 130450 sessions wrote with SessionId().
// Harness (see testing/requiredtestisolation/RqIsolationModes.al): on BC 28+ legs a codeunit without handlers and with TestPermissions =
//   Disabled runs through the TestRunnerHub with its RequiredTestIsolation; every other codeunit runs afterwards under 130450
//   through the websocket test runner. BC 27 legs run every codeunit under 130450; the observing tests are compiled only on
//   BC 28+, so BC 27 is not measured.
// Fixture: this file's login subscriber (OnAfterLogin) writes one row per call into table 87431 in Web client sessions only,
//   with SessionId(); a SingleInstance memo (87434) keeps the login calls, SessionId() at the first login and at the first
//   company open, and the runner codeunits of this file that ran in the session. The hub codeunit 87436 (Disabled) takes a
//   committed snapshot in its first test and leaves the login rows alone. 87437, 87438 and 87439 are 130450 codeunits
//   (TestPermissions NonRestrictive; no TestPermissions; a MessageHandler). Their order on the websocket runner is not fixed,
//   so each of them asserts only facts that do not depend on its position.
// Measured on BC 28.5 (28.5.54976.59048) and 29.0 (29.0.54011.59052), local BC on Linux legs that mirror the CI legs (2026-11-28),
//   same values on both:
//   - Hub codeunit (Disabled): one login in its session; SessionId() at company open (OnCompanyOpenCompleted) and at login
//     (OnAfterLogin) equals SessionId() in the test; one LOGIN row of its own; IsSessionActive of its own id, one Active
//     Session row and one Session row with its own id. No runner codeunit of this file ran in its session yet.
//   - The 130450 codeunits run in ONE session, shared by all three, and not the hub's: SessionId() differs from the hub's,
//     but SessionId() at company open, at login, in OnRun and in the test is the same value in each of them. The session
//     raised OnAfterLogin and OnCompanyOpenCompleted once (memo 1 in every codeunit, so the later codeunits did not log in
//     again), and wrote exactly one LOGIN row after the hub snapshot, with its own id (0 rows of another session). Every runner
//     codeunit of this file that ran before in the session left the same SessionId() in the memo (0 with another id) and its
//     session is active. LOGIN rows in total: 2 (the hub session's 1, left alone, and the runner session's 1).
//   - The hub session is gone when the 130450 codeunits run: IsSessionActive(hub id) = No, no Active Session row and no
//     Session row with the hub id. The own id has one Active Session row (also with this server instance) and one Session row.
// Not asserted: the position of each 130450 codeunit (the memo held 1, 2, 3 runner codeunits in id order on both local legs)
//   and the unfiltered row counts of Active Session and Session (tier dependent).
// Object ids 87431-87439; the cell of rows a runner codeunit wrote, at the end of the file: 87451-87458.
// BC versions: 28.5, 29.0 (BC 27 not measured: the observing tests are compiled on BC 28+ only)

// local object: one row per login of a test session; the rows must outlive the test codeunit that wrote them
table 87431 "LGN RS Login Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; "Session Id"; Integer) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

// local object: what the hub codeunit leaves for the 130450 codeunits; it must be committed and read by a later codeunit
table 87432 "LGN RS Mark"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key"; Code[30]) { }
        field(2; Value; Integer) { }
    }

    keys
    {
        key(PK; "Key") { Clustered = true; }
    }
}

// local object: the subscribers exist to be run by the login and the company open of a test session; what they see is the
// subject. The login subscriber writes only in Web client sessions and never fails (the same guard as LgnHeldLoginRunners.al).
codeunit 87433 "LGN RS Login Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure AfterLogin()
    var
        Row: Record "LGN RS Login Row";
        Memo: Codeunit "LGN RS Memo";
    begin
        if CurrentClientType() <> ClientType::Web then
            exit;
        Memo.NoteLogin(SessionId());
        Row.Init();
        Row."Session Id" := SessionId();
        Row.Insert();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpenCompleted', '', false, false)]
    local procedure CompanyOpenCompleted()
    var
        Memo: Codeunit "LGN RS Memo";
    begin
        Memo.NoteCompanyOpen(SessionId());
    end;
}

// singleinstance-shared-on-purpose: the subject is the session state that every test codeunit of one session shares; the memo
// is filled by the subscribers and by the runner codeunits of this file, never reset.
codeunit 87434 "LGN RS Memo"
{
    SingleInstance = true;

    var
        LoginCalls: Integer;
        LoginSession: Integer;
        OpenCalls: Integer;
        OpenSession: Integer;
        RunnerSessions: List of [Integer];

    procedure NoteLogin(SessionNo: Integer)
    begin
        LoginCalls += 1;
        if LoginCalls = 1 then
            LoginSession := SessionNo;
    end;

    procedure NoteCompanyOpen(SessionNo: Integer)
    begin
        OpenCalls += 1;
        if OpenCalls = 1 then
            OpenSession := SessionNo;
    end;

    procedure LoginCount(): Integer
    begin
        exit(LoginCalls);
    end;

    procedure LoginSessionId(): Integer
    begin
        exit(LoginSession);
    end;

    procedure OpenCount(): Integer
    begin
        exit(OpenCalls);
    end;

    procedure OpenSessionId(): Integer
    begin
        exit(OpenSession);
    end;

    // Called by each runner codeunit of this file in its OnRun.
    procedure AddRunner(SessionNo: Integer)
    begin
        RunnerSessions.Add(SessionNo);
    end;

    procedure Runners(): List of [Integer]
    begin
        exit(RunnerSessions);
    end;
}

// The reads every test codeunit of this file shares.
codeunit 87435 "LGN RS Probe"
{
    procedure Put(MarkKey: Code[30]; NewValue: Integer)
    var
        Mark: Record "LGN RS Mark";
    begin
        if Mark.Get(MarkKey) then begin
            Mark.Value := NewValue;
            Mark.Modify();
        end else begin
            Mark."Key" := MarkKey;
            Mark.Value := NewValue;
            Mark.Insert();
        end;
    end;

    // The value of the mark; -1 when it does not exist.
    procedure Get(MarkKey: Code[30]): Integer
    var
        Mark: Record "LGN RS Mark";
    begin
        if Mark.Get(MarkKey) then
            exit(Mark.Value);
        exit(-1);
    end;

    procedure MaxEntry(): Integer
    var
        Row: Record "LGN RS Login Row";
    begin
        if Row.FindLast() then
            exit(Row."Entry No.");
        exit(0);
    end;

    procedure LoginRows(): Integer
    var
        Row: Record "LGN RS Login Row";
    begin
        exit(Row.Count());
    end;

    procedure SessionLoginRows(SessionNo: Integer): Integer
    var
        Row: Record "LGN RS Login Row";
    begin
        Row.SetRange("Session Id", SessionNo);
        exit(Row.Count());
    end;

    // LOGIN rows written after the entry EntryNo: all, of session SessionNo, of other sessions.
    procedure RowsAfter(EntryNo: Integer): Integer
    var
        Row: Record "LGN RS Login Row";
    begin
        Row.SetFilter("Entry No.", '>%1', EntryNo);
        exit(Row.Count());
    end;

    procedure SessionRowsAfter(EntryNo: Integer; SessionNo: Integer): Integer
    var
        Row: Record "LGN RS Login Row";
    begin
        Row.SetFilter("Entry No.", '>%1', EntryNo);
        Row.SetRange("Session Id", SessionNo);
        exit(Row.Count());
    end;

    procedure OtherRowsAfter(EntryNo: Integer; SessionNo: Integer): Integer
    var
        Row: Record "LGN RS Login Row";
    begin
        Row.SetFilter("Entry No.", '>%1', EntryNo);
        Row.SetFilter("Session Id", '<>%1', SessionNo);
        exit(Row.Count());
    end;

    // How many sessions that wrote a LOGIN row after the entry EntryNo are active now.
    procedure ActiveSessionsAfter(EntryNo: Integer): Integer
    var
        Row: Record "LGN RS Login Row";
        N: Integer;
    begin
        Row.SetFilter("Entry No.", '>%1', EntryNo);
        if Row.FindSet() then
            repeat
                if Session.IsSessionActive(Row."Session Id") then
                    N += 1;
            until Row.Next() = 0;
        exit(N);
    end;

    procedure ActiveSessionRows(SessionNo: Integer): Integer
    var
        ActiveSession: Record "Active Session";
    begin
        ActiveSession.SetRange("Session ID", SessionNo);
        exit(ActiveSession.Count());
    end;

    procedure ActiveSessionRowsOfInstance(SessionNo: Integer): Integer
    var
        ActiveSession: Record "Active Session";
    begin
        ActiveSession.SetRange("Server Instance ID", ServiceInstanceId());
        ActiveSession.SetRange("Session ID", SessionNo);
        exit(ActiveSession.Count());
    end;

    procedure SessionTableRows(SessionNo: Integer): Integer
    var
        SessionRec: Record Session;
    begin
        SessionRec.SetRange("Connection ID", SessionNo);
        exit(SessionRec.Count());
    end;

    // Runner codeunits of this file that ran in this session so far, this one included (memo), with another SessionId() than SessionNo.
    procedure OtherRunners(SessionNo: Integer): Integer
    var
        Memo: Codeunit "LGN RS Memo";
        S: Integer;
        N: Integer;
    begin
        foreach S in Memo.Runners() do
            if S <> SessionNo then
                N += 1;
        exit(N);
    end;

    // Runner codeunits of this file that ran in this session so far, this one included (memo), whose session is not active now.
    procedure InactiveRunners(): Integer
    var
        Memo: Codeunit "LGN RS Memo";
        S: Integer;
        N: Integer;
    begin
        foreach S in Memo.Runners() do
            if not Session.IsSessionActive(S) then
                N += 1;
        exit(N);
    end;

    procedure RunnerCount(): Integer
    var
        Memo: Codeunit "LGN RS Memo";
    begin
        exit(Memo.Runners().Count());
    end;

    // The session as a 130450 codeunit sees it, after the hub snapshot. OnRunSession: SessionId() in the codeunit's OnRun.
    procedure ObserveRunner(var Observer: Codeunit "Probe Observer"; OnRunSession: Integer)
    var
        Memo: Codeunit "LGN RS Memo";
        HubSession: Integer;
        HubMax: Integer;
    begin
        HubSession := Get('HUB S');
        HubMax := Get('HUB MAX');
        Observer.Observe('hub snapshot found', Format(HubMax >= 0));
        Observer.Observe('same session as the hub codeunit', Format(SessionId() = HubSession));
        Observer.Observe('OnAfterLogin calls in this session', Format(Memo.LoginCount()));
        Observer.Observe('SessionId() at login equals SessionId() in the test', Format(Memo.LoginSessionId() = SessionId()));
        Observer.Observe('OnCompanyOpenCompleted calls in this session', Format(Memo.OpenCount()));
        Observer.Observe('SessionId() at company open equals SessionId() in the test', Format(Memo.OpenSessionId() = SessionId()));
        Observer.Observe('SessionId() in OnRun equals SessionId() in the test', Format(OnRunSession = SessionId()));
        Observer.Observe('LOGIN rows', Format(LoginRows()));
        Observer.Observe('LOGIN rows of the hub session', Format(SessionLoginRows(HubSession)));
        Observer.Observe('LOGIN rows of this session', Format(SessionLoginRows(SessionId())));
        Observer.Observe('LOGIN rows after the hub snapshot', Format(RowsAfter(HubMax)));
        Observer.Observe('LOGIN rows after the hub snapshot of this session', Format(SessionRowsAfter(HubMax, SessionId())));
        Observer.Observe('LOGIN rows after the hub snapshot of another session', Format(OtherRowsAfter(HubMax, SessionId())));
        Observer.Observe('active sessions among the LOGIN rows after the hub snapshot', Format(ActiveSessionsAfter(HubMax)));
        Observer.Observe('runner codeunits of this file in the memo with another SessionId()', Format(OtherRunners(SessionId())));
        Observer.Observe('runner codeunits of this file in the memo whose session is not active', Format(InactiveRunners()));
        Observer.Observe('IsSessionActive(this session)', Format(Session.IsSessionActive(SessionId())));
        Observer.Observe('IsSessionActive(hub session)', Format(Session.IsSessionActive(HubSession)));
        Observer.Observe('Active Session rows of this session', Format(ActiveSessionRows(SessionId())));
        Observer.Observe('Active Session rows of this session on this server instance', Format(ActiveSessionRowsOfInstance(SessionId())));
        Observer.Observe('Active Session rows of the hub session', Format(ActiveSessionRows(HubSession)));
        Observer.Observe('Session rows of this session', Format(SessionTableRows(SessionId())));
        Observer.Observe('Session rows of the hub session', Format(SessionTableRows(HubSession)));
    end;
}

// The hub codeunit (Disabled): a committed snapshot of the login rows; it leaves them alone.
codeunit 87436 "LGN RS Hub"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Probe: Codeunit "LGN RS Probe";

    [Test]
    procedure RS_Hub_Snap()
    begin
        Probe.Put('HUB S', SessionId());
        Probe.Put('HUB MAX', Probe.MaxEntry());
    end;

#if BC28PLUS // BC 27 legs have no TestRunnerHub (every codeunit runs under 130450): not measured
    [Test]
    procedure RS_Hub_Session()
    var
        Observer: Codeunit "Probe Observer";
        Memo: Codeunit "LGN RS Memo";
    begin
        Observer.Observe('same session as the snapshot', Format(Probe.Get('HUB S') = SessionId()));
        Observer.Observe('OnAfterLogin calls in this session', Format(Memo.LoginCount()));
        Observer.Observe('SessionId() at login equals SessionId() in the test', Format(Memo.LoginSessionId() = SessionId()));
        Observer.Observe('OnCompanyOpenCompleted calls in this session', Format(Memo.OpenCount()));
        Observer.Observe('SessionId() at company open equals SessionId() in the test', Format(Memo.OpenSessionId() = SessionId()));
        Observer.Observe('LOGIN rows', Format(Probe.LoginRows()));
        Observer.Observe('LOGIN rows of this session', Format(Probe.SessionLoginRows(SessionId())));
        Observer.Observe('runner codeunits in the memo', Format(Probe.RunnerCount()));
        Observer.Observe('IsSessionActive(this session)', Format(Session.IsSessionActive(SessionId())));
        Observer.Observe('Active Session rows of this session', Format(Probe.ActiveSessionRows(SessionId())));
        Observer.Observe('Active Session rows of this session on this server instance', Format(Probe.ActiveSessionRowsOfInstance(SessionId())));
        Observer.Observe('Session rows of this session', Format(Probe.SessionTableRows(SessionId())));
        Observer.Expect('same session as the snapshot', 'Yes');
        Observer.Expect('OnAfterLogin calls in this session', '1');
        Observer.Expect('SessionId() at login equals SessionId() in the test', 'Yes');
        Observer.Expect('OnCompanyOpenCompleted calls in this session', '1');
        Observer.Expect('SessionId() at company open equals SessionId() in the test', 'Yes');
        Observer.Expect('LOGIN rows', '1');
        Observer.Expect('LOGIN rows of this session', '1');
        Observer.Expect('runner codeunits in the memo', '0');
        Observer.Expect('IsSessionActive(this session)', 'Yes');
        Observer.Expect('Active Session rows of this session', '1');
        Observer.Expect('Active Session rows of this session on this server instance', '1');
        Observer.Expect('Session rows of this session', '1');
        Observer.Verify();
    end;
#endif
}

// A 130450 codeunit: no handler functions, TestPermissions = NonRestrictive.
#if BC28PLUS // BC 27 legs have no TestRunnerHub (every codeunit runs under 130450): not measured
codeunit 87437 "LGN RS Runner NonRestr"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Probe: Codeunit "LGN RS Probe";
        OnRunSession: Integer;

    trigger OnRun()
    var
        Memo: Codeunit "LGN RS Memo";
    begin
        OnRunSession := SessionId();
        Memo.AddRunner(SessionId());
    end;

    [Test]
    procedure RS_RunN_Session()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveRunner(Observer, OnRunSession);
        Observer.Expect('hub snapshot found', 'Yes');
        Observer.Expect('same session as the hub codeunit', 'No');
        Observer.Expect('OnAfterLogin calls in this session', '1');
        Observer.Expect('SessionId() at login equals SessionId() in the test', 'Yes');
        Observer.Expect('OnCompanyOpenCompleted calls in this session', '1');
        Observer.Expect('SessionId() at company open equals SessionId() in the test', 'Yes');
        Observer.Expect('SessionId() in OnRun equals SessionId() in the test', 'Yes');
        Observer.Expect('LOGIN rows', '2');
        Observer.Expect('LOGIN rows of the hub session', '1');
        Observer.Expect('LOGIN rows of this session', '1');
        Observer.Expect('LOGIN rows after the hub snapshot', '1');
        Observer.Expect('LOGIN rows after the hub snapshot of this session', '1');
        Observer.Expect('LOGIN rows after the hub snapshot of another session', '0');
        Observer.Expect('active sessions among the LOGIN rows after the hub snapshot', '1');
        Observer.Expect('runner codeunits of this file in the memo with another SessionId()', '0');
        Observer.Expect('runner codeunits of this file in the memo whose session is not active', '0');
        Observer.Expect('IsSessionActive(this session)', 'Yes');
        Observer.Expect('IsSessionActive(hub session)', 'No');
        Observer.Expect('Active Session rows of this session', '1');
        Observer.Expect('Active Session rows of this session on this server instance', '1');
        Observer.Expect('Active Session rows of the hub session', '0');
        Observer.Expect('Session rows of this session', '1');
        Observer.Expect('Session rows of the hub session', '0');
        Observer.Verify();
    end;
}
#endif

// A 130450 codeunit: no handler functions, no TestPermissions property (Restrictive).
#if BC28PLUS // BC 27 legs have no TestRunnerHub (every codeunit runs under 130450): not measured
codeunit 87438 "LGN RS Runner Restr"
{
    Subtype = Test;

    var
        Probe: Codeunit "LGN RS Probe";
        OnRunSession: Integer;

    trigger OnRun()
    var
        Memo: Codeunit "LGN RS Memo";
    begin
        OnRunSession := SessionId();
        Memo.AddRunner(SessionId());
    end;

    [Test]
    procedure RS_RunR_Session()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveRunner(Observer, OnRunSession);
        Observer.Expect('hub snapshot found', 'Yes');
        Observer.Expect('same session as the hub codeunit', 'No');
        Observer.Expect('OnAfterLogin calls in this session', '1');
        Observer.Expect('SessionId() at login equals SessionId() in the test', 'Yes');
        Observer.Expect('OnCompanyOpenCompleted calls in this session', '1');
        Observer.Expect('SessionId() at company open equals SessionId() in the test', 'Yes');
        Observer.Expect('SessionId() in OnRun equals SessionId() in the test', 'Yes');
        Observer.Expect('LOGIN rows', '2');
        Observer.Expect('LOGIN rows of the hub session', '1');
        Observer.Expect('LOGIN rows of this session', '1');
        Observer.Expect('LOGIN rows after the hub snapshot', '1');
        Observer.Expect('LOGIN rows after the hub snapshot of this session', '1');
        Observer.Expect('LOGIN rows after the hub snapshot of another session', '0');
        Observer.Expect('active sessions among the LOGIN rows after the hub snapshot', '1');
        Observer.Expect('runner codeunits of this file in the memo with another SessionId()', '0');
        Observer.Expect('runner codeunits of this file in the memo whose session is not active', '0');
        Observer.Expect('IsSessionActive(this session)', 'Yes');
        Observer.Expect('IsSessionActive(hub session)', 'No');
        Observer.Expect('Active Session rows of this session', '1');
        Observer.Expect('Active Session rows of this session on this server instance', '1');
        Observer.Expect('Active Session rows of the hub session', '0');
        Observer.Expect('Session rows of this session', '1');
        Observer.Expect('Session rows of the hub session', '0');
        Observer.Verify();
    end;
}
#endif

// A 130450 codeunit: a MessageHandler, TestPermissions = Disabled.
#if BC28PLUS // BC 27 legs have no TestRunnerHub (every codeunit runs under 130450): not measured
codeunit 87439 "LGN RS Runner Handler"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LGN RS Probe";
        OnRunSession: Integer;

    trigger OnRun()
    var
        Memo: Codeunit "LGN RS Memo";
    begin
        OnRunSession := SessionId();
        Memo.AddRunner(SessionId());
    end;

    [Test]
    [HandlerFunctions('RsMessageHandler')]
    procedure RS_RunH_Session()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Message('RS probe');
        Probe.ObserveRunner(Observer, OnRunSession);
        Observer.Expect('hub snapshot found', 'Yes');
        Observer.Expect('same session as the hub codeunit', 'No');
        Observer.Expect('OnAfterLogin calls in this session', '1');
        Observer.Expect('SessionId() at login equals SessionId() in the test', 'Yes');
        Observer.Expect('OnCompanyOpenCompleted calls in this session', '1');
        Observer.Expect('SessionId() at company open equals SessionId() in the test', 'Yes');
        Observer.Expect('SessionId() in OnRun equals SessionId() in the test', 'Yes');
        Observer.Expect('LOGIN rows', '2');
        Observer.Expect('LOGIN rows of the hub session', '1');
        Observer.Expect('LOGIN rows of this session', '1');
        Observer.Expect('LOGIN rows after the hub snapshot', '1');
        Observer.Expect('LOGIN rows after the hub snapshot of this session', '1');
        Observer.Expect('LOGIN rows after the hub snapshot of another session', '0');
        Observer.Expect('active sessions among the LOGIN rows after the hub snapshot', '1');
        Observer.Expect('runner codeunits of this file in the memo with another SessionId()', '0');
        Observer.Expect('runner codeunits of this file in the memo whose session is not active', '0');
        Observer.Expect('IsSessionActive(this session)', 'Yes');
        Observer.Expect('IsSessionActive(hub session)', 'No');
        Observer.Expect('Active Session rows of this session', '1');
        Observer.Expect('Active Session rows of this session on this server instance', '1');
        Observer.Expect('Active Session rows of the hub session', '0');
        Observer.Expect('Session rows of this session', '1');
        Observer.Expect('Session rows of the hub session', '0');
        Observer.Verify();
    end;

    [MessageHandler]
    procedure RsMessageHandler(Msg: Text[1024])
    begin
    end;
}
#endif

// Cell 2 (AL Runner PR 9426 review): a runner codeunit whose OnRun inserts a row into a table the session's login writes,
//   read by a later runner codeunit of the same session, and a login that leaves a SecretText in a SingleInstance codeunit.
// Fixture: this cell's login subscriber (87452) writes one LOGIN row per login of a Web client session into table 87451, and
//   notes in its SingleInstance memo (87453) the login calls and the LOGIN rows of 87451 at the first login. In the session of
//   the 130450 codeunits (the hub's mark 'HUB S' exists and is another session) it also puts a SecretText into the memo.
//   87455 inserts an INSERT row (with SessionId()) into 87451 in its OnRun; 87456 inserts a COMMIT row and calls Commit() in
//   its OnRun. 87457 (NonRestrictive) and 87458 (MessageHandler, TestPermissions = Disabled) only read. Each runner codeunit
//   adds its kind to the memo in its OnRun.
// Measured on BC 28.5 (28.5.54976.59048) and 29.0 (29.0.54011.59052), local BC on Linux legs that mirror the CI legs (2026-11-28):
//   - The row a runner codeunit's OnRun inserts is seen by the tests of that codeunit (1 row of this session), and is gone in
//     every other runner codeunit of the session (0 rows of this session), with or without Commit() in OnRun: 130450 rolls
//     back what the codeunit wrote, OnRun included, when the codeunit ends. The LOGIN rows stay as the login left them:
//     2 in total, 1 of the hub session, 1 of this session.
//   - The login ran once in the session (memo 1 call); at that login the table held 1 LOGIN row (the hub session's). The
//     SecretText it left in the memo is not empty in every runner codeunit. Every runner codeunit's memo entry has the same
//     SessionId().
// Not asserted: the position of each runner codeunit (memo held 1, 2, 3, 4 entries in id order on both legs, so the readers
//   ran after both writers) and the INSERT and COMMIT rows of other sessions: the websocket harness runs each OnRun once more
//   while it fills the test suite, in a session that is not a Web client session, and those writes stay (1 row each).
// BC versions: 28.5, 29.0 (BC 27 not measured, as above).

// local object: the rows the login of a test session writes and the rows the writer codeunits of this cell insert
table 87451 "LGN RS Write Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; "Session Id"; Integer) { }
        field(3; Kind; Code[10]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

// local object: the subscriber exists to be run by the login of a test session; what it leaves is the subject. It writes only
// in Web client sessions and never fails.
codeunit 87452 "LGN RS Write Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure AfterLogin()
    var
        Row: Record "LGN RS Write Row";
        Mark: Record "LGN RS Mark";
        Memo: Codeunit "LGN RS Write Memo";
    begin
        if CurrentClientType() <> ClientType::Web then
            exit;
        Row.SetRange(Kind, 'LOGIN');
        Memo.NoteLogin(Row.Count());
        if Mark.Get('HUB S') then
            if Mark.Value <> SessionId() then
                Memo.SetSecret('LGN RS secret');
        Row.Init();
        Row."Session Id" := SessionId();
        Row.Kind := 'LOGIN';
        Row.Insert();
    end;
}

// singleinstance-shared-on-purpose: the subject is the session state that the login leaves and every runner codeunit of this
// cell shares; filled by the login subscriber and by the runner codeunits of this cell, never reset.
codeunit 87453 "LGN RS Write Memo"
{
    SingleInstance = true;

    var
        LoginCalls: Integer;
        RowsAtLogin: Integer;
        Secret: SecretText;
        Kinds: List of [Text];
        KindSessions: List of [Integer];

    procedure NoteLogin(LoginRowsNow: Integer)
    begin
        LoginCalls += 1;
        if LoginCalls = 1 then
            RowsAtLogin := LoginRowsNow;
    end;

    procedure SetSecret(Value: Text)
    begin
        Secret := Value;
    end;

    procedure SecretIsEmpty(): Boolean
    begin
        exit(Secret.IsEmpty());
    end;

    procedure LoginCount(): Integer
    begin
        exit(LoginCalls);
    end;

    procedure RowsAtFirstLogin(): Integer
    begin
        exit(RowsAtLogin);
    end;

    // Called by each runner codeunit of this cell in its OnRun.
    procedure AddKind(Kind: Text; SessionNo: Integer)
    begin
        Kinds.Add(Kind);
        KindSessions.Add(SessionNo);
    end;

    procedure HasKind(Kind: Text): Boolean
    begin
        exit(Kinds.Contains(Kind));
    end;

    procedure KindCount(): Integer
    begin
        exit(Kinds.Count());
    end;

    procedure OtherSessions(SessionNo: Integer): Integer
    var
        S: Integer;
        N: Integer;
    begin
        foreach S in KindSessions do
            if S <> SessionNo then
                N += 1;
        exit(N);
    end;
}

// The reads every runner codeunit of this cell shares.
codeunit 87454 "LGN RS Write Probe"
{
    procedure KindRows(Kind: Code[10]): Integer
    var
        Row: Record "LGN RS Write Row";
    begin
        Row.SetRange(Kind, Kind);
        exit(Row.Count());
    end;

    // Rows of the kind Kind with the Session Id SessionNo.
    procedure SessionKindRows(Kind: Code[10]; SessionNo: Integer): Integer
    var
        Row: Record "LGN RS Write Row";
    begin
        Row.SetRange(Kind, Kind);
        Row.SetRange("Session Id", SessionNo);
        exit(Row.Count());
    end;

    procedure SessionLoginRows(SessionNo: Integer): Integer
    var
        Row: Record "LGN RS Write Row";
    begin
        Row.SetRange(Kind, 'LOGIN');
        Row.SetRange("Session Id", SessionNo);
        exit(Row.Count());
    end;

    procedure AllRows(): Integer
    var
        Row: Record "LGN RS Write Row";
    begin
        exit(Row.Count());
    end;

    procedure HubSession(): Integer
    var
        Mark: Record "LGN RS Mark";
    begin
        if Mark.Get('HUB S') then
            exit(Mark.Value);
        exit(-1);
    end;

    // What a runner codeunit of this cell sees of the rows and of the memo. Own: the kind this codeunit noted in OnRun.
    procedure ObserveCell(var Observer: Codeunit "Probe Observer"; Own: Code[10])
    var
        Memo: Codeunit "LGN RS Write Memo";
    begin
        Observer.Observe('this codeunit in the memo', Format(Memo.HasKind(Own)));
        Observer.Observe('memo kinds with another SessionId()', Format(Memo.OtherSessions(SessionId())));
        Observer.Observe('OnAfterLogin calls in this session', Format(Memo.LoginCount()));
        Observer.Observe('LOGIN rows at the first login of this session', Format(Memo.RowsAtFirstLogin()));
        Observer.Observe('SecretText the login set is empty', Format(Memo.SecretIsEmpty()));
        Observer.Observe('LOGIN rows', Format(KindRows('LOGIN')));
        Observer.Observe('LOGIN rows of this session', Format(SessionLoginRows(SessionId())));
        Observer.Observe('LOGIN rows of the hub session', Format(SessionLoginRows(HubSession())));
        Observer.Observe('INSERT rows of this session', Format(SessionKindRows('INSERT', SessionId())));
        Observer.Observe('COMMIT rows of this session', Format(SessionKindRows('COMMIT', SessionId())));
    end;

    // Readers only: proves both writers ran before this codeunit, so its 0 rows are not an order accident.
    procedure ObserveWritersRan(var Observer: Codeunit "Probe Observer")
    var
        Memo: Codeunit "LGN RS Write Memo";
    begin
        Observer.Observe('INSERT writer ran in this session', Format(Memo.HasKind('INSERT')));
        Observer.Observe('COMMIT writer ran in this session', Format(Memo.HasKind('COMMIT')));
    end;
}

// A 130450 codeunit whose OnRun inserts a row into the table the session's login writes, without Commit().
#if BC28PLUS // BC 27 legs have no TestRunnerHub (every codeunit runs under 130450): not measured
codeunit 87455 "LGN RS Writer Insert"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Probe: Codeunit "LGN RS Write Probe";

    trigger OnRun()
    var
        Row: Record "LGN RS Write Row";
        Memo: Codeunit "LGN RS Write Memo";
    begin
        Memo.AddKind('INSERT', SessionId());
        Row.Init();
        Row."Session Id" := SessionId();
        Row.Kind := 'INSERT';
        Row.Insert();
    end;

    [Test]
    procedure RS_WriteIns_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveCell(Observer, 'INSERT');
        Observer.Expect('this codeunit in the memo', 'Yes');
        Observer.Expect('memo kinds with another SessionId()', '0');
        Observer.Expect('OnAfterLogin calls in this session', '1');
        Observer.Expect('LOGIN rows at the first login of this session', '1');
        Observer.Expect('SecretText the login set is empty', 'No');
        Observer.Expect('LOGIN rows', '2');
        Observer.Expect('LOGIN rows of this session', '1');
        Observer.Expect('LOGIN rows of the hub session', '1');
        Observer.Expect('INSERT rows of this session', '1');
        Observer.Expect('COMMIT rows of this session', '0');
        Observer.Verify();
    end;
}
#endif

// A 130450 codeunit whose OnRun inserts a row into the table the session's login writes and calls Commit().
#if BC28PLUS // BC 27 legs have no TestRunnerHub (every codeunit runs under 130450): not measured
codeunit 87456 "LGN RS Writer Commit"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Probe: Codeunit "LGN RS Write Probe";

    trigger OnRun()
    var
        Row: Record "LGN RS Write Row";
        Memo: Codeunit "LGN RS Write Memo";
    begin
        Memo.AddKind('COMMIT', SessionId());
        Row.Init();
        Row."Session Id" := SessionId();
        Row.Kind := 'COMMIT';
        Row.Insert();
        Commit();
    end;

    [Test]
    procedure RS_WriteCom_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveCell(Observer, 'COMMIT');
        Observer.Expect('this codeunit in the memo', 'Yes');
        Observer.Expect('memo kinds with another SessionId()', '0');
        Observer.Expect('OnAfterLogin calls in this session', '1');
        Observer.Expect('LOGIN rows at the first login of this session', '1');
        Observer.Expect('SecretText the login set is empty', 'No');
        Observer.Expect('LOGIN rows', '2');
        Observer.Expect('LOGIN rows of this session', '1');
        Observer.Expect('LOGIN rows of the hub session', '1');
        Observer.Expect('INSERT rows of this session', '0');
        Observer.Expect('COMMIT rows of this session', '1');
        Observer.Verify();
    end;
}
#endif

// A 130450 codeunit that only reads: no handler functions, TestPermissions = NonRestrictive.
#if BC28PLUS // BC 27 legs have no TestRunnerHub (every codeunit runs under 130450): not measured
codeunit 87457 "LGN RS After Writers"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Probe: Codeunit "LGN RS Write Probe";

    trigger OnRun()
    var
        Memo: Codeunit "LGN RS Write Memo";
    begin
        Memo.AddKind('READN', SessionId());
    end;

    [Test]
    procedure RS_ReadN_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveCell(Observer, 'READN');
        Probe.ObserveWritersRan(Observer);
        Observer.Expect('this codeunit in the memo', 'Yes');
        Observer.Expect('memo kinds with another SessionId()', '0');
        Observer.Expect('OnAfterLogin calls in this session', '1');
        Observer.Expect('LOGIN rows at the first login of this session', '1');
        Observer.Expect('SecretText the login set is empty', 'No');
        Observer.Expect('LOGIN rows', '2');
        Observer.Expect('LOGIN rows of this session', '1');
        Observer.Expect('LOGIN rows of the hub session', '1');
        Observer.Expect('INSERT rows of this session', '0');
        Observer.Expect('COMMIT rows of this session', '0');
        Observer.Expect('INSERT writer ran in this session', 'Yes');
        Observer.Expect('COMMIT writer ran in this session', 'Yes');
        Observer.Verify();
    end;
}
#endif

// A 130450 codeunit that only reads: a MessageHandler, TestPermissions = Disabled.
#if BC28PLUS // BC 27 legs have no TestRunnerHub (every codeunit runs under 130450): not measured
codeunit 87458 "LGN RS After Writers Handler"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Probe: Codeunit "LGN RS Write Probe";

    trigger OnRun()
    var
        Memo: Codeunit "LGN RS Write Memo";
    begin
        Memo.AddKind('READH', SessionId());
    end;

    [Test]
    [HandlerFunctions('RsWriteMessageHandler')]
    procedure RS_ReadH_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Message('RS write probe');
        Probe.ObserveCell(Observer, 'READH');
        Probe.ObserveWritersRan(Observer);
        Observer.Expect('this codeunit in the memo', 'Yes');
        Observer.Expect('memo kinds with another SessionId()', '0');
        Observer.Expect('OnAfterLogin calls in this session', '1');
        Observer.Expect('LOGIN rows at the first login of this session', '1');
        Observer.Expect('SecretText the login set is empty', 'No');
        Observer.Expect('LOGIN rows', '2');
        Observer.Expect('LOGIN rows of this session', '1');
        Observer.Expect('LOGIN rows of the hub session', '1');
        Observer.Expect('INSERT rows of this session', '0');
        Observer.Expect('COMMIT rows of this session', '0');
        Observer.Expect('INSERT writer ran in this session', 'Yes');
        Observer.Expect('COMMIT writer ran in this session', 'Yes');
        Observer.Verify();
    end;

    [MessageHandler]
    procedure RsWriteMessageHandler(Msg: Text[1024])
    begin
    end;
}
#endif
