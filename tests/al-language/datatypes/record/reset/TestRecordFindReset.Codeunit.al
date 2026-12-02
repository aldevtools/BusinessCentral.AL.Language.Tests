// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-find-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Keyed (60006)

codeunit 56544 "Test Record Find Reset"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_Reset_ClearsFilters()
    var
        Rec: Record "ALT Universal";
        Count: Integer;
    begin
        Initialize();
        InsertRecord(Rec, 1);
        InsertRecord(Rec, 2);
        InsertRecord(Rec, 3);
        Rec.SetRange("Entry No.", 1, 2);
        Count := Rec.Count();
        Assert.AreEqual(2, Count, 'SetRange must limit count to 2');
        Rec.Reset();
        Count := Rec.Count();
        Assert.AreEqual(3, Count, 'After Reset(), all 3 records must be visible');
    end;

    [Test]
    procedure Record_Reset_ResetsSortOrder()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        InsertRecord(Rec, 1);
        InsertRecord(Rec, 2);
        Rec.SetCurrentKey("Integer Field");
        Rec.Reset();
        Assert.IsTrue(Rec.FindFirst(), 'After Reset(), FindFirst must work without error');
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
