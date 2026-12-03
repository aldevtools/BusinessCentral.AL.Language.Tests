codeunit 56356 "Test JsonValue IsNull"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure JsonValue_IsNull_SetNull()
    var
        JVal: JsonValue;
    begin
        // Arrange
        Initialize();
        JVal.SetValueToNull();

        // Act & Assert
        Assert.IsTrue(JVal.IsNull(), 'JsonValue.IsNull should return true when value is set to null');
    end;

    [Test]
    procedure JsonValue_IsNull_WithValue_ReturnsFalse()
    var
        JVal: JsonValue;
    begin
        // Arrange
        Initialize();
        JVal.SetValue(1);

        // Act & Assert
        Assert.IsFalse(JVal.IsNull(), 'JsonValue.IsNull should return false when value is set to a non-null value');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
