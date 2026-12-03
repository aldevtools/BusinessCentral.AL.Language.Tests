// Scope: in-scope
// Extended Variant type detection — IsGuid, IsDate, IsTime, IsDateTime, IsDuration, IsCode, IsRecord, IsRecordId, IsOption, IsInteger, IsDecimal, IsBoolean, IsText, IsBigInteger, IsFieldRef, IsTransactionType, IsEnum
// Fixtures: ALT Universal (60000), ALT Status (60009)

codeunit 57031 "Test Variant Extend IsRecordId"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Variant RecordId Detection ───────────────────────────────────────────

    [Test]
    procedure Variant_IsRecordId_ReturnsTrue_WhenAssignedRecordId()
    var
        V: Variant;
        RId: RecordId;
    begin
        Initialize();
        V := RId;
        Assert.IsTrue(V.IsRecordId(), 'Variant must report IsRecordId=true after assigning a RecordId');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
