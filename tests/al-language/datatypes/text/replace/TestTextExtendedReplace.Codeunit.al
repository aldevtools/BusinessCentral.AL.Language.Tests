codeunit 56935 "Test Text Extended Replace"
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
    // Text.Replace(OldStr, NewStr)
    // ============================================================================

    [Test]
    procedure TextReplace_ReplacesSingleCharacter()
    var
        Text1: Text;
        Result: Text;
    begin
        Initialize();
        Text1 := 'hello';
        Result := Text1.Replace('e', 'X');
        Assert.AreEqual('hXllo', Result, 'Text.Replace must replace "e" with "X"');
    end;

    [Test]
    procedure TextReplace_ChainsMultipleReplacements()
    var
        Text1: Text;
        Result: Text;
    begin
        Initialize();
        Text1 := 'hello';
        Result := Text1.Replace('e', 'X').Replace('o', 'X');
        Assert.AreEqual('hXllX', Result, 'Text.Replace chained must replace "e" and "o" with "X"');
    end;

    [Test]
    procedure TextReplace_ReplacesWholeString()
    var
        Text1: Text;
        Result: Text;
    begin
        Initialize();
        Text1 := 'hello';
        Result := Text1.Replace('hello', 'world');
        Assert.AreEqual('world', Result, 'Text.Replace must replace entire string');
    end;
}
