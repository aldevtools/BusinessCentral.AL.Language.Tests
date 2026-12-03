codeunit 56937 "Test Text Extended IndexOf"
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
    // Text.IndexOf(Value [, StartIndex]) - 1-based, returns 0 if not found
    // ============================================================================

    [Test]
    procedure TextIndexOf_FindsSubstring()
    var
        Text1: Text;
        Index: Integer;
    begin
        Initialize();
        Text1 := 'hello';
        Index := Text1.IndexOf('ll');
        Assert.AreEqual(3, Index, 'Text.IndexOf must find "ll" at 1-based position 3');
    end;

    [Test]
    procedure TextIndexOf_NotFound_ReturnsZero()
    var
        Text1: Text;
        Index: Integer;
    begin
        Initialize();
        Text1 := 'hello';
        Index := Text1.IndexOf('xyz');
        Assert.AreEqual(0, Index, 'Text.IndexOf must return 0 when substring not found');
    end;

    [Test]
    procedure TextIndexOf_WithStartIndex()
    var
        Text1: Text;
        Index: Integer;
    begin
        Initialize();
        Text1 := 'hello';
        Index := Text1.IndexOf('l', 3);
        Assert.AreEqual(3, Index, 'Text.IndexOf(l, 3) must find "l" at position 3 or later (1-based)');
    end;
}
