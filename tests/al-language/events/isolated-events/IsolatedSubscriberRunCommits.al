// Probe: commits inside a failing isolated event subscriber that are not an AL Commit() statement (AL Runner issue 10987, pull request
//   10992)
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-isolated
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/codeunit/
//   codeunit-run-integer-table-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/
//   session-startsession-integer-integer-string-table-method
// Scope: in-scope
// Fixtures used: ALT Blob (60008); table 69622 "TxB Row" (events/isolated-events/IsolatedCommitBoundaries.al); codeunits 69641 and 69642
//   (tests), 69643 (publisher), 69644 (subscriber), 69645..69649 (the codeunits the subscriber runs), 69653 (the rows the import inserted), xmlport
//   69620, reports 69620 and 69621, 69652 (what the subscriber saw of a session); Probe Observer (69160)
//
// codeunits/IsolatedSubscriberWriteKinds.al and events/isolated-events/IsolatedCommitBoundaries.al measure an isolated subscriber whose commit
// is an AL Commit(). Here the commit is a Codeunit.Run whose return value is used, an XmlPort import, a report, or a background session
// the subscriber starts.
// Every cell starts with rows 1, 2 and 3 committed by the caller (Source 'caller') and no pending write at the raise. "rows" lists the
// rows the cell can leave (1, 2, 3, 10, 20, 30, 31) that exist, each with its Source. "X30" is a codeunit that inserts row 30.
//   R cells: "used" is `if Codeunit.Run(..) then;`, "statement" is `Codeunit.Run(..);`. K1 and K3 are R1 and R3 without the Error.
//   XI cells: the commit is an XmlPort.Import of row 30, used (`if Xmlport.Import(..) then;`) or, in XI3, a statement. XK1 is XI1 without
//   the Error. As in xmlports/TestXmlPortImportWriteTx.al.
//   RP cells: a processing-only report without a request page inserts row 30, with TransactionType = Update (RP1, RP2, RP4) or with none
//   stated (RP3). RK1 is RP1 without the Error. As in record/TestTxModelReportRun.al, whose Update report commits its own writes and is
//   refused while the caller has an uncommitted write.
//   S cells: the subscriber starts a session that runs X30, waits until it ended, and goes on. As in
//   session-system/background-session/BgSessionBoundaries.al: StartSession needs TestIsolation = Disabled, and BC 27 refuses it in this
//   harness (TestStartSessionNotAllowed).
// MEASURED by a CI run of an earlier head, before XI4's note, the same on BC 27.5, 28.5 and 29.0 for the R, K, XI, XK, RP and RK cells: every
//   commit is durable, the one of a used Codeunit.Run, a used import and an Update report too, and an error undoes only the writes since the
//   last one. In R10, R11, XI3, XI4 and RP3 nothing has committed, so everything the subscriber did is undone. In RP4 BC refuses the report
//   with its own error. For the S cells: on BC 28.5 and 29.0 the session starts and ends and row 30 stays; BC 27.5 refuses the StartSession
//   with TestStartSessionNotAllowed, so there is no row 30.
// PREDICTED, not measured yet: the XI cells read "imported" (the entry numbers the XmlPort's OnAfterInsertRecord saw) as 30, XI4 too.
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
            'XI1':
                begin
                    ImportUsed(false);
                    Ins(20);
                    Fail();
                end;
            'XI2':
                begin
                    Ins(10);
                    Commit();
                    ImportUsed(false);
                    Ins(20);
                    Fail();
                end;
            'XI3':
                begin
                    ImportStatement();
                    Fail();
                end;
            'XI4':
                begin
                    ImportUsed(true);
                    Ins(20);
                    Fail();
                end;
            'XK1':
                begin
                    ImportUsed(false);
                    Ins(20);
                end;
            'RP1':
                begin
                    Report.Run(Report::"TxB Run Update Report", false);
                    Ins(20);
                    Fail();
                end;
            'RP2':
                begin
                    Ins(10);
                    Commit();
                    Report.Run(Report::"TxB Run Update Report", false);
                    Ins(20);
                    Fail();
                end;
            'RP3':
                begin
                    Report.Run(Report::"TxB Run Plain Report", false);
                    Ins(20);
                    Fail();
                end;
            'RP4':
                begin
                    Ins(10);
                    Report.Run(Report::"TxB Run Update Report", false);
                    Fail();
                end;
            'RK1':
                begin
                    Report.Run(Report::"TxB Run Update Report", false);
                    Ins(20);
                end;
            else
                Error('unknown scenario %1', Scenario);
        end;
    end;

    // The used form of the static import traps the import's own error and answers false.
    local procedure ImportUsed(Failing: Boolean)
    var
        Payload: Record "ALT Blob" temporary;
        InStr: InStream;
    begin
        OpenPayload(Payload, InStr, Failing);
        if Xmlport.Import(Xmlport::"TxB Run XmlPort", InStr) then;
    end;

    local procedure ImportStatement()
    var
        Payload: Record "ALT Blob" temporary;
        InStr: InStream;
    begin
        OpenPayload(Payload, InStr, false);
        Xmlport.Import(Xmlport::"TxB Run XmlPort", InStr);
    end;

    // Row 30; with Failing, a second element whose Integer key cannot be read, so the import raises after the first row.
    local procedure OpenPayload(var Payload: Record "ALT Blob" temporary; var InStr: InStream; Failing: Boolean)
    var
        OutStr: OutStream;
        Elements: Text;
    begin
        Elements := '<Row><EntryNo>30</EntryNo><Source>import</Source></Row>';
        if Failing then
            Elements += '<Row><EntryNo>NotAnInteger</EntryNo><Source>import</Source></Row>';
        Payload.Code := 'TMP';
        Payload.Insert();
        Payload.Data.CreateOutStream(OutStr);
        OutStr.WriteText('<?xml version="1.0" encoding="UTF-8"?><Rows>' + Elements + '</Rows>');
        Payload.Data.CreateInStream(InStr);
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

// local object: the rows the XmlPort inserted; a single instance, so the note outlives the rollback of the import and of the subscriber.
codeunit 69653 "TxB Run Import Note"
{
    SingleInstance = true;

    var
        Rows: Text;

    procedure Reset()
    begin
        Rows := '';
    end;

    procedure Keep(EntryNo: Text)
    begin
        if Rows <> '' then
            Rows += ',';
        Rows += EntryNo;
    end;

    procedure Inserted(): Text
    begin
        exit(Rows);
    end;
}

// local object: imports rows into "TxB Row".
xmlport 69620 "TxB Run XmlPort"
{
    Direction = Import;
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Rows)
        {
            tableelement(Row; "TxB Row")
            {
                fieldelement(EntryNo; Row."Entry No.") { }
                fieldelement(Source; Row.Source) { }

                trigger OnAfterInsertRecord()
                var
                    ImportNote: Codeunit "TxB Run Import Note";
                begin
                    ImportNote.Keep(Format(Row."Entry No."));
                end;
            }
        }
    }
}

// local object: inserts row 30, TransactionType Update.
report 69620 "TxB Run Update Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;
    TransactionType = Update;

    dataset
    {
        dataitem(Loop; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            trigger OnAfterGetRecord()
            var
                Row: Record "TxB Row";
            begin
                Row."Entry No." := 30;
                Row.Source := 'report';
                Row.Insert();
            end;
        }
    }
}

// local object: inserts row 30, no TransactionType stated.
report 69621 "TxB Run Plain Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Loop; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            trigger OnAfterGetRecord()
            var
                Row: Record "TxB Row";
            begin
                Row."Entry No." := 30;
                Row.Source := 'report';
                Row.Insert();
            end;
        }
    }
}

codeunit 69641 "TxB Run Commit Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure IsolatedSubscriber_UsedRun_NothingBefore_RunRowStays()
    // CLAIM: (R1) A used Run of X30 with nothing written before, then Error: row 30 stays.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('R1', Observer);
        Observer.Expect('last error', 'txb run subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,30=run');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_UsedRunThatWritesNothing_InsertThenError_InsertRolledBack()
    // CLAIM: (R2) A used Run of a codeunit that writes nothing, insert row 20, Error: row 20 is rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('R2', Observer);
        Observer.Expect('last error', 'txb run subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_CommitThenUsedRun_CommittedAndRunRowsStay()
    // CLAIM: (R3) Insert 10, Commit, a used Run of X30, insert 20, Error: rows 10 and 30 stay and row 20 is rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('R3', Observer);
        Observer.Expect('last error', 'txb run subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,10=subscriber,30=run');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_CommitThenUsedRunThatWritesNothing_CommittedRowStays()
    // CLAIM: (R4) Insert 10, Commit, a used Run of a codeunit that writes nothing, insert 20, Error: row 10 stays.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('R4', Observer);
        Observer.Expect('last error', 'txb run subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,10=subscriber');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_UsedRunThatFails_NoRowStays()
    // CLAIM: (R5) A used Run that inserts row 30 and raises, insert row 20, Error: neither row stays.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('R5', Observer);
        Observer.Expect('last error', 'txb run subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_CommitThenUsedRunThatFails_CommittedRowStays()
    // CLAIM: (R6) Insert 10, Commit, a used Run that inserts 30 and raises, insert 20, Error: only row 10 stays of the three.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('R6', Observer);
        Observer.Expect('last error', 'txb run subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,10=subscriber');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_TwoUsedRuns_BothRunRowsStay()
    // CLAIM: (R7) A used Run that inserts row 30, a used Run that inserts row 31, Error: both rows stay.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('R7', Observer);
        Observer.Expect('last error', 'txb run subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,30=run,31=run');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_CommitInsideUsedRun_BothRunRowsStay()
    // CLAIM: (R8) A used Run of a codeunit that inserts 30, commits and inserts 31, then Error: both rows stay.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('R8', Observer);
        Observer.Expect('last error', 'txb run subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,30=run,31=run');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_UsedRunTwoHelpersDown_RunRowStays()
    // CLAIM: (R9) The used Run of X30 two helper levels below the subscriber, then Error: row 30 stays.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('R9', Observer);
        Observer.Expect('last error', 'txb run subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,30=run');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_StatementRun_NothingBefore_RunRowRolledBack()
    // CLAIM: (R10) A Run of X30 as a statement with nothing written before, then Error: row 30 is rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('R10', Observer);
        Observer.Expect('last error', 'txb run subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_InsertThenStatementRun_NoRowStays()
    // CLAIM: (R11) Insert 10 without a Commit, a Run of X30 as a statement, Error: rows 10 and 30 are rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('R11', Observer);
        Observer.Expect('last error', 'txb run subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_UsedRunWithoutError_Control_RunRowStays()
    // CLAIM: (K1) The control of R1 without the Error: row 30 stays and there is no last error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('K1', Observer);
        Observer.Expect('last error', '');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,30=run');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_CommitThenUsedRunWithoutError_Control_AllRowsStay()
    // CLAIM: (K3) The control of R3 without the Error: rows 10, 20 and 30 stay and there is no last error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('K3', Observer);
        Observer.Expect('last error', '');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,10=subscriber,20=subscriber,30=run');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_UsedImport_NothingBefore_ImportRowStays()
    // CLAIM: (XI1) A used static XmlPort.Import of row 30 with nothing written before, insert 20, Error: row 30 stays.
    var
        Observer: Codeunit "Probe Observer";
        ImportNote: Codeunit "TxB Run Import Note";
    begin
        Initialize();
        RaiseAndObserve('XI1', Observer);
        Observer.Observe('imported', ImportNote.Inserted());
        Observer.Expect('last error', 'txb run subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,30=import');
        Observer.Expect('imported', '30');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_CommitThenUsedImport_CommittedAndImportRowsStay()
    // CLAIM: (XI2) Insert 10, Commit, a used import of row 30, insert 20, Error: rows 10 and 30 stay and row 20 is rolled back.
    var
        Observer: Codeunit "Probe Observer";
        ImportNote: Codeunit "TxB Run Import Note";
    begin
        Initialize();
        RaiseAndObserve('XI2', Observer);
        Observer.Observe('imported', ImportNote.Inserted());
        Observer.Expect('last error', 'txb run subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,10=subscriber,30=import');
        Observer.Expect('imported', '30');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_StatementImport_NothingBefore_ImportRowRolledBack()
    // CLAIM: (XI3) An import as a statement with nothing written before, then Error: row 30 is rolled back.
    var
        Observer: Codeunit "Probe Observer";
        ImportNote: Codeunit "TxB Run Import Note";
    begin
        Initialize();
        RaiseAndObserve('XI3', Observer);
        Observer.Observe('imported', ImportNote.Inserted());
        Observer.Expect('last error', 'txb run subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller');
        Observer.Expect('imported', '30');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_UsedImportThatFails_NoRowStays()
    // CLAIM: (XI4) A used import that inserts row 30, seen by the OnAfterInsertRecord note, and then fails, insert row 20, Error: neither
    //   row stays.
    var
        Observer: Codeunit "Probe Observer";
        ImportNote: Codeunit "TxB Run Import Note";
    begin
        Initialize();
        RaiseAndObserve('XI4', Observer);
        Observer.Observe('imported', ImportNote.Inserted());
        Observer.Expect('last error', 'txb run subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller');
        Observer.Expect('imported', '30');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_UsedImportWithoutError_Control_AllRowsStay()
    // CLAIM: (XK1) The control of XI1 without the Error: rows 20 and 30 stay and there is no last error.
    var
        Observer: Codeunit "Probe Observer";
        ImportNote: Codeunit "TxB Run Import Note";
    begin
        Initialize();
        RaiseAndObserve('XK1', Observer);
        Observer.Observe('imported', ImportNote.Inserted());
        Observer.Expect('last error', '');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,20=subscriber,30=import');
        Observer.Expect('imported', '30');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_UpdateReport_NothingBefore_ReportRowStays()
    // CLAIM: (RP1) A report with TransactionType Update run with nothing written before, insert 20, Error: row 30 stays.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('RP1', Observer);
        Observer.Expect('last error', 'txb run subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,30=report');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_CommitThenUpdateReport_CommittedAndReportRowsStay()
    // CLAIM: (RP2) Insert 10, Commit, the Update report, insert 20, Error: rows 10 and 30 stay and row 20 is rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('RP2', Observer);
        Observer.Expect('last error', 'txb run subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,10=subscriber,30=report');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_PlainReport_NothingBefore_ReportRowRolledBack()
    // CLAIM: (RP3) A report with no TransactionType stated, nothing written before, insert 20, Error: neither row stays.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('RP3', Observer);
        Observer.Expect('last error', 'txb run subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_InsertThenUpdateReport_IsRefused()
    // CLAIM: (RP4) Insert 10 without a Commit, then the Update report: BC refuses the report and row 10 is rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('RP4', Observer);
        Observer.Expect('last error', 'An error occurred and the transaction is stopped. Contact your administrator or partner for further assistance.');
        Observer.Expect('rows', '1=caller,2=caller,3=caller');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_UpdateReportWithoutError_Control_AllRowsStay()
    // CLAIM: (RK1) The control of RP1 without the Error: rows 20 and 30 stay and there is no last error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('RK1', Observer);
        Observer.Expect('last error', '');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,20=subscriber,30=report');
        Observer.Verify();
    end;

    // The raise; observes the last error and the rows.
    local procedure RaiseAndObserve(Scenario: Code[10]; var Observer: Codeunit "Probe Observer")
    var
        Publisher: Codeunit "TxB Run Publisher";
    begin
        Publisher.Raise(Scenario);
        Observer.Observe('last error', GetLastErrorText());
        Observer.Observe('rows', Rows());
    end;

    // Every test starts here: rows 1, 2 and 3, committed, no last error, and no note from an earlier import.
    local procedure Initialize()
    var
        ImportNote: Codeunit "TxB Run Import Note";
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
        ImportNote.Reset();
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
    procedure IsolatedSubscriber_StartSession_NothingBefore_SessionRowStaysFromBC28()
    // CLAIM: (S1) Nothing written before, a session that inserts row 30, waited for, then Error: row 30 stays. That is BC 28 and later; BC
    //   27 refuses the StartSession, so no row 30 there.
    var
        Observer: Codeunit "Probe Observer";
        Seen: Codeunit "TxB Run Seen";
    begin
        Initialize();
        RaiseAndObserve('S1', Observer);
        Seen.Report(Observer);
        Observer.Expect('last error', 'txb run subscriber fails');
#if BC28PLUS
        Observer.Expect('rows', '1=caller,2=caller,3=caller,30=run');
        Observer.Expect('start_ok', 'Yes');
        Observer.Expect('session_ended', 'Yes');
        Observer.Expect('start|code', '');
#else
        Observer.Expect('rows', '1=caller,2=caller,3=caller');
        Observer.Expect('start_ok', 'No');
        Observer.Expect('session_ended', 'not started');
        Observer.Expect('start|code', 'TestStartSessionNotAllowed');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_CommitThenStartSession_SessionRowStaysFromBC28()
    // CLAIM: (S2) Insert 10, Commit, the session of S1, insert row 20, Error: rows 10 and 30 stay and row 20 is rolled back. That is BC 28
    //   and later; BC 27 refuses the StartSession, so no row 30 there.
    var
        Observer: Codeunit "Probe Observer";
        Seen: Codeunit "TxB Run Seen";
    begin
        Initialize();
        RaiseAndObserve('S2', Observer);
        Seen.Report(Observer);
        Observer.Expect('last error', 'txb run subscriber fails');
#if BC28PLUS
        Observer.Expect('rows', '1=caller,2=caller,3=caller,10=subscriber,30=run');
        Observer.Expect('start_ok', 'Yes');
        Observer.Expect('session_ended', 'Yes');
        Observer.Expect('start|code', '');
#else
        Observer.Expect('rows', '1=caller,2=caller,3=caller,10=subscriber');
        Observer.Expect('start_ok', 'No');
        Observer.Expect('session_ended', 'not started');
        Observer.Expect('start|code', 'TestStartSessionNotAllowed');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_StartSessionWithoutError_Control_SessionRowStaysFromBC28()
    // CLAIM: (S3) The control of S1 without the Error: row 30 stays. That is BC 28 and later; BC 27 refuses the StartSession, so no row 30
    //   there.
    var
        Observer: Codeunit "Probe Observer";
        Seen: Codeunit "TxB Run Seen";
    begin
        Initialize();
        RaiseAndObserve('S3', Observer);
        Seen.Report(Observer);
        Observer.Expect('last error', '');
#if BC28PLUS
        Observer.Expect('rows', '1=caller,2=caller,3=caller,30=run');
        Observer.Expect('start_ok', 'Yes');
        Observer.Expect('session_ended', 'Yes');
        Observer.Expect('start|code', '');
#else
        Observer.Expect('rows', '1=caller,2=caller,3=caller');
        Observer.Expect('start_ok', 'No');
        Observer.Expect('session_ended', 'not started');
        Observer.Expect('start|code', 'TestStartSessionNotAllowed');
#endif
        Observer.Verify();
    end;

    // The raise; observes the last error and the rows.
    local procedure RaiseAndObserve(Scenario: Code[10]; var Observer: Codeunit "Probe Observer")
    var
        Publisher: Codeunit "TxB Run Publisher";
    begin
        Publisher.Raise(Scenario);
        Observer.Observe('last error', GetLastErrorText());
        Observer.Observe('rows', Rows());
    end;

    // Every test starts here: rows 1, 2 and 3, committed, no last error, and nothing seen of an earlier session.
    local procedure Initialize()
    var
        Row: Record "TxB Row";
        Seen: Codeunit "TxB Run Seen";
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
        Seen.Keep('', '', '');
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
