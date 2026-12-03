codeunit 56929 "Test TextBuilder Length"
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
    procedure TextBuilder_Length_ReturnsCurrentLength()
    var
        TB: TextBuilder;
        Len: Integer;
    begin
        Initialize();
        TB.Append('abc');
        Len := TB.Length();
        Assert.AreEqual(3, Len, 'TextBuilder.Length after Append("abc") must return 3');
    end;
}
