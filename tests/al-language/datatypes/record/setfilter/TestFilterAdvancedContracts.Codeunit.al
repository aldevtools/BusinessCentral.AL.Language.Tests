codeunit 60168 "Test Filter Advanced Contracts"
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
    procedure SetFilter_AndCondition_FiltersCorrectly()
    var
        Rec: Record "ALT Universal";
    begin
        // SetFilter with & operator combines two conditions on same field
        Initialize();
        Rec."Entry No." := 1;
        Rec."Amount Field" := 5;
        Rec.Insert();
        Rec."Entry No." := 2;
        Rec."Amount Field" := 50;
        Rec.Insert();
        Rec."Entry No." := 3;
        Rec."Amount Field" := 150;
        Rec.Insert();
        Rec.SetFilter("Amount Field", '>%1&<%2', 10, 100);
        Assert.AreEqual(1, Rec.Count(), 'SetFilter with >10&<100 must match only Amount=50');
    end;

    [Test]
    procedure SetFilter_WithDatePlaceholder_FiltersCorrectly()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec."Entry No." := 1;
        Rec."Date Field" := 20240101D;
        Rec.Insert();
        Rec."Entry No." := 2;
        Rec."Date Field" := 20240601D;
        Rec.Insert();
        Rec."Entry No." := 3;
        Rec."Date Field" := 20241201D;
        Rec.Insert();
        Rec.SetFilter("Date Field", '<%1', 20240701D);
        Assert.AreEqual(2, Rec.Count(), 'SetFilter with Date placeholder <%1 must match 2 records before Jul 2024');
    end;

    [Test]
    procedure SetFilter_CodeField_WildcardUppercase()
    var
        Rec: Record "ALT Universal";
    begin
        // SetFilter with wildcard on Code field — case-insensitive
        Initialize();
        Rec."Entry No." := 1;
        Rec."Code Field" := 'APPLE';
        Rec.Insert();
        Rec."Entry No." := 2;
        Rec."Code Field" := 'APRICOT';
        Rec.Insert();
        Rec."Entry No." := 3;
        Rec."Code Field" := 'BANANA';
        Rec.Insert();
        Rec.SetFilter("Code Field", 'ap*');
        Assert.AreEqual(2, Rec.Count(), 'SetFilter "ap*" on Code field must match APPLE and APRICOT (case-insensitive)');
    end;

    [Test]
    procedure SetFilter_PipeOr_FiltersCorrectly()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec."Entry No." := 1;
        Rec."Integer Field" := 10;
        Rec.Insert();
        Rec."Entry No." := 2;
        Rec."Integer Field" := 20;
        Rec.Insert();
        Rec."Entry No." := 3;
        Rec."Integer Field" := 30;
        Rec.Insert();
        Rec.SetFilter("Integer Field", '%1|%2', 10, 30);
        Assert.AreEqual(2, Rec.Count(), 'SetFilter with | OR must match exactly 2 records (10 and 30)');
    end;

}
