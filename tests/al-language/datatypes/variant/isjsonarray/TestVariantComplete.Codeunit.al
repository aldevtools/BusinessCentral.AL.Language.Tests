// Scope: in-scope

codeunit 60139 "Test Variant Complete"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Variant.IsJsonArray / IsJsonObject / IsDictionary / IsList ────────────

    [Test]
    procedure Variant_IsJsonArray_ReturnsTrue()
    var
        V: Variant;
        JArr: JsonArray;
    begin
        Initialize();
        V := JArr;
        Assert.IsTrue(V.IsJsonArray(), 'Variant must report IsJsonArray=true after assigning empty JsonArray');
    end;

    // ── Variant type coercion (negation cases) ────────────────────────────────

    [Test]
    procedure Variant_IsJsonArray_ReturnsFalse_ForInteger()
    var
        V: Variant;
    begin
        Initialize();
        V := 42;
        Assert.IsFalse(V.IsJsonArray(), 'Variant.IsJsonArray must return false for Integer');
    end;

            local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
