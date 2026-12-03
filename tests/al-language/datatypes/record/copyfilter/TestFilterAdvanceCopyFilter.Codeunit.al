codeunit 56509 "Test Filter Advance CopyFilter"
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
    procedure CopyFilter_FromUnfilteredField_IsNoOp()
    var
        Rec1: Record "ALT Universal";
        Rec2: Record "ALT Universal";
    begin
        Initialize();
        Rec2.SetRange("Integer Field", 42);
        Rec1.CopyFilter("Integer Field", Rec2."Integer Field");
        Assert.AreEqual('', Rec2.GetFilter("Integer Field"), 'CopyFilter from unfiltered source must clear target filter');
    end;
}
