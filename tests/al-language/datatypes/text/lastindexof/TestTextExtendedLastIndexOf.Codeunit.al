codeunit 56942 "Test Text Extended LastIndexOf"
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
    // Text.LastIndexOf(Value [, StartIndex]) - finds last occurrence
    // ============================================================================

    [Test]
    procedure TextLastIndexOf_FindsLastOccurrence()
    var
        Text1: Text;
        Index: Integer;
    begin
        Initialize();
        Text1 := 'hello';
        Index := Text1.LastIndexOf('l');
        Assert.AreEqual(4, Index, 'Text.LastIndexOf must find last "l" at position 4 (1-based)');
    end;

    [Test]
    procedure TextLastIndexOf_NotFound_ReturnsZero()
    var
        Text1: Text;
        Index: Integer;
    begin
        Initialize();
        Text1 := 'hello';
        Index := Text1.LastIndexOf('xyz');
        Assert.AreEqual(0, Index, 'Text.LastIndexOf must return 0 when substring not found');
    end;
}
