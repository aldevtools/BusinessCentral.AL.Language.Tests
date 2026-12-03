codeunit 60104 "Test JsonToken"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure JsonToken_AsValue_FromObject_ReturnsValue()
    var
        JObj: JsonObject;
        JTok: JsonToken;
    begin
        // Arrange
        Initialize();
        JObj.Add('n', 5);

        // Act
        JObj.Get('n', JTok);

        // Assert
        Assert.AreEqual(5, JTok.AsValue().AsInteger(), 'JsonToken.AsValue should return the value from a value token');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
