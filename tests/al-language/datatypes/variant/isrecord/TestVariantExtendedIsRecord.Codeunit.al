// Scope: in-scope
// Extended Variant type detection — IsGuid, IsDate, IsTime, IsDateTime, IsDuration, IsCode, IsRecord, IsRecordId, IsOption, IsInteger, IsDecimal, IsBoolean, IsText, IsBigInteger, IsFieldRef, IsTransactionType, IsEnum
// Fixtures: ALT Universal (60000), ALT Status (60009)

codeunit 57030 "Test Variant Extended IsRecord"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Variant Record Detection ─────────────────────────────────────────────

    [Test]
    procedure Variant_IsRecord_ReturnsTrue_WhenAssignedRecord()
    var
        V: Variant;
        Rec: Record "ALT Universal";
    begin
        Initialize();
        V := Rec;
        Assert.IsTrue(V.IsRecord(), 'Variant must report IsRecord=true after assigning a record');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
