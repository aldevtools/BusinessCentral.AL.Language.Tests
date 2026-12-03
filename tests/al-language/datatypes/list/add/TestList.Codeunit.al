// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/list/list-data-type
// Scope: in-scope

codeunit 60092 "Test List"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── List.Add(Value) ──────────────────────────────────────────────────────

    [Test]
    procedure List_Add_IncreasesCount()
    var
        L: List of [Integer];
    begin
        Initialize();
        L.Add(1);
        Assert.AreEqual(1, L.Count(), 'Count must be 1 after adding one item');
    end;

    [Test]
    procedure List_Add_Multiple_CountMatches()
    var
        L: List of [Integer];
    begin
        Initialize();
        L.Add(1);
        L.Add(2);
        L.Add(3);
        Assert.AreEqual(3, L.Count(), 'Count must be 3 after adding three items');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
