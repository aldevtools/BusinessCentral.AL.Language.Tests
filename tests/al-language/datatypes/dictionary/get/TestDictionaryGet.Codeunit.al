// Scope: in-scope

codeunit 56246 "Test Dictionary Get"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Dictionary.Get(Key) ──────────────────────────────────────────────────

    [Test]
    procedure Dictionary_Get_ExistingKey_ReturnsValue()
    var
        D: Dictionary of [Text, Integer];
    begin
        Initialize();
        D.Add('key', 42);
        Assert.AreEqual(42, D.Get('key'), 'Get must return 42 for key ''key''');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
