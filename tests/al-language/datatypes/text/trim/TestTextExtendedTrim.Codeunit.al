codeunit 56947 "Test Text Extended Trim"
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
    // Text.Trim() / Text.TrimStart() / Text.TrimEnd()
    // ============================================================================

    [Test]
    procedure TextTrim_RemovesLeadingAndTrailing()
    var
        Text1: Text;
        Result: Text;
    begin
        Initialize();
        Text1 := '  hello  ';
        Result := Text1.Trim();
        Assert.AreEqual('hello', Result, 'Text.Trim must remove leading and trailing spaces');
    end;
}
