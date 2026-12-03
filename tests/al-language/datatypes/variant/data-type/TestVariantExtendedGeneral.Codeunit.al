// Scope: in-scope
// Extended Variant type detection — IsGuid, IsDate, IsTime, IsDateTime, IsDuration, IsCode, IsRecord, IsRecordId, IsOption, IsInteger, IsDecimal, IsBoolean, IsText, IsBigInteger, IsFieldRef, IsTransactionType, IsEnum
// Fixtures: ALT Universal (60000), ALT Status (60009)

codeunit 57037 "Test Variant Extended General"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Variant Type Consistency ────────────────────────────────────────────

    [Test]
    procedure Variant_MultipleTypes_IsConsistentAfterAssignment()
    var
        V: Variant;
    begin
        Initialize();
        V := 100;
        Assert.IsTrue(V.IsInteger(), 'Variant must report IsInteger=true for assigned integer');
        Assert.IsFalse(V.IsText(), 'Variant must report IsText=false when holding integer');

        V := 'text';
        Assert.IsTrue(V.IsText(), 'Variant must report IsText=true after reassignment');
        Assert.IsFalse(V.IsInteger(), 'Variant must report IsInteger=false after reassignment to text');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
