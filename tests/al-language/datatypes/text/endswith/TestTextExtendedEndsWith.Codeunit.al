codeunit 56940 "Test Text Extended EndsWith"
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
    // Text.EndsWith(Suffix)
    // ============================================================================

    [Test]
    procedure TextEndsWith_MatchesSuffix()
    var
        Text1: Text;
    begin
        Initialize();
        Text1 := 'hello';
        Assert.IsTrue(Text1.EndsWith('llo'), 'Text.EndsWith must match "llo" suffix');
    end;

    [Test]
    procedure TextEndsWith_RejectsNonMatchingSuffix()
    var
        Text1: Text;
    begin
        Initialize();
        Text1 := 'hello';
        Assert.IsFalse(Text1.EndsWith('hel'), 'Text.EndsWith must reject non-matching suffix');
    end;
}
