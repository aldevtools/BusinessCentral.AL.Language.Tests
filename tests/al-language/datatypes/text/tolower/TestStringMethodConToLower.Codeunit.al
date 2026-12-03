// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-contains--method
// Scope: in-scope
// Runtime: 16.1, Target: Cloud
// String methods (Text type methods, not global functions)

codeunit 56921 "Test String Method Con ToLower"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Text.ToLower() ──────────────────────────────────────────────────────

    [Test]
    procedure Text_ToLower_ConvertsAll()
    var
        TestString: Text;
        Result: Text;
    begin
        Initialize();
        TestString := 'Hello World 123';
        Result := TestString.ToLower();
        Assert.AreEqual('hello world 123', Result, 'ToLower must lowercase all letters');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
