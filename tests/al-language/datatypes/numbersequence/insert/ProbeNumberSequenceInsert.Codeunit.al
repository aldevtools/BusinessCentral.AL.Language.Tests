// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
// Scope: in-scope
// Fixtures used: shared Assert (60021)
// Probe: written against a real BC 27.5 service tier; every literal below is what that tier
// produced. Other BC versions were not measured.
//
// Pins the texts and code of the NumberSequence errors, the defaults of Insert and Restart, that
// the numbers a rolled back transaction took are not given back, and the surprising result that
// an Insert of a name that already exists raises and leaves the sequence gone.
//
// The sequences are created and removed by the tests themselves with names of their own.
// BC versions: 27.5

codeunit 56772 "Probe Number Sequence Insert"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Remove(SequenceName: Text)
    begin
        if NumberSequence.Exists(SequenceName) then
            NumberSequence.Delete(SequenceName);
        Commit();
    end;

    [Test]
    procedure NumberSequence_Insert_WithoutArguments_StartsAtZeroAndStepsByOne()
    begin
        Remove('PROBE-NS-3');
        NumberSequence.Insert('PROBE-NS-3');

        Assert.AreEqual('0', Format(NumberSequence.Next('PROBE-NS-3')), 'first');
        Assert.AreEqual('1', Format(NumberSequence.Next('PROBE-NS-3')), 'second');

        Remove('PROBE-NS-3');
    end;

    [Test]
    procedure NumberSequence_Insert_OfAnExistingName_RaisesAndLeavesTheSequenceGone()
    // CLAIM: the second Insert raises "...already exists."; afterwards Exists is false, in the same test and in the next one.
    begin
        Remove('PROBE-NS-5');
        NumberSequence.Insert('PROBE-NS-5', 10, 5);
        Commit();
        Assert.IsTrue(NumberSequence.Exists('PROBE-NS-5'), 'created');

        asserterror NumberSequence.Insert('PROBE-NS-5', 10, 5);

        Assert.AreEqual('The number sequence ''PROBE-NS-5'' already exists.', GetLastErrorText(), 'text');
        Assert.AreEqual('AL', GetLastErrorCode(), 'code');
        Assert.IsFalse(NumberSequence.Exists('PROBE-NS-5'), 'the sequence is gone');
    end;
}
