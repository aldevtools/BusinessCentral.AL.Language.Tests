codeunit 56952 "Test Text Operations UpperCase"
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
    procedure Text_UpperCase_ConvertsToUpper()
    var
        Result: Text;
    begin
        Initialize();
        Result := UpperCase('hello');
        Assert.AreEqual('HELLO', Result, 'UpperCase must convert "hello" to "HELLO"');
    end;
}
