// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-application
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (AL Runner issue 9858): the AL Test Tool fills a test suite by running codeunit 130452 "Test Runner - Get Methods" on each
// test codeunit. Its OnRun calls CODEUNIT.Run on the test codeunit, so the test codeunit's OnRun runs once during that discovery,
// outside any test isolation, before the run starts. The run under 130450 (TestIsolation = Codeunit) then runs OnRun again.
// What a test sees of what OnRun writes is therefore a mix of the discovery run (kept) and the run's own OnRun.
//
// Which route these codeunits take: none of them declares TestPermissions = Disabled, so the Linux legs run them through the
// websocket runner on every version. That runner fills the suite through the Test Runner Extension, which runs 130452 on each
// test codeunit (the 27.5 note in SeqNextHubFunction.al, from TestRunnerGetMethods.Codeunit.al lines 28 and 38-39), and runs the
// suite under 130450. That is the AL Test Tool's path. The service tier's TestRunnerHub, which the 28.5 and 29.0 legs use for a
// codeunit with TestPermissions = Disabled and no handler (see SeqNextHubFunction.al), does not run the discovery OnRun:
// measured on a local BC 28.5 and 29.0 it reads 'created' where this path reads 'found', and the OnRun writes are gone after the
// run. A hub reading is a harness reading, so no codeunit of this file takes that route.
//
// Cells. Every OnRun of the first group writes four things: a row in "LT DO Row" (a), a number sequence it creates when missing and
// takes Next from (b), an IsolatedStorage key it sets when missing (c) and a counter in a SingleInstance codeunit (d). It records, on
// its instance, what it found: 'found' when the sequence or key was there already, 'created' when it made it. Observations of the first
// test: onrun_calls = how often OnRun ran on this instance; seq / is = what OnRun found; taken = the number Next gave in OnRun (1 would
// be the first OnRun that ever ran); rows, seqcur, is_now = the state the test finds.
//   - "LT DO Cell A": OnRun without Commit. Two tests, both observe.
//   - "LT DO Cell B": OnRun with Commit at its end. Test 1 inserts a marker row and passes, tests 2 and 3 observe.
//   - "LT DO Cell C": control without an OnRun trigger; observes the state it would have created (nothing).
//   - "LT DO Reader": a test codeunit with no OnRun that runs after the cells in the same suite and reads what is left.
//   - "LT DO Share One" / "LT DO Share Two" (X1, X2): both OnRuns use ONE sequence 'LTDOSEQSH' and log what they found and took.
//     This fixes the ORDER: all discovery OnRuns of the suite run before the first codeunit's run (X1 took 1 and created the sequence,
//     X2 took 2, then the run's OnRun of X1 took 3 and of X2 took 4). It is not "each OnRun right before its own codeunit's run".
//   - "LT DO IS Company" / "IS User" / "IS CompanyAndUser": the IsolatedStorage scope other than Module: same as Module (the
//     discovery's key is found in the run, one discovery row stays, the key stays after the run).
//   - "LT DO Seq Company": a company specific sequence (Insert with the fourth argument true): same as the default sequence.
//   - "LT DO Seq NoCompany": a sequence that is NOT company specific: Insert in OnRun works, Next raises "The number sequence
//     'LTDOSEQQN' does not exist." (observed through Codeunit.Run, so the text is kept) and the sequence does not exist afterwards.
//   - "LT DO Msg" / "LT DO Confirm": a Message / Confirm in the discovery OnRun, inside Codeunit.Run. Only that the discovery OnRun
//     reached its end and logged one row is asserted. The error text and the Confirm answer are NOT asserted: they depend on how the
//     test host handles an unhandled UI call (guide rule 2). Local reading on all three majors: Run returned false, "Unhandled UI:
//     Message G message" / "Unhandled UI: Confirm H confirm?", the Confirm answer No. Needs CI observation.
//   - "LT DO Reader Two": reads what the new cells leave (it runs with them in the same suite).
// The expected values are the readings of the observe round (the failure messages of Observer.Finish()), turned into Expect and Verify
// by convert.py, verbatim; 27.5, 28.5 and 29.0 read the same, so no cell has a version guard. si_in_onrun, si_now and a_si are ignored.
// Facts in plain words: the discovery run made the sequence and the key before the run ('found' in the run's OnRun), took the number 1,
// so the run's OnRun took 2: exactly one discovery OnRun per suite fill, one OnRun in the run. The discovery's row, sequence and key
// are committed, with or without a Commit in OnRun. The test sees two rows (the discovery's and the run's OnRun); after the codeunit ran,
// the run's own row is rolled back and the discovery's row, the sequence and the key stay. The marker of test 1 stays for test 2
// (Codeunit isolation). The control codeunit sees nothing.
// The SingleInstance counter is observed and not asserted: the suite fill runs in another session than the run on these legs, so it
// reads 1 (only the run's OnRun); where the fill and the run share a client session it may read 2.
//
// Local facts, NOT asserted here (a codeunit with these shapes gets no result on the Linux legs, so no cell can hold them):
//   - A test codeunit whose OnRun raises an error that nothing catches in discovery (also an uncaught Message or a Next on a sequence
//     that is not company specific) gets NO result and is missing from the suite; the other codeunits run normally.
//   - A test codeunit with TableNo (OnRun with Rec): the run aborts with "You cannot run a test codeunit on a record"; the session is
//     lost and no codeunit has a result.
//   - A suite filtered to one codeunit: only the codeunits in the suite are discovered (measured on 28.5 with X2 alone: X2 took 1 in
//     discovery and 2 in the run).
//   - A discovery OnRun that inserts a row, creates a sequence, commits, inserts a second row and then raises: a reader in the same suite
//     finds the sequence and the first row (committed) and not the second row (rolled back). The raising codeunit itself has no result.
// Not measured: Function and Codeunit custom runners for the new cells (only the nightly probe ids 61300 and 61301 do that); the TestRunnerHub route (28.5 and 29.0, Disabled, no
// handler) in any cell.
//
// The cells must run in one suite: the Reader and Reader Two read what the other codeunits of this file leave and fail when run alone
// (a --codeunit filter). The first values assume a database that never ran these codeunits; a second run on the same database reads
// one more (taken 3, rows 3 in the cells) because the sequences and the keys stay.
// Object ids 74670-74694 (74680, 74681, 74684, 74689 unused).
// BC versions: 27.5, 28.5, 29.0

table 74670 "LT DO Row"
{
    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; Source; Text[30]) { }
    }
    keys { key(PK; "Entry No.") { Clustered = true; } }
}

// singleinstance-shared-on-purpose: the probe asks what a SingleInstance field written by one test codeunit's OnRun shows to a later test codeunit of the same session ("LT DO Cell A", "LT DO Cell B" and "LT DO Reader" read it).
codeunit 74670 "LT DO SI"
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

codeunit 74671 "LT DO Probe"
{
    // What the OnRun of a cell writes. P names the cell: its rows, its sequence 'LTDOSEQ<P>' and its key 'LTDOKEY<P>'.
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

    procedure Rows(P: Text): Text
    var
        Row: Record "LT DO Row";
    begin
        Row.SetRange(Source, P);
        exit(Format(Row.Count()));
    end;

    procedure SeqCurrent(P: Text): Text
    begin
        if not NumberSequence.Exists('LTDOSEQ' + P) then
            exit('missing');
        exit(Format(NumberSequence.Current('LTDOSEQ' + P)));
    end;

    procedure KeyThere(P: Text): Text
    begin
        exit(Format(IsolatedStorage.Contains('LTDOKEY' + P, DataScope::Module)));
    end;

    procedure SiCurrent(P: Text): Text
    var
        SI: Codeunit "LT DO SI";
    begin
        exit(Format(SI.Current(P)));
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

codeunit 74672 "LT DO Cell A"
{
    Subtype = Test;

    trigger OnRun()
    begin
        OnRunCalls += 1;
        Probe.OnRunWork('A', false, SeqState, SeqTaken, IsState, SiCalls);
    end;

    [Test]
    procedure A1_FirstTestObserves()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('onrun_calls', Format(OnRunCalls));
        Observer.Observe('seq', SeqState);
        Observer.Observe('taken', Format(SeqTaken));
        Observer.Observe('is', IsState);
        Observer.Observe('si_in_onrun', Format(SiCalls));
        Observer.Observe('rows', Probe.Rows('A'));
        Observer.Observe('seqcur', Probe.SeqCurrent('A'));
        Observer.Observe('is_now', Probe.KeyThere('A'));
        Observer.Observe('si_now', Probe.SiCurrent('A'));
        Observer.Expect('onrun_calls', '1');
        Observer.Expect('seq', 'found');
        Observer.Expect('taken', '2');
        Observer.Expect('is', 'found');
        Observer.Ignore('si_in_onrun');
        Observer.Expect('rows', '2');
        Observer.Expect('seqcur', '2');
        Observer.Expect('is_now', 'Yes');
        Observer.Ignore('si_now');
        Observer.Verify();
    end;

    [Test]
    procedure A2_SecondTestObserves()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('onrun_calls', Format(OnRunCalls));
        Observer.Observe('rows', Probe.Rows('A'));
        Observer.Observe('seqcur', Probe.SeqCurrent('A'));
        Observer.Observe('is_now', Probe.KeyThere('A'));
        Observer.Expect('onrun_calls', '1');
        Observer.Expect('rows', '2');
        Observer.Expect('seqcur', '2');
        Observer.Expect('is_now', 'Yes');
        Observer.Verify();
    end;

    var
        Probe: Codeunit "LT DO Probe";
        OnRunCalls: Integer;
        SeqState: Text;
        SeqTaken: BigInteger;
        IsState: Text;
        SiCalls: Integer;
}

codeunit 74673 "LT DO Cell B"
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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('onrun_calls', Format(OnRunCalls));
        Observer.Observe('seq', SeqState);
        Observer.Observe('taken', Format(SeqTaken));
        Observer.Observe('is', IsState);
        Observer.Observe('rows', Probe.Rows('B'));
        Observer.Observe('seqcur', Probe.SeqCurrent('B'));
        Observer.Observe('is_now', Probe.KeyThere('B'));
        Observer.Observe('marker_rows', Probe.Rows('B-t1'));
        Observer.Expect('onrun_calls', '1');
        Observer.Expect('seq', 'found');
        Observer.Expect('taken', '2');
        Observer.Expect('is', 'found');
        Observer.Expect('rows', '2');
        Observer.Expect('seqcur', '2');
        Observer.Expect('is_now', 'Yes');
        Observer.Expect('marker_rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure B3_ThirdTestObserves()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('onrun_calls', Format(OnRunCalls));
        Observer.Observe('rows', Probe.Rows('B'));
        Observer.Observe('marker_rows', Probe.Rows('B-t1'));
        Observer.Expect('onrun_calls', '1');
        Observer.Expect('rows', '2');
        Observer.Expect('marker_rows', '1');
        Observer.Verify();
    end;

    var
        Probe: Codeunit "LT DO Probe";
        OnRunCalls: Integer;
        SeqState: Text;
        SeqTaken: BigInteger;
        IsState: Text;
        SiCalls: Integer;
}

codeunit 74674 "LT DO Cell C"
{
    Subtype = Test;

    [Test]
    procedure C1_NoOnRunTrigger()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Probe.Rows('C'));
        Observer.Observe('seqcur', Probe.SeqCurrent('C'));
        Observer.Observe('is_now', Probe.KeyThere('C'));
        Observer.Observe('si_now', Probe.SiCurrent('C'));
        Observer.Expect('rows', '0');
        Observer.Expect('seqcur', 'missing');
        Observer.Expect('is_now', 'No');
        Observer.Expect('si_now', '0');
        Observer.Verify();
    end;

    var
        Probe: Codeunit "LT DO Probe";
}

codeunit 74675 "LT DO Reader"
{
    Subtype = Test;

    [Test]
    procedure R1_ReadsWhatIsLeft()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('a_rows', Probe.Rows('A'));
        Observer.Observe('a_seqcur', Probe.SeqCurrent('A'));
        Observer.Observe('a_is', Probe.KeyThere('A'));
        Observer.Observe('a_si', Probe.SiCurrent('A'));
        Observer.Observe('b_rows', Probe.Rows('B'));
        Observer.Observe('b_seqcur', Probe.SeqCurrent('B'));
        Observer.Observe('b_is', Probe.KeyThere('B'));
        Observer.Observe('b_marker_rows', Probe.Rows('B-t1'));
        Observer.Observe('c_rows', Probe.Rows('C'));
        Observer.Observe('c_seqcur', Probe.SeqCurrent('C'));
        Observer.Observe('c_is', Probe.KeyThere('C'));
        Observer.Expect('a_rows', '1');
        Observer.Expect('a_seqcur', '2');
        Observer.Expect('a_is', 'Yes');
        Observer.Ignore('a_si');
        Observer.Expect('b_rows', '1');
        Observer.Expect('b_seqcur', '2');
        Observer.Expect('b_is', 'Yes');
        Observer.Expect('b_marker_rows', '0');
        Observer.Expect('c_rows', '0');
        Observer.Expect('c_seqcur', 'missing');
        Observer.Expect('c_is', 'No');
        Observer.Verify();
    end;

    var
        Probe: Codeunit "LT DO Probe";
}

table 74676 "LT DO Log"
{
    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; Source; Text[30]) { }
        field(3; Info; Text[100]) { }
    }
    keys { key(PK; "Entry No.") { Clustered = true; } }
}

codeunit 74677 "LT DO Shared"
{
    // One sequence 'LTDOSEQSH' for all codeunits that call SharedWork.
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

    procedure SeqCurrentShared(): Text
    begin
        if not NumberSequence.Exists('LTDOSEQSH') then
            exit('missing');
        exit(Format(NumberSequence.Current('LTDOSEQSH')));
    end;
}

codeunit 74678 "LT DO Share One"
{
    Subtype = Test;

    trigger OnRun()
    begin
        Shared.SharedWork('X1', State, Taken);
    end;

    [Test]
    procedure X1_ReadsSharedSequence()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state', State);
        Observer.Observe('taken', Format(Taken));
        Observer.Observe('seqcur', Shared.SeqCurrentShared());
        Observer.Observe('log_x1', Shared.LogRows('X1'));
        Observer.Observe('log_x2', Shared.LogRows('X2'));
        Observer.Expect('state', 'found');
        Observer.Expect('taken', '3');
        Observer.Expect('seqcur', '3');
        Observer.Expect('log_x1', '[created:1][found:3]');
        Observer.Expect('log_x2', '[found:2]');
        Observer.Verify();
    end;

    var
        Shared: Codeunit "LT DO Shared";
        State: Text;
        Taken: BigInteger;
}

codeunit 74679 "LT DO Share Two"
{
    Subtype = Test;

    trigger OnRun()
    begin
        Shared.SharedWork('X2', State, Taken);
    end;

    [Test]
    procedure X2_ReadsSharedSequence()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state', State);
        Observer.Observe('taken', Format(Taken));
        Observer.Observe('seqcur', Shared.SeqCurrentShared());
        Observer.Observe('log_x1', Shared.LogRows('X1'));
        Observer.Observe('log_x2', Shared.LogRows('X2'));
        Observer.Expect('state', 'found');
        Observer.Expect('taken', '4');
        Observer.Expect('seqcur', '4');
        Observer.Expect('log_x1', '[created:1]');
        Observer.Expect('log_x2', '[found:2][found:4]');
        Observer.Verify();
    end;

    var
        Shared: Codeunit "LT DO Shared";
        State: Text;
        Taken: BigInteger;
}

codeunit 74685 "LT DO IS Company"
{
    Subtype = Test;

    trigger OnRun()
    var
        Log: Record "LT DO Log";
    begin
        OnRunCalls += 1;
        if IsolatedStorage.Contains('LTDOKEYSC', DataScope::Company) then
            State := 'found'
        else begin
            IsolatedStorage.Set('LTDOKEYSC', 'x', DataScope::Company);
            State := 'created';
        end;
        Log.Init();
        Log.Source := 'SC';
        Log.Insert();
    end;

    [Test]
    procedure SC1_ScopeInTheRun()
    var
        Observer: Codeunit "Probe Observer";
        Log: Record "LT DO Log";
    begin
        Observer.Observe('onrun_calls', Format(OnRunCalls));
        Observer.Observe('is', State);
        Observer.Observe('is_now', Format(IsolatedStorage.Contains('LTDOKEYSC', DataScope::Company)));
        Log.SetRange(Source, 'SC');
        Observer.Observe('rows', Format(Log.Count()));
        Observer.Expect('onrun_calls', '1');
        Observer.Expect('is', 'found');
        Observer.Expect('is_now', 'Yes');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    var
        OnRunCalls: Integer;
        State: Text;
}

codeunit 74686 "LT DO IS User"
{
    Subtype = Test;

    trigger OnRun()
    var
        Log: Record "LT DO Log";
    begin
        OnRunCalls += 1;
        if IsolatedStorage.Contains('LTDOKEYSU', DataScope::User) then
            State := 'found'
        else begin
            IsolatedStorage.Set('LTDOKEYSU', 'x', DataScope::User);
            State := 'created';
        end;
        Log.Init();
        Log.Source := 'SU';
        Log.Insert();
    end;

    [Test]
    procedure SU1_ScopeInTheRun()
    var
        Observer: Codeunit "Probe Observer";
        Log: Record "LT DO Log";
    begin
        Observer.Observe('onrun_calls', Format(OnRunCalls));
        Observer.Observe('is', State);
        Observer.Observe('is_now', Format(IsolatedStorage.Contains('LTDOKEYSU', DataScope::User)));
        Log.SetRange(Source, 'SU');
        Observer.Observe('rows', Format(Log.Count()));
        Observer.Expect('onrun_calls', '1');
        Observer.Expect('is', 'found');
        Observer.Expect('is_now', 'Yes');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    var
        OnRunCalls: Integer;
        State: Text;
}

codeunit 74687 "LT DO IS CompanyAndUser"
{
    Subtype = Test;

    trigger OnRun()
    var
        Log: Record "LT DO Log";
    begin
        OnRunCalls += 1;
        if IsolatedStorage.Contains('LTDOKEYSCU', DataScope::CompanyAndUser) then
            State := 'found'
        else begin
            IsolatedStorage.Set('LTDOKEYSCU', 'x', DataScope::CompanyAndUser);
            State := 'created';
        end;
        Log.Init();
        Log.Source := 'SCU';
        Log.Insert();
    end;

    [Test]
    procedure SCU1_ScopeInTheRun()
    var
        Observer: Codeunit "Probe Observer";
        Log: Record "LT DO Log";
    begin
        Observer.Observe('onrun_calls', Format(OnRunCalls));
        Observer.Observe('is', State);
        Observer.Observe('is_now', Format(IsolatedStorage.Contains('LTDOKEYSCU', DataScope::CompanyAndUser)));
        Log.SetRange(Source, 'SCU');
        Observer.Observe('rows', Format(Log.Count()));
        Observer.Expect('onrun_calls', '1');
        Observer.Expect('is', 'found');
        Observer.Expect('is_now', 'Yes');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    var
        OnRunCalls: Integer;
        State: Text;
}

codeunit 74688 "LT DO Seq Company"
{
    Subtype = Test;

    trigger OnRun()
    var
        Log: Record "LT DO Log";
    begin
        OnRunCalls += 1;
        if NumberSequence.Exists('LTDOSEQQC') then
            State := 'found'
        else begin
            NumberSequence.Insert('LTDOSEQQC', 1, 1, true);
            State := 'created';
        end;
        Taken := NumberSequence.Next('LTDOSEQQC');
        Log.Init();
        Log.Source := 'QC';
        Log.Insert();
    end;

    [Test]
    procedure QC1_SequenceInTheRun()
    var
        Observer: Codeunit "Probe Observer";
        Log: Record "LT DO Log";
    begin
        Observer.Observe('onrun_calls', Format(OnRunCalls));
        Observer.Observe('seq', State);
        Observer.Observe('taken', Format(Taken));
        Observer.Observe('seqcur', Format(NumberSequence.Current('LTDOSEQQC')));
        Log.SetRange(Source, 'QC');
        Observer.Observe('rows', Format(Log.Count()));
        Observer.Expect('onrun_calls', '1');
        Observer.Expect('seq', 'found');
        Observer.Expect('taken', '2');
        Observer.Expect('seqcur', '2');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    var
        OnRunCalls: Integer;
        State: Text;
        Taken: BigInteger;
}

codeunit 74690 "LT DO Try Msg"
{
    trigger OnRun()
    begin
        Message('G message');
    end;
}

codeunit 74691 "LT DO Try Confirm"
{
    trigger OnRun()
    begin
        Answer := Confirm('H confirm?', true);
    end;

    procedure GetAnswer(): Boolean
    begin
        exit(Answer);
    end;

    var
        Answer: Boolean;
}

codeunit 74692 "LT DO Try Seq"
{
    trigger OnRun()
    begin
        NumberSequence.Insert('LTDOSEQQN', 1, 1, false);
        Taken := NumberSequence.Next('LTDOSEQQN');
    end;

    procedure GetTaken(): BigInteger
    begin
        exit(Taken);
    end;

    var
        Taken: BigInteger;
}

codeunit 74682 "LT DO Msg"
{
    // Message without a handler, in the discovery OnRun. The call runs inside Codeunit.Run, so the error text is kept.
    Subtype = Test;

    trigger OnRun()
    var
        Log: Record "LT DO Log";
        Try: Codeunit "LT DO Try Msg";
        First: Boolean;
        Ok: Boolean;
    begin
        First := not NumberSequence.Exists('LTDOSEQG');
        if not First then
            exit;
        NumberSequence.Insert('LTDOSEQG', 1, 1);
        Commit();
        ClearLastError();
        Ok := Try.Run();
        Log.Init();
        Log.Source := 'G-result';
        Log.Info := CopyStr(Format(Ok) + ':' + GetLastErrorText(), 1, 100);
        Log.Insert();
    end;

    [Test]
    procedure G1_MessageInDiscovery()
    var
        Observer: Codeunit "Probe Observer";
        Log: Record "LT DO Log";
    begin
        Log.SetRange(Source, 'G-result');
        Observer.Observe('rows', Format(Log.Count()));
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;
}

codeunit 74683 "LT DO Confirm"
{
    Subtype = Test;

    trigger OnRun()
    var
        Log: Record "LT DO Log";
        Try: Codeunit "LT DO Try Confirm";
        First: Boolean;
        Ok: Boolean;
    begin
        First := not NumberSequence.Exists('LTDOSEQH');
        if not First then
            exit;
        NumberSequence.Insert('LTDOSEQH', 1, 1);
        Commit();
        ClearLastError();
        Ok := Try.Run();
        Log.Init();
        Log.Source := 'H-result';
        Log.Info := CopyStr(Format(Ok) + ':' + Format(Try.GetAnswer()) + ':' + GetLastErrorText(), 1, 100);
        Log.Insert();
    end;

    [Test]
    procedure H1_ConfirmInDiscovery()
    var
        Observer: Codeunit "Probe Observer";
        Log: Record "LT DO Log";
    begin
        Log.SetRange(Source, 'H-result');
        Observer.Observe('rows', Format(Log.Count()));
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;
}

codeunit 74693 "LT DO Seq NoCompany"
{
    // A sequence that is not company specific, created inside Codeunit.Run so the error text is kept.
    Subtype = Test;

    trigger OnRun()
    var
        Log: Record "LT DO Log";
        Try: Codeunit "LT DO Try Seq";
        Ok: Boolean;
    begin
        if NumberSequence.Exists('LTDOSEQQN') then
            exit;
        ClearLastError();
        Ok := Try.Run();
        Log.Init();
        Log.Source := 'QN-result';
        Log.Info := CopyStr(Format(Ok) + ':' + Format(Try.GetTaken()) + ':' + GetLastErrorText(), 1, 100);
        Log.Insert();
    end;

    [Test]
    procedure QN1_NoCompanyInDiscovery()
    var
        Observer: Codeunit "Probe Observer";
        Log: Record "LT DO Log";
    begin
        Log.SetRange(Source, 'QN-result');
        Observer.Observe('rows', Format(Log.Count()));
        if Log.FindFirst() then
            Observer.Observe('result', Log.Info);
        Observer.Observe('seq', Format(NumberSequence.Exists('LTDOSEQQN')));
        if NumberSequence.Exists('LTDOSEQQN') then
            Observer.Observe('seqcur', Format(NumberSequence.Current('LTDOSEQQN')));
        Observer.Expect('rows', '2');
        Observer.Expect('result', 'No:0:The number sequence ''LTDOSEQQN'' does not exist.');
        Observer.Expect('seq', 'No');
        Observer.Verify();
    end;
}

codeunit 74694 "LT DO Reader Two"
{
    Subtype = Test;

    [Test]
    procedure R2_ReadsWhatIsLeftOfTheNewCells()
    var
        Observer: Codeunit "Probe Observer";
        Shared: Codeunit "LT DO Shared";
        Log: Record "LT DO Log";
    begin
        Observer.Observe('x1', Shared.LogRows('X1'));
        Observer.Observe('x2', Shared.LogRows('X2'));
        Observer.Observe('seq_shared', Shared.SeqCurrentShared());
        Observer.Observe('sc_rows', Rows('SC'));
        Observer.Observe('su_rows', Rows('SU'));
        Observer.Observe('scu_rows', Rows('SCU'));
        Observer.Observe('qc_rows', Rows('QC'));
        Observer.Observe('is_company', Format(IsolatedStorage.Contains('LTDOKEYSC', DataScope::Company)));
        Observer.Observe('is_user', Format(IsolatedStorage.Contains('LTDOKEYSU', DataScope::User)));
        Observer.Observe('is_cu', Format(IsolatedStorage.Contains('LTDOKEYSCU', DataScope::CompanyAndUser)));
        Observer.Observe('seq_qc', Format(NumberSequence.Exists('LTDOSEQQC')));
        Observer.Observe('qn_rows', Rows('QN-result'));
        Observer.Observe('g_rows', Rows('G-result'));
        Observer.Observe('h_rows', Rows('H-result'));
        Observer.Expect('x1', '[created:1]');
        Observer.Expect('x2', '[found:2]');
        Observer.Expect('seq_shared', '4');
        Observer.Expect('sc_rows', '1');
        Observer.Expect('su_rows', '1');
        Observer.Expect('scu_rows', '1');
        Observer.Expect('qc_rows', '1');
        Observer.Expect('is_company', 'Yes');
        Observer.Expect('is_user', 'Yes');
        Observer.Expect('is_cu', 'Yes');
        Observer.Expect('seq_qc', 'Yes');
        Observer.Expect('qn_rows', '1');
        Observer.Expect('g_rows', '1');
        Observer.Expect('h_rows', '1');
        Observer.Verify();
    end;

    local procedure Rows(P: Text): Text
    var
        Log: Record "LT DO Log";
    begin
        Log.SetRange(Source, P);
        exit(Format(Log.Count()));
    end;
}
