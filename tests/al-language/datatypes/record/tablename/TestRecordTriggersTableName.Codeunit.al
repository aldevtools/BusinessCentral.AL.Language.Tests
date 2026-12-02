// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-init-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Triggered (60002), ALT Trigger Log (60003)

codeunit 56566 "Test Record Triggers TableName"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_TableName_ReturnsCorrectName()
    var
        Rec: Record "ALT Universal";
        TableName: Text;
    begin
        Initialize();
        TableName := Rec.TableName();
        Assert.AreEqual('ALT Universal', TableName, 'TableName() must return the correct table name');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
