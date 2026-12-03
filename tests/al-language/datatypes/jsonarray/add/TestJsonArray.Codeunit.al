codeunit 60103 "Test JsonArray"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure JsonArray_Add_Count_IncreasesCount()
    var
        JArr: JsonArray;
    begin
        // Arrange
        Initialize();

        // Act
        JArr.Add(1);

        // Assert
        Assert.AreEqual(1, JArr.Count(), 'JsonArray.Count should be 1 after adding one element');
    end;

    [Test]
    procedure JsonArray_Add_Multiple_CountMatches()
    var
        JArr: JsonArray;
    begin
        // Arrange
        Initialize();

        // Act
        JArr.Add(1);
        JArr.Add(2);
        JArr.Add(3);

        // Assert
        Assert.AreEqual(3, JArr.Count(), 'JsonArray.Count should match number of added elements');
    end;

    [Test]
    procedure JsonArray_Add_JsonObject_Nested()
    var
        JArr: JsonArray;
        JInner: JsonObject;
    begin
        // Arrange
        Initialize();
        JInner.Add('id', 1);

        // Act
        JArr.Add(JInner);

        // Assert
        Assert.AreEqual(1, JArr.Count(), 'JsonArray.Add should accept JsonObject and increment count');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
