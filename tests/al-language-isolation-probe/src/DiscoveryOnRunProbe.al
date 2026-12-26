namespace ALLanguage.IsolationProbe;

// What the AL Test Tool's discovery leaves behind when it runs a test codeunit's OnRun (AL Runner issue 9858).
//
// Run by the Windows nightly in the range 61300..61329, so under "Isol Probe Runner Function" (61300, TestIsolation = Function)
// and then under the control "Isol Probe Runner Codeunit" (61301). The range builds the suite, and that fill runs codeunit 130452
// "Test Runner - Get Methods" on each test codeunit: its OnRun calls CODEUNIT.Run on the test codeunit, outside any test isolation,
// before the run. The run then runs OnRun again on its own instance.
//
// The OnRun of "LT DO Cell A" (no Commit) and "LT DO Cell B" (Commit at the end) writes a row (a), makes a number sequence when it
// is missing and takes Next from it (b), sets an IsolatedStorage key when it is missing (c) and counts in a SingleInstance codeunit
// (d). "LT DO Cell C" has no OnRun (control). "LT DO Reader" has the highest id: it reads what is left after the cells' runs.
// The tests fail on purpose; the failure message carries the readings (onrun_calls, seq / is = 'found' or 'created', taken = what
// Next gave in OnRun, rows, seqcur, is_now, si_now). Nothing is asserted: the Linux legs of the same cells (tests/al-language,
// tests/al-language/testing/general/DiscoveryOnRun.al) read 'found' and taken 2 in the run, and the SingleInstance counter 1 because their suite
// fill runs in another session; this nightly shows whether the fill and the run share a session here (si 2). The second run (61301)
// continues the numbers of the first (the sequence and the key stay): taken is then 3 and rows 3 in test 1.
//
// These cells declare no TestPermissions, like the Linux cells (an earlier version of this file set Disabled; that changed the route
// and the permission set, so its readings could not be compared with the CI readings). "LT DO Share One" and "LT DO Share Two"
// (X1, X2; table 61306, codeunits 61327 to 61329) share ONE sequence 'LTDOSEQSH' and write their readings in the failure message:
// they show the order of the discovery OnRuns against the run's OnRuns. The Linux readings: both discovery OnRuns first (X1 took 1,
// X2 took 2), then the runs (X1 took 3, X2 took 4).
// The range 61300..61329 is shared with the isolation fixture: isolation-probe-results.py lists these cells as "(not in the fixture)"
// in its per-test rows, and the fixture rows in the step of this probe. Noise only.

table 61305 "LT DO Row"
{
    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; Source; Text[30]) { }
    }
    keys { key(PK; "Entry No.") { Clustered = true; } }
}

// singleinstance-shared-on-purpose: the probe asks what a SingleInstance field written by one test codeunit's OnRun shows to a later test codeunit of the same session.
codeunit 61321 "LT DO SI"
{
    SingleInstance = true;

    procedure Bump(P: Text): Integer
    var
        N: Integer;
    begin
        if Counts.Get(P, N) then;
        N += 1;
        Counts.Set(P, N);
        exit(N);
    end;

    procedure Current(P: Text): Integer
    var
        N: Integer;
    begin
        if Counts.Get(P, N) then;
        exit(N);
    end;

    var
        Counts: Dictionary of [Text, Integer];
}

codeunit 61322 "LT DO Probe"
{
    procedure OnRunWork(P: Text; DoCommit: Boolean; var SeqState: Text; var SeqTaken: BigInteger; var IsState: Text; var SiCalls: Integer)
    var
        Row: Record "LT DO Row";
        SI: Codeunit "LT DO SI";
    begin
        Row.Init();
        Row.Source := CopyStr(P, 1, 30);
        Row.Insert();
        if NumberSequence.Exists('LTDOSEQ' + P) then
            SeqState := 'found'
        else begin
            NumberSequence.Insert('LTDOSEQ' + P, 1, 1);
            SeqState := 'created';
        end;
        SeqTaken := NumberSequence.Next('LTDOSEQ' + P);
        if IsolatedStorage.Contains('LTDOKEY' + P, DataScope::Module) then
            IsState := 'found'
        else begin
            IsolatedStorage.Set('LTDOKEY' + P, 'x', DataScope::Module);
            IsState := 'created';
        end;
        SiCalls := SI.Bump(P);
        if DoCommit then
            Commit();
    end;

    procedure Snapshot(P: Text): Text
    var
        Row: Record "LT DO Row";
        SI: Codeunit "LT DO SI";
        SeqCur: Text;
        IsHas: Boolean;
        Cur: BigInteger;
    begin
        Row.SetRange(Source, P);
        if NumberSequence.Exists('LTDOSEQ' + P) then begin
            Cur := NumberSequence.Current('LTDOSEQ' + P);
            SeqCur := Format(Cur);
        end else
            SeqCur := 'missing';
        IsHas := IsolatedStorage.Contains('LTDOKEY' + P, DataScope::Module);
        Row.SetRange(Source, P);
        exit(StrSubstNo('rows=%1 seqcur=%2 is=%3 si=%4', Row.Count(), SeqCur, IsHas, SI.Current(P)));
    end;

    procedure Marker(P: Text)
    var
        Row: Record "LT DO Row";
    begin
        Row.Init();
        Row.Source := CopyStr(P, 1, 30);
        Row.Insert();
    end;
}

codeunit 61323 "LT DO Cell A"
{
    Subtype = Test;

    trigger OnRun()
    begin
        OnRunCalls += 1;
        Probe.OnRunWork('A', false, SeqState, SeqTaken, IsState, SiCalls);
    end;

    [Test]
    procedure A1_FirstTestObserves()
    begin
        Error('OBS A.T1 %1', Report());
    end;

    [Test]
    procedure A2_SecondTestObserves()
    begin
        Error('OBS A.T2 %1', Report());
    end;

    local procedure Report(): Text
    begin
        exit(StrSubstNo('onrun[inst=%1 seq=%2 taken=%3 is=%4 si=%5] now[%6]', OnRunCalls, SeqState, SeqTaken, IsState, SiCalls, Probe.Snapshot('A')));
    end;

    var
        Probe: Codeunit "LT DO Probe";
        OnRunCalls: Integer;
        SeqState: Text;
        SeqTaken: BigInteger;
        IsState: Text;
        SiCalls: Integer;
}

codeunit 61324 "LT DO Cell B"
{
    Subtype = Test;

    trigger OnRun()
    begin
        OnRunCalls += 1;
        Probe.OnRunWork('B', true, SeqState, SeqTaken, IsState, SiCalls);
    end;

    [Test]
    procedure B1_InsertsMarkerAndPasses()
    begin
        Probe.Marker('B-t1');
    end;

    [Test]
    procedure B2_SecondTestObserves()
    begin
        Error('OBS B.T2 %1', Report());
    end;

    [Test]
    procedure B3_ThirdTestObserves()
    begin
        Error('OBS B.T3 %1', Report());
    end;

    local procedure Report(): Text
    begin
        exit(StrSubstNo('onrun[inst=%1 seq=%2 taken=%3 is=%4 si=%5] now[%6] marker[%7]', OnRunCalls, SeqState, SeqTaken, IsState, SiCalls, Probe.Snapshot('B'), Probe.Snapshot('B-t1')));
    end;

    var
        Probe: Codeunit "LT DO Probe";
        OnRunCalls: Integer;
        SeqState: Text;
        SeqTaken: BigInteger;
        IsState: Text;
        SiCalls: Integer;
}

codeunit 61325 "LT DO Cell C"
{
    Subtype = Test;

    [Test]
    procedure C1_NoOnRunTrigger()
    begin
        Error('OBS C.T1 now[%1]', Probe.Snapshot('C'));
    end;

    var
        Probe: Codeunit "LT DO Probe";
}

codeunit 61326 "LT DO Reader"
{
    Subtype = Test;

    [Test]
    procedure R1_ReadsWhatIsLeft()
    begin
        Error('OBS D.T1 A[%1] B[%2] Bt1[%3] C[%4]', Probe.Snapshot('A'), Probe.Snapshot('B'), Probe.Snapshot('B-t1'), Probe.Snapshot('C'));
    end;

    var
        Probe: Codeunit "LT DO Probe";
}

table 61306 "LT DO Log"
{
    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; Source; Text[30]) { }
        field(3; Info; Text[100]) { }
    }
    keys { key(PK; "Entry No.") { Clustered = true; } }
}

codeunit 61327 "LT DO Shared"
{
    // One sequence 'LTDOSEQSH' for the two codeunits that call SharedWork.
    procedure SharedWork(P: Text; var State: Text; var Taken: BigInteger)
    var
        Log: Record "LT DO Log";
    begin
        if NumberSequence.Exists('LTDOSEQSH') then
            State := 'found'
        else begin
            NumberSequence.Insert('LTDOSEQSH', 1, 1);
            State := 'created';
        end;
        Taken := NumberSequence.Next('LTDOSEQSH');
        Log.Init();
        Log.Source := CopyStr(P, 1, 30);
        Log.Info := State + ':' + Format(Taken);
        Log.Insert();
    end;

    procedure LogRows(P: Text): Text
    var
        Log: Record "LT DO Log";
        Result: Text;
    begin
        Log.SetRange(Source, P);
        if Log.FindSet() then
            repeat
                Result += '[' + Log.Info + ']';
            until Log.Next() = 0;
        if Result = '' then
            Result := 'none';
        exit(Result);
    end;
}

codeunit 61328 "LT DO Share One"
{
    Subtype = Test;

    trigger OnRun()
    begin
        Shared.SharedWork('X1', State, Taken);
    end;

    [Test]
    procedure X1_ReadsSharedSequence()
    begin
        Error('OBS X1 state=%1 taken=%2 log_x1=%3 log_x2=%4', State, Taken, Shared.LogRows('X1'), Shared.LogRows('X2'));
    end;

    var
        Shared: Codeunit "LT DO Shared";
        State: Text;
        Taken: BigInteger;
}

codeunit 61329 "LT DO Share Two"
{
    Subtype = Test;

    trigger OnRun()
    begin
        Shared.SharedWork('X2', State, Taken);
    end;

    [Test]
    procedure X2_ReadsSharedSequence()
    begin
        Error('OBS X2 state=%1 taken=%2 log_x1=%3 log_x2=%4', State, Taken, Shared.LogRows('X1'), Shared.LogRows('X2'));
    end;

    var
        Shared: Codeunit "LT DO Shared";
        State: Text;
        Taken: BigInteger;
}
