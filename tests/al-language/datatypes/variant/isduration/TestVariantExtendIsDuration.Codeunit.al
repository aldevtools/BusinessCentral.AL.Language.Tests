// Scope: in-scope
// Extended Variant type detection — IsGuid, IsDate, IsTime, IsDateTime, IsDuration, IsCode, IsRecord, IsRecordId, IsOption, IsInteger, IsDecimal, IsBoolean, IsText, IsBigInteger, IsFieldRef, IsTransactionType, IsEnum
// Fixtures: ALT Universal (60000), ALT Status (60009)

codeunit 57028 "Test Variant Extend IsDuration"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Variant Duration Detection ───────────────────────────────────────────

    [Test]
    procedure Variant_IsDuration_ReturnsTrue_WhenAssignedDuration()
    var
        V: Variant;
        Dur: Duration;
    begin
        Initialize();
        Dur := 1000;
        V := Dur;
        Assert.IsTrue(V.IsDuration(), 'Variant must report IsDuration=true after assigning Duration value 1000');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
