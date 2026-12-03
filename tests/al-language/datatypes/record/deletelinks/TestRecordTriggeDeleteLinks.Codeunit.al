// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-init-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Triggered (60002), ALT Trigger Log (60003)

codeunit 56564 "Test Record Trigge DeleteLinks"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_DeleteLinks_RemovesAll()
    var
        Rec: Record "ALT Universal";
        EntryNo: Integer;
    begin
        Initialize();
        Rec."Entry No." := 4;
        Rec.Insert();
        EntryNo := Rec."Entry No.";
        Rec.Get(EntryNo);
        Rec.AddLink('https://example.com');
        Rec.AddLink('https://example2.com');
        Rec.DeleteLinks();
        Assert.IsFalse(Rec.HasLinks(), 'HasLinks must be false after DeleteLinks');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
