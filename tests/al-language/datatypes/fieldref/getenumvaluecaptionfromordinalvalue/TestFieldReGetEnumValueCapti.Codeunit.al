// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-data-type
// Scope: in-scope
// Fixtures used: ALT Universal (60000, field 15 = "Status Field" Enum "ALT Status"), ALT Status enum (values: ' ', Draft, Active, Closed, Archived)

codeunit 56661 "Test FieldRe GetEnumValueCapti"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure FieldRef_GetEnumValueCaptionFromOrdinalValue_ReturnsCaption()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Caption: Text;
    begin
        Initialize();
        RecRef.Open(60000);
        FldRef := RecRef.Field(15);
        // Ordinal 1 = Draft enum value
        Caption := FldRef.GetEnumValueCaptionFromOrdinalValue(1);
        Assert.AreEqual('Draft', Caption, 'GetEnumValueCaptionFromOrdinalValue(1) must map to "Draft"');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
