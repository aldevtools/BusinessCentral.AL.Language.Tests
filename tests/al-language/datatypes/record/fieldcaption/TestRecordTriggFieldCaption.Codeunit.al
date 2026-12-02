// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-init-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Triggered (60002), ALT Trigger Log (60003)

codeunit 56569 "Test Record Trigg FieldCaption"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_FieldCaption_ReturnsCaption()
    var
        Rec: Record "ALT Universal";
        Caption: Text;
    begin
        Initialize();
        Caption := Rec.FieldCaption(Rec."Entry No.");
        Assert.AreNotEqual('', Caption, 'FieldCaption() must return a non-empty caption');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
