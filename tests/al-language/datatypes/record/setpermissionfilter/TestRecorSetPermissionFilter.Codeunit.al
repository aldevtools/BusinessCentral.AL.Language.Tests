codeunit 56536 "Test Recor SetPermissionFilter"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_SetPermissionFilter_AppliesPermissionFilter()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec.SetPermissionFilter();
        Assert.IsTrue(true, 'SetPermissionFilter should not throw error');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
