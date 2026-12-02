codeunit 56533 "Test Record Filter GetRangeMax"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_GetRangeMax_AfterSetRange_ReturnsMax()
    var
        Rec: Record "ALT Universal";
        MaxVal: Integer;
    begin
        Initialize();
        Rec.SetRange("Entry No.", 3, 7);
        MaxVal := Rec.GetRangeMax("Entry No.");
        Assert.AreEqual(7, MaxVal, 'GetRangeMax should return maximum value from range');
    end;

    [Test]
    procedure Record_GetRangeMax_NoFilter_ThrowsError()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        asserterror Rec.GetRangeMax("Entry No.");
        Assert.IsTrue(true, 'GetRangeMax without filter should throw error');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
