// Scope: in-scope

codeunit 60093 "Test Dictionary"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Dictionary.ContainsKey(Key) ──────────────────────────────────────────

    [Test]
    procedure Dictionary_ContainsKey_ExistingKey_ReturnsTrue()
    var
        D: Dictionary of [Text, Integer];
    begin
        Initialize();
        D.Add('x', 1);
        Assert.IsTrue(D.ContainsKey('x'), 'ContainsKey must return true for an existing key');
    end;

    [Test]
    procedure Dictionary_ContainsKey_MissingKey_ReturnsFalse()
    var
        D: Dictionary of [Text, Integer];
    begin
        Initialize();
        Assert.IsFalse(D.ContainsKey('missing'), 'ContainsKey must return false for a missing key');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
