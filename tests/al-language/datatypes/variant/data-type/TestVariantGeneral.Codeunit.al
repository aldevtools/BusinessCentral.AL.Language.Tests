// Scope: in-scope

codeunit 57014 "Test Variant General"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Variant type change ──────────────────────────────────────────────────

    [Test]
    procedure Variant_TypeChange_UpdatesType()
    var
        V: Variant;
        X: Text;
    begin
        Initialize();
        V := 1;
        Assert.IsTrue(V.IsInteger(), 'Variant must report IsInteger=true after assigning 1');
        X := 'x';
        V := X;
        Assert.IsTrue(V.IsText(), 'Variant must report IsText=true after reassigning text variable');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
