codeunit 56932 "Test TextBuilder Remove"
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
    procedure TextBuilder_Remove_RemovesChars()
    var
        TB: TextBuilder;
        Result: Text;
    begin
        Initialize();
        TB.Append('hello');
        TB.Remove(2, 2);
        Result := TB.ToText();
        Assert.AreEqual('hlo', Result, 'TextBuilder.Remove(2, 2) must remove 2 chars starting at position 2 (1-based)');
    end;
}
