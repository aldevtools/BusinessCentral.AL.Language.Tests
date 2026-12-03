codeunit 56351 "Test JsonToken IsObject"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure JsonToken_IsObject_ForObject()
    var
        JObj: JsonObject;
        JTok: JsonToken;
    begin
        // Arrange
        Initialize();
        JObj.Add('x', 99);

        // Act
        JTok := JObj.AsToken();

        // Assert
        Assert.IsTrue(JTok.IsObject(), 'JsonToken.IsObject should return true for object token');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
