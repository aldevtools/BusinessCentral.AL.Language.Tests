// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-range-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-requiredtestisolation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160), ALT Blob (60008, temporary records for the XMLport streams)
// Probe (AL Runner issue 10628): what the later tests of a test codeunit read from a number sequence after an earlier test took a
//   Range, or ran AL Commit() before, between or after its Next calls, under Function isolation. SeqCompanyRange.al (this folder) asks
//   the Range cells under Codeunit isolation; SeqCompanyBoundaryFunction.al has one Next with one commit kind before or after it.
//
// Shape of a cell: one test codeunit "SQRC <cell> <C|F>".
//   - C = a company-specific sequence (the overloads without CompanySpecific), F = CompanySpecific = false. Seed 100, increment 1. The
//     F kind leaves out R5 to R9, P3, T5 to T7 and the U cells. V, W, X and Y have both kinds in every cell.
//   - "SQRC Setup" (86584) makes every sequence with RequiredTestIsolation = Disabled and commits, so it exists before the codeunit of
//     the cell begins (the way of "SQFI Setup F" in SeqCompanyBoundaryFunction.al).
//   - Test A does the steps of the cell. Tests B and C each read the rows, Exists and Current, then take one Next (R10: B takes a
//     Range). Z reads the same without a Next and reports. "2nd" below: an empty test runs before A.
//   - Witness: A, B and C each insert one row right after their last draw, so a Commit() at the end of A commits A's row too. The report
//     has two observations: 'numbers', and 'rows' = the rows of the cell at the start of B, C and Z and at the end of A. When the end of
//     every test rolls back, they are a=1 b=0 c=0 z=0. When nothing is rolled back between the tests, they are a=1 b=1 c=2 z=3.
//     In U1 to U8 the codeunit that is run, or the subscriber, inserts a row and A inserts its own after the last step, so A ends with
//     two rows: a=2 b=0 c=0 z=0 when every test end rolls back, a=2 b=2 c=3 z=4 when nothing is rolled back. In V5 and W5 too.
//   - V, W, X and Y report in two tests, Z_Numbers and Z_Rows, so that each failure message shows its whole text.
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
//   - The draw inside a guarded run (if Codeunit.Run) of "SQRC Draw Run"; V with Range(3), W with Next. The run does: 1 the draw,
//     Commit(), an error. 2 the draw, an error. 3 Commit(), the draw, an error. 4 the draw, Commit(), and it succeeds. 5 the draw, a
//     row, Commit(), an error. 6 the draw, a row, an error. 'run=No:' has the error text of the run.
//   - The draw in the test, beside an operation; X with Range(3), Y with Next. Without a transaction of its own: 1 the draw, a report run.
//     2 the report run, the draw. 4 the draw, an XMLport import. 5 the import, the draw. 7 the draw, an XMLport export. 8 the export,
//     the draw. 9 the draw, a TestPage open and close. 10 the open and close, the draw. None of them writes a row.
//     With a transaction of its own, the contrast: 3 the draw, a run of a report with TransactionType = Update. 6 the draw, a guarded
//     import (if Xmlport.Import). 11 the draw, a TestPage open and close in a test with TransactionModel None; the page inserts the
//     row of A there, because the test cannot (TestWriteTxTestBoundary.al).
//     'report ran', 'xmlport ran' and 'page opened' come from a trigger of the object, so they show that it ran.
//   "SQRC Cross" (86653) reads every sequence of R to U and the rows again in a later codeunit, "SQRC Cross V To Y" (88747) those of V to Y.
// Measured on 27.5, 28.5 and 29.0 (CI run 49188670447: R1 to R12, T1, T2, P1 to P7, K1 to K3; CI run 49191734703: T3 to T7, U1 to U5):
//   - The numbers are the same on every version, so under Function and under Codeunit isolation, and for both kinds of sequence. No
//     Range and no Next is undone: the first draw gives the seed, B reads Current at the last number that A drew (S+2 after a first
//     Range(3), S+9 after Range(10)) and takes the number after it, and C continues after B. It does not matter whether A is the first or
//     the second test, whether the Range is in a TryFunction, how many Commit() calls stand before, between or after the draws, or
//     whether a guarded or unguarded run that inserts a row stands beside the Range. Every guarded run returns true.
//   - The next codeunit reads Current at the last number that C drew, and no row of any cell, on every version.
//   - Rows: a=1 b=0 c=0 z=0 on 28.5 and 29.0 (the end of every test rolled back, A's committed row included), a=1 b=1 c=2 z=3 on 27.5. With
//     the second row of U1 to U5: a=2 b=0 c=0 z=0 and a=2 b=2 c=3 z=4.
//   - U6 to U9 (CI run 49194067609) read the same as the cells with the same draws and as many rows.
//   - V1 to V6, W1 to W6, X1 to X11, Y1 to Y11 and "SQRC Cross V To Y" (CI run 49307651796): no draw is undone here either. A guarded run
//     that fails keeps its draw, with or without a Commit() after it and with or without a row (V1 to V3, V5, V6 and the same W cells).
//     A report, an XMLport or a TestPage beside the draw changes nothing, with or without a transaction of its own. The rows are as above,
//     with a second row in V5 and W5.
// Which isolation each CI leg gives these codeunits:
//   - 28.5 and 29.0: Function. A test codeunit with TestPermissions = Disabled, no [HandlerFunctions] and no asserterror runs through
//     the service tier's TestRunnerHub, which takes the isolation from RequiredTestIsolation.
//   - 27.5: Codeunit. It has no TestRunnerHub, so the codeunits run under 130450 (TestIsolation = Codeunit), which takes no account of
//     RequiredTestIsolation. A 27.5 reading of this file is never a Function-isolation reading.
//   - SeqCompanyBoundaryFunction.al asserts under BC28PLUS that the hub applies Function isolation in this CI: the row that test A
//     commits is gone in the later tests (b:rows=0, c:rows=0), and on 27.5 it is there (rows=1). Codeunits 83511 "SQFI F CM C A", 83513
//     "SQFI F CM F A", 83800 "SQFI F CM C P" and 83801 "SQFI F CM F P". RqIsolationModes.al (88500-88515) shows it for its own rows.
//   - So the BC28PLUS guard on 'rows' marks the test runner route, not a difference between BC versions. 'numbers' has no guard.
//   - The Windows nightly runs the corpus under 130450 and defines BC28PLUS too, so on 28 it is expected to read the 27.5 rows and fail
//     on 'rows' only (issue 1776, which lists SeqCompanyBoundaryFunction.al for the same cause).
// Values: S = the first number the cell drew, every later number relative to it (S+3). seedoff = S relative to the seed 100; another
//   value than S+0 means that the sequence was used before, for example by a repeated run. range(3) = the first number of the block;
//   next = the number Next returned; cur = Current. 'missing' = the sequence does not exist, and then no draw and no read is made.
// Not measured: U6, U7 and U9 in the second test or with a Range through a TryFunction; a commit inside the subscriber; a test that
//   fails; Restart, Delete and Insert in a test; IsolatedStorage; a sequence made in a test or in OnRun. Of V to Y: the second test; an
//   unguarded run that fails; a draw inside the report, the XMLport or the page; an operation that writes rows (but for 11); a request page.
// Object ids 86576-86579, 86581-86638, 86649-86653, 88666-88717, 88725-88747, 89442-89489 (the cells Q1 to Q22) and 89501-89518
//   (the cells Q23 to Q30). The Q cells have headers of their own at the end of this file.
// BC versions: 27, 28, 29 by CI

table 86581 "SQRC Row"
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

// singleinstance-shared-on-purpose: the log of every cell codeunit of this file. The end of a test rolls tables back, not this log. Each
// codeunit writes and reads only the entry of its own cell.
codeunit 86582 "SQRC Log"
{
    SingleInstance = true;

    var
        Lines: Dictionary of [Text, Text];
        RowCounts: Dictionary of [Text, Text];
        Starts: Dictionary of [Text, BigInteger];
        CurrentCell: Text;
        RunSteps: Text;
        Marks: Text;

    // For the V to Y cells: what the run, report, XMLport or page below belongs to, and what it did. It stays when the run fails.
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

// The isolated event of U6 and U7, and its subscriber: it inserts one row and calls no Commit().
codeunit 86576 "SQRC Events"
{
    [IntegrationEvent(false, false, true)]
    procedure OnIsolatedWrite(CellName: Code[10]; Id: Integer)
    begin
    end;
}

codeunit 86577 "SQRC Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"SQRC Events", 'OnIsolatedWrite', '', false, false)]
    local procedure InsertRow(CellName: Code[10]; Id: Integer)
    var
        Row: Record "SQRC Row";
    begin
        Row.Cell := CellName;
        Row.Id := Id;
        Row.Insert();
    end;
}

// The codeunit that U9 runs: it writes nothing.
codeunit 86578 "SQRC Empty"
{
    trigger OnRun()
    begin
    end;
}

// The codeunit that U1 to U5 and U8 run: it inserts one row.
codeunit 86579 "SQRC Row Writer"
{
    TableNo = "SQRC Row";

    trigger OnRun()
    begin
        Rec.Insert();
    end;
}

// The steps of the cells. The sequence of cell R1C is 'SQRC-R1C'; the last letter is its kind (C or F).
codeunit 86583 "SQRC Cell"
{
    var
        Log: Codeunit "SQRC Log";
        CellName: Text;
        Line: Text;
        RowCountText: Text;
        TestName: Text;
        SequenceExists: Boolean;

    procedure AllCells() Names: List of [Text]
    begin
        Names.AddRange(FirstCells());
        Names.AddRange(CellsT3ToU5());
        Names.AddRange(CellsU6ToU9());
        Names.AddRange(CellsV1ToY11());
    end;

    procedure FirstCells() Names: List of [Text]
    begin
        Names.AddRange('R1C', 'R2C', 'R3C', 'R4C', 'R5C', 'R6C', 'R7C', 'R8C', 'R9C', 'R10C', 'R11C', 'R12C', 'T1C', 'T2C', 'P1C');
        Names.AddRange('P2C', 'P3C', 'P4C', 'P5C', 'P6C', 'P7C', 'K1C', 'K2C', 'K3C', 'R1F', 'R2F', 'R3F', 'R4F', 'R10F', 'R11F');
        Names.AddRange('R12F', 'T1F', 'T2F', 'P1F', 'P2F', 'P4F', 'P5F', 'P6F', 'P7F', 'K1F', 'K2F', 'K3F');
    end;

    procedure CellsT3ToU5() Names: List of [Text]
    begin
        Names.AddRange('T3C', 'T4C', 'T5C', 'T6C', 'T7C', 'U1C', 'U2C', 'U3C', 'U4C', 'U5C', 'T3F', 'T4F');
    end;

    procedure CellsU6ToU9() Names: List of [Text]
    begin
        Names.AddRange('U6C', 'U7C', 'U8C', 'U9C');
    end;

    procedure CellsV1ToY11() Names: List of [Text]
    begin
        Names.AddRange('V1C', 'V2C', 'V3C', 'V4C', 'V5C', 'V6C', 'W1C', 'W2C', 'W3C', 'W4C', 'W5C', 'W6C', 'V1F', 'V2F', 'V3F');
        Names.AddRange('V4F', 'V5F', 'V6F', 'W1F', 'W2F', 'W3F', 'W4F', 'W5F', 'W6F', 'X1C', 'X2C', 'X3C', 'X4C', 'X5C', 'X6C');
        Names.AddRange('X7C', 'X8C', 'X9C', 'X10C', 'X11C', 'Y1C', 'Y2C', 'Y3C', 'Y4C', 'Y5C', 'Y6C', 'Y7C', 'Y8C', 'Y9C', 'Y10C');
        Names.AddRange('Y11C', 'X1F', 'X2F', 'X3F', 'X4F', 'X5F', 'X6F', 'X7F', 'X8F', 'X9F', 'X10F', 'X11F', 'Y1F', 'Y2F', 'Y3F');
        Names.AddRange('Y4F', 'Y5F', 'Y6F', 'Y7F', 'Y8F', 'Y9F', 'Y10F', 'Y11F');
    end;

    procedure Seed(): Integer
    begin
        exit(100);
    end;

    procedure Make(NewCellName: Text)
    begin
        Use(NewCellName);
        if SequenceExists then
            exit;
        if CompanySpecificDefault() then
            NumberSequence.Insert(SequenceName(), Seed(), 1)
        else
            NumberSequence.Insert(SequenceName(), Seed(), 1, false);
    end;

    procedure ExistsNow(NewCellName: Text): Boolean
    begin
        Use(NewCellName);
        exit(SequenceExists);
    end;

    // Test A: Exists is read once here, so that nothing but the steps of the cell stands between the first Commit() and the last draw.
    procedure Open(NewCellName: Text; NewTestName: Text)
    begin
        Use(NewCellName);
        TestName := NewTestName;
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
        Row: Record "SQRC Row";
    begin
        PrepareRow(Row);
        Row.Insert();
    end;

    procedure RunRowWriter()
    var
        Row: Record "SQRC Row";
    begin
        PrepareRow(Row);
        Codeunit.Run(Codeunit::"SQRC Row Writer", Row);
    end;

    procedure RunRowWriterGuarded()
    var
        Row: Record "SQRC Row";
    begin
        PrepareRow(Row);
        if Codeunit.Run(Codeunit::"SQRC Row Writer", Row) then
            Line += 'run=Yes;'
        else
            Line += 'run=No:' + GetLastErrorText() + ';';
    end;

    procedure RunEmptyGuarded()
    begin
        if Codeunit.Run(Codeunit::"SQRC Empty") then
            Line += 'run=Yes;'
        else
            Line += 'run=No:' + GetLastErrorText() + ';';
    end;

    procedure RaiseIsolatedEvent()
    var
        Row: Record "SQRC Row";
        Events: Codeunit "SQRC Events";
    begin
        PrepareRow(Row);
        Events.OnIsolatedWrite(Row.Cell, Row.Id);
    end;

    // V and W: a guarded run of "SQRC Draw Run", which does the steps in their order: range, next, row, commit, fail.
    procedure DrawInGuardedRun(Steps: Text)
    var
        Done: Boolean;
    begin
        Log.StartMarks(CellName, Steps);
        Done := Codeunit.Run(Codeunit::"SQRC Draw Run");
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
        Report.Run(Report::"SQRC Quiet Report", false);
        Line += Log.Marked();
    end;

    procedure RunUpdateReport()
    begin
        Log.StartMarks(CellName, '');
        Report.Run(Report::"SQRC Update Report", false);
        Line += Log.Marked();
    end;

    procedure ImportXmlPort()
    var
        Document: Record "ALT Blob" temporary;
        InStr: InStream;
    begin
        Log.StartMarks(CellName, '');
        WriteDocument(Document);
        Document.Data.CreateInStream(InStr);
        Xmlport.Import(Xmlport::"SQRC Quiet XmlPort", InStr);
        Line += Log.Marked();
    end;

    procedure ImportXmlPortGuarded()
    var
        Document: Record "ALT Blob" temporary;
        InStr: InStream;
        Done: Boolean;
    begin
        Log.StartMarks(CellName, '');
        WriteDocument(Document);
        Document.Data.CreateInStream(InStr);
        Done := Xmlport.Import(Xmlport::"SQRC Quiet XmlPort", InStr);
        Line += Log.Marked();
        if Done then
            Line += 'import=Yes;'
        else
            Line += 'import=No:' + CopyStr(GetLastErrorText(), 1, 120) + ';';
    end;

    procedure ExportXmlPort()
    var
        Document: Record "ALT Blob" temporary;
        OutStr: OutStream;
    begin
        Log.StartMarks(CellName, '');
        Document.Data.CreateOutStream(OutStr);
        Xmlport.Export(Xmlport::"SQRC Quiet XmlPort", OutStr);
        Line += Log.Marked();
    end;

    local procedure WriteDocument(var Document: Record "ALT Blob" temporary)
    var
        OutStr: OutStream;
    begin
        Document.Data.CreateOutStream(OutStr);
        OutStr.WriteText('<?xml version="1.0" encoding="UTF-8"?><Root><Item>1</Item></Root>');
    end;

    procedure OpenAndClosePage()
    var
        QuietPage: TestPage "SQRC Quiet Page";
    begin
        Log.StartMarks(CellName, '');
        QuietPage.OpenView();
        QuietPage.Close();
        Line += Log.Marked();
    end;

    procedure OpenAndCloseWritingPage()
    var
        WritingPage: TestPage "SQRC Writing Page";
    begin
        Log.StartMarks(CellName, '');
        WritingPage.OpenView();
        WritingPage.Close();
        Line += Log.Marked();
    end;

    // The rows of a cell from the log, without reading anything again.
    procedure RowsOf(LoggedCellName: Text): Text
    begin
        exit(Log.Rows(LoggedCellName));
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

    // Q26 to Q28: some of the steps of a long log ('cur=S+2;' is one step), so that a failure message shows all of them.
    procedure NumbersPart(LoggedCellName: Text; First: Integer; HowMany: Integer) Part: Text
    var
        Steps: List of [Text];
        Index: Integer;
    begin
        Steps := Log.Numbers(LoggedCellName).Split(';');
        // The log ends with ';', so the last item is empty.
        for Index := First to First + HowMany - 1 do
            if Index < Steps.Count() then
                Part += Steps.Get(Index) + ';';
    end;

    // Test Z: the state after test C. Numbers and Rows then return the log of the cell.
    procedure CloseCell(NewCellName: Text)
    begin
        Open(NewCellName, 'z');
        ReadState();
        Log.Add(CellName, Line, RowCountText);
    end;

    procedure Numbers(): Text
    begin
        exit(Log.Numbers(CellName));
    end;

    procedure Rows(): Text
    begin
        exit(Log.Rows(CellName));
    end;

    procedure Cross(Names: List of [Text]): Text
    var
        Name: Text;
        Result: Text;
    begin
        foreach Name in Names do begin
            Use(Name);
            Result += Name + '=';
            if SequenceExists then
                Result += Relative(CurrentNumber(), Seed())
            else
                Result += 'missing';
            Result += '/' + Format(RowCount()) + ' ';
        end;
        exit(Result.TrimEnd(' '));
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
        exit('SQRC-' + CellName);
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

    local procedure PrepareRow(var Row: Record "SQRC Row")
    begin
        Row.Cell := CopyStr(CellName, 1, MaxStrLen(Row.Cell));
        Row.Id := RowCount() + 1;
    end;

    local procedure RowCount(): Integer
    var
        Row: Record "SQRC Row";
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
            Line += 'cur=' + Relative(CurrentNumber(), Start) + ';'
        else
            Line += 'nostart;cur-seed=' + Relative(CurrentNumber(), Seed()) + ';';
    end;

    local procedure Note(StepName: Text; Value: BigInteger)
    var
        Start: BigInteger;
    begin
        if Log.SetStart(CellName, Value) then
            Line += 'seedoff=' + Relative(Value, Seed()) + ';';
        Log.HasStart(CellName, Start);
        Line += StepName + '=' + Relative(Value, Start) + ';';
    end;

    local procedure Relative(Value: BigInteger; Base: BigInteger): Text
    begin
        if Value >= Base then
            exit('S+' + Format(Value - Base));
        exit('S-' + Format(Base - Value));
    end;
}

codeunit 86584 "SQRC Setup"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    trigger OnRun()
    begin
        MakeAll();
        Commit();
    end;

    local procedure MakeAll()
    var
        Cell: Codeunit "SQRC Cell";
        Name: Text;
    begin
        foreach Name in Cell.AllCells() do
            Cell.Make(Name);
    end;

    [Test]
    procedure Setup_SequencesExist()
    var
        Cell: Codeunit "SQRC Cell";
        Observer: Codeunit "Probe Observer";
        Name: Text;
        Missing: Text;
    begin
        MakeAll();
        foreach Name in Cell.AllCells() do
            if not Cell.ExistsNow(Name) then
                Missing += Name + ' ';
        Observer.Observe('missing', Missing);
        Observer.Expect('missing', '');
        Observer.Verify();
    end;
}

codeunit 86585 "SQRC R1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('R1C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86586 "SQRC R2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('R2C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86587 "SQRC R3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('R3C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86588 "SQRC R4 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('R4C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86589 "SQRC R5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('R5C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(1)=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86590 "SQRC R6 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('R6C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(10)=S+0;cur=S+9; | b:cur=S+9;next=S+10; | c:cur=S+10;next=S+11; | z:cur=S+11;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86591 "SQRC R7 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('R7C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;range(3)=S+3;cur=S+5; | b:cur=S+5;next=S+6; | c:cur=S+6;next=S+7; | z:cur=S+7;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86592 "SQRC R8 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('R8C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;range(3)=S+1;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86593 "SQRC R9 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('R9C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86594 "SQRC R10 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('R10C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;range(3)=S+3; | c:cur=S+5;next=S+6; | z:cur=S+6;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86595 "SQRC R11 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('R11C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86596 "SQRC R12 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('R12C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86597 "SQRC T1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('T1C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86598 "SQRC T2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('T2C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86599 "SQRC P1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('P1C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86600 "SQRC P2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('P2C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86601 "SQRC P3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('P3C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86602 "SQRC P4 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('P4C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86603 "SQRC P5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('P5C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86604 "SQRC P6 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('P6C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86605 "SQRC P7 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('P7C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86606 "SQRC K1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('K1C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86607 "SQRC K2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('K2C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86608 "SQRC K3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('K3C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86609 "SQRC R1 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('R1F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86610 "SQRC R2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('R2F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86611 "SQRC R3 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('R3F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86612 "SQRC R4 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('R4F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86613 "SQRC R10 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('R10F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;range(3)=S+3; | c:cur=S+5;next=S+6; | z:cur=S+6;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86614 "SQRC R11 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('R11F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86615 "SQRC R12 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('R12F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86616 "SQRC T1 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('T1F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86617 "SQRC T2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('T2F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86618 "SQRC P1 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('P1F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86619 "SQRC P2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('P2F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86620 "SQRC P4 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('P4F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86621 "SQRC P5 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('P5F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86622 "SQRC P6 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('P6F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86623 "SQRC P7 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('P7F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86624 "SQRC K1 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('K1F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86625 "SQRC K2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('K2F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86626 "SQRC K3 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('K3F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86627 "SQRC T3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('T3C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86628 "SQRC T4 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('T4C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86629 "SQRC T5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('T5C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86630 "SQRC T6 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('T6C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86631 "SQRC T7 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('T7C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86632 "SQRC U1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('U1C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 86633 "SQRC U2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('U2C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;run=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 86634 "SQRC U3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('U3C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:run=Yes;seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 86635 "SQRC U4 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('U4C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;run=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 86636 "SQRC U5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('U5C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;tryrange(3)=S+0;run=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 86637 "SQRC T3 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('T3F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86638 "SQRC T4 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('T4F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;tryrange(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86649 "SQRC U6 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('U6C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 86650 "SQRC U7 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('U7C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 86651 "SQRC U8 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('U8C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 86652 "SQRC U9 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('U9C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Observe('rows', Cell.Rows());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;run=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 86653 "SQRC Cross"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    // Runs after every cell (the highest id): Current of every sequence relative to the seed, and the rows of its cell.
    [Test]
    procedure Z_Cross()
    var
        Cell: Codeunit "SQRC Cell";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Cell.Cross(Cell.FirstCells()));
        Observer.Expect('log', 'R1C=S+4/0 R2C=S+4/0 R3C=S+4/0 R4C=S+4/0 R5C=S+2/0 R6C=S+11/0 R7C=S+7/0 R8C=S+5/0 R9C=S+5/0 R10C=S+6/0 R11C=S+4/0 R12C=S+4/0 T1C=S+4/0 T2C=S+4/0 P1C=S+2/0 P2C=S+2/0 P3C=S+3/0 P4C=S+3/0 P5C=S+2/0 P6C=S+3/0 P7C=S+3/0 K1C=S+2/0 K2C=S+2/0 K3C=S+2/0 R1F=S+4/0 R2F=S+4/0 R3F=S+4/0 R4F=S+4/0 R10F=S+6/0 R11F=S+4/0 R12F=S+4/0 T1F=S+4/0 T2F=S+4/0 P1F=S+2/0 P2F=S+2/0 P4F=S+3/0 P5F=S+2/0 P6F=S+3/0 P7F=S+3/0 K1F=S+2/0 K2F=S+2/0 K3F=S+2/0');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Cross_T3ToU5()
    var
        Cell: Codeunit "SQRC Cell";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Cell.Cross(Cell.CellsT3ToU5()));
        Observer.Expect('log', 'T3C=S+4/0 T4C=S+4/0 T5C=S+4/0 T6C=S+4/0 T7C=S+4/0 U1C=S+4/0 U2C=S+4/0 U3C=S+4/0 U4C=S+4/0 U5C=S+4/0 T3F=S+4/0 T4F=S+4/0');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Cross_U6ToU9()
    var
        Cell: Codeunit "SQRC Cell";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Cell.Cross(Cell.CellsU6ToU9()));
        Observer.Expect('log', 'U6C=S+4/0 U7C=S+4/0 U8C=S+4/0 U9C=S+4/0');
        Observer.Verify();
    end;
}

// V and W: the codeunit of the guarded run. It does the steps of the cell; its own error is 'stop'.
codeunit 88666 "SQRC Draw Run"
{
    trigger OnRun()
    var
        Cell: Codeunit "SQRC Cell";
        Log: Codeunit "SQRC Log";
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
report 88667 "SQRC Quiet Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    trigger OnPreReport()
    var
        Log: Codeunit "SQRC Log";
    begin
        Log.Mark('report ran;');
    end;
}

// X and Y 3: the same report with a TransactionType of its own, so its run begins a transaction (TestTxModelReportRun.al).
report 88668 "SQRC Update Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;
    TransactionType = Update;

    trigger OnPreReport()
    var
        Log: Codeunit "SQRC Log";
    begin
        Log.Mark('report ran;');
    end;
}

// X and Y 4 to 8: an XMLport without a table.
xmlport 88669 "SQRC Quiet XmlPort"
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
        Log: Codeunit "SQRC Log";
    begin
        Log.Mark('xmlport ran;');
    end;
}

// X and Y 9, 10: a page that writes nothing.
page 88670 "SQRC Quiet Page"
{
    PageType = Card;
    ApplicationArea = All;
    Editable = false;

    trigger OnOpenPage()
    var
        Log: Codeunit "SQRC Log";
    begin
        Log.Mark('page opened;');
    end;
}

// X and Y 11: a page that inserts the row of test A, because a test with TransactionModel None cannot (TestWriteTxTestBoundary.al).
page 88671 "SQRC Writing Page"
{
    PageType = Card;
    ApplicationArea = All;
    Editable = false;

    trigger OnOpenPage()
    var
        Cell: Codeunit "SQRC Cell";
        Log: Codeunit "SQRC Log";
    begin
        Cell.OpenInRun(Log.Cell());
        Cell.InsertRow();
        Log.Mark('page opened;');
    end;
}

codeunit 88672 "SQRC V1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('V1C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;run=No:stop;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('V1C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88673 "SQRC V2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('V2C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;run=No:stop;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('V2C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88674 "SQRC V3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('V3C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;run=No:stop;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('V3C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88675 "SQRC V4 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('V4C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;run=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('V4C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88676 "SQRC V5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('V5C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;run=No:stop;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('V5C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 88677 "SQRC V6 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('V6C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;run=No:stop;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('V6C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88678 "SQRC W1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('W1C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;run=No:stop;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('W1C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88679 "SQRC W2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('W2C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;run=No:stop;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('W2C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88680 "SQRC W3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('W3C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;run=No:stop;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('W3C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88681 "SQRC W4 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('W4C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;run=Yes;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('W4C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88682 "SQRC W5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('W5C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;run=No:stop;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('W5C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 88683 "SQRC W6 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('W6C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;run=No:stop;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('W6C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88684 "SQRC V1 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('V1F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;run=No:stop;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('V1F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88685 "SQRC V2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('V2F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;run=No:stop;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('V2F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88686 "SQRC V3 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('V3F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;run=No:stop;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('V3F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88687 "SQRC V4 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('V4F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;run=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('V4F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88688 "SQRC V5 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('V5F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;run=No:stop;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('V5F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 88689 "SQRC V6 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('V6F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;run=No:stop;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('V6F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88690 "SQRC W1 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('W1F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;run=No:stop;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('W1F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88691 "SQRC W2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('W2F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;run=No:stop;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('W2F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88692 "SQRC W3 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('W3F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;run=No:stop;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('W3F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88693 "SQRC W4 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('W4F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;run=Yes;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('W4F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88694 "SQRC W5 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('W5F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;run=No:stop;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('W5F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 88695 "SQRC W6 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('W6F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;run=No:stop;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('W6F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88696 "SQRC X1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('X1C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;report ran;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('X1C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88697 "SQRC X2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('X2C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:report ran;seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('X2C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88698 "SQRC X3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('X3C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;report ran;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('X3C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88699 "SQRC X4 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('X4C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;xmlport ran;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('X4C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88700 "SQRC X5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('X5C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:xmlport ran;seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('X5C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88701 "SQRC X6 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('X6C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;xmlport ran;import=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('X6C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88702 "SQRC X7 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('X7C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;xmlport ran;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('X7C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88703 "SQRC X8 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('X8C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:xmlport ran;seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('X8C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88704 "SQRC X9 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    // Range(3), then a TestPage open and close.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('X9C', 'a');
        Cell.TakeRange(3);
        Cell.OpenAndClosePage();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('X9C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('X9C', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('X9C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;page opened;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('X9C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88705 "SQRC X10 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    // A TestPage open and close, then Range(3).
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('X10C', 'a');
        Cell.OpenAndClosePage();
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('X10C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('X10C', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('X10C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:page opened;seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('X10C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88706 "SQRC X11 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    // Range(3), then a TestPage open and close of a page that inserts the row of A, in a test with TransactionModel None.
    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure A_Draw()
    begin
        Cell.Open('X11C', 'a');
        Cell.TakeRange(3);
        Cell.OpenAndCloseWritingPage();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('X11C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('X11C', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('X11C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;page opened;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('X11C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88707 "SQRC Y1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Y1C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;report ran;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Y1C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88708 "SQRC Y2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Y2C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:report ran;seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Y2C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88709 "SQRC Y3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Y3C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;report ran;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Y3C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88710 "SQRC Y4 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Y4C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;xmlport ran;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Y4C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88711 "SQRC Y5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Y5C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:xmlport ran;seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Y5C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88712 "SQRC Y6 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Y6C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;xmlport ran;import=Yes;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Y6C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88713 "SQRC Y7 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Y7C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;xmlport ran;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Y7C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88714 "SQRC Y8 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Y8C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:xmlport ran;seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Y8C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88715 "SQRC Y9 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    // Next, then a TestPage open and close.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Y9C', 'a');
        Cell.TakeNext();
        Cell.OpenAndClosePage();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Y9C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Y9C', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Y9C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;page opened;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Y9C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88716 "SQRC Y10 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    // A TestPage open and close, then Next.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Y10C', 'a');
        Cell.OpenAndClosePage();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Y10C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Y10C', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Y10C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:page opened;seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Y10C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88717 "SQRC Y11 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    // Next, then a TestPage open and close of a page that inserts the row of A, in a test with TransactionModel None.
    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure A_Draw()
    begin
        Cell.Open('Y11C', 'a');
        Cell.TakeNext();
        Cell.OpenAndCloseWritingPage();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Y11C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Y11C', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Y11C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;page opened;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Y11C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88725 "SQRC X1 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('X1F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;report ran;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('X1F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88726 "SQRC X2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('X2F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:report ran;seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('X2F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88727 "SQRC X3 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('X3F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;report ran;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('X3F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88728 "SQRC X4 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('X4F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;xmlport ran;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('X4F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88729 "SQRC X5 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('X5F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:xmlport ran;seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('X5F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88730 "SQRC X6 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('X6F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;xmlport ran;import=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('X6F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88731 "SQRC X7 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('X7F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;xmlport ran;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('X7F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88732 "SQRC X8 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('X8F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:xmlport ran;seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('X8F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88733 "SQRC X9 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    // Range(3), then a TestPage open and close.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('X9F', 'a');
        Cell.TakeRange(3);
        Cell.OpenAndClosePage();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('X9F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('X9F', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('X9F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;page opened;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('X9F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88734 "SQRC X10 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    // A TestPage open and close, then Range(3).
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('X10F', 'a');
        Cell.OpenAndClosePage();
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('X10F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('X10F', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('X10F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:page opened;seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('X10F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88735 "SQRC X11 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    // Range(3), then a TestPage open and close of a page that inserts the row of A, in a test with TransactionModel None.
    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure A_Draw()
    begin
        Cell.Open('X11F', 'a');
        Cell.TakeRange(3);
        Cell.OpenAndCloseWritingPage();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('X11F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('X11F', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('X11F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;page opened;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('X11F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88736 "SQRC Y1 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Y1F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;report ran;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Y1F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88737 "SQRC Y2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Y2F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:report ran;seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Y2F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88738 "SQRC Y3 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Y3F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;report ran;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Y3F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88739 "SQRC Y4 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Y4F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;xmlport ran;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Y4F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88740 "SQRC Y5 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Y5F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:xmlport ran;seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Y5F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88741 "SQRC Y6 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Y6F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;xmlport ran;import=Yes;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Y6F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88742 "SQRC Y7 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Y7F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;xmlport ran;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Y7F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88743 "SQRC Y8 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Y8F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:xmlport ran;seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Y8F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88744 "SQRC Y9 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    // Next, then a TestPage open and close.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Y9F', 'a');
        Cell.TakeNext();
        Cell.OpenAndClosePage();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Y9F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Y9F', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Y9F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;page opened;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Y9F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88745 "SQRC Y10 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    // A TestPage open and close, then Next.
    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Y10F', 'a');
        Cell.OpenAndClosePage();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Y10F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Y10F', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Y10F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:page opened;seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Y10F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88746 "SQRC Y11 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    // Next, then a TestPage open and close of a page that inserts the row of A, in a test with TransactionModel None.
    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure A_Draw()
    begin
        Cell.Open('Y11F', 'a');
        Cell.TakeNext();
        Cell.OpenAndCloseWritingPage();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Y11F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Y11F', 'c');
    end;

    [Test]
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Y11F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;page opened;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Y11F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 88747 "SQRC Cross V To Y"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    // Runs after every V to Y cell: Current of their sequences relative to the seed, and the rows of each cell. At most 12 cells in
    // a test, so that a failure message shows all of them.
    [Test]
    procedure Z_Cross_V1ToV6_W1ToW6_C()
    begin
        CrossOf(1, 12, 'V1C=S+4/0 V2C=S+4/0 V3C=S+4/0 V4C=S+4/0 V5C=S+4/0 V6C=S+4/0 W1C=S+2/0 W2C=S+2/0 W3C=S+2/0 W4C=S+2/0 W5C=S+2/0 W6C=S+2/0');
    end;

    [Test]
    procedure Z_Cross_V1ToV6_W1ToW6_F()
    begin
        CrossOf(13, 12, 'V1F=S+4/0 V2F=S+4/0 V3F=S+4/0 V4F=S+4/0 V5F=S+4/0 V6F=S+4/0 W1F=S+2/0 W2F=S+2/0 W3F=S+2/0 W4F=S+2/0 W5F=S+2/0 W6F=S+2/0');
    end;

    [Test]
    procedure Z_Cross_X_C()
    begin
        CrossOf(25, 11, 'X1C=S+4/0 X2C=S+4/0 X3C=S+4/0 X4C=S+4/0 X5C=S+4/0 X6C=S+4/0 X7C=S+4/0 X8C=S+4/0 X9C=S+4/0 X10C=S+4/0 X11C=S+4/0');
    end;

    [Test]
    procedure Z_Cross_Y_C()
    begin
        CrossOf(36, 11, 'Y1C=S+2/0 Y2C=S+2/0 Y3C=S+2/0 Y4C=S+2/0 Y5C=S+2/0 Y6C=S+2/0 Y7C=S+2/0 Y8C=S+2/0 Y9C=S+2/0 Y10C=S+2/0 Y11C=S+2/0');
    end;

    [Test]
    procedure Z_Cross_X_F()
    begin
        CrossOf(47, 11, 'X1F=S+4/0 X2F=S+4/0 X3F=S+4/0 X4F=S+4/0 X5F=S+4/0 X6F=S+4/0 X7F=S+4/0 X8F=S+4/0 X9F=S+4/0 X10F=S+4/0 X11F=S+4/0');
    end;

    [Test]
    procedure Z_Cross_Y_F()
    begin
        CrossOf(58, 11, 'Y1F=S+2/0 Y2F=S+2/0 Y3F=S+2/0 Y4F=S+2/0 Y5F=S+2/0 Y6F=S+2/0 Y7F=S+2/0 Y8F=S+2/0 Y9F=S+2/0 Y10F=S+2/0 Y11F=S+2/0');
    end;

    local procedure CrossOf(First: Integer; HowMany: Integer; Expected: Text)
    var
        Cell: Codeunit "SQRC Cell";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Cell.Cross(Cell.CellsV1ToY11().GetRange(First, HowMany)));
        Observer.Expect('log', Expected);
        Observer.Verify();
    end;
}

// ------------------------------------------------------------------------------------------------------------------------------------
// The Q cells (AL Runner PR 10827): shapes of Range, Next and commits that none of the cells above has. They have the same helpers, the same
//   readings and the same witness rows as the cells above, and both kinds of sequence (C and F).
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
// Measured: Q1 to Q22 and "SQRC Cross Q" on 28.5 and 29.0 (CI runs 49343992902 and 49366535411) and on 27.5 (CI run 49366535411). No draw
//   is undone on any version, and no prediction changed.
//   Under Function isolation (28.5 and 29.0) every test end rolls the rows back. Under Codeunit isolation (27.5) the rows stay between the
//   tests. Both are as in the cells above, so the 27.5 reading is no Function-isolation reading here either.
// Rows: a=1 b=0 c=0 z=0 where test A writes one row and every test end rolls back. A has a second row in the cells with a run or an event
//   that inserts one. In Q13 the rows of B are counted at its end.
// Not measured: the Q cells with another number of draws, or with an unguarded run where they have a guarded one (Q23 to Q28
//   below have larger numbers, U1 and Q29 have an unguarded run after a Range); a commit of a run inside
//   an event subscriber; OnRun with an isolated event, a report or an XMLport; a Range after the report or the import (X3 and X6 have the
//   Range before it).
// Object ids 89442-89489. "SQRC Q Setup" (89442) makes the sequences, "SQRC Cross Q" (89489) runs last.
// ------------------------------------------------------------------------------------------------------------------------------------

// Makes the sequences of the Q cells, as "SQRC Setup" does for the older cells.
codeunit 89442 "SQRC Q Setup"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    trigger OnRun()
    begin
        MakeAll();
        Commit();
    end;

    procedure AllCells() Names: List of [Text]
    begin
        Names.AddRange('Q1C', 'Q2C', 'Q3C', 'Q4C', 'Q5C', 'Q6C', 'Q7C', 'Q8C', 'Q9C', 'Q10C', 'Q11C');
        Names.AddRange('Q12C', 'Q13C', 'Q14C', 'Q15C', 'Q16C', 'Q17C', 'Q18C', 'Q19C', 'Q20C', 'Q21C', 'Q22C');
        Names.AddRange('Q1F', 'Q2F', 'Q3F', 'Q4F', 'Q5F', 'Q6F', 'Q7F', 'Q8F', 'Q9F', 'Q10F', 'Q11F');
        Names.AddRange('Q12F', 'Q13F', 'Q14F', 'Q15F', 'Q16F', 'Q17F', 'Q18F', 'Q19F', 'Q20F', 'Q21F', 'Q22F');
    end;

    local procedure MakeAll()
    var
        Cell: Codeunit "SQRC Cell";
        Name: Text;
    begin
        foreach Name in AllCells() do
            Cell.Make(Name);
    end;

    [Test]
    procedure Setup_SequencesExist()
    var
        Cell: Codeunit "SQRC Cell";
        Observer: Codeunit "Probe Observer";
        Name: Text;
        Missing: Text;
    begin
        MakeAll();
        foreach Name in AllCells() do
            if not Cell.ExistsNow(Name) then
                Missing += Name + ' ';
        Observer.Observe('missing', Missing);
        Observer.Expect('missing', '');
        Observer.Verify();
    end;
}

// The isolated event of Q12, and its subscriber: it inserts one row and calls Commit().
codeunit 89443 "SQRC Q Events"
{
    [IntegrationEvent(false, false, true)]
    procedure OnIsolatedCommit(CellName: Code[10]; Id: Integer)
    begin
    end;
}

codeunit 89444 "SQRC Q Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"SQRC Q Events", 'OnIsolatedCommit', '', false, false)]
    local procedure InsertRowAndCommit(CellName: Code[10]; Id: Integer)
    var
        Row: Record "SQRC Row";
    begin
        Row.Cell := CellName;
        Row.Id := Id;
        Row.Insert();
        Commit();
    end;
}

codeunit 89445 "SQRC Q1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q1C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;range(3)=S+3;cur=S+5; | b:cur=S+5;next=S+6; | c:cur=S+6;next=S+7; | z:cur=S+7;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q1C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 89446 "SQRC Q2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q2C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q2C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 89447 "SQRC Q3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q3C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q3C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 89448 "SQRC Q4 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q4C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q4C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 89449 "SQRC Q5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q5C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q5C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 89450 "SQRC Q6 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q6C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q6C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 89451 "SQRC Q7 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q7C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q7C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 89452 "SQRC Q8 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q8C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q8C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 89453 "SQRC Q9 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q9C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;report ran;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q9C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 89454 "SQRC Q10 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q10C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:report ran;seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q10C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 89455 "SQRC Q11 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q11C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:xmlport ran;import=Yes;seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q11C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 89456 "SQRC Q12 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    // An isolated event whose subscriber inserts a row and runs Commit(), then Next.
    [Test]
    procedure A_Draw()
    var
        Events: Codeunit "SQRC Q Events";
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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q12C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q12C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 89457 "SQRC Q13 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q13C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;cur=S+0; | b:run=Yes;next=S+1;cur=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q13C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=2 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=3 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 89458 "SQRC Q14 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q14C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:run=Yes;seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q14C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 89459 "SQRC Q15 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";
        Log: Codeunit "SQRC Log";

    // The guarded run inserts a row that the rows of the cell do not count: its cell is 'Q15C-O'.
    trigger OnRun()
    var
        Row: Record "SQRC Row";
    begin
        Row.SetRange(Cell, 'Q15C-O');
        Row.Id := Row.Count() + 1;
        Row.Cell := 'Q15C-O';
        Log.StartMarks('Q15C', '');
        if Codeunit.Run(Codeunit::"SQRC Row Writer", Row) then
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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q15C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'onrun:run=Yes; | a:seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q15C'));
#if BC28PLUS
        Observer.Expect('rows', 'onrun a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'onrun a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 89460 "SQRC Q16 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q16C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;run=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q16C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 89461 "SQRC Q17 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q17C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:run=Yes;seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q17C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 89462 "SQRC Q18 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q18C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;run=Yes;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q18C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 89463 "SQRC Q19 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q19C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:run=Yes;seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q19C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 89464 "SQRC Q20 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q20C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;run=Yes;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q20C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 89465 "SQRC Q21 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q21C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;run=Yes;range(3)=S+3;cur=S+5; | b:cur=S+5;next=S+6; | c:cur=S+6;next=S+7; | z:cur=S+7;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q21C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 89466 "SQRC Q22 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q22C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;run=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q22C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 89467 "SQRC Q1 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q1F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;range(3)=S+3;cur=S+5; | b:cur=S+5;next=S+6; | c:cur=S+6;next=S+7; | z:cur=S+7;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q1F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 89468 "SQRC Q2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q2F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q2F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 89469 "SQRC Q3 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q3F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q3F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 89470 "SQRC Q4 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q4F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q4F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 89471 "SQRC Q5 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q5F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q5F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 89472 "SQRC Q6 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q6F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q6F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 89473 "SQRC Q7 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q7F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q7F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 89474 "SQRC Q8 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q8F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q8F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 89475 "SQRC Q9 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q9F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;report ran;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q9F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 89476 "SQRC Q10 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q10F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:report ran;seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q10F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 89477 "SQRC Q11 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q11F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:xmlport ran;import=Yes;seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q11F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 89478 "SQRC Q12 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

    // An isolated event whose subscriber inserts a row and runs Commit(), then Next.
    [Test]
    procedure A_Draw()
    var
        Events: Codeunit "SQRC Q Events";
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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q12F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q12F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 89479 "SQRC Q13 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q13F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;cur=S+0; | b:run=Yes;next=S+1;cur=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q13F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=2 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=3 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 89480 "SQRC Q14 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q14F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:run=Yes;seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q14F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 89481 "SQRC Q15 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";
        Log: Codeunit "SQRC Log";

    // The guarded run inserts a row that the rows of the cell do not count: its cell is 'Q15F-O'.
    trigger OnRun()
    var
        Row: Record "SQRC Row";
    begin
        Row.SetRange(Cell, 'Q15F-O');
        Row.Id := Row.Count() + 1;
        Row.Cell := 'Q15F-O';
        Log.StartMarks('Q15F', '');
        if Codeunit.Run(Codeunit::"SQRC Row Writer", Row) then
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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q15F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'onrun:run=Yes; | a:seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q15F'));
#if BC28PLUS
        Observer.Expect('rows', 'onrun a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'onrun a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 89482 "SQRC Q16 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q16F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;run=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q16F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 89483 "SQRC Q17 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q17F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:run=Yes;seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q17F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 89484 "SQRC Q18 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q18F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;run=Yes;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q18F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 89485 "SQRC Q19 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q19F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:run=Yes;seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q19F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 89486 "SQRC Q20 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q20F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;run=Yes;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q20F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 89487 "SQRC Q21 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q21F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;run=Yes;range(3)=S+3;cur=S+5; | b:cur=S+5;next=S+6; | c:cur=S+6;next=S+7; | z:cur=S+7;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q21F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 89488 "SQRC Q22 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q22F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;run=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q22F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

// Runs after every Q cell: Current of their sequences relative to the seed, and the rows of each cell.
codeunit 89489 "SQRC Cross Q"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    [Test]
    procedure Z_Cross_Q1ToQ11_C()
    begin
        CrossOf(1, 'Q1C=S+7/0 Q2C=S+4/0 Q3C=S+4/0 Q4C=S+2/0 Q5C=S+4/0 Q6C=S+2/0 Q7C=S+4/0 Q8C=S+4/0 Q9C=S+2/0 Q10C=S+2/0 Q11C=S+2/0');
    end;

    [Test]
    procedure Z_Cross_Q12ToQ22_C()
    begin
        CrossOf(12, 'Q12C=S+2/0 Q13C=S+2/0 Q14C=S+2/0 Q15C=S+2/0 Q16C=S+4/0 Q17C=S+4/0 Q18C=S+2/0 Q19C=S+2/0 Q20C=S+3/0 Q21C=S+7/0 Q22C=S+4/0');
    end;

    [Test]
    procedure Z_Cross_Q1ToQ11_F()
    begin
        CrossOf(23, 'Q1F=S+7/0 Q2F=S+4/0 Q3F=S+4/0 Q4F=S+2/0 Q5F=S+4/0 Q6F=S+2/0 Q7F=S+4/0 Q8F=S+4/0 Q9F=S+2/0 Q10F=S+2/0 Q11F=S+2/0');
    end;

    [Test]
    procedure Z_Cross_Q12ToQ22_F()
    begin
        CrossOf(34, 'Q12F=S+2/0 Q13F=S+2/0 Q14F=S+2/0 Q15F=S+2/0 Q16F=S+4/0 Q17F=S+4/0 Q18F=S+2/0 Q19F=S+2/0 Q20F=S+3/0 Q21F=S+7/0 Q22F=S+4/0');
    end;

    local procedure CrossOf(First: Integer; Expected: Text)
    var
        Cell: Codeunit "SQRC Cell";
        Setup: Codeunit "SQRC Q Setup";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Cell.Cross(Setup.AllCells().GetRange(First, 11)));
        Observer.Expect('log', Expected);
        Observer.Verify();
    end;
}

// ------------------------------------------------------------------------------------------------------------------------------------
// The cells Q23 to Q30 (AL Runner PR 10827): larger numbers of commits, tests and draws than in the cells above, and two shapes that they do
//   not have. They have the same helpers, the same readings and the same witness rows, and both kinds of sequence (C and F).
//   - Many commits beside one draw, in the first test: Q23 Commit() twenty times, Range(3). Q24 Commit() twenty times, Next. Q25 Range(3),
//     Commit() twenty times.
//   - Many tests that draw: Q26 ten tests, each with a Range(3). Q27 ten tests, each with Commit(), Next. They are 't1' to 't10' in the log,
//     and B, C and Z come after them. Each of the ten first reads the rows and Current, so that an undone draw shows at the test where it
//     happens. In Q27 that reading is before the Commit(), so nothing stands between the Commit() and the Next.
//   - Many draws in one test: Q28 Range(3) and Next in turn, 25 times each, so 50 draws and 100 numbers.
//   - Q29, in the second test, after an empty test: Range(3), an unguarded run of a codeunit that inserts a row.
//   - Q30 Range(3), then two runs of the report with TransactionType = Update.
// Measured: Q23 to Q30 and "SQRC Cross Q 2" on 27.5, 28.5 and 29.0 (CI run 49399299805). No draw is undone on any version, and no
//   prediction changed. Every test end rolls the rows back under Function isolation (28.5 and 29.0). The 27.5 reading is one of Codeunit
//   isolation, as in the cells above.
// Rows: as above, with a second row of A in Q29. In Q26 and Q27 the rows are counted at the start of each test, so under Function isolation
//   every count is 0. Under Codeunit isolation (27.5) they count up from t1=0 to z=12.
// Values: 'nostart;cur-seed=S+0' in 't1' of Q26 and Q27 is Current before the first draw, relative to the seed: nothing was drawn yet.
//   The numbers of Q26, Q27 and Q28 are compared in parts, one test for each, so that each failure message shows its whole text.
// Not measured: more than 20 commits, 10 tests or 50 draws; Q30 in the second test (U1 is Q29 in the first test).
// Object ids 89501-89518. "SQRC Q Setup 2" (89501) makes the sequences, "SQRC Cross Q 2" (89518) runs last.
// ------------------------------------------------------------------------------------------------------------------------------------

// Makes the sequences of Q23 to Q30, as "SQRC Q Setup" does for Q1 to Q22.
codeunit 89501 "SQRC Q Setup 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    trigger OnRun()
    begin
        MakeAll();
        Commit();
    end;

    procedure AllCells() Names: List of [Text]
    begin
        Names.AddRange('Q23C', 'Q24C', 'Q25C', 'Q26C', 'Q27C', 'Q28C', 'Q29C', 'Q30C');
        Names.AddRange('Q23F', 'Q24F', 'Q25F', 'Q26F', 'Q27F', 'Q28F', 'Q29F', 'Q30F');
    end;

    local procedure MakeAll()
    var
        Cell: Codeunit "SQRC Cell";
        Name: Text;
    begin
        foreach Name in AllCells() do
            Cell.Make(Name);
    end;

    [Test]
    procedure Setup_SequencesExist()
    var
        Cell: Codeunit "SQRC Cell";
        Observer: Codeunit "Probe Observer";
        Name: Text;
        Missing: Text;
    begin
        MakeAll();
        foreach Name in AllCells() do
            if not Cell.ExistsNow(Name) then
                Missing += Name + ' ';
        Observer.Observe('missing', Missing);
        Observer.Expect('missing', '');
        Observer.Verify();
    end;
}

codeunit 89502 "SQRC Q23 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q23C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q23C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 89503 "SQRC Q24 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q24C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q24C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 89504 "SQRC Q25 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q25C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q25C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 89505 "SQRC Q26 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q26C');
        Observer.Observe('numbers', Cell.NumbersPart('Q26C', 1, 14));
        Observer.Expect('numbers', 't1:nostart;cur-seed=S+0;seedoff=S+0;range(3)=S+0; | t2:cur=S+2;range(3)=S+3; | t3:cur=S+5;range(3)=S+6; | t4:cur=S+8;range(3)=S+9; | t5:cur=S+11;range(3)=S+12; | t6:cur=S+14;range(3)=S+15;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Numbers_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('numbers', Cell.NumbersPart('Q26C', 15, 100));
        Observer.Expect('numbers', ' | t7:cur=S+17;range(3)=S+18; | t8:cur=S+20;range(3)=S+21; | t9:cur=S+23;range(3)=S+24; | t10:cur=S+26;range(3)=S+27; | b:cur=S+29;next=S+30; | c:cur=S+30;next=S+31; | z:cur=S+31;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q26C'));
#if BC28PLUS
        Observer.Expect('rows', 't1=0 t2=0 t3=0 t4=0 t5=0 t6=0 t7=0 t8=0 t9=0 t10=0 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 't1=0 t2=1 t3=2 t4=3 t5=4 t6=5 t7=6 t8=7 t9=8 t10=9 b=10 c=11 z=12');
#endif
        Observer.Verify();
    end;
}

codeunit 89506 "SQRC Q27 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q27C');
        Observer.Observe('numbers', Cell.NumbersPart('Q27C', 1, 14));
        Observer.Expect('numbers', 't1:nostart;cur-seed=S+0;seedoff=S+0;next=S+0; | t2:cur=S+0;next=S+1; | t3:cur=S+1;next=S+2; | t4:cur=S+2;next=S+3; | t5:cur=S+3;next=S+4; | t6:cur=S+4;next=S+5;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Numbers_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('numbers', Cell.NumbersPart('Q27C', 15, 100));
        Observer.Expect('numbers', ' | t7:cur=S+5;next=S+6; | t8:cur=S+6;next=S+7; | t9:cur=S+7;next=S+8; | t10:cur=S+8;next=S+9; | b:cur=S+9;next=S+10; | c:cur=S+10;next=S+11; | z:cur=S+11;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q27C'));
#if BC28PLUS
        Observer.Expect('rows', 't1=0 t2=0 t3=0 t4=0 t5=0 t6=0 t7=0 t8=0 t9=0 t10=0 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 't1=0 t2=1 t3=2 t4=3 t5=4 t6=5 t7=6 t8=7 t9=8 t10=9 b=10 c=11 z=12');
#endif
        Observer.Verify();
    end;
}

codeunit 89507 "SQRC Q28 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q28C');
        Observer.Observe('numbers', Cell.NumbersPart('Q28C', 1, 21));
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;next=S+3;range(3)=S+4;next=S+7;range(3)=S+8;next=S+11;range(3)=S+12;next=S+15;range(3)=S+16;next=S+19;range(3)=S+20;next=S+23;range(3)=S+24;next=S+27;range(3)=S+28;next=S+31;range(3)=S+32;next=S+35;range(3)=S+36;next=S+39;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Numbers_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('numbers', Cell.NumbersPart('Q28C', 22, 20));
        Observer.Expect('numbers', 'range(3)=S+40;next=S+43;range(3)=S+44;next=S+47;range(3)=S+48;next=S+51;range(3)=S+52;next=S+55;range(3)=S+56;next=S+59;range(3)=S+60;next=S+63;range(3)=S+64;next=S+67;range(3)=S+68;next=S+71;range(3)=S+72;next=S+75;range(3)=S+76;next=S+79;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Numbers_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('numbers', Cell.NumbersPart('Q28C', 42, 100));
        Observer.Expect('numbers', 'range(3)=S+80;next=S+83;range(3)=S+84;next=S+87;range(3)=S+88;next=S+91;range(3)=S+92;next=S+95;range(3)=S+96;next=S+99;cur=S+99; | b:cur=S+99;next=S+100; | c:cur=S+100;next=S+101; | z:cur=S+101;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q28C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 89508 "SQRC Q29 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q29C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q29C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 89509 "SQRC Q30 C"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q30C');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;report ran;report ran;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q30C'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 89510 "SQRC Q23 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q23F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q23F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 89511 "SQRC Q24 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q24F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q24F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 89512 "SQRC Q25 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q25F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q25F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 89513 "SQRC Q26 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q26F');
        Observer.Observe('numbers', Cell.NumbersPart('Q26F', 1, 14));
        Observer.Expect('numbers', 't1:nostart;cur-seed=S+0;seedoff=S+0;range(3)=S+0; | t2:cur=S+2;range(3)=S+3; | t3:cur=S+5;range(3)=S+6; | t4:cur=S+8;range(3)=S+9; | t5:cur=S+11;range(3)=S+12; | t6:cur=S+14;range(3)=S+15;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Numbers_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('numbers', Cell.NumbersPart('Q26F', 15, 100));
        Observer.Expect('numbers', ' | t7:cur=S+17;range(3)=S+18; | t8:cur=S+20;range(3)=S+21; | t9:cur=S+23;range(3)=S+24; | t10:cur=S+26;range(3)=S+27; | b:cur=S+29;next=S+30; | c:cur=S+30;next=S+31; | z:cur=S+31;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q26F'));
#if BC28PLUS
        Observer.Expect('rows', 't1=0 t2=0 t3=0 t4=0 t5=0 t6=0 t7=0 t8=0 t9=0 t10=0 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 't1=0 t2=1 t3=2 t4=3 t5=4 t6=5 t7=6 t8=7 t9=8 t10=9 b=10 c=11 z=12');
#endif
        Observer.Verify();
    end;
}

codeunit 89514 "SQRC Q27 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q27F');
        Observer.Observe('numbers', Cell.NumbersPart('Q27F', 1, 14));
        Observer.Expect('numbers', 't1:nostart;cur-seed=S+0;seedoff=S+0;next=S+0; | t2:cur=S+0;next=S+1; | t3:cur=S+1;next=S+2; | t4:cur=S+2;next=S+3; | t5:cur=S+3;next=S+4; | t6:cur=S+4;next=S+5;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Numbers_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('numbers', Cell.NumbersPart('Q27F', 15, 100));
        Observer.Expect('numbers', ' | t7:cur=S+5;next=S+6; | t8:cur=S+6;next=S+7; | t9:cur=S+7;next=S+8; | t10:cur=S+8;next=S+9; | b:cur=S+9;next=S+10; | c:cur=S+10;next=S+11; | z:cur=S+11;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q27F'));
#if BC28PLUS
        Observer.Expect('rows', 't1=0 t2=0 t3=0 t4=0 t5=0 t6=0 t7=0 t8=0 t9=0 t10=0 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 't1=0 t2=1 t3=2 t4=3 t5=4 t6=5 t7=6 t8=7 t9=8 t10=9 b=10 c=11 z=12');
#endif
        Observer.Verify();
    end;
}

codeunit 89515 "SQRC Q28 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q28F');
        Observer.Observe('numbers', Cell.NumbersPart('Q28F', 1, 21));
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;next=S+3;range(3)=S+4;next=S+7;range(3)=S+8;next=S+11;range(3)=S+12;next=S+15;range(3)=S+16;next=S+19;range(3)=S+20;next=S+23;range(3)=S+24;next=S+27;range(3)=S+28;next=S+31;range(3)=S+32;next=S+35;range(3)=S+36;next=S+39;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Numbers_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('numbers', Cell.NumbersPart('Q28F', 22, 20));
        Observer.Expect('numbers', 'range(3)=S+40;next=S+43;range(3)=S+44;next=S+47;range(3)=S+48;next=S+51;range(3)=S+52;next=S+55;range(3)=S+56;next=S+59;range(3)=S+60;next=S+63;range(3)=S+64;next=S+67;range(3)=S+68;next=S+71;range(3)=S+72;next=S+75;range(3)=S+76;next=S+79;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Numbers_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('numbers', Cell.NumbersPart('Q28F', 42, 100));
        Observer.Expect('numbers', 'range(3)=S+80;next=S+83;range(3)=S+84;next=S+87;range(3)=S+88;next=S+91;range(3)=S+92;next=S+95;range(3)=S+96;next=S+99;cur=S+99; | b:cur=S+99;next=S+100; | c:cur=S+100;next=S+101; | z:cur=S+101;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q28F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

codeunit 89516 "SQRC Q29 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q29F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q29F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=2 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=2 b=2 c=3 z=4');
#endif
        Observer.Verify();
    end;
}

codeunit 89517 "SQRC Q30 F"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQRC Cell";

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
    procedure Z_Numbers()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.CloseCell('Q30F');
        Observer.Observe('numbers', Cell.Numbers());
        Observer.Expect('numbers', 'a:seedoff=S+0;range(3)=S+0;report ran;report ran;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4;');
        Observer.Verify();
    end;

    [Test]
    procedure Z_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('rows', Cell.RowsOf('Q30F'));
#if BC28PLUS
        Observer.Expect('rows', 'a=1 b=0 c=0 z=0');
#else
        Observer.Expect('rows', 'a=1 b=1 c=2 z=3');
#endif
        Observer.Verify();
    end;
}

// Runs after Q23 to Q30: Current of their sequences relative to the seed, and the rows of each cell.
codeunit 89518 "SQRC Cross Q 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    [Test]
    procedure Z_Cross_Q23ToQ30_C()
    begin
        CrossOf(1, 'Q23C=S+4/0 Q24C=S+2/0 Q25C=S+4/0 Q26C=S+31/0 Q27C=S+11/0 Q28C=S+101/0 Q29C=S+4/0 Q30C=S+4/0');
    end;

    [Test]
    procedure Z_Cross_Q23ToQ30_F()
    begin
        CrossOf(9, 'Q23F=S+4/0 Q24F=S+2/0 Q25F=S+4/0 Q26F=S+31/0 Q27F=S+11/0 Q28F=S+101/0 Q29F=S+4/0 Q30F=S+4/0');
    end;

    local procedure CrossOf(First: Integer; Expected: Text)
    var
        Cell: Codeunit "SQRC Cell";
        Setup: Codeunit "SQRC Q Setup 2";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('log', Cell.Cross(Setup.AllCells().GetRange(First, 8)));
        Observer.Expect('log', Expected);
        Observer.Verify();
    end;
}
