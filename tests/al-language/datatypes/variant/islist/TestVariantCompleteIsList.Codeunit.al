// Scope: in-scope

codeunit 57017 "Test Variant Complete IsList"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Variant_IsList_ReturnsTrue()
    var
        V: Variant;
        L: List of [Integer];
    begin
        Initialize();
        V := L;
        Assert.IsTrue(V.IsList(), 'Variant must report IsList=true after assigning List');
    end;

    [Test]
    procedure Variant_IsList_ReturnsFalse_ForDictionary()
    var
        V: Variant;
        D: Dictionary of [Text, Integer];
    begin
        Initialize();
        V := D;
        Assert.IsFalse(V.IsList(), 'Variant.IsList must return false for Dictionary');
    end;

            local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
