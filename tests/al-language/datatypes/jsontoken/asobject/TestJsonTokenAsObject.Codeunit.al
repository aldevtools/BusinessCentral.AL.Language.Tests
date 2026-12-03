codeunit 56355 "Test JsonToken AsObject"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure JsonToken_AsObject_FromObjectToken_ReturnsObject()
    var
        JObj: JsonObject;
        JTok: JsonToken;
        JAsObj: JsonObject;
        JInnerTok: JsonToken;
    begin
        // Arrange
        Initialize();
        JObj.ReadFrom('{"a":1}');

        // Act
        JTok := JObj.AsToken();
        JAsObj := JTok.AsObject();
        JAsObj.Get('a', JInnerTok);

        // Assert
        Assert.AreEqual(1, JInnerTok.AsValue().AsInteger(), 'JsonToken.AsObject should return underlying object and allow key retrieval');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
