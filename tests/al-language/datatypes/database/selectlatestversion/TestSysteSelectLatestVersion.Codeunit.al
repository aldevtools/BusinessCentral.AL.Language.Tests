// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system
// Scope: in-scope
// Fixtures used: Assert (60021), ALT Fixture Cleanup (60001)
// Remaining System global functions: DateTime handling, math functions, string utilities, array operations

codeunit 56793 "Test Syste SelectLatestVersion"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure System_SelectLatestVersion_NoParameter_DoesNotThrow()
    begin
        Initialize();
        SelectLatestVersion();
        Assert.IsTrue(true, 'SelectLatestVersion() without parameter must not throw');
    end;

    [Test]
    procedure System_SelectLatestVersion_WithTableNo_DoesNotThrow()
    begin
        Initialize();
        SelectLatestVersion(60000);
        Assert.IsTrue(true, 'SelectLatestVersion(TableNo) must not throw');
    end;

    // ── Cleanup ─────────────────────────────────────────────────────────────────

    local procedure Initialize()
    begin
        Cleanup.Initialize();
        ClearLastError();
    end;
}
