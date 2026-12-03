codeunit 56344 "Test JsonObject Contains"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure JsonObject_Contains_ExistingKey_ReturnsTrue()
    var
        JObj: JsonObject;
    begin
        // Arrange
        Initialize();
        JObj.Add('x', 1);

        // Act & Assert
        Assert.IsTrue(JObj.Contains('x'), 'JsonObject.Contains should return true for existing key');
    end;

    [Test]
    procedure JsonObject_Contains_MissingKey_ReturnsFalse()
    var
        JObj: JsonObject;
    begin
        // Arrange
        Initialize();

        // Act & Assert
        Assert.IsFalse(JObj.Contains('missing'), 'JsonObject.Contains should return false for missing key');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
