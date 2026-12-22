// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-lastusedrowversion-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own table 72940 (PlTRowVersionFlowFields.al), codeunits 72945, 72948
// Probe: Database.LastUsedRowVersion after writes other than Insert and Modify (runner issue 10819): ModifyAll, Validate followed by Modify, Rename, Delete and DeleteAll
// of a table, in a test session (rows still pending, and rows committed first). The probe asks only whether
// LastUsedRowVersion grew and how it relates to the row version of the row that was just written, never for a number.
// BC versions: 27+

codeunit 72945 "LT RVF Ops"
{
    // The write sequence of cell 2. Returns 'name=value;' pairs. Used by the tests.
    procedure RunSequence(CommitAfterInsert: Boolean): Text
    var
        Src: Record "LT RVF Src";
        Res: Text;
        Prev: BigInteger;
        i: Integer;
    begin
        Src.DeleteAll();
        Prev := LastUsedRowVersion();
        for i := 1 to 3 do begin
            Src.Init();
            Src.Id := i;
            Src.Amount := i;
            Src.Insert();
        end;
        Step(Res, 'insert3', Prev);
        if CommitAfterInsert then begin
            Commit();
            Prev := LastUsedRowVersion();
        end;
        Src.Reset();
        Src.ModifyAll(Amount, 10);
        Step(Res, 'modifyall', Prev);
        ProbeMax(Res, 'modifyall', Prev);
        Src.Get(2);
        Src.Validate(Name, 'v');
        Src.Modify();
        Step(Res, 'validate_modify', Prev);
        Probe(Res, 'validate_modify', 2, Prev);
        Src.Get(3);
        Src.Rename(33);
        Step(Res, 'rename', Prev);
        Probe(Res, 'rename', 33, Prev);
        Src.Get(1);
        Src.Delete();
        Step(Res, 'delete', Prev);
        Src.Reset();
        Src.DeleteAll();
        Step(Res, 'deleteall', Prev);
        exit(Res);
    end;

    local procedure Step(var Res: Text; Name: Text; var Prev: BigInteger)
    var
        Cur: BigInteger;
    begin
        Cur := LastUsedRowVersion();
        Res += Name + '_grew=' + Format(Cur > Prev) + ';';
        Res += Name + '_grew_by_at_least_3=' + Format(Cur - Prev >= 3) + ';';
        Prev := Cur;
    end;

    // ModifyAll hands the rows their versions in an order the test does not control: compare the largest row version with LastUsedRowVersion
    local procedure ProbeMax(var Res: Text; Name: Text; var Prev: BigInteger)
    var
        Src: Record "LT RVF Src";
        Cur: BigInteger;
        Max: BigInteger;
    begin
        if Src.FindSet() then
            repeat
                if Src.SystemRowVersion > Max then
                    Max := Src.SystemRowVersion;
            until Src.Next() = 0;
        Cur := LastUsedRowVersion();
        Res += Name + '_scan_grew=' + Format(Cur > Prev) + ';';
        Res += Name + '_max_row_eq_last=' + Format(Max = Cur) + ';';
        Prev := Cur;
    end;

    // read the row and compare its row version with LastUsedRowVersion
    local procedure Probe(var Res: Text; Name: Text; Id: Integer; var Prev: BigInteger)
    var
        Src: Record "LT RVF Src";
        Cur: BigInteger;
    begin
        Src.Get(Id);
        Cur := LastUsedRowVersion();
        Res += Name + '_get_grew=' + Format(Cur > Prev) + ';';
        Res += Name + '_row_eq_last=' + Format(Src.SystemRowVersion = Cur) + ';';
        Res += Name + '_row_le_last=' + Format(Src.SystemRowVersion <= Cur) + ';';
        Prev := Cur;
    end;
}


codeunit 72948 "LT RVF Write Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryVerify(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Verify();
    end;

    local procedure ObservePairs(var Observer: Codeunit "Probe Observer"; Prefix: Text; Pairs: Text)
    var
        Parts: List of [Text];
        Part: Text;
        Eq: Integer;
    begin
        Parts := Pairs.Split(';');
        foreach Part in Parts do
            if Part <> '' then begin
                Eq := Part.IndexOf('=');
                Observer.Observe(Prefix + Part.Substring(1, Eq - 1), Part.Substring(Eq + 1));
            end;
    end;

    local procedure Writes_OpenTransaction_TestSession_Body(var Observer: Codeunit "Probe Observer")
    var
        Ops: Codeunit "LT RVF Ops";
    begin
        ObservePairs(Observer, '', Ops.RunSequence(false));
        Observer.Expect('insert3_grew', 'No');
        Observer.Expect('insert3_grew_by_at_least_3', 'No');
        Observer.Expect('modifyall_grew', 'Yes');
        Observer.Expect('modifyall_grew_by_at_least_3', 'Yes');
        Observer.Expect('modifyall_scan_grew', 'No');
        Observer.Expect('modifyall_max_row_eq_last', 'Yes');
        Observer.Expect('validate_modify_grew', 'Yes');
        Observer.Expect('validate_modify_grew_by_at_least_3', 'No');
        Observer.Expect('validate_modify_get_grew', 'No');
        Observer.Expect('validate_modify_row_eq_last', 'Yes');
        Observer.Expect('validate_modify_row_le_last', 'Yes');
        Observer.Expect('rename_grew', 'Yes');
        Observer.Expect('rename_grew_by_at_least_3', 'No');
        Observer.Expect('rename_get_grew', 'No');
        Observer.Expect('rename_row_eq_last', 'Yes');
        Observer.Expect('rename_row_le_last', 'Yes');
        Observer.Expect('delete_grew', 'No');
        Observer.Expect('delete_grew_by_at_least_3', 'No');
        Observer.Expect('deleteall_grew', 'No');
        Observer.Expect('deleteall_grew_by_at_least_3', 'No');
    end;

    [Test]
    procedure Writes_OpenTransaction_TestSession()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Writes_OpenTransaction_TestSession_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Writes_OpenTransaction_TestSession_Body(Observer);
        Observer.Verify();
    end;

    local procedure Writes_CommittedRows_TestSession_Body(var Observer: Codeunit "Probe Observer")
    var
        Ops: Codeunit "LT RVF Ops";
    begin
        ObservePairs(Observer, '', Ops.RunSequence(true));
        Observer.Expect('insert3_grew', 'No');
        Observer.Expect('insert3_grew_by_at_least_3', 'No');
        Observer.Expect('modifyall_grew', 'Yes');
        Observer.Expect('modifyall_grew_by_at_least_3', 'Yes');
        Observer.Expect('modifyall_scan_grew', 'No');
        Observer.Expect('modifyall_max_row_eq_last', 'Yes');
        Observer.Expect('validate_modify_grew', 'Yes');
        Observer.Expect('validate_modify_grew_by_at_least_3', 'No');
        Observer.Expect('validate_modify_get_grew', 'No');
        Observer.Expect('validate_modify_row_eq_last', 'Yes');
        Observer.Expect('validate_modify_row_le_last', 'Yes');
        Observer.Expect('rename_grew', 'Yes');
        Observer.Expect('rename_grew_by_at_least_3', 'No');
        Observer.Expect('rename_get_grew', 'No');
        Observer.Expect('rename_row_eq_last', 'Yes');
        Observer.Expect('rename_row_le_last', 'Yes');
        Observer.Expect('delete_grew', 'No');
        Observer.Expect('delete_grew_by_at_least_3', 'No');
        Observer.Expect('deleteall_grew', 'No');
        Observer.Expect('deleteall_grew_by_at_least_3', 'No');
    end;

    [Test]
    procedure Writes_CommittedRows_TestSession()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Writes_CommittedRows_TestSession_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        Writes_CommittedRows_TestSession_Body(Observer);
        Observer.Verify();
    end;
}
