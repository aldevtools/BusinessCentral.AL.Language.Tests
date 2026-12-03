codeunit 56939 "Test Text Extended StartsWith"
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
    // Text.StartsWith(Prefix)
    // ============================================================================

    [Test]
    procedure TextStartsWith_MatchesPrefix()
    var
        Text1: Text;
    begin
        Initialize();
        Text1 := 'hello';
        Assert.IsTrue(Text1.StartsWith('hel'), 'Text.StartsWith must match "hel" prefix');
    end;

    [Test]
    procedure TextStartsWith_RejectsNonMatchingPrefix()
    var
        Text1: Text;
    begin
        Initialize();
        Text1 := 'hello';
        Assert.IsFalse(Text1.StartsWith('world'), 'Text.StartsWith must reject non-matching prefix');
    end;
}
