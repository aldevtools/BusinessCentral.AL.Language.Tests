// Scope: in-scope
// Fixtures used: ALT Universal (60000)

codeunit 56751 "Test Database LockTable"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Database_LockTable_DoesNotThrow()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec.LockTable();
        Assert.IsTrue(true, 'LockTable() must not throw exception');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
