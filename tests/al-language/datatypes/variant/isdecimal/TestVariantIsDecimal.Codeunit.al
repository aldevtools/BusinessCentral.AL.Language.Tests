// Scope: in-scope

codeunit 57011 "Test Variant IsDecimal"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Variant_AssignDecimal_IsDecimal()
    var
        V: Variant;
    begin
        Initialize();
        V := 3.14;
        Assert.IsTrue(V.IsDecimal(), 'Variant must report IsDecimal=true after assigning 3.14');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
