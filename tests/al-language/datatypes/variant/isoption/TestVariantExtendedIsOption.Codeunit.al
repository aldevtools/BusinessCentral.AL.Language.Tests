// Scope: in-scope
// Extended Variant type detection — IsGuid, IsDate, IsTime, IsDateTime, IsDuration, IsCode, IsRecord, IsRecordId, IsOption, IsInteger, IsDecimal, IsBoolean, IsText, IsBigInteger, IsFieldRef, IsTransactionType, IsEnum
// Fixtures: ALT Universal (60000), ALT Status (60009)

codeunit 57023 "Test Variant Extended IsOption"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── Variant Option Detection ─────────────────────────────────────────────

    [Test]
    procedure Variant_IsOption_ReturnsTrue_WhenAssignedOption()
    var
        V: Variant;
        Opt: Option a, b, c;
    begin
        Initialize();
        Opt := 1;
        V := Opt;
        Assert.IsTrue(V.IsOption(), 'Variant must report IsOption=true after assigning an Option value');
    end;

    // ── Variant Enum/Option Detection ───────────────────────────────────────
    // Both Enum and Option types appear as IsOption=true in Variant; AL does not
    // distinguish them at the Variant level.

    [Test]
    procedure Variant_IsOption_ReturnsTrue_WhenAssignedEnum()
    var
        V: Variant;
        E: Enum "ALT Status";
    begin
        Initialize();
        E := "ALT Status"::Active;
        V := E;
        Assert.IsTrue(V.IsOption(), 'Variant must report IsOption=true after assigning an Enum value');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
