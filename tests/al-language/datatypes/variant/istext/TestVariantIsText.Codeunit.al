// Scope: in-scope

codeunit 57010 "Test Variant IsText"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Variant_AssignText_IsText()
    var
        V: Variant;
    begin
        Initialize();
        V := 'hello';
        Assert.IsTrue(V.IsText(), 'Variant must report IsText=true after assigning ''hello''');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
