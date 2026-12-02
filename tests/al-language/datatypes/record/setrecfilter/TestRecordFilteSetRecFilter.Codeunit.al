codeunit 56530 "Test Record Filte SetRecFilter"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_SetRecFilter_SetsCurrentKeyFilter()
    var
        Rec: Record "ALT Universal";
        RecNo: Integer;
    begin
        Initialize();
        InsertTestRecords(Rec, 1, 5);
        RecNo := 5;
        Rec.Get(RecNo);
        Rec.SetRecFilter();
        Assert.IsTrue(Rec.FindFirst(), 'After SetRecFilter, should find current record');
        Assert.AreEqual(RecNo, Rec."Entry No.", 'SetRecFilter should filter to current record');
    end;

    [Test]
    procedure Record_SetRecFilter_LimitsToCurrentRecord()
    var
        Rec: Record "ALT Universal";
        Count: Integer;
    begin
        Initialize();
        InsertTestRecords(Rec, 1, 5);
        Rec.Get(3);
        Rec.SetRecFilter();
        Count := 0;
        if Rec.FindSet() then
            repeat
                Count += 1;
            until Rec.Next() = 0;
        Assert.AreEqual(1, Count, 'SetRecFilter should limit result set to exactly one record');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;

    local procedure InsertTestRecords(var Rec: Record "ALT Universal"; StartNo: Integer; EndNo: Integer)
    var
        i: Integer;
    begin
        for i := StartNo to EndNo do begin
            Rec."Entry No." := i;
            Rec."Integer Field" := i * 10;
            Rec."Text Field" := 'Record ' + Format(i);
            Rec.Insert();
        end;
    end;
}
