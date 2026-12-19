// Probe: transaction boundaries for AL Runner issues 10987 and 10993
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-isolated
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-integer-integer-string-table-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-commit-method
// Scope: in-scope
// Fixtures used: self-contained tables 69622, 69623, 69624, 69625, 69626; codeunits 69627 (publisher),
//   69629, 69630, 69631 (subscribers), 69628 (SingleInstance order log, used only by "TxB Event Tests"),
//   69632 (event tests), 69633 (session worker), 69634 (session tests); Probe Observer (69160)
//
// Part 1, "TxB Event Tests" (AL Runner issue 10987): an isolated event subscriber that commits and then raises. The measured base
// is codeunits/TransactionEndShapes.al:112 (CommitThenError_RowsAfterTheEvent, BC 27.5, 28.5, 29.0): the row the subscriber wrote
// before its Commit stays, the row after it is rolled back, and the error does not reach the caller. "base" below is that shape
// on this file's tables: insert row 1, Commit, insert row 20, Error. Every cell reads the rows it touched, the count, the last error
// and whether the raise returned. The caller holds no pending write at the raise (Initialize commits), as in the base.
//   H1 where the Commit runs: in the subscriber body (the pinned base), in a helper, two and three helper levels down.
//   H2 what is around the Commit (same post-commit insert of row 20 and Error): an empty Commit; a committed Modify and a committed
//      Delete of a row the caller seeded and committed; 2 and 5 pre-commit inserts; an insert whose OnInsert writes a second table,
//      before and after the Commit.
//   H3 several subscribers on one raise: a second subscriber that writes and succeeds; a second one that reads rows 1 and 20 at
//      its entry; three subscribers (writer, base, reader). Subscriber order is not documented: a SingleInstance log records the
//      order and what each reader saw; the reading includes it. "TxB Subscriber" runs base in every H3 cell.
//   H4 an isolated event raised inside the base subscriber between its Commit and row 20: the inner subscriber succeeds; errors
//      without a Commit; commits and then errors; and the inner error without a Commit under an outer subscriber that ends cleanly.
//   H5 a table that holds rows the caller wrote and committed before the raise (rows 101 and 102): base on that table; the
//      subscriber modifies row 101 before its Commit; and after its Commit. This stands for the runner's "demo table" (a Base App
//      table whose demo rows the runtime does not hold): in BC a table holding committed rows before the event is the same to the
//      transaction whether demo data or the caller put them there. No cell writes a real demo table: corpus probes
//      never write Microsoft tables (the database is shared by every test).
//   H6 error and publisher routes: the Error from a helper; from the OnInsert trigger of the post-commit insert; the raise inside
//      the publisher's OnRun called as "if Publisher.Run() then"; the same with an Error in OnRun after the raise; a direct call of
//      a publisher procedure that raises and then errors, under asserterror.
// Every cell asserts what BC 27.5, 28.5 and 29.0 gave, the same on all three (the run is cited in the pull request); H1a was predicted
// by TransactionEndShapes.al:112-131. Readings: the subscriber's writes up to its last Commit stay and the writes after it are rolled
// back, wherever the Commit runs (H1), whatever the committed write is (insert, Modify, Delete, 1/2/5 rows, a trigger's second-table
// write) and when the Commit is empty (nothing stays, H2a). A later subscriber sees the committed row and not the rolled-back one; an
// earlier subscriber's write stays (H3, order "base" first). Nested (H4): an inner subscriber that succeeds or commits keeps its
// committed row after the outer error; an inner error rolls back only the inner writes, and with an outer that ends cleanly its
// GetLastErrorText is the inner error. H5: the caller's committed rows are untouched unless the subscriber modified them before its
// Commit. H6: an error from a helper or an OnInsert trigger gives the same rows; inside "if Publisher.Run() then" the Run returns
// true, with an Error in OnRun after the raise it returns false; under asserterror after a direct call the subscriber's committed
// row stays. The error never reaches the caller; the last error is the failing code's text.
//
// Part 2, "TxB Session Tests" (AL Runner issue 10993): a background session (Session.StartSession without Timeout) whose run raises.
// The measured base is session-system/background-session/BgSessionRollback.al (BR03-BR06, BC 28.5, 29.0): a failed session's
// writes since its last Commit are rolled back and what it committed stays. The cells here are the shapes BR03-BR06 do not cover:
//   S01-S04 a write, the Commit, the Error in a helper, and all three two helper levels down.
//   S05-S06 2 and 5 inserts, then Error. S07-S09 the one Commit before, between and after the inserts.
//   S10-S11 an insert whose OnInsert inserts into the same table, into a second table. S12 a literal Error in OnInsert.
//   S13-S17 contrasts: two write kinds (insert, Commit, Modify), an Error with a Label text, a duplicate-key Insert of a row the starter
//      committed (platform error), Modify then Commit, two Commits.
// Harness and version handling copied from BgSessionRollback.al: StartSession inside a test needs TestIsolation = Disabled. On BC 28 and
// later the session starts and ends; on BC 27 "Test Runner - Isol. Codeunit" (130450) refuses it with TestStartSessionNotAllowed,
// pinned by RQ_D03's #else branch (codeunits/run-onrun/RqIsolationModes.al) and asserted as in BgSessionRollback.al:302. On BC 28 and
// later the harness lines are asserted as in BgSessionRollback.al:292 and the rows as BC 28.5 and 29.0 gave them, the same on both
// (the run is cited in the pull request): the writes up to the session's last Commit stay and the writes after it are rolled back,
// whatever the error source (literal, helper, Label, OnInsert, duplicate key), wherever the write, Commit or Error runs (helpers, two
// levels down), for 1, 2 and 5 rows, for trigger writes to the same or a second table, and for Modify as for Insert. A Commit with
// nothing after it keeps everything (S09); with two Commits both committed parts stay (S17).
// BC versions: 27.5, 28.5, 29.0

// local object: the rows the isolated subscribers write.
table 69622 "TxB Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Source; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

// local object: OnInsert (Insert(true)) writes "TxB Side Row" with the same Entry No., then raises when Source is 'raise'.
table 69623 "TxB Trig Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Source; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Side: Record "TxB Side Row";
    begin
        Side."Entry No." := "Entry No.";
        Side.Source := 'trigger';
        Side.Insert();
        if Source = 'raise' then
            Error('txb trigger refuses the insert');
    end;
}

// local object: the second table the OnInsert of "TxB Trig Row" writes.
table 69624 "TxB Side Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Source; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

// local object: the rows the background session writes. OnInsert (Insert(true)) by Value: 'SAME' inserts the row Key + '-T' in this
// table, 'SIDE' inserts Key into "TxB Ses Side", 'RAISE' raises.
table 69625 "TxB Ses Row"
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

    trigger OnInsert()
    var
        Row: Record "TxB Ses Row";
        Side: Record "TxB Ses Side";
    begin
        case Value of
            'SAME':
                begin
                    Row."Key" := CopyStr("Key" + '-T', 1, MaxStrLen(Row."Key"));
                    Row.Value := 'TRIGGER';
                    Row.Insert();
                end;
            'SIDE':
                begin
                    Side."Key" := "Key";
                    Side.Insert();
                end;
            'RAISE':
                Error('txb session trigger refuses the insert');
        end;
    end;
}

// local object: the second table the OnInsert of "TxB Ses Row" writes.
table 69626 "TxB Ses Side"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key"; Code[30]) { }
    }

    keys
    {
        key(PK; "Key") { Clustered = true; }
    }
}

// local object: the isolated events. OnRun raises OnOne with the scenario SetRun gave and, when asked, raises after it.
codeunit 69627 "TxB Publisher"
{
    var
        RunScenario: Code[20];
        RunFailsAfter: Boolean;

    trigger OnRun()
    begin
        OnOne(RunScenario);
        if RunFailsAfter then
            Error('txb run fails after the event');
    end;

    procedure SetRun(Scenario: Code[20]; FailsAfter: Boolean)
    begin
        RunScenario := Scenario;
        RunFailsAfter := FailsAfter;
    end;

    procedure RaiseOne(Scenario: Code[20])
    begin
        OnOne(Scenario);
    end;

    procedure RaiseOneThenFail(Scenario: Code[20])
    begin
        OnOne(Scenario);
        Error('txb caller fails after the event');
    end;

    procedure RaiseTwo(Scenario: Code[20])
    begin
        OnTwo(Scenario);
    end;

    procedure RaiseThree(Scenario: Code[20])
    begin
        OnThree(Scenario);
    end;

    procedure RaiseInner(Scenario: Code[20])
    begin
        OnInner(Scenario);
    end;

    // One subscriber: "TxB Subscriber".
    [IntegrationEvent(false, false, true)]
    local procedure OnOne(Scenario: Code[20])
    begin
    end;

    // Two subscribers: "TxB Subscriber", "TxB Second Sub".
    [IntegrationEvent(false, false, true)]
    local procedure OnTwo(Scenario: Code[20])
    begin
    end;

    // Three subscribers: "TxB Subscriber", "TxB Second Sub", "TxB Third Sub".
    [IntegrationEvent(false, false, true)]
    local procedure OnThree(Scenario: Code[20])
    begin
    end;

    // One subscriber: "TxB Subscriber" (InnerWork), raised from inside its H4 scenarios.
    [IntegrationEvent(false, false, true)]
    local procedure OnInner(Scenario: Code[20])
    begin
    end;
}

// local object: SingleInstance, survives the rollbacks. Only "TxB Event Tests" and the subscribers it raises use it.
codeunit 69628 "TxB Order Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Reset()
    begin
        Entries := '';
    end;

    procedure Add(Entry: Text)
    begin
        if Entries <> '' then
            Entries += ';';
        Entries += Entry;
    end;

    procedure Get(): Text
    begin
        exit(Entries);
    end;

    // What a reader sees of rows 1, 10 and 20 at its entry.
    procedure Seen(Who: Text): Text
    var
        Row: Record "TxB Row";
    begin
        exit(StrSubstNo('%1(1=%2,10=%3,20=%4)', Who, Row.Get(1), Row.Get(10), Row.Get(20)));
    end;
}

// local object: the subscriber under test. The scenario decides what it does.
codeunit 69629 "TxB Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"TxB Publisher", 'OnOne', '', false, false)]
    local procedure OnOne(Scenario: Code[20])
    begin
        Work(Scenario);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"TxB Publisher", 'OnTwo', '', false, false)]
    local procedure OnTwo(Scenario: Code[20])
    begin
        Work(Scenario);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"TxB Publisher", 'OnThree', '', false, false)]
    local procedure OnThree(Scenario: Code[20])
    begin
        Work(Scenario);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"TxB Publisher", 'OnInner', '', false, false)]
    local procedure OnInner(Scenario: Code[20])
    begin
        InnerWork(Scenario);
    end;

    local procedure Work(Scenario: Code[20])
    var
        Row: Record "TxB Row";
        Publisher: Codeunit "TxB Publisher";
        Log: Codeunit "TxB Order Log";
        i: Integer;
    begin
        Log.Add('base');
        case Scenario of
            'BASE', 'H3A', 'H3B', 'H3C':
                begin
                    Ins(1);
                    Commit();
                    Ins(20);
                    Error('txb subscriber fails');
                end;
            'H1B':
                begin
                    Ins(1);
                    CommitHere();
                    Ins(20);
                    Error('txb subscriber fails');
                end;
            'H1C':
                begin
                    Ins(1);
                    CommitTwoDown();
                    Ins(20);
                    Error('txb subscriber fails');
                end;
            'H1D':
                begin
                    Ins(1);
                    CommitThreeDown();
                    Ins(20);
                    Error('txb subscriber fails');
                end;
            'H2A':
                begin
                    Commit();
                    Ins(20);
                    Error('txb subscriber fails');
                end;
            'H2B':
                begin
                    Row.Get(50);
                    Row.Source := 'subscriber';
                    Row.Modify();
                    Commit();
                    Ins(20);
                    Error('txb subscriber fails');
                end;
            'H2C':
                begin
                    Row.Get(50);
                    Row.Delete();
                    Commit();
                    Ins(20);
                    Error('txb subscriber fails');
                end;
            'H2D':
                begin
                    Ins(1);
                    Ins(2);
                    Commit();
                    Ins(20);
                    Error('txb subscriber fails');
                end;
            'H2E':
                begin
                    for i := 1 to 5 do
                        Ins(i);
                    Commit();
                    Ins(20);
                    Error('txb subscriber fails');
                end;
            'H2F':
                begin
                    InsTrig(1, 'side');
                    Commit();
                    Ins(20);
                    Error('txb subscriber fails');
                end;
            'H2G':
                begin
                    Ins(1);
                    Commit();
                    InsTrig(20, 'side');
                    Error('txb subscriber fails');
                end;
            'H4A', 'H4B', 'H4C', 'H4D':
                begin
                    Ins(1);
                    Commit();
                    Publisher.RaiseInner(Scenario);
                    Log.Add('outer-after-inner');
                    Ins(20);
                    if Scenario <> 'H4D' then
                        Error('txb subscriber fails');
                end;
            'H5B':
                begin
                    Row.Get(101);
                    Row.Source := 'subscriber';
                    Row.Modify();
                    Commit();
                    Ins(20);
                    Error('txb subscriber fails');
                end;
            'H5C':
                begin
                    Ins(1);
                    Commit();
                    Row.Get(101);
                    Row.Source := 'subscriber';
                    Row.Modify();
                    Error('txb subscriber fails');
                end;
            'H6A':
                begin
                    Ins(1);
                    Commit();
                    Ins(20);
                    FailHere();
                end;
            'H6B':
                begin
                    Ins(1);
                    Commit();
                    InsTrig(20, 'raise');
                end;
            else
                Error('unknown scenario %1', Scenario);
        end;
    end;

    local procedure InnerWork(Scenario: Code[20])
    var
        Log: Codeunit "TxB Order Log";
    begin
        Log.Add('inner');
        case Scenario of
            'H4A':
                Ins(3);
            'H4B', 'H4D':
                begin
                    Ins(3);
                    Error('txb inner subscriber fails');
                end;
            'H4C':
                begin
                    Ins(3);
                    Commit();
                    Ins(4);
                    Error('txb inner subscriber fails');
                end;
            else
                Error('unknown inner scenario %1', Scenario);
        end;
    end;

    local procedure Ins(EntryNo: Integer)
    var
        Row: Record "TxB Row";
    begin
        Row."Entry No." := EntryNo;
        Row.Source := 'subscriber';
        Row.Insert();
    end;

    local procedure InsTrig(EntryNo: Integer; Source: Text[30])
    var
        Row: Record "TxB Trig Row";
    begin
        Row."Entry No." := EntryNo;
        Row.Source := Source;
        Row.Insert(true);
    end;

    local procedure CommitHere()
    begin
        Commit();
    end;

    local procedure CommitTwoDown()
    begin
        CommitHere();
    end;

    local procedure CommitThreeDown()
    begin
        CommitTwoDown();
    end;

    local procedure FailHere()
    begin
        Error('txb subscriber fails');
    end;
}

// local object: the second subscriber of OnTwo and OnThree. H3A and H3C: inserts row 10 and succeeds. H3B: logs what it sees.
codeunit 69630 "TxB Second Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"TxB Publisher", 'OnTwo', '', false, false)]
    local procedure OnTwo(Scenario: Code[20])
    begin
        Work(Scenario);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"TxB Publisher", 'OnThree', '', false, false)]
    local procedure OnThree(Scenario: Code[20])
    begin
        Work(Scenario);
    end;

    local procedure Work(Scenario: Code[20])
    var
        Row: Record "TxB Row";
        Log: Codeunit "TxB Order Log";
    begin
        case Scenario of
            'H3A', 'H3C':
                begin
                    Log.Add('writer');
                    Row."Entry No." := 10;
                    Row.Source := 'writer';
                    Row.Insert();
                end;
            'H3B':
                Log.Add(Log.Seen('reader'));
        end;
    end;
}

// local object: the third subscriber of OnThree. Logs what it sees.
codeunit 69631 "TxB Third Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"TxB Publisher", 'OnThree', '', false, false)]
    local procedure OnThree(Scenario: Code[20])
    var
        Log: Codeunit "TxB Order Log";
    begin
        Log.Add(Log.Seen('reader'));
    end;
}

codeunit 69632 "TxB Event Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // No pending write at the raise: the event is isolated only when nothing is pending in the caller's transaction.
    local procedure Initialize()
    var
        Row: Record "TxB Row";
        Trig: Record "TxB Trig Row";
        Side: Record "TxB Side Row";
        Log: Codeunit "TxB Order Log";
    begin
        Row.DeleteAll();
        Trig.DeleteAll();
        Side.DeleteAll();
        Commit();
        Log.Reset();
        ClearLastError();
    end;

    // Initialize, then the given rows of "TxB Row" with Source 'caller', committed.
    local procedure InitializeSeeded(First: Integer; Second: Integer)
    var
        Row: Record "TxB Row";
    begin
        Initialize();
        Row."Entry No." := First;
        Row.Source := 'caller';
        Row.Insert();
        if Second <> 0 then begin
            Row."Entry No." := Second;
            Row.Source := 'caller';
            Row.Insert();
        end;
        Commit();
    end;

    local procedure Has(EntryNo: Integer): Text
    var
        Row: Record "TxB Row";
    begin
        exit(Format(Row.Get(EntryNo)));
    end;

    local procedure SourceOf(EntryNo: Integer): Text
    var
        Row: Record "TxB Row";
    begin
        if not Row.Get(EntryNo) then
            exit('<no row>');
        exit(Row.Source);
    end;

    local procedure HasTrig(EntryNo: Integer): Text
    var
        Row: Record "TxB Trig Row";
    begin
        exit(Format(Row.Get(EntryNo)));
    end;

    local procedure HasSide(EntryNo: Integer): Text
    var
        Row: Record "TxB Side Row";
    begin
        exit(Format(Row.Get(EntryNo)));
    end;

    local procedure CountRows(): Text
    var
        Row: Record "TxB Row";
    begin
        exit(Format(Row.Count()));
    end;

    // H1a: the pinned base on this file's tables. Asserted as TransactionEndShapes.al:112-131 (row before the Commit stays, row
    // after it is rolled back, the subscriber's error is the last error and does not reach the caller).
    [Test]
    procedure H1a_CommitInBody_RowsAfterTheEvent()
    var
        Publisher: Codeunit "TxB Publisher";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Publisher.RaiseOne('BASE');
        Observer.Observe('returned', 'yes');
        Observer.Observe('last error', GetLastErrorText());
        Observer.Observe('row 1', Has(1));
        Observer.Observe('row 20', Has(20));
        Observer.Observe('count', CountRows());
        Observer.Expect('returned', 'yes');
        Observer.Expect('last error', 'txb subscriber fails');
        Observer.Expect('row 1', 'Yes');
        Observer.Expect('row 20', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H1b_CommitInHelper_RowsAfterTheEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RaiseOneAndObserve('H1B', Observer);
        Observer.Expect('returned', 'yes');
        Observer.Expect('last error', 'txb subscriber fails');
        Observer.Expect('row 1', 'Yes');
        Observer.Expect('row 20', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H1c_CommitTwoHelpersDown_RowsAfterTheEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RaiseOneAndObserve('H1C', Observer);
        Observer.Expect('returned', 'yes');
        Observer.Expect('last error', 'txb subscriber fails');
        Observer.Expect('row 1', 'Yes');
        Observer.Expect('row 20', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H1d_CommitThreeHelpersDown_RowsAfterTheEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RaiseOneAndObserve('H1D', Observer);
        Observer.Expect('returned', 'yes');
        Observer.Expect('last error', 'txb subscriber fails');
        Observer.Expect('row 1', 'Yes');
        Observer.Expect('row 20', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H2a_EmptyCommit_RowsAfterTheEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RaiseOneAndObserve('H2A', Observer);
        Observer.Expect('returned', 'yes');
        Observer.Expect('last error', 'txb subscriber fails');
        Observer.Expect('row 1', 'No');
        Observer.Expect('row 20', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    procedure H2b_CommittedModify_RowsAfterTheEvent()
    var
        Publisher: Codeunit "TxB Publisher";
        Observer: Codeunit "Probe Observer";
    begin
        InitializeSeeded(50, 0);
        Publisher.RaiseOne('H2B');
        Observer.Observe('returned', 'yes');
        Observer.Observe('last error', GetLastErrorText());
        Observer.Observe('row 50 source', SourceOf(50));
        Observer.Observe('row 20', Has(20));
        Observer.Observe('count', CountRows());
        Observer.Expect('returned', 'yes');
        Observer.Expect('last error', 'txb subscriber fails');
        Observer.Expect('row 50 source', 'subscriber');
        Observer.Expect('row 20', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H2c_CommittedDelete_RowsAfterTheEvent()
    var
        Publisher: Codeunit "TxB Publisher";
        Observer: Codeunit "Probe Observer";
    begin
        InitializeSeeded(50, 0);
        Publisher.RaiseOne('H2C');
        Observer.Observe('returned', 'yes');
        Observer.Observe('last error', GetLastErrorText());
        Observer.Observe('row 50', Has(50));
        Observer.Observe('row 20', Has(20));
        Observer.Observe('count', CountRows());
        Observer.Expect('returned', 'yes');
        Observer.Expect('last error', 'txb subscriber fails');
        Observer.Expect('row 50', 'No');
        Observer.Expect('row 20', 'No');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    procedure H2d_TwoRowsBeforeCommit_RowsAfterTheEvent()
    var
        Publisher: Codeunit "TxB Publisher";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Publisher.RaiseOne('H2D');
        Observer.Observe('returned', 'yes');
        Observer.Observe('last error', GetLastErrorText());
        Observer.Observe('row 1', Has(1));
        Observer.Observe('row 2', Has(2));
        Observer.Observe('row 20', Has(20));
        Observer.Observe('count', CountRows());
        Observer.Expect('returned', 'yes');
        Observer.Expect('last error', 'txb subscriber fails');
        Observer.Expect('row 1', 'Yes');
        Observer.Expect('row 2', 'Yes');
        Observer.Expect('row 20', 'No');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    procedure H2e_FiveRowsBeforeCommit_RowsAfterTheEvent()
    var
        Publisher: Codeunit "TxB Publisher";
        Observer: Codeunit "Probe Observer";
        i: Integer;
    begin
        Initialize();
        Publisher.RaiseOne('H2E');
        Observer.Observe('returned', 'yes');
        Observer.Observe('last error', GetLastErrorText());
        for i := 1 to 5 do
            Observer.Observe('row ' + Format(i), Has(i));
        Observer.Observe('row 20', Has(20));
        Observer.Observe('count', CountRows());
        Observer.Expect('returned', 'yes');
        Observer.Expect('last error', 'txb subscriber fails');
        Observer.Expect('row 1', 'Yes');
        Observer.Expect('row 2', 'Yes');
        Observer.Expect('row 3', 'Yes');
        Observer.Expect('row 4', 'Yes');
        Observer.Expect('row 5', 'Yes');
        Observer.Expect('row 20', 'No');
        Observer.Expect('count', '5');
        Observer.Verify();
    end;

    [Test]
    procedure H2f_TriggerSecondTableBeforeCommit_RowsAfterTheEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RaiseOneAndObserveTrig('H2F', 1, Observer);
        Observer.Expect('returned', 'yes');
        Observer.Expect('last error', 'txb subscriber fails');
        Observer.Expect('row 1', 'No');
        Observer.Expect('row 20', 'No');
        Observer.Expect('trig row 1', 'Yes');
        Observer.Expect('side row 1', 'Yes');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;

    [Test]
    procedure H2g_TriggerSecondTableAfterCommit_RowsAfterTheEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RaiseOneAndObserveTrig('H2G', 20, Observer);
        Observer.Expect('returned', 'yes');
        Observer.Expect('last error', 'txb subscriber fails');
        Observer.Expect('row 1', 'Yes');
        Observer.Expect('row 20', 'No');
        Observer.Expect('trig row 20', 'No');
        Observer.Expect('side row 20', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H3a_TwoSubscribers_EarlierWriterSucceeds_RowsAfterTheEvent()
    var
        Publisher: Codeunit "TxB Publisher";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Publisher.RaiseTwo('H3A');
        ObserveSubscribers(Observer);
        Observer.Expect('returned', 'yes');
        Observer.Expect('last error', 'txb subscriber fails');
        Observer.Expect('order', 'base;writer');
        Observer.Expect('row 1', 'Yes');
        Observer.Expect('row 10', 'Yes');
        Observer.Expect('row 20', 'No');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    procedure H3b_TwoSubscribers_ReaderOfFailedRows_RowsAfterTheEvent()
    var
        Publisher: Codeunit "TxB Publisher";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Publisher.RaiseTwo('H3B');
        ObserveSubscribers(Observer);
        Observer.Expect('returned', 'yes');
        Observer.Expect('last error', 'txb subscriber fails');
        Observer.Expect('order', 'base;reader(1=Yes,10=No,20=No)');
        Observer.Expect('row 1', 'Yes');
        Observer.Expect('row 10', 'No');
        Observer.Expect('row 20', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H3c_ThreeSubscribers_WriterBaseReader_RowsAfterTheEvent()
    var
        Publisher: Codeunit "TxB Publisher";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Publisher.RaiseThree('H3C');
        ObserveSubscribers(Observer);
        Observer.Expect('returned', 'yes');
        Observer.Expect('last error', 'txb subscriber fails');
        Observer.Expect('order', 'base;writer;reader(1=Yes,10=Yes,20=No)');
        Observer.Expect('row 1', 'Yes');
        Observer.Expect('row 10', 'Yes');
        Observer.Expect('row 20', 'No');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    procedure H4a_NestedInnerSucceeds_RowsAfterTheEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RaiseOneAndObserveNested('H4A', Observer);
        Observer.Expect('returned', 'yes');
        Observer.Expect('last error', 'txb subscriber fails');
        Observer.Expect('order', 'base;inner;outer-after-inner');
        Observer.Expect('row 1', 'Yes');
        Observer.Expect('row 3', 'Yes');
        Observer.Expect('row 4', 'No');
        Observer.Expect('row 20', 'No');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    procedure H4b_NestedInnerErrorsNoCommit_RowsAfterTheEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RaiseOneAndObserveNested('H4B', Observer);
        Observer.Expect('returned', 'yes');
        Observer.Expect('last error', 'txb subscriber fails');
        Observer.Expect('order', 'base;inner;outer-after-inner');
        Observer.Expect('row 1', 'Yes');
        Observer.Expect('row 3', 'No');
        Observer.Expect('row 4', 'No');
        Observer.Expect('row 20', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H4c_NestedInnerCommitsThenErrors_RowsAfterTheEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RaiseOneAndObserveNested('H4C', Observer);
        Observer.Expect('returned', 'yes');
        Observer.Expect('last error', 'txb subscriber fails');
        Observer.Expect('order', 'base;inner;outer-after-inner');
        Observer.Expect('row 1', 'Yes');
        Observer.Expect('row 3', 'Yes');
        Observer.Expect('row 4', 'No');
        Observer.Expect('row 20', 'No');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    procedure H4d_NestedInnerErrorsOuterEndsCleanly_RowsAfterTheEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RaiseOneAndObserveNested('H4D', Observer);
        Observer.Expect('returned', 'yes');
        Observer.Expect('last error', 'txb inner subscriber fails');
        Observer.Expect('order', 'base;inner;outer-after-inner');
        Observer.Expect('row 1', 'Yes');
        Observer.Expect('row 3', 'No');
        Observer.Expect('row 4', 'No');
        Observer.Expect('row 20', 'Yes');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    procedure H5a_CallerCommittedRows_Base_RowsAfterTheEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RaiseSeededAndObserve('BASE', Observer);
        Observer.Expect('returned', 'yes');
        Observer.Expect('last error', 'txb subscriber fails');
        Observer.Expect('row 1', 'Yes');
        Observer.Expect('row 20', 'No');
        Observer.Expect('row 101 source', 'caller');
        Observer.Expect('row 102 source', 'caller');
        Observer.Expect('count', '3');
        Observer.Verify();
    end;

    [Test]
    procedure H5b_CallerCommittedRows_ModifyBeforeCommit_RowsAfterTheEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RaiseSeededAndObserve('H5B', Observer);
        Observer.Expect('returned', 'yes');
        Observer.Expect('last error', 'txb subscriber fails');
        Observer.Expect('row 1', 'No');
        Observer.Expect('row 20', 'No');
        Observer.Expect('row 101 source', 'subscriber');
        Observer.Expect('row 102 source', 'caller');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    procedure H5c_CallerCommittedRows_ModifyAfterCommit_RowsAfterTheEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RaiseSeededAndObserve('H5C', Observer);
        Observer.Expect('returned', 'yes');
        Observer.Expect('last error', 'txb subscriber fails');
        Observer.Expect('row 1', 'Yes');
        Observer.Expect('row 20', 'No');
        Observer.Expect('row 101 source', 'caller');
        Observer.Expect('row 102 source', 'caller');
        Observer.Expect('count', '3');
        Observer.Verify();
    end;

    [Test]
    procedure H6a_ErrorFromHelper_RowsAfterTheEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RaiseOneAndObserve('H6A', Observer);
        Observer.Expect('returned', 'yes');
        Observer.Expect('last error', 'txb subscriber fails');
        Observer.Expect('row 1', 'Yes');
        Observer.Expect('row 20', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H6b_ErrorFromOnInsertAfterCommit_RowsAfterTheEvent()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RaiseOneAndObserveTrig('H6B', 20, Observer);
        Observer.Expect('returned', 'yes');
        Observer.Expect('last error', 'txb trigger refuses the insert');
        Observer.Expect('row 1', 'Yes');
        Observer.Expect('row 20', 'No');
        Observer.Expect('trig row 20', 'No');
        Observer.Expect('side row 20', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H6c_RaiseInsideUsedCodeunitRun_RowsAfterTheRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAndObserve(false, Observer);
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('last error', 'txb subscriber fails');
        Observer.Expect('row 1', 'Yes');
        Observer.Expect('row 20', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H6d_RaiseInsideUsedCodeunitRun_OuterError_RowsAfterTheRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAndObserve(true, Observer);
        Observer.Expect('run ok', 'No');
        Observer.Expect('last error', 'txb run fails after the event');
        Observer.Expect('row 1', 'Yes');
        Observer.Expect('row 20', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure H6e_DirectCallThenOuterError_UnderAsserterror_RowsAfter()
    var
        Publisher: Codeunit "TxB Publisher";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Publisher.RaiseOneThenFail('BASE');
        Observer.ObserveError('outer');
        Observer.Observe('row 1', Has(1));
        Observer.Observe('row 20', Has(20));
        Observer.Observe('count', CountRows());
        Observer.Expect('outer|text', 'txb caller fails after the event');
        Observer.Expect('outer|code', 'Dialog');
        Observer.Expect('row 1', 'Yes');
        Observer.Expect('row 20', 'No');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    // Raises OnOne with the scenario and observes rows 1 and 20.
    local procedure RaiseOneAndObserve(Scenario: Code[20]; var Observer: Codeunit "Probe Observer")
    var
        Publisher: Codeunit "TxB Publisher";
    begin
        Initialize();
        Publisher.RaiseOne(Scenario);
        Observer.Observe('returned', 'yes');
        Observer.Observe('last error', GetLastErrorText());
        Observer.Observe('row 1', Has(1));
        Observer.Observe('row 20', Has(20));
        Observer.Observe('count', CountRows());
    end;

    // Raises OnOne with a scenario that inserts EntryNo into "TxB Trig Row" (whose OnInsert writes "TxB Side Row").
    local procedure RaiseOneAndObserveTrig(Scenario: Code[20]; EntryNo: Integer; var Observer: Codeunit "Probe Observer")
    var
        Publisher: Codeunit "TxB Publisher";
    begin
        Initialize();
        Publisher.RaiseOne(Scenario);
        Observer.Observe('returned', 'yes');
        Observer.Observe('last error', GetLastErrorText());
        Observer.Observe('row 1', Has(1));
        Observer.Observe('row 20', Has(20));
        Observer.Observe('trig row ' + Format(EntryNo), HasTrig(EntryNo));
        Observer.Observe('side row ' + Format(EntryNo), HasSide(EntryNo));
        Observer.Observe('count', CountRows());
    end;

    // After a raise with several subscribers: the order log, the rows 1, 10 and 20.
    local procedure ObserveSubscribers(var Observer: Codeunit "Probe Observer")
    var
        Log: Codeunit "TxB Order Log";
    begin
        Observer.Observe('returned', 'yes');
        Observer.Observe('last error', GetLastErrorText());
        Observer.Observe('order', Log.Get());
        Observer.Observe('row 1', Has(1));
        Observer.Observe('row 10', Has(10));
        Observer.Observe('row 20', Has(20));
        Observer.Observe('count', CountRows());
    end;

    // The outer subscriber inserts 1, commits, raises OnInner (the inner one inserts 3 and maybe 4), inserts 20.
    local procedure RaiseOneAndObserveNested(Scenario: Code[20]; var Observer: Codeunit "Probe Observer")
    var
        Publisher: Codeunit "TxB Publisher";
        Log: Codeunit "TxB Order Log";
    begin
        Initialize();
        Publisher.RaiseOne(Scenario);
        Observer.Observe('returned', 'yes');
        Observer.Observe('last error', GetLastErrorText());
        Observer.Observe('order', Log.Get());
        Observer.Observe('row 1', Has(1));
        Observer.Observe('row 3', Has(3));
        Observer.Observe('row 4', Has(4));
        Observer.Observe('row 20', Has(20));
        Observer.Observe('count', CountRows());
    end;

    // Rows 101 and 102 committed by the caller before the raise.
    local procedure RaiseSeededAndObserve(Scenario: Code[20]; var Observer: Codeunit "Probe Observer")
    var
        Publisher: Codeunit "TxB Publisher";
    begin
        InitializeSeeded(101, 102);
        Publisher.RaiseOne(Scenario);
        Observer.Observe('returned', 'yes');
        Observer.Observe('last error', GetLastErrorText());
        Observer.Observe('row 1', Has(1));
        Observer.Observe('row 20', Has(20));
        Observer.Observe('row 101 source', SourceOf(101));
        Observer.Observe('row 102 source', SourceOf(102));
        Observer.Observe('count', CountRows());
    end;

    // "if Publisher.Run() then": OnRun raises OnOne with the base scenario and, with FailsAfter, raises after the event.
    local procedure RunAndObserve(FailsAfter: Boolean; var Observer: Codeunit "Probe Observer")
    var
        Publisher: Codeunit "TxB Publisher";
        RunOk: Boolean;
    begin
        Initialize();
        Publisher.SetRun('BASE', FailsAfter);
        if Publisher.Run() then
            RunOk := true;
        Observer.Observe('run ok', Format(RunOk));
        Observer.Observe('last error', GetLastErrorText());
        Observer.Observe('row 1', Has(1));
        Observer.Observe('row 20', Has(20));
        Observer.Observe('count', CountRows());
    end;
}

// local object: runs in the background session; the record's Key names the scenario. Row keys start with the scenario key.
codeunit 69633 "TxB Ses Worker"
{
    TableNo = "TxB Ses Row";

    var
        FailLbl: Label 'txb session fails from a label';

    trigger OnRun()
    var
        i: Integer;
    begin
        case Rec."Key" of
            'S01':
                begin
                    PutHere('S01-A');
                    Commit();
                    Put('S01-B');
                    Error('txb session fails');
                end;
            'S02':
                begin
                    Put('S02-A');
                    CommitHere();
                    Put('S02-B');
                    Error('txb session fails');
                end;
            'S03':
                begin
                    Put('S03-A');
                    Commit();
                    Put('S03-B');
                    FailHere();
                end;
            'S04':
                begin
                    PutTwoDown('S04-A');
                    CommitTwoDown();
                    PutTwoDown('S04-B');
                    FailTwoDown();
                end;
            'S05':
                begin
                    Put('S05-1');
                    Put('S05-2');
                    Error('txb session fails');
                end;
            'S06':
                begin
                    for i := 1 to 5 do
                        Put('S06-' + Format(i));
                    Error('txb session fails');
                end;
            'S07':
                begin
                    Commit();
                    Put('S07-A');
                    Put('S07-B');
                    Error('txb session fails');
                end;
            'S08':
                begin
                    Put('S08-A1');
                    Put('S08-A2');
                    Commit();
                    Put('S08-B1');
                    Put('S08-B2');
                    Error('txb session fails');
                end;
            'S09':
                begin
                    Put('S09-A');
                    Put('S09-B');
                    Commit();
                    Error('txb session fails');
                end;
            'S10':
                begin
                    Put('S10-A');
                    Commit();
                    PutTrig('S10-B', 'SAME');
                    Error('txb session fails');
                end;
            'S11':
                begin
                    Put('S11-A');
                    Commit();
                    PutTrig('S11-B', 'SIDE');
                    Error('txb session fails');
                end;
            'S12':
                begin
                    Put('S12-A');
                    Commit();
                    PutTrig('S12-B', 'RAISE');
                end;
            'S13':
                begin
                    Put('S13-A');
                    Commit();
                    SetValue('S13-M');
                    Error('txb session fails');
                end;
            'S14':
                begin
                    Put('S14-A');
                    Commit();
                    Put('S14-B');
                    Error(FailLbl);
                end;
            'S15':
                begin
                    Put('S15-A');
                    Commit();
                    Put('S15-B');
                    Put('S15-D');
                end;
            'S16':
                begin
                    SetValue('S16-M');
                    Commit();
                    Put('S16-B');
                    Error('txb session fails');
                end;
            'S17':
                begin
                    Put('S17-A');
                    Commit();
                    Put('S17-B');
                    Commit();
                    Put('S17-C');
                    Error('txb session fails');
                end;
            else
                Error('unknown scenario %1', Rec."Key");
        end;
    end;

    local procedure Put(RowKey: Code[30])
    var
        Row: Record "TxB Ses Row";
    begin
        Row."Key" := RowKey;
        Row.Value := 'SESSION';
        Row.Insert();
    end;

    local procedure PutTrig(RowKey: Code[30]; Value: Text[30])
    var
        Row: Record "TxB Ses Row";
    begin
        Row."Key" := RowKey;
        Row.Value := Value;
        Row.Insert(true);
    end;

    local procedure SetValue(RowKey: Code[30])
    var
        Row: Record "TxB Ses Row";
    begin
        Row.Get(RowKey);
        Row.Value := 'SESSION';
        Row.Modify();
    end;

    local procedure PutHere(RowKey: Code[30])
    begin
        Put(RowKey);
    end;

    local procedure PutTwoDown(RowKey: Code[30])
    begin
        PutHere(RowKey);
    end;

    local procedure CommitHere()
    begin
        Commit();
    end;

    local procedure CommitTwoDown()
    begin
        CommitHere();
    end;

    local procedure FailHere()
    begin
        Error('txb session helper fails');
    end;

    local procedure FailTwoDown()
    begin
        FailHere();
    end;
}

codeunit 69634 "TxB Session Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure S01_WriteInHelper_RowsAfterSession()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S01', 'S01-A|S01-B', '', '', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S01-A', 'Yes');
        Observer.Expect('S01-B', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure S02_CommitInHelper_RowsAfterSession()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S02', 'S02-A|S02-B', '', '', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S02-A', 'Yes');
        Observer.Expect('S02-B', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure S03_ErrorInHelper_RowsAfterSession()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S03', 'S03-A|S03-B', '', '', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S03-A', 'Yes');
        Observer.Expect('S03-B', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure S04_WriteCommitErrorTwoHelpersDown_RowsAfterSession()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S04', 'S04-A|S04-B', '', '', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S04-A', 'Yes');
        Observer.Expect('S04-B', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure S05_TwoInsertsThenError_RowsAfterSession()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S05', 'S05-1|S05-2', '', '', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S05-1', 'No');
        Observer.Expect('S05-2', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure S06_FiveInsertsThenError_RowsAfterSession()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S06', 'S06-1|S06-2|S06-3|S06-4|S06-5', '', '', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S06-1', 'No');
        Observer.Expect('S06-2', 'No');
        Observer.Expect('S06-3', 'No');
        Observer.Expect('S06-4', 'No');
        Observer.Expect('S06-5', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure S07_CommitBeforeInserts_RowsAfterSession()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S07', 'S07-A|S07-B', '', '', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S07-A', 'No');
        Observer.Expect('S07-B', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure S08_CommitBetweenInserts_RowsAfterSession()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S08', 'S08-A1|S08-A2|S08-B1|S08-B2', '', '', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S08-A1', 'Yes');
        Observer.Expect('S08-A2', 'Yes');
        Observer.Expect('S08-B1', 'No');
        Observer.Expect('S08-B2', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure S09_CommitAfterInserts_RowsAfterSession()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S09', 'S09-A|S09-B', '', '', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S09-A', 'Yes');
        Observer.Expect('S09-B', 'Yes');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure S10_TriggerInsertSameTable_RowsAfterSession()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S10', 'S10-A|S10-B|S10-B-T', '', '', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S10-A', 'Yes');
        Observer.Expect('S10-B', 'No');
        Observer.Expect('S10-B-T', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure S11_TriggerInsertSecondTable_RowsAfterSession()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S11', 'S11-A|S11-B', '', 'S11-B', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S11-A', 'Yes');
        Observer.Expect('S11-B', 'No');
        Observer.Expect('S11-B side', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure S12_ErrorInTrigger_RowsAfterSession()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S12', 'S12-A|S12-B', '', '', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S12-A', 'Yes');
        Observer.Expect('S12-B', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure S13_InsertCommitModifyThenError_RowsAfterSession()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S13', 'S13-A', 'S13-M', '', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S13-A', 'Yes');
        Observer.Expect('S13-M value', 'STARTER');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure S14_LabelError_RowsAfterSession()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S14', 'S14-A|S14-B', '', '', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S14-A', 'Yes');
        Observer.Expect('S14-B', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure S15_DuplicateKeyInsert_RowsAfterSession()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S15', 'S15-A|S15-B', 'S15-D', '', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S15-A', 'Yes');
        Observer.Expect('S15-B', 'No');
        Observer.Expect('S15-D value', 'STARTER');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure S16_ModifyCommitInsertThenError_RowsAfterSession()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S16', 'S16-B', 'S16-M', '', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S16-B', 'No');
        Observer.Expect('S16-M value', 'SESSION');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    [Test]
    procedure S17_TwoCommits_RowsAfterSession()
    var
        Observer: Codeunit "Probe Observer";
    begin
        StartAndObserve('S17', 'S17-A|S17-B|S17-C', '', '', Observer);
#if BC28PLUS
        ExpectStartedAndEnded(Observer);
        Observer.Expect('S17-A', 'Yes');
        Observer.Expect('S17-B', 'Yes');
        Observer.Expect('S17-C', 'No');
#else
        ExpectRefused(Observer);
#endif
        Observer.Verify();
    end;

    // Cleans the scenario's rows, seeds SeedKey (Value STARTER) when given, starts the worker and, when it started, observes
    // whether each row of Keys (separated by |) is there, the value of SeedKey and whether SideKey is in "TxB Ses Side".
    // The test asserts: BC 28 and later the harness lines and the readings, BC 27 the refusal of RQ_D03 (BgSessionRollback.al:302).
    local procedure StartAndObserve(Scenario: Code[30]; Keys: Text; SeedKey: Code[30]; SideKey: Code[30]; var Observer: Codeunit "Probe Observer")
    var
        RowKey: Text;
    begin
        Clean(Scenario, SeedKey);
        if StartAndWait(Scenario, Observer) then begin
            foreach RowKey in Keys.Split('|') do
                Observer.Observe(RowKey, Has(CopyStr(RowKey, 1, 30)));
            if SeedKey <> '' then
                Observer.Observe(SeedKey + ' value', ValueOf(SeedKey));
            if SideKey <> '' then
                Observer.Observe(SideKey + ' side', HasSide(SideKey));
        end;
    end;

    // Removes the scenario's rows of both tables, puts SeedKey back with the value STARTER when given, and commits, so the session
    // starts with no open write transaction in the starter.
    local procedure Clean(Scenario: Code[30]; SeedKey: Code[30])
    var
        Row: Record "TxB Ses Row";
        Side: Record "TxB Ses Side";
    begin
        Row.SetFilter("Key", Scenario + '*');
        Row.DeleteAll();
        Side.SetFilter("Key", Scenario + '*');
        Side.DeleteAll();
        if SeedKey <> '' then begin
            Row.Init();
            Row."Key" := SeedKey;
            Row.Value := 'STARTER';
            Row.Insert();
        end;
        Commit();
    end;

    local procedure Has(RowKey: Code[30]): Text
    var
        Row: Record "TxB Ses Row";
    begin
        exit(Format(Row.Get(RowKey)));
    end;

    local procedure HasSide(RowKey: Code[30]): Text
    var
        Side: Record "TxB Ses Side";
    begin
        exit(Format(Side.Get(RowKey)));
    end;

    local procedure ValueOf(RowKey: Code[30]): Text
    var
        Row: Record "TxB Ses Row";
    begin
        if not Row.Get(RowKey) then
            exit('<no row>');
        exit(Row.Value);
    end;

    // As BgSessionRollback.al StartAndWait: starts "TxB Ses Worker" with the scenario key, waits up to 30 seconds for the session to
    // end and observes start_ok, start|text, start|code, session_id_positive and, when it started, session_ended.
    local procedure StartAndWait(Scenario: Code[30]; var Observer: Codeunit "Probe Observer"): Boolean
    var
        Row: Record "TxB Ses Row";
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
    local procedure TryStart(var SessionId: Integer; var Row: Record "TxB Ses Row")
    begin
        Session.StartSession(SessionId, Codeunit::"TxB Ses Worker", CompanyName(), Row);
    end;

    // RQ_D03 (codeunits/run-onrun/RqIsolationModes.al), as BgSessionRollback.al:292, BC 28+: the session starts and ends within the wait.
    local procedure ExpectStartedAndEnded(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('start_ok', 'Yes');
        Observer.Expect('start|text', '');
        Observer.Expect('start|code', '');
        Observer.Expect('session_id_positive', 'Yes');
        Observer.Expect('session_ended', 'Yes');
    end;

    // RQ_D03's #else branch (codeunits/run-onrun/RqIsolationModes.al), as BgSessionRollback.al:302: BC 27 under 130450 refuses StartSession.
    local procedure ExpectRefused(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Expect('start_ok', 'No');
        Observer.Expect('start|text', 'Sessions can only be started in tests that are run by a TestRunner that has TestIsolation set to Disabled.');
        Observer.Expect('start|code', 'TestStartSessionNotAllowed');
        Observer.Expect('session_id_positive', 'No');
    end;
}
