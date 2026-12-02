// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modifyall-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); LT Y19 Perm Helper (91935, Y19PermObjects.al); Permissions Mock (131006) from the dependency.
// Probe (al-runner issue 8068): which facts decide whether BC denies a ModifyAll or DeleteAll whose filter matches no row of a
//   table that holds rows. Y19PermWrites.al:294-307 (Y19_P2) measured a denial: a filter on the primary key, an Integer field
//   outside the filter written, two rows, in a local procedure of the test codeunit, sets R and RI. The reporter measured no
//   denial on BC 28.5: ModifyAll of the filter field (Code, blank) after a SetRange on a field outside the key, in the OnDelete
//   trigger of another table reached by Delete(true), one row, set R. Each op below changes one of those facts.
// Shape (as Y19PermWrites.al): each case clears the assignment, seeds the target with N rows (Parent Code 'X', none matches the
//   filter), seeds one row of each parent table, assigns the set (Permissions Mock.Set: the set plus All Objects), runs ONE op
//   inside asserterror that ends with the own error 'LT NM ok', observes text and code, clears the assignment.
// Expected values: observed on BC 27.5, 28.5 and 29.0 (corpus CI run); 27.5 and 28.5 agree.
// BC versions: 27, 28, 29

table 97300 "LT NM Target"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; "Parent Code"; Code[10]) { }
        field(3; Value; Integer) { }
        field(4; Note; Code[10]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

// The reporter's trigger: ModifyAll of the filter field, blank.
table 97301 "LT NM Parent"
{
    DataClassification = SystemMetadata;
    fields { field(1; Code; Code[10]) { } }
    keys { key(PK; Code) { Clustered = true; } }

    trigger OnDelete()
    var
        Target: Record "LT NM Target";
    begin
        Target.SetRange("Parent Code", Code);
        Target.ModifyAll("Parent Code", '');
    end;
}

// The trigger writes a field outside the filter (the shape of Base Application's Contact.OnDelete).
table 97302 "LT NM Parent Other"
{
    DataClassification = SystemMetadata;
    fields { field(1; Code; Code[10]) { } }
    keys { key(PK; Code) { Clustered = true; } }

    trigger OnDelete()
    var
        Target: Record "LT NM Target";
    begin
        Target.SetRange("Parent Code", Code);
        Target.ModifyAll(Note, '');
    end;
}

// The pinned op (filter on the key, Integer field outside it) in a trigger.
table 97303 "LT NM Parent Key"
{
    DataClassification = SystemMetadata;
    fields { field(1; Code; Code[10]) { } }
    keys { key(PK; Code) { Clustered = true; } }

    trigger OnDelete()
    var
        Target: Record "LT NM Target";
    begin
        Target.SetRange(Id, 100);
        Target.ModifyAll(Value, 99);
    end;
}

// DeleteAll in a trigger, filter outside the key.
table 97304 "LT NM Parent Del"
{
    DataClassification = SystemMetadata;
    fields { field(1; Code; Code[10]) { } }
    keys { key(PK; Code) { Clustered = true; } }

    trigger OnDelete()
    var
        Target: Record "LT NM Target";
    begin
        Target.SetRange("Parent Code", Code);
        Target.DeleteAll();
    end;
}

// The ops in a codeunit of the app (no Permissions property).
codeunit 97305 "LT NM App Writer"
{
    procedure ClearParentCode(ParentCode: Code[10])
    var
        Target: Record "LT NM Target";
    begin
        Target.SetRange("Parent Code", ParentCode);
        Target.ModifyAll("Parent Code", '');
    end;

    procedure ModifyValueOnKey()
    var
        Target: Record "LT NM Target";
    begin
        Target.SetRange(Id, 100);
        Target.ModifyAll(Value, 99);
    end;
}

permissionset 97306 "LT NM R"
{
    Assignable = true;
    Permissions = tabledata "LT NM Target" = R,
        tabledata "LT NM Parent" = RIMD, tabledata "LT NM Parent Other" = RIMD,
        tabledata "LT NM Parent Key" = RIMD, tabledata "LT NM Parent Del" = RIMD;
}

permissionset 97307 "LT NM RI"
{
    Assignable = true;
    Permissions = tabledata "LT NM Target" = RI,
        tabledata "LT NM Parent" = RIMD, tabledata "LT NM Parent Other" = RIMD,
        tabledata "LT NM Parent Key" = RIMD, tabledata "LT NM Parent Del" = RIMD;
}

codeunit 97310 "LT NM No Match Shapes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT Y19 Perm Helper";
        Mock: Codeunit "Permissions Mock";
        Assert: Codeunit Assert;
        Recorder: Codeunit "Storage Write Recorder";

    [Test]
    procedure NM_OneRow_SetR()
    begin
        RunAll('1_r', 'LT NM R', 1);
        Observer.Expect('op1_1_r|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op1_1_r|code', 'DB:ClientModifyDenied');
        Observer.Expect('op2_1_r|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op2_1_r|code', 'DB:ClientModifyDenied');
        Observer.Expect('op3_1_r|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op3_1_r|code', 'DB:ClientModifyDenied');
        Observer.Expect('op4_1_r|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op4_1_r|code', 'DB:ClientModifyDenied');
        Observer.Expect('op5_1_r|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op5_1_r|code', 'DB:ClientModifyDenied');
        Observer.Expect('op6_1_r|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Delete: AL Language Coverage Tests)');
        Observer.Expect('op6_1_r|code', 'DB:ClientDeleteDenied');
        Observer.Expect('op11_1_r|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op11_1_r|code', 'DB:ClientModifyDenied');
        Observer.Expect('op12_1_r|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op12_1_r|code', 'DB:ClientModifyDenied');
        Observer.Expect('op13_1_r|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op13_1_r|code', 'DB:ClientModifyDenied');
        Observer.Expect('op14_1_r|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Delete: AL Language Coverage Tests)');
        Observer.Expect('op14_1_r|code', 'DB:ClientDeleteDenied');
        Observer.Expect('op21_1_r|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op21_1_r|code', 'DB:ClientModifyDenied');
        Observer.Expect('op22_1_r|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op22_1_r|code', 'DB:ClientModifyDenied');
        Observer.Verify();
    end;




    [Test]
    procedure NM_TwoRows_SetR()
    begin
        RunAll('2_r', 'LT NM R', 2);
        Observer.Expect('op1_2_r|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op1_2_r|code', 'DB:ClientModifyDenied');
        Observer.Expect('op2_2_r|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op2_2_r|code', 'DB:ClientModifyDenied');
        Observer.Expect('op3_2_r|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op3_2_r|code', 'DB:ClientModifyDenied');
        Observer.Expect('op4_2_r|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op4_2_r|code', 'DB:ClientModifyDenied');
        Observer.Expect('op5_2_r|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op5_2_r|code', 'DB:ClientModifyDenied');
        Observer.Expect('op6_2_r|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Delete: AL Language Coverage Tests)');
        Observer.Expect('op6_2_r|code', 'DB:ClientDeleteDenied');
        Observer.Expect('op11_2_r|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op11_2_r|code', 'DB:ClientModifyDenied');
        Observer.Expect('op12_2_r|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op12_2_r|code', 'DB:ClientModifyDenied');
        Observer.Expect('op13_2_r|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op13_2_r|code', 'DB:ClientModifyDenied');
        Observer.Expect('op14_2_r|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Delete: AL Language Coverage Tests)');
        Observer.Expect('op14_2_r|code', 'DB:ClientDeleteDenied');
        Observer.Expect('op21_2_r|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op21_2_r|code', 'DB:ClientModifyDenied');
        Observer.Expect('op22_2_r|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op22_2_r|code', 'DB:ClientModifyDenied');
        Observer.Verify();
    end;




    [Test]
    procedure NM_OneRow_SetRI()
    begin
        RunAll('1_ri', 'LT NM RI', 1);
        Observer.Expect('op1_1_ri|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op1_1_ri|code', 'DB:ClientModifyDenied');
        Observer.Expect('op2_1_ri|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op2_1_ri|code', 'DB:ClientModifyDenied');
        Observer.Expect('op3_1_ri|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op3_1_ri|code', 'DB:ClientModifyDenied');
        Observer.Expect('op4_1_ri|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op4_1_ri|code', 'DB:ClientModifyDenied');
        Observer.Expect('op5_1_ri|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op5_1_ri|code', 'DB:ClientModifyDenied');
        Observer.Expect('op6_1_ri|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Delete: AL Language Coverage Tests)');
        Observer.Expect('op6_1_ri|code', 'DB:ClientDeleteDenied');
        Observer.Expect('op11_1_ri|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op11_1_ri|code', 'DB:ClientModifyDenied');
        Observer.Expect('op12_1_ri|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op12_1_ri|code', 'DB:ClientModifyDenied');
        Observer.Expect('op13_1_ri|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op13_1_ri|code', 'DB:ClientModifyDenied');
        Observer.Expect('op14_1_ri|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Delete: AL Language Coverage Tests)');
        Observer.Expect('op14_1_ri|code', 'DB:ClientDeleteDenied');
        Observer.Expect('op21_1_ri|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op21_1_ri|code', 'DB:ClientModifyDenied');
        Observer.Expect('op22_1_ri|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op22_1_ri|code', 'DB:ClientModifyDenied');
        Observer.Verify();
    end;




    [Test]
    procedure NM_TwoRows_SetRI()
    begin
        RunAll('2_ri', 'LT NM RI', 2);
        Observer.Expect('op1_2_ri|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op1_2_ri|code', 'DB:ClientModifyDenied');
        Observer.Expect('op2_2_ri|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op2_2_ri|code', 'DB:ClientModifyDenied');
        Observer.Expect('op3_2_ri|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op3_2_ri|code', 'DB:ClientModifyDenied');
        Observer.Expect('op4_2_ri|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op4_2_ri|code', 'DB:ClientModifyDenied');
        Observer.Expect('op5_2_ri|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op5_2_ri|code', 'DB:ClientModifyDenied');
        Observer.Expect('op6_2_ri|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Delete: AL Language Coverage Tests)');
        Observer.Expect('op6_2_ri|code', 'DB:ClientDeleteDenied');
        Observer.Expect('op11_2_ri|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op11_2_ri|code', 'DB:ClientModifyDenied');
        Observer.Expect('op12_2_ri|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op12_2_ri|code', 'DB:ClientModifyDenied');
        Observer.Expect('op13_2_ri|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op13_2_ri|code', 'DB:ClientModifyDenied');
        Observer.Expect('op14_2_ri|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Delete: AL Language Coverage Tests)');
        Observer.Expect('op14_2_ri|code', 'DB:ClientDeleteDenied');
        Observer.Expect('op21_2_ri|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op21_2_ri|code', 'DB:ClientModifyDenied');
        Observer.Expect('op22_2_ri|text', 'Sorry, the current permissions prevented the action. (TableData 97300 LT NM Target Modify: AL Language Coverage Tests)');
        Observer.Expect('op22_2_ri|code', 'DB:ClientModifyDenied');
        Observer.Verify();
    end;




    local procedure RunAll(Tag: Text; SetName: Code[20]; Rows: Integer)
    var
        WasStarted: Boolean;
        Ops: List of [Integer];
        Which: Integer;
    begin
        WasStarted := Helper.StartMock(Mock);
        // 1 test: key filter, Integer field outside it (Y19_P2); 2 test: non-key filter, field outside it;
        // 3 test: non-key filter, the filter field blank; 4 test: non-key filter, the filter field set to 'Y';
        // 5 test: as 3 with RunTrigger; 6 test: non-key filter, DeleteAll;
        // 11 trigger: as 3 (the reporter's); 12 trigger: as 2 on a Code field (Note blank); 13 trigger: as 1; 14 trigger: as 6;
        // 21 app codeunit: as 3; 22 app codeunit: as 1.
        Ops.AddRange(1, 2, 3, 4, 5, 6, 11, 12, 13, 14, 21, 22);
        foreach Which in Ops do
            RunCase('op' + Format(Which) + '_' + Tag, SetName, Rows, Which);
        Helper.RestoreMock(Mock, WasStarted);
    end;

    local procedure RunCase(Name: Text; SetName: Code[20]; Rows: Integer; Which: Integer)
    begin
        Mock.ClearAssignments();
        Seed(Rows);
        Mock.Set(SetName);
        asserterror Op(Which);
        Observer.ObserveError(Name);
        Mock.ClearAssignments();
    end;

    local procedure Seed(Rows: Integer)
    var
        Target: Record "LT NM Target";
        Parent: Record "LT NM Parent";
        ParentOther: Record "LT NM Parent Other";
        ParentKey: Record "LT NM Parent Key";
        ParentDel: Record "LT NM Parent Del";
        i: Integer;
    begin
        Target.DeleteAll();
        Parent.DeleteAll();
        ParentOther.DeleteAll();
        ParentKey.DeleteAll();
        ParentDel.DeleteAll();
        for i := 1 to Rows do begin
            Target.Id := i;
            Target."Parent Code" := 'X';
            Target.Value := 10 * i;
            Target.Insert();
        end;
        Parent.Code := 'P1';
        Parent.Insert();
        ParentOther.Code := 'P1';
        ParentOther.Insert();
        ParentKey.Code := 'P1';
        ParentKey.Insert();
        ParentDel.Code := 'P1';
        ParentDel.Insert();
    end;

    local procedure Op(Which: Integer)
    var
        Target: Record "LT NM Target";
        Parent: Record "LT NM Parent";
        ParentOther: Record "LT NM Parent Other";
        ParentKey: Record "LT NM Parent Key";
        ParentDel: Record "LT NM Parent Del";
        AppWriter: Codeunit "LT NM App Writer";
    begin
        case Which of
            1:
                begin
                    Target.SetRange(Id, 100);
                    Target.ModifyAll(Value, 99);
                end;
            2:
                begin
                    Target.SetRange("Parent Code", 'P1');
                    Target.ModifyAll(Value, 99);
                end;
            3:
                begin
                    Target.SetRange("Parent Code", 'P1');
                    Target.ModifyAll("Parent Code", '');
                end;
            4:
                begin
                    Target.SetRange("Parent Code", 'P1');
                    Target.ModifyAll("Parent Code", 'Y');
                end;
            5:
                begin
                    Target.SetRange("Parent Code", 'P1');
                    Target.ModifyAll("Parent Code", '', true);
                end;
            6:
                begin
                    Target.SetRange("Parent Code", 'P1');
                    Target.DeleteAll();
                end;
            11:
                begin
                    Parent.Get('P1');
                    Parent.Delete(true);
                end;
            12:
                begin
                    ParentOther.Get('P1');
                    ParentOther.Delete(true);
                end;
            13:
                begin
                    ParentKey.Get('P1');
                    ParentKey.Delete(true);
                end;
            14:
                begin
                    ParentDel.Get('P1');
                    ParentDel.Delete(true);
                end;
            21:
                AppWriter.ClearParentCode('P1');
            22:
                AppWriter.ModifyValueOnKey();
        end;
        Error('LT NM ok');
    end;

    [Test]
    procedure StorageWrite_ModifyAllTrue_PerRowTriggerSeesStoredStamp()
    // CLAIM: ModifyAll(Field, Value, true) runs OnModify per row, and Rec.SystemModifiedAt inside it is still the
    //        value stored before the ModifyAll; the row carries a newer stamp afterwards.
    var
        P: Record "Storage Write Probe";
        RowKey: Integer;
        StoredModifiedAt: Text;
    begin
        Initialize();
        P.Payload := 'one';
        P.Insert(false);
        P.Get(P."Entry No.");
        RowKey := P."Entry No.";
        StoredModifiedAt := Format(P.SystemModifiedAt, 0, 9);
        Assert.AreNotEqual('', StoredModifiedAt, 'control: the stored row must carry a SystemModifiedAt');
        Sleep(50);
        Recorder.Wipe();

        P.Reset();
        P.ModifyAll(Payload, 'two', true);

        Assert.AreEqual(Format(RowKey, 0, 9), Recorder.Read('OnModify', 'Rec.EntryNo'), 'control: OnModify must have run for the row');
        Assert.AreEqual('two', Recorder.Read('OnModify', 'Rec.Payload'), 'control: OnModify must see the new Payload');
        Assert.AreEqual(StoredModifiedAt, Recorder.Read('OnModify', 'Rec.SystemModifiedAt'), 'Rec.SystemModifiedAt in the per-row OnModify of ModifyAll must still be the stored value');

        P.Get(RowKey);
        Assert.AreNotEqual(StoredModifiedAt, Format(P.SystemModifiedAt, 0, 9), 'after ModifyAll the row must carry a newer SystemModifiedAt');
    end;

    local procedure Initialize()
    var
        P: Record "Storage Write Probe";
    begin
        P.DeleteAll();
        Recorder.Wipe();
    end;

    local procedure ClearLog()
    var
        TrigLog: Record "ALT Trigger Log";
    begin
        TrigLog.DeleteAll();
    end;

    local procedure LogNames(): Text
    var
        TrigLog: Record "ALT Trigger Log";
        Result: Text;
    begin
        if TrigLog.FindSet() then
            repeat
                Result += TrigLog.TriggerName + '(' + Format(TrigLog.SourceEntryNo) + ') ';
            until TrigLog.Next() = 0;
        exit(Result);
    end;

    [Test]
    procedure TempRecord_ModifyAllDeleteAll_NoEvents()
    var
        Tmp: Record "ALT Triggered" temporary;
    begin
        ClearLog();
        Tmp."Entry No." := 1;
        Tmp.Insert();
        Tmp."Entry No." := 2;
        Tmp.Insert();
        Tmp.ModifyAll(Value, 3, true);
        Observer.Observe('after_modifyall', LogNames());
        Tmp.DeleteAll(true);
        Observer.Observe('after_deleteall', LogNames());
        Observer.Expect('after_modifyall', 'TABLEONBEFOREINSERT(1) TABLEONAFTERINSERT(1) TABLEONBEFOREINSERT(2) TABLEONAFTERINSERT(2) TABLEONBEFOREMODIFY(1) TABLEEXTONBEFOREMODIFY(1) ONMODIFY(1) TABLEEXTONMODIFY(1) TABLEEXTONAFTERMODIFY(1) TABLEONAFTERMODIFY(1) TABLEONBEFOREMODIFY(2) TABLEEXTONBEFOREMODIFY(2) ONMODIFY(2) TABLEEXTONMODIFY(2) TABLEEXTONAFTERMODIFY(2) TABLEONAFTERMODIFY(2) ');
        Observer.Expect('after_deleteall', 'TABLEONBEFOREINSERT(1) TABLEONAFTERINSERT(1) TABLEONBEFOREINSERT(2) TABLEONAFTERINSERT(2) TABLEONBEFOREMODIFY(1) TABLEEXTONBEFOREMODIFY(1) ONMODIFY(1) TABLEEXTONMODIFY(1) TABLEEXTONAFTERMODIFY(1) TABLEONAFTERMODIFY(1) TABLEONBEFOREMODIFY(2) TABLEEXTONBEFOREMODIFY(2) ONMODIFY(2) TABLEEXTONMODIFY(2) TABLEEXTONAFTERMODIFY(2) TABLEONAFTERMODIFY(2) TABLEONBEFOREDELETE(1) TABLEEXTONBEFOREDELETE(1) ONDELETE(1) TABLEEXTONDELETE(1) TABLEEXTONAFTERDELETE(1) TABLEONAFTERDELETE(1) TABLEONBEFOREDELETE(2) TABLEEXTONBEFOREDELETE(2) ONDELETE(2) TABLEEXTONDELETE(2) TABLEEXTONAFTERDELETE(2) TABLEONAFTERDELETE(2) ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryVerify(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Verify();
    end;

    local procedure RowVersion_ModifyAllAfterInsert_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVS Steps";
        Row: Record "RVS Row";
        Ins: BigInteger;
        Last: BigInteger;
        Swap: BigInteger;
        Version1: BigInteger;
        Version2: BigInteger;
    begin
        Steps.Start(0);
        Steps.InsertRow(1);
        Ins := Steps.InsertRow(2);
        Row.ModifyAll(Name, 'x');
        Steps.Snap(Observer, 'modifyall', 0);
        Last := LastUsedRowVersion();
        // Exact on purpose: ModifyAll gives the rows new versions above Ins, and a write of another session only raises Last further.
        Observer.Observe('modifyall last/row', Steps.Rel(Last, Ins));
        Row.Get(1);
        Version1 := Row.SystemRowVersion;
        Row.Get(2);
        Version2 := Row.SystemRowVersion;
        // ModifyAll does not fix which row it updates first (corpus issue 1731): the lower and the higher version of the two rows
        // are asserted, not which row has which.
        if Version1 > Version2 then begin
            Swap := Version1;
            Version1 := Version2;
            Version2 := Swap;
        end;
        Observer.Observe('modifyall high/last', Steps.RelAtMost(Version2, Last));
        Observer.Observe('modifyall low/last', Steps.Rel(Version1, Last));
        Observer.Observe('modifyall low/high', Steps.Rel(Version1, Version2));
        Steps.Next(Observer, 'after');
        Observer.Expect('modifyall last/prev', 'greater');
        Observer.Expect('modifyall min/min0', 'same');
        Observer.Expect('modifyall min/last1', 'less');
        Observer.Expect('modifyall last/row', 'greater');
        Observer.Expect('modifyall high/last', 'same or less');
        Observer.Expect('modifyall low/last', 'less');
        Observer.Expect('modifyall low/high', 'less');
        Observer.Expect('after next/last1', 'same');
    end;

    [Test]
    procedure RowVersion_ModifyAllAfterInsert()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            RowVersion_ModifyAllAfterInsert_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        RowVersion_ModifyAllAfterInsert_Body(Observer);
        Observer.Verify();
    end;
}
