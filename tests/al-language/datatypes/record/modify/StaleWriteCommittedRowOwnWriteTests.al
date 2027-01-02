// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// Fixtures used: Assert (codeunit 60021); tables 94120 to 94122 and codeunit 94123 "LT SW Cells" of StaleWriteCommittedRowObjects.al; table "Company Information"
// Area: a write through a record variable B that read a COMMITTED row, after another writer changed that row, when a Modify that changes
//   nothing ran in the same transaction. StaleWriteCommittedRowTests.al measures the same write without such a Modify.
// Axes: what runs between the read of B and the other write (or before the read); who makes the other write (another variable, or a RecordRef
//   made from B); how B writes (Modify, RecordRef.Modify, Delete, Rename); how B read the row; a table without code, with an OnModify trigger,
//   with a modify subscriber, and "Company Information" (base application; what its own OnModify does is not asserted here).
// Every cell runs in one transaction that asserterror rolls back; in the ModifySameCommit cells a Commit ends the first transaction before
//   the other write. The value is the error code of a refused write, or what is stored after an accepted one. A flag set right before
//   the write through B shows that the refused statement is that write, and not an earlier one.
// No TestPermissions property: the codeunit runs on the page runner on every version.
// Probe: al-runner issue 6924. Results: measured on 27.5, 28.5 and 29.0, the same on all three.
//   Accepted: B itself called Modify before the other write, with or without a changed field, also when a Commit follows that Modify; or the
//   transaction wrote the table before B read the row, also when that write changed nothing or went to another row.
//   Refused: the unchanged Modify went through a RecordRef made from B, a copy of B or another variable, after B's read.
// BC versions: 27+

codeunit 92241 "LT SWO Own Write Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cells: Codeunit "LT SW Cells";
        WriteThroughBReached: Boolean;

    local procedure RowCell(Read: Text; Own: Text; Other: Text; Write: Text): Text
    var
        A: Record "LT SW Row";
        B: Record "LT SW Row";
        OtherRef: RecordRef;
        WriteRef: RecordRef;
    begin
        Cells.Seed();
        WriteThroughBReached := false;
        asserterror
        begin
            if Own in ['BeforeReadSame', 'BeforeReadOtherRowSame'] then
                OwnStep(B, Own);
            ReadRow(B, Read);
            if not (Own in ['BeforeReadSame', 'BeforeReadOtherRowSame']) then
                OwnStep(B, Own);
            if Other = 'Ref' then begin
                OtherRef.GetTable(B);
                AddToN(OtherRef, 1);
            end else begin
                A.Get('A');
                A.N += 1;
                A.Modify();
            end;
            WriteThroughBReached := true;
            case Write of
                'Modify':
                    begin
                        B.N += 10;
                        B.Modify();
                    end;
                'RefModify':
                    begin
                        WriteRef.GetTable(B);
                        AddToN(WriteRef, 10);
                    end;
                'Delete':
                    B.Delete();
                'Rename':
                    B.Rename('Z');
            end;
            Error(StoredRow());
        end;
        exit(Outcome());
    end;

    local procedure ReadRow(var B: Record "LT SW Row"; Read: Text)
    var
        Seen: Record "LT SW Row";
    begin
        case Read of
            'get':
                B.Get('A');
            'findfirst':
                B.FindFirst();
            'findlast':
                begin
                    B.SetRange(PK, 'A');
                    B.FindLast();
                end;
            'findset':
                B.FindSet();
            'systemid':
                begin
                    Seen.Get('A');
                    B.GetBySystemId(Seen.SystemId);
                end;
        end;
    end;

    local procedure OwnStep(var B: Record "LT SW Row"; Own: Text)
    var
        C: Record "LT SW Row";
        OwnRef: RecordRef;
    begin
        case Own of
            'None':
                ;
            'ModifySame':
                B.Modify();
            'ModifyTrueSame':
                B.Modify(true);
            'AssignSame':
                begin
                    B.N := B.N;
                    B.Modify();
                end;
            'RefModifySame':
                begin
                    OwnRef.GetTable(B);
                    OwnRef.Modify();
                end;
            'ModifyChanged':
                begin
                    B.N += 5;
                    B.Modify();
                end;
            'CopyModifySame':
                begin
                    C := B;
                    C.Modify();
                end;
            'OtherVarSame':
                begin
                    C.Get('A');
                    C.Modify();
                end;
            'OtherRowSame':
                begin
                    C.Get('B');
                    C.Modify();
                end;
            'OtherRowChanged':
                begin
                    C.Get('B');
                    C.N += 1;
                    C.Modify();
                end;
            'ModifySameReadAgain':
                begin
                    B.Modify();
                    B.Get('A');
                end;
            'ModifySameCommit':
                begin
                    B.Modify();
                    Commit();
                end;
            'BeforeReadSame':
                begin
                    C.Get('A');
                    C.Modify();
                end;
            'BeforeReadOtherRowSame':
                begin
                    C.Get('B');
                    C.Modify();
                end;
        end;
    end;

    local procedure AddToN(var Ref: RecordRef; Add: Integer)
    var
        F: FieldRef;
        V: Integer;
    begin
        F := Ref.Field(2);
        V := F.Value();
        F.Value := V + Add;
        Ref.Modify(true);
    end;

    local procedure StoredRow(): Text
    var
        Stored: Record "LT SW Row";
    begin
        if Stored.Get('A') then
            exit(StrSubstNo('N=%1', Stored.N));
        if Stored.Get('Z') then
            exit(StrSubstNo('Z N=%1', Stored.N));
        exit('gone');
    end;

    local procedure TrigCell(Own: Text): Text
    var
        B: Record "LT SW Trig";
        Stored: Record "LT SW Trig";
        OtherRef: RecordRef;
        WriteRef: RecordRef;
    begin
        Cells.Seed();
        WriteThroughBReached := false;
        asserterror
        begin
            B.Get('A');
            if Own <> 'None' then
                B.Modify(Own = 'ModifyTrueSame');
            OtherRef.GetTable(B);
            AddToN(OtherRef, 1);
            WriteRef.GetTable(B);
            WriteThroughBReached := true;
            AddToN(WriteRef, 10);
            Stored.Get('A');
            Error('N=%1', Stored.N);
        end;
        exit(Outcome());
    end;

    local procedure SubCell(Own: Text): Text
    var
        B: Record "LT SW Sub";
        Stored: Record "LT SW Sub";
        OtherRef: RecordRef;
        WriteRef: RecordRef;
    begin
        Cells.Seed();
        WriteThroughBReached := false;
        asserterror
        begin
            B.Get('A');
            if Own <> 'None' then
                B.Modify(Own = 'ModifyTrueSame');
            OtherRef.GetTable(B);
            AddToN(OtherRef, 1);
            WriteRef.GetTable(B);
            WriteThroughBReached := true;
            AddToN(WriteRef, 10);
            Stored.Get('A');
            Error('N=%1', Stored.N);
        end;
        exit(Outcome());
    end;

    local procedure CompanyCell(Own: Text): Text
    var
        B: Record "Company Information";
        Stored: Record "Company Information";
        OtherRef: RecordRef;
        WriteRef: RecordRef;
    begin
        // The row exists and is committed in the test company; asserterror rolls back every change.
        WriteThroughBReached := false;
        asserterror
        begin
            B.Get();
            if Own <> 'None' then
                B.Modify(Own = 'ModifyTrueSame');
            OtherRef.GetTable(B);
            OtherRef.Field(B.FieldNo("Name 2")).Value := 'first';
            OtherRef.Modify(true);
            WriteRef.GetTable(B);
            WriteRef.Field(B.FieldNo("Name 2")).Value := 'second';
            WriteThroughBReached := true;
            WriteRef.Modify(true);
            Stored.Get();
            Error('Name 2=%1', Stored."Name 2");
        end;
        exit(Outcome());
    end;

    local procedure Outcome(): Text
    begin
        // WriteThroughBReached keeps its value through asserterror: a RecordChanged raised by an earlier statement gives another text.
        if GetLastErrorCode() = 'DB:RecordChanged' then begin
            if not WriteThroughBReached then
                exit('DB:RecordChanged before the write through B');
            exit(GetLastErrorCode());
        end;
        exit(GetLastErrorText());
    end;

    [Test]
    procedure Row_None_Var_Modify_Refused()
    begin
        // CLAIM: B reads by Get; between: nothing; then another variable changes the row by Get and Modify; then B changes N and calls Modify(): B's write raises DB:RecordChanged (control of this matrix: same steps as Source_Get_RaisesRecordChanged in codeunit 94124).
        Assert.AreEqual('DB:RecordChanged', RowCell('get', 'None', 'Var', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_None_Var_RefModify_Refused()
    begin
        // CLAIM: B reads by Get; between: nothing; then another variable changes the row by Get and Modify; then a RecordRef made from B by GetTable changes N and calls Modify(true): B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', RowCell('get', 'None', 'Var', 'RefModify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_None_Ref_Modify_Refused()
    begin
        // CLAIM: B reads by Get; between: nothing; then a RecordRef made from B by GetTable changes the row by Modify(true); then B changes N and calls Modify(): B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', RowCell('get', 'None', 'Ref', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_None_Ref_RefModify_Refused()
    begin
        // CLAIM: B reads by Get; between: nothing; then a RecordRef made from B by GetTable changes the row by Modify(true); then a RecordRef made from B by GetTable changes N and calls Modify(true): B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', RowCell('get', 'None', 'Ref', 'RefModify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_ModifySame_Var_Modify_Accepted()
    begin
        // CLAIM: B reads by Get; between: B calls Modify() with no field changed; then another variable changes the row by Get and Modify; then B changes N and calls Modify(): B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', RowCell('get', 'ModifySame', 'Var', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_ModifySame_Var_RefModify_Accepted()
    begin
        // CLAIM: B reads by Get; between: B calls Modify() with no field changed; then another variable changes the row by Get and Modify; then a RecordRef made from B by GetTable changes N and calls Modify(true): B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', RowCell('get', 'ModifySame', 'Var', 'RefModify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_ModifySame_Var_Delete_Accepted()
    begin
        // CLAIM: B reads by Get; between: B calls Modify() with no field changed; then another variable changes the row by Get and Modify; then B calls Delete(): B's write is accepted, stored: gone.
        Assert.AreEqual('gone', RowCell('get', 'ModifySame', 'Var', 'Delete'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_ModifySame_Var_Rename_Accepted()
    begin
        // CLAIM: B reads by Get; between: B calls Modify() with no field changed; then another variable changes the row by Get and Modify; then B calls Rename: B's write is accepted, stored: Z N=1.
        Assert.AreEqual('Z N=1', RowCell('get', 'ModifySame', 'Var', 'Rename'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_ModifySame_Ref_Modify_Accepted()
    begin
        // CLAIM: B reads by Get; between: B calls Modify() with no field changed; then a RecordRef made from B by GetTable changes the row by Modify(true); then B changes N and calls Modify(): B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', RowCell('get', 'ModifySame', 'Ref', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_ModifySame_Ref_RefModify_Accepted()
    begin
        // CLAIM: B reads by Get; between: B calls Modify() with no field changed; then a RecordRef made from B by GetTable changes the row by Modify(true); then a RecordRef made from B by GetTable changes N and calls Modify(true): B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', RowCell('get', 'ModifySame', 'Ref', 'RefModify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_ModifySame_Ref_Delete_Accepted()
    begin
        // CLAIM: B reads by Get; between: B calls Modify() with no field changed; then a RecordRef made from B by GetTable changes the row by Modify(true); then B calls Delete(): B's write is accepted, stored: gone.
        Assert.AreEqual('gone', RowCell('get', 'ModifySame', 'Ref', 'Delete'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_ModifySame_Ref_Rename_Accepted()
    begin
        // CLAIM: B reads by Get; between: B calls Modify() with no field changed; then a RecordRef made from B by GetTable changes the row by Modify(true); then B calls Rename: B's write is accepted, stored: Z N=1.
        Assert.AreEqual('Z N=1', RowCell('get', 'ModifySame', 'Ref', 'Rename'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_ModifyTrueSame_Var_Modify_Accepted()
    begin
        // CLAIM: B reads by Get; between: B calls Modify(true) with no field changed; then another variable changes the row by Get and Modify; then B changes N and calls Modify(): B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', RowCell('get', 'ModifyTrueSame', 'Var', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_ModifyTrueSame_Var_RefModify_Accepted()
    begin
        // CLAIM: B reads by Get; between: B calls Modify(true) with no field changed; then another variable changes the row by Get and Modify; then a RecordRef made from B by GetTable changes N and calls Modify(true): B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', RowCell('get', 'ModifyTrueSame', 'Var', 'RefModify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_ModifyTrueSame_Var_Delete_Accepted()
    begin
        // CLAIM: B reads by Get; between: B calls Modify(true) with no field changed; then another variable changes the row by Get and Modify; then B calls Delete(): B's write is accepted, stored: gone.
        Assert.AreEqual('gone', RowCell('get', 'ModifyTrueSame', 'Var', 'Delete'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_ModifyTrueSame_Var_Rename_Accepted()
    begin
        // CLAIM: B reads by Get; between: B calls Modify(true) with no field changed; then another variable changes the row by Get and Modify; then B calls Rename: B's write is accepted, stored: Z N=1.
        Assert.AreEqual('Z N=1', RowCell('get', 'ModifyTrueSame', 'Var', 'Rename'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_ModifyTrueSame_Ref_Modify_Accepted()
    begin
        // CLAIM: B reads by Get; between: B calls Modify(true) with no field changed; then a RecordRef made from B by GetTable changes the row by Modify(true); then B changes N and calls Modify(): B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', RowCell('get', 'ModifyTrueSame', 'Ref', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_ModifyTrueSame_Ref_RefModify_Accepted()
    begin
        // CLAIM: B reads by Get; between: B calls Modify(true) with no field changed; then a RecordRef made from B by GetTable changes the row by Modify(true); then a RecordRef made from B by GetTable changes N and calls Modify(true): B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', RowCell('get', 'ModifyTrueSame', 'Ref', 'RefModify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_ModifyTrueSame_Ref_Delete_Accepted()
    begin
        // CLAIM: B reads by Get; between: B calls Modify(true) with no field changed; then a RecordRef made from B by GetTable changes the row by Modify(true); then B calls Delete(): B's write is accepted, stored: gone.
        Assert.AreEqual('gone', RowCell('get', 'ModifyTrueSame', 'Ref', 'Delete'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_ModifyTrueSame_Ref_Rename_Accepted()
    begin
        // CLAIM: B reads by Get; between: B calls Modify(true) with no field changed; then a RecordRef made from B by GetTable changes the row by Modify(true); then B calls Rename: B's write is accepted, stored: Z N=1.
        Assert.AreEqual('Z N=1', RowCell('get', 'ModifyTrueSame', 'Ref', 'Rename'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_AssignSame_Var_Modify_Accepted()
    begin
        // CLAIM: B reads by Get; between: B assigns a field its own value and calls Modify(); then another variable changes the row by Get and Modify; then B changes N and calls Modify(): B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', RowCell('get', 'AssignSame', 'Var', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_AssignSame_Var_RefModify_Accepted()
    begin
        // CLAIM: B reads by Get; between: B assigns a field its own value and calls Modify(); then another variable changes the row by Get and Modify; then a RecordRef made from B by GetTable changes N and calls Modify(true): B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', RowCell('get', 'AssignSame', 'Var', 'RefModify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_AssignSame_Ref_Modify_Accepted()
    begin
        // CLAIM: B reads by Get; between: B assigns a field its own value and calls Modify(); then a RecordRef made from B by GetTable changes the row by Modify(true); then B changes N and calls Modify(): B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', RowCell('get', 'AssignSame', 'Ref', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_AssignSame_Ref_RefModify_Accepted()
    begin
        // CLAIM: B reads by Get; between: B assigns a field its own value and calls Modify(); then a RecordRef made from B by GetTable changes the row by Modify(true); then a RecordRef made from B by GetTable changes N and calls Modify(true): B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', RowCell('get', 'AssignSame', 'Ref', 'RefModify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_RefModifySame_Var_Modify_Refused()
    begin
        // CLAIM: B reads by Get; between: a RecordRef made from B by GetTable calls Modify() with no field changed; then another variable changes the row by Get and Modify; then B changes N and calls Modify(): B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', RowCell('get', 'RefModifySame', 'Var', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_RefModifySame_Var_RefModify_Refused()
    begin
        // CLAIM: B reads by Get; between: a RecordRef made from B by GetTable calls Modify() with no field changed; then another variable changes the row by Get and Modify; then a RecordRef made from B by GetTable changes N and calls Modify(true): B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', RowCell('get', 'RefModifySame', 'Var', 'RefModify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_RefModifySame_Var_Delete_Refused()
    begin
        // CLAIM: B reads by Get; between: a RecordRef made from B by GetTable calls Modify() with no field changed; then another variable changes the row by Get and Modify; then B calls Delete(): B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', RowCell('get', 'RefModifySame', 'Var', 'Delete'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_RefModifySame_Var_Rename_Refused()
    begin
        // CLAIM: B reads by Get; between: a RecordRef made from B by GetTable calls Modify() with no field changed; then another variable changes the row by Get and Modify; then B calls Rename: B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', RowCell('get', 'RefModifySame', 'Var', 'Rename'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_RefModifySame_Ref_Modify_Refused()
    begin
        // CLAIM: B reads by Get; between: a RecordRef made from B by GetTable calls Modify() with no field changed; then a RecordRef made from B by GetTable changes the row by Modify(true); then B changes N and calls Modify(): B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', RowCell('get', 'RefModifySame', 'Ref', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_RefModifySame_Ref_RefModify_Refused()
    begin
        // CLAIM: B reads by Get; between: a RecordRef made from B by GetTable calls Modify() with no field changed; then a RecordRef made from B by GetTable changes the row by Modify(true); then a RecordRef made from B by GetTable changes N and calls Modify(true): B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', RowCell('get', 'RefModifySame', 'Ref', 'RefModify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_RefModifySame_Ref_Delete_Refused()
    begin
        // CLAIM: B reads by Get; between: a RecordRef made from B by GetTable calls Modify() with no field changed; then a RecordRef made from B by GetTable changes the row by Modify(true); then B calls Delete(): B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', RowCell('get', 'RefModifySame', 'Ref', 'Delete'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_RefModifySame_Ref_Rename_Refused()
    begin
        // CLAIM: B reads by Get; between: a RecordRef made from B by GetTable calls Modify() with no field changed; then a RecordRef made from B by GetTable changes the row by Modify(true); then B calls Rename: B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', RowCell('get', 'RefModifySame', 'Ref', 'Rename'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_ModifyChanged_Var_Modify_Accepted()
    begin
        // CLAIM: B reads by Get; between: B changes N and calls Modify(); then another variable changes the row by Get and Modify; then B changes N and calls Modify(): B's write is accepted, stored: N=16.
        Assert.AreEqual('N=16', RowCell('get', 'ModifyChanged', 'Var', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_ModifyChanged_Var_RefModify_Accepted()
    begin
        // CLAIM: B reads by Get; between: B changes N and calls Modify(); then another variable changes the row by Get and Modify; then a RecordRef made from B by GetTable changes N and calls Modify(true): B's write is accepted, stored: N=16.
        Assert.AreEqual('N=16', RowCell('get', 'ModifyChanged', 'Var', 'RefModify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_ModifyChanged_Ref_Modify_Accepted()
    begin
        // CLAIM: B reads by Get; between: B changes N and calls Modify(); then a RecordRef made from B by GetTable changes the row by Modify(true); then B changes N and calls Modify(): B's write is accepted, stored: N=16.
        Assert.AreEqual('N=16', RowCell('get', 'ModifyChanged', 'Ref', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_ModifyChanged_Ref_RefModify_Accepted()
    begin
        // CLAIM: B reads by Get; between: B changes N and calls Modify(); then a RecordRef made from B by GetTable changes the row by Modify(true); then a RecordRef made from B by GetTable changes N and calls Modify(true): B's write is accepted, stored: N=16.
        Assert.AreEqual('N=16', RowCell('get', 'ModifyChanged', 'Ref', 'RefModify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_CopyModifySame_Var_Modify_Refused()
    begin
        // CLAIM: B reads by Get; between: C := B, then C calls Modify() with no field changed; then another variable changes the row by Get and Modify; then B changes N and calls Modify(): B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', RowCell('get', 'CopyModifySame', 'Var', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_CopyModifySame_Var_RefModify_Refused()
    begin
        // CLAIM: B reads by Get; between: C := B, then C calls Modify() with no field changed; then another variable changes the row by Get and Modify; then a RecordRef made from B by GetTable changes N and calls Modify(true): B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', RowCell('get', 'CopyModifySame', 'Var', 'RefModify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_CopyModifySame_Ref_Modify_Refused()
    begin
        // CLAIM: B reads by Get; between: C := B, then C calls Modify() with no field changed; then a RecordRef made from B by GetTable changes the row by Modify(true); then B changes N and calls Modify(): B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', RowCell('get', 'CopyModifySame', 'Ref', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_CopyModifySame_Ref_RefModify_Refused()
    begin
        // CLAIM: B reads by Get; between: C := B, then C calls Modify() with no field changed; then a RecordRef made from B by GetTable changes the row by Modify(true); then a RecordRef made from B by GetTable changes N and calls Modify(true): B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', RowCell('get', 'CopyModifySame', 'Ref', 'RefModify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_OtherVarSame_Var_Modify_Refused()
    begin
        // CLAIM: B reads by Get; between: C reads the row by Get and calls Modify() with no field changed; then another variable changes the row by Get and Modify; then B changes N and calls Modify(): B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', RowCell('get', 'OtherVarSame', 'Var', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_OtherVarSame_Var_RefModify_Refused()
    begin
        // CLAIM: B reads by Get; between: C reads the row by Get and calls Modify() with no field changed; then another variable changes the row by Get and Modify; then a RecordRef made from B by GetTable changes N and calls Modify(true): B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', RowCell('get', 'OtherVarSame', 'Var', 'RefModify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_OtherVarSame_Ref_Modify_Refused()
    begin
        // CLAIM: B reads by Get; between: C reads the row by Get and calls Modify() with no field changed; then a RecordRef made from B by GetTable changes the row by Modify(true); then B changes N and calls Modify(): B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', RowCell('get', 'OtherVarSame', 'Ref', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_OtherVarSame_Ref_RefModify_Refused()
    begin
        // CLAIM: B reads by Get; between: C reads the row by Get and calls Modify() with no field changed; then a RecordRef made from B by GetTable changes the row by Modify(true); then a RecordRef made from B by GetTable changes N and calls Modify(true): B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', RowCell('get', 'OtherVarSame', 'Ref', 'RefModify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_OtherRowSame_Var_Modify_Refused()
    begin
        // CLAIM: B reads by Get; between: C reads another row of the table and calls Modify() with no field changed; then another variable changes the row by Get and Modify; then B changes N and calls Modify(): B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', RowCell('get', 'OtherRowSame', 'Var', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_OtherRowSame_Var_RefModify_Refused()
    begin
        // CLAIM: B reads by Get; between: C reads another row of the table and calls Modify() with no field changed; then another variable changes the row by Get and Modify; then a RecordRef made from B by GetTable changes N and calls Modify(true): B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', RowCell('get', 'OtherRowSame', 'Var', 'RefModify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_OtherRowSame_Ref_Modify_Refused()
    begin
        // CLAIM: B reads by Get; between: C reads another row of the table and calls Modify() with no field changed; then a RecordRef made from B by GetTable changes the row by Modify(true); then B changes N and calls Modify(): B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', RowCell('get', 'OtherRowSame', 'Ref', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_OtherRowSame_Ref_RefModify_Refused()
    begin
        // CLAIM: B reads by Get; between: C reads another row of the table and calls Modify() with no field changed; then a RecordRef made from B by GetTable changes the row by Modify(true); then a RecordRef made from B by GetTable changes N and calls Modify(true): B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', RowCell('get', 'OtherRowSame', 'Ref', 'RefModify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_OtherRowChanged_Var_Modify_Refused()
    begin
        // CLAIM: B reads by Get; between: C changes another row of the table; then another variable changes the row by Get and Modify; then B changes N and calls Modify(): B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', RowCell('get', 'OtherRowChanged', 'Var', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_OtherRowChanged_Var_RefModify_Refused()
    begin
        // CLAIM: B reads by Get; between: C changes another row of the table; then another variable changes the row by Get and Modify; then a RecordRef made from B by GetTable changes N and calls Modify(true): B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', RowCell('get', 'OtherRowChanged', 'Var', 'RefModify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_OtherRowChanged_Ref_Modify_Refused()
    begin
        // CLAIM: B reads by Get; between: C changes another row of the table; then a RecordRef made from B by GetTable changes the row by Modify(true); then B changes N and calls Modify(): B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', RowCell('get', 'OtherRowChanged', 'Ref', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_OtherRowChanged_Ref_RefModify_Refused()
    begin
        // CLAIM: B reads by Get; between: C changes another row of the table; then a RecordRef made from B by GetTable changes the row by Modify(true); then a RecordRef made from B by GetTable changes N and calls Modify(true): B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', RowCell('get', 'OtherRowChanged', 'Ref', 'RefModify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_ModifySameReadAgain_Var_Modify_Accepted()
    begin
        // CLAIM: B reads by Get; between: B calls Modify() with no field changed and reads the row again by Get; then another variable changes the row by Get and Modify; then B changes N and calls Modify(): B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', RowCell('get', 'ModifySameReadAgain', 'Var', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_ModifySameReadAgain_Var_RefModify_Accepted()
    begin
        // CLAIM: B reads by Get; between: B calls Modify() with no field changed and reads the row again by Get; then another variable changes the row by Get and Modify; then a RecordRef made from B by GetTable changes N and calls Modify(true): B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', RowCell('get', 'ModifySameReadAgain', 'Var', 'RefModify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_ModifySameReadAgain_Ref_Modify_Accepted()
    begin
        // CLAIM: B reads by Get; between: B calls Modify() with no field changed and reads the row again by Get; then a RecordRef made from B by GetTable changes the row by Modify(true); then B changes N and calls Modify(): B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', RowCell('get', 'ModifySameReadAgain', 'Ref', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_ModifySameReadAgain_Ref_RefModify_Accepted()
    begin
        // CLAIM: B reads by Get; between: B calls Modify() with no field changed and reads the row again by Get; then a RecordRef made from B by GetTable changes the row by Modify(true); then a RecordRef made from B by GetTable changes N and calls Modify(true): B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', RowCell('get', 'ModifySameReadAgain', 'Ref', 'RefModify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_ModifySameCommit_Var_Modify_Accepted()
    begin
        // CLAIM: B reads by Get; between: B calls Modify() with no field changed, then Commit; then another variable changes the row by Get and Modify; then B changes N and calls Modify(): B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', RowCell('get', 'ModifySameCommit', 'Var', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_ModifySameCommit_Var_RefModify_Accepted()
    begin
        // CLAIM: B reads by Get; between: B calls Modify() with no field changed, then Commit; then another variable changes the row by Get and Modify; then a RecordRef made from B by GetTable changes N and calls Modify(true): B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', RowCell('get', 'ModifySameCommit', 'Var', 'RefModify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_ModifySameCommit_Ref_Modify_Accepted()
    begin
        // CLAIM: B reads by Get; between: B calls Modify() with no field changed, then Commit; then a RecordRef made from B by GetTable changes the row by Modify(true); then B changes N and calls Modify(): B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', RowCell('get', 'ModifySameCommit', 'Ref', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_ModifySameCommit_Ref_RefModify_Accepted()
    begin
        // CLAIM: B reads by Get; between: B calls Modify() with no field changed, then Commit; then a RecordRef made from B by GetTable changes the row by Modify(true); then a RecordRef made from B by GetTable changes N and calls Modify(true): B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', RowCell('get', 'ModifySameCommit', 'Ref', 'RefModify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_BeforeReadSame_Var_Modify_Accepted()
    begin
        // CLAIM: B reads by Get; between: before the read of B, C reads the row by Get and calls Modify() with no field changed; then another variable changes the row by Get and Modify; then B changes N and calls Modify(): B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', RowCell('get', 'BeforeReadSame', 'Var', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_BeforeReadSame_Var_RefModify_Accepted()
    begin
        // CLAIM: B reads by Get; between: before the read of B, C reads the row by Get and calls Modify() with no field changed; then another variable changes the row by Get and Modify; then a RecordRef made from B by GetTable changes N and calls Modify(true): B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', RowCell('get', 'BeforeReadSame', 'Var', 'RefModify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_BeforeReadSame_Var_Delete_Accepted()
    begin
        // CLAIM: B reads by Get; between: before the read of B, C reads the row by Get and calls Modify() with no field changed; then another variable changes the row by Get and Modify; then B calls Delete(): B's write is accepted, stored: gone.
        Assert.AreEqual('gone', RowCell('get', 'BeforeReadSame', 'Var', 'Delete'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_BeforeReadSame_Var_Rename_Accepted()
    begin
        // CLAIM: B reads by Get; between: before the read of B, C reads the row by Get and calls Modify() with no field changed; then another variable changes the row by Get and Modify; then B calls Rename: B's write is accepted, stored: Z N=1.
        Assert.AreEqual('Z N=1', RowCell('get', 'BeforeReadSame', 'Var', 'Rename'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_BeforeReadSame_Ref_Modify_Accepted()
    begin
        // CLAIM: B reads by Get; between: before the read of B, C reads the row by Get and calls Modify() with no field changed; then a RecordRef made from B by GetTable changes the row by Modify(true); then B changes N and calls Modify(): B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', RowCell('get', 'BeforeReadSame', 'Ref', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_BeforeReadSame_Ref_RefModify_Accepted()
    begin
        // CLAIM: B reads by Get; between: before the read of B, C reads the row by Get and calls Modify() with no field changed; then a RecordRef made from B by GetTable changes the row by Modify(true); then a RecordRef made from B by GetTable changes N and calls Modify(true): B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', RowCell('get', 'BeforeReadSame', 'Ref', 'RefModify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_BeforeReadSame_Ref_Delete_Accepted()
    begin
        // CLAIM: B reads by Get; between: before the read of B, C reads the row by Get and calls Modify() with no field changed; then a RecordRef made from B by GetTable changes the row by Modify(true); then B calls Delete(): B's write is accepted, stored: gone.
        Assert.AreEqual('gone', RowCell('get', 'BeforeReadSame', 'Ref', 'Delete'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_BeforeReadSame_Ref_Rename_Accepted()
    begin
        // CLAIM: B reads by Get; between: before the read of B, C reads the row by Get and calls Modify() with no field changed; then a RecordRef made from B by GetTable changes the row by Modify(true); then B calls Rename: B's write is accepted, stored: Z N=1.
        Assert.AreEqual('Z N=1', RowCell('get', 'BeforeReadSame', 'Ref', 'Rename'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_BeforeReadOtherRowSame_Var_Modify_Accepted()
    begin
        // CLAIM: B reads by Get; between: before the read of B, C reads another row and calls Modify() with no field changed; then another variable changes the row by Get and Modify; then B changes N and calls Modify(): B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', RowCell('get', 'BeforeReadOtherRowSame', 'Var', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_BeforeReadOtherRowSame_Var_RefModify_Accepted()
    begin
        // CLAIM: B reads by Get; between: before the read of B, C reads another row and calls Modify() with no field changed; then another variable changes the row by Get and Modify; then a RecordRef made from B by GetTable changes N and calls Modify(true): B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', RowCell('get', 'BeforeReadOtherRowSame', 'Var', 'RefModify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_BeforeReadOtherRowSame_Ref_Modify_Accepted()
    begin
        // CLAIM: B reads by Get; between: before the read of B, C reads another row and calls Modify() with no field changed; then a RecordRef made from B by GetTable changes the row by Modify(true); then B changes N and calls Modify(): B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', RowCell('get', 'BeforeReadOtherRowSame', 'Ref', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_BeforeReadOtherRowSame_Ref_RefModify_Accepted()
    begin
        // CLAIM: B reads by Get; between: before the read of B, C reads another row and calls Modify() with no field changed; then a RecordRef made from B by GetTable changes the row by Modify(true); then a RecordRef made from B by GetTable changes N and calls Modify(true): B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', RowCell('get', 'BeforeReadOtherRowSame', 'Ref', 'RefModify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_FindFirst_None_Ref_Modify_Refused()
    begin
        // CLAIM: B reads by FindFirst; between: nothing; then a RecordRef made from B changes the row; then B changes N and calls Modify(): B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', RowCell('findfirst', 'None', 'Ref', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_FindFirst_ModifySame_Ref_Modify_Accepted()
    begin
        // CLAIM: B reads by FindFirst; between: B calls Modify() with no field changed; then a RecordRef made from B changes the row; then B changes N and calls Modify(): B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', RowCell('findfirst', 'ModifySame', 'Ref', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_FindLast_None_Ref_Modify_Refused()
    begin
        // CLAIM: B reads by FindLast with a filter; between: nothing; then a RecordRef made from B changes the row; then B changes N and calls Modify(): B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', RowCell('findlast', 'None', 'Ref', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_FindLast_ModifySame_Ref_Modify_Accepted()
    begin
        // CLAIM: B reads by FindLast with a filter; between: B calls Modify() with no field changed; then a RecordRef made from B changes the row; then B changes N and calls Modify(): B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', RowCell('findlast', 'ModifySame', 'Ref', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_FindSet_None_Ref_Modify_Refused()
    begin
        // CLAIM: B reads by FindSet; between: nothing; then a RecordRef made from B changes the row; then B changes N and calls Modify(): B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', RowCell('findset', 'None', 'Ref', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_FindSet_ModifySame_Ref_Modify_Accepted()
    begin
        // CLAIM: B reads by FindSet; between: B calls Modify() with no field changed; then a RecordRef made from B changes the row; then B changes N and calls Modify(): B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', RowCell('findset', 'ModifySame', 'Ref', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_SystemId_None_Ref_Modify_Refused()
    begin
        // CLAIM: B reads by GetBySystemId; between: nothing; then a RecordRef made from B changes the row; then B changes N and calls Modify(): B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', RowCell('systemid', 'None', 'Ref', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Row_SystemId_ModifySame_Ref_Modify_Accepted()
    begin
        // CLAIM: B reads by GetBySystemId; between: B calls Modify() with no field changed; then a RecordRef made from B changes the row; then B changes N and calls Modify(): B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', RowCell('systemid', 'ModifySame', 'Ref', 'Modify'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Trig_None_Ref_RefModify_Refused()
    begin
        // CLAIM: the table has an OnModify trigger; B reads by Get; between: nothing; then a RecordRef made from B changes the row by Modify(true); then another RecordRef made from B does: B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', TrigCell('None'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Trig_ModifySame_Ref_RefModify_Accepted()
    begin
        // CLAIM: the table has an OnModify trigger; B reads by Get; between: B calls Modify() with no field changed; then a RecordRef made from B changes the row by Modify(true); then another RecordRef made from B does: B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', TrigCell('ModifySame'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Trig_ModifyTrueSame_Ref_RefModify_Accepted()
    begin
        // CLAIM: the table has an OnModify trigger; B reads by Get; between: B calls Modify(true) with no field changed; then a RecordRef made from B changes the row by Modify(true); then another RecordRef made from B does: B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', TrigCell('ModifyTrueSame'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Sub_None_Ref_RefModify_Refused()
    begin
        // CLAIM: the table has an OnBeforeModifyEvent subscriber; B reads by Get; between: nothing; then a RecordRef made from B changes the row by Modify(true); then another RecordRef made from B does: B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', SubCell('None'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Sub_ModifySame_Ref_RefModify_Accepted()
    begin
        // CLAIM: the table has an OnBeforeModifyEvent subscriber; B reads by Get; between: B calls Modify() with no field changed; then a RecordRef made from B changes the row by Modify(true); then another RecordRef made from B does: B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', SubCell('ModifySame'), 'Outcome of the write through B');
    end;

    [Test]
    procedure Sub_ModifyTrueSame_Ref_RefModify_Accepted()
    begin
        // CLAIM: the table has an OnBeforeModifyEvent subscriber; B reads by Get; between: B calls Modify(true) with no field changed; then a RecordRef made from B changes the row by Modify(true); then another RecordRef made from B does: B's write is accepted, stored: N=11.
        Assert.AreEqual('N=11', SubCell('ModifyTrueSame'), 'Outcome of the write through B');
    end;

    [Test]
    procedure CompanyInformation_None_Ref_RefModify_Refused()
    begin
        // CLAIM: Company Information: B reads by Get; between: nothing; then a RecordRef made from B writes Name 2 by Modify(true); then another RecordRef made from B does: B's write raises DB:RecordChanged.
        Assert.AreEqual('DB:RecordChanged', CompanyCell('None'), 'Outcome of the write through B');
    end;

    [Test]
    procedure CompanyInformation_ModifySame_Ref_RefModify_Accepted()
    begin
        // CLAIM: Company Information: B reads by Get; between: B calls Modify() with no field changed; then a RecordRef made from B writes Name 2 by Modify(true); then another RecordRef made from B does: B's write is accepted, stored: Name 2=second.
        Assert.AreEqual('Name 2=second', CompanyCell('ModifySame'), 'Outcome of the write through B');
    end;

    [Test]
    procedure CompanyInformation_ModifyTrueSame_Ref_RefModify_Accepted()
    begin
        // CLAIM: Company Information: B reads by Get; between: B calls Modify(true) with no field changed; then a RecordRef made from B writes Name 2 by Modify(true); then another RecordRef made from B does: B's write is accepted, stored: Name 2=second.
        Assert.AreEqual('Name 2=second', CompanyCell('ModifyTrueSame'), 'Outcome of the write through B');
    end;
}
