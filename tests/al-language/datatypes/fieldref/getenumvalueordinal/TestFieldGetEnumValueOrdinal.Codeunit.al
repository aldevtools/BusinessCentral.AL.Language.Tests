// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-data-type
// Scope: in-scope
// Fixtures used: ALT Universal (60000, field 15 = "Status Field" Enum "ALT Status"), ALT Status enum (values: ' ', Draft, Active, Closed, Archived)

codeunit 56659 "Test Field GetEnumValueOrdinal"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure FieldRef_GetEnumValueOrdinal_ByIndex_ReturnsOrdinal()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Ordinal: Integer;
    begin
        Initialize();
        RecRef.Open(60000);
        FldRef := RecRef.Field(15);
        // Index 1 (1-based) returns ordinal of first enum value (space) = 0
        Ordinal := FldRef.GetEnumValueOrdinal(1);
        Assert.AreEqual(0, Ordinal, 'GetEnumValueOrdinal(1) must return ordinal value 0');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
