codeunit 56505 "Test Filter Advanced SetRange"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;
        LibraryUtility: Codeunit ALTFixtureCleanup;

    trigger OnRun()
    begin
    end;

    [Normal]
    procedure Initialize()
    begin
        Cleanup.Initialize();
    end;

    [Test]
    procedure SetRange_ThenSetFilter_SameField_OverwritesPrevious()
    var
        Rec: Record "ALT Universal";
        i: Integer;
    begin
        Initialize();
        for i := 1 to 5 do begin
            Rec."Entry No." := i;
            Rec."Integer Field" := i * 10;
            Rec.Insert();
        end;
        Rec.SetRange("Integer Field", 10, 30);
        Assert.AreEqual(3, Rec.Count(), 'Initial SetRange must count 3 records');
        Rec.SetFilter("Integer Field", '>%1', 30);
        Assert.AreEqual(2, Rec.Count(), 'SetFilter on same field must OVERWRITE SetRange, not combine');
    end;

    [Test]
    procedure SetRange_CodeField_UppercasesFilter()
    var
        Rec: Record "ALT Universal";
    begin
        // SetRange on Code[20] field — should match uppercase 'ABC' when filter is 'abc'
        Initialize();
        Rec."Entry No." := 1;
        Rec."Code Field" := 'ABC';
        Rec.Insert();
        Rec.SetRange("Code Field", 'abc');
        Assert.AreEqual(1, Rec.Count(), 'SetRange on Code[20] must be case-insensitive (abc matches ABC)');
    end;
}
