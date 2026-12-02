// Scope: in-scope
// Extended Variant type detection — IsGuid, IsDate, IsTime, IsDateTime, IsDuration, IsCode, IsRecord, IsRecordId, IsOption, IsInteger, IsDecimal, IsBoolean, IsText, IsBigInteger, IsFieldRef, IsTransactionType, IsEnum
// Fixtures: ALT Universal (60000), ALT Status (60009)

codeunit 57032 "Test Variant Extende IsDecimal"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Variant_IsDecimal_ReturnsTrue_WhenAssignedDecimal()
    var
        V: Variant;
        D: Decimal;
    begin
        Initialize();
        D := 3.14;
        V := D;
        Assert.IsTrue(V.IsDecimal(), 'Variant must report IsDecimal=true after assigning decimal 3.14');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
