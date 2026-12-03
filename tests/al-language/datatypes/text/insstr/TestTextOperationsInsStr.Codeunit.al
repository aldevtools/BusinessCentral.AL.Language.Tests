codeunit 56955 "Test Text Operations InsStr"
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
    procedure Text_InsStr_InsertsSubstring()
    var
        Result: Text;
    begin
        Initialize();
        Result := InsStr('Hello', 'x', 2);
        Assert.AreEqual('Hxello', Result, 'InsStr must insert "x" at position 2');
    end;
}
