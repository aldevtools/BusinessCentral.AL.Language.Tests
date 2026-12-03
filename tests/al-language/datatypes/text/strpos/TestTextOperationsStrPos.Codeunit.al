codeunit 56950 "Test Text Operations StrPos"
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
    procedure Text_StrPos_FindsSubstring()
    var
        Pos: Integer;
    begin
        Initialize();
        Pos := StrPos('hello', 'llo');
        Assert.AreEqual(3, Pos, 'StrPos must find "llo" at position 3');
    end;

    [Test]
    procedure Text_StrPos_NotFound_ReturnsZero()
    var
        Pos: Integer;
    begin
        Initialize();
        Pos := StrPos('hello', 'xyz');
        Assert.AreEqual(0, Pos, 'StrPos for non-existent substring must return 0');
    end;
}
