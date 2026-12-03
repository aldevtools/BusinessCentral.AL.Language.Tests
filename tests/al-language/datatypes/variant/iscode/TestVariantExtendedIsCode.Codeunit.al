// Scope: in-scope
// Extended Variant type detection — IsGuid, IsDate, IsTime, IsDateTime, IsDuration, IsCode, IsRecord, IsRecordId, IsOption, IsInteger, IsDecimal, IsBoolean, IsText, IsBigInteger, IsFieldRef, IsTransactionType, IsEnum
// Fixtures: ALT Universal (60000), ALT Status (60009)

codeunit 57029 "Test Variant Extended IsCode"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Variant Code Detection ───────────────────────────────────────────────

    [Test]
    procedure Variant_IsCode_ReturnsTrue_WhenAssignedCode()
    var
        V: Variant;
        C: Code[20];
    begin
        Initialize();
        C := 'ABC';
        V := C;
        Assert.IsTrue(V.IsCode(), 'Variant must report IsCode=true after assigning Code[20] ''ABC''');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
