// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-requiredtestisolation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (AL Runner issue 10628): what a LATER test codeunit reads of a number sequence after a passing test restarted, deleted or
//   inserted it, with and without draws, and after a codeunit whose OnRun writes rows, under Function isolation.
//
// Shape of a cell: a writer and two readers, three test codeunits with ids in that order: "SQLR <cell> <C|F> Writer", "Reader 1",
//   "Reader 2". C = a company-specific sequence (the overloads without CompanySpecific), F = CompanySpecific = false.
//   - "SQLR Setup" (66161) makes every sequence with seed 100 and increment 1, with RequiredTestIsolation = Disabled, and commits, so it
//     exists before the writer begins. I1 and I2 have none: their test A inserts it. No OnRun of a cell touches a sequence.
//   - Test A of the writer does the steps of the cell and passes. It inserts one row after the last sequence step and before a
//     closing Commit(), so that Commit() commits the row too. Then it notes Exists, Current and the rows. After a closing Commit() it
//     does not count the rows ('a=not read'), so that no table access follows the Commit().
//   - Reader 1 reads the rows, Exists and Current, then takes one Next. Reader 2, a later codeunit, reads the same before its own Next and
//     then takes one. Their reading tests pass and write no row. Z_Report of reader 2 asserts the readings of the cell;
//     it runs after the last reading, and it makes no NumberSequence call and reads no table.
//   - Every reading and draw checks Exists first. 'missing' = the sequence does not exist, and then there is no draw.
// Cells, test A:
//   K1 Next, Next. The control: SeqNextLaterCodeunit.al (pull request 1957) and SeqRangeCommitFunction.al (pull request 2242) have it.
//   S1 Restart(500). S2 Next, Next, Restart(500). S3 Restart(500), Next, Next. S4 Next, Next, Restart(500), Next, Commit().
//   D1 Delete. D2 Next, Next, Delete. D3 Delete, Insert(900), Next, Next. D4 Next, Next, Delete, Insert(900), Next, Commit().
//   I1 Insert(100) of a new name, Next, Next. I2 as I1, then Commit().
//   W1 as S2, and a passing test B of the same codeunit reads like a reader and takes one Next. B writes no row.
//   O1 OnRun inserts a row; Next, Next. O2 OnRun inserts a row and commits; Next, Next. O3 as O1; Next, Next, Restart(500).
// How to read a report. 'numbers' has one part per test in the order they ran, with the numbers as BC returned them:
//   a = the writer, b = test B of W1, r1 and r2 = the readers. next = the number Next returned; cur = Current.
//   - Nothing was undone between the two readers when r2's cur is the number that r1's Next returned and r2's next is one step more.
//   - A fresh sequence has Current 100 before the first Next and also after it. So every cell that draws takes at least two numbers,
//     and every reader takes a Next.
//   - Two parts 'a', or a first next of K1 other than 100, mean that the sequence was used before, for example by a repeated run.
//   'rows' has the rows of the cell at the end of A and at the start of B and of the readers. In O1 to O3 the rows of OnRun are counted
//   apart (test=, onrun=), and 'onrun: found N' is the number of OnRun rows of the cell that OnRun found when it started. It is
//   more than 0 when OnRun ran before and its row stayed, for example in the discovery pass of 27.5. Each OnRun row gets the next free key.
// Needs a fresh database: "SQLR Setup" commits the sequences, so a second run on the same database shifts every reading.
// Measured (CI run 49478828907, the last head of pull request 2247; 28.5 and 29.0 agree in every cell, and so do the two kinds of sequence):
//   - Function isolation, 28.5 and 29.0. The numbers that a test drew before it changed the sequence stay taken for the later codeunits
//     (K1, S2, S4, D2, D4, O3: the reader finds 101). Restart and Delete are undone (S1, D1), with every number drawn after them (S3, S4,
//     D3, D4) and the Insert that followed a Delete. A sequence that a test inserted under a new name is missing (I1, I2). A closing
//     Commit() changes none of it (S4, D4, I2).
//   - W1: the undo comes at the end of the test. Test B of the same codeunit finds 101 and takes 102, and the readers continue after it.
//   - O1 to O3: rows that OnRun inserts, committed or not, change no number.
//   - No undo comes later: reader 2 finds the number that reader 1 took, in every cell.
//   - No row of a test or of OnRun reaches a reader.
//   - 27.5 (130450, Codeunit isolation) has the same numbers in every cell but W1: there the undo comes at the end of the codeunit, so B
//     finds 500 and takes 500, and the readers find 101. In O1 to O3 OnRun finds one row of an earlier run of OnRun (the discovery pass
//     of that leg, see SeqNextHubFunction.al), and that row stays for the readers.
//   - The BC28PLUS guards (W1, and the rows of O1 to O3) mark the test runner route, not a difference between BC versions. The Windows
//     nightly runs the corpus under 130450 and defines BC28PLUS too, so these cells are expected to fail there (issue 1776).
// Which isolation each CI leg gives these codeunits:
//   - 28.5 and 29.0: Function. A test codeunit with TestPermissions = Disabled, no test handlers and no expected-error statement runs
//     through the service tier's TestRunnerHub, which takes the isolation from RequiredTestIsolation. SeqCompanyBoundaryFunction.al
//     and RqIsolationModes.al (this folder) assert under BC28PLUS that it applies Function isolation in this CI.
//   - 27.5: Codeunit. It has no TestRunnerHub, so the codeunits run under 130450 (TestIsolation = Codeunit), which takes no account of
//     RequiredTestIsolation. A 27.5 reading of this file is never a Function-isolation reading.
// Neighbours: SeqNextHubFunction.al E4, E5 (Restart and Delete read by the next test of the SAME codeunit, on the hub). SeqCarry.al
//   (Restart, Delete and Insert read by later codeunits, under 130450). SeqRestartRollback.al (pull request 2065: a rollback inside the
//   test after Restart or Delete, under 130450). SqCommitFail.al B1 to B6 and SqFailedRoutes.al of the isolation probe app (failed
//   tests).
// Not measured: Restart without a seed; a row inserted before the sequence step; a Commit() between the steps; Restart, Delete or Insert
//   in OnRun; an OnRun that draws; a reader on the other test runner route than the writer; IsolatedStorage; a
//   test that fails (such a test cannot be part of this corpus).
// Object ids 66158-66251.
// BC versions: 27, 28, 29 by CI

// local object: the rows that the cells write; the tests commit and the probe counts what each codeunit leaves.
table 66158 "SQLR Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Cell; Code[10]) { }
        field(2; "By OnRun"; Boolean) { }
        field(3; Id; Integer) { }
    }

    keys
    {
        key(PK; Cell, "By OnRun", Id) { Clustered = true; }
    }
}

// singleinstance-shared-on-purpose: the log of every cell of this file. The writer and the readers of a cell are different test codeunits, and the end of a test rolls tables back, not this log. Each cell writes and reads only its own entry.
codeunit 66159 "SQLR Log"
{
    SingleInstance = true;

    var
        NumberLines: Dictionary of [Text, Text];
        RowLines: Dictionary of [Text, Text];

    procedure Add(CellName: Text; NumberLine: Text; RowLine: Text)
    begin
        Append(NumberLines, CellName, NumberLine);
        Append(RowLines, CellName, RowLine);
    end;

    procedure AddRows(CellName: Text; RowLine: Text)
    begin
        Append(RowLines, CellName, RowLine);
    end;

    procedure Numbers(CellName: Text): Text
    begin
        exit(Read(NumberLines, CellName));
    end;

    procedure Rows(CellName: Text): Text
    begin
        exit(Read(RowLines, CellName));
    end;

    local procedure Append(var Target: Dictionary of [Text, Text]; CellName: Text; Value: Text)
    var
        Old: Text;
    begin
        if Target.Get(CellName, Old) then
            Target.Set(CellName, Old + ' | ' + Value)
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

// The steps of the cells. The sequence of cell K1C is 'SQLR-K1C'; the last letter is its kind (C or F).
codeunit 66160 "SQLR Cell"
{
    var
        Log: Codeunit "SQLR Log";
        CellName: Text;
        Line: Text;
        StepName: Text;
        SequenceExists: Boolean;

    // The cells whose sequence the setup codeunit makes. I1 and I2 are not here: their test inserts it.
    procedure CellsWithSequence() Names: List of [Text]
    begin
        Names.AddRange('K1C', 'S1C', 'S2C', 'S3C', 'S4C', 'D1C', 'D2C', 'D3C', 'D4C', 'W1C', 'O1C', 'O2C');
        Names.AddRange('O3C', 'K1F', 'S1F', 'S2F', 'S3F', 'S4F', 'D1F', 'D2F', 'D3F', 'D4F', 'W1F', 'O1F');
        Names.AddRange('O2F', 'O3F');
    end;

    procedure Make(NewCellName: Text)
    begin
        Use(NewCellName);
        if not SequenceExists then
            InsertSequence(100);
    end;

    procedure ExistsNow(NewCellName: Text): Boolean
    begin
        Use(NewCellName);
        exit(SequenceExists);
    end;

    // The start of a test: Exists is read once here; after that only the steps of the cell stand between it and Close.
    procedure Open(NewCellName: Text; NewStepName: Text)
    begin
        Use(NewCellName);
        StepName := NewStepName;
        Line := StepName + ':';
        if not SequenceExists then
            Line += 'missing;';
    end;

    procedure TakeNext()
    begin
        if not SequenceExists then
            exit;
        if CompanySpecificDefault() then
            Note('next', NumberSequence.Next(SequenceName()))
        else
            Note('next', NumberSequence.Next(SequenceName(), false));
    end;

    procedure RestartAt(Seed: BigInteger)
    begin
        if not SequenceExists then
            exit;
        if CompanySpecificDefault() then
            NumberSequence.Restart(SequenceName(), Seed)
        else
            NumberSequence.Restart(SequenceName(), Seed, false);
        Line += 'restart(' + Format(Seed) + ');';
    end;

    procedure DeleteSequence()
    begin
        if not SequenceExists then
            exit;
        if CompanySpecificDefault() then
            NumberSequence.Delete(SequenceName())
        else
            NumberSequence.Delete(SequenceName(), false);
        SequenceExists := false;
        Line += 'delete;';
    end;

    procedure InsertSequence(Seed: BigInteger)
    begin
        if SequenceExists then begin
            Line += 'insert skipped, exists;';
            exit;
        end;
        if CompanySpecificDefault() then
            NumberSequence.Insert(SequenceName(), Seed, 1)
        else
            NumberSequence.Insert(SequenceName(), Seed, 1, false);
        SequenceExists := true;
        Line += 'insert(' + Format(Seed) + ');';
    end;

    local procedure Note(What: Text; Value: BigInteger)
    begin
        Line += What + '=' + Format(Value) + ';';
    end;

    // The row of a test.
    procedure InsertRow()
    begin
        AddRow(false);
    end;

    // OnRun of O1 to O3: one row under a key of its own, also when OnRun ran before. It makes no NumberSequence call.
    procedure InsertOnRunRow(NewCellName: Text)
    begin
        CellName := NewCellName;
        Log.AddRows(CellName, 'onrun: found ' + Format(RowCount(true)));
        AddRow(true);
    end;

    // The end of a test that changes the sequence: the state right after its steps goes to the log.
    procedure Close()
    begin
        Use(CellName);
        ReadCurrent();
        Log.Add(CellName, Line, RowText());
    end;

    // As Close, without any table access: for a cell whose test ends in Commit(), or must not touch a table.
    procedure CloseWithoutTable()
    begin
        Use(CellName);
        ReadCurrent();
        Log.Add(CellName, Line, StepName + '=not read');
    end;

    // A reader: rows, Exists, Current, then one Next. The row count is read first.
    procedure ReadThenNext(NewCellName: Text; NewStepName: Text)
    var
        RowsAtStart: Text;
    begin
        CellName := NewCellName;
        StepName := NewStepName;
        RowsAtStart := RowText();
        Open(NewCellName, NewStepName);
        ReadCurrent();
        TakeNext();
        Log.Add(CellName, Line, RowsAtStart);
    end;

    // The report of a cell. It makes no NumberSequence call and reads no table.
    procedure Report(CellToReport: Text; var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('numbers', Log.Numbers(CellToReport));
        Observer.Observe('rows', Log.Rows(CellToReport));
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
        exit('SQLR-' + CellName);
    end;

    local procedure CompanySpecificDefault(): Boolean
    begin
        exit(CellName.EndsWith('C'));
    end;

    local procedure ReadCurrent()
    begin
        if not SequenceExists then begin
            if not Line.EndsWith('missing;') then
                Line += 'missing;';
            exit;
        end;
        if CompanySpecificDefault() then
            Note('cur', NumberSequence.Current(SequenceName()))
        else
            Note('cur', NumberSequence.Current(SequenceName(), false));
    end;

    local procedure AddRow(ByOnRun: Boolean)
    var
        Row: Record "SQLR Row";
    begin
        Row.SetRange(Cell, CellName);
        Row.SetRange("By OnRun", ByOnRun);
        if not Row.FindLast() then begin
            Row.Cell := CopyStr(CellName, 1, MaxStrLen(Row.Cell));
            Row."By OnRun" := ByOnRun;
        end;
        Row.Id += 1;
        Row.Insert();
    end;

    local procedure RowText(): Text
    begin
        if CellName.StartsWith('O') then
            exit(StepName + ': test=' + Format(RowCount(false)) + ' onrun=' + Format(RowCount(true)));
        exit(StepName + '=' + Format(RowCount(false)));
    end;

    local procedure RowCount(ByOnRun: Boolean): Integer
    var
        Row: Record "SQLR Row";
    begin
        Row.SetRange(Cell, CellName);
        Row.SetRange("By OnRun", ByOnRun);
        exit(Row.Count());
    end;
}

codeunit 66161 "SQLR Setup"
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
        Cell: Codeunit "SQLR Cell";
        Name: Text;
    begin
        foreach Name in Cell.CellsWithSequence() do
            Cell.Make(Name);
    end;

    [Test]
    procedure Setup_SequencesExist()
    var
        Cell: Codeunit "SQLR Cell";
        Observer: Codeunit "Probe Observer";
        Name: Text;
        Missing: Text;
    begin
        MakeAll();
        foreach Name in Cell.CellsWithSequence() do
            if not Cell.ExistsNow(Name) then
                Missing += Name + ' ';
        Observer.Observe('missing', Missing);
        Observer.Expect('missing', '');
        Observer.Verify();
    end;
}

codeunit 66162 "SQLR K1 C Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    // Next twice.
    [Test]
    procedure A_Change()
    begin
        Cell.Open('K1C', 'a');
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.Close();
    end;
}

codeunit 66163 "SQLR K1 C Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('K1C', 'r1');
    end;
}

codeunit 66164 "SQLR K1 C Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('K1C', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('K1C', Observer);
        Observer.Expect('numbers', 'a:next=100;next=101;cur=101; | r1:cur=101;next=102; | r2:cur=102;next=103;');
        Observer.Expect('rows', 'a=1 | r1=0 | r2=0');
        Observer.Verify();
    end;
}

codeunit 66165 "SQLR S1 C Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    // Restart(500).
    [Test]
    procedure A_Change()
    begin
        Cell.Open('S1C', 'a');
        Cell.RestartAt(500);
        Cell.InsertRow();
        Cell.Close();
    end;
}

codeunit 66166 "SQLR S1 C Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('S1C', 'r1');
    end;
}

codeunit 66167 "SQLR S1 C Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('S1C', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('S1C', Observer);
        Observer.Expect('numbers', 'a:restart(500);cur=500; | r1:cur=100;next=100; | r2:cur=100;next=101;');
        Observer.Expect('rows', 'a=1 | r1=0 | r2=0');
        Observer.Verify();
    end;
}

codeunit 66168 "SQLR S2 C Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    // Next twice, then Restart(500).
    [Test]
    procedure A_Change()
    begin
        Cell.Open('S2C', 'a');
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.RestartAt(500);
        Cell.InsertRow();
        Cell.Close();
    end;
}

codeunit 66169 "SQLR S2 C Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('S2C', 'r1');
    end;
}

codeunit 66170 "SQLR S2 C Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('S2C', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('S2C', Observer);
        Observer.Expect('numbers', 'a:next=100;next=101;restart(500);cur=500; | r1:cur=101;next=102; | r2:cur=102;next=103;');
        Observer.Expect('rows', 'a=1 | r1=0 | r2=0');
        Observer.Verify();
    end;
}

codeunit 66171 "SQLR S3 C Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    // Restart(500), then Next twice.
    [Test]
    procedure A_Change()
    begin
        Cell.Open('S3C', 'a');
        Cell.RestartAt(500);
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.Close();
    end;
}

codeunit 66172 "SQLR S3 C Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('S3C', 'r1');
    end;
}

codeunit 66173 "SQLR S3 C Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('S3C', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('S3C', Observer);
        Observer.Expect('numbers', 'a:restart(500);next=500;next=501;cur=501; | r1:cur=100;next=100; | r2:cur=100;next=101;');
        Observer.Expect('rows', 'a=1 | r1=0 | r2=0');
        Observer.Verify();
    end;
}

codeunit 66174 "SQLR S4 C Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    // Next twice, Restart(500), Next, then Commit().
    [Test]
    procedure A_Change()
    begin
        Cell.Open('S4C', 'a');
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.RestartAt(500);
        Cell.TakeNext();
        Cell.InsertRow();
        Commit();
        Cell.CloseWithoutTable();
    end;
}

codeunit 66175 "SQLR S4 C Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('S4C', 'r1');
    end;
}

codeunit 66176 "SQLR S4 C Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('S4C', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('S4C', Observer);
        Observer.Expect('numbers', 'a:next=100;next=101;restart(500);next=500;cur=500; | r1:cur=101;next=102; | r2:cur=102;next=103;');
        Observer.Expect('rows', 'a=not read | r1=0 | r2=0');
        Observer.Verify();
    end;
}

codeunit 66177 "SQLR D1 C Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    // Delete.
    [Test]
    procedure A_Change()
    begin
        Cell.Open('D1C', 'a');
        Cell.DeleteSequence();
        Cell.InsertRow();
        Cell.Close();
    end;
}

codeunit 66178 "SQLR D1 C Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('D1C', 'r1');
    end;
}

codeunit 66179 "SQLR D1 C Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('D1C', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('D1C', Observer);
        Observer.Expect('numbers', 'a:delete;missing; | r1:cur=100;next=100; | r2:cur=100;next=101;');
        Observer.Expect('rows', 'a=1 | r1=0 | r2=0');
        Observer.Verify();
    end;
}

codeunit 66180 "SQLR D2 C Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    // Next twice, then Delete.
    [Test]
    procedure A_Change()
    begin
        Cell.Open('D2C', 'a');
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.DeleteSequence();
        Cell.InsertRow();
        Cell.Close();
    end;
}

codeunit 66181 "SQLR D2 C Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('D2C', 'r1');
    end;
}

codeunit 66182 "SQLR D2 C Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('D2C', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('D2C', Observer);
        Observer.Expect('numbers', 'a:next=100;next=101;delete;missing; | r1:cur=101;next=102; | r2:cur=102;next=103;');
        Observer.Expect('rows', 'a=1 | r1=0 | r2=0');
        Observer.Verify();
    end;
}

codeunit 66183 "SQLR D3 C Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    // Delete, Insert with seed 900, then Next twice.
    [Test]
    procedure A_Change()
    begin
        Cell.Open('D3C', 'a');
        Cell.DeleteSequence();
        Cell.InsertSequence(900);
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.Close();
    end;
}

codeunit 66184 "SQLR D3 C Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('D3C', 'r1');
    end;
}

codeunit 66185 "SQLR D3 C Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('D3C', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('D3C', Observer);
        Observer.Expect('numbers', 'a:delete;insert(900);next=900;next=901;cur=901; | r1:cur=100;next=100; | r2:cur=100;next=101;');
        Observer.Expect('rows', 'a=1 | r1=0 | r2=0');
        Observer.Verify();
    end;
}

codeunit 66186 "SQLR D4 C Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    // Next twice, Delete, Insert with seed 900, Next, then Commit().
    [Test]
    procedure A_Change()
    begin
        Cell.Open('D4C', 'a');
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.DeleteSequence();
        Cell.InsertSequence(900);
        Cell.TakeNext();
        Cell.InsertRow();
        Commit();
        Cell.CloseWithoutTable();
    end;
}

codeunit 66187 "SQLR D4 C Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('D4C', 'r1');
    end;
}

codeunit 66188 "SQLR D4 C Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('D4C', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('D4C', Observer);
        Observer.Expect('numbers', 'a:next=100;next=101;delete;insert(900);next=900;cur=900; | r1:cur=101;next=102; | r2:cur=102;next=103;');
        Observer.Expect('rows', 'a=not read | r1=0 | r2=0');
        Observer.Verify();
    end;
}

codeunit 66189 "SQLR I1 C Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    // Insert of a new name, then Next twice.
    [Test]
    procedure A_Change()
    begin
        Cell.Open('I1C', 'a');
        Cell.InsertSequence(100);
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.Close();
    end;
}

codeunit 66190 "SQLR I1 C Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('I1C', 'r1');
    end;
}

codeunit 66191 "SQLR I1 C Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('I1C', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('I1C', Observer);
        Observer.Expect('numbers', 'a:missing;insert(100);next=100;next=101;cur=101; | r1:missing; | r2:missing;');
        Observer.Expect('rows', 'a=1 | r1=0 | r2=0');
        Observer.Verify();
    end;
}

codeunit 66192 "SQLR I2 C Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    // Insert of a new name, Next twice, then Commit().
    [Test]
    procedure A_Change()
    begin
        Cell.Open('I2C', 'a');
        Cell.InsertSequence(100);
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.InsertRow();
        Commit();
        Cell.CloseWithoutTable();
    end;
}

codeunit 66193 "SQLR I2 C Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('I2C', 'r1');
    end;
}

codeunit 66194 "SQLR I2 C Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('I2C', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('I2C', Observer);
        Observer.Expect('numbers', 'a:missing;insert(100);next=100;next=101;cur=101; | r1:missing; | r2:missing;');
        Observer.Expect('rows', 'a=not read | r1=0 | r2=0');
        Observer.Verify();
    end;
}

codeunit 66195 "SQLR W1 C Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    // Next twice, then Restart(500). Test B takes one Next.
    [Test]
    procedure A_Change()
    begin
        Cell.Open('W1C', 'a');
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.RestartAt(500);
        Cell.InsertRow();
        Cell.Close();
    end;

    [Test]
    procedure B_ReadThenNext()
    begin
        Cell.ReadThenNext('W1C', 'b');
    end;
}

codeunit 66196 "SQLR W1 C Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('W1C', 'r1');
    end;
}

codeunit 66197 "SQLR W1 C Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('W1C', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('W1C', Observer);
#if BC28PLUS
        Observer.Expect('numbers', 'a:next=100;next=101;restart(500);cur=500; | b:cur=101;next=102; | r1:cur=102;next=103; | r2:cur=103;next=104;');
#else
        Observer.Expect('numbers', 'a:next=100;next=101;restart(500);cur=500; | b:cur=500;next=500; | r1:cur=101;next=102; | r2:cur=102;next=103;');
#endif
#if BC28PLUS
        Observer.Expect('rows', 'a=1 | b=0 | r1=0 | r2=0');
#else
        Observer.Expect('rows', 'a=1 | b=1 | r1=0 | r2=0');
#endif
        Observer.Verify();
    end;
}

codeunit 66198 "SQLR O1 C Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    trigger OnRun()
    var
        OnRunCell: Codeunit "SQLR Cell";
    begin
        OnRunCell.InsertOnRunRow('O1C');
    end;

    var
        Cell: Codeunit "SQLR Cell";

    // OnRun inserts a row. Test A: Next twice.
    [Test]
    procedure A_Change()
    begin
        Cell.Open('O1C', 'a');
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.Close();
    end;
}

codeunit 66199 "SQLR O1 C Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('O1C', 'r1');
    end;
}

codeunit 66200 "SQLR O1 C Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('O1C', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('O1C', Observer);
        Observer.Expect('numbers', 'a:next=100;next=101;cur=101; | r1:cur=101;next=102; | r2:cur=102;next=103;');
#if BC28PLUS
        Observer.Expect('rows', 'onrun: found 0 | a: test=1 onrun=1 | r1: test=0 onrun=0 | r2: test=0 onrun=0');
#else
        Observer.Expect('rows', 'onrun: found 1 | a: test=1 onrun=2 | r1: test=0 onrun=1 | r2: test=0 onrun=1');
#endif
        Observer.Verify();
    end;
}

codeunit 66201 "SQLR O2 C Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    trigger OnRun()
    var
        OnRunCell: Codeunit "SQLR Cell";
    begin
        OnRunCell.InsertOnRunRow('O2C');
        Commit();
    end;

    var
        Cell: Codeunit "SQLR Cell";

    // OnRun inserts a row and commits. Test A: Next twice.
    [Test]
    procedure A_Change()
    begin
        Cell.Open('O2C', 'a');
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.Close();
    end;
}

codeunit 66202 "SQLR O2 C Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('O2C', 'r1');
    end;
}

codeunit 66203 "SQLR O2 C Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('O2C', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('O2C', Observer);
        Observer.Expect('numbers', 'a:next=100;next=101;cur=101; | r1:cur=101;next=102; | r2:cur=102;next=103;');
#if BC28PLUS
        Observer.Expect('rows', 'onrun: found 0 | a: test=1 onrun=1 | r1: test=0 onrun=0 | r2: test=0 onrun=0');
#else
        Observer.Expect('rows', 'onrun: found 1 | a: test=1 onrun=2 | r1: test=0 onrun=1 | r2: test=0 onrun=1');
#endif
        Observer.Verify();
    end;
}

codeunit 66204 "SQLR O3 C Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    trigger OnRun()
    var
        OnRunCell: Codeunit "SQLR Cell";
    begin
        OnRunCell.InsertOnRunRow('O3C');
    end;

    var
        Cell: Codeunit "SQLR Cell";

    // OnRun inserts a row. Test A: Next twice, then Restart(500).
    [Test]
    procedure A_Change()
    begin
        Cell.Open('O3C', 'a');
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.RestartAt(500);
        Cell.InsertRow();
        Cell.Close();
    end;
}

codeunit 66205 "SQLR O3 C Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('O3C', 'r1');
    end;
}

codeunit 66206 "SQLR O3 C Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('O3C', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('O3C', Observer);
        Observer.Expect('numbers', 'a:next=100;next=101;restart(500);cur=500; | r1:cur=101;next=102; | r2:cur=102;next=103;');
#if BC28PLUS
        Observer.Expect('rows', 'onrun: found 0 | a: test=1 onrun=1 | r1: test=0 onrun=0 | r2: test=0 onrun=0');
#else
        Observer.Expect('rows', 'onrun: found 1 | a: test=1 onrun=2 | r1: test=0 onrun=1 | r2: test=0 onrun=1');
#endif
        Observer.Verify();
    end;
}

codeunit 66207 "SQLR K1 F Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    // Next twice.
    [Test]
    procedure A_Change()
    begin
        Cell.Open('K1F', 'a');
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.Close();
    end;
}

codeunit 66208 "SQLR K1 F Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('K1F', 'r1');
    end;
}

codeunit 66209 "SQLR K1 F Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('K1F', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('K1F', Observer);
        Observer.Expect('numbers', 'a:next=100;next=101;cur=101; | r1:cur=101;next=102; | r2:cur=102;next=103;');
        Observer.Expect('rows', 'a=1 | r1=0 | r2=0');
        Observer.Verify();
    end;
}

codeunit 66210 "SQLR S1 F Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    // Restart(500).
    [Test]
    procedure A_Change()
    begin
        Cell.Open('S1F', 'a');
        Cell.RestartAt(500);
        Cell.InsertRow();
        Cell.Close();
    end;
}

codeunit 66211 "SQLR S1 F Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('S1F', 'r1');
    end;
}

codeunit 66212 "SQLR S1 F Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('S1F', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('S1F', Observer);
        Observer.Expect('numbers', 'a:restart(500);cur=500; | r1:cur=100;next=100; | r2:cur=100;next=101;');
        Observer.Expect('rows', 'a=1 | r1=0 | r2=0');
        Observer.Verify();
    end;
}

codeunit 66213 "SQLR S2 F Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    // Next twice, then Restart(500).
    [Test]
    procedure A_Change()
    begin
        Cell.Open('S2F', 'a');
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.RestartAt(500);
        Cell.InsertRow();
        Cell.Close();
    end;
}

codeunit 66214 "SQLR S2 F Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('S2F', 'r1');
    end;
}

codeunit 66215 "SQLR S2 F Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('S2F', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('S2F', Observer);
        Observer.Expect('numbers', 'a:next=100;next=101;restart(500);cur=500; | r1:cur=101;next=102; | r2:cur=102;next=103;');
        Observer.Expect('rows', 'a=1 | r1=0 | r2=0');
        Observer.Verify();
    end;
}

codeunit 66216 "SQLR S3 F Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    // Restart(500), then Next twice.
    [Test]
    procedure A_Change()
    begin
        Cell.Open('S3F', 'a');
        Cell.RestartAt(500);
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.Close();
    end;
}

codeunit 66217 "SQLR S3 F Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('S3F', 'r1');
    end;
}

codeunit 66218 "SQLR S3 F Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('S3F', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('S3F', Observer);
        Observer.Expect('numbers', 'a:restart(500);next=500;next=501;cur=501; | r1:cur=100;next=100; | r2:cur=100;next=101;');
        Observer.Expect('rows', 'a=1 | r1=0 | r2=0');
        Observer.Verify();
    end;
}

codeunit 66219 "SQLR S4 F Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    // Next twice, Restart(500), Next, then Commit().
    [Test]
    procedure A_Change()
    begin
        Cell.Open('S4F', 'a');
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.RestartAt(500);
        Cell.TakeNext();
        Cell.InsertRow();
        Commit();
        Cell.CloseWithoutTable();
    end;
}

codeunit 66220 "SQLR S4 F Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('S4F', 'r1');
    end;
}

codeunit 66221 "SQLR S4 F Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('S4F', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('S4F', Observer);
        Observer.Expect('numbers', 'a:next=100;next=101;restart(500);next=500;cur=500; | r1:cur=101;next=102; | r2:cur=102;next=103;');
        Observer.Expect('rows', 'a=not read | r1=0 | r2=0');
        Observer.Verify();
    end;
}

codeunit 66222 "SQLR D1 F Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    // Delete.
    [Test]
    procedure A_Change()
    begin
        Cell.Open('D1F', 'a');
        Cell.DeleteSequence();
        Cell.InsertRow();
        Cell.Close();
    end;
}

codeunit 66223 "SQLR D1 F Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('D1F', 'r1');
    end;
}

codeunit 66224 "SQLR D1 F Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('D1F', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('D1F', Observer);
        Observer.Expect('numbers', 'a:delete;missing; | r1:cur=100;next=100; | r2:cur=100;next=101;');
        Observer.Expect('rows', 'a=1 | r1=0 | r2=0');
        Observer.Verify();
    end;
}

codeunit 66225 "SQLR D2 F Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    // Next twice, then Delete.
    [Test]
    procedure A_Change()
    begin
        Cell.Open('D2F', 'a');
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.DeleteSequence();
        Cell.InsertRow();
        Cell.Close();
    end;
}

codeunit 66226 "SQLR D2 F Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('D2F', 'r1');
    end;
}

codeunit 66227 "SQLR D2 F Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('D2F', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('D2F', Observer);
        Observer.Expect('numbers', 'a:next=100;next=101;delete;missing; | r1:cur=101;next=102; | r2:cur=102;next=103;');
        Observer.Expect('rows', 'a=1 | r1=0 | r2=0');
        Observer.Verify();
    end;
}

codeunit 66228 "SQLR D3 F Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    // Delete, Insert with seed 900, then Next twice.
    [Test]
    procedure A_Change()
    begin
        Cell.Open('D3F', 'a');
        Cell.DeleteSequence();
        Cell.InsertSequence(900);
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.Close();
    end;
}

codeunit 66229 "SQLR D3 F Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('D3F', 'r1');
    end;
}

codeunit 66230 "SQLR D3 F Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('D3F', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('D3F', Observer);
        Observer.Expect('numbers', 'a:delete;insert(900);next=900;next=901;cur=901; | r1:cur=100;next=100; | r2:cur=100;next=101;');
        Observer.Expect('rows', 'a=1 | r1=0 | r2=0');
        Observer.Verify();
    end;
}

codeunit 66231 "SQLR D4 F Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    // Next twice, Delete, Insert with seed 900, Next, then Commit().
    [Test]
    procedure A_Change()
    begin
        Cell.Open('D4F', 'a');
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.DeleteSequence();
        Cell.InsertSequence(900);
        Cell.TakeNext();
        Cell.InsertRow();
        Commit();
        Cell.CloseWithoutTable();
    end;
}

codeunit 66232 "SQLR D4 F Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('D4F', 'r1');
    end;
}

codeunit 66233 "SQLR D4 F Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('D4F', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('D4F', Observer);
        Observer.Expect('numbers', 'a:next=100;next=101;delete;insert(900);next=900;cur=900; | r1:cur=101;next=102; | r2:cur=102;next=103;');
        Observer.Expect('rows', 'a=not read | r1=0 | r2=0');
        Observer.Verify();
    end;
}

codeunit 66234 "SQLR I1 F Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    // Insert of a new name, then Next twice.
    [Test]
    procedure A_Change()
    begin
        Cell.Open('I1F', 'a');
        Cell.InsertSequence(100);
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.Close();
    end;
}

codeunit 66235 "SQLR I1 F Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('I1F', 'r1');
    end;
}

codeunit 66236 "SQLR I1 F Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('I1F', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('I1F', Observer);
        Observer.Expect('numbers', 'a:missing;insert(100);next=100;next=101;cur=101; | r1:missing; | r2:missing;');
        Observer.Expect('rows', 'a=1 | r1=0 | r2=0');
        Observer.Verify();
    end;
}

codeunit 66237 "SQLR I2 F Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    // Insert of a new name, Next twice, then Commit().
    [Test]
    procedure A_Change()
    begin
        Cell.Open('I2F', 'a');
        Cell.InsertSequence(100);
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.InsertRow();
        Commit();
        Cell.CloseWithoutTable();
    end;
}

codeunit 66238 "SQLR I2 F Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('I2F', 'r1');
    end;
}

codeunit 66239 "SQLR I2 F Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('I2F', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('I2F', Observer);
        Observer.Expect('numbers', 'a:missing;insert(100);next=100;next=101;cur=101; | r1:missing; | r2:missing;');
        Observer.Expect('rows', 'a=not read | r1=0 | r2=0');
        Observer.Verify();
    end;
}

codeunit 66240 "SQLR W1 F Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    // Next twice, then Restart(500). Test B takes one Next.
    [Test]
    procedure A_Change()
    begin
        Cell.Open('W1F', 'a');
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.RestartAt(500);
        Cell.InsertRow();
        Cell.Close();
    end;

    [Test]
    procedure B_ReadThenNext()
    begin
        Cell.ReadThenNext('W1F', 'b');
    end;
}

codeunit 66241 "SQLR W1 F Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('W1F', 'r1');
    end;
}

codeunit 66242 "SQLR W1 F Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('W1F', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('W1F', Observer);
#if BC28PLUS
        Observer.Expect('numbers', 'a:next=100;next=101;restart(500);cur=500; | b:cur=101;next=102; | r1:cur=102;next=103; | r2:cur=103;next=104;');
#else
        Observer.Expect('numbers', 'a:next=100;next=101;restart(500);cur=500; | b:cur=500;next=500; | r1:cur=101;next=102; | r2:cur=102;next=103;');
#endif
#if BC28PLUS
        Observer.Expect('rows', 'a=1 | b=0 | r1=0 | r2=0');
#else
        Observer.Expect('rows', 'a=1 | b=1 | r1=0 | r2=0');
#endif
        Observer.Verify();
    end;
}

codeunit 66243 "SQLR O1 F Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    trigger OnRun()
    var
        OnRunCell: Codeunit "SQLR Cell";
    begin
        OnRunCell.InsertOnRunRow('O1F');
    end;

    var
        Cell: Codeunit "SQLR Cell";

    // OnRun inserts a row. Test A: Next twice.
    [Test]
    procedure A_Change()
    begin
        Cell.Open('O1F', 'a');
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.Close();
    end;
}

codeunit 66244 "SQLR O1 F Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('O1F', 'r1');
    end;
}

codeunit 66245 "SQLR O1 F Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('O1F', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('O1F', Observer);
        Observer.Expect('numbers', 'a:next=100;next=101;cur=101; | r1:cur=101;next=102; | r2:cur=102;next=103;');
#if BC28PLUS
        Observer.Expect('rows', 'onrun: found 0 | a: test=1 onrun=1 | r1: test=0 onrun=0 | r2: test=0 onrun=0');
#else
        Observer.Expect('rows', 'onrun: found 1 | a: test=1 onrun=2 | r1: test=0 onrun=1 | r2: test=0 onrun=1');
#endif
        Observer.Verify();
    end;
}

codeunit 66246 "SQLR O2 F Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    trigger OnRun()
    var
        OnRunCell: Codeunit "SQLR Cell";
    begin
        OnRunCell.InsertOnRunRow('O2F');
        Commit();
    end;

    var
        Cell: Codeunit "SQLR Cell";

    // OnRun inserts a row and commits. Test A: Next twice.
    [Test]
    procedure A_Change()
    begin
        Cell.Open('O2F', 'a');
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.Close();
    end;
}

codeunit 66247 "SQLR O2 F Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('O2F', 'r1');
    end;
}

codeunit 66248 "SQLR O2 F Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('O2F', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('O2F', Observer);
        Observer.Expect('numbers', 'a:next=100;next=101;cur=101; | r1:cur=101;next=102; | r2:cur=102;next=103;');
#if BC28PLUS
        Observer.Expect('rows', 'onrun: found 0 | a: test=1 onrun=1 | r1: test=0 onrun=0 | r2: test=0 onrun=0');
#else
        Observer.Expect('rows', 'onrun: found 1 | a: test=1 onrun=2 | r1: test=0 onrun=1 | r2: test=0 onrun=1');
#endif
        Observer.Verify();
    end;
}

codeunit 66249 "SQLR O3 F Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    trigger OnRun()
    var
        OnRunCell: Codeunit "SQLR Cell";
    begin
        OnRunCell.InsertOnRunRow('O3F');
    end;

    var
        Cell: Codeunit "SQLR Cell";

    // OnRun inserts a row. Test A: Next twice, then Restart(500).
    [Test]
    procedure A_Change()
    begin
        Cell.Open('O3F', 'a');
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.RestartAt(500);
        Cell.InsertRow();
        Cell.Close();
    end;
}

codeunit 66250 "SQLR O3 F Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('O3F', 'r1');
    end;
}

codeunit 66251 "SQLR O3 F Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('O3F', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('O3F', Observer);
        Observer.Expect('numbers', 'a:next=100;next=101;restart(500);cur=500; | r1:cur=101;next=102; | r2:cur=102;next=103;');
#if BC28PLUS
        Observer.Expect('rows', 'onrun: found 0 | a: test=1 onrun=1 | r1: test=0 onrun=0 | r2: test=0 onrun=0');
#else
        Observer.Expect('rows', 'onrun: found 1 | a: test=1 onrun=2 | r1: test=0 onrun=1 | r2: test=0 onrun=1');
#endif
        Observer.Verify();
    end;
}
