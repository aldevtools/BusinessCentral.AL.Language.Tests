// Scope: in-scope

codeunit 57013 "Test Variant IsDate"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Variant_AssignDate_IsDate()
    var
        V: Variant;
    begin
        Initialize();
        V := Today();
        Assert.IsTrue(V.IsDate(), 'Variant must report IsDate=true after assigning Today()');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
