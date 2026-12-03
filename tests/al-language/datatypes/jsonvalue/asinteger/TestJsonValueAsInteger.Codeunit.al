codeunit 56358 "Test JsonValue AsInteger"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure JsonValue_AsInteger_ReturnsInteger()
    var
        JVal: JsonValue;
    begin
        // Arrange
        Initialize();
        JVal.SetValue(42);

        // Act & Assert
        Assert.AreEqual(42, JVal.AsInteger(), 'JsonValue.AsInteger should return the integer value');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
