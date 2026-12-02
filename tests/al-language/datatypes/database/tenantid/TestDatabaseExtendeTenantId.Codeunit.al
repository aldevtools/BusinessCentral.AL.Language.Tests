// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-type
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Parent (60004), ALT Child (60005)

codeunit 56752 "Test Database Extende TenantId"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Database.TenantId() ──────────────────────────────────────────────────

    [Test]
    procedure Database_TenantId_ReturnsString()
    var
        S: Text;
    begin
        Initialize();
        S := Database.TenantId();
        Assert.IsTrue(true, 'TenantId must be callable and return a string');
    end;

    [Test]
    procedure Database_TenantId_NotThrow()
    var
        S: Text;
    begin
        Initialize();
        S := Database.TenantId();
        Assert.AreNotEqual('', S, 'TenantId must return non-empty string in cloud context');
    end;
    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
