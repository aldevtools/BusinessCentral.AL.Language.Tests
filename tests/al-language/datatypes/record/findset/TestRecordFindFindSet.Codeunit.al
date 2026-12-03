// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-find-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Keyed (60006)

codeunit 56538 "Test Record Find FindSet"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_FindSet_MultipleRecords_ReturnsTrue()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        InsertRecord(Rec, 1);
        InsertRecord(Rec, 2);
        InsertRecord(Rec, 3);
        Assert.IsTrue(Rec.FindSet(), 'Record.FindSet() on non-empty table must return true');
    end;

    [Test]
    procedure Record_FindSet_EmptyTable_ReturnsFalse()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Assert.IsFalse(Rec.FindSet(), 'Record.FindSet() on empty table must return false');
    end;

    [Test]
    procedure Record_FindSet_IteratesAllRecords()
    var
        Rec: Record "ALT Universal";
        Count: Integer;
    begin
        Initialize();
        InsertRecord(Rec, 1);
        InsertRecord(Rec, 2);
        InsertRecord(Rec, 3);
        Count := 0;
        if Rec.FindSet() then begin
            Count := 1;
            while Rec.Next() <> 0 do
                Count += 1;
        end;
        Assert.AreEqual(3, Count, 'FindSet + Next iteration must count all 3 records');
    end;

    [Test]
    procedure Record_FindSet_ForUpdateTrue_LockRecords()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        InsertRecord(Rec, 1);
        InsertRecord(Rec, 2);
        Assert.IsTrue(Rec.FindSet(true, false), 'Record.FindSet(true, false) must return true without error');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;

    local procedure InsertRecord(var Rec: Record "ALT Universal"; EntryNo: Integer)
    begin
        Rec."Entry No." := EntryNo;
        Rec."Integer Field" := EntryNo * 10;
        Rec."Text Field" := 'Test ' + Format(EntryNo);
        Rec."Code Field" := 'CODE' + Format(EntryNo);
        Rec."Amount Field" := EntryNo * 100;
        Rec.Insert();
    end;
}
