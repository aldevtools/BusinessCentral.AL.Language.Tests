codeunit 56524 "Test Record Filter FilterGroup"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_FilterGroup_DefaultGroup_ReturnsZero()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Assert.AreEqual(0, Rec.FilterGroup(), 'FilterGroup should return 0 by default');
    end;

    [Test]
    procedure Record_FilterGroup_SetGroup2_ReturnsTwo()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec.FilterGroup(2);
        Assert.AreEqual(2, Rec.FilterGroup(), 'FilterGroup should return the set value (2)');
    end;

    [Test]
    procedure Record_FilterGroup_Group2Filters_CombineWithGroup0()
    var
        Rec: Record "ALT Universal";
        Count: Integer;
    begin
        Initialize();
        InsertTestRecords(Rec, 1, 5);
        Rec.FilterGroup(2);
        Rec.SetRange("Entry No.", 1, 3);
        Rec.FilterGroup(0);
        Count := 0;
        if Rec.FindSet() then
            repeat
                Count += 1;
            until Rec.Next() = 0;
        Assert.AreEqual(3, Count, 'FilterGroup(2) filters should apply when FilterGroup is reset to 0');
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
