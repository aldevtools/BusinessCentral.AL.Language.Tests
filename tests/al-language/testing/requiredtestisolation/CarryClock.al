// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-sleep-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-currentdatetime-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/isolatedstorage/isolatedstorage-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (AL Runner PR 10713, ADR-045): the clock when one test codeunit carries data to the next. Codeunit A calls Sleep, inserts a
//   row (SystemCreatedAt), keeps the time in a table row, in IsolatedStorage (module scope) and in a SingleInstance codeunit, then
//   sleeps again after its last write (tail). Codeunit B, the next id, compares CurrentDateTime and Today with everything A left.
//   Sleep is 2000 ms: the measured fact is a relation (not before, not after), so a longer Sleep gives the same answer.
// Harness (see RqIsolationModes.al in this folder): BC 28 and later run a test codeunit without handlers and with TestPermissions =
//   Disabled through the TestRunnerHub, which takes the isolation from RequiredTestIsolation (one session for all codeunits); every
//   other codeunit, and on BC 27 every codeunit, runs under "Test Runner - Isol. Codeunit" (130450). Routes:
//   - Hub, RequiredTestIsolation Disabled, Codeunit, Function (89670-89675, BC 28+ only: BC 27 has no hub).
//   - 130450, A carries through its OnRun trigger (the Sleep and the writes run in OnRun; the tail Sleep is a test), Codeunit
//     isolation (89676, 89677) and RequiredTestIsolation Disabled (89678, 89679; changes nothing under 130450).
//   - A test runner codeunit of our own with TestIsolation = Disabled cannot be run from the corpus CI (the runner is fixed to 130450):
//     not measured.
//   - Past midnight (Today in B after A's day ended) cannot be reached by a test: only the relation "today in B is not before today in A"
//     is measured (same day).
// Measured on BC 27.5, 28.5 and 29.0 (Linux legs; standalone throwaway app on 27.5, 28.5, 29.0 and this file on 29.0 gave the same):
//   - Wherever a value is carried, the clock in B is not behind it: a row inserted after Sleep has SystemCreatedAt not before A's start
//     and not after B's CurrentDateTime; B's CurrentDateTime is not before the time A stored in a table row, in IsolatedStorage, or in a
//     SingleInstance codeunit, and not before the end of A's tail Sleep; Today in B is not before Today in A. Sleep did move the
//     clock by its duration, to within 10 ms (A: slept the sleep within 10 ms). The difference of two CurrentDateTime values can be
//     1 ms SHORTER than the Sleep: measured on BC 29.0, Sleep(2000) gave 1999 ms in 5 of 30 runs and Sleep(20) gave 19 ms in 50 of
//     1000 runs, so "at least the Sleep" does not hold (it also failed in the CI of this file on BC 28.5 and 29.0).
//   - Hub, Disabled: A's row, marks, IsolatedStorage value and tail mark (written by a test after the last insert) all reach B.
//   - Hub, Codeunit and Function isolation: the row, the marks and the IsolatedStorage value do not reach B (rolled back). The
//     SingleInstance codeunit holds a time in B, and that time is not after B's clock. NOT shown: that it is the time of B's own A. The
//     hub runs all codeunits in one session, "CCK Holder" keeps no route, and 89670 (Disabled) fills it first. So the pairs 89672/89673
//     (Codeunit) and 89674/89675 (Function) would give the same answer if only the time of 89670 were kept. 89670/89671 is not affected.
//   - 130450 with OnRun carry (Codeunit isolation or RequiredTestIsolation Disabled): the row, the marks, the IsolatedStorage value
//     and the SingleInstance time written in OnRun reach B; the tail mark written by a test of A does not (rolled back).
//     By HubLegOrder.al (this folder) only the rows of the discovery OnRun stay, so B compares with that run, not with A's own run.
//     The held time of the pair 89678/89679 is not separated from the one 89676 left earlier in the same session.
// Object ids 89660-89663, 89670-89679.
// BC versions: 27.5, 28.5, 29.0
// singleinstance-shared-on-purpose: the subject is the state a SingleInstance codeunit keeps from one test codeunit to the next

table 89660 "CCK Stamp"
{
    DataClassification = SystemMetadata;
    fields { field(1; "Key"; Code[30]) { } }
    keys { key(PK; "Key") { Clustered = true; } }
}

table 89661 "CCK Mark"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Key"; Code[30]) { }
        field(2; Stamp; DateTime) { }
        field(3; "Day"; Date) { }
    }
    keys { key(PK; "Key") { Clustered = true; } }
}

codeunit 89662 "CCK Holder"
{
    SingleInstance = true;
    var
        HeldTime: DateTime;
        HeldDay: Date;

    procedure Hold(T: DateTime; D: Date)
    begin
        HeldTime := T;
        HeldDay := D;
    end;

    procedure Time(): DateTime
    begin
        exit(HeldTime);
    end;

    procedure Day(): Date
    begin
        exit(HeldDay);
    end;
}

codeunit 89663 "CCK Probe"
{
    var
        Holder: Codeunit "CCK Holder";

    local procedure SetMark(K: Code[30]; T: DateTime)
    var
        M: Record "CCK Mark";
    begin
        if M.Get(K) then
            M.Delete();
        M.Init();
        M.Key := K;
        M.Stamp := T;
        M.Day := Today();
        M.Insert();
    end;

    local procedure GetMark(K: Code[30]; var T: DateTime; var D: Date): Boolean
    var
        M: Record "CCK Mark";
    begin
        if not M.Get(K) then
            exit(false);
        T := M.Stamp;
        D := M.Day;
        exit(true);
    end;

    // A: sleep, insert a row, keep the time in a table, IsolatedStorage and a SingleInstance global.
    procedure WriteA(P: Code[10]; SleepMs: Integer; var Observer: Codeunit "Probe Observer")
    var
        S: Record "CCK Stamp";
        T0: DateTime;
        T1: DateTime;
        Back: DateTime;
        Iso: Text;
    begin
        T0 := CurrentDateTime();
        Sleep(SleepMs);
        T1 := CurrentDateTime();
        if S.Get(P + 'ROW') then
            S.Delete();
        S.Init();
        S.Key := P + 'ROW';
        S.Insert();
        S.Get(P + 'ROW');
        SetMark(P + 'T0', T0);
        SetMark(P + 'T1', T1);
        IsolatedStorage.Set(P + 'ISO', Format(CurrentDateTime(), 0, 9), DataScope::Module);
        IsolatedStorage.Get(P + 'ISO', DataScope::Module, Iso);
        Evaluate(Back, Iso, 9);
        Holder.Hold(CurrentDateTime(), Today());
        Observer.Observe(P + ' A slept the sleep within 10 ms', Format(T1 - T0 >= SleepMs - 10));
        Observer.Observe(P + ' A row stamp not before start', Format(S.SystemCreatedAt >= T0));
        Observer.Observe(P + ' A row stamp not after now', Format(S.SystemCreatedAt <= CurrentDateTime()));
        Observer.Observe(P + ' A iso roundtrip within a second', Format(Abs(Back - CurrentDateTime()) < 1000));
    end;

    // Sleep after the last insert; the time goes into a mark.
    procedure TailA(P: Code[10]; SleepMs: Integer; var Observer: Codeunit "Probe Observer")
    var
        T0: DateTime;
        T1: DateTime;
    begin
        T0 := CurrentDateTime();
        Sleep(SleepMs);
        T1 := CurrentDateTime();
        SetMark(P + 'TAIL', T1);
        Observer.Observe(P + ' A tail slept the sleep within 10 ms', Format(T1 - T0 >= SleepMs - 10));
    end;

    procedure ReadB(P: Code[10]; var Observer: Codeunit "Probe Observer")
    var
        S: Record "CCK Stamp";
        T0: DateTime;
        T1: DateTime;
        TT: DateTime;
        D: Date;
        Iso: Text;
        IsoT: DateTime;
        Found: Boolean;
        Now: DateTime;
    begin
        Now := CurrentDateTime();
        Found := S.Get(P + 'ROW');
        Observer.Observe(P + ' B row found', Format(Found));
        if Found then
            Observer.Observe(P + ' B row stamp not after now', Format(S.SystemCreatedAt <= Now));
        if GetMark(P + 'T0', T0, D) and GetMark(P + 'T1', T1, D) then begin
            Observer.Observe(P + ' B marks found', 'Yes');
            Observer.Observe(P + ' B now not before A end', Format(Now >= T1));
            Observer.Observe(P + ' B today not before A today', Format(Today() >= D));
            if Found then
                Observer.Observe(P + ' B row stamp not before A start', Format(S.SystemCreatedAt >= T0));
        end else
            Observer.Observe(P + ' B marks found', 'No');
        if GetMark(P + 'TAIL', TT, D) then
            Observer.Observe(P + ' B now not before A tail', Format(Now >= TT))
        else
            Observer.Observe(P + ' B tail found', 'No');
        if IsolatedStorage.Get(P + 'ISO', DataScope::Module, Iso) then begin
            Evaluate(IsoT, Iso, 9);
            Observer.Observe(P + ' B iso time found', 'Yes');
            Observer.Observe(P + ' B iso time not after now', Format(IsoT <= Now));
        end else
            Observer.Observe(P + ' B iso time found', 'No');
        if Holder.Time() <> 0DT then begin
            Observer.Observe(P + ' B held time found', 'Yes');
            Observer.Observe(P + ' B held time not after now', Format(Holder.Time() <= Now));
            Observer.Observe(P + ' B held day not after today', Format(Holder.Day() <= Today()));
        end else
            Observer.Observe(P + ' B held time found', 'No');
    end;
}

#if BC28PLUS // BC 27 legs have no TestRunnerHub (every codeunit runs under 130450)
codeunit 89670 "CCK Hub Dis A"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;
    var
        Probe: Codeunit "CCK Probe";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure A1_Short()
    begin
        Probe.WriteA('HD', 2000, Observer);
    end;

    [Test]
    procedure A2_Tail()
    begin
        Probe.TailA('HD', 2000, Observer);
    end;

    [Test]
    procedure A3_Show()
    begin
        Observer.Expect('HD A slept the sleep within 10 ms', 'Yes');
        Observer.Expect('HD A row stamp not before start', 'Yes');
        Observer.Expect('HD A row stamp not after now', 'Yes');
        Observer.Expect('HD A iso roundtrip within a second', 'Yes');
        Observer.Expect('HD A tail slept the sleep within 10 ms', 'Yes');
        Observer.Verify();
    end;
}

codeunit 89671 "CCK Hub Dis B"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;
    var
        Probe: Codeunit "CCK Probe";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure B1_Read()
    begin
        Probe.ReadB('HD', Observer);
        Observer.Expect('HD B row found', 'Yes');
        Observer.Expect('HD B row stamp not after now', 'Yes');
        Observer.Expect('HD B marks found', 'Yes');
        Observer.Expect('HD B now not before A end', 'Yes');
        Observer.Expect('HD B today not before A today', 'Yes');
        Observer.Expect('HD B row stamp not before A start', 'Yes');
        Observer.Expect('HD B now not before A tail', 'Yes');
        Observer.Expect('HD B iso time found', 'Yes');
        Observer.Expect('HD B iso time not after now', 'Yes');
        Observer.Expect('HD B held time found', 'Yes');
        Observer.Expect('HD B held time not after now', 'Yes');
        Observer.Expect('HD B held day not after today', 'Yes');
        Observer.Verify();
    end;
}

codeunit 89672 "CCK Hub Cu A"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;
    var
        Probe: Codeunit "CCK Probe";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure A1_Short()
    begin
        Probe.WriteA('HC', 2000, Observer);
    end;

    [Test]
    procedure A2_Tail()
    begin
        Probe.TailA('HC', 2000, Observer);
    end;

    [Test]
    procedure A3_Show()
    begin
        Observer.Expect('HC A slept the sleep within 10 ms', 'Yes');
        Observer.Expect('HC A row stamp not before start', 'Yes');
        Observer.Expect('HC A row stamp not after now', 'Yes');
        Observer.Expect('HC A iso roundtrip within a second', 'Yes');
        Observer.Expect('HC A tail slept the sleep within 10 ms', 'Yes');
        Observer.Verify();
    end;
}

codeunit 89673 "CCK Hub Cu B"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;
    var
        Probe: Codeunit "CCK Probe";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure B1_Read()
    begin
        Probe.ReadB('HC', Observer);
        Observer.Expect('HC B row found', 'No');
        Observer.Expect('HC B marks found', 'No');
        Observer.Expect('HC B tail found', 'No');
        Observer.Expect('HC B iso time found', 'No');
        Observer.Expect('HC B held time found', 'Yes');
        Observer.Expect('HC B held time not after now', 'Yes');
        Observer.Expect('HC B held day not after today', 'Yes');
        Observer.Verify();
    end;
}

codeunit 89674 "CCK Hub Fn A"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;
    var
        Probe: Codeunit "CCK Probe";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure A1_Short()
    begin
        Probe.WriteA('HF', 2000, Observer);
    end;

    [Test]
    procedure A2_Tail()
    begin
        Probe.TailA('HF', 2000, Observer);
    end;

    [Test]
    procedure A3_Show()
    begin
        Observer.Expect('HF A slept the sleep within 10 ms', 'Yes');
        Observer.Expect('HF A row stamp not before start', 'Yes');
        Observer.Expect('HF A row stamp not after now', 'Yes');
        Observer.Expect('HF A iso roundtrip within a second', 'Yes');
        Observer.Expect('HF A tail slept the sleep within 10 ms', 'Yes');
        Observer.Verify();
    end;
}

codeunit 89675 "CCK Hub Fn B"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;
    var
        Probe: Codeunit "CCK Probe";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure B1_Read()
    begin
        Probe.ReadB('HF', Observer);
        Observer.Expect('HF B row found', 'No');
        Observer.Expect('HF B marks found', 'No');
        Observer.Expect('HF B tail found', 'No');
        Observer.Expect('HF B iso time found', 'No');
        Observer.Expect('HF B held time found', 'Yes');
        Observer.Expect('HF B held time not after now', 'Yes');
        Observer.Expect('HF B held day not after today', 'Yes');
        Observer.Verify();
    end;
}
#endif

codeunit 89676 "CCK Run Cu A"
{
    Subtype = Test;
    RequiredTestIsolation = Codeunit;
    var
        Probe: Codeunit "CCK Probe";
        Observer: Codeunit "Probe Observer";

    trigger OnRun()
    begin
        Probe.WriteA('RC', 2000, Observer);
    end;

    [Test]
    procedure A1_Tail()
    begin
        Probe.TailA('RC', 2000, Observer);
    end;

    [Test]
    procedure A2_Show()
    begin
        Observer.Expect('RC A slept the sleep within 10 ms', 'Yes');
        Observer.Expect('RC A row stamp not before start', 'Yes');
        Observer.Expect('RC A row stamp not after now', 'Yes');
        Observer.Expect('RC A iso roundtrip within a second', 'Yes');
        Observer.Expect('RC A tail slept the sleep within 10 ms', 'Yes');
        Observer.Verify();
    end;
}

codeunit 89677 "CCK Run Cu B"
{
    Subtype = Test;
    RequiredTestIsolation = Codeunit;
    var
        Probe: Codeunit "CCK Probe";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure B1_Read()
    begin
        Probe.ReadB('RC', Observer);
        Observer.Expect('RC B row found', 'Yes');
        Observer.Expect('RC B row stamp not after now', 'Yes');
        Observer.Expect('RC B marks found', 'Yes');
        Observer.Expect('RC B now not before A end', 'Yes');
        Observer.Expect('RC B today not before A today', 'Yes');
        Observer.Expect('RC B row stamp not before A start', 'Yes');
        Observer.Expect('RC B tail found', 'No');
        Observer.Expect('RC B iso time found', 'Yes');
        Observer.Expect('RC B iso time not after now', 'Yes');
        Observer.Expect('RC B held time found', 'Yes');
        Observer.Expect('RC B held time not after now', 'Yes');
        Observer.Expect('RC B held day not after today', 'Yes');
        Observer.Verify();
    end;
}

codeunit 89678 "CCK Run Dis A"
{
    Subtype = Test;
    RequiredTestIsolation = Disabled;
    var
        Probe: Codeunit "CCK Probe";
        Observer: Codeunit "Probe Observer";

    trigger OnRun()
    begin
        Probe.WriteA('RD', 2000, Observer);
    end;

    [Test]
    procedure A1_Tail()
    begin
        Probe.TailA('RD', 2000, Observer);
    end;

    [Test]
    procedure A2_Show()
    begin
        Observer.Expect('RD A slept the sleep within 10 ms', 'Yes');
        Observer.Expect('RD A row stamp not before start', 'Yes');
        Observer.Expect('RD A row stamp not after now', 'Yes');
        Observer.Expect('RD A iso roundtrip within a second', 'Yes');
        Observer.Expect('RD A tail slept the sleep within 10 ms', 'Yes');
        Observer.Verify();
    end;
}

codeunit 89679 "CCK Run Dis B"
{
    Subtype = Test;
    RequiredTestIsolation = Disabled;
    var
        Probe: Codeunit "CCK Probe";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure B1_Read()
    begin
        Probe.ReadB('RD', Observer);
        Observer.Expect('RD B row found', 'Yes');
        Observer.Expect('RD B row stamp not after now', 'Yes');
        Observer.Expect('RD B marks found', 'Yes');
        Observer.Expect('RD B now not before A end', 'Yes');
        Observer.Expect('RD B today not before A today', 'Yes');
        Observer.Expect('RD B row stamp not before A start', 'Yes');
        Observer.Expect('RD B tail found', 'No');
        Observer.Expect('RD B iso time found', 'Yes');
        Observer.Expect('RD B iso time not after now', 'Yes');
        Observer.Expect('RD B held time found', 'Yes');
        Observer.Expect('RD B held time not after now', 'Yes');
        Observer.Expect('RD B held day not after today', 'Yes');
        Observer.Verify();
    end;
}

