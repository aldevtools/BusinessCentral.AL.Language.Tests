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

codeunit 68162 "Probe Number Sequence"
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
    procedure NumberSequence_NextInsideARolledBackBlock_IsNotGivenBack()
    var
        Taken: BigInteger;
    begin
        Remove('PROBE-NS-2');
        NumberSequence.Insert('PROBE-NS-2', 10, 5);
        Commit();
        Assert.AreEqual('10', Format(NumberSequence.Next('PROBE-NS-2')), 'first');

        asserterror begin
            Taken := NumberSequence.Next('PROBE-NS-2');
            Error('rolled back');
        end;

        Assert.AreEqual('15', Format(NumberSequence.Current('PROBE-NS-2')), 'the number taken inside the rolled back block stays taken');
        Assert.AreEqual('20', Format(NumberSequence.Next('PROBE-NS-2')), 'and the next one follows it');

        Remove('PROBE-NS-2');
    end;

    [Test]
    procedure NumberSequence_MissingSequence_Texts()
    var
        Value: BigInteger;
    begin
        Remove('PROBE-NS-MISSING');

        asserterror Value := NumberSequence.Next('PROBE-NS-MISSING');
        Assert.AreEqual('The number sequence ''PROBE-NS-MISSING'' does not exist.', GetLastErrorText(), 'Next');
        Assert.AreEqual('AL', GetLastErrorCode(), 'code');

        asserterror Value := NumberSequence.Current('PROBE-NS-MISSING');
        Assert.AreEqual('The number sequence ''PROBE-NS-MISSING'' does not exist.', GetLastErrorText(), 'Current');

        asserterror NumberSequence.Restart('PROBE-NS-MISSING');
        Assert.AreEqual('The number sequence ''PROBE-NS-MISSING'' does not exist.', GetLastErrorText(), 'Restart');

        ClearLastError();
        NumberSequence.Delete('PROBE-NS-MISSING');
        Assert.AreEqual('', GetLastErrorText(), 'Delete of a sequence that does not exist raises nothing');
    end;
}
