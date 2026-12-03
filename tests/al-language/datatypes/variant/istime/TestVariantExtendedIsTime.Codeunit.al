// Scope: in-scope
// Extended Variant type detection — IsGuid, IsDate, IsTime, IsDateTime, IsDuration, IsCode, IsRecord, IsRecordId, IsOption, IsInteger, IsDecimal, IsBoolean, IsText, IsBigInteger, IsFieldRef, IsTransactionType, IsEnum
// Fixtures: ALT Universal (60000), ALT Status (60009)

codeunit 57026 "Test Variant Extended IsTime"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Variant_IsTime_ReturnsTrue_WhenAssignedTime()
    var
        V: Variant;
    begin
        Initialize();
        V := Time();
        Assert.IsTrue(V.IsTime(), 'Variant must report IsTime=true after assigning Time()');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
