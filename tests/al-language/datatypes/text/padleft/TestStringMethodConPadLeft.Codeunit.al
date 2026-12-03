// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-contains--method
// Scope: in-scope
// Runtime: 16.1, Target: Cloud
// String methods (Text type methods, not global functions)

codeunit 56919 "Test String Method Con PadLeft"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Text.PadLeft() ──────────────────────────────────────────────────────

    [Test]
    procedure Text_PadLeft_PadsWithSpace()
    var
        TestString: Text;
        Result: Text;
    begin
        Initialize();
        TestString := 'hi';
        Result := TestString.PadLeft(5);
        Assert.AreEqual('   hi', Result, 'PadLeft(5) must pad "hi" to 5 chars');
    end;

    // ── Text.PadLeft(Length: Integer; PadChar: Char) ────────────────────────

    [Test]
    procedure Text_PadLeft_WithChar()
    var
        TestString: Text;
        Result: Text;
    begin
        Initialize();
        TestString := 'hi';
        Result := TestString.PadLeft(5, '#');
        Assert.AreEqual('###hi', Result, 'PadLeft(5,"#") must pad with "#"');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
