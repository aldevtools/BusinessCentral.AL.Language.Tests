// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-range-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-requiredtestisolation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (AL Runner issue 10628): what the later tests of a test codeunit read from a number sequence after an earlier test took a
//   Range, or ran AL Commit() before, between or after its Next calls, under Function isolation. SeqCompanyRange.al (this folder) asks
//   the Range cells under Codeunit isolation; SeqCompanyBoundaryFunction.al has one Next with one commit kind before or after it.
//
// Shape of a cell: one test codeunit "SQRC <cell> <C|F>".
//   - C = a company-specific sequence (the overloads without CompanySpecific), F = CompanySpecific = false. Seed 100, increment 1. The
//     F kind leaves out R5 to R9, P3, T5 to T7 and the U cells.
//   - "SQRC Setup" (86584) makes every sequence with RequiredTestIsolation = Disabled and commits, so it exists before the codeunit of
//     the cell begins (the way of "SQFI Setup F" in SeqCompanyBoundaryFunction.al).
//   - Test A does the steps of the cell. Tests B and C each read the rows, Exists and Current, then take one Next (R10: B takes a
//     Range). Z reads the same without a Next and reports. "2nd" below: an empty test runs before A.
//   - Witness: A, B and C each insert one row right after their last draw, so a Commit() at the end of A commits A's row too. The report
//     has two observations: 'numbers', and 'rows' = the rows of the cell at the start of B, C and Z and at the end of A. When the end of
//     every test rolls back, they are a=1 b=0 c=0 z=0. When nothing is rolled back between the tests, they are a=1 b=1 c=2 z=3.
//     In U1 to U8 the codeunit that is run, or the subscriber, inserts a row and A inserts its own after the last step, so A ends with
//     two rows: a=2 b=0 c=0 z=0 when every test end rolls back, a=2 b=2 c=3 z=4 when nothing is rolled back.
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
//   "SQRC Cross" (86653) reads every sequence and the rows again in the last codeunit.
// Measured on 27.5, 28.5 and 29.0 (CI run 49188670447: R1 to R12, T1, T2, P1 to P7, K1 to K3; CI run 49191734703: T3 to T7, U1 to U5):
//   - The numbers are the same on every version, so under Function and under Codeunit isolation, and for both kinds of sequence. No
//     Range and no Next is undone: the first draw gives the seed, B reads Current at the last number that A drew (S+2 after a first
//     Range(3), S+9 after Range(10)) and takes the number after it, and C continues after B. It does not matter whether A is the first or
//     the second test, whether the Range is in a TryFunction, how many Commit() calls stand before, between or after the draws, or
//     whether a guarded or unguarded run that inserts a row stands beside the Range. Every guarded run returns true.
//   - The next codeunit reads Current at the last number that C drew, and no row of any cell, on every version.
//   - Rows: a=1 b=0 c=0 z=0 on 28.5 and 29.0 (the end of every test rolled back, A's committed row included), a=1 b=1 c=2 z=3 on 27.5. With
//     the second row of U1 to U5: a=2 b=0 c=0 z=0 and a=2 b=2 c=3 z=4.
// Asserted by the same rule, not measured by those two runs: U6 to U9 and Z_Cross_U6ToU9. Each has the numbers and rows of a measured
//   cell with the same draws and as many rows. The CI run of the commit that adds them is their first measurement.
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
//   fails; Restart, Delete and Insert in a test; IsolatedStorage; a sequence made in a test or in OnRun.
// Object ids 86576-86579, 86581-86638, 86649-86653.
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
