// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-init-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Triggered (60002), ALT Trigger Log (60003)

codeunit 56561 "Test Record Triggers AddLink"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_AddLink_LinkCountIncreases()
    var
        Rec: Record "ALT Universal";
        LinkId: Integer;
        EntryNo: Integer;
    begin
        Initialize();
        Rec."Entry No." := 1;
        Rec.Insert();
        EntryNo := Rec."Entry No.";
        Rec.Get(EntryNo);
        LinkId := Rec.AddLink('https://example.com');
        Assert.IsTrue(LinkId > 0, 'AddLink must return a positive link ID');
        Assert.IsTrue(Rec.HasLinks(), 'HasLinks must return true after AddLink');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
