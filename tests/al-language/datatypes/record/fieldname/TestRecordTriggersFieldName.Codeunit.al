// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-init-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Triggered (60002), ALT Trigger Log (60003)

codeunit 56568 "Test Record Triggers FieldName"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Record_FieldName_ReturnsFieldName()
    var
        Rec: Record "ALT Universal";
        FieldName: Text;
    begin
        Initialize();
        FieldName := Rec.FieldName(Rec."Entry No.");
        Assert.AreEqual('Entry No.', FieldName, 'FieldName() must return the correct field name');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
