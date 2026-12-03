// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/list/list-data-type
// Scope: in-scope

codeunit 56251 "Test List Contains"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── List.Contains(Value) ─────────────────────────────────────────────────

    [Test]
    procedure List_Contains_ExistingItem_ReturnsTrue()
    var
        L: List of [Integer];
    begin
        Initialize();
        L.Add(42);
        Assert.IsTrue(L.Contains(42), 'Contains must return true for an existing item');
    end;

    [Test]
    procedure List_Contains_MissingItem_ReturnsFalse()
    var
        L: List of [Integer];
    begin
        Initialize();
        L.Add(1);
        Assert.IsFalse(L.Contains(99), 'Contains must return false for a missing item');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
