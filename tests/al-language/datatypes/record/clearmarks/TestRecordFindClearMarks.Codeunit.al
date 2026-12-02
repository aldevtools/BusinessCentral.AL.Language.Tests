// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-find-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Keyed (60006)

codeunit 56545 "Test Record Find ClearMarks"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_ClearMarks_AfterMark_ClearsAllMarks()
    var
        Rec: Record "ALT Universal";
        Count: Integer;
    begin
        Initialize();
        InsertRecord(Rec, 1);
        InsertRecord(Rec, 2);
        if Rec.FindSet() then
            repeat
                Rec.Mark(true);
            until Rec.Next() = 0;
        Rec.ClearMarks();
        Rec.MarkedOnly(true);
        Count := Rec.Count();
        Assert.AreEqual(0, Count, 'After ClearMarks, no marked records should exist');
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
