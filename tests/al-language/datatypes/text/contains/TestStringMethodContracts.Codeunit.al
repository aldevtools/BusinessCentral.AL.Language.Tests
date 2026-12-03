// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-contains--method
// Scope: in-scope
// Runtime: 16.1, Target: Cloud
// String methods (Text type methods, not global functions)

codeunit 60191 "Test String Method Contracts"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Text.Contains() ─────────────────────────────────────────────────────

    [Test]
    procedure Text_Contains_CaseSensitive_True()
    var
        TestString: Text;
    begin
        Initialize();
        TestString := 'Hello World';
        Assert.IsTrue(TestString.Contains('World'), 'Contains must find exact case match');
    end;

    [Test]
    procedure Text_Contains_CaseSensitive_False()
    var
        TestString: Text;
    begin
        Initialize();
        TestString := 'Hello World';
        Assert.IsFalse(TestString.Contains('world'), 'Contains is case-sensitive: lowercase not found in mixed case');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
