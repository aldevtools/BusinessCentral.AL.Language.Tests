// Scope: in-scope
// Extended Variant type detection — IsGuid, IsDate, IsTime, IsDateTime, IsDuration, IsCode, IsRecord, IsRecordId, IsOption, IsInteger, IsDecimal, IsBoolean, IsText, IsBigInteger, IsFieldRef, IsTransactionType, IsEnum
// Fixtures: ALT Universal (60000), ALT Status (60009)

codeunit 60123 "Test Variant Extended"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Variant GUID Detection ───────────────────────────────────────────────

    [Test]
    procedure Variant_IsGuid_ReturnsTrue_WhenAssignedGuid()
    var
        V: Variant;
        G: Guid;
    begin
        Initialize();
        G := CreateGuid();
        V := G;
        Assert.IsTrue(V.IsGuid(), 'Variant must report IsGuid=true after assigning a GUID');
    end;

    [Test]
    procedure Variant_IsGuid_ReturnsFalse_WhenAssignedInteger()
    var
        V: Variant;
    begin
        Initialize();
        V := 42;
        Assert.IsFalse(V.IsGuid(), 'Variant must report IsGuid=false after assigning integer 42');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
