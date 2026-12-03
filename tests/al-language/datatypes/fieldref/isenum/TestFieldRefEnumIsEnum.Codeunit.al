// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-data-type
// Scope: in-scope
// Fixtures used: ALT Universal (60000, field 15 = "Status Field" Enum "ALT Status"), ALT Status enum (values: ' ', Draft, Active, Closed, Archived)

codeunit 56656 "Test FieldRef Enum IsEnum"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure FieldRef_IsEnum_EnumField_ReturnsTrue()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        Initialize();
        RecRef.Open(60000);
        FldRef := RecRef.Field(15);  // "Status Field" is an enum field
        Assert.IsTrue(FldRef.IsEnum(), '"Status Field" is an enum field — IsEnum() must return true');
    end;

    [Test]
    procedure FieldRef_IsEnum_IntegerField_ReturnsFalse()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
    begin
        Initialize();
        RecRef.Open(60000);
        FldRef := RecRef.Field(3);  // "Integer Field" is not an enum
        Assert.IsFalse(FldRef.IsEnum(), '"Integer Field" is not an enum — IsEnum() must return false');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
