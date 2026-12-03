// Scope: in-scope

codeunit 56248 "Test Dictionary Remove"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Dictionary.Remove(Key) ───────────────────────────────────────────────

    [Test]
    procedure Dictionary_Remove_ExistingKey_DecreasesCount()
    var
        D: Dictionary of [Text, Integer];
    begin
        Initialize();
        D.Add('a', 1);
        D.Add('b', 2);
        D.Remove('a');
        Assert.AreEqual(1, D.Count(), 'Count must be 1 after removing one key from a dictionary of 2');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
