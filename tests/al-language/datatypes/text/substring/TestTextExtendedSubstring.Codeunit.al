codeunit 56936 "Test Text Extended Substring"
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
    // Text.Substring(StartIndex [, Length]) - 1-based indexing
    // ============================================================================

    [Test]
    procedure TextSubstring_FromIndexToEnd()
    var
        Text1: Text;
        Result: Text;
    begin
        Initialize();
        Text1 := 'hello';
        Result := Text1.Substring(2);
        Assert.AreEqual('ello', Result, 'Text.Substring(2) must extract from position 2 to end (1-based)');
    end;

    [Test]
    procedure TextSubstring_WithLength()
    var
        Text1: Text;
        Result: Text;
    begin
        Initialize();
        Text1 := 'hello';
        Result := Text1.Substring(2, 3);
        Assert.AreEqual('ell', Result, 'Text.Substring(2, 3) must extract 3 chars starting at position 2 (1-based)');
    end;

    [Test]
    procedure TextSubstring_FromBeginning()
    var
        Text1: Text;
        Result: Text;
    begin
        Initialize();
        Text1 := 'hello';
        Result := Text1.Substring(1, 2);
        Assert.AreEqual('he', Result, 'Text.Substring(1, 2) must extract first 2 characters (1-based)');
    end;
}
