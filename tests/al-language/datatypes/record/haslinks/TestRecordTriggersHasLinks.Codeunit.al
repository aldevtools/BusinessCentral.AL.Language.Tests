// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-init-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Triggered (60002), ALT Trigger Log (60003)

codeunit 56562 "Test Record Triggers HasLinks"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_HasLinks_ReturnsTrueAfterAdd()
    var
        Rec: Record "ALT Universal";
        EntryNo: Integer;
    begin
        Initialize();
        Rec."Entry No." := 2;
        Rec.Insert();
        EntryNo := Rec."Entry No.";
        Rec.Get(EntryNo);
        Rec.AddLink('https://example.com');
        Assert.IsTrue(Rec.HasLinks(), 'HasLinks must return true after adding a link');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
