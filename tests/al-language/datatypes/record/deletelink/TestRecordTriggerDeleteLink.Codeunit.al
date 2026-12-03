// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-init-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Triggered (60002), ALT Trigger Log (60003)

codeunit 56563 "Test Record Trigger DeleteLink"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_DeleteLink_RemovesLink()
    var
        Rec: Record "ALT Universal";
        LinkId: Integer;
        EntryNo: Integer;
    begin
        Initialize();
        Rec."Entry No." := 3;
        Rec.Insert();
        EntryNo := Rec."Entry No.";
        Rec.Get(EntryNo);
        LinkId := Rec.AddLink('https://example.com');
        Rec.DeleteLink(LinkId);
        Assert.IsFalse(Rec.HasLinks(), 'HasLinks must return false after deleting the link');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
