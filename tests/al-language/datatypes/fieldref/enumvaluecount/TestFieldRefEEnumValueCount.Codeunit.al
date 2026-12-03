// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-data-type
// Scope: in-scope
// Fixtures used: ALT Universal (60000, field 15 = "Status Field" Enum "ALT Status"), ALT Status enum (values: ' ', Draft, Active, Closed, Archived)

codeunit 56657 "Test FieldRef E EnumValueCount"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── FieldRef Enum Methods ───────────────────────────────────────────────────

    [Test]
    procedure FieldRef_EnumValueCount_ReturnsCount()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        Initialize();
        RecRef.Open(60000);  // ALT Universal
        FldRef := RecRef.Field(15);  // "Status Field" = Enum "ALT Status"
        Assert.AreEqual(5, FldRef.EnumValueCount(), 'EnumValueCount() must return 5 for ALT Status enum');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
