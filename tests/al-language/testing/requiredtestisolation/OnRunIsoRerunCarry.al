// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-requiredtestisolation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/isolatedstorage/isolatedstorage-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (al-runner issue 12170): what a LATER codeunit finds in isolated storage when OnRun of a test codeunit with
//   RequiredTestIsolation = Disabled would do something else in its second run than in its first. Per route: a setup codeunit
//   (OnRun sets the key "PS"), three writers (OnRun through "LT IRR Probe"), then a reader without RequiredTestIsolation and a
//   reader with RequiredTestIsolation = Disabled.
//   Writer A: T toggle of an absent key, PS toggle of the key the setup set, S 'first' or 'second', C the count of a SingleInstance
//   codeunit, R the value depends on a table row the first run inserts. Writer B: RC, the same with a Commit after the insert.
//   Writer C: TC and SC, toggle and 'first'/'second' with a Commit at the end of OnRun.
// Harness (see CarryClock.al in this folder): the codeunits with TestPermissions = Disabled run through the TestRunnerHub on BC 28
//   and later (90970-90975); the others run under "Test Runner - Isol. Codeunit" (130450, 90964-90969).
// BC behavior (BC 28.5 and 29.0):
//   - Every later reader, on both routes, with and without RequiredTestIsolation = Disabled, finds the values of ONE run of OnRun:
//     T 'v', PS absent, S 'first', C '1', R and RC 'no row', TC 'v', SC 'first'. A Commit in OnRun changes nothing.
//   - On 130450 the writer's own test sees what the second run of OnRun did: T absent, PS 'v', S 'second', C '1' (the test run is
//     another session than the listing), R and RC 'row there', TC absent, SC 'second'. On the hub, which runs OnRun once, the test
//     sees the same values as a later codeunit.
// Not measured: Company scope with these shapes; a TestRunner with another TestIsolation.
// The disabled reader removes the keys; the table rows stay.
// Object ids 90961-90976.
// BC versions: 27.5, 28.5, 29.0

table 90961 "LT IRR Row"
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

// local objects: the count of the OnRun runs of one session. One per route, each used by that route's writer A alone.
codeunit 90962 "LT IRR Run Count"
{
    SingleInstance = true;

    var
        Runs: Integer;

    procedure Raise(): Integer
    begin
        Runs += 1;
        exit(Runs);
    end;
}

codeunit 90976 "LT IRR Hub Count"
{
    SingleInstance = true;

    var
        Runs: Integer;

    procedure Raise(): Integer
    begin
        Runs += 1;
        exit(Runs);
    end;
}

// local object: the writes under test and the read, shared by both routes; P is the route's prefix.
codeunit 90963 "LT IRR Probe"
{
    procedure WriteA(P: Code[5]; Runs: Integer)
    begin
        Toggle(P + 'T');
        Toggle(P + 'PS');
        SecondValue(P + 'S');
        IsolatedStorage.Set(P + 'C', Format(Runs), DataScope::Module);
        FromRow(P + 'R', false);
    end;

    procedure WriteB(P: Code[5])
    begin
        FromRow(P + 'RC', true);
    end;

    procedure WriteC(P: Code[5])
    begin
        Toggle(P + 'TC');
        SecondValue(P + 'SC');
        Commit();
    end;

    procedure Expect(P: Code[5]; Suffixes: Text; Values: Text; var Observer: Codeunit "Probe Observer")
    var
        Suffix: Text;
        Value: Text;
        I: Integer;
    begin
        foreach Suffix in Suffixes.Split(',') do begin
            I += 1;
            if not IsolatedStorage.Get(P + Suffix, DataScope::Module, Value) then
                Value := 'absent';
            Observer.Observe(Suffix, Value);
            Observer.Expect(Suffix, Values.Split(',').Get(I));
        end;
    end;

    procedure Remove(P: Code[5])
    var
        Suffix: Text;
    begin
        foreach Suffix in 'T,PS,S,C,R,RC,TC,SC'.Split(',') do
            if IsolatedStorage.Contains(P + Suffix, DataScope::Module) then
                IsolatedStorage.Delete(P + Suffix, DataScope::Module);
    end;

    local procedure Toggle(K: Text)
    begin
        if IsolatedStorage.Contains(K, DataScope::Module) then
            IsolatedStorage.Delete(K, DataScope::Module)
        else
            IsolatedStorage.Set(K, 'v', DataScope::Module);
    end;

    local procedure SecondValue(K: Text)
    begin
        if IsolatedStorage.Contains(K, DataScope::Module) then
            IsolatedStorage.Set(K, 'second', DataScope::Module)
        else
            IsolatedStorage.Set(K, 'first', DataScope::Module);
    end;

    local procedure FromRow(K: Code[10]; CommitRow: Boolean)
    var
        Row: Record "LT IRR Row";
    begin
        if Row.Get(K) then
            IsolatedStorage.Set(K, 'row there', DataScope::Module)
        else begin
            Row."Key" := K;
            Row.Insert();
            if CommitRow then
                Commit();
            IsolatedStorage.Set(K, 'no row', DataScope::Module);
        end;
    end;
}

codeunit 90964 "LT IRR Run Setup"
{
    Subtype = Test;
    RequiredTestIsolation = Disabled;

    trigger OnRun()
    begin
        IsolatedStorage.Set('ISRR-PS', 'v', DataScope::Module);
    end;

    [Test]
    procedure IsoRerun_Run_Setup()
    begin
    end;
}

codeunit 90965 "LT IRR Run Writer A"
{
    Subtype = Test;
    RequiredTestIsolation = Disabled;

    trigger OnRun()
    var
        Probe: Codeunit "LT IRR Probe";
        Counter: Codeunit "LT IRR Run Count";
    begin
        Probe.WriteA('ISRR-', Counter.Raise());
    end;

    [Test]
    procedure IsoRerun_Run_WriterA_OwnTestReads()
    var
        Probe: Codeunit "LT IRR Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Probe.Expect('ISRR-', 'T,PS,S,C,R', 'absent,v,second,1,row there', Observer);
        Observer.Verify();
    end;
}

codeunit 90966 "LT IRR Run Writer B"
{
    Subtype = Test;
    RequiredTestIsolation = Disabled;

    trigger OnRun()
    var
        Probe: Codeunit "LT IRR Probe";
    begin
        Probe.WriteB('ISRR-');
    end;

    [Test]
    procedure IsoRerun_Run_WriterB_OwnTestReads()
    var
        Probe: Codeunit "LT IRR Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Probe.Expect('ISRR-', 'RC', 'row there', Observer);
        Observer.Verify();
    end;
}

codeunit 90967 "LT IRR Run Writer C"
{
    Subtype = Test;
    RequiredTestIsolation = Disabled;

    trigger OnRun()
    var
        Probe: Codeunit "LT IRR Probe";
    begin
        Probe.WriteC('ISRR-');
    end;

    [Test]
    procedure IsoRerun_Run_WriterC_OwnTestReads()
    var
        Probe: Codeunit "LT IRR Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Probe.Expect('ISRR-', 'TC,SC', 'absent,second', Observer);
        Observer.Verify();
    end;
}

codeunit 90968 "LT IRR Run Reader"
{
    Subtype = Test;

    [Test]
    procedure IsoRerun_Run_LaterCodeunitReads()
    var
        Probe: Codeunit "LT IRR Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Probe.Expect('ISRR-', 'T,PS,S,C,R', 'v,absent,first,1,no row', Observer);
        Probe.Expect('ISRR-', 'RC', 'no row', Observer);
        Probe.Expect('ISRR-', 'TC,SC', 'v,first', Observer);
        Observer.Verify();
    end;
}

codeunit 90969 "LT IRR Run Reader Dis"
{
    Subtype = Test;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure IsoRerun_Run_LaterDisabledCodeunitReads()
    var
        Probe: Codeunit "LT IRR Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Probe.Expect('ISRR-', 'T,PS,S,C,R', 'v,absent,first,1,no row', Observer);
        Probe.Expect('ISRR-', 'RC', 'no row', Observer);
        Probe.Expect('ISRR-', 'TC,SC', 'v,first', Observer);
        Probe.Remove('ISRR-');
        Observer.Verify();
    end;
}

#if BC28PLUS // BC 27 legs have no TestRunnerHub
codeunit 90970 "LT IRR Hub Setup"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    trigger OnRun()
    begin
        IsolatedStorage.Set('ISRH-PS', 'v', DataScope::Module);
    end;

    [Test]
    procedure IsoRerun_Hub_Setup()
    begin
    end;
}

codeunit 90971 "LT IRR Hub Writer A"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    trigger OnRun()
    var
        Probe: Codeunit "LT IRR Probe";
        Counter: Codeunit "LT IRR Hub Count";
    begin
        Probe.WriteA('ISRH-', Counter.Raise());
    end;

    [Test]
    procedure IsoRerun_Hub_WriterA_OwnTestReads()
    var
        Probe: Codeunit "LT IRR Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Probe.Expect('ISRH-', 'T,PS,S,C,R', 'v,absent,first,1,no row', Observer);
        Observer.Verify();
    end;
}

codeunit 90972 "LT IRR Hub Writer B"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    trigger OnRun()
    var
        Probe: Codeunit "LT IRR Probe";
    begin
        Probe.WriteB('ISRH-');
    end;

    [Test]
    procedure IsoRerun_Hub_WriterB_OwnTestReads()
    var
        Probe: Codeunit "LT IRR Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Probe.Expect('ISRH-', 'RC', 'no row', Observer);
        Observer.Verify();
    end;
}

codeunit 90973 "LT IRR Hub Writer C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    trigger OnRun()
    var
        Probe: Codeunit "LT IRR Probe";
    begin
        Probe.WriteC('ISRH-');
    end;

    [Test]
    procedure IsoRerun_Hub_WriterC_OwnTestReads()
    var
        Probe: Codeunit "LT IRR Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Probe.Expect('ISRH-', 'TC,SC', 'v,first', Observer);
        Observer.Verify();
    end;
}

codeunit 90974 "LT IRR Hub Reader"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure IsoRerun_Hub_LaterCodeunitReads()
    var
        Probe: Codeunit "LT IRR Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Probe.Expect('ISRH-', 'T,PS,S,C,R', 'v,absent,first,1,no row', Observer);
        Probe.Expect('ISRH-', 'RC', 'no row', Observer);
        Probe.Expect('ISRH-', 'TC,SC', 'v,first', Observer);
        Observer.Verify();
    end;
}

codeunit 90975 "LT IRR Hub Reader Dis"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure IsoRerun_Hub_LaterDisabledCodeunitReads()
    var
        Probe: Codeunit "LT IRR Probe";
        Observer: Codeunit "Probe Observer";
    begin
        Probe.Expect('ISRH-', 'T,PS,S,C,R', 'v,absent,first,1,no row', Observer);
        Probe.Expect('ISRH-', 'RC', 'no row', Observer);
        Probe.Expect('ISRH-', 'TC,SC', 'v,first', Observer);
        Probe.Remove('ISRH-');
        Observer.Verify();
    end;
}
#endif
