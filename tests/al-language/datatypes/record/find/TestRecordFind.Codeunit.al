// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-find-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Keyed (60006)

codeunit 60054 "Test Record Find"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_Find_ExactMatch_ReturnsTrue()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        InsertRecord(Rec, 5);
        Rec."Entry No." := 5;
        Assert.IsTrue(Rec.Find('='), 'Record.Find("=") must return true when record exists');
    end;

    [Test]
    procedure Record_Find_FirstRecord_ReturnsTrue()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        InsertRecord(Rec, 3);
        InsertRecord(Rec, 7);
        InsertRecord(Rec, 1);
        Rec."Entry No." := 0;
        Assert.IsTrue(Rec.Find('-'), 'Record.Find("-") must return true');
        Assert.AreEqual(1, Rec."Entry No.", 'Find("-") must load first record (Entry No. = 1)');
    end;

    [Test]
    procedure Record_Find_LastRecord_ReturnsTrue()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        InsertRecord(Rec, 3);
        InsertRecord(Rec, 7);
        InsertRecord(Rec, 1);
        Rec."Entry No." := 0;
        Assert.IsTrue(Rec.Find('+'), 'Record.Find("+") must return true');
        Assert.AreEqual(7, Rec."Entry No.", 'Find("+") must load last record (Entry No. = 7)');
    end;

    [Test]
    procedure Record_Find_EmptyTable_ReturnsFalse()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec."Entry No." := 1;
        Assert.IsFalse(Rec.Find('='), 'Record.Find() on empty table must return false');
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
