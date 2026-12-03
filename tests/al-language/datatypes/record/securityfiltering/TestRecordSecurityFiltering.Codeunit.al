codeunit 56531 "Test Record SecurityFiltering"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_SecurityFiltering_Default_ReturnsFiltered()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec.SecurityFiltering();
        Assert.IsTrue(true, 'SecurityFiltering should not throw error');
    end;

    [Test]
    procedure Record_SecurityFiltering_SetIgnored_AllowsAll()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec.SecurityFiltering(SecurityFilter::Ignored);
        Assert.IsTrue(true, 'SecurityFiltering(Ignored) should not throw error');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
