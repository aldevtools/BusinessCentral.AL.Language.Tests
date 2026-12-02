codeunit 56905 "Test BigText GetSubText"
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
    procedure BigText_GetSubText_ExtractsChars()
    var
        BT: BigText;
        Extracted: Text;
    begin
        Initialize();
        BT.AddText('Hello World');
        BT.GetSubText(Extracted, 1, 5);
        Assert.AreEqual('Hello', Extracted, 'BigText.GetSubText(1, 5) must extract "Hello"');
    end;

    [Test]
    procedure BigText_GetSubText_FullRange_ReturnsFullText()
    var
        BT: BigText;
        Sub: Text;
    begin
        Initialize();
        BT.AddText('ab');
        BT.GetSubText(Sub, 1, 2);
        Assert.AreEqual('ab', Sub, 'BigText.GetSubText of full range must return full text');
    end;
}
