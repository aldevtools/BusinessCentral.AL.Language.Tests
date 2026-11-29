// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-getbysystemid-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 67698 ("W3 Row": Id, Name, key ByName (Name, Id)) of _fixtures/W3Fixtures.al; own
//   test codeunit 73785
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
//   Measured on a local BC 29.0.54011.57673 (Linux, W1, en-US session). The first five tests hold on every version with no version
//   guard: on BC 27.5 this pull request's CI observe run 46207762027 gave the same readings for them (on table 73780, before the
//   move), both 27.5 legs alike. The review cells are asserted for BC 28 and later; on BC 27.5 they are an observe round.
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
#if BC28PLUS
        Observer.Expect('read', 'Yes: 1 C');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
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
#if BC28PLUS
        Observer.Expect('read', 'found: 1 C');
        Observer.Expect('filters', 'Id: 3');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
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
#if BC28PLUS
        Observer.Expect('read', 'found: 1 C');
        Observer.Expect('filters', 'Id: 99');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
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
#if BC28PLUS
        Observer.Expect('read', 'found: 1 C');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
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
#if BC28PLUS
        Observer.Expect('read', 'found: 1 C');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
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
#if BC28PLUS
        Observer.Expect('read', 'found: 2 B');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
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
#if BC28PLUS
        Observer.Expect('read', 'found: 1 C');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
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
#if BC28PLUS
        Observer.Expect('read', 'found: 2 B');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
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
#if BC28PLUS
        Observer.Expect('null_after_modify', 'Yes');
        Observer.Expect('read', 'found: 1 C');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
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
#if BC28PLUS
        Observer.Expect('read', 'found: 0 A');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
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
#if BC28PLUS
        Observer.Expect('read', 'found: 1 C');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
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
#if BC28PLUS
        Observer.Expect('read', 'not found');
        Observer.Expect('after', '7 kept');
        Observer.Verify();
#else // BC 27.5: observe round, red on purpose; not measured on 27.5 yet
        Observer.Finish();
#endif
    end;
}
