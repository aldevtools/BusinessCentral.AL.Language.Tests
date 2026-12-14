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
//   "LT SQRC Cross" (65028) reads every sequence and the rows of every cell again in a later codeunit.
// Measured on 27.5, 28.5 and 29.0 under runner 61300, in a web-service session (CI run 49313547539, job "BC WebService"), identical on all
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
// Object ids 64900-65000 and 65003-65028: the helpers first, then the cells from 64912 in the order R, T, U, P, K, V, W, X, Y (C before F).
// BC versions: 27.5, 28.5 and 29.0 by CI

table 64900 "LT SQRC Row"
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
table 64901 "LT SQRC Document"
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
codeunit 64902 "LT SQRC Log"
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
codeunit 64903 "LT SQRC Cell"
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
codeunit 64904 "LT SQRC Events"
{
    [IntegrationEvent(false, false, true)]
    procedure OnIsolatedWrite(CellName: Code[10]; Id: Integer)
    begin
    end;
}

codeunit 64905 "LT SQRC Subs"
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
codeunit 64906 "LT SQRC Empty"
{
    trigger OnRun()
    begin
    end;
}

// The codeunit that U1 to U5 and U8 run: it inserts one row.
codeunit 64907 "LT SQRC Row Writer"
{
    TableNo = "LT SQRC Row";

    trigger OnRun()
    begin
        Rec.Insert();
    end;
}

// V and W: the codeunit of the guarded run. It does the steps of the cell; its own error is 'stop'.
codeunit 64908 "LT SQRC Draw Run"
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
report 64909 "LT SQRC Quiet Report"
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
report 64910 "LT SQRC Update Report"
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
xmlport 64911 "LT SQRC Quiet XmlPort"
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

codeunit 64912 "LT SQRC R1 C"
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
    begin
        Cell.VerifyCell('R1C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64913 "LT SQRC R1 F"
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
    begin
        Cell.VerifyCell('R1F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64914 "LT SQRC R2 C"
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
    begin
        Cell.VerifyCell('R2C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64915 "LT SQRC R2 F"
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
    begin
        Cell.VerifyCell('R2F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64916 "LT SQRC R3 C"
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
    begin
        Cell.VerifyCell('R3C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64917 "LT SQRC R3 F"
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
    begin
        Cell.VerifyCell('R3F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64918 "LT SQRC R4 C"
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
    begin
        Cell.VerifyCell('R4C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64919 "LT SQRC R4 F"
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
    begin
        Cell.VerifyCell('R4F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64920 "LT SQRC R5 C"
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
    begin
        Cell.VerifyCell('R5C', 'a:range(1)=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64921 "LT SQRC R6 C"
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
    begin
        Cell.VerifyCell('R6C', 'a:range(10)=S+0;cur=S+9; | b:cur=S+9;next=S+10; | c:cur=S+10;next=S+11; | z:cur=S+11; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64922 "LT SQRC R7 C"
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
    begin
        Cell.VerifyCell('R7C', 'a:range(3)=S+0;range(3)=S+3;cur=S+5; | b:cur=S+5;next=S+6; | c:cur=S+6;next=S+7; | z:cur=S+7; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64923 "LT SQRC R8 C"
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
    begin
        Cell.VerifyCell('R8C', 'a:next=S+0;range(3)=S+1;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64924 "LT SQRC R9 C"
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
    begin
        Cell.VerifyCell('R9C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64925 "LT SQRC R10 C"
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
    begin
        Cell.VerifyCell('R10C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;range(3)=S+3; | c:cur=S+5;next=S+6; | z:cur=S+6; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64926 "LT SQRC R10 F"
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
    begin
        Cell.VerifyCell('R10F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;range(3)=S+3; | c:cur=S+5;next=S+6; | z:cur=S+6; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64927 "LT SQRC R11 C"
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
    begin
        Cell.VerifyCell('R11C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64928 "LT SQRC R11 F"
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
    begin
        Cell.VerifyCell('R11F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64929 "LT SQRC R12 C"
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
    begin
        Cell.VerifyCell('R12C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64930 "LT SQRC R12 F"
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
    begin
        Cell.VerifyCell('R12F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64931 "LT SQRC T1 C"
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
    begin
        Cell.VerifyCell('T1C', 'a:tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64932 "LT SQRC T1 F"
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
    begin
        Cell.VerifyCell('T1F', 'a:tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64933 "LT SQRC T2 C"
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
    begin
        Cell.VerifyCell('T2C', 'a:tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64934 "LT SQRC T2 F"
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
    begin
        Cell.VerifyCell('T2F', 'a:tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64935 "LT SQRC T3 C"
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
    begin
        Cell.VerifyCell('T3C', 'a:tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64936 "LT SQRC T3 F"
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
    begin
        Cell.VerifyCell('T3F', 'a:tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64937 "LT SQRC T4 C"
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
    begin
        Cell.VerifyCell('T4C', 'a:tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64938 "LT SQRC T4 F"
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
    begin
        Cell.VerifyCell('T4F', 'a:tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64939 "LT SQRC T5 C"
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
    begin
        Cell.VerifyCell('T5C', 'a:tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64940 "LT SQRC T6 C"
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
    begin
        Cell.VerifyCell('T6C', 'a:tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64941 "LT SQRC T7 C"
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
    begin
        Cell.VerifyCell('T7C', 'a:tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64942 "LT SQRC U1 C"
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
    begin
        Cell.VerifyCell('U1C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64943 "LT SQRC U2 C"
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
    begin
        Cell.VerifyCell('U2C', 'a:range(3)=S+0;run=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64944 "LT SQRC U3 C"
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
    begin
        Cell.VerifyCell('U3C', 'a:run=Yes;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64945 "LT SQRC U4 C"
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
    begin
        Cell.VerifyCell('U4C', 'a:range(3)=S+0;run=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64946 "LT SQRC U5 C"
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
    begin
        Cell.VerifyCell('U5C', 'a:tryrange(3)=S+0;run=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64947 "LT SQRC U6 C"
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
    begin
        Cell.VerifyCell('U6C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64948 "LT SQRC U7 C"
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
    begin
        Cell.VerifyCell('U7C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64949 "LT SQRC U8 C"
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
    begin
        Cell.VerifyCell('U8C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64950 "LT SQRC U9 C"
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
    begin
        Cell.VerifyCell('U9C', 'a:range(3)=S+0;run=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64951 "LT SQRC P1 C"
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
    begin
        Cell.VerifyCell('P1C', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64952 "LT SQRC P1 F"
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
    begin
        Cell.VerifyCell('P1F', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64953 "LT SQRC P2 C"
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
    begin
        Cell.VerifyCell('P2C', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64954 "LT SQRC P2 F"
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
    begin
        Cell.VerifyCell('P2F', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64955 "LT SQRC P3 C"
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
    begin
        Cell.VerifyCell('P3C', 'a:next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64956 "LT SQRC P4 C"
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
    begin
        Cell.VerifyCell('P4C', 'a:next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64957 "LT SQRC P4 F"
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
    begin
        Cell.VerifyCell('P4F', 'a:next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64958 "LT SQRC P5 C"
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
    begin
        Cell.VerifyCell('P5C', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64959 "LT SQRC P5 F"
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
    begin
        Cell.VerifyCell('P5F', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64960 "LT SQRC P6 C"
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
    begin
        Cell.VerifyCell('P6C', 'a:next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64961 "LT SQRC P6 F"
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
    begin
        Cell.VerifyCell('P6F', 'a:next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64962 "LT SQRC P7 C"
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
    begin
        Cell.VerifyCell('P7C', 'a:next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64963 "LT SQRC P7 F"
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
    begin
        Cell.VerifyCell('P7F', 'a:next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64964 "LT SQRC K1 C"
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
    begin
        Cell.VerifyCell('K1C', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64965 "LT SQRC K1 F"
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
    begin
        Cell.VerifyCell('K1F', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64966 "LT SQRC K2 C"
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
    begin
        Cell.VerifyCell('K2C', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64967 "LT SQRC K2 F"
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
    begin
        Cell.VerifyCell('K2F', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64968 "LT SQRC K3 C"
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
    begin
        Cell.VerifyCell('K3C', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64969 "LT SQRC K3 F"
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
    begin
        Cell.VerifyCell('K3F', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64970 "LT SQRC V1 C"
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
    begin
        Cell.VerifyCell('V1C', 'a:range(3)=S+0;run=No:stop;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64971 "LT SQRC V1 F"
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
    begin
        Cell.VerifyCell('V1F', 'a:range(3)=S+0;run=No:stop;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64972 "LT SQRC V2 C"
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
    begin
        Cell.VerifyCell('V2C', 'a:range(3)=S+0;run=No:stop;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64973 "LT SQRC V2 F"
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
    begin
        Cell.VerifyCell('V2F', 'a:range(3)=S+0;run=No:stop;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64974 "LT SQRC V3 C"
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
    begin
        Cell.VerifyCell('V3C', 'a:range(3)=S+0;run=No:stop;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64975 "LT SQRC V3 F"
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
    begin
        Cell.VerifyCell('V3F', 'a:range(3)=S+0;run=No:stop;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64976 "LT SQRC V4 C"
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
    begin
        Cell.VerifyCell('V4C', 'a:range(3)=S+0;run=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64977 "LT SQRC V4 F"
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
    begin
        Cell.VerifyCell('V4F', 'a:range(3)=S+0;run=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64978 "LT SQRC V5 C"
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
    begin
        Cell.VerifyCell('V5C', 'a:range(3)=S+0;run=No:stop;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64979 "LT SQRC V5 F"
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
    begin
        Cell.VerifyCell('V5F', 'a:range(3)=S+0;run=No:stop;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64980 "LT SQRC V6 C"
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
    begin
        Cell.VerifyCell('V6C', 'a:range(3)=S+0;run=No:stop;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64981 "LT SQRC V6 F"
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
    begin
        Cell.VerifyCell('V6F', 'a:range(3)=S+0;run=No:stop;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64982 "LT SQRC W1 C"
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
    begin
        Cell.VerifyCell('W1C', 'a:next=S+0;run=No:stop;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64983 "LT SQRC W1 F"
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
    begin
        Cell.VerifyCell('W1F', 'a:next=S+0;run=No:stop;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64984 "LT SQRC W2 C"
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
    begin
        Cell.VerifyCell('W2C', 'a:next=S+0;run=No:stop;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64985 "LT SQRC W2 F"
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
    begin
        Cell.VerifyCell('W2F', 'a:next=S+0;run=No:stop;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64986 "LT SQRC W3 C"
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
    begin
        Cell.VerifyCell('W3C', 'a:next=S+0;run=No:stop;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64987 "LT SQRC W3 F"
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
    begin
        Cell.VerifyCell('W3F', 'a:next=S+0;run=No:stop;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64988 "LT SQRC W4 C"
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
    begin
        Cell.VerifyCell('W4C', 'a:next=S+0;run=Yes;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64989 "LT SQRC W4 F"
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
    begin
        Cell.VerifyCell('W4F', 'a:next=S+0;run=Yes;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64990 "LT SQRC W5 C"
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
    begin
        Cell.VerifyCell('W5C', 'a:next=S+0;run=No:stop;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64991 "LT SQRC W5 F"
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
    begin
        Cell.VerifyCell('W5F', 'a:next=S+0;run=No:stop;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=2 b=0 c=0 z=0');
    end;
}

codeunit 64992 "LT SQRC W6 C"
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
    begin
        Cell.VerifyCell('W6C', 'a:next=S+0;run=No:stop;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64993 "LT SQRC W6 F"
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
    begin
        Cell.VerifyCell('W6F', 'a:next=S+0;run=No:stop;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64994 "LT SQRC X1 C"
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
    begin
        Cell.VerifyCell('X1C', 'a:range(3)=S+0;report ran;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64995 "LT SQRC X1 F"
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
    begin
        Cell.VerifyCell('X1F', 'a:range(3)=S+0;report ran;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64996 "LT SQRC X2 C"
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
    begin
        Cell.VerifyCell('X2C', 'a:report ran;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64997 "LT SQRC X2 F"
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
    begin
        Cell.VerifyCell('X2F', 'a:report ran;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64998 "LT SQRC X3 C"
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
    begin
        Cell.VerifyCell('X3C', 'a:range(3)=S+0;report ran;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 64999 "LT SQRC X3 F"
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
    begin
        Cell.VerifyCell('X3F', 'a:range(3)=S+0;report ran;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 65000 "LT SQRC X4 C"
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
    begin
        Cell.VerifyCell('X4C', 'a:range(3)=S+0;xmlport ran;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 65003 "LT SQRC X4 F"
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
    begin
        Cell.VerifyCell('X4F', 'a:range(3)=S+0;xmlport ran;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 65004 "LT SQRC X5 C"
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
    begin
        Cell.VerifyCell('X5C', 'a:xmlport ran;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 65005 "LT SQRC X5 F"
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
    begin
        Cell.VerifyCell('X5F', 'a:xmlport ran;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 65006 "LT SQRC X6 C"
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
    begin
        Cell.VerifyCell('X6C', 'a:range(3)=S+0;xmlport ran;import=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 65007 "LT SQRC X6 F"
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
    begin
        Cell.VerifyCell('X6F', 'a:range(3)=S+0;xmlport ran;import=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 65008 "LT SQRC X7 C"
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
    begin
        Cell.VerifyCell('X7C', 'a:range(3)=S+0;xmlport ran;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 65009 "LT SQRC X7 F"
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
    begin
        Cell.VerifyCell('X7F', 'a:range(3)=S+0;xmlport ran;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 65010 "LT SQRC X8 C"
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
    begin
        Cell.VerifyCell('X8C', 'a:xmlport ran;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 65011 "LT SQRC X8 F"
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
    begin
        Cell.VerifyCell('X8F', 'a:xmlport ran;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 65012 "LT SQRC Y1 C"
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
    begin
        Cell.VerifyCell('Y1C', 'a:next=S+0;report ran;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 65013 "LT SQRC Y1 F"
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
    begin
        Cell.VerifyCell('Y1F', 'a:next=S+0;report ran;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 65014 "LT SQRC Y2 C"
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
    begin
        Cell.VerifyCell('Y2C', 'a:report ran;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 65015 "LT SQRC Y2 F"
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
    begin
        Cell.VerifyCell('Y2F', 'a:report ran;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 65016 "LT SQRC Y3 C"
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
    begin
        Cell.VerifyCell('Y3C', 'a:next=S+0;report ran;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 65017 "LT SQRC Y3 F"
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
    begin
        Cell.VerifyCell('Y3F', 'a:next=S+0;report ran;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 65018 "LT SQRC Y4 C"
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
    begin
        Cell.VerifyCell('Y4C', 'a:next=S+0;xmlport ran;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 65019 "LT SQRC Y4 F"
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
    begin
        Cell.VerifyCell('Y4F', 'a:next=S+0;xmlport ran;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 65020 "LT SQRC Y5 C"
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
    begin
        Cell.VerifyCell('Y5C', 'a:xmlport ran;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 65021 "LT SQRC Y5 F"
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
    begin
        Cell.VerifyCell('Y5F', 'a:xmlport ran;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 65022 "LT SQRC Y6 C"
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
    begin
        Cell.VerifyCell('Y6C', 'a:next=S+0;xmlport ran;import=Yes;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 65023 "LT SQRC Y6 F"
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
    begin
        Cell.VerifyCell('Y6F', 'a:next=S+0;xmlport ran;import=Yes;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 65024 "LT SQRC Y7 C"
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
    begin
        Cell.VerifyCell('Y7C', 'a:next=S+0;xmlport ran;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 65025 "LT SQRC Y7 F"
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
    begin
        Cell.VerifyCell('Y7F', 'a:next=S+0;xmlport ran;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 65026 "LT SQRC Y8 C"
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
    begin
        Cell.VerifyCell('Y8C', 'a:xmlport ran;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

codeunit 65027 "LT SQRC Y8 F"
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
    begin
        Cell.VerifyCell('Y8F', 'a:xmlport ran;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

// Runs after every cell (the highest id): Current of every sequence, and the rows of its cell. At most 12 cells in a test, so that each
// failure message stays short.
codeunit 65028 "LT SQRC Cross"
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
