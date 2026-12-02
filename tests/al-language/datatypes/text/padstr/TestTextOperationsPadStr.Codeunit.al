codeunit 56956 "Test Text Operations PadStr"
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
    procedure Text_PadStr_PadsToLength()
    var
        Result: Text;
    begin
        Initialize();
        Result := PadStr('hi', 5, ' ');
        Assert.AreEqual('hi   ', Result, 'PadStr must pad "hi" to length 5 with spaces');
    end;
}
