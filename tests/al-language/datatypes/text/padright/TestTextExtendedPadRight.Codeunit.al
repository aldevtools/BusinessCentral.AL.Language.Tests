codeunit 56944 "Test Text Extended PadRight"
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
    procedure TextPadRight_WithDefaultSpace()
    var
        Text1: Text;
        Result: Text;
    begin
        Initialize();
        Text1 := 'hi';
        Result := Text1.PadRight(5);
        Assert.AreEqual('hi   ', Result, 'Text.PadRight(5) must pad with 3 spaces on right');
    end;

    [Test]
    procedure TextPadRight_WithCustomChar()
    var
        Text1: Text;
        Result: Text;
    begin
        Initialize();
        Text1 := 'hi';
        Result := Text1.PadRight(5, '#');
        Assert.AreEqual('hi###', Result, 'Text.PadRight(5, ''#'') must pad with 3 "#" on right');
    end;
}
