codeunit 56953 "Test Text Operations LowerCase"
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
    procedure Text_LowerCase_ConvertsToLower()
    var
        Result: Text;
    begin
        Initialize();
        Result := LowerCase('HELLO');
        Assert.AreEqual('hello', Result, 'LowerCase must convert "HELLO" to "hello"');
    end;
}
