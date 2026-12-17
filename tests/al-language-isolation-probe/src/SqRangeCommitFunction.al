namespace ALLanguage.IsolationProbe;

// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-range-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: what the later tests of a test codeunit read from a number sequence after an earlier test took a Range, ran Commit() around its
//   Next calls, or drew in a guarded run or beside a report or an XMLport, under a test runner codeunit with
//   TestIsolation = Function ("Isol Probe Runner Function", 61300).
// Fixtures used: none, every helper is in this file (the app depends only on Microsoft's Test Runner app)
// Probe (AL Runner issue 10628, review of AL Runner PR 10827): the cells of SeqRangeCommitFunction.al (tests/al-language,
//   codeunits/run-onrun, corpus PR 2242) under runner 61300. In CI that file reads Function isolation through the service tier's
//   TestRunnerHub. This file asks whether a test runner codeunit with TestIsolation = Function gives the same readings.
//
// The route: the job "BC WebService" of ci.yml calls the web service LTWSTestRunner_RunTests (tests/al-language-webservice-runner) with
//   the runner id 61300. The tests run inside that call, in a web-service session without a client.
// The cells of that file have the same name here: "SQRC <cell> <C|F>" there is "LT SQRC <cell> <C|F>" here, with the same steps.
//   Left out: X9, X10, X11, Y9, Y10 and Y11. They open a TestPage, and that ends a test in a web-service session (WsSessionTestPages.al).
//   C = a company-specific sequence (the overloads without CompanySpecific), F = CompanySpecific = false. Seed 100, increment 1.
// What differs from that file:
//   - There is no setup codeunit. The OnRun of each cell codeunit makes its sequence and commits when it is missing. The discovery of the
//     test tool runs OnRun before the tests, and then the OnRun of the test run finds the sequence (SqNextNoCommit.al).
//   - One test, Z_Report, compares the whole log of the cell: the numbers, ' # ', the rows.
//   - The numbers count from the first number of this run, so a second run on the same database can give the same log. The failure message
//     has the distance of that first number from the seed: 'first number seed+0' on a new database.
//   - No version guard on the rows: the runner decides the isolation on every version.
// Shape of a cell: test A does the steps below. Tests B and C each read the rows and Current, then take one Next (R10: B takes a Range).
//   Z reads the same and reports. "2nd": an empty test runs before A.
//   Witness: A, B and C each insert a row right after their last draw. The rows of the cell are counted at the end of A and at the start of B,
//   C and Z. When every test end rolls back they are a=1 b=0 c=0 z=0, and when nothing is rolled back between the tests a=1 b=1 c=2 z=3.
//   In U1 to U8, V5 and W5 test A has a second row: a=2 b=0 c=0 z=0, or a=2 b=2 c=3 z=4.
// No Initialize() and no DeleteAll(), on purpose: the subject is what the test end rolls back, and the witness rows show it. A cleanup at the
//   start of a test would hide a row that leaked from the test before. Each cell's Z_Report has a CLAIM line that reads its log in words.
// Cells, test A:
//   - Range: R1 Range(3). R2 Range(3), Commit(). R3 Commit(), Range(3). R4 as R1, 2nd. R5 Range(1). R6 Range(10). R7 two
//     Ranges of 3. R8 Next, Range(3). R9 Range(3), Next. R10 Range(3) in A and in B. R11 as R3, 2nd. R12 as R2, 2nd.
//   - Range(3) through a TryFunction: T1 alone. T2 as T1, 2nd. T3 then Commit(). T4 after Commit(). T5 as T3, 2nd. T6 as T4, 2nd.
//     T7 Commit() before and after it, 2nd.
//   - Range(3) and a Codeunit.Run of a codeunit that inserts a row: U1 Range, unguarded run. U2 Range, guarded run (if Codeunit.Run).
//     U3 guarded run, Range. U4 as U2, 2nd. U5 as U2, with the Range through a TryFunction. U8 unguarded run, Range.
//   - Range(3) and other commit kinds: U6 Range, then an Isolated = true integration event whose subscriber inserts a row. U7 the event,
//     then Range. U9 Range, then a guarded run of a codeunit that writes nothing.
//   - Commit() and Next: P1 Commit() twice, Next. P2 Commit(), Next, Commit(). P3 Next, Commit(), Next. P4 Commit(), Next, Commit(), Next,
//     Commit(). P5 Commit(), Next, 2nd. P6 as P4, 2nd. P7 Commit() five times, Next twice, 2nd.
//   - Controls: K1 Next, Commit(). K2 as K1, 2nd. K3 Commit(), Next.
//   - The draw inside a guarded run (if Codeunit.Run) of "LT SQRC Draw Run"; V with Range(3), W with Next. The run does: 1 the draw,
//     Commit(), an error. 2 the draw, an error. 3 Commit(), the draw, an error. 4 the draw, Commit(), and it succeeds. 5 the draw, a
//     row, Commit(), an error. 6 the draw, a row, an error. 'run=No:' has the error text of the run.
//   - The draw in the test, beside an operation; X with Range(3), Y with Next: 1 the draw, a report run. 2 the report run, the draw. 3 the
//     draw, a run of a report with TransactionType = Update. 4 the draw, an XMLport import. 5 the import, the draw. 6 the draw, a guarded
//     import (if Xmlport.Import). 7 the draw, an XMLport export. 8 the export, the draw.
//     'report ran' and 'xmlport ran' come from a trigger of the object.
//   "LT SQRC Cross" (64534) reads every sequence and the rows of every cell again in a later codeunit.
// Measured on 27.5, 28.5 and 29.0 under runner 61300, in a web-service session (CI of corpus pull request 2260, job "BC WebService"), identical on all
//   three, and equal to the readings of SeqRangeCommitFunction.al on 28.5 and 29.0 (TestRunnerHub):
//   - No draw is undone in any cell: not by a Commit() before, between or after the draws, not by a run, an isolated event, a report or an
//     XMLport beside it, and not when the guarded run that made the draw fails, with or without a Commit() after it.
//   - The rows are a=1 b=0 c=0 z=0 (a=2 b=0 c=0 z=0 with a second row) on every version: the end of every test rolled back. So 27.5 has Function
//     isolation here, which SeqRangeCommitFunction.al cannot give on 27.5.
// Values: S = the first number the cell drew in this run, every later number relative to it (S+3). range(3) = the first number of the
//   block; next = the number Next returned; cur = Current. 'missing' = the sequence does not exist, and then no draw and no read is made.
// Not measured: as in SeqRangeCommitFunction.al, its list "Not measured".
// Control: SqCommitKindFunction.al runs in the same call, with its asserts unchanged. All of its 169 tests pass on the three versions in the
//   same run, so it reads here what its header says for runner 61300: the web-service session does not change the readings.
// Object ids 64404-64499 and 64504-64598: the helpers first, the cells from 64416 in the order R, T, U, P, K, V, W, X, Y (C before F), then Q,
//   but for "LT SQRC R4 C" (64415).
//   History: an earlier run of that pull request measured the cells up to Y under their first ids, 64900-65000 and 65003-65028, with the same readings. The
//   objects and their order are the same.
// BC versions: 27.5, 28.5 and 29.0 by CI

table 64404 "LT SQRC Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Cell; Code[10]) { }
        field(2; Id; Integer) { }
    }

    keys
    {
        key(PK; Cell, Id) { Clustered = true; }
    }
}

// The stream of the XMLport cells, only used as a temporary record.
table 64405 "LT SQRC Document"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Data; Blob) { }
    }

    keys
    {
        key(PK; Id) { }
    }
}

// singleinstance-shared-on-purpose: the log of every cell codeunit of this file. The end of a test rolls tables back, not this log. Each
// cell codeunit writes and reads only the entry of its own cell, and its test A clears that entry; "LT SQRC Cross" reads the first numbers.
codeunit 64406 "LT SQRC Log"
{
    SingleInstance = true;

    var
        Lines: Dictionary of [Text, Text];
        RowCounts: Dictionary of [Text, Text];
        Starts: Dictionary of [Text, BigInteger];
        CurrentCell: Text;
        RunSteps: Text;
        Marks: Text;

    // For the V to Y cells: the cell that the run, report or XMLport below belongs to, and what it did. It stays when the run fails.
    procedure StartMarks(CellName: Text; Steps: Text)
    begin
        CurrentCell := CellName;
        RunSteps := Steps;
        Marks := '';
    end;

    procedure Cell(): Text
    begin
        exit(CurrentCell);
    end;

    procedure Steps(): Text
    begin
        exit(RunSteps);
    end;

    procedure Mark(Value: Text)
    begin
        Marks += Value;
    end;

    procedure Marked(): Text
    begin
        exit(Marks);
    end;

    // Test A clears what an earlier run in the same session left.
    procedure Clean(CellName: Text)
    begin
        if Lines.Remove(CellName) then;
        if RowCounts.Remove(CellName) then;
        if Starts.Remove(CellName) then;
    end;

    procedure Add(CellName: Text; Line: Text; RowCountText: Text)
    begin
        Append(Lines, CellName, ' | ', Line);
        Append(RowCounts, CellName, ' ', RowCountText);
    end;

    procedure Numbers(CellName: Text): Text
    begin
        exit(Read(Lines, CellName));
    end;

    procedure Rows(CellName: Text): Text
    begin
        exit(Read(RowCounts, CellName));
    end;

    local procedure Append(var Target: Dictionary of [Text, Text]; CellName: Text; Separator: Text; Value: Text)
    var
        Old: Text;
    begin
        if Target.Get(CellName, Old) then
            Target.Set(CellName, Old + Separator + Value)
        else
            Target.Add(CellName, Value);
    end;

    local procedure Read(Source: Dictionary of [Text, Text]; CellName: Text): Text
    var
        Value: Text;
    begin
        if Source.Get(CellName, Value) then
            exit(Value);
        exit('nolog');
    end;

    // The first draw of the cell sets S. Returns true when this call set it.
    procedure SetStart(CellName: Text; Value: BigInteger): Boolean
    begin
        exit(Starts.Add(CellName, Value));
    end;

    procedure HasStart(CellName: Text; var Value: BigInteger): Boolean
    begin
        exit(Starts.Get(CellName, Value));
    end;
}

// The steps of the cells. The sequence of cell R1C is 'LTSQRC-R1C'; the last letter is its kind (C or F).
codeunit 64407 "LT SQRC Cell"
{
    var
        Log: Codeunit "LT SQRC Log";
        CellName: Text;
        Line: Text;
        RowCountText: Text;
        TestName: Text;
        SequenceExists: Boolean;

    procedure Seed(): Integer
    begin
        exit(100);
    end;

    // The OnRun of every cell codeunit: makes the sequence and commits, when an earlier run of OnRun has not done that.
    procedure Make(NewCellName: Text)
    begin
        Use(NewCellName);
        if SequenceExists then
            exit;
        if CompanySpecificDefault() then
            NumberSequence.Insert(SequenceName(), Seed(), 1)
        else
            NumberSequence.Insert(SequenceName(), Seed(), 1, false);
        Commit();
    end;

    // Test A: Exists is read once here, so that nothing but the steps of the cell stands between the first Commit() and the last draw.
    procedure Open(NewCellName: Text; NewTestName: Text)
    begin
        Use(NewCellName);
        TestName := NewTestName;
        if TestName = 'a' then
            Log.Clean(CellName);
        Line := TestName + ':';
        if not SequenceExists then
            Line += 'missing;';
    end;

    procedure TakeNext()
    var
        Value: BigInteger;
    begin
        if not SequenceExists then
            exit;
        if CompanySpecificDefault() then
            Value := NumberSequence.Next(SequenceName())
        else
            Value := NumberSequence.Next(SequenceName(), false);
        Note('next', Value);
    end;

    procedure TakeRange("Count": Integer)
    begin
        if not SequenceExists then
            exit;
        Note('range(' + Format("Count") + ')', DrawRange("Count"));
    end;

    procedure TakeRangeInTry("Count": Integer)
    var
        Value: BigInteger;
    begin
        if not SequenceExists then
            exit;
        if TryDrawRange("Count", Value) then
            Note('tryrange(' + Format("Count") + ')', Value)
        else
            Line += 'tryrange(' + Format("Count") + ')=error ' + GetLastErrorText() + ';';
    end;

    procedure InsertRow()
    var
        Row: Record "LT SQRC Row";
    begin
        PrepareRow(Row);
        Row.Insert();
    end;

    procedure RunRowWriter()
    var
        Row: Record "LT SQRC Row";
    begin
        PrepareRow(Row);
        Codeunit.Run(Codeunit::"LT SQRC Row Writer", Row);
    end;

    procedure RunRowWriterGuarded()
    var
        Row: Record "LT SQRC Row";
    begin
        PrepareRow(Row);
        if Codeunit.Run(Codeunit::"LT SQRC Row Writer", Row) then
            Line += 'run=Yes;'
        else
            Line += 'run=No:' + GetLastErrorText() + ';';
    end;

    procedure RunEmptyGuarded()
    begin
        if Codeunit.Run(Codeunit::"LT SQRC Empty") then
            Line += 'run=Yes;'
        else
            Line += 'run=No:' + GetLastErrorText() + ';';
    end;

    procedure RaiseIsolatedEvent()
    var
        Row: Record "LT SQRC Row";
        Events: Codeunit "LT SQRC Events";
    begin
        PrepareRow(Row);
        Events.OnIsolatedWrite(Row.Cell, Row.Id);
    end;

    // V and W: a guarded run of "LT SQRC Draw Run", which does the steps in their order: range, next, row, commit, fail.
    procedure DrawInGuardedRun(Steps: Text)
    var
        Done: Boolean;
    begin
        Log.StartMarks(CellName, Steps);
        Done := Codeunit.Run(Codeunit::"LT SQRC Draw Run");
        Line += Log.Marked();
        if Done then
            Line += 'run=Yes;'
        else
            Line += 'run=No:' + CopyStr(GetLastErrorText(), 1, 120) + ';';
    end;

    // Inside that run: what it drew goes to the log at once, so that it stays when the run fails.
    procedure OpenInRun(NewCellName: Text)
    begin
        Use(NewCellName);
        Line := '';
    end;

    procedure HandOver()
    begin
        Log.Mark(Line);
        Line := '';
    end;

    procedure RunReport()
    begin
        Log.StartMarks(CellName, '');
        Report.Run(Report::"LT SQRC Quiet Report", false);
        Line += Log.Marked();
    end;

    procedure RunUpdateReport()
    begin
        Log.StartMarks(CellName, '');
        Report.Run(Report::"LT SQRC Update Report", false);
        Line += Log.Marked();
    end;

    procedure ImportXmlPort()
    var
        Document: Record "LT SQRC Document" temporary;
        InStr: InStream;
    begin
        Log.StartMarks(CellName, '');
        WriteDocument(Document);
        Document.Data.CreateInStream(InStr);
        Xmlport.Import(Xmlport::"LT SQRC Quiet XmlPort", InStr);
        Line += Log.Marked();
    end;

    procedure ImportXmlPortGuarded()
    var
        Document: Record "LT SQRC Document" temporary;
        InStr: InStream;
        Done: Boolean;
    begin
        Log.StartMarks(CellName, '');
        WriteDocument(Document);
        Document.Data.CreateInStream(InStr);
        Done := Xmlport.Import(Xmlport::"LT SQRC Quiet XmlPort", InStr);
        Line += Log.Marked();
        if Done then
            Line += 'import=Yes;'
        else
            Line += 'import=No:' + CopyStr(GetLastErrorText(), 1, 120) + ';';
    end;

    procedure ExportXmlPort()
    var
        Document: Record "LT SQRC Document" temporary;
        OutStr: OutStream;
    begin
        Log.StartMarks(CellName, '');
        Document.Data.CreateOutStream(OutStr);
        Xmlport.Export(Xmlport::"LT SQRC Quiet XmlPort", OutStr);
        Line += Log.Marked();
    end;

    local procedure WriteDocument(var Document: Record "LT SQRC Document" temporary)
    var
        OutStr: OutStream;
    begin
        Document.Data.CreateOutStream(OutStr);
        OutStr.WriteText('<?xml version="1.0" encoding="UTF-8"?><Root><Item>1</Item></Root>');
    end;

    // The end of test A: Current and the rows after the steps.
    procedure CloseDraw()
    begin
        ReadState();
        Log.Add(CellName, Line, RowCountText);
    end;

    procedure ReadThenNext(NewCellName: Text; NewTestName: Text)
    begin
        Open(NewCellName, NewTestName);
        ReadState();
        TakeNext();
        InsertRow();
        Log.Add(CellName, Line, RowCountText);
    end;

    procedure ReadThenRange(NewCellName: Text; NewTestName: Text; "Count": Integer)
    begin
        Open(NewCellName, NewTestName);
        ReadState();
        TakeRange("Count");
        InsertRow();
        Log.Add(CellName, Line, RowCountText);
    end;

    // Q27: the rows and Current before the steps of a test that draws, and the log line after them.
    procedure OpenAndRead(NewCellName: Text; NewTestName: Text)
    begin
        Open(NewCellName, NewTestName);
        ReadState();
    end;

    procedure AddToLog()
    begin
        Log.Add(CellName, Line, RowCountText);
    end;

    // Test Z: the state after test C, then the whole log of the cell in one comparison.
    procedure VerifyCell(NewCellName: Text; Expected: Text)
    var
        Got: Text;
        First: Text;
        Start: BigInteger;
    begin
        Open(NewCellName, 'z');
        ReadState();
        Log.Add(CellName, Line, RowCountText);
        Got := Log.Numbers(CellName) + ' # ' + Log.Rows(CellName);
        First := 'none';
        if Log.HasStart(CellName, Start) then
            First := Relative(Start, Seed(), 'seed');
        if Got <> Expected then
            Error('%1 (first number %2): expected %3, got %4', CellName, First, Expected, Got);
    end;

    // The cells of the expected text, read again in a later codeunit: Current relative to the first number of the cell, and the rows.
    // Without that number (this codeunit in a session of its own) S is the seed, which is the same on a new database.
    procedure VerifyCross(Expected: Text)
    var
        Part: Text;
        Got: Text;
        FromSeed: Text;
        Start: BigInteger;
    begin
        foreach Part in Expected.Split(' ') do begin
            Use(Part.Split('=').Get(1));
            Got += ' ' + CellName + '=';
            if not SequenceExists then
                Got += 'missing'
            else
                if Log.HasStart(CellName, Start) then
                    Got += Relative(CurrentNumber(), Start, 'S')
                else begin
                    FromSeed += ' ' + CellName;
                    Got += Relative(CurrentNumber(), Seed(), 'S');
                end;
            Got += '/' + Format(RowCount());
        end;
        Got := Got.TrimStart(' ');
        if Got <> Expected then
            Error('cross (no first number known, S = the seed:%1): expected %2, got %3', FromSeed, Expected, Got);
    end;

    local procedure Use(NewCellName: Text)
    begin
        CellName := NewCellName;
        if CompanySpecificDefault() then
            SequenceExists := NumberSequence.Exists(SequenceName())
        else
            SequenceExists := NumberSequence.Exists(SequenceName(), false);
    end;

    local procedure SequenceName(): Text
    begin
        exit('LTSQRC-' + CellName);
    end;

    local procedure CompanySpecificDefault(): Boolean
    begin
        exit(CellName.EndsWith('C'));
    end;

    local procedure CurrentNumber(): BigInteger
    begin
        if CompanySpecificDefault() then
            exit(NumberSequence.Current(SequenceName()));
        exit(NumberSequence.Current(SequenceName(), false));
    end;

    local procedure DrawRange("Count": Integer): BigInteger
    begin
        if CompanySpecificDefault() then
            exit(NumberSequence.Range(SequenceName(), "Count"));
        exit(NumberSequence.Range(SequenceName(), "Count", false));
    end;

    [TryFunction]
    local procedure TryDrawRange("Count": Integer; var Value: BigInteger)
    begin
        Value := DrawRange("Count");
    end;

    local procedure PrepareRow(var Row: Record "LT SQRC Row")
    begin
        Row.Cell := CopyStr(CellName, 1, MaxStrLen(Row.Cell));
        Row.Id := RowCount() + 1;
    end;

    local procedure RowCount(): Integer
    var
        Row: Record "LT SQRC Row";
    begin
        Row.SetRange(Cell, CellName);
        exit(Row.Count());
    end;

    local procedure ReadState()
    var
        Start: BigInteger;
    begin
        RowCountText := TestName + '=' + Format(RowCount());
        if not SequenceExists then
            exit;
        if Log.HasStart(CellName, Start) then
            Line += 'cur=' + Relative(CurrentNumber(), Start, 'S') + ';'
        else
            Line += 'nostart;cur=' + Relative(CurrentNumber(), Seed(), 'seed') + ';';
    end;

    local procedure Note(StepName: Text; Value: BigInteger)
    var
        Start: BigInteger;
    begin
        // The first draw of the cell gives S.
        if Log.SetStart(CellName, Value) then;
        Log.HasStart(CellName, Start);
        Line += StepName + '=' + Relative(Value, Start, 'S') + ';';
    end;

    local procedure Relative(Value: BigInteger; Base: BigInteger; BaseName: Text): Text
    begin
        if Value >= Base then
            exit(BaseName + '+' + Format(Value - Base));
        exit(BaseName + '-' + Format(Base - Value));
    end;
}

// The isolated event of U6 and U7, and its subscriber: it inserts one row and calls no Commit().
codeunit 64408 "LT SQRC Events"
{
    [IntegrationEvent(false, false, true)]
    procedure OnIsolatedWrite(CellName: Code[10]; Id: Integer)
    begin
    end;
}

codeunit 64409 "LT SQRC Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT SQRC Events", 'OnIsolatedWrite', '', false, false)]
    local procedure InsertRow(CellName: Code[10]; Id: Integer)
    var
        Row: Record "LT SQRC Row";
    begin
        Row.Cell := CellName;
        Row.Id := Id;
        Row.Insert();
    end;
}

// The codeunit that U9 runs: it writes nothing.
codeunit 64410 "LT SQRC Empty"
{
    trigger OnRun()
    begin
    end;
}

// The codeunit that U1 to U5 and U8 run: it inserts one row.
codeunit 64411 "LT SQRC Row Writer"
{
    TableNo = "LT SQRC Row";

    trigger OnRun()
    begin
        Rec.Insert();
    end;
}

// V and W: the codeunit of the guarded run. It does the steps of the cell; its own error is 'stop'.
codeunit 64414 "LT SQRC Draw Run"
{
    trigger OnRun()
    var
        Cell: Codeunit "LT SQRC Cell";
        Log: Codeunit "LT SQRC Log";
        StepName: Text;
    begin
        Cell.OpenInRun(Log.Cell());
        foreach StepName in Log.Steps().Split(',') do
            case StepName of
                'range':
                    begin
                        Cell.TakeRange(3);
                        Cell.HandOver();
                    end;
                'next':
                    begin
                        Cell.TakeNext();
                        Cell.HandOver();
                    end;
                'row':
                    Cell.InsertRow();
                'commit':
                    Commit();
                'fail':
                    Error('stop');
            end;
    end;
}

// X and Y 1, 2: a report that shows no request page, declares no TransactionType and writes nothing.
report 64413 "LT SQRC Quiet Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    trigger OnPreReport()
    var
        Log: Codeunit "LT SQRC Log";
    begin
        Log.Mark('report ran;');
    end;
}

// X and Y 3: the same report with a TransactionType of its own, so its run begins a transaction (TestTxModelReportRun.al).
report 64414 "LT SQRC Update Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;
    TransactionType = Update;

    trigger OnPreReport()
    var
        Log: Codeunit "LT SQRC Log";
    begin
        Log.Mark('report ran;');
    end;
}

// X and Y 4 to 8: an XMLport without a table.
xmlport 64415 "LT SQRC Quiet XmlPort"
{
    Direction = Both;
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            textelement(Item)
            {
            }
        }
    }

    trigger OnPreXmlPort()
    var
        Log: Codeunit "LT SQRC Log";
    begin
        Log.Mark('xmlport ran;');
    end;
}

codeunit 64416 "LT SQRC R1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('R1C');
    end;

    // Range(3).
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('R1C', 'a');
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('R1C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('R1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next gives S+4; Z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('R1C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64417 "LT SQRC R1 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('R1F');
    end;

    // Range(3).
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('R1F', 'a');
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('R1F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('R1F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next gives S+4; Z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('R1F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64418 "LT SQRC R2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('R2C');
    end;

    // Range(3), then Commit().
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('R2C', 'a');
        Cell.TakeRange(3);
        Cell.InsertRow();
        Commit();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('R2C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('R2C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next gives S+4; Z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('R2C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64419 "LT SQRC R2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('R2F');
    end;

    // Range(3), then Commit().
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('R2F', 'a');
        Cell.TakeRange(3);
        Cell.InsertRow();
        Commit();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('R2F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('R2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next gives S+4; Z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('R2F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64420 "LT SQRC R3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('R3C');
    end;

    // Commit(), then Range(3).
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('R3C', 'a');
        Commit();
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('R3C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('R3C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next gives S+4; Z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('R3C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64421 "LT SQRC R3 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('R3F');
    end;

    // Commit(), then Range(3).
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('R3F', 'a');
        Commit();
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('R3F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('R3F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next gives S+4; Z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('R3F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64415 "LT SQRC R4 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('R4C');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    // The second test of the codeunit: Range(3).
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('R4C', 'a');
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('R4C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('R4C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next gives S+4; Z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('R4C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64423 "LT SQRC R4 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('R4F');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    // The second test of the codeunit: Range(3).
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('R4F', 'a');
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('R4F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('R4F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next gives S+4; Z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('R4F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64424 "LT SQRC R5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('R5C');
    end;

    // Range(1).
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('R5C', 'a');
        Cell.TakeRange(1);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('R5C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('R5C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(1) starts at S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives S+2; Z:
    //   Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('R5C', 'a:range(1)=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64425 "LT SQRC R6 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('R6C');
    end;

    // Range(10).
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('R6C', 'a');
        Cell.TakeRange(10);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('R6C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('R6C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(10) starts at S+0, Current is S+9; B: Current is S+9, Next gives S+10; C: Current is S+10, Next gives S+11; Z:
    //   Current is S+11; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('R6C', 'a:range(10)=S+0;cur=S+9; | b:cur=S+9;next=S+10; | c:cur=S+10;next=S+11; | z:cur=S+11; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64426 "LT SQRC R7 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('R7C');
    end;

    // Two Ranges of 3.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('R7C', 'a');
        Cell.TakeRange(3);
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('R7C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('R7C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Range(3) starts at S+3, Current is S+5; B: Current is S+5, Next gives S+6; C: Current is S+6,
    //   Next gives S+7; Z: Current is S+7; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('R7C', 'a:range(3)=S+0;range(3)=S+3;cur=S+5; | b:cur=S+5;next=S+6; | c:cur=S+6;next=S+7; | z:cur=S+7; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64427 "LT SQRC R8 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('R8C');
    end;

    // Next, then Range(3).
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('R8C', 'a');
        Cell.TakeNext();
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('R8C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('R8C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Range(3) starts at S+1, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4, Next
    //   gives S+5; Z: Current is S+5; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('R8C', 'a:next=S+0;range(3)=S+1;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64428 "LT SQRC R9 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('R9C');
    end;

    // Range(3), then Next.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('R9C', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('R9C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('R9C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4, Next
    //   gives S+5; Z: Current is S+5; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('R9C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64429 "LT SQRC R10 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('R10C');
    end;

    // Range(3) here and again in test B; test C reads both.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('R10C', 'a');
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenRange('R10C', 'b', 3);
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('R10C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Range(3) starts at S+3; C: Current is S+5, Next gives S+6;
    //   Z: Current is S+6; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('R10C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;range(3)=S+3; | c:cur=S+5;next=S+6; | z:cur=S+6; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64430 "LT SQRC R10 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('R10F');
    end;

    // Range(3) here and again in test B; test C reads both.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('R10F', 'a');
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenRange('R10F', 'b', 3);
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('R10F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Range(3) starts at S+3; C: Current is S+5, Next gives S+6;
    //   Z: Current is S+6; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('R10F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;range(3)=S+3; | c:cur=S+5;next=S+6; | z:cur=S+6; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64431 "LT SQRC R11 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('R11C');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    // The second test of the codeunit: Commit(), then Range(3).
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('R11C', 'a');
        Commit();
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('R11C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('R11C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next gives S+4; Z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('R11C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64432 "LT SQRC R11 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('R11F');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    // The second test of the codeunit: Commit(), then Range(3).
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('R11F', 'a');
        Commit();
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('R11F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('R11F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next gives S+4; Z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('R11F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64433 "LT SQRC R12 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('R12C');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    // The second test of the codeunit: Range(3), then Commit().
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('R12C', 'a');
        Cell.TakeRange(3);
        Cell.InsertRow();
        Commit();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('R12C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('R12C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next gives S+4; Z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('R12C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64434 "LT SQRC R12 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('R12F');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    // The second test of the codeunit: Range(3), then Commit().
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('R12F', 'a');
        Cell.TakeRange(3);
        Cell.InsertRow();
        Commit();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('R12F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('R12F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next gives S+4; Z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('R12F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64435 "LT SQRC T1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('T1C');
    end;

    // Range(3) through a TryFunction.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('T1C', 'a');
        Cell.TakeRangeInTry(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('T1C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('T1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range in a TryFunction(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next
    //   gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('T1C', 'a:tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64436 "LT SQRC T1 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('T1F');
    end;

    // Range(3) through a TryFunction.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('T1F', 'a');
        Cell.TakeRangeInTry(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('T1F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('T1F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range in a TryFunction(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next
    //   gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('T1F', 'a:tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64437 "LT SQRC T2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('T2C');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    // The second test of the codeunit: Range(3) through a TryFunction.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('T2C', 'a');
        Cell.TakeRangeInTry(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('T2C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('T2C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range in a TryFunction(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next
    //   gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('T2C', 'a:tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64438 "LT SQRC T2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('T2F');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    // The second test of the codeunit: Range(3) through a TryFunction.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('T2F', 'a');
        Cell.TakeRangeInTry(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('T2F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('T2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range in a TryFunction(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next
    //   gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('T2F', 'a:tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64439 "LT SQRC T3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('T3C');
    end;

    // Range(3) through a TryFunction, then Commit().
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('T3C', 'a');
        Cell.TakeRangeInTry(3);
        Cell.InsertRow();
        Commit();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('T3C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('T3C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range in a TryFunction(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next
    //   gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('T3C', 'a:tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64440 "LT SQRC T3 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('T3F');
    end;

    // Range(3) through a TryFunction, then Commit().
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('T3F', 'a');
        Cell.TakeRangeInTry(3);
        Cell.InsertRow();
        Commit();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('T3F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('T3F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range in a TryFunction(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next
    //   gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('T3F', 'a:tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64441 "LT SQRC T4 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('T4C');
    end;

    // Commit(), then Range(3) through a TryFunction.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('T4C', 'a');
        Commit();
        Cell.TakeRangeInTry(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('T4C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('T4C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range in a TryFunction(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next
    //   gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('T4C', 'a:tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64442 "LT SQRC T4 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('T4F');
    end;

    // Commit(), then Range(3) through a TryFunction.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('T4F', 'a');
        Commit();
        Cell.TakeRangeInTry(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('T4F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('T4F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range in a TryFunction(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next
    //   gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('T4F', 'a:tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64443 "LT SQRC T5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('T5C');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    // The second test of the codeunit: Range(3) through a TryFunction, then Commit().
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('T5C', 'a');
        Cell.TakeRangeInTry(3);
        Cell.InsertRow();
        Commit();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('T5C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('T5C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range in a TryFunction(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next
    //   gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('T5C', 'a:tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64444 "LT SQRC T6 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('T6C');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    // The second test of the codeunit: Commit(), then Range(3) through a TryFunction.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('T6C', 'a');
        Commit();
        Cell.TakeRangeInTry(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('T6C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('T6C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range in a TryFunction(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next
    //   gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('T6C', 'a:tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64445 "LT SQRC T7 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('T7C');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    // The second test of the codeunit: Commit(), Range(3) through a TryFunction, Commit().
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('T7C', 'a');
        Commit();
        Cell.TakeRangeInTry(3);
        Cell.InsertRow();
        Commit();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('T7C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('T7C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range in a TryFunction(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next
    //   gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('T7C', 'a:tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64446 "LT SQRC U1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('U1C');
    end;

    // Range(3), then an unguarded run of a codeunit that inserts a row.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('U1C', 'a');
        Cell.TakeRange(3);
        Cell.RunRowWriter();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('U1C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('U1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next gives S+4; Z:
    //   Current is S+4; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('U1C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64447 "LT SQRC U2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('U2C');
    end;

    // Range(3), then a guarded run of a codeunit that inserts a row.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('U2C', 'a');
        Cell.TakeRange(3);
        Cell.RunRowWriterGuarded();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('U2C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('U2C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the guarded run succeeds, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is
    //   S+3, Next gives S+4; Z: Current is S+4; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('U2C', 'a:range(3)=S+0;run=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64448 "LT SQRC U3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('U3C');
    end;

    // A guarded run of a codeunit that inserts a row, then Range(3).
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('U3C', 'a');
        Cell.RunRowWriterGuarded();
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('U3C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('U3C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: the guarded run succeeds, Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is
    //   S+3, Next gives S+4; Z: Current is S+4; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('U3C', 'a:run=Yes;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64449 "LT SQRC U4 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('U4C');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    // The second test of the codeunit: Range(3), then a guarded run of a codeunit that inserts a row.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('U4C', 'a');
        Cell.TakeRange(3);
        Cell.RunRowWriterGuarded();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('U4C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('U4C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the guarded run succeeds, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is
    //   S+3, Next gives S+4; Z: Current is S+4; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('U4C', 'a:range(3)=S+0;run=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64450 "LT SQRC U5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('U5C');
    end;

    // Range(3) through a TryFunction, then a guarded run of a codeunit that inserts a row.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('U5C', 'a');
        Cell.TakeRangeInTry(3);
        Cell.RunRowWriterGuarded();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('U5C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('U5C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range in a TryFunction(3) starts at S+0, the guarded run succeeds, Current is S+2; B: Current is S+2, Next gives S+3;
    //   C: Current is S+3, Next gives S+4; Z: Current is S+4; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('U5C', 'a:tryrange(3)=S+0;run=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64451 "LT SQRC U6 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('U6C');
    end;

    // Range(3), then an isolated event whose subscriber inserts a row.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('U6C', 'a');
        Cell.TakeRange(3);
        Cell.RaiseIsolatedEvent();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('U6C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('U6C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next gives S+4; Z:
    //   Current is S+4; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('U6C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64452 "LT SQRC U7 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('U7C');
    end;

    // An isolated event whose subscriber inserts a row, then Range(3).
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('U7C', 'a');
        Cell.RaiseIsolatedEvent();
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('U7C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('U7C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next gives S+4; Z:
    //   Current is S+4; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('U7C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64453 "LT SQRC U8 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('U8C');
    end;

    // An unguarded run of a codeunit that inserts a row, then Range(3).
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('U8C', 'a');
        Cell.RunRowWriter();
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('U8C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('U8C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next gives S+4; Z:
    //   Current is S+4; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('U8C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64454 "LT SQRC U9 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('U9C');
    end;

    // Range(3), then a guarded run of a codeunit that writes nothing.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('U9C', 'a');
        Cell.TakeRange(3);
        Cell.RunEmptyGuarded();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('U9C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('U9C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the guarded run succeeds, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is
    //   S+3, Next gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('U9C', 'a:range(3)=S+0;run=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64455 "LT SQRC P1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('P1C');
    end;

    // Commit() twice, then Next.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('P1C', 'a');
        Commit();
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('P1C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('P1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives S+2; Z: Current is
    //   S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('P1C', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64456 "LT SQRC P1 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('P1F');
    end;

    // Commit() twice, then Next.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('P1F', 'a');
        Commit();
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('P1F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('P1F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives S+2; Z: Current is
    //   S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('P1F', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64457 "LT SQRC P2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('P2C');
    end;

    // Commit(), Next, Commit().
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('P2C', 'a');
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Commit();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('P2C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('P2C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives S+2; Z: Current is
    //   S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('P2C', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64458 "LT SQRC P2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('P2F');
    end;

    // Commit(), Next, Commit().
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('P2F', 'a');
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Commit();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('P2F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('P2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives S+2; Z: Current is
    //   S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('P2F', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64459 "LT SQRC P3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('P3C');
    end;

    // Next, Commit(), Next.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('P3C', 'a');
        Cell.TakeNext();
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('P3C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('P3C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Next gives S+1, Current is S+1; B: Current is S+1, Next gives S+2; C: Current is S+2, Next gives S+3;
    //   Z: Current is S+3; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('P3C', 'a:next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64460 "LT SQRC P4 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('P4C');
    end;

    // Commit(), Next, Commit(), Next, Commit().
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('P4C', 'a');
        Commit();
        Cell.TakeNext();
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Commit();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('P4C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('P4C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Next gives S+1, Current is S+1; B: Current is S+1, Next gives S+2; C: Current is S+2, Next gives S+3;
    //   Z: Current is S+3; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('P4C', 'a:next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64461 "LT SQRC P4 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('P4F');
    end;

    // Commit(), Next, Commit(), Next, Commit().
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('P4F', 'a');
        Commit();
        Cell.TakeNext();
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Commit();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('P4F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('P4F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Next gives S+1, Current is S+1; B: Current is S+1, Next gives S+2; C: Current is S+2, Next gives S+3;
    //   Z: Current is S+3; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('P4F', 'a:next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64462 "LT SQRC P5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('P5C');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    // The second test of the codeunit: Commit(), then Next.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('P5C', 'a');
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('P5C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('P5C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives S+2; Z: Current is
    //   S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('P5C', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64463 "LT SQRC P5 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('P5F');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    // The second test of the codeunit: Commit(), then Next.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('P5F', 'a');
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('P5F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('P5F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives S+2; Z: Current is
    //   S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('P5F', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64464 "LT SQRC P6 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('P6C');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    // The second test of the codeunit: Commit(), Next, Commit(), Next, Commit().
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('P6C', 'a');
        Commit();
        Cell.TakeNext();
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Commit();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('P6C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('P6C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Next gives S+1, Current is S+1; B: Current is S+1, Next gives S+2; C: Current is S+2, Next gives S+3;
    //   Z: Current is S+3; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('P6C', 'a:next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64465 "LT SQRC P6 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('P6F');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    // The second test of the codeunit: Commit(), Next, Commit(), Next, Commit().
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('P6F', 'a');
        Commit();
        Cell.TakeNext();
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Commit();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('P6F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('P6F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Next gives S+1, Current is S+1; B: Current is S+1, Next gives S+2; C: Current is S+2, Next gives S+3;
    //   Z: Current is S+3; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('P6F', 'a:next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64466 "LT SQRC P7 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('P7C');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    // The second test of the codeunit: Commit() five times, then Next twice.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('P7C', 'a');
        Commit();
        Commit();
        Commit();
        Commit();
        Commit();
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('P7C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('P7C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Next gives S+1, Current is S+1; B: Current is S+1, Next gives S+2; C: Current is S+2, Next gives S+3;
    //   Z: Current is S+3; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('P7C', 'a:next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64467 "LT SQRC P7 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('P7F');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    // The second test of the codeunit: Commit() five times, then Next twice.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('P7F', 'a');
        Commit();
        Commit();
        Commit();
        Commit();
        Commit();
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('P7F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('P7F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Next gives S+1, Current is S+1; B: Current is S+1, Next gives S+2; C: Current is S+2, Next gives S+3;
    //   Z: Current is S+3; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('P7F', 'a:next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64468 "LT SQRC K1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('K1C');
    end;

    // Next, then Commit().
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('K1C', 'a');
        Cell.TakeNext();
        Cell.InsertRow();
        Commit();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('K1C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('K1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives S+2; Z: Current is
    //   S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('K1C', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64469 "LT SQRC K1 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('K1F');
    end;

    // Next, then Commit().
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('K1F', 'a');
        Cell.TakeNext();
        Cell.InsertRow();
        Commit();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('K1F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('K1F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives S+2; Z: Current is
    //   S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('K1F', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64470 "LT SQRC K2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('K2C');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    // The second test of the codeunit: Next, then Commit().
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('K2C', 'a');
        Cell.TakeNext();
        Cell.InsertRow();
        Commit();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('K2C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('K2C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives S+2; Z: Current is
    //   S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('K2C', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64471 "LT SQRC K2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('K2F');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    // The second test of the codeunit: Next, then Commit().
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('K2F', 'a');
        Cell.TakeNext();
        Cell.InsertRow();
        Commit();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('K2F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('K2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives S+2; Z: Current is
    //   S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('K2F', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64472 "LT SQRC K3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('K3C');
    end;

    // Commit(), then Next.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('K3C', 'a');
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('K3C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('K3C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives S+2; Z: Current is
    //   S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('K3C', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64473 "LT SQRC K3 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('K3F');
    end;

    // Commit(), then Next.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('K3F', 'a');
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('K3F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('K3F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives S+2; Z: Current is
    //   S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('K3F', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64474 "LT SQRC V1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('V1C');
    end;

    // In the guarded run: Range(3), Commit(), then an error.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('V1C', 'a');
        Cell.DrawInGuardedRun('range,commit,fail');
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('V1C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('V1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the guarded run fails with its own error, Current is S+2; B: Current is S+2, Next gives S+3;
    //   C: Current is S+3, Next gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('V1C', 'a:range(3)=S+0;run=No:stop;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64475 "LT SQRC V1 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('V1F');
    end;

    // In the guarded run: Range(3), Commit(), then an error.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('V1F', 'a');
        Cell.DrawInGuardedRun('range,commit,fail');
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('V1F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('V1F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the guarded run fails with its own error, Current is S+2; B: Current is S+2, Next gives S+3;
    //   C: Current is S+3, Next gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('V1F', 'a:range(3)=S+0;run=No:stop;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64476 "LT SQRC V2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('V2C');
    end;

    // In the guarded run: Range(3), then an error.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('V2C', 'a');
        Cell.DrawInGuardedRun('range,fail');
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('V2C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('V2C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the guarded run fails with its own error, Current is S+2; B: Current is S+2, Next gives S+3;
    //   C: Current is S+3, Next gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('V2C', 'a:range(3)=S+0;run=No:stop;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64477 "LT SQRC V2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('V2F');
    end;

    // In the guarded run: Range(3), then an error.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('V2F', 'a');
        Cell.DrawInGuardedRun('range,fail');
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('V2F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('V2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the guarded run fails with its own error, Current is S+2; B: Current is S+2, Next gives S+3;
    //   C: Current is S+3, Next gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('V2F', 'a:range(3)=S+0;run=No:stop;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64478 "LT SQRC V3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('V3C');
    end;

    // In the guarded run: Commit(), Range(3), then an error.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('V3C', 'a');
        Cell.DrawInGuardedRun('commit,range,fail');
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('V3C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('V3C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the guarded run fails with its own error, Current is S+2; B: Current is S+2, Next gives S+3;
    //   C: Current is S+3, Next gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('V3C', 'a:range(3)=S+0;run=No:stop;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64479 "LT SQRC V3 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('V3F');
    end;

    // In the guarded run: Commit(), Range(3), then an error.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('V3F', 'a');
        Cell.DrawInGuardedRun('commit,range,fail');
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('V3F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('V3F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the guarded run fails with its own error, Current is S+2; B: Current is S+2, Next gives S+3;
    //   C: Current is S+3, Next gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('V3F', 'a:range(3)=S+0;run=No:stop;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64480 "LT SQRC V4 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('V4C');
    end;

    // In the guarded run: Range(3), then Commit(). The run succeeds.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('V4C', 'a');
        Cell.DrawInGuardedRun('range,commit');
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('V4C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('V4C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the guarded run succeeds, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is
    //   S+3, Next gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('V4C', 'a:range(3)=S+0;run=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64481 "LT SQRC V4 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('V4F');
    end;

    // In the guarded run: Range(3), then Commit(). The run succeeds.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('V4F', 'a');
        Cell.DrawInGuardedRun('range,commit');
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('V4F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('V4F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the guarded run succeeds, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is
    //   S+3, Next gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('V4F', 'a:range(3)=S+0;run=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64482 "LT SQRC V5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('V5C');
    end;

    // In the guarded run: Range(3), a row, Commit(), then an error.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('V5C', 'a');
        Cell.DrawInGuardedRun('range,row,commit,fail');
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('V5C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('V5C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the guarded run fails with its own error, Current is S+2; B: Current is S+2, Next gives S+3;
    //   C: Current is S+3, Next gives S+4; Z: Current is S+4; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('V5C', 'a:range(3)=S+0;run=No:stop;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64483 "LT SQRC V5 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('V5F');
    end;

    // In the guarded run: Range(3), a row, Commit(), then an error.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('V5F', 'a');
        Cell.DrawInGuardedRun('range,row,commit,fail');
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('V5F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('V5F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the guarded run fails with its own error, Current is S+2; B: Current is S+2, Next gives S+3;
    //   C: Current is S+3, Next gives S+4; Z: Current is S+4; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('V5F', 'a:range(3)=S+0;run=No:stop;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64484 "LT SQRC V6 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('V6C');
    end;

    // In the guarded run: Range(3), a row, then an error.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('V6C', 'a');
        Cell.DrawInGuardedRun('range,row,fail');
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('V6C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('V6C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the guarded run fails with its own error, Current is S+2; B: Current is S+2, Next gives S+3;
    //   C: Current is S+3, Next gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('V6C', 'a:range(3)=S+0;run=No:stop;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64485 "LT SQRC V6 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('V6F');
    end;

    // In the guarded run: Range(3), a row, then an error.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('V6F', 'a');
        Cell.DrawInGuardedRun('range,row,fail');
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('V6F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('V6F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the guarded run fails with its own error, Current is S+2; B: Current is S+2, Next gives S+3;
    //   C: Current is S+3, Next gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('V6F', 'a:range(3)=S+0;run=No:stop;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64486 "LT SQRC W1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('W1C');
    end;

    // In the guarded run: Next, Commit(), then an error.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('W1C', 'a');
        Cell.DrawInGuardedRun('next,commit,fail');
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('W1C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('W1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, the guarded run fails with its own error, Current is S+0; B: Current is S+0, Next gives S+1; C:
    //   Current is S+1, Next gives S+2; Z: Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('W1C', 'a:next=S+0;run=No:stop;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64487 "LT SQRC W1 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('W1F');
    end;

    // In the guarded run: Next, Commit(), then an error.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('W1F', 'a');
        Cell.DrawInGuardedRun('next,commit,fail');
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('W1F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('W1F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, the guarded run fails with its own error, Current is S+0; B: Current is S+0, Next gives S+1; C:
    //   Current is S+1, Next gives S+2; Z: Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('W1F', 'a:next=S+0;run=No:stop;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64488 "LT SQRC W2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('W2C');
    end;

    // In the guarded run: Next, then an error.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('W2C', 'a');
        Cell.DrawInGuardedRun('next,fail');
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('W2C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('W2C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, the guarded run fails with its own error, Current is S+0; B: Current is S+0, Next gives S+1; C:
    //   Current is S+1, Next gives S+2; Z: Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('W2C', 'a:next=S+0;run=No:stop;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64489 "LT SQRC W2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('W2F');
    end;

    // In the guarded run: Next, then an error.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('W2F', 'a');
        Cell.DrawInGuardedRun('next,fail');
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('W2F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('W2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, the guarded run fails with its own error, Current is S+0; B: Current is S+0, Next gives S+1; C:
    //   Current is S+1, Next gives S+2; Z: Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('W2F', 'a:next=S+0;run=No:stop;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64490 "LT SQRC W3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('W3C');
    end;

    // In the guarded run: Commit(), Next, then an error.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('W3C', 'a');
        Cell.DrawInGuardedRun('commit,next,fail');
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('W3C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('W3C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, the guarded run fails with its own error, Current is S+0; B: Current is S+0, Next gives S+1; C:
    //   Current is S+1, Next gives S+2; Z: Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('W3C', 'a:next=S+0;run=No:stop;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64491 "LT SQRC W3 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('W3F');
    end;

    // In the guarded run: Commit(), Next, then an error.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('W3F', 'a');
        Cell.DrawInGuardedRun('commit,next,fail');
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('W3F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('W3F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, the guarded run fails with its own error, Current is S+0; B: Current is S+0, Next gives S+1; C:
    //   Current is S+1, Next gives S+2; Z: Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('W3F', 'a:next=S+0;run=No:stop;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64492 "LT SQRC W4 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('W4C');
    end;

    // In the guarded run: Next, then Commit(). The run succeeds.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('W4C', 'a');
        Cell.DrawInGuardedRun('next,commit');
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('W4C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('W4C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, the guarded run succeeds, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next
    //   gives S+2; Z: Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('W4C', 'a:next=S+0;run=Yes;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64493 "LT SQRC W4 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('W4F');
    end;

    // In the guarded run: Next, then Commit(). The run succeeds.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('W4F', 'a');
        Cell.DrawInGuardedRun('next,commit');
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('W4F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('W4F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, the guarded run succeeds, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next
    //   gives S+2; Z: Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('W4F', 'a:next=S+0;run=Yes;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64494 "LT SQRC W5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('W5C');
    end;

    // In the guarded run: Next, a row, Commit(), then an error.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('W5C', 'a');
        Cell.DrawInGuardedRun('next,row,commit,fail');
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('W5C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('W5C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, the guarded run fails with its own error, Current is S+0; B: Current is S+0, Next gives S+1; C:
    //   Current is S+1, Next gives S+2; Z: Current is S+2; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('W5C', 'a:next=S+0;run=No:stop;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64495 "LT SQRC W5 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('W5F');
    end;

    // In the guarded run: Next, a row, Commit(), then an error.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('W5F', 'a');
        Cell.DrawInGuardedRun('next,row,commit,fail');
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('W5F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('W5F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, the guarded run fails with its own error, Current is S+0; B: Current is S+0, Next gives S+1; C:
    //   Current is S+1, Next gives S+2; Z: Current is S+2; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('W5F', 'a:next=S+0;run=No:stop;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64496 "LT SQRC W6 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('W6C');
    end;

    // In the guarded run: Next, a row, then an error.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('W6C', 'a');
        Cell.DrawInGuardedRun('next,row,fail');
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('W6C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('W6C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, the guarded run fails with its own error, Current is S+0; B: Current is S+0, Next gives S+1; C:
    //   Current is S+1, Next gives S+2; Z: Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('W6C', 'a:next=S+0;run=No:stop;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64497 "LT SQRC W6 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('W6F');
    end;

    // In the guarded run: Next, a row, then an error.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('W6F', 'a');
        Cell.DrawInGuardedRun('next,row,fail');
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('W6F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('W6F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, the guarded run fails with its own error, Current is S+0; B: Current is S+0, Next gives S+1; C:
    //   Current is S+1, Next gives S+2; Z: Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('W6F', 'a:next=S+0;run=No:stop;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64498 "LT SQRC X1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('X1C');
    end;

    // Range(3), then a report run.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('X1C', 'a');
        Cell.TakeRange(3);
        Cell.RunReport();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('X1C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('X1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the report runs, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next
    //   gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('X1C', 'a:range(3)=S+0;report ran;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64499 "LT SQRC X1 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('X1F');
    end;

    // Range(3), then a report run.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('X1F', 'a');
        Cell.TakeRange(3);
        Cell.RunReport();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('X1F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('X1F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the report runs, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next
    //   gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('X1F', 'a:range(3)=S+0;report ran;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64504 "LT SQRC X2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('X2C');
    end;

    // A report run, then Range(3).
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('X2C', 'a');
        Cell.RunReport();
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('X2C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('X2C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: the report runs, Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next
    //   gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('X2C', 'a:report ran;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64505 "LT SQRC X2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('X2F');
    end;

    // A report run, then Range(3).
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('X2F', 'a');
        Cell.RunReport();
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('X2F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('X2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: the report runs, Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next
    //   gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('X2F', 'a:report ran;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64506 "LT SQRC X3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('X3C');
    end;

    // Range(3), then a run of a report with TransactionType = Update.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('X3C', 'a');
        Cell.TakeRange(3);
        Cell.RunUpdateReport();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('X3C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('X3C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the report runs, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next
    //   gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('X3C', 'a:range(3)=S+0;report ran;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64507 "LT SQRC X3 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('X3F');
    end;

    // Range(3), then a run of a report with TransactionType = Update.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('X3F', 'a');
        Cell.TakeRange(3);
        Cell.RunUpdateReport();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('X3F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('X3F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the report runs, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next
    //   gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('X3F', 'a:range(3)=S+0;report ran;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64508 "LT SQRC X4 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('X4C');
    end;

    // Range(3), then an XMLport import.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('X4C', 'a');
        Cell.TakeRange(3);
        Cell.ImportXmlPort();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('X4C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('X4C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the xmlport runs, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next
    //   gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('X4C', 'a:range(3)=S+0;xmlport ran;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64509 "LT SQRC X4 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('X4F');
    end;

    // Range(3), then an XMLport import.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('X4F', 'a');
        Cell.TakeRange(3);
        Cell.ImportXmlPort();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('X4F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('X4F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the xmlport runs, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next
    //   gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('X4F', 'a:range(3)=S+0;xmlport ran;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64510 "LT SQRC X5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('X5C');
    end;

    // An XMLport import, then Range(3).
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('X5C', 'a');
        Cell.ImportXmlPort();
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('X5C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('X5C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: the xmlport runs, Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next
    //   gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('X5C', 'a:xmlport ran;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64511 "LT SQRC X5 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('X5F');
    end;

    // An XMLport import, then Range(3).
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('X5F', 'a');
        Cell.ImportXmlPort();
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('X5F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('X5F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: the xmlport runs, Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next
    //   gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('X5F', 'a:xmlport ran;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64512 "LT SQRC X6 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('X6C');
    end;

    // Range(3), then a guarded XMLport import.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('X6C', 'a');
        Cell.TakeRange(3);
        Cell.ImportXmlPortGuarded();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('X6C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('X6C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the xmlport runs, the guarded import succeeds, Current is S+2; B: Current is S+2, Next gives
    //   S+3; C: Current is S+3, Next gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('X6C', 'a:range(3)=S+0;xmlport ran;import=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64513 "LT SQRC X6 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('X6F');
    end;

    // Range(3), then a guarded XMLport import.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('X6F', 'a');
        Cell.TakeRange(3);
        Cell.ImportXmlPortGuarded();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('X6F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('X6F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the xmlport runs, the guarded import succeeds, Current is S+2; B: Current is S+2, Next gives
    //   S+3; C: Current is S+3, Next gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('X6F', 'a:range(3)=S+0;xmlport ran;import=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64514 "LT SQRC X7 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('X7C');
    end;

    // Range(3), then an XMLport export.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('X7C', 'a');
        Cell.TakeRange(3);
        Cell.ExportXmlPort();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('X7C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('X7C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the xmlport runs, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next
    //   gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('X7C', 'a:range(3)=S+0;xmlport ran;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64515 "LT SQRC X7 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('X7F');
    end;

    // Range(3), then an XMLport export.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('X7F', 'a');
        Cell.TakeRange(3);
        Cell.ExportXmlPort();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('X7F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('X7F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the xmlport runs, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next
    //   gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('X7F', 'a:range(3)=S+0;xmlport ran;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64516 "LT SQRC X8 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('X8C');
    end;

    // An XMLport export, then Range(3).
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('X8C', 'a');
        Cell.ExportXmlPort();
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('X8C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('X8C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: the xmlport runs, Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next
    //   gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('X8C', 'a:xmlport ran;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64517 "LT SQRC X8 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('X8F');
    end;

    // An XMLport export, then Range(3).
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('X8F', 'a');
        Cell.ExportXmlPort();
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('X8F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('X8F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: the xmlport runs, Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next
    //   gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('X8F', 'a:xmlport ran;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64518 "LT SQRC Y1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Y1C');
    end;

    // Next, then a report run.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Y1C', 'a');
        Cell.TakeNext();
        Cell.RunReport();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Y1C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Y1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, the report runs, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives
    //   S+2; Z: Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Y1C', 'a:next=S+0;report ran;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64519 "LT SQRC Y1 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Y1F');
    end;

    // Next, then a report run.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Y1F', 'a');
        Cell.TakeNext();
        Cell.RunReport();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Y1F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Y1F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, the report runs, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives
    //   S+2; Z: Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Y1F', 'a:next=S+0;report ran;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64520 "LT SQRC Y2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Y2C');
    end;

    // A report run, then Next.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Y2C', 'a');
        Cell.RunReport();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Y2C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Y2C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: the report runs, Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives
    //   S+2; Z: Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Y2C', 'a:report ran;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64521 "LT SQRC Y2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Y2F');
    end;

    // A report run, then Next.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Y2F', 'a');
        Cell.RunReport();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Y2F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Y2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: the report runs, Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives
    //   S+2; Z: Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Y2F', 'a:report ran;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64522 "LT SQRC Y3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Y3C');
    end;

    // Next, then a run of a report with TransactionType = Update.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Y3C', 'a');
        Cell.TakeNext();
        Cell.RunUpdateReport();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Y3C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Y3C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, the report runs, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives
    //   S+2; Z: Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Y3C', 'a:next=S+0;report ran;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64523 "LT SQRC Y3 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Y3F');
    end;

    // Next, then a run of a report with TransactionType = Update.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Y3F', 'a');
        Cell.TakeNext();
        Cell.RunUpdateReport();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Y3F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Y3F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, the report runs, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives
    //   S+2; Z: Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Y3F', 'a:next=S+0;report ran;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64524 "LT SQRC Y4 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Y4C');
    end;

    // Next, then an XMLport import.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Y4C', 'a');
        Cell.TakeNext();
        Cell.ImportXmlPort();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Y4C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Y4C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, the xmlport runs, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives
    //   S+2; Z: Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Y4C', 'a:next=S+0;xmlport ran;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64525 "LT SQRC Y4 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Y4F');
    end;

    // Next, then an XMLport import.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Y4F', 'a');
        Cell.TakeNext();
        Cell.ImportXmlPort();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Y4F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Y4F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, the xmlport runs, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives
    //   S+2; Z: Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Y4F', 'a:next=S+0;xmlport ran;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64526 "LT SQRC Y5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Y5C');
    end;

    // An XMLport import, then Next.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Y5C', 'a');
        Cell.ImportXmlPort();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Y5C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Y5C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: the xmlport runs, Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives
    //   S+2; Z: Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Y5C', 'a:xmlport ran;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64527 "LT SQRC Y5 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Y5F');
    end;

    // An XMLport import, then Next.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Y5F', 'a');
        Cell.ImportXmlPort();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Y5F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Y5F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: the xmlport runs, Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives
    //   S+2; Z: Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Y5F', 'a:xmlport ran;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64528 "LT SQRC Y6 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Y6C');
    end;

    // Next, then a guarded XMLport import.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Y6C', 'a');
        Cell.TakeNext();
        Cell.ImportXmlPortGuarded();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Y6C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Y6C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, the xmlport runs, the guarded import succeeds, Current is S+0; B: Current is S+0, Next gives S+1; C:
    //   Current is S+1, Next gives S+2; Z: Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Y6C', 'a:next=S+0;xmlport ran;import=Yes;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64529 "LT SQRC Y6 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Y6F');
    end;

    // Next, then a guarded XMLport import.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Y6F', 'a');
        Cell.TakeNext();
        Cell.ImportXmlPortGuarded();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Y6F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Y6F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, the xmlport runs, the guarded import succeeds, Current is S+0; B: Current is S+0, Next gives S+1; C:
    //   Current is S+1, Next gives S+2; Z: Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Y6F', 'a:next=S+0;xmlport ran;import=Yes;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64530 "LT SQRC Y7 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Y7C');
    end;

    // Next, then an XMLport export.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Y7C', 'a');
        Cell.TakeNext();
        Cell.ExportXmlPort();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Y7C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Y7C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, the xmlport runs, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives
    //   S+2; Z: Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Y7C', 'a:next=S+0;xmlport ran;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64531 "LT SQRC Y7 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Y7F');
    end;

    // Next, then an XMLport export.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Y7F', 'a');
        Cell.TakeNext();
        Cell.ExportXmlPort();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Y7F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Y7F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, the xmlport runs, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives
    //   S+2; Z: Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Y7F', 'a:next=S+0;xmlport ran;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64532 "LT SQRC Y8 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Y8C');
    end;

    // An XMLport export, then Next.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Y8C', 'a');
        Cell.ExportXmlPort();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Y8C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Y8C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: the xmlport runs, Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives
    //   S+2; Z: Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Y8C', 'a:xmlport ran;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64533 "LT SQRC Y8 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Y8F');
    end;

    // An XMLport export, then Next.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Y8F', 'a');
        Cell.ExportXmlPort();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Y8F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Y8F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: the xmlport runs, Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives
    //   S+2; Z: Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Y8F', 'a:xmlport ran;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

// Runs after every cell up to Y (a higher id): Current of every sequence, and the rows of its cell. At most 12 cells in a test, so that each
// failure message stays short.
codeunit 64534 "LT SQRC Cross"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    [Test]
    procedure Z_Cross_R_C()
    begin
        Cell.VerifyCross('R1C=S+4/0 R2C=S+4/0 R3C=S+4/0 R4C=S+4/0 R5C=S+2/0 R6C=S+11/0 R7C=S+7/0 R8C=S+5/0 R9C=S+5/0 R10C=S+6/0 R11C=S+4/0 R12C=S+4/0');
    end;

    [Test]
    procedure Z_Cross_R_F()
    begin
        Cell.VerifyCross('R1F=S+4/0 R2F=S+4/0 R3F=S+4/0 R4F=S+4/0 R10F=S+6/0 R11F=S+4/0 R12F=S+4/0');
    end;

    [Test]
    procedure Z_Cross_T()
    begin
        Cell.VerifyCross('T1C=S+4/0 T1F=S+4/0 T2C=S+4/0 T2F=S+4/0 T3C=S+4/0 T3F=S+4/0 T4C=S+4/0 T4F=S+4/0 T5C=S+4/0 T6C=S+4/0 T7C=S+4/0');
    end;

    [Test]
    procedure Z_Cross_U()
    begin
        Cell.VerifyCross('U1C=S+4/0 U2C=S+4/0 U3C=S+4/0 U4C=S+4/0 U5C=S+4/0 U6C=S+4/0 U7C=S+4/0 U8C=S+4/0 U9C=S+4/0');
    end;

    [Test]
    procedure Z_Cross_P_C()
    begin
        Cell.VerifyCross('P1C=S+2/0 P2C=S+2/0 P3C=S+3/0 P4C=S+3/0 P5C=S+2/0 P6C=S+3/0 P7C=S+3/0');
    end;

    [Test]
    procedure Z_Cross_P_F()
    begin
        Cell.VerifyCross('P1F=S+2/0 P2F=S+2/0 P4F=S+3/0 P5F=S+2/0 P6F=S+3/0 P7F=S+3/0');
    end;

    [Test]
    procedure Z_Cross_K()
    begin
        Cell.VerifyCross('K1C=S+2/0 K1F=S+2/0 K2C=S+2/0 K2F=S+2/0 K3C=S+2/0 K3F=S+2/0');
    end;

    [Test]
    procedure Z_Cross_V()
    begin
        Cell.VerifyCross('V1C=S+4/0 V1F=S+4/0 V2C=S+4/0 V2F=S+4/0 V3C=S+4/0 V3F=S+4/0 V4C=S+4/0 V4F=S+4/0 V5C=S+4/0 V5F=S+4/0 V6C=S+4/0 V6F=S+4/0');
    end;

    [Test]
    procedure Z_Cross_W()
    begin
        Cell.VerifyCross('W1C=S+2/0 W1F=S+2/0 W2C=S+2/0 W2F=S+2/0 W3C=S+2/0 W3F=S+2/0 W4C=S+2/0 W4F=S+2/0 W5C=S+2/0 W5F=S+2/0 W6C=S+2/0 W6F=S+2/0');
    end;

    [Test]
    procedure Z_Cross_X_C()
    begin
        Cell.VerifyCross('X1C=S+4/0 X2C=S+4/0 X3C=S+4/0 X4C=S+4/0 X5C=S+4/0 X6C=S+4/0 X7C=S+4/0 X8C=S+4/0');
    end;

    [Test]
    procedure Z_Cross_X_F()
    begin
        Cell.VerifyCross('X1F=S+4/0 X2F=S+4/0 X3F=S+4/0 X4F=S+4/0 X5F=S+4/0 X6F=S+4/0 X7F=S+4/0 X8F=S+4/0');
    end;

    [Test]
    procedure Z_Cross_Y_C()
    begin
        Cell.VerifyCross('Y1C=S+2/0 Y2C=S+2/0 Y3C=S+2/0 Y4C=S+2/0 Y5C=S+2/0 Y6C=S+2/0 Y7C=S+2/0 Y8C=S+2/0');
    end;

    [Test]
    procedure Z_Cross_Y_F()
    begin
        Cell.VerifyCross('Y1F=S+2/0 Y2F=S+2/0 Y3F=S+2/0 Y4F=S+2/0 Y5F=S+2/0 Y6F=S+2/0 Y7F=S+2/0 Y8F=S+2/0');
    end;
}

// ------------------------------------------------------------------------------------------------------------------------------------
// The Q cells (AL Runner PR 10827): the cells Q1 to Q22 of SeqRangeCommitFunction.al, with the same steps, under runner 61300. They have the
//   same helpers, the same readings and the same witness rows as the cells above, and both kinds of sequence (C and F).
//   - One Commit() more: Q1 Range(3), Commit(), Range(3). Q2 Commit(), Range(3), Commit(). Q3 Commit() six times, Range(3). Q4 Commit() six
//     times, Next.
//   - The draw in the third test, after two empty tests: Q5 Range(3). Q6 Commit(), Next. Q7 Range(3), Commit().
//   - In the second test, after an empty test: Q8 Range(3), an isolated event whose subscriber inserts a row. Q9 Next, a run of the report
//     with TransactionType = Update. Q14 a guarded run that inserts a row, Next.
//   - Before a Next: Q10 a run of the report with TransactionType = Update. Q11 a guarded XMLport import. Q12 an isolated event whose
//     subscriber inserts a row and calls Commit(). Y3 and Y6 have the report and the import after the Next.
//   - Q13: test A takes a Next, and test B does a guarded run that inserts a row and then takes a Next. C and Z read.
//   - Q15: OnRun does a guarded run that inserts a row, and test A takes a Next. 'onrun:' has the result of that run. Its row is in the
//     table under another cell name, so the rows of the cell do not count it.
//   - Commit() and a guarded run that inserts a row, in one test: Q16 Commit(), Range(3), the run. Q17 Commit(), the run, Range(3). Q18
//     Commit(), Next, the run. Q19 Commit(), the run, Next. Q22 Range(3), the run, Commit().
//   - The guarded run between two draws: Q20 Next, the run, Next. Q21 Range(3), the run, Range(3).
// Measured on 27.5, 28.5 and 29.0 (CI of corpus pull request 2260, job "BC WebService"): Q1 to Q22 and "LT SQRC Cross Q", identical on all three. No draw is
//   undone, and every test end rolls the rows back. No prediction changed.
// In Q15 the OnRun first makes the sequence when it is missing. The discovery of the test tool does that, so the OnRun of the test run only
//   finds the sequence and then does the guarded run.
// Rows: a=1 b=0 c=0 z=0 where test A writes one row. A has a second row in the cells with a run or an event that inserts one. In Q13 the rows
//   of B are counted at its end.
// Not measured: as in the Q block of SeqRangeCommitFunction.al.
// Object ids 64535-64581. "LT SQRC Cross Q" (64581) runs last.
// ------------------------------------------------------------------------------------------------------------------------------------

// The isolated event of Q12, and its subscriber: it inserts one row and calls Commit().
codeunit 64535 "LT SQRC Q Events"
{
    [IntegrationEvent(false, false, true)]
    procedure OnIsolatedCommit(CellName: Code[10]; Id: Integer)
    begin
    end;
}

codeunit 64536 "LT SQRC Q Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT SQRC Q Events", 'OnIsolatedCommit', '', false, false)]
    local procedure InsertRowAndCommit(CellName: Code[10]; Id: Integer)
    var
        Row: Record "LT SQRC Row";
    begin
        Row.Cell := CellName;
        Row.Id := Id;
        Row.Insert();
        Commit();
    end;
}

codeunit 64537 "LT SQRC Q1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q1C');
    end;

    // Range(3), Commit(), Range(3).
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q1C', 'a');
        Cell.TakeRange(3);
        Commit();
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q1C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Range(3) starts at S+3, Current is S+5; B: Current is S+5, Next gives S+6; C: Current is S+6,
    //   Next gives S+7; Z: Current is S+7; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q1C', 'a:range(3)=S+0;range(3)=S+3;cur=S+5; | b:cur=S+5;next=S+6; | c:cur=S+6;next=S+7; | z:cur=S+7; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64538 "LT SQRC Q2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q2C');
    end;

    // Commit(), Range(3), Commit().
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q2C', 'a');
        Commit();
        Cell.TakeRange(3);
        Cell.InsertRow();
        Commit();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q2C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q2C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next gives S+4; Z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q2C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64539 "LT SQRC Q3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q3C');
    end;

    // Commit() six times, then Range(3).
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q3C', 'a');
        Commit();
        Commit();
        Commit();
        Commit();
        Commit();
        Commit();
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q3C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q3C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next gives S+4; Z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q3C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64540 "LT SQRC Q4 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q4C');
    end;

    // Commit() six times, then Next.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q4C', 'a');
        Commit();
        Commit();
        Commit();
        Commit();
        Commit();
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q4C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q4C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives S+2; Z: Current is
    //   S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q4C', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64541 "LT SQRC Q5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q5C');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    [Test]
    procedure Second_DoesNothing()
    begin
    end;

    // The third test of the codeunit: Range(3).
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q5C', 'a');
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q5C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q5C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next gives S+4; Z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q5C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64542 "LT SQRC Q6 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q6C');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    [Test]
    procedure Second_DoesNothing()
    begin
    end;

    // The third test of the codeunit: Commit(), then Next.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q6C', 'a');
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q6C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q6C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives S+2; Z: Current is
    //   S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q6C', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64543 "LT SQRC Q7 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q7C');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    [Test]
    procedure Second_DoesNothing()
    begin
    end;

    // The third test of the codeunit: Range(3), then Commit().
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q7C', 'a');
        Cell.TakeRange(3);
        Cell.InsertRow();
        Commit();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q7C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q7C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next gives S+4; Z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q7C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64544 "LT SQRC Q8 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q8C');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    // The second test of the codeunit: Range(3), then an isolated event whose subscriber inserts a row.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q8C', 'a');
        Cell.TakeRange(3);
        Cell.RaiseIsolatedEvent();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q8C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q8C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next gives S+4; Z:
    //   Current is S+4; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q8C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64545 "LT SQRC Q9 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q9C');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    // The second test of the codeunit: Next, then a run of a report with TransactionType = Update.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q9C', 'a');
        Cell.TakeNext();
        Cell.RunUpdateReport();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q9C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q9C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, the report runs, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives
    //   S+2; Z: Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q9C', 'a:next=S+0;report ran;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64546 "LT SQRC Q10 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q10C');
    end;

    // A run of a report with TransactionType = Update, then Next.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q10C', 'a');
        Cell.RunUpdateReport();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q10C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q10C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: the report runs, Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives
    //   S+2; Z: Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q10C', 'a:report ran;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64547 "LT SQRC Q11 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q11C');
    end;

    // A guarded XMLport import, then Next.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q11C', 'a');
        Cell.ImportXmlPortGuarded();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q11C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q11C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: the xmlport runs, the guarded import succeeds, Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C:
    //   Current is S+1, Next gives S+2; Z: Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q11C', 'a:xmlport ran;import=Yes;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64548 "LT SQRC Q12 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q12C');
    end;

    // An isolated event whose subscriber inserts a row and runs Commit(), then Next.
    [Test]
    procedure A_Draw()
    var
        Events: Codeunit "LT SQRC Q Events";
    begin
        Cell.Open('Q12C', 'a');
        Events.OnIsolatedCommit('Q12C', 1);
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q12C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q12C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives S+2; Z: Current is
    //   S+2; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q12C', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64549 "LT SQRC Q13 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q13C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q13C', 'a');
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    // The second test of the codeunit, after a first test that took a Next: a guarded run that inserts a row, then Next.
    [Test]
    procedure B_Draw()
    begin
        Cell.Open('Q13C', 'b');
        Cell.RunRowWriterGuarded();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q13C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Current is S+0; B: the guarded run succeeds, Next gives S+1, Current is S+1; C: Current is S+1, Next
    //   gives S+2; Z: Current is S+2; rows a=1 b=2 c=0 z=0.
    begin
        Cell.VerifyCell('Q13C', 'a:next=S+0;cur=S+0; | b:run=Yes;next=S+1;cur=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=2 c=0 z=0');
    end;
}

codeunit 64550 "LT SQRC Q14 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q14C');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    // The second test of the codeunit, after an empty test: a guarded run that inserts a row, then Next.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q14C', 'a');
        Cell.RunRowWriterGuarded();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q14C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q14C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: the guarded run succeeds, Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next
    //   gives S+2; Z: Current is S+2; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q14C', 'a:run=Yes;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64551 "LT SQRC Q15 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";
        Log: Codeunit "LT SQRC Log";

    // The guarded run inserts a row that the rows of the cell do not count: its cell is 'Q15C-O'.
    trigger OnRun()
    var
        Row: Record "LT SQRC Row";
    begin
        Cell.Make('Q15C');
        Row.SetRange(Cell, 'Q15C-O');
        Row.Id := Row.Count() + 1;
        Row.Cell := 'Q15C-O';
        Log.StartMarks('Q15C', '');
        if Codeunit.Run(Codeunit::"LT SQRC Row Writer", Row) then
            Log.Mark('run=Yes;')
        else
            Log.Mark('run=No:' + CopyStr(GetLastErrorText(), 1, 120) + ';');
    end;

    // Next. The guarded run is in OnRun.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q15C', 'a');
        Log.Add('Q15C', 'onrun:' + Log.Marked(), 'onrun');
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q15C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q15C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads the OnRun: the guarded run succeeds; A: Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is
    //   S+1, Next gives S+2; Z: Current is S+2; rows onrun a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q15C', 'onrun:run=Yes; | a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # onrun a=1 b=0 c=0 z=0');
    end;
}

codeunit 64552 "LT SQRC Q16 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q16C');
    end;

    // Commit(), Range(3), then a guarded run that inserts a row.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q16C', 'a');
        Commit();
        Cell.TakeRange(3);
        Cell.RunRowWriterGuarded();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q16C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q16C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the guarded run succeeds, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is
    //   S+3, Next gives S+4; Z: Current is S+4; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q16C', 'a:range(3)=S+0;run=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64553 "LT SQRC Q17 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q17C');
    end;

    // Commit(), a guarded run that inserts a row, then Range(3).
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q17C', 'a');
        Commit();
        Cell.RunRowWriterGuarded();
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q17C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q17C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: the guarded run succeeds, Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is
    //   S+3, Next gives S+4; Z: Current is S+4; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q17C', 'a:run=Yes;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64554 "LT SQRC Q18 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q18C');
    end;

    // Commit(), Next, then a guarded run that inserts a row.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q18C', 'a');
        Commit();
        Cell.TakeNext();
        Cell.RunRowWriterGuarded();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q18C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q18C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, the guarded run succeeds, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next
    //   gives S+2; Z: Current is S+2; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q18C', 'a:next=S+0;run=Yes;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64555 "LT SQRC Q19 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q19C');
    end;

    // Commit(), a guarded run that inserts a row, then Next.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q19C', 'a');
        Commit();
        Cell.RunRowWriterGuarded();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q19C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q19C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: the guarded run succeeds, Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next
    //   gives S+2; Z: Current is S+2; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q19C', 'a:run=Yes;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64556 "LT SQRC Q20 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q20C');
    end;

    // Next, a guarded run that inserts a row, Next.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q20C', 'a');
        Cell.TakeNext();
        Cell.RunRowWriterGuarded();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q20C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q20C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, the guarded run succeeds, Next gives S+1, Current is S+1; B: Current is S+1, Next gives S+2; C:
    //   Current is S+2, Next gives S+3; Z: Current is S+3; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q20C', 'a:next=S+0;run=Yes;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64557 "LT SQRC Q21 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q21C');
    end;

    // Range(3), a guarded run that inserts a row, Range(3).
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q21C', 'a');
        Cell.TakeRange(3);
        Cell.RunRowWriterGuarded();
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q21C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q21C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the guarded run succeeds, Range(3) starts at S+3, Current is S+5; B: Current is S+5, Next
    //   gives S+6; C: Current is S+6, Next gives S+7; Z: Current is S+7; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q21C', 'a:range(3)=S+0;run=Yes;range(3)=S+3;cur=S+5; | b:cur=S+5;next=S+6; | c:cur=S+6;next=S+7; | z:cur=S+7; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64558 "LT SQRC Q22 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q22C');
    end;

    // Range(3), a guarded run that inserts a row, then Commit().
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q22C', 'a');
        Cell.TakeRange(3);
        Cell.RunRowWriterGuarded();
        Cell.InsertRow();
        Commit();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q22C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q22C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the guarded run succeeds, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is
    //   S+3, Next gives S+4; Z: Current is S+4; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q22C', 'a:range(3)=S+0;run=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64559 "LT SQRC Q1 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q1F');
    end;

    // Range(3), Commit(), Range(3).
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q1F', 'a');
        Cell.TakeRange(3);
        Commit();
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q1F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q1F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Range(3) starts at S+3, Current is S+5; B: Current is S+5, Next gives S+6; C: Current is S+6,
    //   Next gives S+7; Z: Current is S+7; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q1F', 'a:range(3)=S+0;range(3)=S+3;cur=S+5; | b:cur=S+5;next=S+6; | c:cur=S+6;next=S+7; | z:cur=S+7; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64560 "LT SQRC Q2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q2F');
    end;

    // Commit(), Range(3), Commit().
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q2F', 'a');
        Commit();
        Cell.TakeRange(3);
        Cell.InsertRow();
        Commit();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q2F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next gives S+4; Z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q2F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64561 "LT SQRC Q3 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q3F');
    end;

    // Commit() six times, then Range(3).
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q3F', 'a');
        Commit();
        Commit();
        Commit();
        Commit();
        Commit();
        Commit();
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q3F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q3F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next gives S+4; Z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q3F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64562 "LT SQRC Q4 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q4F');
    end;

    // Commit() six times, then Next.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q4F', 'a');
        Commit();
        Commit();
        Commit();
        Commit();
        Commit();
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q4F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q4F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives S+2; Z: Current is
    //   S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q4F', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64563 "LT SQRC Q5 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q5F');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    [Test]
    procedure Second_DoesNothing()
    begin
    end;

    // The third test of the codeunit: Range(3).
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q5F', 'a');
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q5F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q5F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next gives S+4; Z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q5F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64564 "LT SQRC Q6 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q6F');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    [Test]
    procedure Second_DoesNothing()
    begin
    end;

    // The third test of the codeunit: Commit(), then Next.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q6F', 'a');
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q6F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q6F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives S+2; Z: Current is
    //   S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q6F', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64565 "LT SQRC Q7 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q7F');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    [Test]
    procedure Second_DoesNothing()
    begin
    end;

    // The third test of the codeunit: Range(3), then Commit().
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q7F', 'a');
        Cell.TakeRange(3);
        Cell.InsertRow();
        Commit();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q7F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q7F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next gives S+4; Z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q7F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64566 "LT SQRC Q8 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q8F');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    // The second test of the codeunit: Range(3), then an isolated event whose subscriber inserts a row.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q8F', 'a');
        Cell.TakeRange(3);
        Cell.RaiseIsolatedEvent();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q8F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q8F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next gives S+4; Z:
    //   Current is S+4; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q8F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64567 "LT SQRC Q9 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q9F');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    // The second test of the codeunit: Next, then a run of a report with TransactionType = Update.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q9F', 'a');
        Cell.TakeNext();
        Cell.RunUpdateReport();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q9F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q9F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, the report runs, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives
    //   S+2; Z: Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q9F', 'a:next=S+0;report ran;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64568 "LT SQRC Q10 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q10F');
    end;

    // A run of a report with TransactionType = Update, then Next.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q10F', 'a');
        Cell.RunUpdateReport();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q10F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q10F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: the report runs, Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives
    //   S+2; Z: Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q10F', 'a:report ran;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64569 "LT SQRC Q11 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q11F');
    end;

    // A guarded XMLport import, then Next.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q11F', 'a');
        Cell.ImportXmlPortGuarded();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q11F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q11F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: the xmlport runs, the guarded import succeeds, Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C:
    //   Current is S+1, Next gives S+2; Z: Current is S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q11F', 'a:xmlport ran;import=Yes;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64570 "LT SQRC Q12 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q12F');
    end;

    // An isolated event whose subscriber inserts a row and runs Commit(), then Next.
    [Test]
    procedure A_Draw()
    var
        Events: Codeunit "LT SQRC Q Events";
    begin
        Cell.Open('Q12F', 'a');
        Events.OnIsolatedCommit('Q12F', 1);
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q12F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q12F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives S+2; Z: Current is
    //   S+2; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q12F', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64571 "LT SQRC Q13 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q13F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q13F', 'a');
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    // The second test of the codeunit, after a first test that took a Next: a guarded run that inserts a row, then Next.
    [Test]
    procedure B_Draw()
    begin
        Cell.Open('Q13F', 'b');
        Cell.RunRowWriterGuarded();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q13F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Current is S+0; B: the guarded run succeeds, Next gives S+1, Current is S+1; C: Current is S+1, Next
    //   gives S+2; Z: Current is S+2; rows a=1 b=2 c=0 z=0.
    begin
        Cell.VerifyCell('Q13F', 'a:next=S+0;cur=S+0; | b:run=Yes;next=S+1;cur=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=2 c=0 z=0');
    end;
}

codeunit 64572 "LT SQRC Q14 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q14F');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    // The second test of the codeunit, after an empty test: a guarded run that inserts a row, then Next.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q14F', 'a');
        Cell.RunRowWriterGuarded();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q14F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q14F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: the guarded run succeeds, Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next
    //   gives S+2; Z: Current is S+2; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q14F', 'a:run=Yes;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64573 "LT SQRC Q15 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";
        Log: Codeunit "LT SQRC Log";

    // The guarded run inserts a row that the rows of the cell do not count: its cell is 'Q15F-O'.
    trigger OnRun()
    var
        Row: Record "LT SQRC Row";
    begin
        Cell.Make('Q15F');
        Row.SetRange(Cell, 'Q15F-O');
        Row.Id := Row.Count() + 1;
        Row.Cell := 'Q15F-O';
        Log.StartMarks('Q15F', '');
        if Codeunit.Run(Codeunit::"LT SQRC Row Writer", Row) then
            Log.Mark('run=Yes;')
        else
            Log.Mark('run=No:' + CopyStr(GetLastErrorText(), 1, 120) + ';');
    end;

    // Next. The guarded run is in OnRun.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q15F', 'a');
        Log.Add('Q15F', 'onrun:' + Log.Marked(), 'onrun');
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q15F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q15F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads the OnRun: the guarded run succeeds; A: Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is
    //   S+1, Next gives S+2; Z: Current is S+2; rows onrun a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q15F', 'onrun:run=Yes; | a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # onrun a=1 b=0 c=0 z=0');
    end;
}

codeunit 64574 "LT SQRC Q16 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q16F');
    end;

    // Commit(), Range(3), then a guarded run that inserts a row.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q16F', 'a');
        Commit();
        Cell.TakeRange(3);
        Cell.RunRowWriterGuarded();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q16F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q16F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the guarded run succeeds, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is
    //   S+3, Next gives S+4; Z: Current is S+4; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q16F', 'a:range(3)=S+0;run=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64575 "LT SQRC Q17 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q17F');
    end;

    // Commit(), a guarded run that inserts a row, then Range(3).
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q17F', 'a');
        Commit();
        Cell.RunRowWriterGuarded();
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q17F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q17F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: the guarded run succeeds, Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is
    //   S+3, Next gives S+4; Z: Current is S+4; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q17F', 'a:run=Yes;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64576 "LT SQRC Q18 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q18F');
    end;

    // Commit(), Next, then a guarded run that inserts a row.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q18F', 'a');
        Commit();
        Cell.TakeNext();
        Cell.RunRowWriterGuarded();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q18F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q18F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, the guarded run succeeds, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next
    //   gives S+2; Z: Current is S+2; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q18F', 'a:next=S+0;run=Yes;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64577 "LT SQRC Q19 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q19F');
    end;

    // Commit(), a guarded run that inserts a row, then Next.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q19F', 'a');
        Commit();
        Cell.RunRowWriterGuarded();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q19F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q19F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: the guarded run succeeds, Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next
    //   gives S+2; Z: Current is S+2; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q19F', 'a:run=Yes;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64578 "LT SQRC Q20 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q20F');
    end;

    // Next, a guarded run that inserts a row, Next.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q20F', 'a');
        Cell.TakeNext();
        Cell.RunRowWriterGuarded();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q20F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q20F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, the guarded run succeeds, Next gives S+1, Current is S+1; B: Current is S+1, Next gives S+2; C:
    //   Current is S+2, Next gives S+3; Z: Current is S+3; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q20F', 'a:next=S+0;run=Yes;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64579 "LT SQRC Q21 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q21F');
    end;

    // Range(3), a guarded run that inserts a row, Range(3).
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q21F', 'a');
        Cell.TakeRange(3);
        Cell.RunRowWriterGuarded();
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q21F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q21F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the guarded run succeeds, Range(3) starts at S+3, Current is S+5; B: Current is S+5, Next
    //   gives S+6; C: Current is S+6, Next gives S+7; Z: Current is S+7; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q21F', 'a:range(3)=S+0;run=Yes;range(3)=S+3;cur=S+5; | b:cur=S+5;next=S+6; | c:cur=S+6;next=S+7; | z:cur=S+7; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64580 "LT SQRC Q22 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q22F');
    end;

    // Range(3), a guarded run that inserts a row, then Commit().
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q22F', 'a');
        Cell.TakeRange(3);
        Cell.RunRowWriterGuarded();
        Cell.InsertRow();
        Commit();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q22F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q22F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the guarded run succeeds, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is
    //   S+3, Next gives S+4; Z: Current is S+4; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q22F', 'a:range(3)=S+0;run=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

// Runs after every Q cell: Current of their sequences relative to the first number of the cell, and the rows of each cell.
codeunit 64581 "LT SQRC Cross Q"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    [Test]
    procedure Z_Cross_Q1ToQ11_C()
    begin
        Cell.VerifyCross('Q1C=S+7/0 Q2C=S+4/0 Q3C=S+4/0 Q4C=S+2/0 Q5C=S+4/0 Q6C=S+2/0 Q7C=S+4/0 Q8C=S+4/0 Q9C=S+2/0 Q10C=S+2/0 Q11C=S+2/0');
    end;

    [Test]
    procedure Z_Cross_Q12ToQ22_C()
    begin
        Cell.VerifyCross('Q12C=S+2/0 Q13C=S+2/0 Q14C=S+2/0 Q15C=S+2/0 Q16C=S+4/0 Q17C=S+4/0 Q18C=S+2/0 Q19C=S+2/0 Q20C=S+3/0 Q21C=S+7/0 Q22C=S+4/0');
    end;

    [Test]
    procedure Z_Cross_Q1ToQ11_F()
    begin
        Cell.VerifyCross('Q1F=S+7/0 Q2F=S+4/0 Q3F=S+4/0 Q4F=S+2/0 Q5F=S+4/0 Q6F=S+2/0 Q7F=S+4/0 Q8F=S+4/0 Q9F=S+2/0 Q10F=S+2/0 Q11F=S+2/0');
    end;

    [Test]
    procedure Z_Cross_Q12ToQ22_F()
    begin
        Cell.VerifyCross('Q12F=S+2/0 Q13F=S+2/0 Q14F=S+2/0 Q15F=S+2/0 Q16F=S+4/0 Q17F=S+4/0 Q18F=S+2/0 Q19F=S+2/0 Q20F=S+3/0 Q21F=S+7/0 Q22F=S+4/0');
    end;
}

// ------------------------------------------------------------------------------------------------------------------------------------
// The cells Q23 to Q30 (AL Runner PR 10827) of SeqRangeCommitFunction.al (Q23 and Q24 are only here now), under runner 61300, same steps. They have the same helpers,
//   the same readings and the same witness rows as the cells above, and both kinds of sequence (C and F).
//   - Many commits beside one draw, in the first test: Q23 Commit() twenty times, Range(3). Q24 Commit() twenty times, Next. Q25 Range(3),
//     Commit() twenty times.
//   - Many tests that draw: Q26 ten tests, each with a Range(3). Q27 ten tests, each with Commit(), Next. They are 't1' to 't10' in the log,
//     and B, C and Z come after them. Each of the ten first reads the rows and Current, so that an undone draw shows at the test where it
//     happens. In Q27 that reading is before the Commit(), so nothing stands between the Commit() and the Next.
//   - Many draws in one test: Q28 Range(3) and Next in turn, 25 times each, so 50 draws and 100 numbers.
//   - Q29, in the second test, after an empty test: Range(3), an unguarded run of a codeunit that inserts a row.
//   - Q30 Range(3), then two runs of the report with TransactionType = Update.
// Measured on 27.5, 28.5 and 29.0 (CI of corpus pull request 2260, job "BC WebService"): Q23 to Q30 and "LT SQRC Cross Q 2", identical on all three. No
//   draw is undone, and every test end rolls the rows back. No prediction changed.
// Rows: as above, with a second row of A in Q29. In Q26 and Q27 the rows are counted at the start of each test, so every count is 0 when
//   every test end rolls back. When nothing is rolled back between the tests they count up from t1=0 to z=12.
// Values: 'nostart;cur=seed+0' in 't1' of Q26 and Q27 is Current before the first draw, relative to the seed. It is the one reading that
//   needs a new database: a second run on the same database reads a later number there.
// Not measured: as in the block of Q25 to Q30 in SeqRangeCommitFunction.al.
// Object ids 64582-64598. "LT SQRC Cross Q 2" (64598) runs last.
// ------------------------------------------------------------------------------------------------------------------------------------

codeunit 64582 "LT SQRC Q23 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q23C');
    end;

    // Commit() twenty times, then Range(3).
    [Test]
    procedure A_Draw()
    var
        Index: Integer;
    begin
        Cell.Open('Q23C', 'a');
        for Index := 1 to 20 do
            Commit();
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q23C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q23C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next gives S+4; Z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q23C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64583 "LT SQRC Q24 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q24C');
    end;

    // Commit() twenty times, then Next.
    [Test]
    procedure A_Draw()
    var
        Index: Integer;
    begin
        Cell.Open('Q24C', 'a');
        for Index := 1 to 20 do
            Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q24C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q24C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives S+2; Z: Current is
    //   S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q24C', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64584 "LT SQRC Q25 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q25C');
    end;

    // Range(3), then Commit() twenty times.
    [Test]
    procedure A_Draw()
    var
        Index: Integer;
    begin
        Cell.Open('Q25C', 'a');
        Cell.TakeRange(3);
        Cell.InsertRow();
        for Index := 1 to 20 do
            Commit();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q25C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q25C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next gives S+4; Z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q25C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64585 "LT SQRC Q26 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q26C');
    end;

    // Ten tests, each with a Range(3). Each reads the rows and Current before its draw.
    [Test]
    procedure T1_Draw()
    begin
        Cell.ReadThenRange('Q26C', 't1', 3);
    end;

    [Test]
    procedure T2_Draw()
    begin
        Cell.ReadThenRange('Q26C', 't2', 3);
    end;

    [Test]
    procedure T3_Draw()
    begin
        Cell.ReadThenRange('Q26C', 't3', 3);
    end;

    [Test]
    procedure T4_Draw()
    begin
        Cell.ReadThenRange('Q26C', 't4', 3);
    end;

    [Test]
    procedure T5_Draw()
    begin
        Cell.ReadThenRange('Q26C', 't5', 3);
    end;

    [Test]
    procedure T6_Draw()
    begin
        Cell.ReadThenRange('Q26C', 't6', 3);
    end;

    [Test]
    procedure T7_Draw()
    begin
        Cell.ReadThenRange('Q26C', 't7', 3);
    end;

    [Test]
    procedure T8_Draw()
    begin
        Cell.ReadThenRange('Q26C', 't8', 3);
    end;

    [Test]
    procedure T9_Draw()
    begin
        Cell.ReadThenRange('Q26C', 't9', 3);
    end;

    [Test]
    procedure T10_Draw()
    begin
        Cell.ReadThenRange('Q26C', 't10', 3);
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q26C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q26C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads T1: it starts no transaction of its own, Current is seed+0, Range(3) starts at S+0; T2: Current is S+2, Range(3) starts
    //   at S+3; T3: Current is S+5, Range(3) starts at S+6; T4: Current is S+8, Range(3) starts at S+9; T5: Current is S+11, Range(3) starts at
    //   S+12; T6: Current is S+14, Range(3) starts at S+15; T7: Current is S+17, Range(3) starts at S+18; T8: Current is S+20, Range(3) starts at
    //   S+21; T9: Current is S+23, Range(3) starts at S+24; T10: Current is S+26, Range(3) starts at S+27; B: Current is S+29, Next gives S+30; C:
    //   Current is S+30, Next gives S+31; Z: Current is S+31; rows t1=0 t2=0 t3=0 t4=0 t5=0 t6=0 t7=0 t8=0 t9=0 t10=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q26C', 't1:nostart;cur=seed+0;range(3)=S+0; | t2:cur=S+2;range(3)=S+3; | t3:cur=S+5;range(3)=S+6; | t4:cur=S+8;range(3)=S+9; | t5:cur=S+11;range(3)=S+12; | t6:cur=S+14;range(3)=S+15; | t7:cur=S+17;range(3)=S+18; | t8:cur=S+20;range(3)=S+21; | t9:cur=S+23;range(3)=S+24; | t10:cur=S+26;range(3)=S+27; | b:cur=S+29;next=S+30; | c:cur=S+30;next=S+31; | z:cur=S+31; # t1=0 t2=0 t3=0 t4=0 t5=0 t6=0 t7=0 t8=0 t9=0 t10=0 b=0 c=0 z=0');
    end;
}

codeunit 64586 "LT SQRC Q27 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q27C');
    end;

    // Ten tests, each with Commit(), then Next. Each reads the rows and Current before its Commit().
    [Test]
    procedure T1_Draw()
    begin
        Cell.OpenAndRead('Q27C', 't1');
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.AddToLog();
    end;

    [Test]
    procedure T2_Draw()
    begin
        Cell.OpenAndRead('Q27C', 't2');
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.AddToLog();
    end;

    [Test]
    procedure T3_Draw()
    begin
        Cell.OpenAndRead('Q27C', 't3');
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.AddToLog();
    end;

    [Test]
    procedure T4_Draw()
    begin
        Cell.OpenAndRead('Q27C', 't4');
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.AddToLog();
    end;

    [Test]
    procedure T5_Draw()
    begin
        Cell.OpenAndRead('Q27C', 't5');
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.AddToLog();
    end;

    [Test]
    procedure T6_Draw()
    begin
        Cell.OpenAndRead('Q27C', 't6');
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.AddToLog();
    end;

    [Test]
    procedure T7_Draw()
    begin
        Cell.OpenAndRead('Q27C', 't7');
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.AddToLog();
    end;

    [Test]
    procedure T8_Draw()
    begin
        Cell.OpenAndRead('Q27C', 't8');
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.AddToLog();
    end;

    [Test]
    procedure T9_Draw()
    begin
        Cell.OpenAndRead('Q27C', 't9');
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.AddToLog();
    end;

    [Test]
    procedure T10_Draw()
    begin
        Cell.OpenAndRead('Q27C', 't10');
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.AddToLog();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q27C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q27C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads T1: it starts no transaction of its own, Current is seed+0, Next gives S+0; T2: Current is S+0, Next gives S+1; T3:
    //   Current is S+1, Next gives S+2; T4: Current is S+2, Next gives S+3; T5: Current is S+3, Next gives S+4; T6: Current is S+4, Next gives S+5;
    //   T7: Current is S+5, Next gives S+6; T8: Current is S+6, Next gives S+7; T9: Current is S+7, Next gives S+8; T10: Current is S+8, Next gives
    //   S+9; B: Current is S+9, Next gives S+10; C: Current is S+10, Next gives S+11; Z: Current is S+11; rows t1=0 t2=0 t3=0 t4=0 t5=0 t6=0 t7=0
    //   t8=0 t9=0 t10=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q27C', 't1:nostart;cur=seed+0;next=S+0; | t2:cur=S+0;next=S+1; | t3:cur=S+1;next=S+2; | t4:cur=S+2;next=S+3; | t5:cur=S+3;next=S+4; | t6:cur=S+4;next=S+5; | t7:cur=S+5;next=S+6; | t8:cur=S+6;next=S+7; | t9:cur=S+7;next=S+8; | t10:cur=S+8;next=S+9; | b:cur=S+9;next=S+10; | c:cur=S+10;next=S+11; | z:cur=S+11; # t1=0 t2=0 t3=0 t4=0 t5=0 t6=0 t7=0 t8=0 t9=0 t10=0 b=0 c=0 z=0');
    end;
}

codeunit 64587 "LT SQRC Q28 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q28C');
    end;

    // Range(3) and Next in turn, 25 times each.
    [Test]
    procedure A_Draw()
    var
        Index: Integer;
    begin
        Cell.Open('Q28C', 'a');
        for Index := 1 to 25 do begin
            Cell.TakeRange(3);
            Cell.TakeNext();
        end;
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q28C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q28C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Range(3) starts at S+4, Next gives S+7, Range(3) starts at S+8, Next gives
    //   S+11, Range(3) starts at S+12, Next gives S+15, Range(3) starts at S+16, Next gives S+19, Range(3) starts at S+20, Next gives S+23, Range(3)
    //   starts at S+24, Next gives S+27, Range(3) starts at S+28, Next gives S+31, Range(3) starts at S+32, Next gives S+35, Range(3) starts at
    //   S+36, Next gives S+39, Range(3) starts at S+40, Next gives S+43, Range(3) starts at S+44, Next gives S+47, Range(3) starts at S+48, Next
    //   gives S+51, Range(3) starts at S+52, Next gives S+55, Range(3) starts at S+56, Next gives S+59, Range(3) starts at S+60, Next gives S+63,
    //   Range(3) starts at S+64, Next gives S+67, Range(3) starts at S+68, Next gives S+71, Range(3) starts at S+72, Next gives S+75, Range(3)
    //   starts at S+76, Next gives S+79, Range(3) starts at S+80, Next gives S+83, Range(3) starts at S+84, Next gives S+87, Range(3) starts at
    //   S+88, Next gives S+91, Range(3) starts at S+92, Next gives S+95, Range(3) starts at S+96, Next gives S+99, Current is S+99; B: Current is
    //   S+99, Next gives S+100; C: Current is S+100, Next gives S+101; Z: Current is S+101; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q28C', 'a:range(3)=S+0;next=S+3;range(3)=S+4;next=S+7;range(3)=S+8;next=S+11;range(3)=S+12;next=S+15;range(3)=S+16;next=S+19;range(3)=S+20;next=S+23;range(3)=S+24;next=S+27;range(3)=S+28;next=S+31;range(3)=S+32;next=S+35;range(3)=S+36;next=S+39;range(3)=S+40;next=S+43;range(3)=S+44;next=S+47;range(3)=S+48;next=S+51;range(3)=S+52;next=S+55;range(3)=S+56;next=S+59;range(3)=S+60;next=S+63;range(3)=S+64;next=S+67;range(3)=S+68;next=S+71;range(3)=S+72;next=S+75;range(3)=S+76;next=S+79;range(3)=S+80;next=S+83;range(3)=S+84;next=S+87;range(3)=S+88;next=S+91;range(3)=S+92;next=S+95;range(3)=S+96;next=S+99;cur=S+99; | b:cur=S+99;next=S+100; | c:cur=S+100;next=S+101; | z:cur=S+101; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64588 "LT SQRC Q29 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q29C');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    // The second test of the codeunit: Range(3), then an unguarded run that inserts a row.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q29C', 'a');
        Cell.TakeRange(3);
        Cell.RunRowWriter();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q29C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q29C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next gives S+4; Z:
    //   Current is S+4; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q29C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64589 "LT SQRC Q30 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q30C');
    end;

    // Range(3), then two runs of a report with TransactionType = Update.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q30C', 'a');
        Cell.TakeRange(3);
        Cell.RunUpdateReport();
        Cell.RunUpdateReport();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q30C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q30C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the report runs, the report runs, Current is S+2; B: Current is S+2, Next gives S+3; C:
    //   Current is S+3, Next gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q30C', 'a:range(3)=S+0;report ran;report ran;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64590 "LT SQRC Q23 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q23F');
    end;

    // Commit() twenty times, then Range(3).
    [Test]
    procedure A_Draw()
    var
        Index: Integer;
    begin
        Cell.Open('Q23F', 'a');
        for Index := 1 to 20 do
            Commit();
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q23F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q23F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next gives S+4; Z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q23F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64591 "LT SQRC Q24 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q24F');
    end;

    // Commit() twenty times, then Next.
    [Test]
    procedure A_Draw()
    var
        Index: Integer;
    begin
        Cell.Open('Q24F', 'a');
        for Index := 1 to 20 do
            Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q24F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q24F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Current is S+0; B: Current is S+0, Next gives S+1; C: Current is S+1, Next gives S+2; Z: Current is
    //   S+2; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q24F', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64592 "LT SQRC Q25 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q25F');
    end;

    // Range(3), then Commit() twenty times.
    [Test]
    procedure A_Draw()
    var
        Index: Integer;
    begin
        Cell.Open('Q25F', 'a');
        Cell.TakeRange(3);
        Cell.InsertRow();
        for Index := 1 to 20 do
            Commit();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q25F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q25F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next gives S+4; Z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q25F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64593 "LT SQRC Q26 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q26F');
    end;

    // Ten tests, each with a Range(3). Each reads the rows and Current before its draw.
    [Test]
    procedure T1_Draw()
    begin
        Cell.ReadThenRange('Q26F', 't1', 3);
    end;

    [Test]
    procedure T2_Draw()
    begin
        Cell.ReadThenRange('Q26F', 't2', 3);
    end;

    [Test]
    procedure T3_Draw()
    begin
        Cell.ReadThenRange('Q26F', 't3', 3);
    end;

    [Test]
    procedure T4_Draw()
    begin
        Cell.ReadThenRange('Q26F', 't4', 3);
    end;

    [Test]
    procedure T5_Draw()
    begin
        Cell.ReadThenRange('Q26F', 't5', 3);
    end;

    [Test]
    procedure T6_Draw()
    begin
        Cell.ReadThenRange('Q26F', 't6', 3);
    end;

    [Test]
    procedure T7_Draw()
    begin
        Cell.ReadThenRange('Q26F', 't7', 3);
    end;

    [Test]
    procedure T8_Draw()
    begin
        Cell.ReadThenRange('Q26F', 't8', 3);
    end;

    [Test]
    procedure T9_Draw()
    begin
        Cell.ReadThenRange('Q26F', 't9', 3);
    end;

    [Test]
    procedure T10_Draw()
    begin
        Cell.ReadThenRange('Q26F', 't10', 3);
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q26F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q26F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads T1: it starts no transaction of its own, Current is seed+0, Range(3) starts at S+0; T2: Current is S+2, Range(3) starts
    //   at S+3; T3: Current is S+5, Range(3) starts at S+6; T4: Current is S+8, Range(3) starts at S+9; T5: Current is S+11, Range(3) starts at
    //   S+12; T6: Current is S+14, Range(3) starts at S+15; T7: Current is S+17, Range(3) starts at S+18; T8: Current is S+20, Range(3) starts at
    //   S+21; T9: Current is S+23, Range(3) starts at S+24; T10: Current is S+26, Range(3) starts at S+27; B: Current is S+29, Next gives S+30; C:
    //   Current is S+30, Next gives S+31; Z: Current is S+31; rows t1=0 t2=0 t3=0 t4=0 t5=0 t6=0 t7=0 t8=0 t9=0 t10=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q26F', 't1:nostart;cur=seed+0;range(3)=S+0; | t2:cur=S+2;range(3)=S+3; | t3:cur=S+5;range(3)=S+6; | t4:cur=S+8;range(3)=S+9; | t5:cur=S+11;range(3)=S+12; | t6:cur=S+14;range(3)=S+15; | t7:cur=S+17;range(3)=S+18; | t8:cur=S+20;range(3)=S+21; | t9:cur=S+23;range(3)=S+24; | t10:cur=S+26;range(3)=S+27; | b:cur=S+29;next=S+30; | c:cur=S+30;next=S+31; | z:cur=S+31; # t1=0 t2=0 t3=0 t4=0 t5=0 t6=0 t7=0 t8=0 t9=0 t10=0 b=0 c=0 z=0');
    end;
}

codeunit 64594 "LT SQRC Q27 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q27F');
    end;

    // Ten tests, each with Commit(), then Next. Each reads the rows and Current before its Commit().
    [Test]
    procedure T1_Draw()
    begin
        Cell.OpenAndRead('Q27F', 't1');
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.AddToLog();
    end;

    [Test]
    procedure T2_Draw()
    begin
        Cell.OpenAndRead('Q27F', 't2');
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.AddToLog();
    end;

    [Test]
    procedure T3_Draw()
    begin
        Cell.OpenAndRead('Q27F', 't3');
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.AddToLog();
    end;

    [Test]
    procedure T4_Draw()
    begin
        Cell.OpenAndRead('Q27F', 't4');
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.AddToLog();
    end;

    [Test]
    procedure T5_Draw()
    begin
        Cell.OpenAndRead('Q27F', 't5');
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.AddToLog();
    end;

    [Test]
    procedure T6_Draw()
    begin
        Cell.OpenAndRead('Q27F', 't6');
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.AddToLog();
    end;

    [Test]
    procedure T7_Draw()
    begin
        Cell.OpenAndRead('Q27F', 't7');
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.AddToLog();
    end;

    [Test]
    procedure T8_Draw()
    begin
        Cell.OpenAndRead('Q27F', 't8');
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.AddToLog();
    end;

    [Test]
    procedure T9_Draw()
    begin
        Cell.OpenAndRead('Q27F', 't9');
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.AddToLog();
    end;

    [Test]
    procedure T10_Draw()
    begin
        Cell.OpenAndRead('Q27F', 't10');
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.AddToLog();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q27F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q27F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads T1: it starts no transaction of its own, Current is seed+0, Next gives S+0; T2: Current is S+0, Next gives S+1; T3:
    //   Current is S+1, Next gives S+2; T4: Current is S+2, Next gives S+3; T5: Current is S+3, Next gives S+4; T6: Current is S+4, Next gives S+5;
    //   T7: Current is S+5, Next gives S+6; T8: Current is S+6, Next gives S+7; T9: Current is S+7, Next gives S+8; T10: Current is S+8, Next gives
    //   S+9; B: Current is S+9, Next gives S+10; C: Current is S+10, Next gives S+11; Z: Current is S+11; rows t1=0 t2=0 t3=0 t4=0 t5=0 t6=0 t7=0
    //   t8=0 t9=0 t10=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q27F', 't1:nostart;cur=seed+0;next=S+0; | t2:cur=S+0;next=S+1; | t3:cur=S+1;next=S+2; | t4:cur=S+2;next=S+3; | t5:cur=S+3;next=S+4; | t6:cur=S+4;next=S+5; | t7:cur=S+5;next=S+6; | t8:cur=S+6;next=S+7; | t9:cur=S+7;next=S+8; | t10:cur=S+8;next=S+9; | b:cur=S+9;next=S+10; | c:cur=S+10;next=S+11; | z:cur=S+11; # t1=0 t2=0 t3=0 t4=0 t5=0 t6=0 t7=0 t8=0 t9=0 t10=0 b=0 c=0 z=0');
    end;
}

codeunit 64595 "LT SQRC Q28 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q28F');
    end;

    // Range(3) and Next in turn, 25 times each.
    [Test]
    procedure A_Draw()
    var
        Index: Integer;
    begin
        Cell.Open('Q28F', 'a');
        for Index := 1 to 25 do begin
            Cell.TakeRange(3);
            Cell.TakeNext();
        end;
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q28F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q28F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Range(3) starts at S+4, Next gives S+7, Range(3) starts at S+8, Next gives
    //   S+11, Range(3) starts at S+12, Next gives S+15, Range(3) starts at S+16, Next gives S+19, Range(3) starts at S+20, Next gives S+23, Range(3)
    //   starts at S+24, Next gives S+27, Range(3) starts at S+28, Next gives S+31, Range(3) starts at S+32, Next gives S+35, Range(3) starts at
    //   S+36, Next gives S+39, Range(3) starts at S+40, Next gives S+43, Range(3) starts at S+44, Next gives S+47, Range(3) starts at S+48, Next
    //   gives S+51, Range(3) starts at S+52, Next gives S+55, Range(3) starts at S+56, Next gives S+59, Range(3) starts at S+60, Next gives S+63,
    //   Range(3) starts at S+64, Next gives S+67, Range(3) starts at S+68, Next gives S+71, Range(3) starts at S+72, Next gives S+75, Range(3)
    //   starts at S+76, Next gives S+79, Range(3) starts at S+80, Next gives S+83, Range(3) starts at S+84, Next gives S+87, Range(3) starts at
    //   S+88, Next gives S+91, Range(3) starts at S+92, Next gives S+95, Range(3) starts at S+96, Next gives S+99, Current is S+99; B: Current is
    //   S+99, Next gives S+100; C: Current is S+100, Next gives S+101; Z: Current is S+101; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q28F', 'a:range(3)=S+0;next=S+3;range(3)=S+4;next=S+7;range(3)=S+8;next=S+11;range(3)=S+12;next=S+15;range(3)=S+16;next=S+19;range(3)=S+20;next=S+23;range(3)=S+24;next=S+27;range(3)=S+28;next=S+31;range(3)=S+32;next=S+35;range(3)=S+36;next=S+39;range(3)=S+40;next=S+43;range(3)=S+44;next=S+47;range(3)=S+48;next=S+51;range(3)=S+52;next=S+55;range(3)=S+56;next=S+59;range(3)=S+60;next=S+63;range(3)=S+64;next=S+67;range(3)=S+68;next=S+71;range(3)=S+72;next=S+75;range(3)=S+76;next=S+79;range(3)=S+80;next=S+83;range(3)=S+84;next=S+87;range(3)=S+88;next=S+91;range(3)=S+92;next=S+95;range(3)=S+96;next=S+99;cur=S+99; | b:cur=S+99;next=S+100; | c:cur=S+100;next=S+101; | z:cur=S+101; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64596 "LT SQRC Q29 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q29F');
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    // The second test of the codeunit: Range(3), then an unguarded run that inserts a row.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q29F', 'a');
        Cell.TakeRange(3);
        Cell.RunRowWriter();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q29F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q29F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3, Next gives S+4; Z:
    //   Current is S+4; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q29F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64597 "LT SQRC Q30 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    trigger OnRun()
    begin
        Cell.Make('Q30F');
    end;

    // Range(3), then two runs of a report with TransactionType = Update.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Q30F', 'a');
        Cell.TakeRange(3);
        Cell.RunUpdateReport();
        Cell.RunUpdateReport();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Q30F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Q30F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, the report runs, the report runs, Current is S+2; B: Current is S+2, Next gives S+3; C:
    //   Current is S+3, Next gives S+4; Z: Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('Q30F', 'a:range(3)=S+0;report ran;report ran;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

// Runs after Q23 to Q30: Current of their sequences relative to the first number of the cell, and the rows of each cell.
codeunit 64598 "LT SQRC Cross Q 2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRC Cell";

    [Test]
    procedure Z_Cross_Q23ToQ30_C()
    begin
        Cell.VerifyCross('Q23C=S+4/0 Q24C=S+2/0 Q25C=S+4/0 Q26C=S+31/0 Q27C=S+11/0 Q28C=S+101/0 Q29C=S+4/0 Q30C=S+4/0');
    end;

    [Test]
    procedure Z_Cross_Q23ToQ30_F()
    begin
        Cell.VerifyCross('Q23F=S+4/0 Q24F=S+2/0 Q25F=S+4/0 Q26F=S+31/0 Q27F=S+11/0 Q28F=S+101/0 Q29F=S+4/0 Q30F=S+4/0');
    end;
}
