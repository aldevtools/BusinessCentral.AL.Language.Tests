// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-contains--method
// Scope: in-scope
// Runtime: 16.1, Target: Cloud
// String methods (Text type methods, not global functions)

codeunit 56925 "Test String Method Con Replace"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Text.Replace() ──────────────────────────────────────────────────────

    [Test]
    procedure Text_Replace_SubstituteAll()
    var
        TestString: Text;
        Result: Text;
    begin
        Initialize();
        TestString := 'hello';
        Result := TestString.Replace('e', 'X').Replace('o', 'X');
        Assert.AreEqual('hXllX', Result, 'Replace must substitute all occurrences');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
