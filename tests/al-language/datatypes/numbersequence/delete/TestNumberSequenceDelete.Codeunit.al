// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert (60021)
// BC versions: 27.5+

codeunit 56771 "Test Number Sequence Delete"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        SequenceNameLbl: Label 'ALTNumberSequence60995', Locked = true;

    [Test]
    procedure NumberSequence_Delete_RemovesSequence()
    // CLAIM: Delete removes the selected sequence.
    begin
        Initialize();
        NumberSequence.Insert(SequenceNameLbl, 1, 1, false);
        Assert.IsTrue(NumberSequence.Exists(SequenceNameLbl, false),
            'The sequence must exist before Delete.');

        NumberSequence.Delete(SequenceNameLbl, false);

        Assert.IsFalse(NumberSequence.Exists(SequenceNameLbl, false),
            'Exists must return false after Delete.');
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
}
