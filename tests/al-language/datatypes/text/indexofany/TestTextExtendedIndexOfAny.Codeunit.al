codeunit 56941 "Test Text Extended IndexOfAny"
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
    // Text.IndexOfAny(Values: List of [Char] [, StartIndex])
    // ============================================================================

    [Test]
    procedure TextIndexOfAny_FindsFirstMatchingChar()
    var
        Text1: Text;
        Chars: List of [Char];
        Index: Integer;
    begin
        Initialize();
        Text1 := 'hello';
        Chars.Add('e');
        Chars.Add('o');
        Index := Text1.IndexOfAny(Chars);
        Assert.AreEqual(2, Index, 'Text.IndexOfAny must find first matching char "e" at position 2 (1-based)');
    end;

    [Test]
    procedure TextIndexOfAny_NoMatch_ReturnsZero()
    var
        Text1: Text;
        Chars: List of [Char];
        Index: Integer;
    begin
        Initialize();
        Text1 := 'hello';
        Chars.Add('x');
        Chars.Add('y');
        Index := Text1.IndexOfAny(Chars);
        Assert.AreEqual(0, Index, 'Text.IndexOfAny must return 0 when no chars match');
    end;
}
