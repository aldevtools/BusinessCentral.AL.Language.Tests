// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-init-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Triggered (60002), ALT Trigger Log (60003)

codeunit 56571 "Test Record Tr WritePermission"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_WritePermission_ReturnsTrue()
    var
        Rec: Record "ALT Universal";
        HasPermission: Boolean;
    begin
        Initialize();
        HasPermission := Rec.WritePermission();
        Assert.IsTrue(HasPermission, 'WritePermission() must return true (TestPermissions=Disabled)');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
