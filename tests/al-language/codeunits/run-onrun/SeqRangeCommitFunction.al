// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-range-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-requiredtestisolation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (AL Runner issue 10628): what the later tests of a test codeunit read from a number sequence after an earlier test took a
//   Range, or ran AL Commit() before, between or after its Next calls, under Function isolation. SeqCompanyRange.al (this folder) asks
//   the Range cells under Codeunit isolation; SeqCompanyBoundaryFunction.al has one Next with one commit kind before or after it.
// Observe round: the Z tests end with Observer.Finish() and fail on purpose; the next commit asserts the readings.
//
// Shape of a cell: one test codeunit "SQRC <cell> <C|F>".
//   - C = a company-specific sequence (the overloads without CompanySpecific), F = CompanySpecific = false. Seed 100, increment 1. The
//     F kind leaves out R5 to R9 and P3.
//   - "SQRC Setup" (86584) makes every sequence with RequiredTestIsolation = Disabled and commits, so it exists before the codeunit of
//     the cell begins (the way of "SQFI Setup F" in SeqCompanyBoundaryFunction.al).
//   - Test A does the steps of the cell. Tests B and C each read the rows, Exists and Current, then take one Next (R10: B takes a
//     Range). Z reads the same without a Next and reports the log. In R4, R11, R12, T2, P5, P6, P7 and K2 an empty test runs before A.
//   - Witness: A, B and C each insert one row right after their last draw, so a Commit() at the end of A commits A's row too. rows =
//     the rows of the cell at the start of the test (in A: at its end). rows=0 in B, C and Z shows that the end of the test before it
//     rolled back; a later test that counts rows was not run under Function isolation.
// Cells, test A:
//   - Range: R1 Range(3). R2 Range(3), Commit(). R3 Commit(), Range(3). R4 as R1 in the second test. R5 Range(1). R6 Range(10). R7 two
//     Ranges of 3. R8 Next, Range(3). R9 Range(3), Next. R10 Range(3) in A and in B. R11 as R3 in the second test. R12 as R2 in the
//     second test. T1 Range(3) through a TryFunction. T2 as T1 in the second test.
//   - Commit() and Next: P1 Commit() twice, Next. P2 Commit(), Next, Commit(). P3 Next, Commit(), Next. P4 Commit(), Next, Commit(), Next,
//     Commit(). P5 Commit(), Next in the second test. P6 as P4 in the second test. P7 Commit() five times, Next twice, in the second test.
//   - Controls: K1 Next, Commit(). K2 as K1 in the second test. K3 Commit(), Next.
//   "SQRC Cross" (86627) reads every sequence and the rows again in the last codeunit.
// Which isolation each CI leg gives these codeunits:
//   - 28.5 and 29.0: Function. A test codeunit with TestPermissions = Disabled, no [HandlerFunctions] and no asserterror runs through
//     the service tier's TestRunnerHub, which takes the isolation from RequiredTestIsolation.
//   - 27.5: Codeunit. It has no TestRunnerHub, so the codeunits run under 130450 (TestIsolation = Codeunit), which takes no account of
//     RequiredTestIsolation. A 27.5 reading of this file is never a Function-isolation reading.
//   - SeqCompanyBoundaryFunction.al asserts under BC28PLUS that the hub applies Function isolation in this CI: the row that test A
//     commits is gone in the later tests (b:rows=0, c:rows=0), and on 27.5 it is there (rows=1). Codeunits 83511 "SQFI F CM C A", 83513
//     "SQFI F CM F A", 83800 "SQFI F CM C P" and 83801 "SQFI F CM F P". RqIsolationModes.al (88500-88515) shows it for its own rows.
// Values: S = the first number the cell drew, every later number relative to it (S+3). seedoff = S relative to the seed 100; another
//   value than S+0 means that the sequence was used before, for example by a repeated run. range(3) = the first number of the block;
//   next = the number Next returned; cur = Current. 'missing' = the sequence does not exist, and then no draw and no read is made.
// Not measured: other commit kinds before or after a Range (a guarded Codeunit.Run, an isolated event); a Range through a TryFunction
//   with a Commit(); a test that fails; Restart, Delete and Insert in a test; IsolatedStorage; a sequence made in a test or in OnRun.
// Object ids 86581-86627.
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
        Starts: Dictionary of [Text, BigInteger];

    procedure Add(CellName: Text; Line: Text)
    var
        Old: Text;
    begin
        if Lines.Get(CellName, Old) then
            Lines.Set(CellName, Old + ' | ' + Line)
        else
            Lines.Add(CellName, Line);
    end;

    procedure Get(CellName: Text): Text
    var
        Old: Text;
    begin
        if Lines.Get(CellName, Old) then
            exit(Old);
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

// The steps of the cells. The sequence of cell R1C is 'SQRC-R1C'; the last letter is its kind (C or F).
codeunit 86583 "SQRC Cell"
{
    var
        Log: Codeunit "SQRC Log";
        CellName: Text;
        Line: Text;
        SequenceExists: Boolean;

    procedure AllCells() Names: List of [Text]
    begin
        Names.AddRange('R1C', 'R2C', 'R3C', 'R4C', 'R5C', 'R6C', 'R7C', 'R8C', 'R9C', 'R10C', 'R11C', 'R12C', 'T1C', 'T2C', 'P1C');
        Names.AddRange('P2C', 'P3C', 'P4C', 'P5C', 'P6C', 'P7C', 'K1C', 'K2C', 'K3C', 'R1F', 'R2F', 'R3F', 'R4F', 'R10F', 'R11F');
        Names.AddRange('R12F', 'T1F', 'T2F', 'P1F', 'P2F', 'P4F', 'P5F', 'P6F', 'P7F', 'K1F', 'K2F', 'K3F');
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
    procedure Open(NewCellName: Text; TestName: Text)
    begin
        Use(NewCellName);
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
        Row.Cell := CopyStr(CellName, 1, MaxStrLen(Row.Cell));
        Row.Id := RowCount() + 1;
        Row.Insert();
    end;

    // The end of test A: Current and the rows after the steps.
    procedure CloseDraw()
    begin
        ReadState();
        Log.Add(CellName, Line);
    end;

    procedure ReadThenNext(NewCellName: Text; TestName: Text)
    begin
        Open(NewCellName, TestName);
        ReadState();
        TakeNext();
        InsertRow();
        Log.Add(CellName, Line);
    end;

    procedure ReadThenRange(NewCellName: Text; TestName: Text; "Count": Integer)
    begin
        Open(NewCellName, TestName);
        ReadState();
        TakeRange("Count");
        InsertRow();
        Log.Add(CellName, Line);
    end;

    // Test Z: the state after test C, then the log of the cell.
    procedure Report(NewCellName: Text): Text
    begin
        Open(NewCellName, 'z');
        ReadState();
        Log.Add(CellName, Line);
        exit(Log.Get(CellName));
    end;

    procedure Cross(): Text
    var
        Name: Text;
        Result: Text;
    begin
        foreach Name in AllCells() do begin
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
        Line += 'rows=' + Format(RowCount()) + ';';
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

    // Asserts already in the observe round: a failing test rolls back, and the cells need these sequences.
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
        Observer.Observe('log', Cell.Report('R1C'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('R2C'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('R3C'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('R4C'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('R5C'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('R6C'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('R7C'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('R8C'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('R9C'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('R10C'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('R11C'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('R12C'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('T1C'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('T2C'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('P1C'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('P2C'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('P3C'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('P4C'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('P5C'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('P6C'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('P7C'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('K1C'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('K2C'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('K3C'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('R1F'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('R2F'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('R3F'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('R4F'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('R10F'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('R11F'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('R12F'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('T1F'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('T2F'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('P1F'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('P2F'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('P4F'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('P5F'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('P6F'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('P7F'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('K1F'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('K2F'));
        Observer.Finish();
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
        Observer.Observe('log', Cell.Report('K3F'));
        Observer.Finish();
    end;
}

codeunit 86627 "SQRC Cross"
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
        Observer.Observe('log', Cell.Cross());
        Observer.Finish();
    end;
}
