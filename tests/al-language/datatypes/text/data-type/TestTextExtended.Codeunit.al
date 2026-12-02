codeunit 60119 "Test Text Extended"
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
    // ConvertStr - replace characters in a string
    // ============================================================================

    [Test]
    procedure ConvertStr_ReplacesCharacters()
    var
        Result: Text;
    begin
        Initialize();
        Result := ConvertStr('hello', 'eo', '--');
        Assert.AreEqual('h-ll-', Result, 'ConvertStr must replace "e" with "-" and "o" with "-"');
    end;

    [Test]
    procedure ConvertStr_MultipleCharacterSubstitution()
    var
        Result: Text;
    begin
        Initialize();
        Result := ConvertStr('hello', 'helo', 'HELO');
        Assert.AreEqual('HELLO', Result, 'ConvertStr must replace each character according to mapping');
    end;

    // ============================================================================
    // DelChr - delete characters
    // ============================================================================

    [Test]
    procedure DelChr_RemoveSpecificCharacter()
    var
        Result: Text;
    begin
        Initialize();
        Result := DelChr('hello', '=', 'e');
        Assert.AreEqual('hllo', Result, 'DelChr must remove all "e" characters');
    end;

    [Test]
    procedure DelChr_TrimLeadingAndTrailingSpaces()
    var
        Result: Text;
    begin
        Initialize();
        Result := DelChr('  hello  ', '<>');
        Assert.AreEqual('hello', Result, 'DelChr with "<>" must trim leading and trailing spaces');
    end;

    [Test]
    procedure DelChr_RemoveAllSpaces()
    var
        Result: Text;
    begin
        Initialize();
        Result := DelChr('h e l l o', '=', ' ');
        Assert.AreEqual('hello', Result, 'DelChr must remove all spaces when specified');
    end;

    // ============================================================================
    // IncStr - increment number at end of string
    // ============================================================================

    [Test]
    procedure IncStr_increments_SimpleNumber()
    var
        Result: Text;
    begin
        Initialize();
        Result := IncStr('ABC1');
        Assert.AreEqual('ABC2', Result, 'IncStr must increment "ABC1" to "ABC2"');
    end;

    [Test]
    procedure IncStr_HandlesCarryOver()
    var
        Result: Text;
    begin
        Initialize();
        Result := IncStr('ABC9');
        Assert.AreEqual('ABC10', Result, 'IncStr must carry over: "ABC9" becomes "ABC10"');
    end;

    [Test]
    procedure IncStr_PaddedNumbers()
    var
        Result: Text;
    begin
        Initialize();
        Result := IncStr('Item 001');
        Assert.AreEqual('Item 002', Result, 'IncStr must increment padded numbers while maintaining format');
    end;

    // ============================================================================
    // MaxStrLen(Variable) - returns max length of Text/Code variable
    // ============================================================================

    [Test]
    procedure MaxStrLen_ReturnsMaxLengthOfTextVariable()
    var
        T: Text[50];
        MaxLen: Integer;
    begin
        Initialize();
        MaxLen := MaxStrLen(T);
        Assert.AreEqual(50, MaxLen, 'MaxStrLen must return 50 for Text[50] variable');
    end;

    [Test]
    procedure MaxStrLen_UnlimitedText_ReturnsMaxInt()
    var
        T: Text;
        MaxLen: Integer;
    begin
        Initialize();
        MaxLen := MaxStrLen(T);
        Assert.AreEqual(2147483647, MaxLen, 'MaxStrLen must return MaxInt (2147483647) for unlimited Text variable');
    end;

    [Test]
    procedure MaxStrLen_CodeVariableReturnsMaxLength()
    var
        C: Code[10];
        MaxLen: Integer;
    begin
        Initialize();
        MaxLen := MaxStrLen(C);
        Assert.AreEqual(10, MaxLen, 'MaxStrLen must return 10 for Code[10] variable');
    end;
}
