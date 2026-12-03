// Scope: in-scope
// Extended Variant type detection — IsGuid, IsDate, IsTime, IsDateTime, IsDuration, IsCode, IsRecord, IsRecordId, IsOption, IsInteger, IsDecimal, IsBoolean, IsText, IsBigInteger, IsFieldRef, IsTransactionType, IsEnum
// Fixtures: ALT Universal (60000), ALT Status (60009)

codeunit 57024 "Test Variant Extende IsInteger"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Variant Numeric Detection ────────────────────────────────────────────

    [Test]
    procedure Variant_IsInteger_ReturnsTrue_WhenAssignedInteger()
    var
        V: Variant;
    begin
        Initialize();
        V := 42;
        Assert.IsTrue(V.IsInteger(), 'Variant must report IsInteger=true after assigning integer 42');
    end;

    [Test]
    procedure Variant_IsInteger_ReturnsFalse_WhenAssignedDecimal()
    var
        V: Variant;
        D: Decimal;
    begin
        Initialize();
        D := 1.5;
        V := D;
        Assert.IsFalse(V.IsInteger(), 'Variant must report IsInteger=false after assigning decimal 1.5');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
