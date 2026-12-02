codeunit 56948 "Test Text Extended TrimStart"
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
    procedure TextTrimStart_RemovesLeadingOnly()
    var
        Text1: Text;
        Result: Text;
    begin
        Initialize();
        Text1 := '  hello  ';
        Result := Text1.TrimStart();
        Assert.AreEqual('hello  ', Result, 'Text.TrimStart must remove only leading spaces');
    end;
}
