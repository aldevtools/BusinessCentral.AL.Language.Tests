// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-init-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Triggered (60002), ALT Trigger Log (60003)

codeunit 56570 "Test Record Tri ReadPermission"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_ReadPermission_ReturnsTrue()
    var
        Rec: Record "ALT Universal";
        HasPermission: Boolean;
    begin
        Initialize();
        HasPermission := Rec.ReadPermission();
        Assert.IsTrue(HasPermission, 'ReadPermission() must return true (TestPermissions=Disabled)');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
