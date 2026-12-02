// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-readisolation-method
// Scope: in-scope

codeunit 56747 "Test BC Lockin ReadConsistency"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure ReadConsistency_Default_ReturnsFalse()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Assert.IsFalse(Rec.ReadConsistency(), 'ReadConsistency() must return false in BC Cloud');
    end;

    [Test]
    procedure ReadConsistency_AfterInsert_ReturnsFalse()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec."Entry No." := 1; Rec.Insert();
        Assert.IsFalse(Rec.ReadConsistency(), 'ReadConsistency() must still return false in BC Cloud after Insert');
    end;

    local procedure Initialize()
    begin
        ClearLastError();
        Cleanup.Initialize();
    end;
}
