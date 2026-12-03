codeunit 56907 "Test BigText Length"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    local procedure Initialize()
    begin
        // Harmless initialization
    end;

    [Test]
    procedure BigText_Length_ReturnsCorrectLength()
    var
        BT: BigText;
        Len: Integer;
    begin
        Initialize();
        BT.AddText('12345');
        Len := BT.Length();
        Assert.AreEqual(5, Len, 'BigText.Length after AddText("12345") must return 5');
    end;
}
