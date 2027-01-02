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
    procedure TransferFresh_Modify_Refused()
    begin
        Assert.AreEqual('DB:RecordChanged', Move('tffresh', 'modify'), 'TransferFields into a variable that holds no row');
    end;

    [Test]
    procedure TransferFresh_Delete_Refused()
    begin
        Assert.AreEqual('DB:RecordChanged', Move('tffresh', 'delete'), 'TransferFields into a variable that holds no row');
    end;

    [Test]
    procedure TransferFresh_Rename_Refused()
    begin
        Assert.AreEqual('DB:RecordChanged', Move('tffresh', 'rename'), 'TransferFields into a variable that holds no row');
    end;

    [Test]
    procedure TransferCleared_Modify_Refused()
    begin
        Assert.AreEqual('DB:RecordChanged', Move('tfcleared', 'modify'), 'TransferFields into a variable cleared after its read');
    end;

    [Test]
    procedure TransferRead_Modify_Accepted()
    begin
        Assert.AreEqual('N=11 M=1', Move('tfread', 'modify'), 'TransferFields into a variable that read the row');
    end;

    [Test]
    procedure TransferRead_Delete_Accepted()
    begin
        Assert.AreEqual('gone', Move('tfread', 'delete'), 'TransferFields into a variable that read the row');
    end;

    [Test]
    procedure TransferRead_Rename_Accepted()
    begin
        Assert.AreEqual('Z N=1 M=1', Move('tfread', 'rename'), 'TransferFields into a variable that read the row');
    end;

    [Test]
    procedure TransferReadOther_Modify_Accepted()
    begin
        Assert.AreEqual('N=11 M=1', Move('tfreadother', 'modify'), 'TransferFields into a variable that read another row');
    end;

    [Test]
    procedure TransferReadNone_Modify_Refused()
    begin
        Assert.AreEqual('DB:RecordChanged', Move('tfreadnone', 'modify'), 'TransferFields without an unchanged Modify');
    end;

    [Test]
    procedure TransferOwn_Modify_Refused()
    begin
        Assert.AreEqual('DB:RecordChanged', Move('tfown', 'modify'), 'the target ran the unchanged Modify, not the source');
    end;

    [Test]
    procedure TransferNoKey_Modify_Refused()
    begin
        Assert.AreEqual('DB:RecordChanged', Move('tfnokey', 'modify'), 'TransferFields without the key, the source ran the unchanged Modify');
    end;

    [Test]
    procedure TransferOwnNoKey_Modify_Accepted()
    begin
        Assert.AreEqual('N=11 M=1', Move('tfownnokey', 'modify'), 'TransferFields without the key, the target ran the unchanged Modify');
    end;

    [Test]
    procedure Copy_Modify_Accepted()
    begin
        Assert.AreEqual('N=11 M=1', Move('copy', 'modify'), 'Record.Copy');
    end;

    [Test]
    procedure Copy_Delete_Accepted()
    begin
        Assert.AreEqual('gone', Move('copy', 'delete'), 'Record.Copy');
    end;

    [Test]
    procedure Copy_Rename_Accepted()
    begin
        Assert.AreEqual('Z N=1 M=1', Move('copy', 'rename'), 'Record.Copy');
    end;

    [Test]
    procedure CopyMethodBefore_Modify_Refused()
    begin
        Assert.AreEqual('DB:RecordChanged', Move('copybefore', 'modify'), 'Record.Copy before the unchanged Modify');
    end;

    [Test]
    procedure Init_Modify_Accepted()
    begin
        Assert.AreEqual('N=10 M=0', Move('init', 'modify'), 'Init after the unchanged Modify');
    end;

    [Test]
    procedure ReadAfterCommit_Modify_Refused()
    begin
        Assert.AreEqual('DB:RecordChanged', Move('commitread', 'modify'), 'a Commit and a new Get after the unchanged Modify');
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
        Assert.AreEqual('gone', Committed(true, 'delete'), 'Commit before the other write only');
    end;

    [Test]
    procedure CommitFirst_Rename_Accepted()
    begin
        Assert.AreEqual('Z N=1 M=1', Committed(true, 'rename'), 'Commit before the other write only');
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
        R.PK := 'X';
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

    // The Commit comes before the other write (CommitFirst) or after it, never both.
    local procedure Committed(CommitFirst: Boolean; HowToWrite: Text): Text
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
            if not CommitFirst then
                Commit();
            WriteRow(B, HowToWrite);
            Error(Stored());
        end;
        exit(Outcome());
    end;

    // C gets the content of B, another variable adds 1 to N, C writes.
    local procedure Move(How: Text; HowToWrite: Text): Text
    var
        B: Record "LT UMM Row";
        C: Record "LT UMM Row";
    begin
        Seed();
        asserterror
        begin
            B.Get('K');
            case How of
                'tffresh':
                    begin
                        B.Modify();
                        C.TransferFields(B);
                    end;
                'tfcleared':
                    begin
                        C.Get('K');
                        Clear(C);
                        B.Modify();
                        C.TransferFields(B);
                    end;
                'tfread':
                    begin
                        C.Get('K');
                        B.Modify();
                        C.TransferFields(B);
                    end;
                'tfreadother':
                    begin
                        C.Get('X');
                        B.Modify();
                        C.TransferFields(B);
                    end;
                'tfreadnone':
                    begin
                        C.Get('K');
                        C.TransferFields(B);
                    end;
                'tfown':
                    begin
                        C.Get('K');
                        C.Modify();
                        C.TransferFields(B);
                    end;
                'tfnokey':
                    begin
                        C.Get('K');
                        B.Modify();
                        C.TransferFields(B, false);
                    end;
                'tfownnokey':
                    begin
                        C.Get('K');
                        C.Modify();
                        C.TransferFields(B, false);
                    end;
                'copy':
                    begin
                        B.Modify();
                        C.Copy(B);
                    end;
                'copybefore':
                    begin
                        C.Copy(B);
                        B.Modify();
                    end;
                'init':
                    begin
                        B.Modify();
                        B.Init();
                        C := B;
                    end;
                'commitread':
                    begin
                        B.Modify();
                        Commit();
                        B.Get('K');
                        C := B;
                    end;
            end;
            AddN();
            WriteRow(C, HowToWrite);
            Error(Stored());
        end;
        exit(Outcome());
    end;

    local procedure WriteRow(var R: Record "LT UMM Row"; HowToWrite: Text)
    begin
        case HowToWrite of
            'modify':
                begin
                    R.N += 10;
                    R.Modify();
                end;
            'delete':
                R.Delete();
            'rename':
                R.Rename('Z');
        end;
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
