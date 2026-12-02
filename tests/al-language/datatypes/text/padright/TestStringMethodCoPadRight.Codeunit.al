// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-contains--method
// Scope: in-scope
// Runtime: 16.1, Target: Cloud
// String methods (Text type methods, not global functions)

codeunit 56927 "Test String Method Co PadRight"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Text.PadRight() ─────────────────────────────────────────────────────

    [Test]
    procedure Text_PadRight_PadsWithSpace()
    var
        TestString: Text;
        Result: Text;
    begin
        Initialize();
        TestString := 'hi';
        Result := TestString.PadRight(5);
        Assert.AreEqual('hi   ', Result, 'PadRight(5) must pad "hi" to 5 chars');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
