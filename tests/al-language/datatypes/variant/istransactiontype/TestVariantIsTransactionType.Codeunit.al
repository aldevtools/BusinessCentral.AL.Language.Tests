// Scope: in-scope
// Extended Variant type detection — IsGuid, IsDate, IsTime, IsDateTime, IsDuration, IsCode, IsRecord, IsRecordId, IsOption, IsInteger, IsDecimal, IsBoolean, IsText, IsBigInteger, IsFieldRef, IsTransactionType, IsEnum
// Fixtures: ALT Universal (60000), ALT Status (60009)

codeunit 57036 "Test Variant IsTransactionType"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Variant TransactionType Detection ────────────────────────────────────

    [Test]
    procedure Variant_IsTransactionType_ReturnsTrue_WhenAssignedTransactionType()
    var
        V: Variant;
        TT: TransactionType;
    begin
        Initialize();
        V := TT;
        Assert.IsTrue(V.IsTransactionType(), 'Variant must report IsTransactionType=true after assigning a TransactionType value');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
