codeunit 56353 "Test JsonToken IsArray"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure JsonToken_IsArray_ForArray()
    var
        JArr: JsonArray;
        JTok: JsonToken;
    begin
        // Arrange
        Initialize();
        JArr.Add(1);

        // Act
        JTok := JArr.AsToken();

        // Assert
        Assert.IsTrue(JTok.IsArray(), 'JsonToken.IsArray should return true for array token');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
