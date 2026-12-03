// Scope: in-scope

codeunit 56247 "Test Dictionary Set"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Dictionary.Set(Key, Value) ───────────────────────────────────────────

    [Test]
    procedure Dictionary_Set_UpdatesExistingKey()
    var
        D: Dictionary of [Text, Integer];
    begin
        Initialize();
        D.Add('k', 1);
        D.Set('k', 99);
        Assert.AreEqual(99, D.Get('k'), 'Get must return 99 after Set(''k'', 99)');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
