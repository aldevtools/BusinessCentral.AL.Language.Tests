// Scope: in-scope
// Extended Variant type detection — IsGuid, IsDate, IsTime, IsDateTime, IsDuration, IsCode, IsRecord, IsRecordId, IsOption, IsInteger, IsDecimal, IsBoolean, IsText, IsBigInteger, IsFieldRef, IsTransactionType, IsEnum
// Fixtures: ALT Universal (60000), ALT Status (60009)

codeunit 57025 "Test Variant Extended IsDate"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Variant Date/Time Detection ──────────────────────────────────────────

    [Test]
    procedure Variant_IsDate_ReturnsTrue_WhenAssignedDate()
    var
        V: Variant;
    begin
        Initialize();
        V := Today();
        Assert.IsTrue(V.IsDate(), 'Variant must report IsDate=true after assigning Today()');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
