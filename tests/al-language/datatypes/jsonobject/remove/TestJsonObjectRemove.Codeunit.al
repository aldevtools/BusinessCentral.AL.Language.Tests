codeunit 56346 "Test JsonObject Remove"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure JsonObject_Remove_DeletesKey()
    var
        JObj: JsonObject;
    begin
        // Arrange
        Initialize();
        JObj.Add('a', 1);

        // Act
        JObj.Remove('a');

        // Assert
        Assert.IsFalse(JObj.Contains('a'), 'JsonObject.Remove should delete the key from object');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
