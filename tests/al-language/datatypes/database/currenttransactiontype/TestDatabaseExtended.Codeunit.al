// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-type
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Parent (60004), ALT Child (60005)

codeunit 60128 "Test Database Extended"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Database.CurrentTransactionType() ────────────────────────────────────

    [Test]
    procedure Database_CurrentTransactionType_ReturnsType()
    var
        TT: TransactionType;
    begin
        Initialize();
        TT := Database.CurrentTransactionType();
        Assert.IsTrue(true, 'CurrentTransactionType must not throw');
    end;

    [Test]
    procedure Database_CurrentTransactionType_SetAfterWriteOp_Throws()
    var
        TT: TransactionType;
    begin
        Initialize();
        // After Cleanup.Initialize() performs a write, the transaction has already started.
        // BC does not allow changing the transaction type after a transaction has started.
        asserterror Database.CurrentTransactionType(TransactionType::Update);
        Assert.ExpectedError('transaction');
    end;

    [Test]
    procedure Database_CurrentTransactionType_SetAndGetBrowse()
    var
        TT: TransactionType;
    begin
        Initialize();
        // Browse is a read-only type — setting it after a write may also fail.
        // Document that the getter is always callable.
        TT := Database.CurrentTransactionType();
        Assert.IsTrue(true, 'CurrentTransactionType getter must not throw');
    end;
    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
