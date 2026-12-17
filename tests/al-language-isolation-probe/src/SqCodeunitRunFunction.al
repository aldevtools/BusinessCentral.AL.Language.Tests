// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/codeunit/codeunit-run-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: what the later tests of a test codeunit read from a number sequence when a test has a Codeunit.Run: before the test that draws, beside its draws,
//   or with the draws inside the run, under a test runner codeunit with TestIsolation = Function ("Isol Probe Runner Function", 61300).
// Fixtures used: none, every helper is in this file
// Probe (AL Runner issue 10628, follow-up of AL Runner pull request 10827). It runs by the job "BC WebService" of ci.yml, runner 61300, in a web-service
//   session without a client, and by the Windows nightly.
// Shape of a cell: the OnRun of its codeunit makes the sequence, seed 100 and increment 1, and commits when it is missing. The discovery of the test tool
//   runs OnRun before the tests, and then the OnRun of the test run finds the sequence. A test reads the rows and Current before its steps when a test
//   before it drew. Z compares the whole log of the cell: the numbers, ' # ', the rows.
// The last letter: C = company-specific, the overloads without CompanySpecific; F = CompanySpecific = false.
// Cells J. The run codeunit inserts one row. B and C each read, then take a Next, but for J3.
//   J1 C: a test with a guarded run. Then A: Commit(), Range(3), Next.
//   J2 F: a test with an unguarded run. Then A: Commit(), Next.
//   J3 C: tests A, B and C each: Commit(), a guarded run, Range(3), Next, a row, Commit().
//   J4 F: A: Next, then an unguarded run.
//   J5 C: a test with a guarded run that inserts a row, commits and then fails. Then A: Range(3).
//   J6 F: a test with a guarded and then an unguarded run. Then A: Commit(), Next.
// Cells P. The drawing run goes through a Codeunit variable, Taker.Run(Row). Its OnRun does Range(3), Commit(), Next, a nested Codeunit.Run that inserts
//   a row, a row of its own, Commit(). The nested run is unguarded, but for P6.
//   P1G C: A: the drawing run, guarded. B and C each read, then take a Next.
//   P1G F: A: the drawing run, guarded. B and C each read, then take a Next.
//   P1U C: A: the drawing run, unguarded. B and C each read, then take a Next.
//   P1U F: A: the drawing run, unguarded. B and C each read, then take a Next.
//   P2G C: A, B and C each: the drawing run, guarded. D only reads.
//   P2U F: A, B and C each: the drawing run, unguarded. D only reads.
//   P3U C: A: Next. B: the drawing run, unguarded. C reads, then takes a Next.
//   P4G F: A: the drawing run, guarded. B: Commit(), Range(3), Next. C reads, then takes a Next.
//   P5G C: A: the drawing run twice, guarded. B and C each read, then take a Next.
//   P5U F: A: the drawing run twice, unguarded. B and C each read, then take a Next.
//   P6G C: A: the drawing run, guarded, with the nested run guarded too. B and C each read, then take a Next.
//   P6U F: A: the drawing run, unguarded, with the nested run guarded. B and C each read, then take a Next.
// Values: S = the first number drawn in this run of the cell; every later number is relative to it. range(3) = the first number of the block;
//   next = the number Next returned; cur = Current.
// MEASURED in run 49948443223 (head 105842a4), the same on 27.5, 28.5 and 29.0, every cell as predicted: no draw is undone, and every row is rolled back at the
//   end of its test. That holds for a guarded, an unguarded and a nested run, for draws inside the run, and for the failed run of J5.
// J5 has a RunTests call of its own, because a codeunit may give no result in this session (it gave one).
// Not measured: an error that the test traps; a drawing run that fails; a failed run without a Commit(); Report.Run and Xmlport.Run in an earlier test; another isolation than Function.
// Object ids 65555-65562 (the runs, the failing writer, then J1 to J4, J6, J5), 65584-65587 (the other helpers) and 65590-65599 and 65588-65589 (the cells P in the order above).
// BC versions: 27.5, 28.5 and 29.0 by CI
table 65584 "LT SQPR Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Cell; Code[10])
        {
        }
        field(2; Id; Integer)
        {
        }
    }

    keys
    {
        key(PK; Cell, Id)
        {
            Clustered = true;
        }
    }
}

// singleinstance-shared-on-purpose: the log of every cell codeunit of this file. A test end rolls tables back, not this log. Each cell
// codeunit writes and reads only the entry of its own cell, and its test A clears that entry.
codeunit 65584 "LT SQPR Log"
{
    SingleInstance = true;

    var
        Lines: Dictionary of [Text, Text];
        RowCounts: Dictionary of [Text, Text];
        Starts: Dictionary of [Text, BigInteger];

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

    procedure Report(CellName: Text): Text
    begin
        exit(Read(Lines, CellName) + ' # ' + Read(RowCounts, CellName));
    end;

    // The first draw of the cell sets S.
    procedure Start(CellName: Text; Value: BigInteger): BigInteger
    begin
        if Starts.Add(CellName, Value) then;
        exit(Starts.Get(CellName));
    end;

    procedure HasStart(CellName: Text; var Value: BigInteger): Boolean
    begin
        exit(Starts.Get(CellName, Value));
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
}

// The steps and the readings of a cell.
codeunit 65585 "LT SQPR Cell"
{
    var
        Log: Codeunit "LT SQPR Log";
        CellName: Text;
        Line: Text;
        RowCountText: Text;
        TestName: Text;

    // The OnRun of every cell codeunit: makes the sequence and commits, when an earlier run of OnRun has not done that.
    procedure Make(NewCellName: Text)
    begin
        CellName := NewCellName;
        if SequenceExists() then
            exit;
        if Kind() = 'F' then
            NumberSequence.Insert(SequenceName(), 100, 1, false)
        else
            NumberSequence.Insert(SequenceName(), 100, 1);
        Commit();
    end;

    procedure Open(NewCellName: Text; NewTestName: Text)
    begin
        CellName := NewCellName;
        TestName := NewTestName;
        if TestName = 'a' then
            Log.Clean(CellName);
        Line := TestName + ':';
    end;

    // A test that draws after another test drew: the rows and Current before its steps.
    procedure OpenAndRead(NewCellName: Text; NewTestName: Text)
    begin
        Open(NewCellName, NewTestName);
        ReadState();
    end;

    procedure TakeNext()
    begin
        Note('next', DrawNext());
    end;

    procedure TakeRange("Count": Integer)
    begin
        Note('range(' + Format("Count") + ')', DrawRange("Count"));
    end;

    procedure InsertRow()
    var
        Row: Record "LT SQPR Row";
    begin
        PrepareRow(Row);
        Row.Insert();
    end;

    // A run codeunit has an instance of its own. It notes its draws there, and the test adds them to its line.
    procedure Attach(NewCellName: Text)
    begin
        CellName := NewCellName;
        Line := '';
    end;

    procedure Steps(): Text
    begin
        exit(Line);
    end;

    procedure AddSteps(StepText: Text)
    begin
        Line += StepText;
    end;

    // A test that only reads.
    procedure ReadOnly(NewCellName: Text; NewTestName: Text)
    begin
        OpenAndRead(NewCellName, NewTestName);
        Log.Add(CellName, Line, RowCountText);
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

    // Test Z: the state after test C, then the whole log of the cell in one comparison.
    procedure VerifyCell(NewCellName: Text; Expected: Text)
    var
        Got: Text;
    begin
        Open(NewCellName, 'z');
        ReadState();
        Log.Add(CellName, Line, RowCountText);
        Got := Log.Report(CellName);
        if Got <> Expected then
            Error('%1: expected %2, got %3', CellName, Expected, Got);
    end;

    local procedure Kind(): Text
    begin
        exit(CopyStr(CellName, StrLen(CellName), 1));
    end;

    local procedure SequenceName(): Text
    begin
        exit('LTSQPR-' + CellName);
    end;

    local procedure SequenceExists(): Boolean
    begin
        if Kind() = 'F' then
            exit(NumberSequence.Exists(SequenceName(), false));
        exit(NumberSequence.Exists(SequenceName()));
    end;

    local procedure CurrentNumber(): BigInteger
    begin
        if Kind() = 'F' then
            exit(NumberSequence.Current(SequenceName(), false));
        exit(NumberSequence.Current(SequenceName()));
    end;

    local procedure DrawNext(): BigInteger
    begin
        if Kind() = 'F' then
            exit(NumberSequence.Next(SequenceName(), false));
        exit(NumberSequence.Next(SequenceName()));
    end;

    local procedure DrawRange("Count": Integer): BigInteger
    begin
        if Kind() = 'F' then
            exit(NumberSequence.Range(SequenceName(), "Count", false));
        exit(NumberSequence.Range(SequenceName(), "Count"));
    end;

    local procedure PrepareRow(var Row: Record "LT SQPR Row")
    begin
        Row.Cell := CopyStr(CellName, 1, MaxStrLen(Row.Cell));
        Row.Id := RowCount() + 1;
    end;

    local procedure RowCount(): Integer
    var
        Row: Record "LT SQPR Row";
    begin
        Row.SetRange(Cell, CellName);
        exit(Row.Count());
    end;

    local procedure ReadState()
    var
        Start: BigInteger;
    begin
        RowCountText := TestName + '=' + Format(RowCount());
        if Log.HasStart(CellName, Start) then
            Line += 'cur=' + Relative(CurrentNumber(), Start) + ';'
        else
            Line += 'nostart;';
    end;

    local procedure Note(StepName: Text; Value: BigInteger)
    begin
        Line += StepName + '=' + Relative(Value, Log.Start(CellName, Value)) + ';';
    end;

    local procedure Relative(Value: BigInteger; Start: BigInteger): Text
    begin
        if Value >= Start then
            exit('S+' + Format(Value - Start, 0, 9));
        exit('S-' + Format(Start - Value, 0, 9));
    end;
}

// The codeunit that the cells J and the drawing run call: it inserts one row.
codeunit 65586 "LT SQPR Row Writer"
{
    TableNo = "LT SQPR Row";

    trigger OnRun()
    begin
        Rec.Insert();
    end;
}

// The drawing run.
codeunit 65587 "LT SQPR Number Taker"
{
    TableNo = "LT SQPR Row";

    var
        Draws: Codeunit "LT SQPR Cell";
        NestedGuarded: Boolean;

    trigger OnRun()
    var
        NestedRow: Record "LT SQPR Row";
    begin
        Draws.Attach(Rec.Cell);
        Draws.TakeRange(3);
        Commit();
        Draws.TakeNext();
        NestedRow.Cell := Rec.Cell;
        NestedRow.Id := Rec.Id + 1;
        if NestedGuarded then begin
            if not Codeunit.Run(Codeunit::"LT SQPR Row Writer", NestedRow) then
                Error('%1: the nested run failed: %2', Rec.Cell, GetLastErrorText());
        end else
            Codeunit.Run(Codeunit::"LT SQPR Row Writer", NestedRow);
        Rec.Insert();
        Commit();
    end;

    procedure GuardNested()
    begin
        NestedGuarded := true;
    end;

    procedure Steps(): Text
    begin
        exit(Draws.Steps());
    end;
}

// The runs of the cells. A run that ends in another way than its cell says fails the test.
codeunit 65555 "LT SQPR Runs"
{
    procedure Guarded(CellName: Text)
    var
        Row: Record "LT SQPR Row";
    begin
        PrepareRow(Row, CellName);
        if not Codeunit.Run(Codeunit::"LT SQPR Row Writer", Row) then
            Error('%1: the run failed: %2', CellName, GetLastErrorText());
    end;

    procedure Unguarded(CellName: Text)
    var
        Row: Record "LT SQPR Row";
    begin
        PrepareRow(Row, CellName);
        Codeunit.Run(Codeunit::"LT SQPR Row Writer", Row);
    end;

    procedure Failing(CellName: Text)
    var
        Row: Record "LT SQPR Row";
    begin
        PrepareRow(Row, CellName);
        if Codeunit.Run(Codeunit::"LT SQPR Failing Writer", Row) then
            Error('%1: the run did not fail', CellName);
    end;

    // Both forms run the codeunit through a variable and add the draws of the run to the line of the test.
    procedure TakeGuarded(CellName: Text; var Cell: Codeunit "LT SQPR Cell"; NestedGuarded: Boolean)
    var
        Row: Record "LT SQPR Row";
        Taker: Codeunit "LT SQPR Number Taker";
    begin
        PrepareRow(Row, CellName);
        if NestedGuarded then
            Taker.GuardNested();
        if not Taker.Run(Row) then
            Error('%1: the run failed: %2', CellName, GetLastErrorText());
        Cell.AddSteps(Taker.Steps());
    end;

    procedure TakeUnguarded(CellName: Text; var Cell: Codeunit "LT SQPR Cell"; NestedGuarded: Boolean)
    var
        Row: Record "LT SQPR Row";
        Taker: Codeunit "LT SQPR Number Taker";
    begin
        PrepareRow(Row, CellName);
        if NestedGuarded then
            Taker.GuardNested();
        Taker.Run(Row);
        Cell.AddSteps(Taker.Steps());
    end;

    local procedure PrepareRow(var Row: Record "LT SQPR Row"; CellName: Text)
    var
        Existing: Record "LT SQPR Row";
    begin
        Existing.SetRange(Cell, CellName);
        Row.Cell := CopyStr(CellName, 1, MaxStrLen(Row.Cell));
        Row.Id := Existing.Count() + 1;
    end;
}

// The codeunit that cell J5 runs.
codeunit 65556 "LT SQPR Failing Writer"
{
    TableNo = "LT SQPR Row";

    trigger OnRun()
    begin
        Rec.Insert();
        Commit();
        Error('LT SQPR the run fails on purpose');
    end;
}

// Commit(), Range(3), Next, after a test with a guarded run.
codeunit 65557 "LT SQPR J1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('J1C');
    end;

    [Test]
    procedure First_RunsGuarded()
    begin
        Runs.Guarded('J1C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('J1C', 'a');
        Commit();
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('J1C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('J1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('J1C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}

// Commit(), Next, after a test with an unguarded run.
codeunit 65558 "LT SQPR J2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('J2F');
    end;

    [Test]
    procedure First_RunsUnguarded()
    begin
        Runs.Unguarded('J2F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('J2F', 'a');
        Commit();
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('J2F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('J2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('J2F', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=0 b=0 c=0 z=0');
    end;
}

// Commit(), a guarded run, Range(3), Next, a row, Commit() in each of the three tests.
codeunit 65559 "LT SQPR J3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('J3C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('J3C', 'a');
        Commit();
        Runs.Guarded('J3C');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.InsertRow();
        Commit();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Draw()
    begin
        Cell.OpenAndRead('J3C', 'b');
        Commit();
        Runs.Guarded('J3C');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.InsertRow();
        Commit();
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_Draw()
    begin
        Cell.OpenAndRead('J3C', 'c');
        Commit();
        Runs.Guarded('J3C');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.InsertRow();
        Commit();
        Cell.CloseDraw();
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('J3C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;range(3)=S+4;next=S+7;cur=S+7; | c:cur=S+7;range(3)=S+8;next=S+11;cur=S+11; | z:cur=S+11; # a=2 b=2 c=2 z=0');
    end;
}

// Next, then an unguarded run.
codeunit 65560 "LT SQPR J4 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('J4F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('J4F', 'a');
        Cell.TakeNext();
        Runs.Unguarded('J4F');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('J4F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('J4F', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('J4F', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 z=0');
    end;
}

// Commit(), Next, after a test with a guarded and then an unguarded run.
codeunit 65561 "LT SQPR J6 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('J6F');
    end;

    [Test]
    procedure First_RunsTwice()
    begin
        Runs.Guarded('J6F');
        Runs.Unguarded('J6F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('J6F', 'a');
        Commit();
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('J6F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('J6F', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('J6F', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=0 b=0 c=0 z=0');
    end;
}

// Range(3), after a test with a guarded run that inserts a row, commits and fails.
codeunit 65562 "LT SQPR J5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('J5C');
    end;

    [Test]
    procedure First_RunFails()
    begin
        Runs.Failing('J5C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('J5C', 'a');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('J5C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('J5C', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('J5C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: the drawing run, guarded. B and C each read, then take a Next.
codeunit 65590 "LT SQPR P1G C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('P1GC');
    end;

    [Test]
    procedure A_Run()
    begin
        Cell.Open('P1GC', 'a');
        Runs.TakeGuarded('P1GC', Cell, false);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('P1GC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('P1GC', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('P1GC', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=2 b=0 c=0 z=0');
    end;
}

// A: the drawing run, guarded. B and C each read, then take a Next.
codeunit 65591 "LT SQPR P1G F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('P1GF');
    end;

    [Test]
    procedure A_Run()
    begin
        Cell.Open('P1GF', 'a');
        Runs.TakeGuarded('P1GF', Cell, false);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('P1GF', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('P1GF', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('P1GF', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=2 b=0 c=0 z=0');
    end;
}

// A: the drawing run, unguarded. B and C each read, then take a Next.
codeunit 65592 "LT SQPR P1U C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('P1UC');
    end;

    [Test]
    procedure A_Run()
    begin
        Cell.Open('P1UC', 'a');
        Runs.TakeUnguarded('P1UC', Cell, false);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('P1UC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('P1UC', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('P1UC', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=2 b=0 c=0 z=0');
    end;
}

// A: the drawing run, unguarded. B and C each read, then take a Next.
codeunit 65593 "LT SQPR P1U F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('P1UF');
    end;

    [Test]
    procedure A_Run()
    begin
        Cell.Open('P1UF', 'a');
        Runs.TakeUnguarded('P1UF', Cell, false);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('P1UF', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('P1UF', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('P1UF', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=2 b=0 c=0 z=0');
    end;
}

// A, B and C each: the drawing run, guarded. D only reads.
codeunit 65594 "LT SQPR P2G C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('P2GC');
    end;

    [Test]
    procedure A_Run()
    begin
        Cell.Open('P2GC', 'a');
        Runs.TakeGuarded('P2GC', Cell, false);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Run()
    begin
        Cell.OpenAndRead('P2GC', 'b');
        Runs.TakeGuarded('P2GC', Cell, false);
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_Run()
    begin
        Cell.OpenAndRead('P2GC', 'c');
        Runs.TakeGuarded('P2GC', Cell, false);
        Cell.CloseDraw();
    end;

    [Test]
    procedure D_OnlyReads()
    begin
        Cell.ReadOnly('P2GC', 'd');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('P2GC', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;range(3)=S+4;next=S+7;cur=S+7; | c:cur=S+7;range(3)=S+8;next=S+11;cur=S+11; | d:cur=S+11; | z:cur=S+11; # a=2 b=2 c=2 d=0 z=0');
    end;
}

// A, B and C each: the drawing run, unguarded. D only reads.
codeunit 65595 "LT SQPR P2U F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('P2UF');
    end;

    [Test]
    procedure A_Run()
    begin
        Cell.Open('P2UF', 'a');
        Runs.TakeUnguarded('P2UF', Cell, false);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Run()
    begin
        Cell.OpenAndRead('P2UF', 'b');
        Runs.TakeUnguarded('P2UF', Cell, false);
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_Run()
    begin
        Cell.OpenAndRead('P2UF', 'c');
        Runs.TakeUnguarded('P2UF', Cell, false);
        Cell.CloseDraw();
    end;

    [Test]
    procedure D_OnlyReads()
    begin
        Cell.ReadOnly('P2UF', 'd');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('P2UF', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;range(3)=S+4;next=S+7;cur=S+7; | c:cur=S+7;range(3)=S+8;next=S+11;cur=S+11; | d:cur=S+11; | z:cur=S+11; # a=2 b=2 c=2 d=0 z=0');
    end;
}

// A: Next. B: the drawing run, unguarded. C reads, then takes a Next.
codeunit 65596 "LT SQPR P3U C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('P3UC');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('P3UC', 'a');
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Run()
    begin
        Cell.OpenAndRead('P3UC', 'b');
        Runs.TakeUnguarded('P3UC', Cell, false);
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('P3UC', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('P3UC', 'a:next=S+0;cur=S+0; | b:cur=S+0;range(3)=S+1;next=S+4;cur=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=2 c=0 z=0');
    end;
}

// A: the drawing run, guarded. B: Commit(), Range(3), Next. C reads, then takes a Next.
codeunit 65597 "LT SQPR P4G F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('P4GF');
    end;

    [Test]
    procedure A_Run()
    begin
        Cell.Open('P4GF', 'a');
        Runs.TakeGuarded('P4GF', Cell, false);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Draw()
    begin
        Cell.OpenAndRead('P4GF', 'b');
        Commit();
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('P4GF', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('P4GF', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;range(3)=S+4;next=S+7;cur=S+7; | c:cur=S+7;next=S+8; | z:cur=S+8; # a=2 b=0 c=0 z=0');
    end;
}

// A: the drawing run twice, guarded. B and C each read, then take a Next.
codeunit 65598 "LT SQPR P5G C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('P5GC');
    end;

    [Test]
    procedure A_Run()
    begin
        Cell.Open('P5GC', 'a');
        Runs.TakeGuarded('P5GC', Cell, false);
        Runs.TakeGuarded('P5GC', Cell, false);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('P5GC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('P5GC', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('P5GC', 'a:range(3)=S+0;next=S+3;range(3)=S+4;next=S+7;cur=S+7; | b:cur=S+7;next=S+8; | c:cur=S+8;next=S+9; | z:cur=S+9; # a=4 b=0 c=0 z=0');
    end;
}

// A: the drawing run twice, unguarded. B and C each read, then take a Next.
codeunit 65599 "LT SQPR P5U F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('P5UF');
    end;

    [Test]
    procedure A_Run()
    begin
        Cell.Open('P5UF', 'a');
        Runs.TakeUnguarded('P5UF', Cell, false);
        Runs.TakeUnguarded('P5UF', Cell, false);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('P5UF', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('P5UF', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('P5UF', 'a:range(3)=S+0;next=S+3;range(3)=S+4;next=S+7;cur=S+7; | b:cur=S+7;next=S+8; | c:cur=S+8;next=S+9; | z:cur=S+9; # a=4 b=0 c=0 z=0');
    end;
}

// A: the drawing run, guarded, with the nested run guarded too. B and C each read, then take a Next.
codeunit 65588 "LT SQPR P6G C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('P6GC');
    end;

    [Test]
    procedure A_Run()
    begin
        Cell.Open('P6GC', 'a');
        Runs.TakeGuarded('P6GC', Cell, true);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('P6GC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('P6GC', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('P6GC', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=2 b=0 c=0 z=0');
    end;
}

// A: the drawing run, unguarded, with the nested run guarded. B and C each read, then take a Next.
codeunit 65589 "LT SQPR P6U F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('P6UF');
    end;

    [Test]
    procedure A_Run()
    begin
        Cell.Open('P6UF', 'a');
        Runs.TakeUnguarded('P6UF', Cell, true);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('P6UF', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('P6UF', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('P6UF', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=2 b=0 c=0 z=0');
    end;
}
