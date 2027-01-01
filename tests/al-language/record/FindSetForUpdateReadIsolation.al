// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-findset-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 60000, 60001 and table 60014
// Facts: what ReadIsolation() answers around FindSet(true) (al-runner issue 10532, reported by mstaff-netik). FindSet(true) on a
//   database record or RecordRef sets the answer to UpdLock, also with no matching row and over a level assigned before. It stays
//   through Next, later finds, Get, Init, SetRange, SetCurrentKey, Copy, GetTable, SetTable and Duplicate. Reset, Clear, LockTable
//   and an assigned level replace it. `:=`, TransferFields and a by-value copy do not take it along. FindSet(false) and a temporary
//   record leave the answer as it was. The last group reads Database.IsInWriteTransaction() around the same calls.
// Probe: values observed on a local BC 28.5 tier; 27.5 and 29.0 checked by the corpus CI.
// BC versions: 27, 28, 29
table 60014 "LT FSU Row"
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
        key(N; Name) { }
    }
}

codeunit 60001 "LT FSU Noop"
{
    trigger OnRun()
    begin
    end;
}

codeunit 60000 "LT FSU Read Isolation Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure PlainFindSet()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.FindSet();
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure FindSetFalse()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.FindSet(false);
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure FindSetTrue()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.FindSet(true);
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure FindSetTrueThenNext()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.FindSet(true);
        R.Next();
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure FindSetTrueTrue()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.FindSet(true, true);
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure FindSetTrueFalse()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.FindSet(true, false);
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure FindSetFalseTrue()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.FindSet(false, true);
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure FindSetFalseFalse()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.FindSet(false, false);
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure FindSetTrueEmptyBoolean()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.SetRange(Id, 99);
        if not R.FindSet(true) then
            Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure FindSetTrueEmptyError()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.SetRange(Id, 99);
        asserterror R.FindSet(true);
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure SetReadUncommittedThenFindSetTrue()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.ReadIsolation := IsolationLevel::ReadUncommitted;
        R.FindSet(true);
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure SetReadCommittedThenFindSetTrue()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.ReadIsolation := IsolationLevel::ReadCommitted;
        R.FindSet(true);
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure SetRepeatableReadThenFindSetTrue()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.ReadIsolation := IsolationLevel::RepeatableRead;
        R.FindSet(true);
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure SetUpdLockThenFindSetTrue()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.ReadIsolation := IsolationLevel::UpdLock;
        R.FindSet(true);
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure SetReadCommittedThenFindSet()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.ReadIsolation := IsolationLevel::ReadCommitted;
        R.FindSet();
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'ReadCommitted');
        Observer.Verify();
    end;

    [Test]
    procedure FindSetTrueThenSetReadCommitted()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.FindSet(true);
        R.ReadIsolation := IsolationLevel::ReadCommitted;
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'ReadCommitted');
        Observer.Verify();
    end;

    [Test]
    procedure FindSetTrueThenSetDefault()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.FindSet(true);
        R.ReadIsolation := IsolationLevel::Default;
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure FindSetTrueThenFindSetFalse()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.FindSet(true);
        R.FindSet(false);
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure FindSetTrueThenFindSet()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.FindSet(true);
        R.FindSet();
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure FindSetTrueThenFindFirst()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.FindSet(true);
        R.FindFirst();
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure FindSetTrueThenGet()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.FindSet(true);
        R.Get(2);
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure FindSetTrueThenReset()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.FindSet(true);
        R.Reset();
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure FindSetTrueThenInit()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.FindSet(true);
        R.Init();
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure FindSetTrueThenClear()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.FindSet(true);
        Clear(R);
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure FindSetTrueThenLockTable()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.FindSet(true);
        R.LockTable();
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure FindSetTrueThenSetRange()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.FindSet(true);
        R.SetRange(Id, 1);
        R.SetCurrentKey(Name);
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure FindSetTrueCopyTarget()
    var
        R: Record "LT FSU Row";
        Other: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.FindSet(true);
        Other.Copy(R);
        Obs := Format(Other.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure FindSetTrueAssignTarget()
    var
        R: Record "LT FSU Row";
        Other: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.FindSet(true);
        Other := R;
        Obs := Format(Other.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure FindSetTrueTransferFieldsTarget()
    var
        R: Record "LT FSU Row";
        Other: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.FindSet(true);
        Other.TransferFields(R);
        Obs := Format(Other.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure FindSetTrueByValue()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.FindSet(true);
        Obs := ByValue(R) + ' caller=' + Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default caller=UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure FindSetTrueByVar()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.FindSet(true);
        Obs := ByVar(R);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure CalleeFindSetTrueByValue()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Obs := FindByValue(R) + ' caller=' + Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock caller=Default');
        Observer.Verify();
    end;

    [Test]
    procedure CalleeFindSetTrueByVar()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Obs := FindByVar(R) + ' caller=' + Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock caller=UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure LockTableThenFindSet()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.LockTable();
        R.FindSet();
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure LockTableThenFindSetTrue()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.LockTable();
        R.FindSet(true);
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure LockTableThenFindFirst()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.LockTable();
        R.FindFirst();
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure LockTableThenFindDash()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.LockTable();
        R.Find('-');
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure LoadFieldsFindSetTrue()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.SetLoadFields(Name);
        R.FindSet(true);
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure TemporaryFindSetTrue()
    var
        Temp: Record "LT FSU Row" temporary;
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Temp.Id := 1;
        Temp.Insert();
        Temp.FindSet(true);
        Obs := Format(Temp.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure TemporaryFindSetTrueTrue()
    var
        Temp: Record "LT FSU Row" temporary;
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Temp.Id := 1;
        Temp.Insert();
        Temp.FindSet(true, true);
        Obs := Format(Temp.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure TemporarySetReadCommittedFindSetTrue()
    var
        Temp: Record "LT FSU Row" temporary;
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Temp.Id := 1;
        Temp.Insert();
        Temp.ReadIsolation := IsolationLevel::ReadCommitted;
        Temp.FindSet(true);
        Obs := Format(Temp.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'ReadCommitted');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefFindSetTrue()
    var
        RecRef: RecordRef;
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        RecRef.Open(Database::"LT FSU Row");
        RecRef.FindSet(true);
        Obs := Format(RecRef.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefFindSet()
    var
        RecRef: RecordRef;
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        RecRef.Open(Database::"LT FSU Row");
        RecRef.FindSet();
        Obs := Format(RecRef.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefFindSetTrueTrue()
    var
        RecRef: RecordRef;
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        RecRef.Open(Database::"LT FSU Row");
        RecRef.FindSet(true, true);
        Obs := Format(RecRef.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure GetTableAfterFindSetTrue()
    var
        R: Record "LT FSU Row";
        RecRef: RecordRef;
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.FindSet(true);
        RecRef.GetTable(R);
        Obs := Format(RecRef.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure SetTableAfterRecordRefFindSetTrue()
    var
        Other: Record "LT FSU Row";
        RecRef: RecordRef;
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        RecRef.Open(Database::"LT FSU Row");
        RecRef.FindSet(true);
        RecRef.SetTable(Other);
        Obs := Format(Other.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefDuplicateAfterFindSetTrue()
    var
        RecRef: RecordRef;
        Dup: RecordRef;
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        RecRef.Open(Database::"LT FSU Row");
        RecRef.FindSet(true);
        Dup := RecRef.Duplicate();
        Obs := Format(Dup.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure WriteTxAfterFindSetTrue()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Commit();
        R.FindSet(true);
        Obs := Format(Database.IsInWriteTransaction()) + ' ' + Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Yes UpdLock');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure WriteTxFindSetTrueCommitFindSet()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.FindSet(true);
        Commit();
        R.FindSet();
        Obs := Format(Database.IsInWriteTransaction()) + ' ' + Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'No UpdLock');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure WriteTxFindSetTrueCommitFindFirst()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.FindSet(true);
        Commit();
        R.FindFirst();
        Obs := Format(Database.IsInWriteTransaction()) + ' ' + Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'No UpdLock');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure WriteTxFindSetTrueCommitGet()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.FindSet(true);
        Commit();
        R.Get(2);
        Obs := Format(Database.IsInWriteTransaction()) + ' ' + Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'No UpdLock');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure GuardedRunAfterFindSetTrueCommitFindSet()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.FindSet(true);
        Commit();
        R.FindSet();
        if Codeunit.Run(Codeunit::"LT FSU Noop") then Obs := 'ran' else Obs := 'no:' + GetLastErrorText();
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'ran');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure WriteTxSetUpdLockCommitFindSet()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.ReadIsolation := IsolationLevel::UpdLock;
        Commit();
        R.FindSet();
        Obs := Format(Database.IsInWriteTransaction()) + ' ' + Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'No UpdLock');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure AssignUpdLockAfterFindSetTrueCommit()
    var
        R: Record "LT FSU Row";
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.FindSet(true);
        Commit();
        R.ReadIsolation := IsolationLevel::UpdLock;
        Obs := Format(Database.IsInWriteTransaction());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure CopyToTemporaryAfterFindSetTrue()
    var
        R: Record "LT FSU Row";
        Temp: Record "LT FSU Row" temporary;
        Obs: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        R.FindSet(true);
        Temp.Copy(R);
        Obs := Format(Temp.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    local procedure Seed()
    var
        R: Record "LT FSU Row";
        i: Integer;
    begin
        R.DeleteAll();
        for i := 1 to 3 do begin
            R.Id := i;
            R.Name := Format(4 - i);
            R.Insert();
        end;
    end;

    local procedure ByValue(X: Record "LT FSU Row"): Text
    begin
        exit(Format(X.ReadIsolation()));
    end;

    local procedure ByVar(var X: Record "LT FSU Row"): Text
    begin
        exit(Format(X.ReadIsolation()));
    end;

    local procedure FindByValue(X: Record "LT FSU Row"): Text
    begin
        X.FindSet(true);
        exit(Format(X.ReadIsolation()));
    end;

    local procedure FindByVar(var X: Record "LT FSU Row"): Text
    begin
        X.FindSet(true);
        exit(Format(X.ReadIsolation()));
    end;
}
