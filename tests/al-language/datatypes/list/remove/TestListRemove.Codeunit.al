// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/list/list-data-type
// Scope: in-scope

codeunit 56253 "Test List Remove"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── List.Remove(Value) ───────────────────────────────────────────────────

    [Test]
    procedure List_Remove_ExistingItem_DecreasesCount()
    var
        L: List of [Integer];
    begin
        Initialize();
        L.Add(1);
        L.Add(2);
        L.Remove(1);
        Assert.AreEqual(1, L.Count(), 'Count must be 1 after removing one item from a list of 2');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
