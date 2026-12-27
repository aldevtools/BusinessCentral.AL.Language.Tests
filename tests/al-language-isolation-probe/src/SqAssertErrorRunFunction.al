// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-asserterror
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/codeunit/codeunit-run-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: what the later tests of a test codeunit read from a number sequence when a test has an asserterror around code that traps an error of its own:
//   a guarded Codeunit.Run that fails, or another asserterror, under a test runner codeunit with TestIsolation = Function ("Isol Probe Runner Function",
//   61300).
// Fixtures used: none, every helper is in this file
// Probe (AL Runner issue 10628). It runs by the job "BC WebService" of ci.yml, runner 61300, in a web-service session without a client, and by the Windows
//   nightly. The form of a cell and the names of the values are those of corpus pull request 2341: the OnRun of a cell codeunit makes the sequence, seed 100
//   and increment 1, and commits when it is missing; test A does the steps, tests B and C each read the rows and Current, then take a Next and insert a row,
//   and test Z compares the whole log of the cell: the numbers, ' # ', the rows.
// The last letter: C = company-specific, the overloads without CompanySpecific; F = CompanySpecific = false. K = test A begins with a row and a Commit().
// The failed run: a guarded Codeunit.Run of "LT SQAE Failing Run", which inserts a row, takes a Next when its cell says so, and fails. The asserterror around
//   it traps the error that the code raises after the run. The nested asserterror: an asserterror around a procedure that traps an Error with an
//   asserterror of its own, then raises the outer error.
//   G1 C: A: Range(3), Next, then an asserterror around the failed run.
//   G1K F: A: a row, Commit(), then as G1 C.
//   G4 F: A: an asserterror around the failed run, then Range(3), Next.
//   G4K C: A: a row, Commit(), then as G4 F.
//   N1 C: A: Range(3), an asserterror around the nested asserterror, Next.
//   N1K F: A: a row, Commit(), then as N1 C.
// In these a draw lies inside the asserterror, and the error ends the code that drew. Each has a RunTests call of its own, because a codeunit may give no
//   result there:
//   G2 F: A: Range(3), an asserterror around the failed run that takes a Next before it fails, Next.
//   G2K C: A: a row, Commit(), then as G2 F.
//   G3 C: A: Range(3), an asserterror around the failed run and a Next after it, Next.
//   G3K F: A: a row, Commit(), then as G3 C.
//   N2 F: A: Range(3), an asserterror around the nested asserterror and a Next after it, Next.
//   N2K C: A: a row, Commit(), then as N2 F.
//   N3 C: A: Range(3), an asserterror around the nested asserterror whose own body takes a Next, Next.
//   N3K F: A: a row, Commit(), then as N3 C.
// Values: S = the first number drawn in this run of the cell; every later number is relative to it. range(3) = the first number of the block;
//   next = the number Next returned; cur = Current.
// MEASURED by CI on head ac3ba9c6, the same on BC 27.5, 28.5 and 29.0, every cell as predicted: no draw is undone, by the failed run, by the inner asserterror or by the outer one. Each trapped error undoes the rows since
//   the last Commit(), and the end of a test all rows, as corpus pull requests 2341 and 2342 measured.
// G2, where the rollback of the failed run lies over its own Next, and N3, where both asserterrors lie over the Next, were the weak predictions: that
//   Next is not undone either.
// Not measured: a failed run with a Commit() inside; a Codeunit.Run that fails inside an asserterror of an earlier test; an asserterror around a TryFunction;
//   another isolation than Function.
// Object ids 55775-55779 (the helpers) and 55780-55793 (the cells in the order above).
// BC versions: 27.5, 28.5 and 29.0 by CI
table 55775 "LT SQAE Row"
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
codeunit 55776 "LT SQAE Log"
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
codeunit 55777 "LT SQAE Cell"
{
    var
        Log: Codeunit "LT SQAE Log";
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
        Row: Record "LT SQAE Row";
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
        exit('LTSQAE-' + CellName);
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

    local procedure PrepareRow(var Row: Record "LT SQAE Row")
    begin
        Row.Cell := CopyStr(CellName, 1, MaxStrLen(Row.Cell));
        Row.Id := RowCount() + 1;
    end;

    local procedure RowCount(): Integer
    var
        Row: Record "LT SQAE Row";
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

// The run that fails. It notes its draw in an instance of its own, and the code that ran it adds the draw to the line of the test.
codeunit 55778 "LT SQAE Failing Run"
{
    TableNo = "LT SQAE Row";

    var
        Draws: Codeunit "LT SQAE Cell";
        Errors: Codeunit "LT SQAE Steps";
        TakesNumber: Boolean;

    trigger OnRun()
    begin
        Rec.Insert();
        if TakesNumber then
            Draws.TakeNext();
        Error(Errors.RunFails());
    end;

    procedure Prepare(CellName: Text; NewTakesNumber: Boolean)
    begin
        Draws.Attach(CellName);
        TakesNumber := NewTakesNumber;
    end;

    procedure Steps(): Text
    begin
        exit(Draws.Steps());
    end;
}

// The code inside the asserterror of test A, and the errors of the cells.
codeunit 55779 "LT SQAE Steps"
{
    var
        RunFailsLbl: Label 'LT SQAE the run fails on purpose', Locked = true;
        InnerLbl: Label 'LT SQAE the inner error is on purpose', Locked = true;
        OuterLbl: Label 'LT SQAE the outer error is on purpose', Locked = true;

    // The failed run, guarded, a Next after it when DrawAfter, then the outer error.
    procedure RunFailsThenError(var Cell: Codeunit "LT SQAE Cell"; CellName: Text; DrawInRun: Boolean; DrawAfter: Boolean)
    var
        Row: Record "LT SQAE Row";
        FailingRun: Codeunit "LT SQAE Failing Run";
    begin
        Row.Cell := CopyStr(CellName, 1, MaxStrLen(Row.Cell));
        Row.Id := 1000;
        FailingRun.Prepare(CellName, DrawInRun);
        if FailingRun.Run(Row) then
            Error('%1: the run did not fail', CellName);
        if GetLastErrorText() <> RunFailsLbl then
            Error('%1: the run failed with another error: %2', CellName, GetLastErrorText());
        Cell.AddSteps(FailingRun.Steps());
        if DrawAfter then
            Cell.TakeNext();
        Error(OuterLbl);
    end;

    // An asserterror around an Error, a Next after it when DrawBetween, then the outer error.
    procedure NestedThenError(var Cell: Codeunit "LT SQAE Cell"; CellName: Text; DrawInner: Boolean; DrawBetween: Boolean)
    begin
        asserterror InnerError(Cell, DrawInner);
        if GetLastErrorText() <> InnerLbl then
            Error('%1: the inner asserterror trapped another error: %2', CellName, GetLastErrorText());
        if DrawBetween then
            Cell.TakeNext();
        Error(OuterLbl);
    end;

    procedure RunFails(): Text
    begin
        exit(RunFailsLbl);
    end;

    // After the asserterror of test A: the error it trapped is the outer one.
    procedure CheckTrapped(CellName: Text)
    begin
        if GetLastErrorText() <> OuterLbl then
            Error('%1: another error: %2', CellName, GetLastErrorText());
    end;

    local procedure InnerError(var Cell: Codeunit "LT SQAE Cell"; Draw: Boolean)
    begin
        if Draw then
            Cell.TakeNext();
        Error(InnerLbl);
    end;
}

// Range(3), Next, then an asserterror around the failed run.
codeunit 55780 "LT SQAE G1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQAE Steps";

    trigger OnRun()
    begin
        Cell.Make('G1C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('G1C', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        asserterror Steps.RunFailsThenError(Cell, 'G1C', false, false);
        Steps.CheckTrapped('G1C');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('G1C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('G1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('G1C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}

// A row, Commit(), Range(3), Next, then an asserterror around the failed run.
codeunit 55781 "LT SQAE G1K F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQAE Steps";

    trigger OnRun()
    begin
        Cell.Make('G1KF');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('G1KF', 'a');
        Cell.InsertRow();
        Commit();
        Cell.TakeRange(3);
        Cell.TakeNext();
        asserterror Steps.RunFailsThenError(Cell, 'G1KF', false, false);
        Steps.CheckTrapped('G1KF');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('G1KF', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('G1KF', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('G1KF', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=1 b=0 c=0 z=0');
    end;
}

// An asserterror around the failed run, then Range(3), Next.
codeunit 55782 "LT SQAE G4 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQAE Steps";

    trigger OnRun()
    begin
        Cell.Make('G4F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('G4F', 'a');
        asserterror Steps.RunFailsThenError(Cell, 'G4F', false, false);
        Steps.CheckTrapped('G4F');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('G4F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('G4F', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('G4F', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}

// A row, Commit(), an asserterror around the failed run, then Range(3), Next.
codeunit 55783 "LT SQAE G4K C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQAE Steps";

    trigger OnRun()
    begin
        Cell.Make('G4KC');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('G4KC', 'a');
        Cell.InsertRow();
        Commit();
        asserterror Steps.RunFailsThenError(Cell, 'G4KC', false, false);
        Steps.CheckTrapped('G4KC');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('G4KC', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('G4KC', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('G4KC', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=1 b=0 c=0 z=0');
    end;
}

// Range(3), an asserterror around the nested asserterror, Next.
codeunit 55784 "LT SQAE N1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQAE Steps";

    trigger OnRun()
    begin
        Cell.Make('N1C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('N1C', 'a');
        Cell.TakeRange(3);
        asserterror Steps.NestedThenError(Cell, 'N1C', false, false);
        Steps.CheckTrapped('N1C');
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('N1C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('N1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('N1C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}

// A row, Commit(), Range(3), an asserterror around the nested asserterror, Next.
codeunit 55785 "LT SQAE N1K F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQAE Steps";

    trigger OnRun()
    begin
        Cell.Make('N1KF');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('N1KF', 'a');
        Cell.InsertRow();
        Commit();
        Cell.TakeRange(3);
        asserterror Steps.NestedThenError(Cell, 'N1KF', false, false);
        Steps.CheckTrapped('N1KF');
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('N1KF', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('N1KF', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('N1KF', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=1 b=0 c=0 z=0');
    end;
}

// Range(3), an asserterror around the failed run that takes a Next before it fails, Next.
codeunit 55786 "LT SQAE G2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQAE Steps";

    trigger OnRun()
    begin
        Cell.Make('G2F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('G2F', 'a');
        Cell.TakeRange(3);
        asserterror Steps.RunFailsThenError(Cell, 'G2F', true, false);
        Steps.CheckTrapped('G2F');
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('G2F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('G2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('G2F', 'a:range(3)=S+0;next=S+3;next=S+4;cur=S+4; | b:cur=S+4;next=S+5; | c:cur=S+5;next=S+6; | z:cur=S+6; # a=0 b=0 c=0 z=0');
    end;
}

// A row, Commit(), Range(3), an asserterror around the failed run that takes a Next before it fails, Next.
codeunit 55787 "LT SQAE G2K C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQAE Steps";

    trigger OnRun()
    begin
        Cell.Make('G2KC');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('G2KC', 'a');
        Cell.InsertRow();
        Commit();
        Cell.TakeRange(3);
        asserterror Steps.RunFailsThenError(Cell, 'G2KC', true, false);
        Steps.CheckTrapped('G2KC');
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('G2KC', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('G2KC', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('G2KC', 'a:range(3)=S+0;next=S+3;next=S+4;cur=S+4; | b:cur=S+4;next=S+5; | c:cur=S+5;next=S+6; | z:cur=S+6; # a=1 b=0 c=0 z=0');
    end;
}

// Range(3), an asserterror around the failed run and a Next after it, Next.
codeunit 55788 "LT SQAE G3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQAE Steps";

    trigger OnRun()
    begin
        Cell.Make('G3C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('G3C', 'a');
        Cell.TakeRange(3);
        asserterror Steps.RunFailsThenError(Cell, 'G3C', false, true);
        Steps.CheckTrapped('G3C');
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('G3C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('G3C', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('G3C', 'a:range(3)=S+0;next=S+3;next=S+4;cur=S+4; | b:cur=S+4;next=S+5; | c:cur=S+5;next=S+6; | z:cur=S+6; # a=0 b=0 c=0 z=0');
    end;
}

// A row, Commit(), Range(3), an asserterror around the failed run and a Next after it, Next.
codeunit 55789 "LT SQAE G3K F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQAE Steps";

    trigger OnRun()
    begin
        Cell.Make('G3KF');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('G3KF', 'a');
        Cell.InsertRow();
        Commit();
        Cell.TakeRange(3);
        asserterror Steps.RunFailsThenError(Cell, 'G3KF', false, true);
        Steps.CheckTrapped('G3KF');
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('G3KF', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('G3KF', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('G3KF', 'a:range(3)=S+0;next=S+3;next=S+4;cur=S+4; | b:cur=S+4;next=S+5; | c:cur=S+5;next=S+6; | z:cur=S+6; # a=1 b=0 c=0 z=0');
    end;
}

// Range(3), an asserterror around the nested asserterror and a Next after it, Next.
codeunit 55790 "LT SQAE N2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQAE Steps";

    trigger OnRun()
    begin
        Cell.Make('N2F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('N2F', 'a');
        Cell.TakeRange(3);
        asserterror Steps.NestedThenError(Cell, 'N2F', false, true);
        Steps.CheckTrapped('N2F');
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('N2F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('N2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('N2F', 'a:range(3)=S+0;next=S+3;next=S+4;cur=S+4; | b:cur=S+4;next=S+5; | c:cur=S+5;next=S+6; | z:cur=S+6; # a=0 b=0 c=0 z=0');
    end;
}

// A row, Commit(), Range(3), an asserterror around the nested asserterror and a Next after it, Next.
codeunit 55791 "LT SQAE N2K C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQAE Steps";

    trigger OnRun()
    begin
        Cell.Make('N2KC');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('N2KC', 'a');
        Cell.InsertRow();
        Commit();
        Cell.TakeRange(3);
        asserterror Steps.NestedThenError(Cell, 'N2KC', false, true);
        Steps.CheckTrapped('N2KC');
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('N2KC', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('N2KC', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('N2KC', 'a:range(3)=S+0;next=S+3;next=S+4;cur=S+4; | b:cur=S+4;next=S+5; | c:cur=S+5;next=S+6; | z:cur=S+6; # a=1 b=0 c=0 z=0');
    end;
}

// Range(3), an asserterror around the nested asserterror whose own body takes a Next, Next.
codeunit 55792 "LT SQAE N3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQAE Steps";

    trigger OnRun()
    begin
        Cell.Make('N3C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('N3C', 'a');
        Cell.TakeRange(3);
        asserterror Steps.NestedThenError(Cell, 'N3C', true, false);
        Steps.CheckTrapped('N3C');
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('N3C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('N3C', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('N3C', 'a:range(3)=S+0;next=S+3;next=S+4;cur=S+4; | b:cur=S+4;next=S+5; | c:cur=S+5;next=S+6; | z:cur=S+6; # a=0 b=0 c=0 z=0');
    end;
}

// A row, Commit(), Range(3), an asserterror around the nested asserterror whose own body takes a Next, Next.
codeunit 55793 "LT SQAE N3K F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQAE Steps";

    trigger OnRun()
    begin
        Cell.Make('N3KF');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('N3KF', 'a');
        Cell.InsertRow();
        Commit();
        Cell.TakeRange(3);
        asserterror Steps.NestedThenError(Cell, 'N3KF', true, false);
        Steps.CheckTrapped('N3KF');
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('N3KF', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('N3KF', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('N3KF', 'a:range(3)=S+0;next=S+3;next=S+4;cur=S+4; | b:cur=S+4;next=S+5; | c:cur=S+5;next=S+6; | z:cur=S+6; # a=1 b=0 c=0 z=0');
    end;
}
