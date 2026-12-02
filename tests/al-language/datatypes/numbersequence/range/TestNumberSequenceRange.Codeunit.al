// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert (60021)
// BC versions: 27.5+

codeunit 56767 "Test Number Sequence Range"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        SequenceNameLbl: Label 'ALTNumberSequence60995', Locked = true;

    [Test]
    procedure NumberSequence_Range_ReservesRequestedValues()
    // CLAIM: Range returns the first reserved value, leaves Current at the last, and advances Next past the range.
    var
        RangeStart: BigInteger;
    begin
        Initialize();
        NumberSequence.Insert(SequenceNameLbl, 10, 3, false);

        RangeStart := NumberSequence.Range(SequenceNameLbl, 4, false);

        AssertBigIntegerEquals(10, RangeStart,
            'Range must return the first reserved value.');
        AssertBigIntegerEquals(19, NumberSequence.Current(SequenceNameLbl, false),
            'Range must reserve exactly four values using the configured increment.');
        AssertBigIntegerEquals(22, NumberSequence.Next(SequenceNameLbl, false),
            'The next allocation must follow the reserved range.');

        CleanupSequences();
    end;

    [Test]
    procedure NumberSequence_Range_ByRefReportsIncrement()
    // CLAIM: the ByRef Range overload returns the sequence increment with the reserved range.
    var
        Increment: BigInteger;
        RangeStart: BigInteger;
    begin
        Initialize();
        NumberSequence.Insert(SequenceNameLbl, 10, 3, false);

        RangeStart := NumberSequence.Range(SequenceNameLbl, 4, Increment, false);

        AssertBigIntegerEquals(10, RangeStart,
            'The ByRef Range overload must return the first reserved value.');
        AssertBigIntegerEquals(3, Increment,
            'The ByRef Range overload must report the configured increment.');
        AssertBigIntegerEquals(19, NumberSequence.Current(SequenceNameLbl, false),
            'The ByRef Range overload must reserve the requested values.');

        CleanupSequences();
    end;

    local procedure Initialize()
    begin
        CleanupSequences();
        ClearLastError();
    end;

    local procedure CleanupSequences()
    begin
        DeleteIfExists(true);
        DeleteIfExists(false);
    end;

    local procedure DeleteIfExists(CompanySpecific: Boolean)
    begin
        if NumberSequence.Exists(SequenceNameLbl, CompanySpecific) then
            NumberSequence.Delete(SequenceNameLbl, CompanySpecific);
    end;

    local procedure AssertBigIntegerEquals(Expected: BigInteger; Actual: BigInteger; FailureMessage: Text)
    begin
        Assert.AreEqual(Expected, Actual, FailureMessage);
    end;
}
