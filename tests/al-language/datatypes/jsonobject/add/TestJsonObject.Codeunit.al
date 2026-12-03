codeunit 60102 "Test JsonObject"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure JsonObject_Add_Get_TextValue()
    var
        JObj: JsonObject;
        JTok: JsonToken;
    begin
        // Arrange
        Initialize();
        JObj.Add('key', 'hello');

        // Act
        JObj.Get('key', JTok);

        // Assert
        Assert.AreEqual('hello', JTok.AsValue().AsText(), 'JsonObject should store and retrieve text value');
    end;

    [Test]
    procedure JsonObject_Add_Get_IntegerValue()
    var
        JObj: JsonObject;
        JTok: JsonToken;
    begin
        // Arrange
        Initialize();
        JObj.Add('num', 42);

        // Act
        JObj.Get('num', JTok);

        // Assert
        Assert.AreEqual(42, JTok.AsValue().AsInteger(), 'JsonObject should store and retrieve integer value');
    end;

    [Test]
    procedure JsonObject_Add_Get_BooleanValue()
    var
        JObj: JsonObject;
        JTok: JsonToken;
    begin
        // Arrange
        Initialize();
        JObj.Add('flag', true);

        // Act
        JObj.Get('flag', JTok);

        // Assert
        Assert.IsTrue(JTok.AsValue().AsBoolean(), 'JsonObject should store and retrieve boolean value as true');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
