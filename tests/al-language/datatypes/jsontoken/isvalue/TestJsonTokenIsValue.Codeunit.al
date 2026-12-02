codeunit 56352 "Test JsonToken IsValue"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure JsonToken_IsValue_ForTextValue()
    var
        JObj: JsonObject;
        JTok: JsonToken;
    begin
        // Arrange
        Initialize();
        JObj.Add('s', 'hi');

        // Act
        JObj.Get('s', JTok);

        // Assert
        Assert.IsTrue(JTok.IsValue(), 'JsonToken.IsValue should return true for value token');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
