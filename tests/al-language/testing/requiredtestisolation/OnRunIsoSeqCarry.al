// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-requiredtestisolation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/isolatedstorage/isolatedstorage-data-type
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (al-runner issue 12170): what a LATER codeunit finds of the isolated storage and the number sequences that OnRun of a test
//   codeunit with RequiredTestIsolation = Disabled left. Per route three codeunits in id order: the setup (its OnRun sets the keys
//   "PREG" and "PREH" and creates the sequence "OLD", seed 100), the writer (OnRun only, through "LT ISC Probe") and the reader.
// Harness (see CarryClock.al in this folder): a codeunit without handlers and with TestPermissions = Disabled runs through the
//   TestRunnerHub on BC 28 and later (90846-90848); the others run under "Test Runner - Isol. Codeunit" (130450, 90843-90845).
//   The two routes use their own keys and sequences.
// BC behavior (the same on BC 27.5, 28.5 and 29.0; the hub cells BC 28.5 and 29.0):
//   - Both routes: a key that OnRun set is there for the later codeunit (Module and Company scope), a present key that OnRun deleted
//     is gone. A key set, or a present key deleted, only in a SECOND run of OnRun leaves no trace: 130450 rolls that run back, the
//     hub has no second run.
//   - 130450 runs OnRun twice (when it lists the tests and when it runs them): the isolated storage writes of the listing run stay,
//     number sequence takes of both runs stay, so a sequence of seed 100 that OnRun takes from once reads Current = 101. The hub
//     runs OnRun once: Current = 100.
//   - A key that a test of the writer sets is not there on 130450 and is there on the hub.
//   - A key of OnRun that a passing test of the writer deletes is still there for the later codeunit on 130450.
// Not measured: which run's VALUE stays is not asserted (both runs of 130450 store the same text); database-scoped keys; a
//   TestRunner with another TestIsolation.
// The reader removes the keys and sequences; on 130450 that removal is rolled back with its test, so they stay under their own names.
// Object ids 90841-90848.
// BC versions: 27.5, 28.5, 29.0

table 90841 "LT ISC Run"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key"; Code[10]) { }
    }

    keys
    {
        key(PK; "Key") { Clustered = true; }
    }
}

// local object: the writes under test, shared by both routes; P is the route's prefix.
codeunit 90842 "LT ISC Probe"
{
    procedure Setup(P: Code[10])
    begin
        IsolatedStorage.Set(P + 'PREG', 'before', DataScope::Module);
        IsolatedStorage.Set(P + 'PREH', 'before', DataScope::Module);
        if not NumberSequence.Exists(P + 'OLD') then
            NumberSequence.Insert(P + 'OLD', 100, 1);
    end;

    procedure Write(P: Code[10])
    var
        Run: Record "LT ISC Run";
        Taken: BigInteger;
        SecondRun: Boolean;
    begin
        // the row of an earlier run of OnRun that stayed marks this run as the second one
        SecondRun := Run.Get(P);
        if not SecondRun then begin
            Run."Key" := P;
            Run.Insert();
        end;
        if not IsolatedStorage.Contains(P + 'NEW', DataScope::Module) then
            IsolatedStorage.Set(P + 'NEW', 'onrun', DataScope::Module);
        IsolatedStorage.Set(P + 'COMP', 'onrun', DataScope::Company);
        if IsolatedStorage.Contains(P + 'PREG', DataScope::Module) then
            IsolatedStorage.Delete(P + 'PREG', DataScope::Module);
        if SecondRun then begin
            IsolatedStorage.Set(P + 'SECOND', 'onrun', DataScope::Module);
            if IsolatedStorage.Contains(P + 'PREH', DataScope::Module) then
                IsolatedStorage.Delete(P + 'PREH', DataScope::Module);
        end;
        if not NumberSequence.Exists(P + 'SEQ') then
            NumberSequence.Insert(P + 'SEQ', 100, 1);
        Taken := NumberSequence.Next(P + 'SEQ');
        if NumberSequence.Exists(P + 'OLD') then
            Taken := NumberSequence.Next(P + 'OLD');
    end;

    procedure Read(P: Code[10]; var Observer: Codeunit "Probe Observer")
    var
        Suffix: Text;
    begin
        foreach Suffix in 'NEW,PREG,PREH,SECOND,BODY'.Split(',') do
            Observer.Observe(Suffix, Format(IsolatedStorage.Contains(P + Suffix, DataScope::Module)));
        Observer.Observe('COMP', Format(IsolatedStorage.Contains(P + 'COMP', DataScope::Company)));
        ObserveSequence(P + 'SEQ', 'SEQ', Observer);
        ObserveSequence(P + 'OLD', 'OLD', Observer);
    end;

    procedure Remove(P: Code[10])
    var
        Suffix: Text;
    begin
        foreach Suffix in 'NEW,PREG,PREH,SECOND,BODY'.Split(',') do
            if IsolatedStorage.Contains(P + Suffix, DataScope::Module) then
                IsolatedStorage.Delete(P + Suffix, DataScope::Module);
        if IsolatedStorage.Contains(P + 'COMP', DataScope::Company) then
            IsolatedStorage.Delete(P + 'COMP', DataScope::Company);
        if NumberSequence.Exists(P + 'SEQ') then
            NumberSequence.Delete(P + 'SEQ');
        if NumberSequence.Exists(P + 'OLD') then
            NumberSequence.Delete(P + 'OLD');
    end;

    local procedure ObserveSequence(Name: Text; Label: Text; var Observer: Codeunit "Probe Observer")
    begin
        if NumberSequence.Exists(Name) then
            Observer.Observe(Label + ' current', Format(NumberSequence.Current(Name)))
        else
            Observer.Observe(Label + ' current', 'none');
    end;
}

codeunit 90843 "LT ISC Run Setup"
{
    Subtype = Test;
    RequiredTestIsolation = Disabled;

    trigger OnRun()
    var
        Probe: Codeunit "LT ISC Probe";
    begin
        Probe.Setup('ISCR-');
    end;

    [Test]
    procedure IsoSeqCarry_Run_Setup()
    begin
    end;
}

codeunit 90844 "LT ISC Run Writer"
{
    Subtype = Test;
    RequiredTestIsolation = Disabled;

    trigger OnRun()
    var
        Probe: Codeunit "LT ISC Probe";
    begin
        Probe.Write('ISCR-');
    end;

    [Test]
    procedure IsoSeqCarry_Run_TestWrites()
    begin
        IsolatedStorage.Set('ISCR-BODY', 'test', DataScope::Module);
    end;

    // The later codeunit still finds the key: 130450 rolls back what a test changes.
    [Test]
    procedure IsoSeqCarry_Run_TestDeletesKeyOfOnRun()
    begin
        if not IsolatedStorage.Delete('ISCR-NEW', DataScope::Module) then
            Error('the key that OnRun set is not there');
    end;
}

codeunit 90845 "LT ISC Run Reader"
{
    Subtype = Test;

    [Test]
    procedure IsoSeqCarry_Run_LaterCodeunitReads()
    var
        Probe: Codeunit "LT ISC Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Probe.Read('ISCR-', Observer);
        Probe.Remove('ISCR-');
        Observer.Expect('NEW', 'Yes');
        Observer.Expect('PREG', 'No');
        Observer.Expect('PREH', 'Yes');
        Observer.Expect('SECOND', 'No');
        Observer.Expect('BODY', 'No');
        Observer.Expect('COMP', 'Yes');
        Observer.Expect('SEQ current', '101');
        Observer.Expect('OLD current', '101');
        Observer.Verify();
    end;
}

#if BC28PLUS // BC 27 legs have no TestRunnerHub
codeunit 90846 "LT ISC Hub Setup"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    trigger OnRun()
    var
        Probe: Codeunit "LT ISC Probe";
    begin
        Probe.Setup('ISCH-');
    end;

    [Test]
    procedure IsoSeqCarry_Hub_Setup()
    begin
    end;
}

codeunit 90847 "LT ISC Hub Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    trigger OnRun()
    var
        Probe: Codeunit "LT ISC Probe";
    begin
        Probe.Write('ISCH-');
    end;

    [Test]
    procedure IsoSeqCarry_Hub_TestWrites()
    begin
        IsolatedStorage.Set('ISCH-BODY', 'test', DataScope::Module);
    end;
}

codeunit 90848 "LT ISC Hub Reader"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure IsoSeqCarry_Hub_LaterCodeunitReads()
    var
        Probe: Codeunit "LT ISC Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Probe.Read('ISCH-', Observer);
        Probe.Remove('ISCH-');
        Observer.Expect('NEW', 'Yes');
        Observer.Expect('PREG', 'No');
        Observer.Expect('PREH', 'Yes');
        Observer.Expect('SECOND', 'No');
        Observer.Expect('BODY', 'Yes');
        Observer.Expect('COMP', 'Yes');
        Observer.Expect('SEQ current', '100');
        Observer.Expect('OLD current', '100');
        Observer.Verify();
    end;
}
#endif
