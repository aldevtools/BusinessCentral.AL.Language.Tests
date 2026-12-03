// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-init-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Triggered (60002), ALT Trigger Log (60003)

codeunit 56567 "Test Record Trigg TableCaption"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_TableCaption_ReturnsCaption()
    var
        Rec: Record "ALT Universal";
        Caption: Text;
    begin
        Initialize();
        Caption := Rec.TableCaption();
        Assert.AreNotEqual('', Caption, 'TableCaption() must return a non-empty caption');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
