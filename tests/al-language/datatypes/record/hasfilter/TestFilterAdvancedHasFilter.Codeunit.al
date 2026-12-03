codeunit 56508 "Test Filter Advanced HasFilter"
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
    procedure HasFilter_AfterFilterGroup2_SetRange_ReturnsTrue()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec.FilterGroup(2);
        Rec.SetRange("Entry No.", 1, 5);
        // Check HasFilter within FilterGroup(2) context to verify filter is active
        Assert.IsTrue(Rec.HasFilter(), 'HasFilter must return true when FilterGroup(2) has an active filter');
        Rec.FilterGroup(0);
    end;
}
