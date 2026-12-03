codeunit 56930 "Test TextBuilder Clear"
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
    procedure TextBuilder_Clear_EmptiesBuilder()
    var
        TB: TextBuilder;
        Result: Text;
    begin
        Initialize();
        TB.Append('data');
        TB.Clear();
        Result := TB.ToText();
        Assert.AreEqual('', Result, 'TextBuilder.Clear must empty the builder');
    end;
}
