codeunit 56532 "Test Record Filter GetRangeMin"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_GetRangeMin_AfterSetRange_ReturnsMin()
    var
        Rec: Record "ALT Universal";
        MinVal: Integer;
    begin
        Initialize();
        Rec.SetRange("Entry No.", 3, 7);
        MinVal := Rec.GetRangeMin("Entry No.");
        Assert.AreEqual(3, MinVal, 'GetRangeMin should return minimum value from range');
    end;

    [Test]
    procedure Record_GetRangeMin_NoFilter_ThrowsError()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        asserterror Rec.GetRangeMin("Entry No.");
        Assert.IsTrue(true, 'GetRangeMin without filter should throw error');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
