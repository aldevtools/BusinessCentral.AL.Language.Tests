// Scope: in-scope
// Extended Variant type detection — IsGuid, IsDate, IsTime, IsDateTime, IsDuration, IsCode, IsRecord, IsRecordId, IsOption, IsInteger, IsDecimal, IsBoolean, IsText, IsBigInteger, IsFieldRef, IsTransactionType, IsEnum
// Fixtures: ALT Universal (60000), ALT Status (60009)

codeunit 57022 "Test Variant Extended IsText"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Variant_IsText_ReturnsFalse_WhenAssignedDate()
    var
        V: Variant;
    begin
        Initialize();
        V := Today();
        Assert.IsFalse(V.IsText(), 'Variant must report IsText=false after assigning a date');
    end;

    // ── Variant Text Detection ───────────────────────────────────────────────

    [Test]
    procedure Variant_IsText_ReturnsTrue_WhenAssignedText()
    var
        V: Variant;
    begin
        Initialize();
        V := 'hello';
        Assert.IsTrue(V.IsText(), 'Variant must report IsText=true after assigning text ''hello''');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
