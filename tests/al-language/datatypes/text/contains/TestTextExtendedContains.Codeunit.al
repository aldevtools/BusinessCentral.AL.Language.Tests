codeunit 56938 "Test Text Extended Contains"
{
    Subtype = Test;
    // BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/text/text-data-type
    // Scope: in-scope
    // Runtime: 16.1, Target: Cloud

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;

    // ============================================================================
    // Text.Contains(Substring) - method on Text type
    // ============================================================================

    [Test]
    procedure TextContains_FindsSubstring()
    var
        Text1: Text;
    begin
        Initialize();
        Text1 := 'hello world';
        Assert.IsTrue(Text1.Contains('world'), 'Text.Contains must find "world" in "hello world"');
    end;

    [Test]
    procedure TextContains_DoesNotFindMissingSubstring()
    var
        Text1: Text;
    begin
        Initialize();
        Text1 := 'hello';
        Assert.IsFalse(Text1.Contains('xyz'), 'Text.Contains must return false for non-existent substring');
    end;
}
