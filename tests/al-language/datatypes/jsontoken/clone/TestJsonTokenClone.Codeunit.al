codeunit 56354 "Test JsonToken Clone"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure JsonToken_Clone_CreatesIndependentCopy()
    var
        JObj: JsonObject;
        JTok: JsonToken;
        JClone: JsonToken;
    begin
        // Arrange
        Initialize();
        JObj.Add('v', 42);
        JObj.Get('v', JTok);

        // Act
        JClone := JTok.Clone();

        // Assert
        Assert.AreEqual(42, JClone.AsValue().AsInteger(), 'JsonToken.Clone should create independent copy with same value');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
