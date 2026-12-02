// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-contains--method
// Scope: in-scope
// Runtime: 16.1, Target: Cloud
// String methods (Text type methods, not global functions)

codeunit 56917 "Test String Method C Substring"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Text.Substring(StartIndex: Integer) ─────────────────────────────────

    [Test]
    procedure Text_Substring_FromIndex()
    var
        TestString: Text;
        Result: Text;
    begin
        Initialize();
        TestString := 'Hello World';
        Result := TestString.Substring(7);
        Assert.AreEqual('World', Result, 'Substring(7) from 1-based position 7 must return "World"');
    end;

    // ── Text.Substring(StartIndex: Integer; Length: Integer) ────────────────

    [Test]
    procedure Text_Substring_WithLength()
    var
        TestString: Text;
        Result: Text;
    begin
        Initialize();
        TestString := 'Hello World';
        Result := TestString.Substring(1, 5);
        Assert.AreEqual('Hello', Result, 'Substring(1,5) must return first 5 chars (1-based)');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
