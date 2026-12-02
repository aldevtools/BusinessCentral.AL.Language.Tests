// Scope: in-scope

codeunit 56997 "Test Date DMY2Date"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── DMY2Date() ───────────────────────────────────────────────────────────

    [Test]
    procedure Date_DMY2Date_ConstructsDate()
    begin
        Initialize();
        Assert.AreEqual(20240115D, DMY2Date(15, 1, 2024), 'DMY2Date(15, 1, 2024) must return 20240115D');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
