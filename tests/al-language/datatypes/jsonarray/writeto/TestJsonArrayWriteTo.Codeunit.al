codeunit 56343 "Test JsonArray WriteTo"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure JsonArray_WriteTo_ProducesArray()
    var
        JArr: JsonArray;
        S: Text;
    begin
        // Arrange
        Initialize();
        JArr.Add(1);
        JArr.Add(2);

        // Act
        JArr.WriteTo(S);

        // Assert
        Assert.IsTrue(S.Contains('['), 'JsonArray.WriteTo should produce JSON array string containing [ bracket');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
