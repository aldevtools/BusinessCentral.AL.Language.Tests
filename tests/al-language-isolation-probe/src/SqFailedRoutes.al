// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-transactionmodel-attribute
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-requiredtestisolation-property
// Scope: in-scope
// Fixtures used: none (own objects 76950-76952, cells 76960-76988, readers 76998 and 76999)
// singleinstance-shared-on-purpose: every cell notes its readings and sequence names in "LT SQR Log" (76951); the readers 76998 and 76999 assert them.
// Probe (AL Runner issue 9473, second question; corpus issue 1817): what a failed test leaves of a number sequence, for three shapes
// the runner answers with an unpinned rule: the TestRunnerHub, a run without test isolation (the hub with RequiredTestIsolation =
// Disabled, the nearest BC shape of a scratch run), and tests with TransactionModel AutoRollback or None.
// Neighbours: SqFailedSeq.al and SqFailedSeqFixture.al (the same question under runners 130450 and 61301).
//
// Each cell is one test codeunit. Its tests run in declaration order. A test whose name ends in _Fails raises an Error on purpose
// at its end. A test whose name ends in _Reads passes: it notes the state of the cell's sequences ('cur=<Current>' or 'missing')
// and of their rows ('row=<Note>' or 'row=none') in the log. The reader of the group, a later test codeunit, first reads every
// sequence again after the cell's codeunit ended ('later'), then asserts one line per cell. Sequence names carry a token that
// OnRun draws, so every run of OnRun uses new names. A discovery pass that runs OnRun first therefore cannot leave a sequence
// under the names the run reads; this is why these readings do not depend on the discovery pass, unlike B1-B6 'later' in
// SqReader.al, whose names come from a token kept for the whole session (corpus issue 1817). Insert(Name, 1, 1) and one Next give cur=1; OnRun's Insert and two Next give cur=2.
// Cells (H: RequiredTestIsolation = Codeunit; W: the same cells with a Message and a used MessageHandler in every test, so the
// Linux harness runs them over the websocket under runner 130450; D: RequiredTestIsolation = Disabled):
//   N3   OnRun makes the sequence. a: row Insert, Restart(500), fails. b reads.
//   P3   OnRun makes the sequence and its row. a: row Modify, Restart(500), fails. b reads.
//   Z3   OnRun makes the sequence. a: Restart(500), fails (no row anywhere). b reads.
//   P13  a: INIT row Insert, Commit(), row Insert, sequence Insert and Next, fails. b reads.
//   Z13  a: sequence Insert and Next, fails (no row). b reads.
//   S1   a: sequence Insert and Next, row Insert, Commit(), fails. b reads.
//   AR1  a [AutoRollback]: Insert and Next, passes. b reads. c [AutoRollback]: Insert and Next, fails. d reads.
//        e (AutoCommit): Insert and Next, fails. f reads.  AR2: the same with a row Insert after each Next.
//   TN1, TN2  AR1 and AR2 with [TransactionModel(TransactionModel::None)] on a and c.
//   RN   a: Insert and Next, Commit(), passes. b: Restart(500), Next, row Insert, fails. c reads.  RNz: RN without the row.
//   DZ, DP, DC  (D only) a: Insert and Next, then nothing (DZ), a row Insert (DP) or Commit() (DC), fails. b reads.
//   DN3, DP3    (D only) N3 without the row in a (DN3), and P3 (DP3).
//
// Asserted (runner 130450, the way the Windows nightly runs this app; also runner 61301): the readings of a local BC 27.5, 28.5
// and 29.0 on Windows under runner 130450, with the discovery pass in the same session as the run and in another session, the
// same in every run; the Linux harness gave the same readings for the W cells on 28.5. Every cell, on every version alike:
//   - A failed AutoCommit test takes back what it did after the last commit when it wrote a table row: the new sequence is gone
//     (P13, DP; RN, although an earlier test committed it with an AL Commit(); in P13 the INIT row that Commit() preceded stays), a Restart is undone (P3: cur=2), and a
//     sequence OnRun made without a row before the test is gone too (N3: missing). Without a row write the sequence stays as
//     the test left it (Z13, DZ: cur=1; Z3, DN3: cur=500; RNz: cur=500). S1 (row, then Commit(), then the failure): cur=1, row kept.
//   - AutoRollback: a test that took a number and wrote no row leaves the sequence (AR1: cur=1 in every later test of the
//     codeunit, after its own end, after a failed AutoRollback test and after a failed AutoCommit test); with a row write the
//     sequence is gone in the next test (AR2), whether the test passed or failed.
//   - None: a row Insert in a [TransactionModel(TransactionModel::None)] test raises "A transaction must be started before
//     changes can be made to the database." (TN2 a and c, which therefore fail); their sequences stay (cur=1), like TN1.
//     TN2 e (AutoCommit, row, fails): its sequence is gone.
//   - After the codeunit ended (later): every sequence of every cell is gone, rows too (Codeunit isolation), D cells included.
//
// Not asserted here (the nightly has no TestRunnerHub route); measured on the same local BCs, for the runtime's assumption entries:
//   - TestRunnerHub, Windows (three runs on 27.5, 28.5 and 29.0) and the Linux harness (H and D cells, 27.5, 28.5 and 29.0):
//     every H cell reads as under runner 130450. Two exceptions: W N3 (a Message and a MessageHandler in each test) reads
//     cur=2 in b on the Windows hub in all nine runs (three per version; the Restart is undone, the OnRun sequence stays),
//     while H N3 and runner 130450 read missing: it depends on the shape, not on chance. RN reads cur=1 in c on the 27.5 hub
//     in two of six Windows runs and three of three Linux runs, missing in the other Windows runs: on 27.5 the hub result
//     changes from run to run. On 28.5 and 29.0 it reads missing in every run.
//   - TestRunnerHub with RequiredTestIsolation = Disabled (the D cells): the failed test's row is gone, but every sequence stays
//     as the test left it, also after a row write (DP: cur=1) and after the codeunit ended (later: DZ, DP, DC cur=1, DN3
//     cur=500, DP3 cur=2 with its OnRun row).
// BC versions: 27.5, 28.5, 29.0 (no difference between them under runner 130450).

table 76950 "LT SQR Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Key"; Code[50]) { }
        field(2; Note; Text[30]) { }
    }
    keys
    {
        key(PK; "Key") { Clustered = true; }
    }
}

// singleinstance-shared-on-purpose: the cells note their sequence names, the later readers read them.
codeunit 76951 "LT SQR Log"
{
    SingleInstance = true;

    var
        Names: Dictionary of [Text, Text];

    procedure Put(Cell: Text; NameList: Text)
    begin
        Names.Set(Cell, NameList);
    end;

    procedure Get(Cell: Text): Text
    begin
        if Names.ContainsKey(Cell) then
            exit(Names.Get(Cell));
        exit('');
    end;
}

codeunit 76952 "LT SQR Seq"
{
    procedure Make(Name: Text)
    begin
        NumberSequence.Insert(Name, 1, 1);
        if NumberSequence.Next(Name) = 0 then;
        if NumberSequence.Next(Name) = 0 then;
    end;

    procedure State(Name: Text): Text
    begin
        if not NumberSequence.Exists(Name) then
            exit('missing');
        exit('cur=' + Format(NumberSequence.Current(Name), 0, 9));
    end;

    procedure RowIns(Name: Text)
    var
        Row: Record "LT SQR Row";
    begin
        Row."Key" := CopyStr(Name, 1, MaxStrLen(Row."Key"));
        Row.Note := 'ins';
        Row.Insert();
    end;

    procedure RowMod(Name: Text)
    var
        Row: Record "LT SQR Row";
    begin
        Row.Get(CopyStr(Name, 1, MaxStrLen(Row."Key")));
        Row.Note := 'mod';
        Row.Modify();
    end;

    procedure Row(Name: Text): Text
    var
        Row: Record "LT SQR Row";
    begin
        if Row.Get(CopyStr(Name, 1, MaxStrLen(Row."Key"))) then
            exit(Row.Note);
        exit('none');
    end;

    // 'x=<state> row=<note>' per entry of a list 'x:<name>,...'.
    procedure Read(NameList: Text): Text
    var
        Part: Text;
        Result: Text;
        Pos: Integer;
    begin
        if NameList = '' then
            exit('<no entry>');
        foreach Part in NameList.Split(',') do begin
            Pos := StrPos(Part, ':');
            if Result <> '' then
                Result += ' | ';
            Result += CopyStr(Part, 1, Pos - 1) + '=' + State(CopyStr(Part, Pos + 1)) + ' row=' + Row(CopyStr(Part, Pos + 1));
        end;
        exit(Result);
    end;
}
codeunit 76960 "LT SQR HN3"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;
    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 8);
        Seq.Make(N('1'));
        OnRunState := Seq.State(N('1'));
    end;

    var
        Seq: Codeunit "LT SQR Seq";
        Log: Codeunit "LT SQR Log";
        Token: Text;
        OnRunState: Text;

    [Test]
    procedure HN3a_Fails()
    begin
        Seq.RowIns(N('1'));
        NumberSequence.Restart(N('1'), 500);
        Error('HN3a fails on purpose');
    end;

    [Test]
    procedure HN3b_Reads()
    begin
        Log.Put('HN3#names', '1:' + N('1'));
        Log.Put('HN3b', 'onrun=' + OnRunState + ' | ' + Seq.Read('1:' + N('1')));
    end;

    local procedure N(Suffix: Text): Text
    begin
        exit('LTSQRHN3' + Suffix + Token);
    end;
}

codeunit 76961 "LT SQR HP3"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;
    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 8);
        Seq.Make(N('1'));
        Seq.RowIns(N('1'));
        OnRunState := Seq.State(N('1'));
    end;

    var
        Seq: Codeunit "LT SQR Seq";
        Log: Codeunit "LT SQR Log";
        Token: Text;
        OnRunState: Text;

    [Test]
    procedure HP3a_Fails()
    begin
        Seq.RowMod(N('1'));
        NumberSequence.Restart(N('1'), 500);
        Error('HP3a fails on purpose');
    end;

    [Test]
    procedure HP3b_Reads()
    begin
        Log.Put('HP3#names', '1:' + N('1'));
        Log.Put('HP3b', 'onrun=' + OnRunState + ' | ' + Seq.Read('1:' + N('1')));
    end;

    local procedure N(Suffix: Text): Text
    begin
        exit('LTSQRHP3' + Suffix + Token);
    end;
}

codeunit 76962 "LT SQR HZ3"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;
    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 8);
        Seq.Make(N('1'));
        OnRunState := Seq.State(N('1'));
    end;

    var
        Seq: Codeunit "LT SQR Seq";
        Log: Codeunit "LT SQR Log";
        Token: Text;
        OnRunState: Text;

    [Test]
    procedure HZ3a_Fails()
    begin
        NumberSequence.Restart(N('1'), 500);
        Error('HZ3a fails on purpose');
    end;

    [Test]
    procedure HZ3b_Reads()
    begin
        Log.Put('HZ3#names', '1:' + N('1'));
        Log.Put('HZ3b', 'onrun=' + OnRunState + ' | ' + Seq.Read('1:' + N('1')));
    end;

    local procedure N(Suffix: Text): Text
    begin
        exit('LTSQRHZ3' + Suffix + Token);
    end;
}

codeunit 76963 "LT SQR HP13"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;
    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 8);
    end;

    var
        Seq: Codeunit "LT SQR Seq";
        Log: Codeunit "LT SQR Log";
        Token: Text;
        OnRunState: Text;

    [Test]
    procedure HP13a_Fails()
    begin
        Seq.RowIns(N('init'));
        Commit();
        Seq.RowIns(N('1'));
        NumberSequence.Insert(N('1'), 1, 1);
        if NumberSequence.Next(N('1')) = 0 then;
        Error('HP13a fails on purpose');
    end;

    [Test]
    procedure HP13b_Reads()
    begin
        Log.Put('HP13#names', 'init:' + N('init') + ',' + '1:' + N('1'));
        Log.Put('HP13b', 'onrun=' + OnRunState + ' | ' + Seq.Read('init:' + N('init') + ',' + '1:' + N('1')));
    end;

    local procedure N(Suffix: Text): Text
    begin
        exit('LTSQRHP13' + Suffix + Token);
    end;
}

codeunit 76964 "LT SQR HZ13"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;
    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 8);
    end;

    var
        Seq: Codeunit "LT SQR Seq";
        Log: Codeunit "LT SQR Log";
        Token: Text;
        OnRunState: Text;

    [Test]
    procedure HZ13a_Fails()
    begin
        NumberSequence.Insert(N('1'), 1, 1);
        if NumberSequence.Next(N('1')) = 0 then;
        Error('HZ13a fails on purpose');
    end;

    [Test]
    procedure HZ13b_Reads()
    begin
        Log.Put('HZ13#names', '1:' + N('1'));
        Log.Put('HZ13b', 'onrun=' + OnRunState + ' | ' + Seq.Read('1:' + N('1')));
    end;

    local procedure N(Suffix: Text): Text
    begin
        exit('LTSQRHZ13' + Suffix + Token);
    end;
}

codeunit 76965 "LT SQR HS1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;
    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 8);
    end;

    var
        Seq: Codeunit "LT SQR Seq";
        Log: Codeunit "LT SQR Log";
        Token: Text;
        OnRunState: Text;

    [Test]
    procedure HS1a_Fails()
    begin
        NumberSequence.Insert(N('1'), 1, 1);
        if NumberSequence.Next(N('1')) = 0 then;
        Seq.RowIns(N('1'));
        Commit();
        Error('HS1a fails on purpose');
    end;

    [Test]
    procedure HS1b_Reads()
    begin
        Log.Put('HS1#names', '1:' + N('1'));
        Log.Put('HS1b', 'onrun=' + OnRunState + ' | ' + Seq.Read('1:' + N('1')));
    end;

    local procedure N(Suffix: Text): Text
    begin
        exit('LTSQRHS1' + Suffix + Token);
    end;
}

codeunit 76966 "LT SQR HAR1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;
    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 8);
    end;

    var
        Seq: Codeunit "LT SQR Seq";
        Log: Codeunit "LT SQR Log";
        Token: Text;
        OnRunState: Text;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure HAR1a_Passes()
    begin
        NumberSequence.Insert(N('a'), 1, 1);
        if NumberSequence.Next(N('a')) = 0 then;
    end;

    [Test]
    procedure HAR1b_Reads()
    begin
        Log.Put('HAR1#names', 'a:' + N('a'));
        Log.Put('HAR1b', 'onrun=' + OnRunState + ' | ' + Seq.Read('a:' + N('a')));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure HAR1c_Fails()
    begin
        NumberSequence.Insert(N('c'), 1, 1);
        if NumberSequence.Next(N('c')) = 0 then;
        Error('HAR1c fails on purpose');
    end;

    [Test]
    procedure HAR1d_Reads()
    begin
        Log.Put('HAR1#names', 'a:' + N('a') + ',' + 'c:' + N('c'));
        Log.Put('HAR1d', 'onrun=' + OnRunState + ' | ' + Seq.Read('a:' + N('a') + ',' + 'c:' + N('c')));
    end;

    [Test]
    procedure HAR1e_Fails()
    begin
        NumberSequence.Insert(N('e'), 1, 1);
        if NumberSequence.Next(N('e')) = 0 then;
        Error('HAR1e fails on purpose');
    end;

    [Test]
    procedure HAR1f_Reads()
    begin
        Log.Put('HAR1#names', 'a:' + N('a') + ',' + 'c:' + N('c') + ',' + 'e:' + N('e'));
        Log.Put('HAR1f', 'onrun=' + OnRunState + ' | ' + Seq.Read('a:' + N('a') + ',' + 'c:' + N('c') + ',' + 'e:' + N('e')));
    end;

    local procedure N(Suffix: Text): Text
    begin
        exit('LTSQRHAR1' + Suffix + Token);
    end;
}

codeunit 76967 "LT SQR HAR2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;
    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 8);
    end;

    var
        Seq: Codeunit "LT SQR Seq";
        Log: Codeunit "LT SQR Log";
        Token: Text;
        OnRunState: Text;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure HAR2a_Passes()
    begin
        NumberSequence.Insert(N('a'), 1, 1);
        if NumberSequence.Next(N('a')) = 0 then;
        Seq.RowIns(N('a'));
    end;

    [Test]
    procedure HAR2b_Reads()
    begin
        Log.Put('HAR2#names', 'a:' + N('a'));
        Log.Put('HAR2b', 'onrun=' + OnRunState + ' | ' + Seq.Read('a:' + N('a')));
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure HAR2c_Fails()
    begin
        NumberSequence.Insert(N('c'), 1, 1);
        if NumberSequence.Next(N('c')) = 0 then;
        Seq.RowIns(N('c'));
        Error('HAR2c fails on purpose');
    end;

    [Test]
    procedure HAR2d_Reads()
    begin
        Log.Put('HAR2#names', 'a:' + N('a') + ',' + 'c:' + N('c'));
        Log.Put('HAR2d', 'onrun=' + OnRunState + ' | ' + Seq.Read('a:' + N('a') + ',' + 'c:' + N('c')));
    end;

    [Test]
    procedure HAR2e_Fails()
    begin
        NumberSequence.Insert(N('e'), 1, 1);
        if NumberSequence.Next(N('e')) = 0 then;
        Seq.RowIns(N('e'));
        Error('HAR2e fails on purpose');
    end;

    [Test]
    procedure HAR2f_Reads()
    begin
        Log.Put('HAR2#names', 'a:' + N('a') + ',' + 'c:' + N('c') + ',' + 'e:' + N('e'));
        Log.Put('HAR2f', 'onrun=' + OnRunState + ' | ' + Seq.Read('a:' + N('a') + ',' + 'c:' + N('c') + ',' + 'e:' + N('e')));
    end;

    local procedure N(Suffix: Text): Text
    begin
        exit('LTSQRHAR2' + Suffix + Token);
    end;
}

codeunit 76968 "LT SQR HTN1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;
    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 8);
    end;

    var
        Seq: Codeunit "LT SQR Seq";
        Log: Codeunit "LT SQR Log";
        Token: Text;
        OnRunState: Text;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure HTN1a_Passes()
    begin
        NumberSequence.Insert(N('a'), 1, 1);
        if NumberSequence.Next(N('a')) = 0 then;
    end;

    [Test]
    procedure HTN1b_Reads()
    begin
        Log.Put('HTN1#names', 'a:' + N('a'));
        Log.Put('HTN1b', 'onrun=' + OnRunState + ' | ' + Seq.Read('a:' + N('a')));
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure HTN1c_Fails()
    begin
        NumberSequence.Insert(N('c'), 1, 1);
        if NumberSequence.Next(N('c')) = 0 then;
        Error('HTN1c fails on purpose');
    end;

    [Test]
    procedure HTN1d_Reads()
    begin
        Log.Put('HTN1#names', 'a:' + N('a') + ',' + 'c:' + N('c'));
        Log.Put('HTN1d', 'onrun=' + OnRunState + ' | ' + Seq.Read('a:' + N('a') + ',' + 'c:' + N('c')));
    end;

    [Test]
    procedure HTN1e_Fails()
    begin
        NumberSequence.Insert(N('e'), 1, 1);
        if NumberSequence.Next(N('e')) = 0 then;
        Error('HTN1e fails on purpose');
    end;

    [Test]
    procedure HTN1f_Reads()
    begin
        Log.Put('HTN1#names', 'a:' + N('a') + ',' + 'c:' + N('c') + ',' + 'e:' + N('e'));
        Log.Put('HTN1f', 'onrun=' + OnRunState + ' | ' + Seq.Read('a:' + N('a') + ',' + 'c:' + N('c') + ',' + 'e:' + N('e')));
    end;

    local procedure N(Suffix: Text): Text
    begin
        exit('LTSQRHTN1' + Suffix + Token);
    end;
}

codeunit 76969 "LT SQR HTN2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;
    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 8);
    end;

    var
        Seq: Codeunit "LT SQR Seq";
        Log: Codeunit "LT SQR Log";
        Token: Text;
        OnRunState: Text;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure HTN2a_Passes()
    begin
        NumberSequence.Insert(N('a'), 1, 1);
        if NumberSequence.Next(N('a')) = 0 then;
        Seq.RowIns(N('a'));
    end;

    [Test]
    procedure HTN2b_Reads()
    begin
        Log.Put('HTN2#names', 'a:' + N('a'));
        Log.Put('HTN2b', 'onrun=' + OnRunState + ' | ' + Seq.Read('a:' + N('a')));
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure HTN2c_Fails()
    begin
        NumberSequence.Insert(N('c'), 1, 1);
        if NumberSequence.Next(N('c')) = 0 then;
        Seq.RowIns(N('c'));
        Error('HTN2c fails on purpose');
    end;

    [Test]
    procedure HTN2d_Reads()
    begin
        Log.Put('HTN2#names', 'a:' + N('a') + ',' + 'c:' + N('c'));
        Log.Put('HTN2d', 'onrun=' + OnRunState + ' | ' + Seq.Read('a:' + N('a') + ',' + 'c:' + N('c')));
    end;

    [Test]
    procedure HTN2e_Fails()
    begin
        NumberSequence.Insert(N('e'), 1, 1);
        if NumberSequence.Next(N('e')) = 0 then;
        Seq.RowIns(N('e'));
        Error('HTN2e fails on purpose');
    end;

    [Test]
    procedure HTN2f_Reads()
    begin
        Log.Put('HTN2#names', 'a:' + N('a') + ',' + 'c:' + N('c') + ',' + 'e:' + N('e'));
        Log.Put('HTN2f', 'onrun=' + OnRunState + ' | ' + Seq.Read('a:' + N('a') + ',' + 'c:' + N('c') + ',' + 'e:' + N('e')));
    end;

    local procedure N(Suffix: Text): Text
    begin
        exit('LTSQRHTN2' + Suffix + Token);
    end;
}

codeunit 76970 "LT SQR HRN"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;
    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 8);
    end;

    var
        Seq: Codeunit "LT SQR Seq";
        Log: Codeunit "LT SQR Log";
        Token: Text;
        OnRunState: Text;

    [Test]
    procedure HRNa_Passes()
    begin
        NumberSequence.Insert(N('1'), 1, 1);
        if NumberSequence.Next(N('1')) = 0 then;
        Commit();
    end;

    [Test]
    procedure HRNb_Fails()
    begin
        NumberSequence.Restart(N('1'), 500);
        if NumberSequence.Next(N('1')) = 0 then;
        Seq.RowIns(N('1'));
        Error('HRNb fails on purpose');
    end;

    [Test]
    procedure HRNc_Reads()
    begin
        Log.Put('HRN#names', '1:' + N('1'));
        Log.Put('HRNc', 'onrun=' + OnRunState + ' | ' + Seq.Read('1:' + N('1')));
    end;

    local procedure N(Suffix: Text): Text
    begin
        exit('LTSQRHRN' + Suffix + Token);
    end;
}

codeunit 76971 "LT SQR HRNz"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;
    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 8);
    end;

    var
        Seq: Codeunit "LT SQR Seq";
        Log: Codeunit "LT SQR Log";
        Token: Text;
        OnRunState: Text;

    [Test]
    procedure HRNza_Passes()
    begin
        NumberSequence.Insert(N('1'), 1, 1);
        if NumberSequence.Next(N('1')) = 0 then;
        Commit();
    end;

    [Test]
    procedure HRNzb_Fails()
    begin
        NumberSequence.Restart(N('1'), 500);
        if NumberSequence.Next(N('1')) = 0 then;
        Error('HRNzb fails on purpose');
    end;

    [Test]
    procedure HRNzc_Reads()
    begin
        Log.Put('HRNz#names', '1:' + N('1'));
        Log.Put('HRNzc', 'onrun=' + OnRunState + ' | ' + Seq.Read('1:' + N('1')));
    end;

    local procedure N(Suffix: Text): Text
    begin
        exit('LTSQRHRNz' + Suffix + Token);
    end;
}

codeunit 76972 "LT SQR WN3"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;
    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 8);
        Seq.Make(N('1'));
        OnRunState := Seq.State(N('1'));
    end;

    var
        Seq: Codeunit "LT SQR Seq";
        Log: Codeunit "LT SQR Log";
        Token: Text;
        OnRunState: Text;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WN3a_Fails()
    begin
        Message('w');
        Seq.RowIns(N('1'));
        NumberSequence.Restart(N('1'), 500);
        Error('WN3a fails on purpose');
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WN3b_Reads()
    begin
        Message('w');
        Log.Put('WN3#names', '1:' + N('1'));
        Log.Put('WN3b', 'onrun=' + OnRunState + ' | ' + Seq.Read('1:' + N('1')));
    end;

    [MessageHandler]
    procedure LTSQRMsgHandler(Msg: Text)
    begin
    end;

    local procedure N(Suffix: Text): Text
    begin
        exit('LTSQRWN3' + Suffix + Token);
    end;
}

codeunit 76973 "LT SQR WP3"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;
    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 8);
        Seq.Make(N('1'));
        Seq.RowIns(N('1'));
        OnRunState := Seq.State(N('1'));
    end;

    var
        Seq: Codeunit "LT SQR Seq";
        Log: Codeunit "LT SQR Log";
        Token: Text;
        OnRunState: Text;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WP3a_Fails()
    begin
        Message('w');
        Seq.RowMod(N('1'));
        NumberSequence.Restart(N('1'), 500);
        Error('WP3a fails on purpose');
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WP3b_Reads()
    begin
        Message('w');
        Log.Put('WP3#names', '1:' + N('1'));
        Log.Put('WP3b', 'onrun=' + OnRunState + ' | ' + Seq.Read('1:' + N('1')));
    end;

    [MessageHandler]
    procedure LTSQRMsgHandler(Msg: Text)
    begin
    end;

    local procedure N(Suffix: Text): Text
    begin
        exit('LTSQRWP3' + Suffix + Token);
    end;
}

codeunit 76974 "LT SQR WZ3"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;
    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 8);
        Seq.Make(N('1'));
        OnRunState := Seq.State(N('1'));
    end;

    var
        Seq: Codeunit "LT SQR Seq";
        Log: Codeunit "LT SQR Log";
        Token: Text;
        OnRunState: Text;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WZ3a_Fails()
    begin
        Message('w');
        NumberSequence.Restart(N('1'), 500);
        Error('WZ3a fails on purpose');
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WZ3b_Reads()
    begin
        Message('w');
        Log.Put('WZ3#names', '1:' + N('1'));
        Log.Put('WZ3b', 'onrun=' + OnRunState + ' | ' + Seq.Read('1:' + N('1')));
    end;

    [MessageHandler]
    procedure LTSQRMsgHandler(Msg: Text)
    begin
    end;

    local procedure N(Suffix: Text): Text
    begin
        exit('LTSQRWZ3' + Suffix + Token);
    end;
}

codeunit 76975 "LT SQR WP13"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;
    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 8);
    end;

    var
        Seq: Codeunit "LT SQR Seq";
        Log: Codeunit "LT SQR Log";
        Token: Text;
        OnRunState: Text;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WP13a_Fails()
    begin
        Message('w');
        Seq.RowIns(N('init'));
        Commit();
        Seq.RowIns(N('1'));
        NumberSequence.Insert(N('1'), 1, 1);
        if NumberSequence.Next(N('1')) = 0 then;
        Error('WP13a fails on purpose');
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WP13b_Reads()
    begin
        Message('w');
        Log.Put('WP13#names', 'init:' + N('init') + ',' + '1:' + N('1'));
        Log.Put('WP13b', 'onrun=' + OnRunState + ' | ' + Seq.Read('init:' + N('init') + ',' + '1:' + N('1')));
    end;

    [MessageHandler]
    procedure LTSQRMsgHandler(Msg: Text)
    begin
    end;

    local procedure N(Suffix: Text): Text
    begin
        exit('LTSQRWP13' + Suffix + Token);
    end;
}

codeunit 76976 "LT SQR WZ13"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;
    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 8);
    end;

    var
        Seq: Codeunit "LT SQR Seq";
        Log: Codeunit "LT SQR Log";
        Token: Text;
        OnRunState: Text;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WZ13a_Fails()
    begin
        Message('w');
        NumberSequence.Insert(N('1'), 1, 1);
        if NumberSequence.Next(N('1')) = 0 then;
        Error('WZ13a fails on purpose');
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WZ13b_Reads()
    begin
        Message('w');
        Log.Put('WZ13#names', '1:' + N('1'));
        Log.Put('WZ13b', 'onrun=' + OnRunState + ' | ' + Seq.Read('1:' + N('1')));
    end;

    [MessageHandler]
    procedure LTSQRMsgHandler(Msg: Text)
    begin
    end;

    local procedure N(Suffix: Text): Text
    begin
        exit('LTSQRWZ13' + Suffix + Token);
    end;
}

codeunit 76977 "LT SQR WS1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;
    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 8);
    end;

    var
        Seq: Codeunit "LT SQR Seq";
        Log: Codeunit "LT SQR Log";
        Token: Text;
        OnRunState: Text;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WS1a_Fails()
    begin
        Message('w');
        NumberSequence.Insert(N('1'), 1, 1);
        if NumberSequence.Next(N('1')) = 0 then;
        Seq.RowIns(N('1'));
        Commit();
        Error('WS1a fails on purpose');
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WS1b_Reads()
    begin
        Message('w');
        Log.Put('WS1#names', '1:' + N('1'));
        Log.Put('WS1b', 'onrun=' + OnRunState + ' | ' + Seq.Read('1:' + N('1')));
    end;

    [MessageHandler]
    procedure LTSQRMsgHandler(Msg: Text)
    begin
    end;

    local procedure N(Suffix: Text): Text
    begin
        exit('LTSQRWS1' + Suffix + Token);
    end;
}

codeunit 76978 "LT SQR WAR1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;
    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 8);
    end;

    var
        Seq: Codeunit "LT SQR Seq";
        Log: Codeunit "LT SQR Log";
        Token: Text;
        OnRunState: Text;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure WAR1a_Passes()
    begin
        Message('w');
        NumberSequence.Insert(N('a'), 1, 1);
        if NumberSequence.Next(N('a')) = 0 then;
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WAR1b_Reads()
    begin
        Message('w');
        Log.Put('WAR1#names', 'a:' + N('a'));
        Log.Put('WAR1b', 'onrun=' + OnRunState + ' | ' + Seq.Read('a:' + N('a')));
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure WAR1c_Fails()
    begin
        Message('w');
        NumberSequence.Insert(N('c'), 1, 1);
        if NumberSequence.Next(N('c')) = 0 then;
        Error('WAR1c fails on purpose');
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WAR1d_Reads()
    begin
        Message('w');
        Log.Put('WAR1#names', 'a:' + N('a') + ',' + 'c:' + N('c'));
        Log.Put('WAR1d', 'onrun=' + OnRunState + ' | ' + Seq.Read('a:' + N('a') + ',' + 'c:' + N('c')));
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WAR1e_Fails()
    begin
        Message('w');
        NumberSequence.Insert(N('e'), 1, 1);
        if NumberSequence.Next(N('e')) = 0 then;
        Error('WAR1e fails on purpose');
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WAR1f_Reads()
    begin
        Message('w');
        Log.Put('WAR1#names', 'a:' + N('a') + ',' + 'c:' + N('c') + ',' + 'e:' + N('e'));
        Log.Put('WAR1f', 'onrun=' + OnRunState + ' | ' + Seq.Read('a:' + N('a') + ',' + 'c:' + N('c') + ',' + 'e:' + N('e')));
    end;

    [MessageHandler]
    procedure LTSQRMsgHandler(Msg: Text)
    begin
    end;

    local procedure N(Suffix: Text): Text
    begin
        exit('LTSQRWAR1' + Suffix + Token);
    end;
}

codeunit 76979 "LT SQR WAR2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;
    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 8);
    end;

    var
        Seq: Codeunit "LT SQR Seq";
        Log: Codeunit "LT SQR Log";
        Token: Text;
        OnRunState: Text;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure WAR2a_Passes()
    begin
        Message('w');
        NumberSequence.Insert(N('a'), 1, 1);
        if NumberSequence.Next(N('a')) = 0 then;
        Seq.RowIns(N('a'));
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WAR2b_Reads()
    begin
        Message('w');
        Log.Put('WAR2#names', 'a:' + N('a'));
        Log.Put('WAR2b', 'onrun=' + OnRunState + ' | ' + Seq.Read('a:' + N('a')));
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure WAR2c_Fails()
    begin
        Message('w');
        NumberSequence.Insert(N('c'), 1, 1);
        if NumberSequence.Next(N('c')) = 0 then;
        Seq.RowIns(N('c'));
        Error('WAR2c fails on purpose');
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WAR2d_Reads()
    begin
        Message('w');
        Log.Put('WAR2#names', 'a:' + N('a') + ',' + 'c:' + N('c'));
        Log.Put('WAR2d', 'onrun=' + OnRunState + ' | ' + Seq.Read('a:' + N('a') + ',' + 'c:' + N('c')));
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WAR2e_Fails()
    begin
        Message('w');
        NumberSequence.Insert(N('e'), 1, 1);
        if NumberSequence.Next(N('e')) = 0 then;
        Seq.RowIns(N('e'));
        Error('WAR2e fails on purpose');
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WAR2f_Reads()
    begin
        Message('w');
        Log.Put('WAR2#names', 'a:' + N('a') + ',' + 'c:' + N('c') + ',' + 'e:' + N('e'));
        Log.Put('WAR2f', 'onrun=' + OnRunState + ' | ' + Seq.Read('a:' + N('a') + ',' + 'c:' + N('c') + ',' + 'e:' + N('e')));
    end;

    [MessageHandler]
    procedure LTSQRMsgHandler(Msg: Text)
    begin
    end;

    local procedure N(Suffix: Text): Text
    begin
        exit('LTSQRWAR2' + Suffix + Token);
    end;
}

codeunit 76980 "LT SQR WTN1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;
    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 8);
    end;

    var
        Seq: Codeunit "LT SQR Seq";
        Log: Codeunit "LT SQR Log";
        Token: Text;
        OnRunState: Text;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    [TransactionModel(TransactionModel::None)]
    procedure WTN1a_Passes()
    begin
        Message('w');
        NumberSequence.Insert(N('a'), 1, 1);
        if NumberSequence.Next(N('a')) = 0 then;
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WTN1b_Reads()
    begin
        Message('w');
        Log.Put('WTN1#names', 'a:' + N('a'));
        Log.Put('WTN1b', 'onrun=' + OnRunState + ' | ' + Seq.Read('a:' + N('a')));
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    [TransactionModel(TransactionModel::None)]
    procedure WTN1c_Fails()
    begin
        Message('w');
        NumberSequence.Insert(N('c'), 1, 1);
        if NumberSequence.Next(N('c')) = 0 then;
        Error('WTN1c fails on purpose');
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WTN1d_Reads()
    begin
        Message('w');
        Log.Put('WTN1#names', 'a:' + N('a') + ',' + 'c:' + N('c'));
        Log.Put('WTN1d', 'onrun=' + OnRunState + ' | ' + Seq.Read('a:' + N('a') + ',' + 'c:' + N('c')));
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WTN1e_Fails()
    begin
        Message('w');
        NumberSequence.Insert(N('e'), 1, 1);
        if NumberSequence.Next(N('e')) = 0 then;
        Error('WTN1e fails on purpose');
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WTN1f_Reads()
    begin
        Message('w');
        Log.Put('WTN1#names', 'a:' + N('a') + ',' + 'c:' + N('c') + ',' + 'e:' + N('e'));
        Log.Put('WTN1f', 'onrun=' + OnRunState + ' | ' + Seq.Read('a:' + N('a') + ',' + 'c:' + N('c') + ',' + 'e:' + N('e')));
    end;

    [MessageHandler]
    procedure LTSQRMsgHandler(Msg: Text)
    begin
    end;

    local procedure N(Suffix: Text): Text
    begin
        exit('LTSQRWTN1' + Suffix + Token);
    end;
}

codeunit 76981 "LT SQR WTN2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;
    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 8);
    end;

    var
        Seq: Codeunit "LT SQR Seq";
        Log: Codeunit "LT SQR Log";
        Token: Text;
        OnRunState: Text;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    [TransactionModel(TransactionModel::None)]
    procedure WTN2a_Passes()
    begin
        Message('w');
        NumberSequence.Insert(N('a'), 1, 1);
        if NumberSequence.Next(N('a')) = 0 then;
        Seq.RowIns(N('a'));
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WTN2b_Reads()
    begin
        Message('w');
        Log.Put('WTN2#names', 'a:' + N('a'));
        Log.Put('WTN2b', 'onrun=' + OnRunState + ' | ' + Seq.Read('a:' + N('a')));
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    [TransactionModel(TransactionModel::None)]
    procedure WTN2c_Fails()
    begin
        Message('w');
        NumberSequence.Insert(N('c'), 1, 1);
        if NumberSequence.Next(N('c')) = 0 then;
        Seq.RowIns(N('c'));
        Error('WTN2c fails on purpose');
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WTN2d_Reads()
    begin
        Message('w');
        Log.Put('WTN2#names', 'a:' + N('a') + ',' + 'c:' + N('c'));
        Log.Put('WTN2d', 'onrun=' + OnRunState + ' | ' + Seq.Read('a:' + N('a') + ',' + 'c:' + N('c')));
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WTN2e_Fails()
    begin
        Message('w');
        NumberSequence.Insert(N('e'), 1, 1);
        if NumberSequence.Next(N('e')) = 0 then;
        Seq.RowIns(N('e'));
        Error('WTN2e fails on purpose');
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WTN2f_Reads()
    begin
        Message('w');
        Log.Put('WTN2#names', 'a:' + N('a') + ',' + 'c:' + N('c') + ',' + 'e:' + N('e'));
        Log.Put('WTN2f', 'onrun=' + OnRunState + ' | ' + Seq.Read('a:' + N('a') + ',' + 'c:' + N('c') + ',' + 'e:' + N('e')));
    end;

    [MessageHandler]
    procedure LTSQRMsgHandler(Msg: Text)
    begin
    end;

    local procedure N(Suffix: Text): Text
    begin
        exit('LTSQRWTN2' + Suffix + Token);
    end;
}

codeunit 76982 "LT SQR WRN"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;
    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 8);
    end;

    var
        Seq: Codeunit "LT SQR Seq";
        Log: Codeunit "LT SQR Log";
        Token: Text;
        OnRunState: Text;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WRNa_Passes()
    begin
        Message('w');
        NumberSequence.Insert(N('1'), 1, 1);
        if NumberSequence.Next(N('1')) = 0 then;
        Commit();
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WRNb_Fails()
    begin
        Message('w');
        NumberSequence.Restart(N('1'), 500);
        if NumberSequence.Next(N('1')) = 0 then;
        Seq.RowIns(N('1'));
        Error('WRNb fails on purpose');
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WRNc_Reads()
    begin
        Message('w');
        Log.Put('WRN#names', '1:' + N('1'));
        Log.Put('WRNc', 'onrun=' + OnRunState + ' | ' + Seq.Read('1:' + N('1')));
    end;

    [MessageHandler]
    procedure LTSQRMsgHandler(Msg: Text)
    begin
    end;

    local procedure N(Suffix: Text): Text
    begin
        exit('LTSQRWRN' + Suffix + Token);
    end;
}

codeunit 76983 "LT SQR WRNz"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;
    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 8);
    end;

    var
        Seq: Codeunit "LT SQR Seq";
        Log: Codeunit "LT SQR Log";
        Token: Text;
        OnRunState: Text;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WRNza_Passes()
    begin
        Message('w');
        NumberSequence.Insert(N('1'), 1, 1);
        if NumberSequence.Next(N('1')) = 0 then;
        Commit();
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WRNzb_Fails()
    begin
        Message('w');
        NumberSequence.Restart(N('1'), 500);
        if NumberSequence.Next(N('1')) = 0 then;
        Error('WRNzb fails on purpose');
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure WRNzc_Reads()
    begin
        Message('w');
        Log.Put('WRNz#names', '1:' + N('1'));
        Log.Put('WRNzc', 'onrun=' + OnRunState + ' | ' + Seq.Read('1:' + N('1')));
    end;

    [MessageHandler]
    procedure LTSQRMsgHandler(Msg: Text)
    begin
    end;

    local procedure N(Suffix: Text): Text
    begin
        exit('LTSQRWRNz' + Suffix + Token);
    end;
}

codeunit 76984 "LT SQR DZ"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;
    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 8);
    end;

    var
        Seq: Codeunit "LT SQR Seq";
        Log: Codeunit "LT SQR Log";
        Token: Text;
        OnRunState: Text;

    [Test]
    procedure DZa_Fails()
    begin
        NumberSequence.Insert(N('1'), 1, 1);
        if NumberSequence.Next(N('1')) = 0 then;
        Error('DZa fails on purpose');
    end;

    [Test]
    procedure DZb_Reads()
    begin
        Log.Put('DZ#names', '1:' + N('1'));
        Log.Put('DZb', 'onrun=' + OnRunState + ' | ' + Seq.Read('1:' + N('1')));
    end;

    local procedure N(Suffix: Text): Text
    begin
        exit('LTSQRDZ' + Suffix + Token);
    end;
}

codeunit 76985 "LT SQR DP"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;
    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 8);
    end;

    var
        Seq: Codeunit "LT SQR Seq";
        Log: Codeunit "LT SQR Log";
        Token: Text;
        OnRunState: Text;

    [Test]
    procedure DPa_Fails()
    begin
        NumberSequence.Insert(N('1'), 1, 1);
        if NumberSequence.Next(N('1')) = 0 then;
        Seq.RowIns(N('1'));
        Error('DPa fails on purpose');
    end;

    [Test]
    procedure DPb_Reads()
    begin
        Log.Put('DP#names', '1:' + N('1'));
        Log.Put('DPb', 'onrun=' + OnRunState + ' | ' + Seq.Read('1:' + N('1')));
    end;

    local procedure N(Suffix: Text): Text
    begin
        exit('LTSQRDP' + Suffix + Token);
    end;
}

codeunit 76986 "LT SQR DC"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;
    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 8);
    end;

    var
        Seq: Codeunit "LT SQR Seq";
        Log: Codeunit "LT SQR Log";
        Token: Text;
        OnRunState: Text;

    [Test]
    procedure DCa_Fails()
    begin
        NumberSequence.Insert(N('1'), 1, 1);
        if NumberSequence.Next(N('1')) = 0 then;
        Commit();
        Error('DCa fails on purpose');
    end;

    [Test]
    procedure DCb_Reads()
    begin
        Log.Put('DC#names', '1:' + N('1'));
        Log.Put('DCb', 'onrun=' + OnRunState + ' | ' + Seq.Read('1:' + N('1')));
    end;

    local procedure N(Suffix: Text): Text
    begin
        exit('LTSQRDC' + Suffix + Token);
    end;
}

codeunit 76987 "LT SQR DN3"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;
    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 8);
        Seq.Make(N('1'));
        OnRunState := Seq.State(N('1'));
    end;

    var
        Seq: Codeunit "LT SQR Seq";
        Log: Codeunit "LT SQR Log";
        Token: Text;
        OnRunState: Text;

    [Test]
    procedure DN3a_Fails()
    begin
        NumberSequence.Restart(N('1'), 500);
        Error('DN3a fails on purpose');
    end;

    [Test]
    procedure DN3b_Reads()
    begin
        Log.Put('DN3#names', '1:' + N('1'));
        Log.Put('DN3b', 'onrun=' + OnRunState + ' | ' + Seq.Read('1:' + N('1')));
    end;

    local procedure N(Suffix: Text): Text
    begin
        exit('LTSQRDN3' + Suffix + Token);
    end;
}

codeunit 76988 "LT SQR DP3"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;
    trigger OnRun()
    begin
        Token := CopyStr(DelChr(Format(CreateGuid()), '=', '{}-'), 1, 8);
        Seq.Make(N('1'));
        Seq.RowIns(N('1'));
        OnRunState := Seq.State(N('1'));
    end;

    var
        Seq: Codeunit "LT SQR Seq";
        Log: Codeunit "LT SQR Log";
        Token: Text;
        OnRunState: Text;

    [Test]
    procedure DP3a_Fails()
    begin
        Seq.RowMod(N('1'));
        NumberSequence.Restart(N('1'), 500);
        Error('DP3a fails on purpose');
    end;

    [Test]
    procedure DP3b_Reads()
    begin
        Log.Put('DP3#names', '1:' + N('1'));
        Log.Put('DP3b', 'onrun=' + OnRunState + ' | ' + Seq.Read('1:' + N('1')));
    end;

    local procedure N(Suffix: Text): Text
    begin
        exit('LTSQRDP3' + Suffix + Token);
    end;
}

// Reports every cell of route H: the readings its tests noted, and the state after its codeunit ended.
codeunit 76998 "LT SQR Reader H"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;

    var
        Seq: Codeunit "LT SQR Seq";
        Log: Codeunit "LT SQR Log";

    [Test]
    procedure LaterH_Collect()
    begin
        Log.Put('HN3@later', Seq.Read(Log.Get('HN3#names')));
        Log.Put('HP3@later', Seq.Read(Log.Get('HP3#names')));
        Log.Put('HZ3@later', Seq.Read(Log.Get('HZ3#names')));
        Log.Put('HP13@later', Seq.Read(Log.Get('HP13#names')));
        Log.Put('HZ13@later', Seq.Read(Log.Get('HZ13#names')));
        Log.Put('HS1@later', Seq.Read(Log.Get('HS1#names')));
        Log.Put('HAR1@later', Seq.Read(Log.Get('HAR1#names')));
        Log.Put('HAR2@later', Seq.Read(Log.Get('HAR2#names')));
        Log.Put('HTN1@later', Seq.Read(Log.Get('HTN1#names')));
        Log.Put('HTN2@later', Seq.Read(Log.Get('HTN2#names')));
        Log.Put('HRN@later', Seq.Read(Log.Get('HRN#names')));
        Log.Put('HRNz@later', Seq.Read(Log.Get('HRNz#names')));
        Log.Put('DZ@later', Seq.Read(Log.Get('DZ#names')));
        Log.Put('DP@later', Seq.Read(Log.Get('DP#names')));
        Log.Put('DC@later', Seq.Read(Log.Get('DC#names')));
        Log.Put('DN3@later', Seq.Read(Log.Get('DN3#names')));
        Log.Put('DP3@later', Seq.Read(Log.Get('DP3#names')));
    end;

    [Test]
    procedure LaterH_HN3()
    var
        Actual: Text;
    begin
        Actual := 'b: ' + Log.Get('HN3b') + ' || later: ' + Log.Get('HN3@later');
        Check('HN3', Actual, 'b: onrun=cur=2 | 1=missing row=none || later: 1=missing row=none');
    end;

    [Test]
    procedure LaterH_HP3()
    var
        Actual: Text;
    begin
        Actual := 'b: ' + Log.Get('HP3b') + ' || later: ' + Log.Get('HP3@later');
        Check('HP3', Actual, 'b: onrun=cur=2 | 1=cur=2 row=ins || later: 1=missing row=none');
    end;

    [Test]
    procedure LaterH_HZ3()
    var
        Actual: Text;
    begin
        Actual := 'b: ' + Log.Get('HZ3b') + ' || later: ' + Log.Get('HZ3@later');
        Check('HZ3', Actual, 'b: onrun=cur=2 | 1=cur=500 row=none || later: 1=missing row=none');
    end;

    [Test]
    procedure LaterH_HP13()
    var
        Actual: Text;
    begin
        Actual := 'b: ' + Log.Get('HP13b') + ' || later: ' + Log.Get('HP13@later');
        Check('HP13', Actual, 'b: onrun= | init=missing row=ins | 1=missing row=none || later: init=missing row=none | 1=missing row=none');
    end;

    [Test]
    procedure LaterH_HZ13()
    var
        Actual: Text;
    begin
        Actual := 'b: ' + Log.Get('HZ13b') + ' || later: ' + Log.Get('HZ13@later');
        Check('HZ13', Actual, 'b: onrun= | 1=cur=1 row=none || later: 1=missing row=none');
    end;

    [Test]
    procedure LaterH_HS1()
    var
        Actual: Text;
    begin
        Actual := 'b: ' + Log.Get('HS1b') + ' || later: ' + Log.Get('HS1@later');
        Check('HS1', Actual, 'b: onrun= | 1=cur=1 row=ins || later: 1=missing row=none');
    end;

    [Test]
    procedure LaterH_HAR1()
    var
        Actual: Text;
    begin
        Actual := 'b: ' + Log.Get('HAR1b') + ' || ' + 'd: ' + Log.Get('HAR1d') + ' || ' + 'f: ' + Log.Get('HAR1f') + ' || later: ' + Log.Get('HAR1@later');
        Check('HAR1', Actual, 'b: onrun= | a=cur=1 row=none || d: onrun= | a=cur=1 row=none | c=cur=1 row=none || f: onrun= | a=cur=1 row=none | c=cur=1 row=none | e=cur=1 row=none || later: a=missing row=none | c=missing row=none | e=missing row=none');
    end;

    [Test]
    procedure LaterH_HAR2()
    var
        Actual: Text;
    begin
        Actual := 'b: ' + Log.Get('HAR2b') + ' || ' + 'd: ' + Log.Get('HAR2d') + ' || ' + 'f: ' + Log.Get('HAR2f') + ' || later: ' + Log.Get('HAR2@later');
        Check('HAR2', Actual, 'b: onrun= | a=missing row=none || d: onrun= | a=missing row=none | c=missing row=none || f: onrun= | a=missing row=none | c=missing row=none | e=missing row=none || later: a=missing row=none | c=missing row=none | e=missing row=none');
    end;

    [Test]
    procedure LaterH_HTN1()
    var
        Actual: Text;
    begin
        Actual := 'b: ' + Log.Get('HTN1b') + ' || ' + 'd: ' + Log.Get('HTN1d') + ' || ' + 'f: ' + Log.Get('HTN1f') + ' || later: ' + Log.Get('HTN1@later');
        Check('HTN1', Actual, 'b: onrun= | a=cur=1 row=none || d: onrun= | a=cur=1 row=none | c=cur=1 row=none || f: onrun= | a=cur=1 row=none | c=cur=1 row=none | e=cur=1 row=none || later: a=missing row=none | c=missing row=none | e=missing row=none');
    end;

    [Test]
    procedure LaterH_HTN2()
    var
        Actual: Text;
    begin
        Actual := 'b: ' + Log.Get('HTN2b') + ' || ' + 'd: ' + Log.Get('HTN2d') + ' || ' + 'f: ' + Log.Get('HTN2f') + ' || later: ' + Log.Get('HTN2@later');
        Check('HTN2', Actual, 'b: onrun= | a=cur=1 row=none || d: onrun= | a=cur=1 row=none | c=cur=1 row=none || f: onrun= | a=cur=1 row=none | c=cur=1 row=none | e=missing row=none || later: a=missing row=none | c=missing row=none | e=missing row=none');
    end;

    [Test]
    procedure LaterH_HRN()
    var
        Actual: Text;
    begin
        Actual := 'c: ' + Log.Get('HRNc') + ' || later: ' + Log.Get('HRN@later');
        Check('HRN', Actual, 'c: onrun= | 1=missing row=none || later: 1=missing row=none');
    end;

    [Test]
    procedure LaterH_HRNz()
    var
        Actual: Text;
    begin
        Actual := 'c: ' + Log.Get('HRNzc') + ' || later: ' + Log.Get('HRNz@later');
        Check('HRNz', Actual, 'c: onrun= | 1=cur=500 row=none || later: 1=missing row=none');
    end;

    [Test]
    procedure LaterH_DZ()
    var
        Actual: Text;
    begin
        Actual := 'b: ' + Log.Get('DZb') + ' || later: ' + Log.Get('DZ@later');
        Check('DZ', Actual, 'b: onrun= | 1=cur=1 row=none || later: 1=missing row=none');
    end;

    [Test]
    procedure LaterH_DP()
    var
        Actual: Text;
    begin
        Actual := 'b: ' + Log.Get('DPb') + ' || later: ' + Log.Get('DP@later');
        Check('DP', Actual, 'b: onrun= | 1=missing row=none || later: 1=missing row=none');
    end;

    [Test]
    procedure LaterH_DC()
    var
        Actual: Text;
    begin
        Actual := 'b: ' + Log.Get('DCb') + ' || later: ' + Log.Get('DC@later');
        Check('DC', Actual, 'b: onrun= | 1=cur=1 row=none || later: 1=missing row=none');
    end;

    [Test]
    procedure LaterH_DN3()
    var
        Actual: Text;
    begin
        Actual := 'b: ' + Log.Get('DN3b') + ' || later: ' + Log.Get('DN3@later');
        Check('DN3', Actual, 'b: onrun=cur=2 | 1=cur=500 row=none || later: 1=missing row=none');
    end;

    [Test]
    procedure LaterH_DP3()
    var
        Actual: Text;
    begin
        Actual := 'b: ' + Log.Get('DP3b') + ' || later: ' + Log.Get('DP3@later');
        Check('DP3', Actual, 'b: onrun=cur=2 | 1=cur=2 row=ins || later: 1=missing row=none');
    end;

    local procedure Check(Cell: Text; Actual: Text; Expected: Text)
    begin
        if Actual <> Expected then
            Error('%1: BC read [%2], the probe expects [%3]', Cell, Actual, Expected);
    end;
}

// Reports every cell of route W: the readings its tests noted, and the state after its codeunit ended.
codeunit 76999 "LT SQR Reader W"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;

    var
        Seq: Codeunit "LT SQR Seq";
        Log: Codeunit "LT SQR Log";

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure LaterW_Collect()
    begin
        Message('w');
        Log.Put('WN3@later', Seq.Read(Log.Get('WN3#names')));
        Log.Put('WP3@later', Seq.Read(Log.Get('WP3#names')));
        Log.Put('WZ3@later', Seq.Read(Log.Get('WZ3#names')));
        Log.Put('WP13@later', Seq.Read(Log.Get('WP13#names')));
        Log.Put('WZ13@later', Seq.Read(Log.Get('WZ13#names')));
        Log.Put('WS1@later', Seq.Read(Log.Get('WS1#names')));
        Log.Put('WAR1@later', Seq.Read(Log.Get('WAR1#names')));
        Log.Put('WAR2@later', Seq.Read(Log.Get('WAR2#names')));
        Log.Put('WTN1@later', Seq.Read(Log.Get('WTN1#names')));
        Log.Put('WTN2@later', Seq.Read(Log.Get('WTN2#names')));
        Log.Put('WRN@later', Seq.Read(Log.Get('WRN#names')));
        Log.Put('WRNz@later', Seq.Read(Log.Get('WRNz#names')));
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure LaterW_WN3()
    var
        Actual: Text;
    begin
        Message('w');
        Actual := 'b: ' + Log.Get('WN3b') + ' || later: ' + Log.Get('WN3@later');
        Check('WN3', Actual, 'b: onrun=cur=2 | 1=missing row=none || later: 1=missing row=none');
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure LaterW_WP3()
    var
        Actual: Text;
    begin
        Message('w');
        Actual := 'b: ' + Log.Get('WP3b') + ' || later: ' + Log.Get('WP3@later');
        Check('WP3', Actual, 'b: onrun=cur=2 | 1=cur=2 row=ins || later: 1=missing row=none');
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure LaterW_WZ3()
    var
        Actual: Text;
    begin
        Message('w');
        Actual := 'b: ' + Log.Get('WZ3b') + ' || later: ' + Log.Get('WZ3@later');
        Check('WZ3', Actual, 'b: onrun=cur=2 | 1=cur=500 row=none || later: 1=missing row=none');
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure LaterW_WP13()
    var
        Actual: Text;
    begin
        Message('w');
        Actual := 'b: ' + Log.Get('WP13b') + ' || later: ' + Log.Get('WP13@later');
        Check('WP13', Actual, 'b: onrun= | init=missing row=ins | 1=missing row=none || later: init=missing row=none | 1=missing row=none');
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure LaterW_WZ13()
    var
        Actual: Text;
    begin
        Message('w');
        Actual := 'b: ' + Log.Get('WZ13b') + ' || later: ' + Log.Get('WZ13@later');
        Check('WZ13', Actual, 'b: onrun= | 1=cur=1 row=none || later: 1=missing row=none');
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure LaterW_WS1()
    var
        Actual: Text;
    begin
        Message('w');
        Actual := 'b: ' + Log.Get('WS1b') + ' || later: ' + Log.Get('WS1@later');
        Check('WS1', Actual, 'b: onrun= | 1=cur=1 row=ins || later: 1=missing row=none');
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure LaterW_WAR1()
    var
        Actual: Text;
    begin
        Message('w');
        Actual := 'b: ' + Log.Get('WAR1b') + ' || ' + 'd: ' + Log.Get('WAR1d') + ' || ' + 'f: ' + Log.Get('WAR1f') + ' || later: ' + Log.Get('WAR1@later');
        Check('WAR1', Actual, 'b: onrun= | a=cur=1 row=none || d: onrun= | a=cur=1 row=none | c=cur=1 row=none || f: onrun= | a=cur=1 row=none | c=cur=1 row=none | e=cur=1 row=none || later: a=missing row=none | c=missing row=none | e=missing row=none');
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure LaterW_WAR2()
    var
        Actual: Text;
    begin
        Message('w');
        Actual := 'b: ' + Log.Get('WAR2b') + ' || ' + 'd: ' + Log.Get('WAR2d') + ' || ' + 'f: ' + Log.Get('WAR2f') + ' || later: ' + Log.Get('WAR2@later');
        Check('WAR2', Actual, 'b: onrun= | a=missing row=none || d: onrun= | a=missing row=none | c=missing row=none || f: onrun= | a=missing row=none | c=missing row=none | e=missing row=none || later: a=missing row=none | c=missing row=none | e=missing row=none');
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure LaterW_WTN1()
    var
        Actual: Text;
    begin
        Message('w');
        Actual := 'b: ' + Log.Get('WTN1b') + ' || ' + 'd: ' + Log.Get('WTN1d') + ' || ' + 'f: ' + Log.Get('WTN1f') + ' || later: ' + Log.Get('WTN1@later');
        Check('WTN1', Actual, 'b: onrun= | a=cur=1 row=none || d: onrun= | a=cur=1 row=none | c=cur=1 row=none || f: onrun= | a=cur=1 row=none | c=cur=1 row=none | e=cur=1 row=none || later: a=missing row=none | c=missing row=none | e=missing row=none');
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure LaterW_WTN2()
    var
        Actual: Text;
    begin
        Message('w');
        Actual := 'b: ' + Log.Get('WTN2b') + ' || ' + 'd: ' + Log.Get('WTN2d') + ' || ' + 'f: ' + Log.Get('WTN2f') + ' || later: ' + Log.Get('WTN2@later');
        Check('WTN2', Actual, 'b: onrun= | a=cur=1 row=none || d: onrun= | a=cur=1 row=none | c=cur=1 row=none || f: onrun= | a=cur=1 row=none | c=cur=1 row=none | e=missing row=none || later: a=missing row=none | c=missing row=none | e=missing row=none');
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure LaterW_WRN()
    var
        Actual: Text;
    begin
        Message('w');
        Actual := 'c: ' + Log.Get('WRNc') + ' || later: ' + Log.Get('WRN@later');
        Check('WRN', Actual, 'c: onrun= | 1=missing row=none || later: 1=missing row=none');
    end;

    [Test]
    [HandlerFunctions('LTSQRMsgHandler')]
    procedure LaterW_WRNz()
    var
        Actual: Text;
    begin
        Message('w');
        Actual := 'c: ' + Log.Get('WRNzc') + ' || later: ' + Log.Get('WRNz@later');
        Check('WRNz', Actual, 'c: onrun= | 1=cur=500 row=none || later: 1=missing row=none');
    end;

    [MessageHandler]
    procedure LTSQRMsgHandler(Msg: Text)
    begin
    end;

    local procedure Check(Cell: Text; Actual: Text; Expected: Text)
    begin
        if Actual <> Expected then
            Error('%1: BC read [%2], the probe expects [%3]', Cell, Actual, Expected);
    end;
}

