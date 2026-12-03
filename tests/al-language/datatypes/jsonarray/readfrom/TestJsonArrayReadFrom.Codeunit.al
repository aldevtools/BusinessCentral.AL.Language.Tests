codeunit 56342 "Test JsonArray ReadFrom"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure JsonArray_ReadFrom_ParsesArray()
    var
        JArr: JsonArray;
    begin
        // Arrange
        Initialize();

        // Act
        JArr.ReadFrom('[1,2,3]');

        // Assert
        Assert.AreEqual(3, JArr.Count(), 'JsonArray.ReadFrom should parse JSON array string and set count');
    end;

    [Test]
    procedure JsonArray_ReadFrom_GetsFirstElement()
    var
        JArr: JsonArray;
        JTok: JsonToken;
    begin
        // Arrange
        Initialize();

        // Act
        JArr.ReadFrom('["a","b"]');
        JArr.Get(0, JTok);

        // Assert
        Assert.AreEqual('a', JTok.AsValue().AsText(), 'JsonArray.ReadFrom should parse array and allow retrieval of first element');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
