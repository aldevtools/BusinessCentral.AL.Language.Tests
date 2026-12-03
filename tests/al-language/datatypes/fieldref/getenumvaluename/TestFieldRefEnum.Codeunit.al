// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-data-type
// Scope: in-scope
// Fixtures used: ALT Universal (60000, field 15 = "Status Field" Enum "ALT Status"), ALT Status enum (values: ' ', Draft, Active, Closed, Archived)

codeunit 60131 "Test FieldRef Enum"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure FieldRef_GetEnumValueName_ByIndex_ReturnsName()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Name: Text;
    begin
        Initialize();
        RecRef.Open(60000);
        FldRef := RecRef.Field(15);
        // Index 1 (1-based) returns first enum value ' ' (space)
        Name := FldRef.GetEnumValueName(1);
        Assert.AreEqual(' ', Name, 'GetEnumValueName(1) must return first enum value (space)');
    end;

    [Test]
    procedure FieldRef_GetEnumValueName_Index3_ReturnsActive()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Name: Text;
    begin
        Initialize();
        RecRef.Open(60000);
        FldRef := RecRef.Field(15);
        // Index 3 (1-based) returns third enum value "Active"
        Name := FldRef.GetEnumValueName(3);
        Assert.AreEqual('Active', Name, 'GetEnumValueName(3) must return "Active"');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
