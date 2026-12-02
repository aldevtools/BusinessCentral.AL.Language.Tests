// Scope: in-scope

codeunit 57015 "Test Variant Comp IsJsonObject"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Variant_IsJsonObject_ReturnsTrue()
    var
        V: Variant;
        JObj: JsonObject;
    begin
        Initialize();
        V := JObj;
        Assert.IsTrue(V.IsJsonObject(), 'Variant must report IsJsonObject=true after assigning empty JsonObject');
    end;

    [Test]
    procedure Variant_IsJsonObject_ReturnsFalse_ForText()
    var
        V: Variant;
    begin
        Initialize();
        V := 'hello';
        Assert.IsFalse(V.IsJsonObject(), 'Variant.IsJsonObject must return false for Text');
    end;

            local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
