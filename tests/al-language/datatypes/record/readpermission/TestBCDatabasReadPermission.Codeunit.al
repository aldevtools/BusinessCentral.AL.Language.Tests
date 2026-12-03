codeunit 56745 "Test BC Databas ReadPermission"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    trigger OnRun()
    begin
    end;

    [Test]
    procedure Record_ReadPermission_BCRUNNER_ReturnsTrue()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();

        Assert.IsTrue(Rec.ReadPermission(), 'BCRUNNER must have Read permission on ALT Universal test table');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
        ClearLastError();
    end;
}
