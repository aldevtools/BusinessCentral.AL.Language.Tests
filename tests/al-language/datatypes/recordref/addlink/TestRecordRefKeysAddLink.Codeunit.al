// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-keyindex-method
// Fixtures used: ALT Universal (60000), ALT Composite (60001)

codeunit 56686 "Test RecordRef Keys AddLink"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure RecordRef_AddLink_HasLinks_ReturnsTrue()
    var
        Rec: Record "ALT Universal";
        RecRef: RecordRef;
    begin
        Initialize();
        Rec."Entry No." := 10;
        Rec.Insert();
        RecRef.Open(60000);
        RecRef.FindFirst();
        RecRef.AddLink('https://example.com');
        Assert.IsTrue(RecRef.HasLinks(), 'HasLinks() must return true after AddLink()');
        RecRef.Close();
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
