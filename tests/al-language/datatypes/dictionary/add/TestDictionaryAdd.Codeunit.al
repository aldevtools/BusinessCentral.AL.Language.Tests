// Scope: in-scope

codeunit 56245 "Test Dictionary Add"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Dictionary.Add(Key, Value) ───────────────────────────────────────────

    [Test]
    procedure Dictionary_Add_IncreasesCount()
    var
        D: Dictionary of [Text, Integer];
    begin
        Initialize();
        D.Add('a', 1);
        Assert.AreEqual(1, D.Count(), 'Count must be 1 after adding one key-value pair');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
