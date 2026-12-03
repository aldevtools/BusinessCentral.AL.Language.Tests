codeunit 56341 "Test JsonArray Get"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure JsonArray_Get_ByIndex_ReturnsValue()
    var
        JArr: JsonArray;
        JTok: JsonToken;
    begin
        // Arrange
        Initialize();
        JArr.Add('first');
        JArr.Add('second');

        // Act
        JArr.Get(0, JTok);

        // Assert
        Assert.AreEqual('first', JTok.AsValue().AsText(), 'JsonArray.Get(0) should return first element');
    end;

    [Test]
    procedure JsonArray_Get_SecondIndex_ReturnsSecond()
    var
        JArr: JsonArray;
        JTok: JsonToken;
    begin
        // Arrange
        Initialize();
        JArr.Add(10);
        JArr.Add(20);

        // Act
        JArr.Get(1, JTok);

        // Assert
        Assert.AreEqual(20, JTok.AsValue().AsInteger(), 'JsonArray.Get(1) should return second element');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
