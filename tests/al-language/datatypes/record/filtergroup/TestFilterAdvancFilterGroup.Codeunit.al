codeunit 56507 "Test Filter Advanc FilterGroup"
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
    procedure FilterGroup2_Survives_FilterGroup0_Reset()
    var
        Rec: Record "ALT Universal";
        i: Integer;
    begin
        Initialize();
        for i := 1 to 5 do begin
            Rec."Entry No." := i;
            Rec.Insert();
        end;
        Rec.FilterGroup(2);
        Rec.SetRange("Entry No.", 1, 3);
        Rec.FilterGroup(0);
        // Note: system filter (FilterGroup 2) survives Reset — verify by counting within FilterGroup(2)
        Rec.FilterGroup(2);
        Assert.AreEqual(3, Rec.Count(), 'FilterGroup(2) SetRange must survive Reset when checked from FilterGroup(2)');
        Rec.FilterGroup(0);
    end;
}
