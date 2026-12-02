codeunit 56746 "Test BC Databa WritePermission"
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
    procedure Record_WritePermission_BCRUNNER_ReturnsTrue()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();

        Assert.IsTrue(Rec.WritePermission(), 'BCRUNNER must have Write permission on ALT Universal test table');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
        ClearLastError();
    end;
}
