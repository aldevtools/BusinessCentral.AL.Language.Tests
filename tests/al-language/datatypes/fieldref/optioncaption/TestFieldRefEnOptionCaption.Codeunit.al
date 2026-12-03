// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-data-type
// Scope: in-scope
// Fixtures used: ALT Universal (60000, field 15 = "Status Field" Enum "ALT Status"), ALT Status enum (values: ' ', Draft, Active, Closed, Archived)

codeunit 56662 "Test FieldRef En OptionCaption"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure FieldRef_OptionCaption_ReturnsString()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        OptionCaptions: Text;
    begin
        Initialize();
        RecRef.Open(60000);
        FldRef := RecRef.Field(14);  // "Option Field" has OptionCaption
        OptionCaptions := FldRef.OptionCaption();
        Assert.AreNotEqual('', OptionCaptions, 'OptionCaption() must return non-empty string for option field');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
