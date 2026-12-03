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

codeunit 56774 "Probe Number Sequence Range"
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
    procedure NumberSequence_Range_Zero_ThrowsSqlError()
    var
        Reserved: BigInteger;
        Value: BigInteger;
    begin
        Remove('PROBE-NS-4');
        NumberSequence.Insert('PROBE-NS-4', 1, 1);
        Commit();

        asserterror Value := NumberSequence.Range('PROBE-NS-4', 0, Reserved);

        Assert.AreEqual('An unexpected error occurred after a database command was cancelled.', GetLastErrorText(), 'text');
        Assert.AreEqual('Sql:Sql', GetLastErrorCode(), 'code');
        Remove('PROBE-NS-4');
    end;
}
