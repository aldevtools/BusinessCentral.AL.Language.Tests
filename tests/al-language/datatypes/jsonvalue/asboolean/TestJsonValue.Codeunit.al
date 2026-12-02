codeunit 60105 "Test JsonValue"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure JsonValue_AsBoolean_True()
    var
        JVal: JsonValue;
    begin
        // Arrange
        Initialize();
        JVal.SetValue(true);

        // Act & Assert
        Assert.IsTrue(JVal.AsBoolean(), 'JsonValue.AsBoolean should return true when set to true');
    end;

    [Test]
    procedure JsonValue_AsBoolean_False()
    var
        JVal: JsonValue;
    begin
        // Arrange
        Initialize();
        JVal.SetValue(false);

        // Act & Assert
        Assert.IsFalse(JVal.AsBoolean(), 'JsonValue.AsBoolean should return false when set to false');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
