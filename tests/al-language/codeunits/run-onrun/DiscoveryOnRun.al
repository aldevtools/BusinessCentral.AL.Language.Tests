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
// Cells. Every OnRun writes four things: a row in "LT DO Row" (a), a number sequence it creates when missing and takes Next from (b),
// an IsolatedStorage key it sets when missing (c) and a counter in a SingleInstance codeunit (d). It records, on its instance,
// what it found: 'found' when the sequence or key was there already, 'created' when it made it. Observations of the first test:
// onrun_calls = how often OnRun ran on this instance; seq / is = what OnRun found; taken = the number Next gave in OnRun (1 would
// be the first OnRun that ever ran); rows, seqcur, is_now = the state the test finds.
//   - "LT DO Cell A": OnRun without Commit. Two tests, both observe.
//   - "LT DO Cell B": OnRun with Commit at its end. Test 1 inserts a marker row and passes, tests 2 and 3 observe.
//   - "LT DO Cell C": control without an OnRun trigger; observes the state it would have created (nothing).
//   - "LT DO Reader": a test codeunit with no OnRun that runs after the cells in the same suite and reads what is left (after the
//     cells' codeunit runs ended under 130450).
// The expected values are the readings of the observe round (the failure messages of Observer.Finish()), turned into Expect and Verify
// by convert.py, verbatim; 27.5, 28.5 and 29.0 read the same, so no cell has a version guard. si_in_onrun, si_now and a_si are ignored.
// Facts in plain words: the discovery run made the sequence and the key before the run ('found' in the run's OnRun), took the number 1,
// so the run's OnRun took 2: exactly one discovery OnRun per suite fill, one OnRun in the run. The discovery's row, sequence and key
// are committed, with or without a Commit in OnRun. The test sees two rows (the discovery's and the run's OnRun); after the codeunit ran,
// the run's own row is rolled back and the discovery's row, the sequence and the key stay. The marker of test 1 stays for test 2
// (Codeunit isolation). The control codeunit sees nothing.
// The SingleInstance counter is observed and not asserted: the suite fill runs in another session than the run on these legs, so it
// reads 1 (only the run's OnRun); where the fill and the run share a client session it may read 2.
// Object ids 74670-74675.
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
