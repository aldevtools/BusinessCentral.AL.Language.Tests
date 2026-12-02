codeunit 56931 "Test TextBuilder Insert"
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
    procedure TextBuilder_Insert_InsertsAtPosition()
    var
        TB: TextBuilder;
        Result: Text;
    begin
        Initialize();
        TB.Append('hllo');
        TB.Insert(2, 'e');
        Result := TB.ToText();
        Assert.AreEqual('hello', Result, 'TextBuilder.Insert(2, "e") must insert "e" before position 2 to form "hello"');
    end;
}
