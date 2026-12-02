codeunit 60055 "Test Record Filter"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setrange-method
    // Scope: in-scope
    // Fixtures used: ALT Universal (60000), ALT Keyed (60006)

    [Test]
    procedure Record_SetRange_SingleValue_FiltersToExactMatch()
    var
        Rec: Record "ALT Universal";
        Count: Integer;
    begin
        Initialize();
        InsertTestRecords(Rec, 1, 3);
        Rec.SetRange("Entry No.", 2);
        Count := 0;
        if Rec.FindSet() then
            repeat
                Count += 1;
            until Rec.Next() = 0;
        Assert.AreEqual(1, Count, 'SetRange with single value should filter to exactly one record');
    end;

    [Test]
    procedure Record_SetRange_RangeFromTo_IncludesBounds()
    var
        Rec: Record "ALT Universal";
        Count: Integer;
    begin
        Initialize();
        InsertTestRecords(Rec, 1, 5);
        Rec.SetRange("Entry No.", 2, 4);
        Count := 0;
        if Rec.FindSet() then
            repeat
                Count += 1;
            until Rec.Next() = 0;
        Assert.AreEqual(3, Count, 'SetRange with bounds should include both min and max values');
    end;

    [Test]
    procedure Record_SetRange_NoArgs_ClearsFilter()
    var
        Rec: Record "ALT Universal";
        Count: Integer;
    begin
        Initialize();
        InsertTestRecords(Rec, 1, 3);
        Rec.SetRange("Entry No.", 1);
        Rec.SetRange("Entry No.");
        Count := 0;
        if Rec.FindSet() then
            repeat
                Count += 1;
            until Rec.Next() = 0;
        Assert.AreEqual(3, Count, 'SetRange with no arguments should clear the filter');
    end;

    [Test]
    procedure Record_SetRange_EmptyRange_NoResults()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        InsertTestRecords(Rec, 1, 2);
        Rec.SetRange("Entry No.", 99);
        Assert.IsTrue(Rec.IsEmpty(), 'SetRange with non-existent value should result in empty recordset');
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
