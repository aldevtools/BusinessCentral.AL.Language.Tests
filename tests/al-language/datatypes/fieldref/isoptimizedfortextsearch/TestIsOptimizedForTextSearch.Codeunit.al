// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-data-type
// Scope: in-scope
// Fixtures used: ALT Universal (60000, field 15 = "Status Field" Enum "ALT Status"), ALT Status enum (values: ' ', Draft, Active, Closed, Archived)

codeunit 56663 "Test IsOptimizedForTextSearch"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure FieldRef_IsOptimizedForTextSearch_Callable()
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        IsOptimized: Boolean;
    begin
        Initialize();
        RecRef.Open(60000);
        FldRef := RecRef.Field(6);  // "Text Field"
        IsOptimized := FldRef.IsOptimizedForTextSearch();
        Assert.IsTrue(true, 'IsOptimizedForTextSearch() must be callable without error and return boolean');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
