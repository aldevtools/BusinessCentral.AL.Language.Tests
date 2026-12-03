// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-readisolation-method
// Scope: in-scope

codeunit 56750 "Test BC Loc RecordLevelLocking"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure RecordLevelLocking_ReturnsBoolean()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Assert.IsTrue(true, 'RecordLevelLocking() must be callable: ' + Format(Rec.RecordLevelLocking()));
    end;

    local procedure Initialize()
    begin
        ClearLastError();
        Cleanup.Initialize();
    end;
}
