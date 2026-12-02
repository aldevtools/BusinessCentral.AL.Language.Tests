// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-minimumactiverowversion-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own table 67516, codeunit 67515
// Probe: Database.MinimumActiveRowVersion against LastUsedRowVersion() + 1 with no write, inside an open write transaction and after Commit (issue 580 item 8). The existing PlTDatabase.al checks only that it is not below zero and not above LastUsedRowVersion() + 1.
// Writer TV (2026-10-29, TV_* tests): MinimumActiveRowVersion against its start value, LastUsedRowVersion and the row's SystemRowVersion across Insert, Modify and Commit.
// BC versions: 27+

table 67516 "LT RV Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// Writer UK (2026-10-29): two own tables for the LastUsedRowVersion / MinimumActiveRowVersion shape probes in codeunit 67515 (UK_* tests).
table 90410 "LT UK Row A"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 90411 "LT UK Row B"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 90542 "LT NP3 RV Flow"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Total; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("LT RV Row");
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 67515 "LT RV Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryVerify(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Verify();
    end;

    // ---- Writer UK (NP lane, 2026-10-29): LastUsedRowVersion and MinimumActiveRowVersion after an Insert followed by each kind of read or write,
    // inside the open write transaction and after Commit. Only relations to the previous value are asserted, never absolute values. ----

    local procedure UkStart(var Last0: BigInteger; var Min0: BigInteger)
    var
        A: Record "LT UK Row A";
        B: Record "LT UK Row B";
    begin
        A.DeleteAll();
        B.DeleteAll();
        Commit();
        B.Id := 1;
        B.Insert();
        Commit();
        Last0 := LastUsedRowVersion();
        Min0 := MinimumActiveRowVersion();
    end;

    local procedure Relation(Value: BigInteger; Other: BigInteger): Text
    begin
        if Value = Other then
            exit('same');
        if Value > Other then
            exit('greater');
        exit('less');
    end;

    local procedure UkSnap(var Observer: Codeunit "Probe Observer"; Name: Text; var PrevLast: BigInteger; var PrevMin: BigInteger; Last0: BigInteger; Min0: BigInteger)
    var
        Last: BigInteger;
        Min: BigInteger;
    begin
        Last := LastUsedRowVersion();
        Min := MinimumActiveRowVersion();
        Observer.Observe(Name + ': last vs previous', Relation(Last, PrevLast));
        Observer.Observe(Name + ': min vs start', Relation(Min, Min0));
        Observer.Observe(Name + ': write transaction', Format(IsInWriteTransaction()));
        PrevLast := Last;
        PrevMin := Min;
    end;

    local procedure UK_InsertThenCount_Body(var Observer: Codeunit "Probe Observer")
    var
        A: Record "LT UK Row A";
        Last0: BigInteger;
        Min0: BigInteger;
        PrevLast: BigInteger;
        PrevMin: BigInteger;
    begin
        UkStart(Last0, Min0);
        PrevLast := Last0;
        PrevMin := Min0;
        A.Id := 1;
        A.Insert();
        UkSnap(Observer, 'insert', PrevLast, PrevMin, Last0, Min0);
        Observer.Observe('count', Format(A.Count()));
        UkSnap(Observer, 'count', PrevLast, PrevMin, Last0, Min0);
        Commit();
        UkSnap(Observer, 'commit', PrevLast, PrevMin, Last0, Min0);
        A.DeleteAll();
        Commit();
        Observer.Expect('insert: last vs previous', 'same');
        Observer.Expect('insert: min vs start', 'same');
        Observer.Expect('insert: write transaction', 'Yes');
        Observer.Expect('count', '1');
        Observer.Expect('count: last vs previous', 'greater');
        Observer.Expect('count: min vs start', 'same');
        Observer.Expect('count: write transaction', 'Yes');
        Observer.Expect('commit: last vs previous', 'same');
        Observer.Expect('commit: min vs start', 'same');
        Observer.Expect('commit: write transaction', 'No');
    end;

    [Test]
    procedure UK_InsertThenCount()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            UK_InsertThenCount_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        UK_InsertThenCount_Body(Observer);
        Observer.Verify();
    end;

    local procedure UK_InsertThenGetAndModify_Body(var Observer: Codeunit "Probe Observer")
    var
        A: Record "LT UK Row A";
        Last0: BigInteger;
        Min0: BigInteger;
        PrevLast: BigInteger;
        PrevMin: BigInteger;
    begin
        UkStart(Last0, Min0);
        PrevLast := Last0;
        PrevMin := Min0;
        A.Id := 1;
        A.Insert();
        UkSnap(Observer, 'insert', PrevLast, PrevMin, Last0, Min0);
        A.Get(1);
        UkSnap(Observer, 'get', PrevLast, PrevMin, Last0, Min0);
        A.Amount := 1;
        A.Modify();
        UkSnap(Observer, 'modify', PrevLast, PrevMin, Last0, Min0);
        A.Get(1);
        UkSnap(Observer, 'get after modify', PrevLast, PrevMin, Last0, Min0);
        Commit();
        UkSnap(Observer, 'commit', PrevLast, PrevMin, Last0, Min0);
        A.DeleteAll();
        Commit();
        Observer.Expect('insert: last vs previous', 'same');
        Observer.Expect('insert: min vs start', 'same');
        Observer.Expect('insert: write transaction', 'Yes');
        Observer.Expect('get: last vs previous', 'greater');
        Observer.Expect('get: min vs start', 'same');
        Observer.Expect('get: write transaction', 'Yes');
        Observer.Expect('modify: last vs previous', 'greater');
        Observer.Expect('modify: min vs start', 'same');
        Observer.Expect('modify: write transaction', 'Yes');
        Observer.Expect('get after modify: last vs previous', 'same');
        Observer.Expect('get after modify: min vs start', 'same');
        Observer.Expect('get after modify: write transaction', 'Yes');
        Observer.Expect('commit: last vs previous', 'same');
        Observer.Expect('commit: min vs start', 'same');
        Observer.Expect('commit: write transaction', 'No');
    end;

    [Test]
    procedure UK_InsertThenGetAndModify()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            UK_InsertThenGetAndModify_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        UK_InsertThenGetAndModify_Body(Observer);
        Observer.Verify();
    end;

    local procedure UK_InsertThenReadOtherTable_Body(var Observer: Codeunit "Probe Observer")
    var
        A: Record "LT UK Row A";
        B: Record "LT UK Row B";
        Last0: BigInteger;
        Min0: BigInteger;
        PrevLast: BigInteger;
        PrevMin: BigInteger;
    begin
        UkStart(Last0, Min0);
        PrevLast := Last0;
        PrevMin := Min0;
        A.Id := 1;
        A.Insert();
        UkSnap(Observer, 'insert', PrevLast, PrevMin, Last0, Min0);
        B.FindFirst();
        UkSnap(Observer, 'findfirst other', PrevLast, PrevMin, Last0, Min0);
        B.Get(1);
        UkSnap(Observer, 'get other', PrevLast, PrevMin, Last0, Min0);
        Commit();
        UkSnap(Observer, 'commit', PrevLast, PrevMin, Last0, Min0);
        A.DeleteAll();
        Commit();
        Observer.Expect('insert: last vs previous', 'same');
        Observer.Expect('insert: min vs start', 'same');
        Observer.Expect('insert: write transaction', 'Yes');
        Observer.Expect('findfirst other: last vs previous', 'same');
        Observer.Expect('findfirst other: min vs start', 'same');
        Observer.Expect('findfirst other: write transaction', 'Yes');
        Observer.Expect('get other: last vs previous', 'same');
        Observer.Expect('get other: min vs start', 'same');
        Observer.Expect('get other: write transaction', 'Yes');
        Observer.Expect('commit: last vs previous', 'greater');
        Observer.Expect('commit: min vs start', 'same');
        Observer.Expect('commit: write transaction', 'No');
    end;

    [Test]
    procedure UK_InsertThenReadOtherTable()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            UK_InsertThenReadOtherTable_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        UK_InsertThenReadOtherTable_Body(Observer);
        Observer.Verify();
    end;

    local procedure UK_InsertThenModifyOtherTable_Body(var Observer: Codeunit "Probe Observer")
    var
        A: Record "LT UK Row A";
        B: Record "LT UK Row B";
        Last0: BigInteger;
        Min0: BigInteger;
        PrevLast: BigInteger;
        PrevMin: BigInteger;
    begin
        UkStart(Last0, Min0);
        PrevLast := Last0;
        PrevMin := Min0;
        A.Id := 1;
        A.Insert();
        UkSnap(Observer, 'insert', PrevLast, PrevMin, Last0, Min0);
        B.Get(1);
        B.Amount := 7;
        B.Modify();
        UkSnap(Observer, 'modify other', PrevLast, PrevMin, Last0, Min0);
        A.FindFirst();
        UkSnap(Observer, 'findfirst', PrevLast, PrevMin, Last0, Min0);
        Commit();
        UkSnap(Observer, 'commit', PrevLast, PrevMin, Last0, Min0);
        A.DeleteAll();
        Commit();
        Observer.Expect('insert: last vs previous', 'same');
        Observer.Expect('insert: min vs start', 'same');
        Observer.Expect('insert: write transaction', 'Yes');
        Observer.Expect('modify other: last vs previous', 'greater');
        Observer.Expect('modify other: min vs start', 'same');
        Observer.Expect('modify other: write transaction', 'Yes');
        Observer.Expect('findfirst: last vs previous', 'greater');
        Observer.Expect('findfirst: min vs start', 'same');
        Observer.Expect('findfirst: write transaction', 'Yes');
        Observer.Expect('commit: last vs previous', 'same');
        Observer.Expect('commit: min vs start', 'same');
        Observer.Expect('commit: write transaction', 'No');
    end;

    [Test]
    procedure UK_InsertThenModifyOtherTable()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            UK_InsertThenModifyOtherTable_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        UK_InsertThenModifyOtherTable_Body(Observer);
        Observer.Verify();
    end;

    local procedure UK_InsertTwoTablesThenGetOne_Body(var Observer: Codeunit "Probe Observer")
    var
        A: Record "LT UK Row A";
        B: Record "LT UK Row B";
        Last0: BigInteger;
        Min0: BigInteger;
        PrevLast: BigInteger;
        PrevMin: BigInteger;
    begin
        UkStart(Last0, Min0);
        PrevLast := Last0;
        PrevMin := Min0;
        A.Id := 1;
        A.Insert();
        B.Id := 2;
        B.Insert();
        UkSnap(Observer, 'insert both', PrevLast, PrevMin, Last0, Min0);
        A.Get(1);
        UkSnap(Observer, 'get a', PrevLast, PrevMin, Last0, Min0);
        B.Get(2);
        UkSnap(Observer, 'get b', PrevLast, PrevMin, Last0, Min0);
        Commit();
        UkSnap(Observer, 'commit', PrevLast, PrevMin, Last0, Min0);
        A.DeleteAll();
        B.Get(2);
        B.Delete();
        Commit();
        Observer.Expect('insert both: last vs previous', 'same');
        Observer.Expect('insert both: min vs start', 'same');
        Observer.Expect('insert both: write transaction', 'Yes');
        Observer.Expect('get a: last vs previous', 'greater');
        Observer.Expect('get a: min vs start', 'same');
        Observer.Expect('get a: write transaction', 'Yes');
        Observer.Expect('get b: last vs previous', 'greater');
        Observer.Expect('get b: min vs start', 'same');
        Observer.Expect('get b: write transaction', 'Yes');
        Observer.Expect('commit: last vs previous', 'same');
        Observer.Expect('commit: min vs start', 'same');
        Observer.Expect('commit: write transaction', 'No');
    end;

    [Test]
    procedure UK_InsertTwoTablesThenGetOne()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            UK_InsertTwoTablesThenGetOne_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        UK_InsertTwoTablesThenGetOne_Body(Observer);
        Observer.Verify();
    end;

    local procedure UK_InsertReadInsertRead_Body(var Observer: Codeunit "Probe Observer")
    var
        A: Record "LT UK Row A";
        Last0: BigInteger;
        Min0: BigInteger;
        PrevLast: BigInteger;
        PrevMin: BigInteger;
    begin
        UkStart(Last0, Min0);
        PrevLast := Last0;
        PrevMin := Min0;
        A.Id := 1;
        A.Insert();
        UkSnap(Observer, 'insert', PrevLast, PrevMin, Last0, Min0);
        A.FindFirst();
        UkSnap(Observer, 'read', PrevLast, PrevMin, Last0, Min0);
        A.FindFirst();
        UkSnap(Observer, 'read again', PrevLast, PrevMin, Last0, Min0);
        A.Id := 2;
        A.Insert();
        UkSnap(Observer, 'insert 2', PrevLast, PrevMin, Last0, Min0);
        A.FindLast();
        UkSnap(Observer, 'read 2', PrevLast, PrevMin, Last0, Min0);
        A.DeleteAll();
        Commit();
        Observer.Expect('insert: last vs previous', 'same');
        Observer.Expect('insert: min vs start', 'same');
        Observer.Expect('insert: write transaction', 'Yes');
        Observer.Expect('read: last vs previous', 'greater');
        Observer.Expect('read: min vs start', 'same');
        Observer.Expect('read: write transaction', 'Yes');
        Observer.Expect('read again: last vs previous', 'same');
        Observer.Expect('read again: min vs start', 'same');
        Observer.Expect('read again: write transaction', 'Yes');
        Observer.Expect('insert 2: last vs previous', 'same');
        Observer.Expect('insert 2: min vs start', 'same');
        Observer.Expect('insert 2: write transaction', 'Yes');
        Observer.Expect('read 2: last vs previous', 'greater');
        Observer.Expect('read 2: min vs start', 'same');
        Observer.Expect('read 2: write transaction', 'Yes');
    end;

    [Test]
    procedure UK_InsertReadInsertRead()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            UK_InsertReadInsertRead_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        UK_InsertReadInsertRead_Body(Observer);
        Observer.Verify();
    end;

    local procedure UK_InsertThenReadOtherThenSame_Body(var Observer: Codeunit "Probe Observer")
    var
        A: Record "LT UK Row A";
        B: Record "LT UK Row B";
        Last0: BigInteger;
        Min0: BigInteger;
        PrevLast: BigInteger;
        PrevMin: BigInteger;
    begin
        UkStart(Last0, Min0);
        PrevLast := Last0;
        PrevMin := Min0;
        A.Id := 1;
        A.Insert();
        UkSnap(Observer, 'insert', PrevLast, PrevMin, Last0, Min0);
        B.Get(1);
        UkSnap(Observer, 'get other', PrevLast, PrevMin, Last0, Min0);
        Observer.Observe('count', Format(B.Count()));
        UkSnap(Observer, 'count other', PrevLast, PrevMin, Last0, Min0);
        A.Get(1);
        UkSnap(Observer, 'get same', PrevLast, PrevMin, Last0, Min0);
        Commit();
        UkSnap(Observer, 'commit', PrevLast, PrevMin, Last0, Min0);
        A.DeleteAll();
        Commit();
        Observer.Expect('insert: last vs previous', 'same');
        Observer.Expect('insert: min vs start', 'same');
        Observer.Expect('insert: write transaction', 'Yes');
        Observer.Expect('get other: last vs previous', 'same');
        Observer.Expect('get other: min vs start', 'same');
        Observer.Expect('get other: write transaction', 'Yes');
        Observer.Expect('count', '1');
        Observer.Expect('count other: last vs previous', 'same');
        Observer.Expect('count other: min vs start', 'same');
        Observer.Expect('count other: write transaction', 'Yes');
        Observer.Expect('get same: last vs previous', 'greater');
        Observer.Expect('get same: min vs start', 'same');
        Observer.Expect('get same: write transaction', 'Yes');
        Observer.Expect('commit: last vs previous', 'same');
        Observer.Expect('commit: min vs start', 'same');
        Observer.Expect('commit: write transaction', 'No');
    end;

    [Test]
    procedure UK_InsertThenReadOtherThenSame()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            UK_InsertThenReadOtherThenSame_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        UK_InsertThenReadOtherThenSame_Body(Observer);
        Observer.Verify();
    end;

    local procedure Relations(var Observer: Codeunit "Probe Observer"; Name: Text; LastBefore: BigInteger; MinBefore: BigInteger; WithMinUnchanged: Boolean)
    var
        Min: BigInteger;
        Last: BigInteger;
    begin
        Min := MinimumActiveRowVersion();
        Last := LastUsedRowVersion();
        Observer.Observe(Name + '_last_grew', Format(Last > LastBefore));
        if WithMinUnchanged then
            Observer.Observe(Name + '_min_unchanged', Format(Min = MinBefore));
        Observer.Observe(Name + '_min_not_above_last_plus_one', Format(Min <= Last + 1));
        Observer.Observe(Name + '_in_write_transaction', Format(IsInWriteTransaction()));
    end;

    local procedure InsertRow(Id: Integer): Guid
    var
        Row: Record "LT RV Row";
    begin
        Row.Id := Id;
        Row.Insert();
        exit(Row.SystemId);
    end;

    local procedure NP3_RowVersions_InsertThenFind_OpenTransaction_Body(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "LT RV Row";
        LastBefore: BigInteger;
        MinBefore: BigInteger;
    begin
        Row.DeleteAll();
        Commit();
        LastBefore := LastUsedRowVersion();
        MinBefore := MinimumActiveRowVersion();
        InsertRow(1);
        Row.Id := 1;
        Row.Find('=');
        Relations(Observer, 'after_find_equal', LastBefore, MinBefore, true);
        Clear(Row);
        Row.Find('-');
        Relations(Observer, 'after_find_first', LastBefore, MinBefore, true);
        Clear(Row);
        Row.Find('+');
        Relations(Observer, 'after_find_last', LastBefore, MinBefore, true);
        Observer.Expect('after_find_equal_last_grew', 'Yes');
        Observer.Expect('after_find_equal_min_unchanged', 'Yes');
        Observer.Expect('after_find_equal_min_not_above_last_plus_one', 'Yes');
        Observer.Expect('after_find_equal_in_write_transaction', 'Yes');
        Observer.Expect('after_find_first_last_grew', 'Yes');
        Observer.Expect('after_find_first_min_unchanged', 'Yes');
        Observer.Expect('after_find_first_min_not_above_last_plus_one', 'Yes');
        Observer.Expect('after_find_first_in_write_transaction', 'Yes');
        Observer.Expect('after_find_last_last_grew', 'Yes');
        Observer.Expect('after_find_last_min_unchanged', 'Yes');
        Observer.Expect('after_find_last_min_not_above_last_plus_one', 'Yes');
        Observer.Expect('after_find_last_in_write_transaction', 'Yes');
    end;

    [Test]
    procedure NP3_RowVersions_InsertThenFind_OpenTransaction()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            NP3_RowVersions_InsertThenFind_OpenTransaction_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        NP3_RowVersions_InsertThenFind_OpenTransaction_Body(Observer);
        Observer.Verify();
    end;

    local procedure NP3_RowVersions_InsertThenNext_OpenTransaction_Body(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "LT RV Row";
        LastBefore: BigInteger;
        MinBefore: BigInteger;
    begin
        Row.DeleteAll();
        Commit();
        LastBefore := LastUsedRowVersion();
        MinBefore := MinimumActiveRowVersion();
        InsertRow(1);
        InsertRow(2);
        Row.Id := 1;
        Row.Find('=');
        Row.Next();
        Relations(Observer, 'after_next', LastBefore, MinBefore, true);
        Observer.Observe('next_id', Format(Row.Id));
        Observer.Expect('after_next_last_grew', 'Yes');
        Observer.Expect('after_next_min_unchanged', 'Yes');
        Observer.Expect('after_next_min_not_above_last_plus_one', 'Yes');
        Observer.Expect('after_next_in_write_transaction', 'Yes');
        Observer.Expect('next_id', '2');
    end;

    [Test]
    procedure NP3_RowVersions_InsertThenNext_OpenTransaction()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            NP3_RowVersions_InsertThenNext_OpenTransaction_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        NP3_RowVersions_InsertThenNext_OpenTransaction_Body(Observer);
        Observer.Verify();
    end;

    // ---- Writer NP4 (NP lane, 2026-10-30): as the UK tests (relations to the previous value), with reads that move through rows with Next, reads of ANOTHER table
    // with more rows and the Find forms '>' and '<', all with a buffered Insert in an open write transaction. ----

    local procedure Np4Start(var Last0: BigInteger; var Min0: BigInteger)
    var
        A: Record "LT UK Row A";
        B: Record "LT UK Row B";
        i: Integer;
    begin
        A.DeleteAll();
        B.DeleteAll();
        Commit();
        for i := 1 to 3 do begin
            B.Id := i;
            B.Insert();
        end;
        Commit();
        Last0 := LastUsedRowVersion();
        Min0 := MinimumActiveRowVersion();
    end;

    local procedure NP4_RowVersions_InsertA_FindSetNextOfB_Body(var Observer: Codeunit "Probe Observer")
    var
        A: Record "LT UK Row A";
        B: Record "LT UK Row B";
        Last0: BigInteger;
        Min0: BigInteger;
        PrevLast: BigInteger;
        PrevMin: BigInteger;
    begin
        Np4Start(Last0, Min0);
        PrevLast := Last0;
        PrevMin := Min0;
        A.Id := 1;
        A.Insert();
        UkSnap(Observer, 'insert a', PrevLast, PrevMin, Last0, Min0);
        B.FindSet();
        UkSnap(Observer, 'findset b', PrevLast, PrevMin, Last0, Min0);
        B.Next();
        UkSnap(Observer, 'next b', PrevLast, PrevMin, Last0, Min0);
        B.Next();
        UkSnap(Observer, 'next b again', PrevLast, PrevMin, Last0, Min0);
        Observer.Observe('b id', Format(B.Id));
        Commit();
        UkSnap(Observer, 'commit', PrevLast, PrevMin, Last0, Min0);
        A.DeleteAll();
        Commit();
        Observer.Expect('insert a: last vs previous', 'same');
        Observer.Expect('insert a: min vs start', 'same');
        Observer.Expect('insert a: write transaction', 'Yes');
        Observer.Expect('findset b: last vs previous', 'same');
        Observer.Expect('findset b: min vs start', 'same');
        Observer.Expect('findset b: write transaction', 'Yes');
        Observer.Expect('next b: last vs previous', 'same');
        Observer.Expect('next b: min vs start', 'same');
        Observer.Expect('next b: write transaction', 'Yes');
        Observer.Expect('next b again: last vs previous', 'same');
        Observer.Expect('next b again: min vs start', 'same');
        Observer.Expect('next b again: write transaction', 'Yes');
        Observer.Expect('b id', '3');
        Observer.Expect('commit: last vs previous', 'greater');
        Observer.Expect('commit: min vs start', 'same');
        Observer.Expect('commit: write transaction', 'No');
    end;

    [Test]
    procedure NP4_RowVersions_InsertA_FindSetNextOfB()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            NP4_RowVersions_InsertA_FindSetNextOfB_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        NP4_RowVersions_InsertA_FindSetNextOfB_Body(Observer);
        Observer.Verify();
    end;

    local procedure NP4_RowVersions_InsertA_FindFormsOfB_Body(var Observer: Codeunit "Probe Observer")
    var
        A: Record "LT UK Row A";
        B: Record "LT UK Row B";
        Last0: BigInteger;
        Min0: BigInteger;
        PrevLast: BigInteger;
        PrevMin: BigInteger;
    begin
        Np4Start(Last0, Min0);
        PrevLast := Last0;
        PrevMin := Min0;
        A.Id := 1;
        A.Insert();
        UkSnap(Observer, 'insert a', PrevLast, PrevMin, Last0, Min0);
        B.Id := 2;
        B.Find('=');
        UkSnap(Observer, 'find equal b', PrevLast, PrevMin, Last0, Min0);
        B.Find('>');
        UkSnap(Observer, 'find greater b', PrevLast, PrevMin, Last0, Min0);
        B.Find('<');
        UkSnap(Observer, 'find less b', PrevLast, PrevMin, Last0, Min0);
        B.Find('-');
        UkSnap(Observer, 'find first b', PrevLast, PrevMin, Last0, Min0);
        B.Find('+');
        UkSnap(Observer, 'find last b', PrevLast, PrevMin, Last0, Min0);
        Observer.Observe('b id', Format(B.Id));
        B.FindLast();
        UkSnap(Observer, 'findlast b', PrevLast, PrevMin, Last0, Min0);
        Commit();
        A.DeleteAll();
        Commit();
        Observer.Expect('insert a: last vs previous', 'same');
        Observer.Expect('insert a: min vs start', 'same');
        Observer.Expect('insert a: write transaction', 'Yes');
        Observer.Expect('find equal b: last vs previous', 'same');
        Observer.Expect('find equal b: min vs start', 'same');
        Observer.Expect('find equal b: write transaction', 'Yes');
        Observer.Expect('find greater b: last vs previous', 'same');
        Observer.Expect('find greater b: min vs start', 'same');
        Observer.Expect('find greater b: write transaction', 'Yes');
        Observer.Expect('find less b: last vs previous', 'same');
        Observer.Expect('find less b: min vs start', 'same');
        Observer.Expect('find less b: write transaction', 'Yes');
        Observer.Expect('find first b: last vs previous', 'same');
        Observer.Expect('find first b: min vs start', 'same');
        Observer.Expect('find first b: write transaction', 'Yes');
        Observer.Expect('find last b: last vs previous', 'same');
        Observer.Expect('find last b: min vs start', 'same');
        Observer.Expect('find last b: write transaction', 'Yes');
        Observer.Expect('b id', '3');
        Observer.Expect('findlast b: last vs previous', 'same');
        Observer.Expect('findlast b: min vs start', 'same');
        Observer.Expect('findlast b: write transaction', 'Yes');
    end;

    [Test]
    procedure NP4_RowVersions_InsertA_FindFormsOfB()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            NP4_RowVersions_InsertA_FindFormsOfB_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        NP4_RowVersions_InsertA_FindFormsOfB_Body(Observer);
        Observer.Verify();
    end;

    local procedure NP4_RowVersions_InsertA_FindSetNextAndFindGreaterOfA_Body(var Observer: Codeunit "Probe Observer")
    var
        A: Record "LT UK Row A";
        Last0: BigInteger;
        Min0: BigInteger;
        PrevLast: BigInteger;
        PrevMin: BigInteger;
    begin
        Np4Start(Last0, Min0);
        PrevLast := Last0;
        PrevMin := Min0;
        A.Id := 1;
        A.Insert();
        A.Id := 2;
        A.Insert();
        A.Id := 3;
        A.Insert();
        UkSnap(Observer, 'insert a', PrevLast, PrevMin, Last0, Min0);
        A.Id := 1;
        A.Find('>');
        UkSnap(Observer, 'find greater a', PrevLast, PrevMin, Last0, Min0);
        A.Find('<');
        UkSnap(Observer, 'find less a', PrevLast, PrevMin, Last0, Min0);
        Observer.Observe('a id', Format(A.Id));
        A.FindSet();
        UkSnap(Observer, 'findset a', PrevLast, PrevMin, Last0, Min0);
        A.Next();
        UkSnap(Observer, 'next a', PrevLast, PrevMin, Last0, Min0);
        A.Next();
        UkSnap(Observer, 'next a again', PrevLast, PrevMin, Last0, Min0);
        Observer.Observe('a id after nexts', Format(A.Id));
        Commit();
        A.DeleteAll();
        Commit();
        Observer.Expect('insert a: last vs previous', 'same');
        Observer.Expect('insert a: min vs start', 'same');
        Observer.Expect('insert a: write transaction', 'Yes');
        Observer.Expect('find greater a: last vs previous', 'greater');
        Observer.Expect('find greater a: min vs start', 'same');
        Observer.Expect('find greater a: write transaction', 'Yes');
        Observer.Expect('find less a: last vs previous', 'same');
        Observer.Expect('find less a: min vs start', 'same');
        Observer.Expect('find less a: write transaction', 'Yes');
        Observer.Expect('a id', '1');
        Observer.Expect('findset a: last vs previous', 'same');
        Observer.Expect('findset a: min vs start', 'same');
        Observer.Expect('findset a: write transaction', 'Yes');
        Observer.Expect('next a: last vs previous', 'same');
        Observer.Expect('next a: min vs start', 'same');
        Observer.Expect('next a: write transaction', 'Yes');
        Observer.Expect('next a again: last vs previous', 'same');
        Observer.Expect('next a again: min vs start', 'same');
        Observer.Expect('next a again: write transaction', 'Yes');
        Observer.Expect('a id after nexts', '3');
    end;

    [Test]
    procedure NP4_RowVersions_InsertA_FindSetNextAndFindGreaterOfA()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            NP4_RowVersions_InsertA_FindSetNextAndFindGreaterOfA_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        NP4_RowVersions_InsertA_FindSetNextAndFindGreaterOfA_Body(Observer);
        Observer.Verify();
    end;
}
