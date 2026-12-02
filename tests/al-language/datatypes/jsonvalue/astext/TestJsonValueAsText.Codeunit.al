codeunit 56357 "Test JsonValue AsText"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure JsonValue_AsText_ReturnsText()
    var
        JVal: JsonValue;
    begin
        // Arrange
        Initialize();
        JVal.SetValue('hello');

        // Act & Assert
        Assert.AreEqual('hello', JVal.AsText(), 'JsonValue.AsText should return the text value');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
