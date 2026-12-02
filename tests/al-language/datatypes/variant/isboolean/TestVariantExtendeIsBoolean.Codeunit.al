// Scope: in-scope
// Extended Variant type detection — IsGuid, IsDate, IsTime, IsDateTime, IsDuration, IsCode, IsRecord, IsRecordId, IsOption, IsInteger, IsDecimal, IsBoolean, IsText, IsBigInteger, IsFieldRef, IsTransactionType, IsEnum
// Fixtures: ALT Universal (60000), ALT Status (60009)

codeunit 57034 "Test Variant Extende IsBoolean"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Variant Boolean Detection ────────────────────────────────────────────

    [Test]
    procedure Variant_IsBoolean_ReturnsTrue_WhenAssignedBoolean()
    var
        V: Variant;
    begin
        Initialize();
        V := true;
        Assert.IsTrue(V.IsBoolean(), 'Variant must report IsBoolean=true after assigning boolean true');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
