// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-minimumactiverowversion-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own table 67516, codeunit 67515
// Probe: Database.MinimumActiveRowVersion against LastUsedRowVersion() + 1 with no write, inside an open write transaction and after Commit (issue 580 item 8). The existing PlTDatabase.al checks only that it is not below zero and not above LastUsedRowVersion() + 1.
// Writer TV (2026-10-29, TV_* tests): MinimumActiveRowVersion against its start value, LastUsedRowVersion and the row's SystemRowVersion across Insert, Modify and Commit.
// BC versions: 27+

codeunit 56384 "LT RV MinimumActiveRowVersion"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryVerify(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Verify();
    end;

    local procedure Snapshot(var Observer: Codeunit "Probe Observer"; Name: Text)
    var
        Min: BigInteger;
        Last: BigInteger;
    begin
        Min := MinimumActiveRowVersion();
        Last := LastUsedRowVersion();
        Observer.Observe(Name + '_min_minus_last', Format(Min - Last));
        Observer.Observe(Name + '_equals_last_plus_one', Format(Min = Last + 1));
        Observer.Observe(Name + '_min_positive', Format(Min > 0));
    end;

    local procedure MinimumActiveRowVersion_NoWrite_Committed_Body(var Observer: Codeunit "Probe Observer")
    begin
        Commit();
        Snapshot(Observer, 'after_commit_no_write');
        Snapshot(Observer, 'again');
        Observer.Observe('in_write_transaction', Format(IsInWriteTransaction()));
        Observer.Expect('after_commit_no_write_min_minus_last', '1');
        Observer.Expect('after_commit_no_write_equals_last_plus_one', 'Yes');
        Observer.Expect('after_commit_no_write_min_positive', 'Yes');
        Observer.Expect('again_min_minus_last', '1');
        Observer.Expect('again_equals_last_plus_one', 'Yes');
        Observer.Expect('again_min_positive', 'Yes');
        Observer.Expect('in_write_transaction', 'No');
    end;

    [Test]
    procedure MinimumActiveRowVersion_NoWrite_Committed()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            MinimumActiveRowVersion_NoWrite_Committed_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        MinimumActiveRowVersion_NoWrite_Committed_Body(Observer);
        Observer.Verify();
    end;

    local procedure MinimumActiveRowVersion_InsideOpenWriteTransaction_Body(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "LT RV Row";
        Before: BigInteger;
    begin
        Row.DeleteAll();
        Commit();
        Before := MinimumActiveRowVersion();
        Row.Id := 1;
        Row.Insert();
        Observer.Observe('in_write_transaction', Format(IsInWriteTransaction()));
        Snapshot(Observer, 'after_insert');
        Observer.Observe('min_unchanged_by_open_insert', Format(MinimumActiveRowVersion() = Before));
        Row.Id := 2;
        Row.Insert();
        Snapshot(Observer, 'after_second_insert');
        Row.Name := 'x';
        Row.Modify();
        Observer.Observe('after_modify_not_above_last_plus_one', Format(MinimumActiveRowVersion() <= LastUsedRowVersion() + 1));
        Observer.Expect('in_write_transaction', 'Yes');
        Observer.Expect('after_insert_min_minus_last', '1');
        Observer.Expect('after_insert_equals_last_plus_one', 'Yes');
        Observer.Expect('after_insert_min_positive', 'Yes');
        Observer.Expect('min_unchanged_by_open_insert', 'Yes');
        Observer.Expect('after_second_insert_min_minus_last', '1');
        Observer.Expect('after_second_insert_equals_last_plus_one', 'Yes');
        Observer.Expect('after_second_insert_min_positive', 'Yes');
        Observer.Expect('after_modify_not_above_last_plus_one', 'Yes');
    end;

    [Test]
    procedure MinimumActiveRowVersion_InsideOpenWriteTransaction()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            MinimumActiveRowVersion_InsideOpenWriteTransaction_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        MinimumActiveRowVersion_InsideOpenWriteTransaction_Body(Observer);
        Observer.Verify();
    end;

    local procedure MinimumActiveRowVersion_AfterCommit_Body(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "LT RV Row";
        Before: BigInteger;
    begin
        Row.DeleteAll();
        Commit();
        Before := MinimumActiveRowVersion();
        Observer.Observe('before_positive', Format(Before > 0));
        Row.Id := 1;
        Row.Insert();
        Commit();
        Observer.Observe('in_write_transaction', Format(IsInWriteTransaction()));
        Observer.Observe('after_commit_not_above_last_plus_one', Format(MinimumActiveRowVersion() <= LastUsedRowVersion() + 1));
        Observer.Observe('after_commit_below_last_plus_one', Format(MinimumActiveRowVersion() < LastUsedRowVersion() + 1));
        Observer.Observe('after_commit_positive', Format(MinimumActiveRowVersion() > 0));
        Row.DeleteAll();
        Commit();
        Observer.Expect('before_positive', 'Yes');
        Observer.Expect('in_write_transaction', 'No');
        Observer.Expect('after_commit_not_above_last_plus_one', 'Yes');
        Observer.Expect('after_commit_below_last_plus_one', 'Yes');
        Observer.Expect('after_commit_positive', 'Yes');
    end;

    [Test]
    procedure MinimumActiveRowVersion_AfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            MinimumActiveRowVersion_AfterCommit_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        MinimumActiveRowVersion_AfterCommit_Body(Observer);
        Observer.Verify();
    end;

    local procedure MinimumActiveRowVersion_PrefixedCallEqualsBareCall_Body(var Observer: Codeunit "Probe Observer")
    begin
        Commit();
        Observer.Observe('prefixed_equals_bare', Format(Database.MinimumActiveRowVersion() = MinimumActiveRowVersion()));
        Observer.Observe('last_prefixed_equals_bare', Format(Database.LastUsedRowVersion() = LastUsedRowVersion()));
        Observer.Expect('prefixed_equals_bare', 'Yes');
        Observer.Expect('last_prefixed_equals_bare', 'Yes');
    end;

    [Test]
    procedure MinimumActiveRowVersion_PrefixedCallEqualsBareCall()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            MinimumActiveRowVersion_PrefixedCallEqualsBareCall_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        MinimumActiveRowVersion_PrefixedCallEqualsBareCall_Body(Observer);
        Observer.Verify();
    end;

    // ---- Writer TV (NP lane, 2026-10-29): MinimumActiveRowVersion against the value read before the writes (Start), LastUsedRowVersion and the
    // SystemRowVersion of the written row: inside the write transaction, after the Commit that made the insert durable, after a Modify and its
    // Commit, and after a Commit with no write following a committed write. ----

    local procedure TvState(var Observer: Codeunit "Probe Observer"; Name: Text; Start: BigInteger; StartLast: BigInteger; RowVersion: BigInteger)
    var
        Min: BigInteger;
        Last: BigInteger;
    begin
        Min := MinimumActiveRowVersion();
        Last := LastUsedRowVersion();
        Observer.Observe(Name + ' min = start', Format(Min = Start));
        Observer.Observe(Name + ' min > start', Format(Min > Start));
        Observer.Observe(Name + ' last > start last', Format(Last > StartLast));
        if RowVersion <> 0 then begin
            Observer.Observe(Name + ' row version < min', Format(RowVersion < Min));
            Observer.Observe(Name + ' row version <= last', Format(RowVersion <= Last));
            Observer.Observe(Name + ' row version >= start', Format(RowVersion >= Start));
        end;
        Observer.Observe(Name + ' in write transaction', Format(IsInWriteTransaction()));
    end;

    local procedure TV_MinimumActiveRowVersion_AcrossInsertModifyCommit_Body(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "LT RV Row";
        Start: BigInteger;
        StartLast: BigInteger;
    begin
        Row.DeleteAll();
        Commit();
        Start := MinimumActiveRowVersion();
        StartLast := LastUsedRowVersion();
        Row.Id := 1;
        Row.Insert();
        Row.Get(1);
        TvState(Observer, 'insert open', Start, StartLast, Row.SystemRowVersion);
        Commit();
        TvState(Observer, 'insert committed', Start, StartLast, Row.SystemRowVersion);
        Row.Name := 'x';
        Row.Modify();
        Row.Get(1);
        TvState(Observer, 'modify open', Start, StartLast, Row.SystemRowVersion);
        Commit();
        TvState(Observer, 'modify committed', Start, StartLast, Row.SystemRowVersion);
        Commit();
        TvState(Observer, 'second commit', Start, StartLast, Row.SystemRowVersion);
        Row.DeleteAll();
        Commit();
        Observer.Expect('insert open min = start', 'Yes');
        Observer.Expect('insert open min > start', 'No');
        Observer.Expect('insert open last > start last', 'Yes');
        Observer.Expect('insert open row version < min', 'No');
        Observer.Expect('insert open row version <= last', 'Yes');
        Observer.Expect('insert open row version >= start', 'Yes');
        Observer.Expect('insert open in write transaction', 'Yes');
        Observer.Expect('insert committed min = start', 'Yes');
        Observer.Expect('insert committed min > start', 'No');
        Observer.Expect('insert committed last > start last', 'Yes');
        Observer.Expect('insert committed row version < min', 'No');
        Observer.Expect('insert committed row version <= last', 'Yes');
        Observer.Expect('insert committed row version >= start', 'Yes');
        Observer.Expect('insert committed in write transaction', 'No');
        Observer.Expect('modify open min = start', 'Yes');
        Observer.Expect('modify open min > start', 'No');
        Observer.Expect('modify open last > start last', 'Yes');
        Observer.Expect('modify open row version < min', 'No');
        Observer.Expect('modify open row version <= last', 'Yes');
        Observer.Expect('modify open row version >= start', 'Yes');
        Observer.Expect('modify open in write transaction', 'Yes');
        Observer.Expect('modify committed min = start', 'Yes');
        Observer.Expect('modify committed min > start', 'No');
        Observer.Expect('modify committed last > start last', 'Yes');
        Observer.Expect('modify committed row version < min', 'No');
        Observer.Expect('modify committed row version <= last', 'Yes');
        Observer.Expect('modify committed row version >= start', 'Yes');
        Observer.Expect('modify committed in write transaction', 'No');
        Observer.Expect('second commit min = start', 'Yes');
        Observer.Expect('second commit min > start', 'No');
        Observer.Expect('second commit last > start last', 'Yes');
        Observer.Expect('second commit row version < min', 'No');
        Observer.Expect('second commit row version <= last', 'Yes');
        Observer.Expect('second commit row version >= start', 'Yes');
        Observer.Expect('second commit in write transaction', 'No');
    end;

    [Test]
    procedure TV_MinimumActiveRowVersion_AcrossInsertModifyCommit()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            TV_MinimumActiveRowVersion_AcrossInsertModifyCommit_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        TV_MinimumActiveRowVersion_AcrossInsertModifyCommit_Body(Observer);
        Observer.Verify();
    end;

    local procedure TV_MinimumActiveRowVersion_ReadOnlyAfterCommittedWrite_Body(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "LT RV Row";
        Start: BigInteger;
        StartLast: BigInteger;
        AfterCommit: BigInteger;
    begin
        Row.DeleteAll();
        Commit();
        Start := MinimumActiveRowVersion();
        StartLast := LastUsedRowVersion();
        Row.Id := 1;
        Row.Insert();
        Row.Id := 2;
        Row.Insert();
        Commit();
        AfterCommit := MinimumActiveRowVersion();
        Row.FindFirst();
        Observer.Observe('read keeps min', Format(MinimumActiveRowVersion() = AfterCommit));
        Observer.Observe('stable', Format(MinimumActiveRowVersion() = MinimumActiveRowVersion()));
        Observer.Observe('min after commit = start', Format(AfterCommit = Start));
        Observer.Observe('rows below min', Format(Row.SystemRowVersion < AfterCommit));
        Row.FindLast();
        Observer.Observe('last row below min', Format(Row.SystemRowVersion < AfterCommit));
        Row.DeleteAll();
        Commit();
        Observer.Expect('read keeps min', 'Yes');
        Observer.Expect('stable', 'Yes');
        Observer.Expect('min after commit = start', 'Yes');
        Observer.Expect('rows below min', 'No');
        Observer.Expect('last row below min', 'No');
    end;

    [Test]
    procedure TV_MinimumActiveRowVersion_ReadOnlyAfterCommittedWrite()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            TV_MinimumActiveRowVersion_ReadOnlyAfterCommittedWrite_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        TV_MinimumActiveRowVersion_ReadOnlyAfterCommittedWrite_Body(Observer);
        Observer.Verify();
    end;
}
