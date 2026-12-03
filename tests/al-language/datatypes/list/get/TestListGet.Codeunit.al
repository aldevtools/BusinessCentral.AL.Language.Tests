// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/list/list-data-type
// Scope: in-scope

codeunit 56252 "Test List Get"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── List.Get(Index) ──────────────────────────────────────────────────────

    [Test]
    procedure List_Get_ByIndex_ReturnsValue()
    var
        L: List of [Integer];
    begin
        Initialize();
        L.Add(10);
        L.Add(20);
        Assert.AreEqual(20, L.Get(2), 'Get(2) must return 20 (1-based indexing)');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
