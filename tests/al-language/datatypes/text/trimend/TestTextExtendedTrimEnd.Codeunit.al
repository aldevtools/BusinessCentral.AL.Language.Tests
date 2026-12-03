codeunit 56949 "Test Text Extended TrimEnd"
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

    [Test]
    procedure TextTrimEnd_RemovesTrailingOnly()
    var
        Text1: Text;
        Result: Text;
    begin
        Initialize();
        Text1 := '  hello  ';
        Result := Text1.TrimEnd();
        Assert.AreEqual('  hello', Result, 'Text.TrimEnd must remove only trailing spaces');
    end;
}
