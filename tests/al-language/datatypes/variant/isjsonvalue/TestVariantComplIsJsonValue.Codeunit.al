// Scope: in-scope

codeunit 57019 "Test Variant Compl IsJsonValue"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Variant_IsJsonValue_ReturnsTrue()
    var
        V: Variant;
        JVal: JsonValue;
    begin
        Initialize();
        JVal.SetValue(42);
        V := JVal;
        Assert.IsTrue(V.IsJsonValue(), 'Variant must report IsJsonValue=true after assigning JsonValue');
    end;

            local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
