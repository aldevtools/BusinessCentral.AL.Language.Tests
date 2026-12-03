codeunit 56359 "Test JsonValue AsDecimal"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure JsonValue_AsDecimal_ReturnsDecimal()
    var
        JVal: JsonValue;
    begin
        // Arrange
        Initialize();
        JVal.SetValue(3.14);

        // Act & Assert
        Assert.IsTrue(JVal.AsDecimal() > 3.0, 'JsonValue.AsDecimal should return decimal value greater than 3.0');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
