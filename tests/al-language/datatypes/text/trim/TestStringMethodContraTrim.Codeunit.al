// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-contains--method
// Scope: in-scope
// Runtime: 16.1, Target: Cloud
// String methods (Text type methods, not global functions)

codeunit 56922 "Test String Method Contra Trim"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Text.Trim() ─────────────────────────────────────────────────────────

    [Test]
    procedure Text_Trim_RemovesLeadingAndTrailing()
    var
        TestString: Text;
        Result: Text;
    begin
        Initialize();
        TestString := '  hello  ';
        Result := TestString.Trim();
        Assert.AreEqual('hello', Result, 'Trim must remove leading and trailing spaces');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
