// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert (60021)
// BC versions: 27.5+

codeunit 56768 "Test Number Sequence Exists"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        SequenceNameLbl: Label 'ALTNumberSequence60995', Locked = true;

    [Test]
    procedure NumberSequence_Exists_CompanyScopesAreIndependent()
    // CLAIM: company-specific and global sequences with the same name keep independent state.
    begin
        Initialize();

        NumberSequence.Insert(SequenceNameLbl, 1, 1, true);
        NumberSequence.Insert(SequenceNameLbl, 100, 10, false);

        Assert.IsTrue(NumberSequence.Exists(SequenceNameLbl, true),
            'Exists must find the company-specific sequence.');
        Assert.IsTrue(NumberSequence.Exists(SequenceNameLbl, false),
            'Exists must find the global sequence.');
        AssertBigIntegerEquals(1, NumberSequence.Next(SequenceNameLbl, true),
            'The company-specific sequence must retain its own seed.');
        AssertBigIntegerEquals(100, NumberSequence.Next(SequenceNameLbl, false),
            'The global sequence must retain its own seed.');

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
