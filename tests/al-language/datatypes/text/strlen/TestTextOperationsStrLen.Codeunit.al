codeunit 56951 "Test Text Operations StrLen"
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
    procedure Text_StrLen_ReturnsLength()
    var
        Len: Integer;
    begin
        Initialize();
        Len := StrLen('hello');
        Assert.AreEqual(5, Len, 'StrLen of "hello" must return 5');
    end;
}
