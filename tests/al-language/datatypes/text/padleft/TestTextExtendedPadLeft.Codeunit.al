codeunit 56943 "Test Text Extended PadLeft"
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
    // Text.PadLeft(Count [, Char]) / Text.PadRight(Count [, Char])
    // ============================================================================

    [Test]
    procedure TextPadLeft_WithDefaultSpace()
    var
        Text1: Text;
        Result: Text;
    begin
        Initialize();
        Text1 := 'hi';
        Result := Text1.PadLeft(5);
        Assert.AreEqual('   hi', Result, 'Text.PadLeft(5) must pad with 3 spaces on left');
    end;

    [Test]
    procedure TextPadLeft_WithCustomChar()
    var
        Text1: Text;
        Result: Text;
    begin
        Initialize();
        Text1 := 'hi';
        Result := Text1.PadLeft(5, '#');
        Assert.AreEqual('###hi', Result, 'Text.PadLeft(5, ''#'') must pad with 3 "#" on left');
    end;
}
