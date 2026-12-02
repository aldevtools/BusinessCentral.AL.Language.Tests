// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-data-type
// Scope: in-scope
// Fixtures used: ALT Universal (60000, field 15 = "Status Field" Enum "ALT Status"), ALT Status enum (values: ' ', Draft, Active, Closed, Archived)

codeunit 56660 "Test FieldRef E GetEnumValueNa"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure FieldRef_GetEnumValueNameFromOrdinalValue_ReturnsName()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Name: Text;
    begin
        Initialize();
        RecRef.Open(60000);
        FldRef := RecRef.Field(15);
        // Ordinal 2 = Active enum value
        Name := FldRef.GetEnumValueNameFromOrdinalValue(2);
        Assert.AreEqual('Active', Name, 'GetEnumValueNameFromOrdinalValue(2) must map to "Active"');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
