// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-readisolation-method
// Scope: in-scope

codeunit 56749 "Test BC Locking Cont LockTable"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure LockTable_AllowsSubsequentFind()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec."Entry No." := 1; Rec.Insert();
        Rec.LockTable();
        Assert.IsTrue(Rec.FindFirst(), 'FindFirst must work after LockTable()');
        Assert.AreEqual(1, Rec."Entry No.", 'Record must be findable after LockTable');
    end;

    [Test]
    procedure LockTable_WithWaitFalse_CloudSandbox_Throws()
    var
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec."Entry No." := 1; Rec.Insert();
        asserterror Rec.LockTable(false, false);
        Assert.ExpectedError('not supported');
    end;

    local procedure Initialize()
    begin
        ClearLastError();
        Cleanup.Initialize();
    end;
}
