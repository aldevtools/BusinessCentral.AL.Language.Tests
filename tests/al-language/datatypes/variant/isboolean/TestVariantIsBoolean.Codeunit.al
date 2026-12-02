// Scope: in-scope

codeunit 57012 "Test Variant IsBoolean"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Variant_AssignBoolean_IsBoolean()
    var
        V: Variant;
    begin
        Initialize();
        V := true;
        Assert.IsTrue(V.IsBoolean(), 'Variant must report IsBoolean=true after assigning true');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
