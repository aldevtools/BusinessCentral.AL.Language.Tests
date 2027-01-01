// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// Fixtures used: Assert (codeunit 60021); tables 93280 - 93281, codeunit 93282
// Facts: al-runner issue 12994. Measured on a BC 28.5 service tier with a standalone app; the other versions are checked by the corpus CI.
// BC versions: 27+
/// <summary>
/// A record variable B reads a committed row (N = 1, M = 1). B runs an unchanged Modify. A cell names what happens next.
/// Then B writes N + 10. The result is the stored row, or the error code DB:RecordChanged.
/// </summary>
codeunit 93283 "LT UMM Unchanged Modify Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Subscriber: Codeunit "LT UMM Subscriber";

    [Test]
    procedure ByValue_Modify_Refused()
    begin
        Assert.AreEqual('DB:RecordChanged', Step('byvalue'), 'by value');
    end;

    [Test]
    procedure ByVar_Modify_Accepted()
    begin
        Assert.AreEqual('N=11 M=1', Step('byvar'), 'by var');
    end;

    [Test]
    procedure CopyBack_Modify_Accepted()
    begin
        Assert.AreEqual('N=11 M=1', Step('copyafter'), 'copy runs the unchanged Modify, then back');
    end;

    [Test]
    procedure RefBack_Modify_Accepted()
    begin
        Assert.AreEqual('N=11 M=1', Step('refback'), 'RecordRef.GetTable, Modify, SetTable');
    end;

    [Test]
    procedure Duplicate_Modify_Accepted()
    begin
        Assert.AreEqual('N=11 M=1', Step('duplicate'), 'RecordRef.Duplicate, SetTable');
    end;

    [Test]
    procedure RenameBack_Modify_Accepted()
    begin
        Assert.AreEqual('N=11 M=1', Other('renameback'), 'another variable renames away and back');
    end;

    [Test]
    procedure DeleteInsert_Modify_Accepted()
    begin
        Assert.AreEqual('N=11 M=1', Other('deleteinsert'), 'another variable deletes and inserts');
    end;

    [Test]
    procedure ModifyAll_Modify_Refused()
    begin
        Assert.AreEqual('DB:RecordChanged', Other('modifyall'), 'another variable runs ModifyAll');
    end;

    [Test]
    procedure TempAssign_Modify_Accepted()
    begin
        Assert.AreEqual('N=11 M=1', Temporary(false), 'assigned to a temporary record and back');
    end;

    [Test]
    procedure TempInsert_Modify_Refused()
    begin
        Assert.AreEqual('DB:RecordChanged', Temporary(true), 'inserted into a temporary table and back');
    end;

    [Test]
    procedure Partial_ModifyN_Accepted()
    var
        B: Record "LT UMM Row";
    begin
        Seed();
        asserterror
        begin
            B.SetLoadFields(N);
            B.Get('K');
            B.Modify();
            AddN();
            B.N += 10;
            B.Modify();
            Error(Stored());
        end;
        Assert.AreEqual('N=11 M=1', Outcome(), 'SetLoadFields(N), another variable changes N');
    end;

    [Test]
    procedure Commit_Modify_Refused()
    begin
        Assert.AreEqual('DB:RecordChanged', Committed(false, 'modify'), 'the other write is committed');
    end;

    [Test]
    procedure Commit_Delete_Refused()
    begin
        Assert.AreEqual('DB:RecordChanged', Committed(false, 'delete'), 'the other write is committed');
    end;

    [Test]
    procedure Commit_Rename_Refused()
    begin
        Assert.AreEqual('DB:RecordChanged', Committed(false, 'rename'), 'the other write is committed');
    end;

    [Test]
    procedure CommitFirst_Delete_Accepted()
    begin
        Assert.AreEqual('gone', Committed(true, 'delete'), 'Commit before and after the other write');
    end;

    [Test]
    procedure CommitFirst_Rename_Accepted()
    begin
        Assert.AreEqual('Z N=1 M=1', Committed(true, 'rename'), 'Commit before and after the other write');
    end;

    [Test]
    procedure SubscriberChangesRow_Modify_Accepted()
    var
        B: Record "LT UMM After";
        S: Record "LT UMM After";
    begin
        Seed();
        asserterror
        begin
            B.Get('K');
            Subscriber.Arm();
            B.Modify();
            B.N += 10;
            B.Modify();
            S.Get('K');
            Error('N=%1', S.N);
        end;
        Assert.AreEqual('N=11', Outcome(), 'the subscriber of the unchanged Modify changes the row');
    end;

    local procedure Seed()
    var
        R: Record "LT UMM Row";
        A: Record "LT UMM After";
    begin
        R.DeleteAll();
        A.DeleteAll();
        R.PK := 'K';
        R.N := 1;
        R.M := 1;
        R.Insert();
        A.PK := 'K';
        A.N := 1;
        A.Insert();
        Commit();
    end;

    // The step of B before another variable adds 1 to N.
    local procedure Step(How: Text): Text
    var
        B: Record "LT UMM Row";
        C: Record "LT UMM Row";
        Ref: RecordRef;
    begin
        Seed();
        asserterror
        begin
            B.Get('K');
            case How of
                'byvalue':
                    ModifyByValue(B);
                'byvar':
                    ModifyByVar(B);
                'copyafter':
                    begin
                        C := B;
                        C.Modify();
                        B := C;
                    end;
                'refback':
                    begin
                        Ref.GetTable(B);
                        Ref.Modify();
                        Ref.SetTable(B);
                    end;
                'duplicate':
                    begin
                        Ref.GetTable(B);
                        Ref.Modify();
                        Ref := Ref.Duplicate();
                        Ref.SetTable(B);
                    end;
            end;
            AddN();
            B.N += 10;
            B.Modify();
            Error(Stored());
        end;
        exit(Outcome());
    end;

    // B.Modify() with no change, then another variable writes, then B writes.
    local procedure Other(How: Text): Text
    var
        B: Record "LT UMM Row";
        D: Record "LT UMM Row";
    begin
        Seed();
        asserterror
        begin
            B.Get('K');
            B.Modify();
            case How of
                'renameback':
                    begin
                        D.Get('K');
                        D.Rename('Y');
                        D.Rename('K');
                    end;
                'deleteinsert':
                    begin
                        D.Get('K');
                        D.Delete();
                        D.Insert();
                    end;
                'modifyall':
                    D.ModifyAll(N, 2);
            end;
            B.N += 10;
            B.Modify();
            Error(Stored());
        end;
        exit(Outcome());
    end;

    local procedure Temporary(Insert: Boolean): Text
    var
        B: Record "LT UMM Row";
        Temp: Record "LT UMM Row" temporary;
    begin
        Seed();
        asserterror
        begin
            B.Get('K');
            B.Modify();
            Temp := B;
            if Insert then
                Temp.Insert();
            B := Temp;
            AddN();
            B.N += 10;
            B.Modify();
            Error(Stored());
        end;
        exit(Outcome());
    end;

    local procedure Committed(CommitFirst: Boolean; Write: Text): Text
    var
        B: Record "LT UMM Row";
    begin
        Seed();
        asserterror
        begin
            B.Get('K');
            B.Modify();
            if CommitFirst then
                Commit();
            AddN();
            Commit();
            case Write of
                'modify':
                    begin
                        B.N += 10;
                        B.Modify();
                    end;
                'delete':
                    B.Delete();
                'rename':
                    B.Rename('Z');
            end;
            Error(Stored());
        end;
        exit(Outcome());
    end;

    local procedure ModifyByValue(B: Record "LT UMM Row")
    begin
        B.Modify();
    end;

    local procedure ModifyByVar(var B: Record "LT UMM Row")
    begin
        B.Modify();
    end;

    local procedure AddN()
    var
        A: Record "LT UMM Row";
    begin
        A.Get('K');
        A.N += 1;
        A.Modify();
    end;

    local procedure Stored(): Text
    var
        S: Record "LT UMM Row";
    begin
        if S.Get('K') then
            exit(StrSubstNo('N=%1 M=%2', S.N, S.M));
        if S.Get('Z') then
            exit(StrSubstNo('Z N=%1 M=%2', S.N, S.M));
        exit('gone');
    end;

    local procedure Outcome(): Text
    begin
        if GetLastErrorCode() = 'DB:RecordChanged' then
            exit(GetLastErrorCode());
        exit(GetLastErrorText());
    end;
}
