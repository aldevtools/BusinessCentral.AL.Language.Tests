// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-contains--method
// Scope: in-scope
// Runtime: 16.1, Target: Cloud
// String methods (Text type methods, not global functions)

codeunit 56916 "Test String Method Co EndsWith"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Text.EndsWith() ─────────────────────────────────────────────────────

    [Test]
    procedure Text_EndsWith_True()
    var
        TestString: Text;
    begin
        Initialize();
        TestString := 'Hello World';
        Assert.IsTrue(TestString.EndsWith('World'), 'EndsWith must return true for matching suffix');
    end;

    [Test]
    procedure Text_EndsWith_False()
    var
        TestString: Text;
    begin
        Initialize();
        TestString := 'Hello World';
        Assert.IsFalse(TestString.EndsWith('Hello'), 'EndsWith must return false for non-suffix');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
