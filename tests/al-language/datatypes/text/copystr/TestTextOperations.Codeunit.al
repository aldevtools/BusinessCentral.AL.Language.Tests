codeunit 60087 "Test Text Operations"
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
    procedure Text_CopyStr_ExtractsSubstring()
    var
        Result: Text;
    begin
        Initialize();
        Result := CopyStr('hello', 2);
        Assert.AreEqual('ello', Result, 'CopyStr from position 2 must extract "ello"');
    end;

    [Test]
    procedure Text_CopyStr_WithLength_LimitsResult()
    var
        Result: Text;
    begin
        Initialize();
        Result := CopyStr('hello', 1, 3);
        Assert.AreEqual('hel', Result, 'CopyStr with length 3 must return "hel"');
    end;
}
