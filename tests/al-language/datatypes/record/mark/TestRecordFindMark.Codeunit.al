// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-find-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Keyed (60006)

codeunit 56542 "Test Record Find Mark"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_Mark_MarkTrue_MarksRecord()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        InsertRecord(Rec, 1);
        InsertRecord(Rec, 2);
        InsertRecord(Rec, 3);
        Assert.IsTrue(Rec.FindSet(), 'FindSet must return true');
        while Rec.Next() <> 0 do
            if Rec."Entry No." = 2 then
                Rec.Mark(true);
        Rec.MarkedOnly(true);
        Assert.IsTrue(Rec.FindFirst(), 'FindFirst on marked records must return true');
        Assert.AreEqual(2, Rec."Entry No.", 'Only marked record (Entry No. 2) must be found');
    end;

    [Test]
    procedure Record_Mark_MarkFalse_UnmarksRecord()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        InsertRecord(Rec, 1);
        Assert.IsTrue(Rec.FindFirst(), 'FindFirst must return true');
        Rec.Mark(true);
        Rec.Mark(false);
        Rec.MarkedOnly(true);
        Assert.IsFalse(Rec.FindFirst(), 'After unmark, FindFirst on marked records must return false');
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
