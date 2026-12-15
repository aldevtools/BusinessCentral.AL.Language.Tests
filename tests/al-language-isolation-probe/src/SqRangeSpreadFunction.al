// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-range-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: what the later tests of a test codeunit read from a number sequence after an earlier test took a Range or a Next, when the count of
//   the Range, the seed, the increment, the history of the sequence and the number of draws and Commit() statements vary, under a test
//   runner codeunit with TestIsolation = Function ("Isol Probe Runner Function", 61300).
// Fixtures used: none, every helper is in this file (the app depends only on Microsoft's Test Runner app)
// Probe (AL Runner issue 10628, AL Runner pull request 10827). SqRangeCommitFunction.al (corpus pull request 2260) has Range(3) on a new
//   sequence with seed 100 and increment 1. This file asks whether those values matter. It runs by the same route: the job "BC WebService"
//   of ci.yml, runner 61300, in a web-service session without a client.
// Shape of a cell: the OnRun of its codeunit makes the sequence and commits when it is missing. The discovery of the test tool runs OnRun
//   before the tests, and then the OnRun of the test run finds the sequence. Test A does the steps below and inserts no row, but for the
//   cells W and U. Tests B and C each read the rows and Current, then take one Next and insert a row. Z reads the same and compares the whole
//   log of the cell: the numbers, ' # ', the rows.
// Cells, test A. B is the base cell. W, N, S, I and D cells change one fact of it; X, C, M, K, R, A, E and U cells change its steps or the test
//   before it; Z cells cross several facts. The last letter: C = company-specific, the overloads without CompanySpecific; T = the overloads
//   with CompanySpecific = true; F = CompanySpecific = false. Seed 100 and increment 1 unless said.
//   B C: the base cell: Range(3).
//   B F: the base cell: Range(3).
//   B T: the base cell: Range(3).
//   W C: Range(3), then a row.
//   W F: Range(3), then a row.
//   N2 C: Range(2).
//   N5 C: Range(5).
//   N5 F: Range(5).
//   N50 C: Range(50).
//   N1000 C: Range(1000).
//   S0 C: Range(3), seed 0.
//   SL C: Range(3), seed 5000000000.
//   I10 C: Range(3), increment 10.
//   D C: Range(3) on a sequence that drew one Next right after its Insert.
//   D F: Range(3) on a sequence that drew one Next right after its Insert.
//   X0 C: Range(0) in a TryFunction, then Range(3).
//   C1 C: Commit(), Range(1).
//   C1 F: Commit(), Range(1).
//   C5 C: Commit(), Range(5).
//   M2 C: Commit(), two Nexts.
//   M2 F: Commit(), two Nexts.
//   M3 C: Commit(), three Nexts.
//   M3 F: Commit(), three Nexts.
//   K3 C: three Commit(), Next.
//   R3 C: three Ranges of 3.
//   A5 C: Next, Range(5).
//   A5 F: Next, Range(5).
//   E1 C: Commit(), Next, after a test that only reads Current.
//   E1 F: Commit(), Next, after a test that only reads Current.
//   E2 C: Range(3), after a test that only reads Current.
//   E2 F: Range(3), after a test that only reads Current.
//   U F: Range(3), then a guarded run that inserts a row, after an empty test.
//   Z1 C: Range(500), seed 5000000000, drawn before.
//   Z2 C: Next, Range(5), Commit(), Next, drawn before.
//   Z2 F: Next, Range(5), Commit(), Next, drawn before.
//   Z3 C: Commit(), Range(5), Next, Commit(), Range(2), Next, drawn before.
//   Z4 C: Range(50), Commit(), Range(3), seed 0, increment 10.
//   Z5 C: ten times Range(4) and Commit().
//   Z6 C: Range(0) in a TryFunction, Commit(), Next, Range(5), drawn before.
//   Z7 C: Commit(), Next, Range(7), Commit(), after an empty test, drawn before.
// Values: S = the first number test A drew in this run; every later number is relative to it. range(3) = the first number of the block;
//   next = the number Next returned; cur = Current; tryrange(0)=error = the TryFunction returned false.
// PREDICTED, not yet measured, every expected text: no draw is undone and every row is rolled back, as corpus pull request 2260 read on
//   27.5, 28.5 and 29.0; a Range of n takes n steps of the increment; a Range(0) fails and takes nothing.
// Not measured: Range with a count below 0; an increment below 0; a sequence that reaches the end of BigInteger; a draw in a later test than
//   the second; a TestPage, a report or an XMLport beside a draw (SqRangeCommitFunction.al and SeqRangeCommitFunction.al have some);
//   another isolation than Function.
// Object ids 65504-65599: the helpers first, then the cells from 65509 to 65548 in the order above.
// BC versions: 27.5, 28.5 and 29.0 by CI
table 65504 "LT SQRS Row"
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
codeunit 65505 "LT SQRS Log"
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

// The steps of the cells. The sequence of cell BC is 'LTSQRS-BC'; the last letter is its kind (C, T or F).
codeunit 65506 "LT SQRS Cell"
{
    var
        Log: Codeunit "LT SQRS Log";
        CellName: Text;
        Line: Text;
        RowCountText: Text;
        TestName: Text;

    // The OnRun of every cell codeunit: makes the sequence and commits, when an earlier run of OnRun has not done that. Drawn: one Next
    // right after the Insert.
    procedure Make(NewCellName: Text; Seed: BigInteger; Increment: Integer; Drawn: Boolean)
    begin
        CellName := NewCellName;
        if SequenceExists() then
            exit;
        case Kind() of
            'C':
                NumberSequence.Insert(SequenceName(), Seed, Increment);
            'T':
                NumberSequence.Insert(SequenceName(), Seed, Increment, true);
            'F':
                NumberSequence.Insert(SequenceName(), Seed, Increment, false);
        end;
        if Drawn then
            DrawNext();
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

    // An earlier test that reads Current and draws nothing.
    procedure ReadOnly(NewCellName: Text)
    begin
        CellName := NewCellName;
        if CurrentNumber() < 0 then
            Error('Current is below 0');
    end;

    procedure TakeNext()
    begin
        Note('next', DrawNext());
    end;

    procedure TakeRange("Count": Integer)
    begin
        Note('range(' + Format("Count") + ')', DrawRange("Count"));
    end;

    procedure TakeInvalidRange()
    var
        Value: BigInteger;
    begin
        if TryDrawRange(0, Value) then
            Line += 'tryrange(0)=ok;'
        else
            Line += 'tryrange(0)=error;';
        ClearLastError();
    end;

    procedure InsertRow()
    var
        Row: Record "LT SQRS Row";
    begin
        PrepareRow(Row);
        Row.Insert();
    end;

    procedure RunRowWriterGuarded()
    var
        Row: Record "LT SQRS Row";
    begin
        PrepareRow(Row);
        if Codeunit.Run(Codeunit::"LT SQRS Row Writer", Row) then
            Line += 'run=Yes;'
        else
            Line += 'run=No:' + GetLastErrorText() + ';';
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
        exit('LTSQRS-' + CellName);
    end;

    local procedure SequenceExists(): Boolean
    begin
        case Kind() of
            'T':
                exit(NumberSequence.Exists(SequenceName(), true));
            'F':
                exit(NumberSequence.Exists(SequenceName(), false));
        end;
        exit(NumberSequence.Exists(SequenceName()));
    end;

    local procedure CurrentNumber(): BigInteger
    begin
        case Kind() of
            'T':
                exit(NumberSequence.Current(SequenceName(), true));
            'F':
                exit(NumberSequence.Current(SequenceName(), false));
        end;
        exit(NumberSequence.Current(SequenceName()));
    end;

    local procedure DrawNext(): BigInteger
    begin
        case Kind() of
            'T':
                exit(NumberSequence.Next(SequenceName(), true));
            'F':
                exit(NumberSequence.Next(SequenceName(), false));
        end;
        exit(NumberSequence.Next(SequenceName()));
    end;

    local procedure DrawRange("Count": Integer): BigInteger
    begin
        case Kind() of
            'T':
                exit(NumberSequence.Range(SequenceName(), "Count", true));
            'F':
                exit(NumberSequence.Range(SequenceName(), "Count", false));
        end;
        exit(NumberSequence.Range(SequenceName(), "Count"));
    end;

    [TryFunction]
    local procedure TryDrawRange("Count": Integer; var Value: BigInteger)
    begin
        Value := DrawRange("Count");
    end;

    local procedure PrepareRow(var Row: Record "LT SQRS Row")
    begin
        Row.Cell := CopyStr(CellName, 1, MaxStrLen(Row.Cell));
        Row.Id := RowCount() + 1;
    end;

    local procedure RowCount(): Integer
    var
        Row: Record "LT SQRS Row";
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

// The codeunit that cell U runs: it inserts one row.
codeunit 65507 "LT SQRS Row Writer"
{
    TableNo = "LT SQRS Row";

    trigger OnRun()
    begin
        Rec.Insert();
    end;
}

// the base cell: Range(3).
codeunit 65509 "LT SQRS B C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('BC', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('BC', 'a');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('BC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('BC', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('BC', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// the base cell: Range(3).
codeunit 65510 "LT SQRS B F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('BF', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('BF', 'a');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('BF', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('BF', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('BF', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// the base cell: Range(3).
codeunit 65511 "LT SQRS B T"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('BT', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('BT', 'a');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('BT', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('BT', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('BT', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// Range(3), then a row.
codeunit 65512 "LT SQRS W C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('WC', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('WC', 'a');
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('WC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('WC', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('WC', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

// Range(3), then a row.
codeunit 65513 "LT SQRS W F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('WF', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('WF', 'a');
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('WF', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('WF', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('WF', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

// Range(2).
codeunit 65514 "LT SQRS N2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('N2C', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('N2C', 'a');
        Cell.TakeRange(2);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('N2C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('N2C', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('N2C', 'a:range(2)=S+0;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3; # a=0 b=0 c=0 z=0');
    end;
}

// Range(5).
codeunit 65515 "LT SQRS N5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('N5C', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('N5C', 'a');
        Cell.TakeRange(5);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('N5C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('N5C', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('N5C', 'a:range(5)=S+0;cur=S+4; | b:cur=S+4;next=S+5; | c:cur=S+5;next=S+6; | z:cur=S+6; # a=0 b=0 c=0 z=0');
    end;
}

// Range(5).
codeunit 65516 "LT SQRS N5 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('N5F', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('N5F', 'a');
        Cell.TakeRange(5);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('N5F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('N5F', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('N5F', 'a:range(5)=S+0;cur=S+4; | b:cur=S+4;next=S+5; | c:cur=S+5;next=S+6; | z:cur=S+6; # a=0 b=0 c=0 z=0');
    end;
}

// Range(50).
codeunit 65517 "LT SQRS N50 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('N50C', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('N50C', 'a');
        Cell.TakeRange(50);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('N50C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('N50C', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('N50C', 'a:range(50)=S+0;cur=S+49; | b:cur=S+49;next=S+50; | c:cur=S+50;next=S+51; | z:cur=S+51; # a=0 b=0 c=0 z=0');
    end;
}

// Range(1000).
codeunit 65518 "LT SQRS N1000 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('N1000C', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('N1000C', 'a');
        Cell.TakeRange(1000);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('N1000C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('N1000C', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('N1000C', 'a:range(1000)=S+0;cur=S+999; | b:cur=S+999;next=S+1000; | c:cur=S+1000;next=S+1001; | z:cur=S+1001; # a=0 b=0 c=0 z=0');
    end;
}

// Range(3), seed 0.
codeunit 65519 "LT SQRS S0 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('S0C', 0L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('S0C', 'a');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('S0C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('S0C', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('S0C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// Range(3), seed 5000000000.
codeunit 65520 "LT SQRS SL C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('SLC', 5000000000L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('SLC', 'a');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('SLC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('SLC', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('SLC', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// Range(3), increment 10.
codeunit 65521 "LT SQRS I10 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('I10C', 100L, 10, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('I10C', 'a');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('I10C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('I10C', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('I10C', 'a:range(3)=S+0;cur=S+20; | b:cur=S+20;next=S+30; | c:cur=S+30;next=S+40; | z:cur=S+40; # a=0 b=0 c=0 z=0');
    end;
}

// Range(3) on a sequence that drew one Next right after its Insert.
codeunit 65522 "LT SQRS D C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('DC', 100L, 1, true);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('DC', 'a');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('DC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('DC', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('DC', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// Range(3) on a sequence that drew one Next right after its Insert.
codeunit 65523 "LT SQRS D F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('DF', 100L, 1, true);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('DF', 'a');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('DF', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('DF', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('DF', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// Range(0) in a TryFunction, then Range(3).
codeunit 65524 "LT SQRS X0 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('X0C', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('X0C', 'a');
        Cell.TakeInvalidRange();
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('X0C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('X0C', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('X0C', 'a:tryrange(0)=error;range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// Commit(), Range(1).
codeunit 65525 "LT SQRS C1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('C1C', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('C1C', 'a');
        Commit();
        Cell.TakeRange(1);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('C1C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('C1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('C1C', 'a:range(1)=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=0 b=0 c=0 z=0');
    end;
}

// Commit(), Range(1).
codeunit 65526 "LT SQRS C1 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('C1F', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('C1F', 'a');
        Commit();
        Cell.TakeRange(1);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('C1F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('C1F', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('C1F', 'a:range(1)=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=0 b=0 c=0 z=0');
    end;
}

// Commit(), Range(5).
codeunit 65527 "LT SQRS C5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('C5C', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('C5C', 'a');
        Commit();
        Cell.TakeRange(5);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('C5C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('C5C', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('C5C', 'a:range(5)=S+0;cur=S+4; | b:cur=S+4;next=S+5; | c:cur=S+5;next=S+6; | z:cur=S+6; # a=0 b=0 c=0 z=0');
    end;
}

// Commit(), two Nexts.
codeunit 65528 "LT SQRS M2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('M2C', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('M2C', 'a');
        Commit();
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('M2C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('M2C', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('M2C', 'a:next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3; # a=0 b=0 c=0 z=0');
    end;
}

// Commit(), two Nexts.
codeunit 65529 "LT SQRS M2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('M2F', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('M2F', 'a');
        Commit();
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('M2F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('M2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('M2F', 'a:next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3; # a=0 b=0 c=0 z=0');
    end;
}

// Commit(), three Nexts.
codeunit 65530 "LT SQRS M3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('M3C', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('M3C', 'a');
        Commit();
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('M3C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('M3C', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('M3C', 'a:next=S+0;next=S+1;next=S+2;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// Commit(), three Nexts.
codeunit 65531 "LT SQRS M3 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('M3F', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('M3F', 'a');
        Commit();
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('M3F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('M3F', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('M3F', 'a:next=S+0;next=S+1;next=S+2;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// three Commit(), Next.
codeunit 65532 "LT SQRS K3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('K3C', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('K3C', 'a');
        Commit();
        Commit();
        Commit();
        Cell.TakeNext();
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
        Cell.VerifyCell('K3C', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=0 b=0 c=0 z=0');
    end;
}

// three Ranges of 3.
codeunit 65533 "LT SQRS R3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('R3C', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('R3C', 'a');
        Cell.TakeRange(3);
        Cell.TakeRange(3);
        Cell.TakeRange(3);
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
        Cell.VerifyCell('R3C', 'a:range(3)=S+0;range(3)=S+3;range(3)=S+6;cur=S+8; | b:cur=S+8;next=S+9; | c:cur=S+9;next=S+10; | z:cur=S+10; # a=0 b=0 c=0 z=0');
    end;
}

// Next, Range(5).
codeunit 65534 "LT SQRS A5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('A5C', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('A5C', 'a');
        Cell.TakeNext();
        Cell.TakeRange(5);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('A5C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('A5C', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('A5C', 'a:next=S+0;range(5)=S+1;cur=S+5; | b:cur=S+5;next=S+6; | c:cur=S+6;next=S+7; | z:cur=S+7; # a=0 b=0 c=0 z=0');
    end;
}

// Next, Range(5).
codeunit 65535 "LT SQRS A5 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('A5F', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('A5F', 'a');
        Cell.TakeNext();
        Cell.TakeRange(5);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('A5F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('A5F', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('A5F', 'a:next=S+0;range(5)=S+1;cur=S+5; | b:cur=S+5;next=S+6; | c:cur=S+6;next=S+7; | z:cur=S+7; # a=0 b=0 c=0 z=0');
    end;
}

// Commit(), Next, after a test that only reads Current.
codeunit 65536 "LT SQRS E1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('E1C', 100L, 1, false);
    end;

    [Test]
    procedure First_Reads()
    begin
        Cell.ReadOnly('E1C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('E1C', 'a');
        Commit();
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('E1C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('E1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('E1C', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=0 b=0 c=0 z=0');
    end;
}

// Commit(), Next, after a test that only reads Current.
codeunit 65537 "LT SQRS E1 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('E1F', 100L, 1, false);
    end;

    [Test]
    procedure First_Reads()
    begin
        Cell.ReadOnly('E1F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('E1F', 'a');
        Commit();
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('E1F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('E1F', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('E1F', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=0 b=0 c=0 z=0');
    end;
}

// Range(3), after a test that only reads Current.
codeunit 65538 "LT SQRS E2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('E2C', 100L, 1, false);
    end;

    [Test]
    procedure First_Reads()
    begin
        Cell.ReadOnly('E2C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('E2C', 'a');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('E2C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('E2C', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('E2C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// Range(3), after a test that only reads Current.
codeunit 65539 "LT SQRS E2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('E2F', 100L, 1, false);
    end;

    [Test]
    procedure First_Reads()
    begin
        Cell.ReadOnly('E2F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('E2F', 'a');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('E2F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('E2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('E2F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// Range(3), then a guarded run that inserts a row, after an empty test.
codeunit 65540 "LT SQRS U F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('UF', 100L, 1, false);
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('UF', 'a');
        Cell.TakeRange(3);
        Cell.RunRowWriterGuarded();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('UF', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('UF', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('UF', 'a:range(3)=S+0;run=Yes;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

// Range(500), seed 5000000000, drawn before.
codeunit 65541 "LT SQRS Z1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('Z1C', 5000000000L, 1, true);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Z1C', 'a');
        Cell.TakeRange(500);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Z1C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Z1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('Z1C', 'a:range(500)=S+0;cur=S+499; | b:cur=S+499;next=S+500; | c:cur=S+500;next=S+501; | z:cur=S+501; # a=0 b=0 c=0 z=0');
    end;
}

// Next, Range(5), Commit(), Next, drawn before.
codeunit 65542 "LT SQRS Z2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('Z2C', 100L, 1, true);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Z2C', 'a');
        Cell.TakeNext();
        Cell.TakeRange(5);
        Commit();
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Z2C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Z2C', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('Z2C', 'a:next=S+0;range(5)=S+1;next=S+6;cur=S+6; | b:cur=S+6;next=S+7; | c:cur=S+7;next=S+8; | z:cur=S+8; # a=0 b=0 c=0 z=0');
    end;
}

// Next, Range(5), Commit(), Next, drawn before.
codeunit 65543 "LT SQRS Z2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('Z2F', 100L, 1, true);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Z2F', 'a');
        Cell.TakeNext();
        Cell.TakeRange(5);
        Commit();
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Z2F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Z2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('Z2F', 'a:next=S+0;range(5)=S+1;next=S+6;cur=S+6; | b:cur=S+6;next=S+7; | c:cur=S+7;next=S+8; | z:cur=S+8; # a=0 b=0 c=0 z=0');
    end;
}

// Commit(), Range(5), Next, Commit(), Range(2), Next, drawn before.
codeunit 65544 "LT SQRS Z3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('Z3C', 100L, 1, true);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Z3C', 'a');
        Commit();
        Cell.TakeRange(5);
        Cell.TakeNext();
        Commit();
        Cell.TakeRange(2);
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Z3C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Z3C', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('Z3C', 'a:range(5)=S+0;next=S+5;range(2)=S+6;next=S+8;cur=S+8; | b:cur=S+8;next=S+9; | c:cur=S+9;next=S+10; | z:cur=S+10; # a=0 b=0 c=0 z=0');
    end;
}

// Range(50), Commit(), Range(3), seed 0, increment 10.
codeunit 65545 "LT SQRS Z4 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('Z4C', 0L, 10, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Z4C', 'a');
        Cell.TakeRange(50);
        Commit();
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Z4C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Z4C', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('Z4C', 'a:range(50)=S+0;range(3)=S+500;cur=S+520; | b:cur=S+520;next=S+530; | c:cur=S+530;next=S+540; | z:cur=S+540; # a=0 b=0 c=0 z=0');
    end;
}

// ten times Range(4) and Commit().
codeunit 65546 "LT SQRS Z5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('Z5C', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Z5C', 'a');
        Cell.TakeRange(4);
        Commit();
        Cell.TakeRange(4);
        Commit();
        Cell.TakeRange(4);
        Commit();
        Cell.TakeRange(4);
        Commit();
        Cell.TakeRange(4);
        Commit();
        Cell.TakeRange(4);
        Commit();
        Cell.TakeRange(4);
        Commit();
        Cell.TakeRange(4);
        Commit();
        Cell.TakeRange(4);
        Commit();
        Cell.TakeRange(4);
        Commit();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Z5C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Z5C', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('Z5C', 'a:range(4)=S+0;range(4)=S+4;range(4)=S+8;range(4)=S+12;range(4)=S+16;range(4)=S+20;range(4)=S+24;range(4)=S+28;range(4)=S+32;range(4)=S+36;cur=S+39; | b:cur=S+39;next=S+40; | c:cur=S+40;next=S+41; | z:cur=S+41; # a=0 b=0 c=0 z=0');
    end;
}

// Range(0) in a TryFunction, Commit(), Next, Range(5), drawn before.
codeunit 65547 "LT SQRS Z6 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('Z6C', 100L, 1, true);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Z6C', 'a');
        Cell.TakeInvalidRange();
        Commit();
        Cell.TakeNext();
        Cell.TakeRange(5);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Z6C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Z6C', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('Z6C', 'a:tryrange(0)=error;next=S+0;range(5)=S+1;cur=S+5; | b:cur=S+5;next=S+6; | c:cur=S+6;next=S+7; | z:cur=S+7; # a=0 b=0 c=0 z=0');
    end;
}

// Commit(), Next, Range(7), Commit(), after an empty test, drawn before.
codeunit 65548 "LT SQRS Z7 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";

    trigger OnRun()
    begin
        Cell.Make('Z7C', 100L, 1, true);
    end;

    [Test]
    procedure First_DoesNothing()
    begin
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('Z7C', 'a');
        Commit();
        Cell.TakeNext();
        Cell.TakeRange(7);
        Commit();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('Z7C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('Z7C', 'c');
    end;

    [Test]
    procedure Z_Report()
    begin
        Cell.VerifyCell('Z7C', 'a:next=S+0;range(7)=S+1;cur=S+7; | b:cur=S+7;next=S+8; | c:cur=S+8;next=S+9; | z:cur=S+9; # a=0 b=0 c=0 z=0');
    end;
}
