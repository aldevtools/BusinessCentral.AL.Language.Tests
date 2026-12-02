// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-keyindex-method
// Fixtures used: ALT Universal (60000), ALT Composite (60001)

codeunit 56687 "Test RecordRef Key DeleteLinks"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure RecordRef_DeleteLinks_HasLinks_ReturnsFalse()
    var
        Rec: Record "ALT Universal";
        RecRef: RecordRef;
    begin
        Initialize();
        Rec."Entry No." := 11;
        Rec.Insert();
        RecRef.Open(60000);
        RecRef.FindFirst();
        RecRef.AddLink('https://example.com');
        RecRef.DeleteLinks();
        Assert.IsFalse(RecRef.HasLinks(), 'HasLinks() must return false after DeleteLinks()');
        RecRef.Close();
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
