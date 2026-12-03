// Scope: in-scope
// Extended Variant type detection — IsGuid, IsDate, IsTime, IsDateTime, IsDuration, IsCode, IsRecord, IsRecordId, IsOption, IsInteger, IsDecimal, IsBoolean, IsText, IsBigInteger, IsFieldRef, IsTransactionType, IsEnum
// Fixtures: ALT Universal (60000), ALT Status (60009)

codeunit 57027 "Test Variant Extend IsDateTime"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Variant_IsDateTime_ReturnsTrue_WhenAssignedDateTime()
    var
        V: Variant;
    begin
        Initialize();
        V := CurrentDateTime();
        Assert.IsTrue(V.IsDateTime(), 'Variant must report IsDateTime=true after assigning CurrentDateTime()');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
