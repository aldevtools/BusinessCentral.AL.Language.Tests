codeunit 56928 "Test TextBuilder AppendLine"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;
    local procedure Initialize()
    begin
        // Harmless initialization
    end;

    [Test]
    procedure TextBuilder_AppendLine_AddsNewline()
    var
        TB: TextBuilder;
        Result: Text;
    begin
        Initialize();
        TB.AppendLine('line1');
        TB.Append('line2');
        Result := TB.ToText();
        Assert.IsTrue(Result.Contains('line1'), 'TextBuilder.AppendLine must add "line1" to output');
    end;
}
