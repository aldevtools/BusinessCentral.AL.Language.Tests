// Scope: in-scope

codeunit 60095 "Test Variant"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Variant type detection ───────────────────────────────────────────────

    [Test]
    procedure Variant_AssignInteger_IsInteger()
    var
        V: Variant;
    begin
        Initialize();
        V := 42;
        Assert.IsTrue(V.IsInteger(), 'Variant must report IsInteger=true after assigning 42');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
