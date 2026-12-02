// Scope: in-scope

codeunit 56249 "Test Dictionary Keys"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Dictionary.Keys() ────────────────────────────────────────────────────

    [Test]
    procedure Dictionary_Keys_ReturnsAllKeys()
    var
        D: Dictionary of [Text, Integer];
        Keys: List of [Text];
    begin
        Initialize();
        D.Add('x', 1);
        D.Add('y', 2);
        Keys := D.Keys();
        Assert.AreEqual(2, Keys.Count(), 'Keys.Count must be 2 for a dictionary with 2 entries');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
