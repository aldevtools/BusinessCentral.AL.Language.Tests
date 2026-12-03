// Scope: in-scope
// Extended Variant type detection — IsGuid, IsDate, IsTime, IsDateTime, IsDuration, IsCode, IsRecord, IsRecordId, IsOption, IsInteger, IsDecimal, IsBoolean, IsText, IsBigInteger, IsFieldRef, IsTransactionType, IsEnum
// Fixtures: ALT Universal (60000), ALT Status (60009)

codeunit 57035 "Test Variant Extend IsFieldRef"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Variant FieldRef Detection ───────────────────────────────────────────

    [Test]
    procedure Variant_IsFieldRef_ReturnsTrue_WhenAssignedFieldRef()
    var
        V: Variant;
        RecRef: RecordRef;
        FRef: FieldRef;
    begin
        Initialize();
        RecRef.Open(60000);
        FRef := RecRef.Field(1);
        V := FRef;
        Assert.IsTrue(V.IsFieldRef(), 'Variant must report IsFieldRef=true after assigning a FieldRef');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
