// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-init-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Triggered (60002), ALT Trigger Log (60003)

codeunit 56572 "Test Record Tri CurrentCompany"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_CurrentCompany_ReturnsCompanyName()
    var
        Rec: Record "ALT Universal";
        CompanyName: Text;
    begin
        Initialize();
        CompanyName := Rec.CurrentCompany();
        Assert.AreNotEqual('', CompanyName, 'CurrentCompany() must return a non-empty company name');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
