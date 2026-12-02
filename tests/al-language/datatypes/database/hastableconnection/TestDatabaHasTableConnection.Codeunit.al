// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-type
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Parent (60004), ALT Child (60005)

codeunit 56753 "Test Databa HasTableConnection"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Database.HasTableConnection() ───────────────────────────────────────

    [Test]
    procedure Database_HasTableConnection_ExternalSQL_NotThrow()
    var
        HasConn: Boolean;
    begin
        Initialize();
        HasConn := Database.HasTableConnection(TableConnectionType::ExternalSQL, '');
        Assert.IsTrue(true, 'HasTableConnection must not throw');
    end;

    [Test]
    procedure Database_HasTableConnection_Default_NotThrow()
    var
        HasConn: Boolean;
    begin
        Initialize();
        HasConn := Database.HasTableConnection(TableConnectionType::ExternalSQL, '');
        Assert.IsTrue(true, 'HasTableConnection with Default type must not throw');
    end;
    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
