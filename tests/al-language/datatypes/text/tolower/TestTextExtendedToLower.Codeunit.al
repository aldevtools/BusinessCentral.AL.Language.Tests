codeunit 56946 "Test Text Extended ToLower"
{
    Subtype = Test;
    // BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-data-type
    // Scope: in-scope
    // Runtime: 16.1, Target: Cloud

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;

    [Test]
    procedure TextToLower_ConvertsToLowercase()
    var
        Text1: Text;
        Result: Text;
    begin
        Initialize();
        Text1 := 'HELLO';
        Result := Text1.ToLower();
        Assert.AreEqual('hello', Result, 'Text.ToLower must convert "HELLO" to "hello"');
    end;
}
