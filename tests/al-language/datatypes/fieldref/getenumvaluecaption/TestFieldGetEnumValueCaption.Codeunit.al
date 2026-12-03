// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-data-type
// Scope: in-scope
// Fixtures used: ALT Universal (60000, field 15 = "Status Field" Enum "ALT Status"), ALT Status enum (values: ' ', Draft, Active, Closed, Archived)

codeunit 56658 "Test Field GetEnumValueCaption"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure FieldRef_GetEnumValueCaption_ByIndex_ReturnsCaption()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Caption: Text;
    begin
        Initialize();
        RecRef.Open(60000);
        FldRef := RecRef.Field(15);
        // Index 1 (1-based) returns caption for first enum value (space)
        Caption := FldRef.GetEnumValueCaption(1);
        Assert.AreEqual(' ', Caption, 'GetEnumValueCaption(1) must return caption for first enum value');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
