// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert (60021)
// BC versions: 27.5+

codeunit 60995 "Test Number Sequence"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        SequenceNameLbl: Label 'ALTNumberSequence60995', Locked = true;

    [Test]
    procedure NumberSequence_Next_DefaultScopeHonorsSeedAndIncrement()
    // CLAIM: the default company-specific sequence starts at its seed and advances by its increment.
    begin
        Initialize();

        NumberSequence.Insert(SequenceNameLbl, 5, 2);

        Assert.IsTrue(NumberSequence.Exists(SequenceNameLbl, true),
            'The overload without CompanySpecific must create a company-specific sequence.');
        Assert.IsFalse(NumberSequence.Exists(SequenceNameLbl, false),
            'The overload without CompanySpecific must not create a global sequence.');
        AssertBigIntegerEquals(5, NumberSequence.Next(SequenceNameLbl),
            'The first value from a default-scope sequence must equal its seed.');
        AssertBigIntegerEquals(7, NumberSequence.Next(SequenceNameLbl),
            'The second value from a default-scope sequence must apply its increment.');

        CleanupSequences();
    end;

    [Test]
    procedure NumberSequence_Next_GlobalScopeHonorsSeedAndIncrement()
    // CLAIM: a non-company-specific sequence starts at its seed and advances by its increment.
    begin
        Initialize();

        NumberSequence.Insert(SequenceNameLbl, 10, 3, false);

        AssertBigIntegerEquals(10, NumberSequence.Next(SequenceNameLbl, false),
            'The first value from a global sequence must equal its seed.');
        AssertBigIntegerEquals(13, NumberSequence.Next(SequenceNameLbl, false),
            'The second value from a global sequence must apply its increment.');

        CleanupSequences();
    end;

    [Test]
    procedure NumberSequence_Next_MissingSequenceThrowsWithoutCreatingIt()
    // CLAIM: requesting the next value of a missing sequence throws and does not create it.
    var
        Value: BigInteger;
    begin
        Initialize();

        asserterror Value := NumberSequence.Next(SequenceNameLbl, false);

        Assert.ExpectedError('does not exist');
        Assert.IsFalse(NumberSequence.Exists(SequenceNameLbl, false),
            'A failed Next call must not create the missing sequence.');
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
