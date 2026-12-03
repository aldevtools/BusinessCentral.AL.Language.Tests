// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-contains--method
// Scope: in-scope
// Runtime: 16.1, Target: Cloud
// String methods (Text type methods, not global functions)

codeunit 56920 "Test String Method Con ToUpper"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Text.ToUpper() ──────────────────────────────────────────────────────

    [Test]
    procedure Text_ToUpper_ConvertsAll()
    var
        TestString: Text;
        Result: Text;
    begin
        Initialize();
        TestString := 'Hello World 123';
        Result := TestString.ToUpper();
        Assert.AreEqual('HELLO WORLD 123', Result, 'ToUpper must uppercase all letters');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
