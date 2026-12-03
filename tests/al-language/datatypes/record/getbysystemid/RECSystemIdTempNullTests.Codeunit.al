// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-getbysystemid-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 67698 ("W3 Row": Id, Name, key ByName (Name, Id)) of _fixtures/W3Fixtures.al; own
//   test codeunit 73785, table 73787 and page 73788
// local object: table 73787 is TableType = Temporary and page 73788 has SourceTableTemporary, the properties under test.
// Probe (follow-up of corpus pull request 1670, BlobInsertUnloadedTemp.al T1_GetBySystemIdNull; AL Runner issue 9563, and the
//   review of corpus pull request 1675): which row GetBySystemId of the null Guid reads on a temporary record whose rows were
//   inserted with a plain Insert() (so each keeps a null SystemId, record/PnASystemFields.al:50,
//   record/TestSystemFieldStampsContracts.al:115). The rows are T0 (Id 1, Name 'C'), T1 (Id 2, 'B') and T2 (Id 3, 'A'): the
//   primary key orders them T0 < T1 < T2, the key ByName T2 < T1 < T0. The multi-row cells insert T1, T0, T2, so the first row in
//   key order is neither the first nor the last inserted. The cells record only the lookup: found and the row read ('found: <Id>
//   <Name>'), or the error text and code; the Boolean form records Yes and the row, or 'not found'.
//   - The first five tests (moved from record/lt-blob-field-assign/BlobTempSystemIdNull.al; the same calls, on this table): the
//     statement form (the call inside a TryFunction, to record an error) after Clear on one row (T1), three rows and no row; the
//     Boolean form on two rows (T1, T0) and on no row.
//   - Review cells: Boolean_ThreeRows; a filter set before the call (SetRange on T2, and one that matches no row; GetFilters()
//     after); Ascending(false) on the primary key, and SetCurrentKey on ByName; a mixed table (the first key row inserted with
//     Insert(false, true) and a given SystemId, the others with Insert(), and the reverse); after Delete of the first key row,
//     after Modify of it (IsNullGuid(SystemId) after the Modify), after Rename of T2 to Id 0, a key that sorts first; a record
//     positioned on T2 without Clear; a Boolean-form miss with Id and Name set before the call (what the record holds after).
//   - Review cells of AL Runner pull request 9600 (the tests after Boolean_MissKeepsFields): a table declared TableType =
//     Temporary (table 73787, through a Record variable not declared temporary); a page's Rec with SourceTableTemporary (page
//     73788, through the page's own procedure, the page not opened); FilterGroup(2) with a filter; MarkedOnly(true) with no mark
//     and with T2 marked; an ad hoc key (SetCurrentKey(Amount), no key on Amount); SetAscending(Id, false); a RecordRef
//     (RecordRef.GetTable(T), then RecordRef.GetBySystemId).
//   Measured on a local BC 29.0.54011.57673 (Linux, W1, en-US session). The first five tests hold on every version with no version
//   guard: on BC 27.5 this pull request's CI observe run 46207762027 gave the same readings for them (on table 73780, before the
//   move), both 27.5 legs alike. For the review cells, CI observe run 46209598130 gave the same readings on BC 27.5, both 27.5 legs
//   alike, so they hold on every version with no version guard too.
//   The review cells of AL Runner pull request 9600: CI on 27.5 gave the same readings, both 27.5 legs alike, so they hold on every
//   version with no version guard too.
// BC versions: 27, 28, 29 by CI
codeunit 73785 "REC SystemId Temp Null Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Inserts the rows of Ids (in this order) with plain Insert().
    local procedure SeedTemp(var T: Record "W3 Row" temporary; Ids: List of [Integer])
    var
        Id: Integer;
    begin
        T.Reset();
        T.DeleteAll();
        foreach Id in Ids do
            AddRow(T, Id, false, '');
    end;

    // One row (T0 = 1 'C', T1 = 2 'B', T2 = 3 'A'): plain Insert(), or Insert(false, true) with the given SystemId.
    local procedure AddRow(var T: Record "W3 Row" temporary; Id: Integer; Given: Boolean; SysId: Text)
    begin
        T.Init();
        T.Id := Id;
        case Id of
            1:
                T.Name := 'C';
            2:
                T.Name := 'B';
            3:
                T.Name := 'A';
        end;
        if Given then begin
            Evaluate(T.SystemId, SysId);
            T.Insert(false, true);
        end else
            T.Insert();
    end;

    // T1, T0, T2.
    local procedure ThreeRows(var T: Record "W3 Row" temporary)
    var
        Ids: List of [Integer];
    begin
        Ids.Add(2);
        Ids.Add(1);
        Ids.Add(3);
        SeedTemp(T, Ids);
    end;

    // The statement form after Clear.
    local procedure StatementRead(var Observer: Codeunit "Probe Observer"; var T: Record "W3 Row" temporary)
    begin
        Clear(T);
        Read(Observer, T);
    end;

    // The statement form on the record as the caller left it: the error text and code, or the row read.
    local procedure Read(var Observer: Codeunit "Probe Observer"; var T: Record "W3 Row" temporary)
    var
        NullGuid: Guid;
    begin
        ClearLastError();
        if TryGetBySystemId(T, NullGuid) then
            Observer.Observe('read', 'found: ' + Format(T.Id) + ' ' + T.Name)
        else
            Observer.Observe('read', 'E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryGetBySystemId(var T: Record "W3 Row" temporary; Id: Guid)
    begin
        T.GetBySystemId(Id);
    end;

    // The Boolean form.
    local procedure BooleanRead(var Observer: Codeunit "Probe Observer"; var T: Record "W3 Row" temporary)
    var
        NullGuid: Guid;
    begin
        Clear(T);
        if T.GetBySystemId(NullGuid) then
            Observer.Observe('read', 'Yes: ' + Format(T.Id) + ' ' + T.Name)
        else
            Observer.Observe('read', 'not found');
    end;

    [Test]
    procedure Statement_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "W3 Row" temporary;
        Ids: List of [Integer];
    begin
        Ids.Add(2);
        SeedTemp(T, Ids);
        StatementRead(Observer, T);
        Observer.Expect('read', 'found: 2 B');
        Observer.Verify();
    end;

    [Test]
    procedure Statement_ThreeRows()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "W3 Row" temporary;
    begin
        ThreeRows(T);
        StatementRead(Observer, T);
        Observer.Expect('read', 'found: 1 C');
        Observer.Verify();
    end;

    [Test]
    procedure Statement_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "W3 Row" temporary;
        Ids: List of [Integer];
    begin
        SeedTemp(T, Ids);
        StatementRead(Observer, T);
        Observer.Expect('read', 'E: The W3 Row does not exist. Identification fields and values: {x} | DB:RecordNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Boolean_TwoRows()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "W3 Row" temporary;
        Ids: List of [Integer];
    begin
        Ids.Add(2);
        Ids.Add(1);
        SeedTemp(T, Ids);
        BooleanRead(Observer, T);
        Observer.Expect('read', 'Yes: 1 C');
        Observer.Verify();
    end;

    [Test]
    procedure Boolean_NoRow()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "W3 Row" temporary;
        Ids: List of [Integer];
    begin
        SeedTemp(T, Ids);
        BooleanRead(Observer, T);
        Observer.Expect('read', 'not found');
        Observer.Verify();
    end;

    // Review cells of corpus pull request 1675.
    [Test]
    procedure Boolean_ThreeRows()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "W3 Row" temporary;
    begin
        ThreeRows(T);
        BooleanRead(Observer, T);
        Observer.Expect('read', 'Yes: 1 C');
        Observer.Verify();
    end;

    // 1. A filter set before the call: on T2, and one that matches no row.
    [Test]
    procedure Filter_SetRangeT2()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "W3 Row" temporary;
    begin
        ThreeRows(T);
        Clear(T);
        T.SetRange(Id, 3);
        Read(Observer, T);
        Observer.Observe('filters', T.GetFilters());
        Observer.Expect('read', 'found: 1 C');
        Observer.Expect('filters', 'Id: 3');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_NoMatch()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "W3 Row" temporary;
    begin
        ThreeRows(T);
        Clear(T);
        T.SetRange(Id, 99);
        Read(Observer, T);
        Observer.Observe('filters', T.GetFilters());
        Observer.Expect('read', 'found: 1 C');
        Observer.Expect('filters', 'Id: 99');
        Observer.Verify();
    end;

    // 2. Sort order: Ascending(false) on the primary key; SetCurrentKey on ByName.
    [Test]
    procedure Sort_DescendingPrimaryKey()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "W3 Row" temporary;
    begin
        ThreeRows(T);
        Clear(T);
        T.Ascending(false);
        Read(Observer, T);
        Observer.Expect('read', 'found: 1 C');
        Observer.Verify();
    end;

    [Test]
    procedure Sort_SecondaryKeyByName()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "W3 Row" temporary;
    begin
        ThreeRows(T);
        Clear(T);
        T.SetCurrentKey(Name, Id);
        Read(Observer, T);
        Observer.Expect('read', 'found: 1 C');
        Observer.Verify();
    end;

    // 3. A mixed table: T0 (the first key row) with a given SystemId and T1, T2 plain; then the reverse.
    [Test]
    procedure Mixed_FirstKeyRowGivenId()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "W3 Row" temporary;
    begin
        T.Reset();
        T.DeleteAll();
        AddRow(T, 2, false, '');
        AddRow(T, 1, true, '{00000000-0000-0000-0000-0000000000B1}');
        AddRow(T, 3, false, '');
        StatementRead(Observer, T);
        Observer.Expect('read', 'found: 2 B');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_OthersGivenId()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "W3 Row" temporary;
    begin
        T.Reset();
        T.DeleteAll();
        AddRow(T, 2, true, '{00000000-0000-0000-0000-0000000000B2}');
        AddRow(T, 1, false, '');
        AddRow(T, 3, true, '{00000000-0000-0000-0000-0000000000B3}');
        StatementRead(Observer, T);
        Observer.Expect('read', 'found: 1 C');
        Observer.Verify();
    end;

    // 4. After Delete of the first key row, after Modify of it, after Rename of T2 to Id 0 (a key that sorts first).
    [Test]
    procedure After_DeleteFirstKeyRow()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "W3 Row" temporary;
    begin
        ThreeRows(T);
        T.Get(1);
        T.Delete();
        StatementRead(Observer, T);
        Observer.Expect('read', 'found: 2 B');
        Observer.Verify();
    end;

    [Test]
    procedure After_ModifyFirstKeyRow()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "W3 Row" temporary;
    begin
        ThreeRows(T);
        T.Get(1);
        T.Amount := 5;
        T.Modify();
        Observer.Observe('null_after_modify', Format(IsNullGuid(T.SystemId)));
        StatementRead(Observer, T);
        Observer.Expect('null_after_modify', 'Yes');
        Observer.Expect('read', 'found: 1 C');
        Observer.Verify();
    end;

    [Test]
    procedure After_RenameToFirstKey()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "W3 Row" temporary;
    begin
        ThreeRows(T);
        T.Get(3);
        T.Rename(0);
        StatementRead(Observer, T);
        Observer.Expect('read', 'found: 0 A');
        Observer.Verify();
    end;

    // 5. A record positioned on T2, without Clear.
    [Test]
    procedure Positioned_OnT2_NoClear()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "W3 Row" temporary;
    begin
        ThreeRows(T);
        T.Get(3);
        Read(Observer, T);
        Observer.Expect('read', 'found: 1 C');
        Observer.Verify();
    end;

    // 6. A Boolean-form miss (no row) with Id and Name set before the call: what the record holds after.
    [Test]
    procedure Boolean_MissKeepsFields()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "W3 Row" temporary;
        NullGuid: Guid;
    begin
        T.Reset();
        T.DeleteAll();
        T.Id := 7;
        T.Name := 'kept';
        if T.GetBySystemId(NullGuid) then
            Observer.Observe('read', 'Yes')
        else
            Observer.Observe('read', 'not found');
        Observer.Observe('after', Format(T.Id) + ' ' + T.Name);
        Observer.Expect('read', 'not found');
        Observer.Expect('after', '7 kept');
        Observer.Verify();
    end;

    // Review cells of AL Runner pull request 9600 (corpus pull request 1675, second round).
    // A table declared TableType = Temporary, through a Record variable that is not declared temporary.
    [Test]
    procedure TableTypeTemporary_ThreeRows()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC SystemId TT Row";
        NullGuid: Guid;
    begin
        R.DeleteAll();
        R.Id := 2;
        R.Insert();
        R.Id := 1;
        R.Insert();
        R.Id := 3;
        R.Insert();
        Clear(R);
        ClearLastError();
        if TryGetTT(R, NullGuid) then
            Observer.Observe('read', 'found: ' + Format(R.Id))
        else
            Observer.Observe('read', 'E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
        Observer.Expect('read', 'found: 1');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryGetTT(var R: Record "REC SystemId TT Row"; Id: Guid)
    begin
        R.GetBySystemId(Id);
    end;

    // A page's Rec with SourceTableTemporary, through the page's own code (the page is not opened).
    [Test]
    procedure SourceTableTemporary_PageRec()
    var
        Observer: Codeunit "Probe Observer";
        Pg: Page "REC SystemId Temp Null Page";
    begin
        Observer.Observe('read', Pg.ReadNullSystemId());
        Observer.Expect('read', 'found: 1');
        Observer.Verify();
    end;

    // Shapes AL Runner pull request 9600 keeps on main's miss: another filter group, marks, an ad hoc key, SetAscending, RecordRef.
    [Test]
    procedure FilterGroup2_WithFilter()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "W3 Row" temporary;
    begin
        ThreeRows(T);
        Clear(T);
        T.FilterGroup(2);
        T.SetRange(Id, 3);
        Read(Observer, T);
        Observer.Expect('read', 'found: 1 C');
        Observer.Verify();
    end;

    [Test]
    procedure MarkedOnly_NoMarks()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "W3 Row" temporary;
    begin
        ThreeRows(T);
        Clear(T);
        T.MarkedOnly(true);
        Read(Observer, T);
        Observer.Expect('read', 'found: 1 C');
        Observer.Verify();
    end;

    [Test]
    procedure MarkedOnly_T2Marked()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "W3 Row" temporary;
    begin
        ThreeRows(T);
        Clear(T);
        T.Get(3);
        T.Mark(true);
        T.MarkedOnly(true);
        Read(Observer, T);
        Observer.Expect('read', 'found: 1 C');
        Observer.Verify();
    end;

    [Test]
    procedure AdHocKey_Amount()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "W3 Row" temporary;
    begin
        ThreeRows(T);
        Clear(T);
        T.SetCurrentKey(Amount);
        Read(Observer, T);
        Observer.Expect('read', 'found: 1 C');
        Observer.Verify();
    end;

    [Test]
    procedure SetAscending_IdFalse()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "W3 Row" temporary;
    begin
        ThreeRows(T);
        Clear(T);
        T.SetAscending(Id, false);
        Read(Observer, T);
        Observer.Expect('read', 'found: 1 C');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRef_GetTableThenGetBySystemId()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "W3 Row" temporary;
        RR: RecordRef;
        NullGuid: Guid;
    begin
        ThreeRows(T);
        Clear(T);
        RR.GetTable(T);
        ClearLastError();
        if TryGetRR(RR, NullGuid) then
            Observer.Observe('read', 'found: ' + Format(RR.Field(1).Value()) + ' ' + Format(RR.Field(2).Value()))
        else
            Observer.Observe('read', 'E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
        Observer.Expect('read', 'found: 1 C');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryGetRR(var RR: RecordRef; Id: Guid)
    begin
        RR.GetBySystemId(Id);
    end;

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

    local procedure NP3_RowVersions_InsertThenGetBySystemId_OpenTransaction_Body(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "LT RV Row";
        Id: Guid;
        LastBefore: BigInteger;
        MinBefore: BigInteger;
    begin
        Row.DeleteAll();
        Commit();
        LastBefore := LastUsedRowVersion();
        MinBefore := MinimumActiveRowVersion();
        Id := InsertRow(1);
        Relations(Observer, 'after_insert', LastBefore, MinBefore, true);
        Row.GetBySystemId(Id);
        Relations(Observer, 'after_get_by_system_id', LastBefore, MinBefore, true);
        Observer.Expect('after_insert_last_grew', 'No');
        Observer.Expect('after_insert_min_unchanged', 'Yes');
        Observer.Expect('after_insert_min_not_above_last_plus_one', 'Yes');
        Observer.Expect('after_insert_in_write_transaction', 'Yes');
        Observer.Expect('after_get_by_system_id_last_grew', 'Yes');
        Observer.Expect('after_get_by_system_id_min_unchanged', 'Yes');
        Observer.Expect('after_get_by_system_id_min_not_above_last_plus_one', 'Yes');
        Observer.Expect('after_get_by_system_id_in_write_transaction', 'Yes');
    end;

    [Test]
    procedure NP3_RowVersions_InsertThenGetBySystemId_OpenTransaction()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            NP3_RowVersions_InsertThenGetBySystemId_OpenTransaction_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        NP3_RowVersions_InsertThenGetBySystemId_OpenTransaction_Body(Observer);
        Observer.Verify();
    end;

    local procedure Reset()
    var
        Row: Record "LT CM Row";
        Parent: Record "LT CM Parent";
        LogRow: Record "LT CM Log Row";
        TempRow: Record "LT CM Temp Row";
        Src: Record "LT CM Src";
        Backup: Record "LT CM Backup";
        InsRow: Record "LT CM Ins Row";
    begin
        Row.DeleteAll();
        Parent.DeleteAll();
        LogRow.DeleteAll();
        TempRow.DeleteAll();
        Src.DeleteAll();
        Backup.DeleteAll();
        InsRow.DeleteAll();
        Log.Take();
    end;

    // Item 36: inside OnInsert, a row of another table inserted with the SystemId of the row being inserted, found by GetBySystemId.
    [Test]
    procedure Item36_GetBySystemId_InsideOnInsert()
    var
        Src: Record "LT CM Src";
        Backup: Record "LT CM Backup";
        Observer: Codeunit "Probe Observer";
        Mode: Integer;
    begin
        Reset();
        for Mode := 1 to 3 do begin
            Clear(Src);
            Src.Id := Mode;
            Src.Name := 'n' + Format(Mode);
            Src.Mode := Mode;
            Src.Insert(true);
            Observer.Observe('mode ' + Format(Mode), Log.Take());
            Backup.Get(Mode);
            Observer.Observe('mode ' + Format(Mode) + ' stored same sysid', Format(Backup.SystemId = Src.SystemId));
        end;
        Observer.Expect('mode 1', 'src.sysid_null=No;backup.same_sysid=Yes;getbysystemid=Yes;found.name=n1;');
        Observer.Expect('mode 1 stored same sysid', 'Yes');
        Observer.Expect('mode 2', 'src.sysid_null=No;backup.same_sysid=No;getbysystemid=No;');
        Observer.Expect('mode 2 stored same sysid', 'No');
        Observer.Expect('mode 3', 'src.sysid_null=No;backup.same_sysid=No;getbysystemid=No;');
        Observer.Expect('mode 3 stored same sysid', 'No');
        Observer.Verify();
    end;

    var
        Log: Codeunit "LT CM Log";
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── GetBySystemId on deleted record ──────────────────────────────────────────

    [Test]
    procedure GetBySystemId_DeletedRecord_ReturnsFalse()
    var
        Rec: Record "ALT Universal";
        Rec2: Record "ALT Universal";
        ID: Guid;
    begin
        Initialize();
        // Insert a record
        Rec."Entry No." := 1;
        Rec.Insert();
        // Get it and capture its SystemId
        Rec.Get(1);
        ID := Rec.SystemId;
        // Delete the record
        Rec.Delete();
        // GetBySystemId on deleted record must return false, not throw
        Assert.IsFalse(Rec2.GetBySystemId(ID), 'GetBySystemId on a deleted record SystemId must return false, not throw')
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}

// The review cells of AL Runner pull request 9600: a table declared TableType = Temporary, and a page whose Rec is
// SourceTableTemporary.
table 73787 "REC SystemId TT Row"
{
    TableType = Temporary;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

page 73788 "REC SystemId Temp Null Page"
{
    PageType = List;
    SourceTable = "W3 Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
            }
        }
    }

    // Inserts Id 2, 1, 3 into the page's temporary Rec with Insert(), then GetBySystemId of the null Guid.
    procedure ReadNullSystemId(): Text
    var
        NullGuid: Guid;
    begin
        Rec.Reset();
        Rec.DeleteAll();
        Rec.Init();
        Rec.Id := 2;
        Rec.Insert();
        Rec.Init();
        Rec.Id := 1;
        Rec.Insert();
        Rec.Init();
        Rec.Id := 3;
        Rec.Insert();
        Rec.Init();
        Rec.Id := 0;
        ClearLastError();
        if TryGet(NullGuid) then
            exit('found: ' + Format(Rec.Id));
        exit('E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryGet(Id: Guid)
    begin
        Rec.GetBySystemId(Id);
    end;
}
