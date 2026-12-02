// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-contains--method
// Scope: in-scope
// Runtime: 16.1, Target: Cloud
// String methods (Text type methods, not global functions)

codeunit 56923 "Test String Method C TrimStart"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Text.TrimStart() ────────────────────────────────────────────────────

    [Test]
    procedure Text_TrimStart_RemovesLeadingOnly()
    var
        TestString: Text;
        Result: Text;
    begin
        Initialize();
        TestString := '  hello  ';
        Result := TestString.TrimStart();
        Assert.AreEqual('hello  ', Result, 'TrimStart must remove only leading spaces');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
