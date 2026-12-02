// Scope: in-scope

codeunit 57016 "Test Variant Comp IsDictionary"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Variant_IsDictionary_ReturnsTrue()
    var
        V: Variant;
        D: Dictionary of [Text, Integer];
    begin
        Initialize();
        V := D;
        Assert.IsTrue(V.IsDictionary(), 'Variant must report IsDictionary=true after assigning Dictionary');
    end;

    [Test]
    procedure Variant_IsDictionary_ReturnsFalse_ForList()
    var
        V: Variant;
        L: List of [Text];
    begin
        Initialize();
        V := L;
        Assert.IsFalse(V.IsDictionary(), 'Variant.IsDictionary must return false for List');
    end;

            local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
