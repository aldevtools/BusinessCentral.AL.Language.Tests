codeunit 56526 "Test Record Filter GetFilter"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_GetFilter_AfterSetRange_ReturnsFilterString()
    var
        Rec: Record "ALT Universal";
        FilterStr: Text;
    begin
        Initialize();
        Rec.SetRange("Entry No.", 1, 3);
        FilterStr := Rec.GetFilter("Entry No.");
        Assert.AreNotEqual('', FilterStr, 'GetFilter after SetRange should return non-empty filter string');
    end;

    [Test]
    procedure Record_GetFilter_AfterReset_ReturnsEmpty()
    var
        Rec: Record "ALT Universal";
        FilterStr: Text;
    begin
        Initialize();
        Rec.SetRange("Entry No.", 1);
        Rec.Reset();
        FilterStr := Rec.GetFilter("Entry No.");
        Assert.AreEqual('', FilterStr, 'GetFilter after Reset should return empty string');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
