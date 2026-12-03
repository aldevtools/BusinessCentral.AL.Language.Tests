// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-find-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Keyed (60006)

codeunit 56543 "Test Record Find MarkedOnly"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_MarkedOnly_True_ShowsOnlyMarked()
    var
        Rec: Record "ALT Universal";
        Count: Integer;
    begin
        Initialize();
        InsertRecord(Rec, 1);
        InsertRecord(Rec, 2);
        Assert.IsTrue(Rec.FindFirst(), 'FindFirst must return true');
        Rec.Mark(true);
        Rec.MarkedOnly(true);
        Count := Rec.Count();
        Assert.AreEqual(1, Count, 'MarkedOnly(true) must show only 1 marked record');
    end;

    [Test]
    procedure Record_MarkedOnly_False_ShowsAll()
    var
        Rec: Record "ALT Universal";
        Count: Integer;
    begin
        Initialize();
        InsertRecord(Rec, 1);
        InsertRecord(Rec, 2);
        Assert.IsTrue(Rec.FindFirst(), 'FindFirst must return true');
        Rec.Mark(true);
        Rec.MarkedOnly(true);
        Rec.MarkedOnly(false);
        Count := Rec.Count();
        Assert.AreEqual(2, Count, 'MarkedOnly(false) must show all 2 records');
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
