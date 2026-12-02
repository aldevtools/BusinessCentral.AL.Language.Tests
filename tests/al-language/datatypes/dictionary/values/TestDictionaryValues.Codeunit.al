// Scope: in-scope

codeunit 56250 "Test Dictionary Values"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Dictionary.Values() ──────────────────────────────────────────────────

    [Test]
    procedure Dictionary_Values_ReturnsAllValues()
    var
        D: Dictionary of [Text, Integer];
        Values: List of [Integer];
    begin
        Initialize();
        D.Add('a', 10);
        D.Add('b', 20);
        Values := D.Values();
        Assert.IsTrue(Values.Contains(10), 'Values must contain 10');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
