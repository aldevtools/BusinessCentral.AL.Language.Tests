namespace ALLanguage.IsolationProbe;

using System.TestTools.TestRunner;

// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
//   https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/isolatedstorage/isolatedstorage-data-type
//   https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: NumberSequence.Next / Range and IsolatedStorage.SetEncrypted / Set with DataScope::Company, read by the next test of the
// same test codeunit, under the test runner codeunit with TestIsolation = Function (61300), its TestIsolation = Codeunit control
// (61301) and Microsoft's Test Runner - Isol. Codeunit (130450), as in SqNextFunction.al.
// Fixtures used: "LT SQN Seq" (79350) of SqNextFunction.al; the helper "LT SQF Calls" is in this file.
// Probe (AL Runner issue 8002, a follow-up of corpus pull request 1624): the shapes SqNextFunction.al leaves open. Its E cells
// commit in test a before the sequence call (Initialize), and take one Next. The shape of large suites is the No. Series
// "Sequence" implementation: NumberSequence.Next, reached through a TryFunction, several times in one test, with no Commit().
// Cells, each one test codeunit. Its sequence or key exists before the tests, outside any test isolation: the cell's OnRun makes it
// when it is missing, and under a test runner the AL Test Tool's discovery runs OnRun first through "Test Runner - Get Methods"
// (130452), which sets no TestIsolation (see SeqNextHubFunction.al's header); the run's own OnRun then finds it ('found'). No
// install code: check-install-triggers.py allows none here.
//   - N1, N2, N3: one, two and three NumberSequence.Next in test a, no Commit() in test a;
//   - C1: test a takes Next, test b takes Next again and passes, test c reads (a chained third test), no Commit() in a or b;
//   - T1: two Next calls through a [TryFunction], as the No. Series "Sequence" implementation makes them, no Commit();
//   - R1: NumberSequence.Range(Name, 5) in test a, after the Commit() of Initialize, as SqNextFunction.al's E1 does for Next;
//   - K4: IsolatedStorage.SetEncrypted of a key that existed (DataScope::Module), after the Commit() of Initialize, as K1;
//   - K5: IsolatedStorage.Set of a key that existed with DataScope::Company, after the Commit() of Initialize, as K1.
//   No cell calls the No. Series API itself: it is in Business Foundation, which this app does not depend on; T1 makes its calls.
// Readings, as in SqNextFunction.al: onrun, onrun_calls, initialized, a_start, a_changed, a_taken (comma-separated when test a
// takes more than one number), b_start, b_taken, b_after; C1 adds b_changed and c_start, c_taken, c_after; sequence numbers are
// relative to S, the Current value test a found; key states are 'v0', 'v1' or 'missing'. The sequences of N1-N3, C1, T1 and R1
// are not company-specific (the CompanySpecific argument of NumberSequence is false).
//   - D1, D2 (79390, 79391): the No. Series "Sequence" implementation's own overloads, which take no
//     CompanySpecific argument: Insert(Name, StartingNo - IncrementBy, IncrementBy) in OnRun and Next(Name). Without that
//     argument the sequence is company-specific (session-system/TestNumberSequence.al:15-30 pins it: Exists(Name, true) is true,
//     Exists(Name, false) false). D1 takes two Nexts through a TryFunction, as T1, and D2 one; no Commit() in either.
// Assertions: the last test of each cell builds its reading and "LT SQF Runner" (79393) asserts it for the test runner that runs
// the suite: 61300 (TestIsolation = Function), or 130450 and 61301. Under any other harness (the TestRunnerHub of al runtests, which
// cannot choose a runner) the test stays an observe round and fails with 'OBSERVE runner=<id>; ...'. BC 27.5 observes too.
// The expected readings were measured on BC 28.4 and BC 29 (BC on Linux, OData test-suite driver), under each of the three
// runners; BC 28.4 and BC 29 agree in every row:
//   - NumberSequence state is never undone between the test methods, under any of the three runners: in every N, C, T, R and D
//     cell the next test starts where the earlier one left the sequence (b_start = a_changed) and Next continues from there.
//   - IsolatedStorage (K4, K5) is undone under 61300 only: the next test reads v0 under 61300 and v1 under 130450 and 61301.
//   - D1 and D2: a fresh sequence (Insert(Name, 0, 1), no Next yet) hands out its seed first, so the first pass over it reads
//     a_taken=S,S+1 (D1) or S (D2), and later passes S+1,S+2 or S+1; either reading is accepted, since which runner makes the first
//     pass depends on the run order.
// The cells run only in the Windows nightly, under the three runners of the 79350..79399 range.
// Object ids 79380-79388, 79390, 79391, 79393 and 79394.
// BC versions: 28.4 and 29 measured (BC on Linux); the Windows nightly's build checks them.

// The calls the cells make that "LT SQN Seq" does not have.
codeunit 79380 "LT SQF Calls"
{
    // Next through a TryFunction, as the No. Series "Sequence" implementation calls it; 'failed' when the call fails.
    procedure TryRelNext(Name: Text; Base: BigInteger): Text
    var
        Seq: Codeunit "LT SQN Seq";
        Value: BigInteger;
    begin
        if not TryNext(Name, Value) then
            exit('failed');
        exit(Seq.Offset(Value, Base));
    end;

    [TryFunction]
    local procedure TryNext(Name: Text; var Value: BigInteger)
    begin
        Value := NumberSequence.Next(Name, false);
    end;

    procedure RelRange(Name: Text; Count: Integer; Base: BigInteger): Text
    var
        Seq: Codeunit "LT SQN Seq";
    begin
        if not NumberSequence.Exists(Name, false) then
            exit('missing');
        exit(Seq.Offset(NumberSequence.Range(Name, Count, false), Base));
    end;

    // OnRun of K5: sets the key to v0 with DataScope::Company when it is missing or holds another value, and commits.
    procedure PrepareCompanyKey(KeyName: Text): Text
    var
        Value: Text;
    begin
        if IsolatedStorage.Contains(KeyName, DataScope::Company) then
            if IsolatedStorage.Get(KeyName, DataScope::Company, Value) then
                if Value = 'v0' then
                    exit('found');
        IsolatedStorage.Set(KeyName, 'v0', DataScope::Company);
        Commit();
        exit('set');
    end;

    procedure RelCompanyKey(KeyName: Text): Text
    var
        Value: Text;
    begin
        if not IsolatedStorage.Contains(KeyName, DataScope::Company) then
            exit('missing');
        if not IsolatedStorage.Get(KeyName, DataScope::Company, Value) then
            exit('unreadable');
        exit(Value);
    end;
}

// N1: N1a: one NumberSequence.Next, no Commit(); the test passes. N1b: reads and reports (observe round).
codeunit 79381 "LT SQF N1 One Next"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        OnRunCalls += 1;
        OnRunState := Seq.Prepare(Name(), CompanySpecific());
    end;

    var
        Runner: Codeunit "LT SQF Runner";
        Seq: Codeunit "LT SQN Seq";
        Calls: Codeunit "LT SQF Calls";
        IsInitialized: Boolean;
        Base: BigInteger;
        OnRunCalls: Integer;
        OnRunState: Text;
        StartA: Text;
        ChangedA: Text;
        TakenA: Text;

    [Test]
    procedure N1a_ChangesAndPasses()
    begin
        Initialize();
        StartA := Seq.Rel(Name(), CompanySpecific(), Base);
        TakenA := Seq.RelNext(Name(), CompanySpecific(), Base);
        ChangedA := Seq.Rel(Name(), CompanySpecific(), Base);
    end;

    [Test]
    procedure N1b_ReadsAndReports()
    var
        Readings: Text;
        Reading: Text;
    begin
        Readings := 'onrun=' + OnRunState + '; onrun_calls=' + Format(OnRunCalls) + '; initialized=' + Format(IsInitialized);
        Initialize();
        Reading := StrSubstNo('%1; a_start=%2; a_changed=%3; a_taken=%4%5', Readings, StartA, ChangedA, TakenA,
            '; b_start=' + Seq.Rel(Name(), CompanySpecific(), Base) +
            '; b_taken=' + Seq.RelNext(Name(), CompanySpecific(), Base) +
            '; b_after=' + Seq.Rel(Name(), CompanySpecific(), Base));
#if BC28PLUS
        Runner.Verify(Reading, 'onrun=found; onrun_calls=1; initialized=Yes; a_start=cur=S; a_changed=cur=S+1; a_taken=S+1; b_start=cur=S+1; b_taken=S+2; b_after=cur=S+2',
            'onrun=found; onrun_calls=1; initialized=Yes; a_start=cur=S; a_changed=cur=S+1; a_taken=S+1; b_start=cur=S+1; b_taken=S+2; b_after=cur=S+2');
#else
        Error('OBSERVE %1', Reading);
#endif
    end;

    local procedure Name(): Text
    begin
        exit('LTSQFN1');
    end;

    local procedure CompanySpecific(): Boolean
    begin
        exit(false);
    end;

    // The first call notes Base and does not commit: test a has no Commit().
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        Base := Seq.CurrentOrZero(Name(), CompanySpecific());
        IsInitialized := true;
    end;
}

// N2: N2a: two NumberSequence.Next, no Commit(); the test passes. N2b: reads and reports (observe round).
codeunit 79382 "LT SQF N2 Two Nexts"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        OnRunCalls += 1;
        OnRunState := Seq.Prepare(Name(), CompanySpecific());
    end;

    var
        Runner: Codeunit "LT SQF Runner";
        Seq: Codeunit "LT SQN Seq";
        Calls: Codeunit "LT SQF Calls";
        IsInitialized: Boolean;
        Base: BigInteger;
        OnRunCalls: Integer;
        OnRunState: Text;
        StartA: Text;
        ChangedA: Text;
        TakenA: Text;

    [Test]
    procedure N2a_ChangesAndPasses()
    begin
        Initialize();
        StartA := Seq.Rel(Name(), CompanySpecific(), Base);
        TakenA := Seq.RelNext(Name(), CompanySpecific(), Base);
        TakenA += ',' + Seq.RelNext(Name(), CompanySpecific(), Base);
        ChangedA := Seq.Rel(Name(), CompanySpecific(), Base);
    end;

    [Test]
    procedure N2b_ReadsAndReports()
    var
        Readings: Text;
        Reading: Text;
    begin
        Readings := 'onrun=' + OnRunState + '; onrun_calls=' + Format(OnRunCalls) + '; initialized=' + Format(IsInitialized);
        Initialize();
        Reading := StrSubstNo('%1; a_start=%2; a_changed=%3; a_taken=%4%5', Readings, StartA, ChangedA, TakenA,
            '; b_start=' + Seq.Rel(Name(), CompanySpecific(), Base) +
            '; b_taken=' + Seq.RelNext(Name(), CompanySpecific(), Base) +
            '; b_after=' + Seq.Rel(Name(), CompanySpecific(), Base));
#if BC28PLUS
        Runner.Verify(Reading, 'onrun=found; onrun_calls=1; initialized=Yes; a_start=cur=S; a_changed=cur=S+2; a_taken=S+1,S+2; b_start=cur=S+2; b_taken=S+3; b_after=cur=S+3',
            'onrun=found; onrun_calls=1; initialized=Yes; a_start=cur=S; a_changed=cur=S+2; a_taken=S+1,S+2; b_start=cur=S+2; b_taken=S+3; b_after=cur=S+3');
#else
        Error('OBSERVE %1', Reading);
#endif
    end;

    local procedure Name(): Text
    begin
        exit('LTSQFN2');
    end;

    local procedure CompanySpecific(): Boolean
    begin
        exit(false);
    end;

    // The first call notes Base and does not commit: test a has no Commit().
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        Base := Seq.CurrentOrZero(Name(), CompanySpecific());
        IsInitialized := true;
    end;
}

// N3: N3a: three NumberSequence.Next, no Commit(); the test passes. N3b: reads and reports (observe round).
codeunit 79383 "LT SQF N3 Three Nexts"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        OnRunCalls += 1;
        OnRunState := Seq.Prepare(Name(), CompanySpecific());
    end;

    var
        Runner: Codeunit "LT SQF Runner";
        Seq: Codeunit "LT SQN Seq";
        Calls: Codeunit "LT SQF Calls";
        IsInitialized: Boolean;
        Base: BigInteger;
        OnRunCalls: Integer;
        OnRunState: Text;
        StartA: Text;
        ChangedA: Text;
        TakenA: Text;

    [Test]
    procedure N3a_ChangesAndPasses()
    begin
        Initialize();
        StartA := Seq.Rel(Name(), CompanySpecific(), Base);
        TakenA := Seq.RelNext(Name(), CompanySpecific(), Base);
        TakenA += ',' + Seq.RelNext(Name(), CompanySpecific(), Base);
        TakenA += ',' + Seq.RelNext(Name(), CompanySpecific(), Base);
        ChangedA := Seq.Rel(Name(), CompanySpecific(), Base);
    end;

    [Test]
    procedure N3b_ReadsAndReports()
    var
        Readings: Text;
        Reading: Text;
    begin
        Readings := 'onrun=' + OnRunState + '; onrun_calls=' + Format(OnRunCalls) + '; initialized=' + Format(IsInitialized);
        Initialize();
        Reading := StrSubstNo('%1; a_start=%2; a_changed=%3; a_taken=%4%5', Readings, StartA, ChangedA, TakenA,
            '; b_start=' + Seq.Rel(Name(), CompanySpecific(), Base) +
            '; b_taken=' + Seq.RelNext(Name(), CompanySpecific(), Base) +
            '; b_after=' + Seq.Rel(Name(), CompanySpecific(), Base));
#if BC28PLUS
        Runner.Verify(Reading, 'onrun=found; onrun_calls=1; initialized=Yes; a_start=cur=S; a_changed=cur=S+3; a_taken=S+1,S+2,S+3; b_start=cur=S+3; b_taken=S+4; b_after=cur=S+4',
            'onrun=found; onrun_calls=1; initialized=Yes; a_start=cur=S; a_changed=cur=S+3; a_taken=S+1,S+2,S+3; b_start=cur=S+3; b_taken=S+4; b_after=cur=S+4');
#else
        Error('OBSERVE %1', Reading);
#endif
    end;

    local procedure Name(): Text
    begin
        exit('LTSQFN3');
    end;

    local procedure CompanySpecific(): Boolean
    begin
        exit(false);
    end;

    // The first call notes Base and does not commit: test a has no Commit().
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        Base := Seq.CurrentOrZero(Name(), CompanySpecific());
        IsInitialized := true;
    end;
}

// C1: a chained third test. C1a: one Next, no Commit(); passes. C1b: reads, takes Next again, no Commit(); passes.
// C1c: reads and reports (observe round).
codeunit 79384 "LT SQF C1 Chained Next"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        OnRunCalls += 1;
        OnRunState := Seq.Prepare(Name(), CompanySpecific());
    end;

    var
        Runner: Codeunit "LT SQF Runner";
        Seq: Codeunit "LT SQN Seq";
        IsInitialized: Boolean;
        Base: BigInteger;
        OnRunCalls: Integer;
        OnRunState: Text;
        StartA: Text;
        ChangedA: Text;
        TakenA: Text;
        StartB: Text;
        ChangedB: Text;
        TakenB: Text;

    [Test]
    procedure C1a_ChangesAndPasses()
    begin
        Initialize();
        StartA := Seq.Rel(Name(), CompanySpecific(), Base);
        TakenA := Seq.RelNext(Name(), CompanySpecific(), Base);
        ChangedA := Seq.Rel(Name(), CompanySpecific(), Base);
    end;

    [Test]
    procedure C1b_ChangesAgainAndPasses()
    begin
        Initialize();
        StartB := Seq.Rel(Name(), CompanySpecific(), Base);
        TakenB := Seq.RelNext(Name(), CompanySpecific(), Base);
        ChangedB := Seq.Rel(Name(), CompanySpecific(), Base);
    end;

    [Test]
    procedure C1c_ReadsAndReports()
    var
        Readings: Text;
        Reading: Text;
    begin
        Readings := 'onrun=' + OnRunState + '; onrun_calls=' + Format(OnRunCalls) + '; initialized=' + Format(IsInitialized);
        Initialize();
        Reading := StrSubstNo('%1; a_start=%2; a_changed=%3; a_taken=%4; b_start=%5; b_changed=%6; b_taken=%7%8', Readings, StartA, ChangedA,
            TakenA, StartB, ChangedB, TakenB,
            '; c_start=' + Seq.Rel(Name(), CompanySpecific(), Base) +
            '; c_taken=' + Seq.RelNext(Name(), CompanySpecific(), Base) +
            '; c_after=' + Seq.Rel(Name(), CompanySpecific(), Base));
#if BC28PLUS
        Runner.Verify(Reading, 'onrun=found; onrun_calls=1; initialized=Yes; a_start=cur=S; a_changed=cur=S+1; a_taken=S+1; b_start=cur=S+1; b_changed=cur=S+2; b_taken=S+2; c_start=cur=S+2; c_taken=S+3; c_after=cur=S+3',
            'onrun=found; onrun_calls=1; initialized=Yes; a_start=cur=S; a_changed=cur=S+1; a_taken=S+1; b_start=cur=S+1; b_changed=cur=S+2; b_taken=S+2; c_start=cur=S+2; c_taken=S+3; c_after=cur=S+3');
#else
        Error('OBSERVE %1', Reading);
#endif
    end;

    local procedure Name(): Text
    begin
        exit('LTSQFC1');
    end;

    local procedure CompanySpecific(): Boolean
    begin
        exit(false);
    end;

    // The first call notes Base and does not commit: tests a and b have no Commit().
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        Base := Seq.CurrentOrZero(Name(), CompanySpecific());
        IsInitialized := true;
    end;
}

// T1: T1a: two Next calls through a TryFunction, no Commit(); the test passes. T1b: reads and reports (observe round).
codeunit 79385 "LT SQF T1 Try Next"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        OnRunCalls += 1;
        OnRunState := Seq.Prepare(Name(), CompanySpecific());
    end;

    var
        Runner: Codeunit "LT SQF Runner";
        Seq: Codeunit "LT SQN Seq";
        Calls: Codeunit "LT SQF Calls";
        IsInitialized: Boolean;
        Base: BigInteger;
        OnRunCalls: Integer;
        OnRunState: Text;
        StartA: Text;
        ChangedA: Text;
        TakenA: Text;

    [Test]
    procedure T1a_ChangesAndPasses()
    begin
        Initialize();
        StartA := Seq.Rel(Name(), CompanySpecific(), Base);
        TakenA := Calls.TryRelNext(Name(), Base);
        TakenA += ',' + Calls.TryRelNext(Name(), Base);
        ChangedA := Seq.Rel(Name(), CompanySpecific(), Base);
    end;

    [Test]
    procedure T1b_ReadsAndReports()
    var
        Readings: Text;
        Reading: Text;
    begin
        Readings := 'onrun=' + OnRunState + '; onrun_calls=' + Format(OnRunCalls) + '; initialized=' + Format(IsInitialized);
        Initialize();
        Reading := StrSubstNo('%1; a_start=%2; a_changed=%3; a_taken=%4%5', Readings, StartA, ChangedA, TakenA,
            '; b_start=' + Seq.Rel(Name(), CompanySpecific(), Base) +
            '; b_taken=' + Seq.RelNext(Name(), CompanySpecific(), Base) +
            '; b_after=' + Seq.Rel(Name(), CompanySpecific(), Base));
#if BC28PLUS
        Runner.Verify(Reading, 'onrun=found; onrun_calls=1; initialized=Yes; a_start=cur=S; a_changed=cur=S+2; a_taken=S+1,S+2; b_start=cur=S+2; b_taken=S+3; b_after=cur=S+3',
            'onrun=found; onrun_calls=1; initialized=Yes; a_start=cur=S; a_changed=cur=S+2; a_taken=S+1,S+2; b_start=cur=S+2; b_taken=S+3; b_after=cur=S+3');
#else
        Error('OBSERVE %1', Reading);
#endif
    end;

    local procedure Name(): Text
    begin
        exit('LTSQFT1');
    end;

    local procedure CompanySpecific(): Boolean
    begin
        exit(false);
    end;

    // The first call notes Base and does not commit: test a has no Commit().
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        Base := Seq.CurrentOrZero(Name(), CompanySpecific());
        IsInitialized := true;
    end;
}

// R1: R1a: NumberSequence.Range(Name, 5) after the Commit() of Initialize; the test passes. R1b: reads and reports (observe round).
codeunit 79386 "LT SQF R1 Range"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        OnRunCalls += 1;
        OnRunState := Seq.Prepare(Name(), CompanySpecific());
    end;

    var
        Runner: Codeunit "LT SQF Runner";
        Seq: Codeunit "LT SQN Seq";
        Calls: Codeunit "LT SQF Calls";
        IsInitialized: Boolean;
        Base: BigInteger;
        OnRunCalls: Integer;
        OnRunState: Text;
        StartA: Text;
        ChangedA: Text;
        TakenA: Text;

    [Test]
    procedure R1a_ChangesAndPasses()
    begin
        Initialize();
        StartA := Seq.Rel(Name(), CompanySpecific(), Base);
        TakenA := Calls.RelRange(Name(), 5, Base);
        ChangedA := Seq.Rel(Name(), CompanySpecific(), Base);
    end;

    [Test]
    procedure R1b_ReadsAndReports()
    var
        Readings: Text;
        Reading: Text;
    begin
        Readings := 'onrun=' + OnRunState + '; onrun_calls=' + Format(OnRunCalls) + '; initialized=' + Format(IsInitialized);
        Initialize();
        Reading := StrSubstNo('%1; a_start=%2; a_changed=%3; a_taken=%4%5', Readings, StartA, ChangedA, TakenA,
            '; b_start=' + Seq.Rel(Name(), CompanySpecific(), Base) +
            '; b_taken=' + Seq.RelNext(Name(), CompanySpecific(), Base) +
            '; b_after=' + Seq.Rel(Name(), CompanySpecific(), Base));
#if BC28PLUS
        Runner.Verify(Reading, 'onrun=found; onrun_calls=1; initialized=Yes; a_start=cur=S; a_changed=cur=S+5; a_taken=S+1; b_start=cur=S+5; b_taken=S+6; b_after=cur=S+6',
            'onrun=found; onrun_calls=1; initialized=Yes; a_start=cur=S; a_changed=cur=S+5; a_taken=S+1; b_start=cur=S+5; b_taken=S+6; b_after=cur=S+6');
#else
        Error('OBSERVE %1', Reading);
#endif
    end;

    local procedure Name(): Text
    begin
        exit('LTSQFR1');
    end;

    local procedure CompanySpecific(): Boolean
    begin
        exit(false);
    end;

    // The first call notes Base; it first commits what OnRun made, as in SqNextFunction.al.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        Commit();
        Base := Seq.CurrentOrZero(Name(), CompanySpecific());
        IsInitialized := true;
    end;
}

// K4: K4a: IsolatedStorage.SetEncrypted of a key that existed (DataScope::Module); passes. K4b: reads and reports (observe round).
codeunit 79387 "LT SQF K4 Key SetEncrypted"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        OnRunCalls += 1;
        OnRunState := Seq.PrepareKey(KeyName());
    end;

    var
        Runner: Codeunit "LT SQF Runner";
        Seq: Codeunit "LT SQN Seq";
        Calls: Codeunit "LT SQF Calls";
        IsInitialized: Boolean;
        OnRunCalls: Integer;
        OnRunState: Text;
        StartA: Text;
        ChangedA: Text;
        TakenA: Text;

    [Test]
    procedure K4a_ChangesAndPasses()
    begin
        Initialize();
        StartA := Seq.RelKey(KeyName());
        IsolatedStorage.SetEncrypted(KeyName(), 'v1', DataScope::Module);
        ChangedA := Seq.RelKey(KeyName());
    end;

    [Test]
    procedure K4b_ReadsAndReports()
    var
        Readings: Text;
        Reading: Text;
    begin
        Readings := 'onrun=' + OnRunState + '; onrun_calls=' + Format(OnRunCalls) + '; initialized=' + Format(IsInitialized);
        Initialize();
        Reading := StrSubstNo('%1; a_start=%2; a_changed=%3; a_taken=%4%5', Readings, StartA, ChangedA, TakenA,
            '; b_start=' + Seq.RelKey(KeyName()));
#if BC28PLUS
        Runner.Verify(Reading, 'onrun=found; onrun_calls=1; initialized=Yes; a_start=v0; a_changed=v1; a_taken=; b_start=v0',
            'onrun=found; onrun_calls=1; initialized=Yes; a_start=v0; a_changed=v1; a_taken=; b_start=v1');
#else
        Error('OBSERVE %1', Reading);
#endif
    end;

    local procedure KeyName(): Text
    begin
        exit('LTSQFK4');
    end;

    // The first call commits what OnRun made, as in SqNextFunction.al's K cells.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        Commit();
        IsInitialized := true;
    end;
}

// K5: K5a: IsolatedStorage.Set of a key that existed, DataScope::Company; passes. K5b: reads and reports (observe round).
codeunit 79388 "LT SQF K5 Company Key Set"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        OnRunCalls += 1;
        OnRunState := Calls.PrepareCompanyKey(KeyName());
    end;

    var
        Runner: Codeunit "LT SQF Runner";
        Seq: Codeunit "LT SQN Seq";
        Calls: Codeunit "LT SQF Calls";
        IsInitialized: Boolean;
        OnRunCalls: Integer;
        OnRunState: Text;
        StartA: Text;
        ChangedA: Text;
        TakenA: Text;

    [Test]
    procedure K5a_ChangesAndPasses()
    begin
        Initialize();
        StartA := Calls.RelCompanyKey(KeyName());
        IsolatedStorage.Set(KeyName(), 'v1', DataScope::Company);
        ChangedA := Calls.RelCompanyKey(KeyName());
    end;

    [Test]
    procedure K5b_ReadsAndReports()
    var
        Readings: Text;
        Reading: Text;
    begin
        Readings := 'onrun=' + OnRunState + '; onrun_calls=' + Format(OnRunCalls) + '; initialized=' + Format(IsInitialized);
        Initialize();
        Reading := StrSubstNo('%1; a_start=%2; a_changed=%3; a_taken=%4%5', Readings, StartA, ChangedA, TakenA,
            '; b_start=' + Calls.RelCompanyKey(KeyName()));
#if BC28PLUS
        Runner.Verify(Reading, 'onrun=found; onrun_calls=1; initialized=Yes; a_start=v0; a_changed=v1; a_taken=; b_start=v0',
            'onrun=found; onrun_calls=1; initialized=Yes; a_start=v0; a_changed=v1; a_taken=; b_start=v1');
#else
        Error('OBSERVE %1', Reading);
#endif
    end;

    local procedure KeyName(): Text
    begin
        exit('LTSQFK5');
    end;

    // The first call commits what OnRun made, as in SqNextFunction.al's K cells.
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        Commit();
        IsInitialized := true;
    end;
}


// D1: D1a: two Next(Name) through a TryFunction on a sequence made with the overloads without CompanySpecific, no Commit(); passes. D1b: reads and reports (observe round).
codeunit 79390 "LT SQF D1 Default Two Nexts"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        OnRunCalls += 1;
        if NumberSequence.Exists(Name()) then
            OnRunState := 'found'
        else begin
            // As the No. Series "Sequence" implementation's CreateNewSequence, StartingNo 1 and IncrementBy 1: no CompanySpecific
            // argument and no Next.
            NumberSequence.Insert(Name(), 1 - 1, 1);
            Commit();
            OnRunState := 'created';
        end;
    end;

    var
        Runner: Codeunit "LT SQF Runner";
        Seq: Codeunit "LT SQN Seq";
        IsInitialized: Boolean;
        Base: BigInteger;
        OnRunCalls: Integer;
        OnRunState: Text;
        StartA: Text;
        ChangedA: Text;
        TakenA: Text;

    [Test]
    procedure D1a_ChangesAndPasses()
    begin
        Initialize();
        StartA := Rel(Name(), Base);
        TakenA := TryRelNext(Name(), Base);
        TakenA += ',' + TryRelNext(Name(), Base);
        ChangedA := Rel(Name(), Base);
    end;

    [Test]
    procedure D1b_ReadsAndReports()
    var
        Readings: Text;
        Reading: Text;
    begin
        Readings := 'onrun=' + OnRunState + '; onrun_calls=' + Format(OnRunCalls) + '; initialized=' + Format(IsInitialized) +
            '; company_specific=' + Format(NumberSequence.Exists(Name(), true));
        Initialize();
        Reading := StrSubstNo('%1; a_start=%2; a_changed=%3; a_taken=%4%5', Readings, StartA, ChangedA, TakenA,
            '; b_start=' + Rel(Name(), Base) +
            '; b_taken=' + RelNext(Name(), Base) +
            '; b_after=' + Rel(Name(), Base));
#if BC28PLUS
        Runner.VerifyEither(Reading, 'onrun=found; onrun_calls=1; initialized=Yes; company_specific=Yes; a_start=cur=S; a_changed=cur=S+1; a_taken=S,S+1; b_start=cur=S+1; b_taken=S+2; b_after=cur=S+2',
            'onrun=found; onrun_calls=1; initialized=Yes; company_specific=Yes; a_start=cur=S; a_changed=cur=S+2; a_taken=S+1,S+2; b_start=cur=S+2; b_taken=S+3; b_after=cur=S+3');
#else
        Error('OBSERVE %1', Reading);
#endif
    end;

    local procedure Name(): Text
    begin
        exit('LTSQFD1');
    end;

    // The sequence calls without a CompanySpecific argument, as the No. Series "Sequence" implementation makes them.
    local procedure Rel(SeqName: Text; FromBase: BigInteger): Text
    begin
        if not NumberSequence.Exists(SeqName) then
            exit('missing');
        exit('cur=' + Seq.Offset(NumberSequence.Current(SeqName), FromBase));
    end;

    local procedure RelNext(SeqName: Text; FromBase: BigInteger): Text
    begin
        if not NumberSequence.Exists(SeqName) then
            exit('missing');
        exit(Seq.Offset(NumberSequence.Next(SeqName), FromBase));
    end;

    local procedure TryRelNext(SeqName: Text; FromBase: BigInteger): Text
    var
        Value: BigInteger;
    begin
        if not TryNext(SeqName, Value) then
            exit('failed');
        exit(Seq.Offset(Value, FromBase));
    end;

    [TryFunction]
    local procedure TryNext(SeqName: Text; var Value: BigInteger)
    begin
        Value := NumberSequence.Next(SeqName);
    end;

    // The first call notes Base and does not commit: test a has no Commit().
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        if NumberSequence.Exists(Name()) then
            Base := NumberSequence.Current(Name());
        IsInitialized := true;
    end;
}

// D2: D2a: one Next(Name) through a TryFunction, as D1; passes. D2b: reads and reports (observe round).
codeunit 79391 "LT SQF D2 Default One Next"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        OnRunCalls += 1;
        if NumberSequence.Exists(Name()) then
            OnRunState := 'found'
        else begin
            // As the No. Series "Sequence" implementation's CreateNewSequence, StartingNo 1 and IncrementBy 1: no CompanySpecific
            // argument and no Next.
            NumberSequence.Insert(Name(), 1 - 1, 1);
            Commit();
            OnRunState := 'created';
        end;
    end;

    var
        Runner: Codeunit "LT SQF Runner";
        Seq: Codeunit "LT SQN Seq";
        IsInitialized: Boolean;
        Base: BigInteger;
        OnRunCalls: Integer;
        OnRunState: Text;
        StartA: Text;
        ChangedA: Text;
        TakenA: Text;

    [Test]
    procedure D2a_ChangesAndPasses()
    begin
        Initialize();
        StartA := Rel(Name(), Base);
        TakenA := TryRelNext(Name(), Base);
        ChangedA := Rel(Name(), Base);
    end;

    [Test]
    procedure D2b_ReadsAndReports()
    var
        Readings: Text;
        Reading: Text;
    begin
        Readings := 'onrun=' + OnRunState + '; onrun_calls=' + Format(OnRunCalls) + '; initialized=' + Format(IsInitialized) +
            '; company_specific=' + Format(NumberSequence.Exists(Name(), true));
        Initialize();
        Reading := StrSubstNo('%1; a_start=%2; a_changed=%3; a_taken=%4%5', Readings, StartA, ChangedA, TakenA,
            '; b_start=' + Rel(Name(), Base) +
            '; b_taken=' + RelNext(Name(), Base) +
            '; b_after=' + Rel(Name(), Base));
#if BC28PLUS
        Runner.VerifyEither(Reading, 'onrun=found; onrun_calls=1; initialized=Yes; company_specific=Yes; a_start=cur=S; a_changed=cur=S; a_taken=S; b_start=cur=S; b_taken=S+1; b_after=cur=S+1',
            'onrun=found; onrun_calls=1; initialized=Yes; company_specific=Yes; a_start=cur=S; a_changed=cur=S+1; a_taken=S+1; b_start=cur=S+1; b_taken=S+2; b_after=cur=S+2');
#else
        Error('OBSERVE %1', Reading);
#endif
    end;

    local procedure Name(): Text
    begin
        exit('LTSQFD2');
    end;

    // The sequence calls without a CompanySpecific argument, as the No. Series "Sequence" implementation makes them.
    local procedure Rel(SeqName: Text; FromBase: BigInteger): Text
    begin
        if not NumberSequence.Exists(SeqName) then
            exit('missing');
        exit('cur=' + Seq.Offset(NumberSequence.Current(SeqName), FromBase));
    end;

    local procedure RelNext(SeqName: Text; FromBase: BigInteger): Text
    begin
        if not NumberSequence.Exists(SeqName) then
            exit('missing');
        exit(Seq.Offset(NumberSequence.Next(SeqName), FromBase));
    end;

    local procedure TryRelNext(SeqName: Text; FromBase: BigInteger): Text
    var
        Value: BigInteger;
    begin
        if not TryNext(SeqName, Value) then
            exit('failed');
        exit(Seq.Offset(Value, FromBase));
    end;

    [TryFunction]
    local procedure TryNext(SeqName: Text; var Value: BigInteger)
    begin
        Value := NumberSequence.Next(SeqName);
    end;

    // The first call notes Base and does not commit: test a has no Commit().
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        if NumberSequence.Exists(Name()) then
            Base := NumberSequence.Current(Name());
        IsInitialized := true;
    end;
}


// singleinstance-shared-on-purpose: "LT SQF Runner" (79393) holds the test runner of the run, which is the subject of every
// cell's assertion; it is noted again before each test codeunit, so no test codeunit reads a value another one left.
// The test runner of the run: the "Test Runner Id" of the AL Test Suite that "Test Runner - Mgt" runs, noted before each test
// codeunit (the nightly's command-line test tool and Test Suite Mgt.ChangeTestRunner set it). 0 when no suite runs the tests (the
// TestRunnerHub of al runtests). Verify asserts a cell's reading for runner 61300 (TestIsolation = Function) or for 130450 and
// 61301; under any other harness the cell stays an observe round.
codeunit 79393 "LT SQF Runner"
{
    SingleInstance = true;
    Permissions = tabledata "AL Test Suite" = r;

    var
        RunnerId: Integer;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Test Runner - Mgt", 'OnBeforeCodeunitRun', '', false, false)]
    local procedure NoteRunner(var TestMethodLine: Record "Test Method Line")
    var
        Suite: Record "AL Test Suite";
    begin
        RunnerId := 0;
        if Suite.Get(TestMethodLine."Test Suite") then
            RunnerId := Suite."Test Runner Id";
    end;

    procedure CurrentRunner(): Integer
    begin
        exit(RunnerId);
    end;

    procedure Verify(Reading: Text; ExpectedFunction: Text; ExpectedCodeunit: Text)
    begin
        case RunnerId of
            61300:
                Check(Reading, ExpectedFunction);
            61301, 130450:
                Check(Reading, ExpectedCodeunit);
            else
                Error('OBSERVE runner=%1; %2', RunnerId, Reading);
        end;
    end;

    // Either reading is accepted under each of the three runners: which runner makes the first pass over a sequence depends on
    // the run order, and a fresh sequence's first Next returns its seed (S), later passes S+1.
    procedure VerifyEither(Reading: Text; ExpectedFirstPass: Text; ExpectedLaterPass: Text)
    begin
        if not (RunnerId in [61300, 61301, 130450]) then
            Error('OBSERVE runner=%1; %2', RunnerId, Reading);
        if Reading = ExpectedFirstPass then
            exit;
        Check(Reading, ExpectedLaterPass);
    end;

    local procedure Check(Reading: Text; Expected: Text)
    begin
        if Reading <> Expected then
            Error('runner %1: expected [%2], observed [%3]', RunnerId, Expected, Reading);
    end;
}
// D3: D3a: three Next(Name) through a TryFunction, the No. Series "Sequence" implementation's calls as in the neighbor shape L1;
// passes. D3b: reads and reports; an observe round under every runner until the runner readings are measured.
codeunit 79394 "LT SQF D3 Default Three Nexts"
{
    Subtype = Test;
    TestPermissions = Disabled;

    trigger OnRun()
    begin
        OnRunCalls += 1;
        if NumberSequence.Exists(Name()) then
            OnRunState := 'found'
        else begin
            // As the No. Series "Sequence" implementation's CreateNewSequence, StartingNo 1 and IncrementBy 1: no CompanySpecific
            // argument and no Next.
            NumberSequence.Insert(Name(), 1 - 1, 1);
            Commit();
            OnRunState := 'created';
        end;
    end;

    var
        Runner: Codeunit "LT SQF Runner";
        Seq: Codeunit "LT SQN Seq";
        IsInitialized: Boolean;
        Base: BigInteger;
        OnRunCalls: Integer;
        OnRunState: Text;
        StartA: Text;
        ChangedA: Text;
        TakenA: Text;

    [Test]
    procedure D3a_ChangesAndPasses()
    begin
        Initialize();
        StartA := Rel(Name(), Base);
        TakenA := TryRelNext(Name(), Base);
        TakenA += ',' + TryRelNext(Name(), Base);
        TakenA += ',' + TryRelNext(Name(), Base);
        ChangedA := Rel(Name(), Base);
    end;

    [Test]
    procedure D3b_ReadsAndReports()
    var
        Readings: Text;
        Reading: Text;
    begin
        Readings := 'onrun=' + OnRunState + '; onrun_calls=' + Format(OnRunCalls) + '; initialized=' + Format(IsInitialized) +
            '; company_specific=' + Format(NumberSequence.Exists(Name(), true));
        Initialize();
        Reading := StrSubstNo('%1; a_start=%2; a_changed=%3; a_taken=%4%5', Readings, StartA, ChangedA, TakenA,
            '; b_start=' + Rel(Name(), Base) +
            '; b_taken=' + RelNext(Name(), Base) +
            '; b_after=' + Rel(Name(), Base));
        Error('OBSERVE runner=%1; %2', Runner.CurrentRunner(), Reading);
    end;

    local procedure Name(): Text
    begin
        exit('LTSQFD3');
    end;

    // The sequence calls without a CompanySpecific argument, as the No. Series "Sequence" implementation makes them.
    local procedure Rel(SeqName: Text; FromBase: BigInteger): Text
    begin
        if not NumberSequence.Exists(SeqName) then
            exit('missing');
        exit('cur=' + Seq.Offset(NumberSequence.Current(SeqName), FromBase));
    end;

    local procedure RelNext(SeqName: Text; FromBase: BigInteger): Text
    begin
        if not NumberSequence.Exists(SeqName) then
            exit('missing');
        exit(Seq.Offset(NumberSequence.Next(SeqName), FromBase));
    end;

    local procedure TryRelNext(SeqName: Text; FromBase: BigInteger): Text
    var
        Value: BigInteger;
    begin
        if not TryNext(SeqName, Value) then
            exit('failed');
        exit(Seq.Offset(Value, FromBase));
    end;

    [TryFunction]
    local procedure TryNext(SeqName: Text; var Value: BigInteger)
    begin
        Value := NumberSequence.Next(SeqName);
    end;

    // The first call notes Base and does not commit: test a has no Commit().
    local procedure Initialize()
    begin
        if IsInitialized then
            exit;
        if NumberSequence.Exists(Name()) then
            Base := NumberSequence.Current(Name());
        IsInitialized := true;
    end;
}
