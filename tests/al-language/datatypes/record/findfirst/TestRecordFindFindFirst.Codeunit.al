// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-find-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Keyed (60006)

codeunit 56539 "Test Record Find FindFirst"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_FindFirst_NonEmptyTable_ReturnsTrue()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        InsertRecord(Rec, 5);
        InsertRecord(Rec, 2);
        InsertRecord(Rec, 8);
        Assert.IsTrue(Rec.FindFirst(), 'Record.FindFirst() on non-empty table must return true');
    end;

    [Test]
    procedure Record_FindFirst_EmptyTable_ReturnsFalse()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Assert.IsFalse(Rec.FindFirst(), 'Record.FindFirst() on empty table must return false');
    end;

    [Test]
    procedure Record_FindFirst_LoadsFirstRecord()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        InsertRecord(Rec, 3);
        InsertRecord(Rec, 1);
        InsertRecord(Rec, 2);
        Assert.IsTrue(Rec.FindFirst(), 'Record.FindFirst() must return true');
        Assert.AreEqual(1, Rec."Entry No.", 'FindFirst() must load first record (Entry No. = 1)');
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
