// Probe: transaction boundaries for AL Runner issue 10987 (isolated event subscriber that commits and then raises)
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-isolated
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-commit-method
// Scope: in-scope
// Fixtures used: self-contained tables 69622, 69623, 69624; codeunits 69627 (publisher), 69629, 69630, 69631 (subscribers),
//   69628 (SingleInstance order log, used only by "TxB Event Tests"), 69632 (tests); Probe Observer (69160)
//
// The measured base is codeunits/TransactionEndShapes.al:112 (CommitThenError_RowsAfterTheEvent, BC 27.5, 28.5, 29.0): the row the
// subscriber wrote before its Commit stays, the row after it is rolled back, and the error does not reach the caller. That cell is
// not repeated here. "base" below is the same shape on this file's tables: insert row 1, Commit, insert row 20, Error. Every cell
// reads the rows it touched, the count, the last error and whether the raise returned. The caller holds no pending write at the raise
// (Initialize commits), as in the base.
//   H1 where the Commit runs: in a helper, two and three helper levels down.
//   H2 what is around the Commit (same post-commit insert of row 20 and Error): an empty Commit; a committed Modify and a committed
//      Delete of a row the caller seeded and committed; 2 and 5 pre-commit inserts; an insert whose OnInsert writes a second table,
//      before and after the Commit.
//   H3 several subscribers on one raise. Inside one app the subscriber codeunits run in ascending codeunit id
//      (events/general/LTBWSubscriberOrderTests.Codeunit.al:61-69); a SingleInstance log records the order and what each reader saw.
//      H3a base (69629) then a writer (69630) that succeeds; H3b base then a reader (69630); H3c base, writer, reader (69631);
//      H3d a writer (69629) that succeeds BEFORE base (69630).
//   H4 an isolated event raised inside the base subscriber between its Commit and row 20: the inner subscriber succeeds; errors
//      without a Commit; commits and then errors; and the inner error without a Commit under an outer subscriber that ends cleanly.
//   H5 a table that holds rows the caller wrote and committed before the raise (rows 101 and 102): base on that table; the
//      subscriber modifies row 101 before its Commit; and after its Commit. This stands for the runner's "demo table" (a Base App
//      table whose demo rows the runtime does not hold): in BC a table holding committed rows before the event is the same to the
//      transaction whether demo data or the caller put them there. No cell writes a real demo table: corpus probes never write
//      Microsoft tables (the database is shared by every test).
//   H6 error and publisher routes: the Error from a helper; from the OnInsert trigger of the post-commit insert; the raise inside
//      the publisher's OnRun called as "if Publisher.Run() then"; the same with an Error in OnRun after the raise; a direct call of
//      a publisher procedure that raises and then errors, under asserterror.
// H1, H2, H3a-H3c, H4, H5 and H6 assert what BC 27.5, 28.5 and 29.0 gave, the same on all three (the run is cited in the pull request).
// Readings: the subscriber's writes up to its last Commit stay and the writes after it are rolled back, wherever the Commit runs (H1),
// whatever the committed write is (insert, Modify, Delete, 1/2/5 rows, a trigger's second-table write) and when the Commit is empty
// (nothing stays, H2a). A later subscriber sees the committed row and not the rolled-back one, and a later subscriber's write stays
// (H3a-H3c, order base first, as the codeunit ids predict). Nested (H4): an inner subscriber that succeeds or commits keeps its
// committed row after the outer error; an inner error rolls back only the inner writes, and with an outer that ends cleanly
// GetLastErrorText is the inner error. H5: the caller's committed rows are untouched unless the subscriber modified them before its
// Commit. H6: an error from a helper or an OnInsert trigger gives the same rows; inside "if Publisher.Run() then" the Run returns
// true, with an Error in OnRun after the raise it returns false; under asserterror after a direct call the subscriber's committed
// row stays. The error never reaches the caller; the last error is the failing code's text.
// H3d asserts a prediction, not yet run: order writer;base from the codeunit ids, and the rows of H3a.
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

// local object: the subscriber under test. The scenario decides what it does. H3D: the earlier writer (inserts row 10, succeeds).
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
        if Scenario = 'H3D' then begin
            Log.Add('writer');
            Ins(10);
            exit;
        end;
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
// H3D: runs base after "TxB Subscriber" wrote row 10 (subscriber codeunits of one app run in ascending id).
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
            'H3D':
                begin
                    Log.Add('base');
                    Row."Entry No." := 1;
                    Row.Source := 'base';
                    Row.Insert();
                    Commit();
                    Row."Entry No." := 20;
                    Row.Insert();
                    Error('txb subscriber fails');
                end;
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

    [Test]
    procedure IsolatedEvent_Commit_InHelperThenError_CommittedRowStays()
    // CLAIM: (H1b) The subscriber inserts row 1, commits in a helper, inserts row 20 and raises: row 1 stays, row 20 is rolled back, the error does not reach the caller and is the last error.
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
    procedure IsolatedEvent_Commit_TwoHelpersDownThenError_CommittedRowStays()
    // CLAIM: (H1c) As H1b with the Commit two helper levels down: row 1 stays, row 20 is rolled back.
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
    procedure IsolatedEvent_Commit_ThreeHelpersDownThenError_CommittedRowStays()
    // CLAIM: (H1d) As H1b with the Commit three helper levels down: row 1 stays, row 20 is rolled back.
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
    procedure IsolatedEvent_Commit_EmptyThenInsertAndError_NoRowStays()
    // CLAIM: (H2a) A Commit with no write before it, then insert row 20 and raise: no row stays.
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
    procedure IsolatedEvent_Commit_AfterModifyThenError_ModifyStays()
    // CLAIM: (H2b) The subscriber modifies a caller-committed row, commits, inserts row 20 and raises: the modification stays, row 20 is rolled back.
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
    procedure IsolatedEvent_Commit_AfterDeleteThenError_DeleteStays()
    // CLAIM: (H2c) The subscriber deletes a caller-committed row, commits, inserts row 20 and raises: the row stays deleted, row 20 is rolled back.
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
    procedure IsolatedEvent_Commit_AfterTwoInsertsThenError_BothRowsStay()
    // CLAIM: (H2d) Two inserts, Commit, insert row 20, raise: both committed rows stay, row 20 is rolled back.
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
    procedure IsolatedEvent_Commit_AfterFiveInsertsThenError_FiveRowsStay()
    // CLAIM: (H2e) Five inserts, Commit, insert row 20, raise: the five committed rows stay, row 20 is rolled back.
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
    procedure IsolatedEvent_Commit_AfterTriggerSecondTableWriteThenError_BothTablesStay()
    // CLAIM: (H2f) An insert whose OnInsert writes a second table, Commit, insert row 20, raise: the row and the trigger's second-table row stay.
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
    procedure IsolatedEvent_Commit_BeforeTriggerSecondTableWriteThenError_TriggerWritesRolledBack()
    // CLAIM: (H2g) Insert row 1, Commit, an insert whose OnInsert writes a second table, raise: row 1 stays, the insert and the trigger's row are rolled back.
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
    procedure IsolatedEvent_Commit_WriterAfterFailingSubscriber_BothCommittedRowsStay()
    // CLAIM: (H3a) Two subscribers, the failing one (base) first, then a writer that succeeds: base's committed row and the writer's row stay.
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
    procedure IsolatedEvent_Commit_ReaderAfterFailingSubscriber_SeesOnlyCommittedRow()
    // CLAIM: (H3b) Two subscribers, base first, then a reader: the reader sees base's committed row 1 and not row 20.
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
    procedure IsolatedEvent_Commit_FailingThenWriterThenReader_ReaderSeesBothCommittedRows()
    // CLAIM: (H3c) Three subscribers in the order base, writer, reader: the reader sees row 1 and row 10, not row 20; both rows stay.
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
    procedure IsolatedEvent_Commit_WriterBeforeFailingSubscriber_BothCommittedRowsStay()
    // CLAIM: (H3d) Two subscribers, a writer that succeeds first (the lower codeunit id), then base: the writer's row and base's committed row stay, row 20 is rolled back.
    var
        Publisher: Codeunit "TxB Publisher";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Publisher.RaiseTwo('H3D');
        ObserveSubscribers(Observer);
        // Predicted, not yet run: the order from LTBWSubscriberOrderTests.Codeunit.al:61-69 (ascending codeunit id inside one app;
        // H3a-H3c show it for this isolated event too), the rows from H3a (a succeeding subscriber's row stays, the failing one keeps
        // what it committed).
        Observer.Expect('returned', 'yes');
        Observer.Expect('last error', 'txb subscriber fails');
        Observer.Expect('order', 'writer;base');
        Observer.Expect('row 1', 'Yes');
        Observer.Expect('row 10', 'Yes');
        Observer.Expect('row 20', 'No');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedEvent_Commit_NestedInnerSucceedsOuterFails_InnerRowStays()
    // CLAIM: (H4a) The outer subscriber commits, raises an inner isolated event whose subscriber inserts row 3 and succeeds, then fails: rows 1 and 3 stay, row 20 is rolled back.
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
    procedure IsolatedEvent_Commit_NestedInnerFailsOuterFails_InnerRowRolledBack()
    // CLAIM: (H4b) As H4a with an inner subscriber that inserts row 3 and fails without a Commit: row 1 stays, rows 3 and 20 are rolled back.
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
    procedure IsolatedEvent_Commit_NestedInnerCommitsThenFails_InnerCommittedRowStays()
    // CLAIM: (H4c) As H4a with an inner subscriber that inserts row 3, commits, inserts row 4 and fails: rows 1 and 3 stay, rows 4 and 20 are rolled back.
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
    procedure IsolatedEvent_Commit_NestedInnerFailsOuterSucceeds_LastErrorIsInner()
    // CLAIM: (H4d) As H4b with an outer subscriber that ends cleanly: rows 1 and 20 stay, row 3 is rolled back, the last error is the inner one.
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
    procedure IsolatedEvent_Commit_TableWithCallerCommittedRows_CallerRowsUntouched()
    // CLAIM: (H5a) The caller commits rows 101 and 102, the subscriber does base on the same table: rows 101, 102 and 1 stay, row 20 is rolled back.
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
    procedure IsolatedEvent_Commit_ModifyCallerRowBeforeCommit_ModifyStays()
    // CLAIM: (H5b) The subscriber modifies the caller's row 101, commits, inserts row 20 and raises: the modification stays, row 20 is rolled back.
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
    procedure IsolatedEvent_Commit_ModifyCallerRowAfterCommit_ModifyRolledBack()
    // CLAIM: (H5c) The subscriber inserts row 1, commits, modifies the caller's row 101 and raises: row 1 stays, row 101 keeps the caller's value.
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
    procedure IsolatedEvent_Commit_ErrorFromHelper_CommittedRowStays()
    // CLAIM: (H6a) Base with the Error raised in a helper: row 1 stays, row 20 is rolled back.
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
    procedure IsolatedEvent_Commit_ErrorFromOnInsertTrigger_CommittedRowStays()
    // CLAIM: (H6b) Insert row 1, Commit, an insert whose OnInsert raises: row 1 stays, the insert and its trigger write are rolled back, the trigger's error is the last error.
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
    procedure IsolatedEvent_Commit_RaiseInsideCodeunitRun_RunReturnsTrue()
    // CLAIM: (H6c) The publisher's OnRun raises the event (base), called as "if Publisher.Run() then": Run returns true, row 1 stays, row 20 is rolled back.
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
    procedure IsolatedEvent_Commit_RaiseInsideCodeunitRunThenRunFails_RunReturnsFalse()
    // CLAIM: (H6d) As H6c with an Error in OnRun after the raise: Run returns false, the last error is OnRun's, row 1 stays.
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
    procedure IsolatedEvent_Commit_DirectCallThenOuterErrorUnderAsserterror_CommittedRowStays()
    // CLAIM: (H6e) A direct call that raises the event (base) and then errors, under asserterror: the outer error is a Dialog error, row 1 stays.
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
