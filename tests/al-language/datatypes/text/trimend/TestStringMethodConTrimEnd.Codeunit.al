// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-contains--method
// Scope: in-scope
// Runtime: 16.1, Target: Cloud
// String methods (Text type methods, not global functions)

codeunit 56924 "Test String Method Con TrimEnd"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Text.TrimEnd() ──────────────────────────────────────────────────────

    [Test]
    procedure Text_TrimEnd_RemovesTrailingOnly()
    var
        TestString: Text;
        Result: Text;
    begin
        Initialize();
        TestString := '  hello  ';
        Result := TestString.TrimEnd();
        Assert.AreEqual('  hello', Result, 'TrimEnd must remove only trailing spaces');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
