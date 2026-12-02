codeunit 56945 "Test Text Extended ToUpper"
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

    // ============================================================================
    // Text.ToUpper() / Text.ToLower()
    // ============================================================================

    [Test]
    procedure TextToUpper_ConvertsToUppercase()
    var
        Text1: Text;
        Result: Text;
    begin
        Initialize();
        Text1 := 'hello';
        Result := Text1.ToUpper();
        Assert.AreEqual('HELLO', Result, 'Text.ToUpper must convert "hello" to "HELLO"');
    end;
}
