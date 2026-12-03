// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-readisolation-method
// Scope: in-scope

codeunit 56748 "Test BC Locking Con Consistent"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Consistent_SetTrue_DoesNotThrow()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec.Consistent(true);
        Assert.IsTrue(true, 'Rec.Consistent(true) must not throw');
    end;

    [Test]
    procedure Consistent_SetFalse_IsCallable()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec.Consistent(false);  // must not throw on its own
        Rec.Consistent(true);   // restore
        Assert.IsTrue(true, 'Consistent(false/true) must be callable without throwing in isolation');
    end;

    local procedure Initialize()
    begin
        ClearLastError();
        Cleanup.Initialize();
    end;
}
