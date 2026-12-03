// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-type
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Parent (60004), ALT Child (60005)

codeunit 56754 "Test Database E ReadPermission"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Database.ReadPermission() ────────────────────────────────────────────

    [Test]
    procedure Database_ReadPermission_ReturnsTrue()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Assert.IsTrue(Rec.ReadPermission(), 'Read permission on ALT Universal must be true');
    end;
    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
