// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert (60021)
// BC versions: 27.5+

codeunit 56770 "Test Number Sequence Restart"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        SequenceNameLbl: Label 'ALTNumberSequence60995', Locked = true;

    [Test]
    procedure NumberSequence_Restart_SetsNextValueAndPreservesIncrement()
    // CLAIM: Restart replaces the next value without changing the sequence increment.
    begin
        Initialize();
        NumberSequence.Insert(SequenceNameLbl, 10, 3, false);
        AssertBigIntegerEquals(10, NumberSequence.Next(SequenceNameLbl, false),
            'The sequence must allocate its original seed before Restart.');

        NumberSequence.Restart(SequenceNameLbl, 50, false);

        AssertBigIntegerEquals(50, NumberSequence.Next(SequenceNameLbl, false),
            'The first value after Restart must equal the new seed.');
        AssertBigIntegerEquals(53, NumberSequence.Next(SequenceNameLbl, false),
            'Restart must preserve the configured increment.');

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
