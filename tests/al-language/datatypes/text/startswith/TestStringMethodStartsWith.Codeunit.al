// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-contains--method
// Scope: in-scope
// Runtime: 16.1, Target: Cloud
// String methods (Text type methods, not global functions)

codeunit 56915 "Test String Method StartsWith"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Text.StartsWith() ───────────────────────────────────────────────────

    [Test]
    procedure Text_StartsWith_True()
    var
        TestString: Text;
    begin
        Initialize();
        TestString := 'Hello World';
        Assert.IsTrue(TestString.StartsWith('Hello'), 'StartsWith must return true for matching prefix');
    end;

    [Test]
    procedure Text_StartsWith_False()
    var
        TestString: Text;
    begin
        Initialize();
        TestString := 'Hello World';
        Assert.IsFalse(TestString.StartsWith('World'), 'StartsWith must return false for non-prefix');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
