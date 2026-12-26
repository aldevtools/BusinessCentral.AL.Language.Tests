// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/blob/blob-data-type
// Probe: which save makes the Blob of a record variable compare equal to the same row read again, without and with CalcFields.
// Companion of Y49BlobCompare.al (same table 92940). Object ids: codeunit 92944.
// Fixtures used: Probe Observer (codeunit 69160).
//
// Every state is one record variable after one step on a freshly emptied table that holds row 1 with the Blob text 'abc'. Its Blob is
// compared through RecordRef.Field(2).Value with '<>' and '=' against the row read with Get ("unread") and against the row read with
// Get and CalcFields ("loaded"). A value reads 'unread A<>B|A=B / loaded A<>B|A=B row=<stored Blob length> var=<HasValue of the variable>'.

codeunit 92944 "LT Y49 Blob Saves"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    var
        Row: Record "LT Y49 Blob Row";
    begin
        Row.DeleteAll();
        NewRow(Row, 1);
    end;

    local procedure WriteBin(var Row: Record "LT Y49 Blob Row"; Content: Text)
    var
        OutS: OutStream;
    begin
        Row.Bin.CreateOutStream(OutS);
        OutS.WriteText(Content);
    end;

    local procedure NewRow(var Row: Record "LT Y49 Blob Row"; Id: Integer)
    begin
        Row.Init();
        Row.Id := Id;
        WriteBin(Row, 'abc');
        Row.Insert();
    end;

    local procedure Cmp(var A: Record "LT Y49 Blob Row"; var B: Record "LT Y49 Blob Row"): Text
    var
        RA: RecordRef;
        RB: RecordRef;
    begin
        RA.GetTable(A);
        RB.GetTable(B);
        exit(Format(RA.Field(2).Value <> RB.Field(2).Value, 0, 9) + '|' + Format(RA.Field(2).Value = RB.Field(2).Value, 0, 9));
    end;

    local procedure ObsAgainst(State: Text; var A: Record "LT Y49 Blob Row"; Id: Integer)
    var
        Unread: Record "LT Y49 Blob Row";
        Loaded: Record "LT Y49 Blob Row";
    begin
        Unread.Get(Id);
        Loaded.Get(Id);
        Loaded.CalcFields(Bin);
        Observer.Observe(State, Cmp(A, Unread) + ' / ' + Cmp(A, Loaded) +
            ' row=' + Format(Loaded.Bin.Length(), 0, 9) + ' var=' + Format(A.Bin.HasValue(), 0, 9));
    end;

    local procedure ObsState(State: Text)
    var
        A: Record "LT Y49 Blob Row";
        O: Record "LT Y49 Blob Row";
        T: Record "LT Y49 Blob Row" temporary;
        Ref: RecordRef;
        Id: Integer;
    begin
        Initialize();
        Id := 1;
        case State of
            'insert':
                begin
                    NewRow(A, 20);
                    Id := 20;
                end;
            'insert-modify':
                begin
                    NewRow(A, 20);
                    A.Txt := 'M';
                    A.Modify();
                    Id := 20;
                end;
            'insert-modify-true':
                begin
                    NewRow(A, 20);
                    A.Txt := 'M';
                    A.Modify(true);
                    Id := 20;
                end;
            'calc-modify':
                begin
                    A.Get(1);
                    A.CalcFields(Bin);
                    A.Txt := 'M';
                    A.Modify();
                end;
            'refinsert-settable':
                begin
                    A.Id := 20;
                    WriteBin(A, 'abc');
                    Ref.GetTable(A);
                    Ref.Insert();
                    Ref.SetTable(A);
                    Id := 20;
                end;
            'calc-refmodify-settable':
                begin
                    A.Get(1);
                    A.CalcFields(Bin);
                    Ref.GetTable(A);
                    Ref.Modify();
                    Ref.SetTable(A);
                end;
            'insert-copy':
                begin
                    NewRow(O, 20);
                    A := O;
                    Id := 20;
                end;
            'transfer-loaded-insert':
                begin
                    O.Get(1);
                    O.CalcFields(Bin);
                    A.TransferFields(O);
                    A.Id := 20;
                    A.Insert();
                    Id := 20;
                end;
            'insert-othermodify':
                begin
                    NewRow(A, 20);
                    O.Get(20);
                    WriteBin(O, 'abc');
                    O.Modify();
                    Id := 20;
                end;
            'temp-insert':
                begin
                    T.Id := 31;
                    WriteBin(T, 'abc');
                    T.Insert();
                    ObsAgainst(State, T, 1);
                    exit;
                end;
            'temp-insert-modify':
                begin
                    T.Id := 31;
                    T.Insert();
                    WriteBin(T, 'abc');
                    T.Modify();
                    ObsAgainst(State, T, 1);
                    exit;
                end;
            'insert-write':
                begin
                    NewRow(A, 20);
                    WriteBin(A, 'abc');
                    Id := 20;
                end;
            'insert-failed':
                begin
                    A.Id := 1;
                    WriteBin(A, 'abc');
                    if A.Insert() then
                        Error('the Insert did not fail');
                end;
            'modify-failed':
                begin
                    A.Id := 99;
                    WriteBin(A, 'abc');
                    if A.Modify() then
                        Error('the Modify did not fail');
                end;
            'calc':
                begin
                    A.Get(1);
                    A.CalcFields(Bin);
                end;
            'insert-calc':
                begin
                    NewRow(A, 20);
                    A.CalcFields(Bin);
                    Id := 20;
                end;
            'calc-copy':
                begin
                    O.Get(1);
                    O.CalcFields(Bin);
                    A := O;
                end;
            'transfer-loaded':
                begin
                    O.Get(1);
                    O.CalcFields(Bin);
                    A.TransferFields(O);
                end;
            'refinsert-source':
                begin
                    A.Id := 20;
                    WriteBin(A, 'abc');
                    Ref.GetTable(A);
                    Ref.Insert();
                    Id := 20;
                end;
            'copyinsert-source':
                begin
                    A.Id := 20;
                    WriteBin(A, 'abc');
                    O := A;
                    O.Insert();
                    Id := 20;
                end;
            'temp-write':
                begin
                    T.Id := 31;
                    T.Insert();
                    WriteBin(T, 'abc');
                    ObsAgainst(State, T, 1);
                    exit;
                end;
            'get-modify':
                begin
                    A.Get(1);
                    A.Txt := 'M';
                    A.Modify();
                end;
            'get-rename':
                begin
                    A.Get(1);
                    A.Rename(21);
                    Id := 21;
                end;
            'calc-rename':
                begin
                    A.Get(1);
                    A.CalcFields(Bin);
                    A.Rename(21);
                    Id := 21;
                end;
            'calc-modify-rename':
                begin
                    A.Get(1);
                    A.CalcFields(Bin);
                    A.Modify();
                    A.Rename(21);
                    Id := 21;
                end;
            'insert-rename':
                begin
                    NewRow(A, 20);
                    A.Rename(21);
                    Id := 21;
                end;
            'transfer-unread-insert':
                begin
                    O.Get(1);
                    A.TransferFields(O);
                    A.Id := 20;
                    A.Insert();
                    Id := 20;
                end;
            'insert-othermodify-other':
                begin
                    NewRow(A, 20);
                    O.Get(20);
                    WriteBin(O, 'wxyz');
                    O.Modify();
                    Id := 20;
                end;
            'unread-otherrow':
                begin
                    O.Id := 30;
                    WriteBin(O, 'wxyz');
                    O.Insert();
                    A.Get(1);
                    Id := 30;
                end;
            else
                Error('unknown: %1', State);
        end;
        ObsAgainst(State, A, Id);
    end;

    // CLAIM: after a successful Insert or Modify of a Blob the variable holds, that Blob equals the stored row both unread and loaded.
    [Test]
    procedure Blob_AfterInsertOrModifyWithContent_EqualsUnreadAndLoadedRow()
    begin
        ObsState('insert');
        ObsState('insert-modify');
        ObsState('insert-modify-true');
        ObsState('calc-modify');
        ObsState('refinsert-settable');
        ObsState('calc-refmodify-settable');
        ObsState('insert-othermodify');
        Observer.Expect('insert', 'false|true / false|true row=3 var=true');
        Observer.Expect('insert-modify', 'false|true / false|true row=3 var=true');
        Observer.Expect('insert-modify-true', 'false|true / false|true row=3 var=true');
        Observer.Expect('calc-modify', 'false|true / false|true row=3 var=true');
        Observer.Expect('refinsert-settable', 'false|true / false|true row=3 var=true');
        Observer.Expect('calc-refmodify-settable', 'false|true / false|true row=3 var=true');
        Observer.Expect('insert-othermodify', 'false|true / false|true row=3 var=true');
        Observer.Verify();
    end;

    // CLAIM: a record assignment or a TransferFields of a loaded Blob followed by Insert, and a temporary Insert or Modify, give the same.
    [Test]
    procedure Blob_CopiedOrTemporaryAndSaved_EqualsUnreadAndLoadedRow()
    begin
        ObsState('insert-copy');
        ObsState('transfer-loaded-insert');
        ObsState('temp-insert');
        ObsState('temp-insert-modify');
        Observer.Expect('insert-copy', 'false|true / false|true row=3 var=true');
        Observer.Expect('transfer-loaded-insert', 'false|true / false|true row=3 var=true');
        Observer.Expect('temp-insert', 'false|true / false|true row=3 var=true');
        Observer.Expect('temp-insert-modify', 'false|true / false|true row=3 var=true');
        Observer.Verify();
    end;

    // CLAIM: a Blob written after the save, not saved because Insert or Modify failed, or saved through another variable or a RecordRef
    // copy of the variable, differs from the unread row and equals the loaded row of the same content.
    [Test]
    procedure Blob_WrittenOrLoadedButNotSavedByTheVariable_EqualsOnlyTheLoadedRow()
    begin
        ObsState('insert-write');
        ObsState('insert-failed');
        ObsState('modify-failed');
        ObsState('refinsert-source');
        ObsState('copyinsert-source');
        ObsState('temp-write');
        Observer.Expect('insert-write', 'true|false / false|true row=3 var=true');
        Observer.Expect('insert-failed', 'true|false / false|true row=3 var=true');
        Observer.Expect('modify-failed', 'true|false / false|true row=3 var=true');
        Observer.Expect('refinsert-source', 'true|false / false|true row=3 var=true');
        Observer.Expect('copyinsert-source', 'true|false / false|true row=3 var=true');
        Observer.Expect('temp-write', 'true|false / false|true row=3 var=true');
        Observer.Verify();
    end;

    // CLAIM: CalcFields, also after an Insert, and a copy of a loaded Blob that is not saved, equal only the loaded row.
    [Test]
    procedure Blob_CalculatedOrCopiedWithoutSave_EqualsOnlyTheLoadedRow()
    begin
        ObsState('calc');
        ObsState('insert-calc');
        ObsState('calc-copy');
        ObsState('transfer-loaded');
        Observer.Expect('calc', 'true|false / false|true row=3 var=true');
        Observer.Expect('insert-calc', 'true|false / false|true row=3 var=true');
        Observer.Expect('calc-copy', 'true|false / false|true row=3 var=true');
        Observer.Expect('transfer-loaded', 'true|false / false|true row=3 var=true');
        Observer.Verify();
    end;

    // CLAIM: Modify of a record whose Blob was never loaded leaves it unloaded, and Rename leaves a read record's Blob unloaded even
    // after CalcFields.
    [Test]
    procedure Blob_AfterModifyUnloadedOrRenameOfAReadRecord_EqualsOnlyTheUnreadRow()
    begin
        ObsState('get-modify');
        ObsState('get-rename');
        ObsState('calc-rename');
        ObsState('calc-modify-rename');
        Observer.Expect('get-modify', 'false|true / true|false row=3 var=true');
        Observer.Expect('get-rename', 'false|true / true|false row=3 var=true');
        Observer.Expect('calc-rename', 'false|true / true|false row=3 var=true');
        Observer.Expect('calc-modify-rename', 'false|true / true|false row=3 var=true');
        Observer.Verify();
    end;

    // CLAIM: Rename of the variable that inserted the row empties the variable's Blob, the stored row keeps its content.
    [Test]
    procedure Blob_AfterInsertThenRename_VariableIsEmptyAndDiffersFromBothReads()
    begin
        ObsState('insert-rename');
        Observer.Expect('insert-rename', 'true|false / true|false row=3 var=false');
        Observer.Verify();
    end;

    // CLAIM: TransferFields from a record whose Blob was not loaded carries no content, so Insert stores an empty Blob.
    [Test]
    procedure Blob_TransferFieldsFromUnloadedThenInsert_StoresAnEmptyBlob()
    begin
        ObsState('transfer-unread-insert');
        Observer.Expect('transfer-unread-insert', 'false|true / false|true row=0 var=false');
        Observer.Verify();
    end;

    // CLAIM: a saved Blob still equals the unread row after another variable stored other content there; so does an unread Blob
    // against another row with other content.
    [Test]
    procedure Blob_SavedOrUnread_AgainstUnreadRowWithOtherContent_IsEqual()
    begin
        ObsState('insert-othermodify-other');
        ObsState('unread-otherrow');
        Observer.Expect('insert-othermodify-other', 'false|true / true|false row=4 var=true');
        Observer.Expect('unread-otherrow', 'false|true / true|false row=4 var=true');
        Observer.Verify();
    end;
}
