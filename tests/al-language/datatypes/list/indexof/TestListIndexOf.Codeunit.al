// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/list/list-data-type
// Scope: in-scope

codeunit 56254 "Test List IndexOf"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── List.IndexOf(Value) ──────────────────────────────────────────────────

    [Test]
    procedure List_IndexOf_ExistingItem_ReturnsPosition()
    var
        L: List of [Integer];
    begin
        Initialize();
        L.Add(5);
        L.Add(10);
        Assert.AreEqual(2, L.IndexOf(10), 'IndexOf must return 2 for the second item (1-based)');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
