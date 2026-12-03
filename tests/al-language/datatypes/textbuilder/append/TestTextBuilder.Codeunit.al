codeunit 60088 "Test TextBuilder"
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
    procedure TextBuilder_Append_SingleString_Builds()
    var
        TB: TextBuilder;
        Result: Text;
    begin
        Initialize();
        TB.Append('hello');
        Result := TB.ToText();
        Assert.AreEqual('hello', Result, 'TextBuilder.Append must add "hello" to builder');
    end;

    [Test]
    procedure TextBuilder_Append_MultipleStrings_Concatenates()
    var
        TB: TextBuilder;
        Result: Text;
    begin
        Initialize();
        TB.Append('foo');
        TB.Append('bar');
        Result := TB.ToText();
        Assert.AreEqual('foobar', Result, 'TextBuilder.Append twice must concatenate "foo" and "bar"');
    end;
}
