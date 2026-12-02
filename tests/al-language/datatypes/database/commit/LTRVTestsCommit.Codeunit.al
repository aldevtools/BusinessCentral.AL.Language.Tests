// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-minimumactiverowversion-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own table 67516, codeunit 67515
// Probe: Database.MinimumActiveRowVersion against LastUsedRowVersion() + 1 with no write, inside an open write transaction and after Commit (issue 580 item 8). The existing PlTDatabase.al checks only that it is not below zero and not above LastUsedRowVersion() + 1.
// Writer TV (2026-10-29, TV_* tests): MinimumActiveRowVersion against its start value, LastUsedRowVersion and the row's SystemRowVersion across Insert, Modify and Commit.
// BC versions: 27+

codeunit 56387 "LT RV Tests Commit"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryVerify(var Observer: Codeunit "Probe Observer")
    begin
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

    local procedure NP3_RowVersions_ReadsAfterCommit_Body(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "LT RV Row";
        Flow: Record "LT NP3 RV Flow";
        Id: Guid;
        LastBefore: BigInteger;
        MinBefore: BigInteger;
    begin
        Row.DeleteAll();
        Flow.DeleteAll();
        Commit();
        LastBefore := LastUsedRowVersion();
        MinBefore := MinimumActiveRowVersion();
        Id := InsertRow(1);
        Flow.Id := 1;
        Flow.Insert();
        Commit();
        Relations(Observer, 'after_commit', LastBefore, MinBefore, false);
        Row.GetBySystemId(Id);
        Relations(Observer, 'after_get_by_system_id', LastBefore, MinBefore, false);
        Row.Id := 1;
        Row.Find('=');
        Relations(Observer, 'after_find', LastBefore, MinBefore, false);
        Row.Find('-');
        Relations(Observer, 'after_find_first', LastBefore, MinBefore, false);
        Flow.CalcFields(Total);
        Relations(Observer, 'after_calcfields', LastBefore, MinBefore, false);
        Observer.Expect('after_commit_last_grew', 'Yes');
        Observer.Expect('after_commit_min_not_above_last_plus_one', 'Yes');
        Observer.Expect('after_commit_in_write_transaction', 'No');
        Observer.Expect('after_get_by_system_id_last_grew', 'Yes');
        Observer.Expect('after_get_by_system_id_min_not_above_last_plus_one', 'Yes');
        Observer.Expect('after_get_by_system_id_in_write_transaction', 'No');
        Observer.Expect('after_find_last_grew', 'Yes');
        Observer.Expect('after_find_min_not_above_last_plus_one', 'Yes');
        Observer.Expect('after_find_in_write_transaction', 'No');
        Observer.Expect('after_find_first_last_grew', 'Yes');
        Observer.Expect('after_find_first_min_not_above_last_plus_one', 'Yes');
        Observer.Expect('after_find_first_in_write_transaction', 'No');
        Observer.Expect('after_calcfields_last_grew', 'Yes');
        Observer.Expect('after_calcfields_min_not_above_last_plus_one', 'Yes');
        Observer.Expect('after_calcfields_in_write_transaction', 'No');
    end;

    [Test]
    procedure NP3_RowVersions_ReadsAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            NP3_RowVersions_ReadsAfterCommit_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        NP3_RowVersions_ReadsAfterCommit_Body(Observer);
        Observer.Verify();
    end;
}
