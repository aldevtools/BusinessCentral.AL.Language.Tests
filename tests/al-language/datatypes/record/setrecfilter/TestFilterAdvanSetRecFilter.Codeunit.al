codeunit 56506 "Test Filter Advan SetRecFilter"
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
    procedure SetRecFilter_AfterGet_ExactRecord()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec."Entry No." := 5;
        Rec."Integer Field" := 99;
        Rec.Insert();
        Rec."Entry No." := 10;
        Rec."Integer Field" := 55;
        Rec.Insert();
        Rec.Get(5);
        Rec.SetRecFilter();
        Assert.AreEqual(1, Rec.Count(), 'SetRecFilter after Get must filter to exactly 1 record');
        Assert.IsTrue(Rec.FindFirst(), 'SetRecFilter + FindFirst must find the record');
        Assert.AreEqual(5, Rec."Entry No.", 'SetRecFilter must be positioned at Entry No=5');
    end;

    [Test]
    procedure SetRecFilter_FindFirst_AlwaysReturnsSameRecord()
    var
        Rec: Record "ALT Universal";
        N1: Integer;
        N2: Integer;
    begin
        Initialize();
        Rec."Entry No." := 7;
        Rec.Insert();
        Rec.Get(7);
        Rec.SetRecFilter();
        Rec.FindFirst();
        N1 := Rec."Entry No.";
        Rec.FindFirst();
        N2 := Rec."Entry No.";
        Assert.AreEqual(N1, N2, 'Two FindFirst calls after SetRecFilter must return same record');
    end;
}
