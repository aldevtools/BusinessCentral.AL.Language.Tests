codeunit 56345 "Test JsonObject Get"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure JsonObject_Get_MissingKey_ReturnsFalse()
    var
        JObj: JsonObject;
        JTok: JsonToken;
        Success: Boolean;
    begin
        // Arrange
        Initialize();

        // Act
        Success := JObj.Get('nothere', JTok);

        // Assert
        Assert.IsFalse(Success, 'JsonObject.Get should return false when key does not exist');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
