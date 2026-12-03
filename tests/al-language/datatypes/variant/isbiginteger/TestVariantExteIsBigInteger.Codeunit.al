// Scope: in-scope
// Extended Variant type detection — IsGuid, IsDate, IsTime, IsDateTime, IsDuration, IsCode, IsRecord, IsRecordId, IsOption, IsInteger, IsDecimal, IsBoolean, IsText, IsBigInteger, IsFieldRef, IsTransactionType, IsEnum
// Fixtures: ALT Universal (60000), ALT Status (60009)

codeunit 57033 "Test Variant Exte IsBigInteger"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Variant_IsBigInteger_ReturnsTrue_WhenAssignedBigInteger()
    var
        V: Variant;
        BI: BigInteger;
    begin
        Initialize();
        BI := 1000000000;
        V := BI;
        Assert.IsTrue(V.IsBigInteger(), 'Variant must report IsBigInteger=true after assigning BigInteger value 1000000000');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;
}
