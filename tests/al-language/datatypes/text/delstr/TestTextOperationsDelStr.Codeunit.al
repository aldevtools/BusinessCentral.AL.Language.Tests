codeunit 56954 "Test Text Operations DelStr"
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
    procedure Text_DelStr_RemovesSubstring()
    var
        Result: Text;
    begin
        Initialize();
        Result := DelStr('Hello', 2, 1);
        Assert.AreEqual('Hllo', Result, 'DelStr must remove 1 character at position 2');
    end;
}
