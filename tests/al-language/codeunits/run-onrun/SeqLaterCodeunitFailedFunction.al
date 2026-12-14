// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-requiredtestisolation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); "SQLR Row" (66158), "SQLR Log" (66159) and "SQLR Cell" (66160) of SeqLaterCodeunitFunction.al
// FOR ONE MEASUREMENT ONLY: this file leaves before the pull request is ready. Test A of each cell fails on purpose, so it cannot
//   be part of the green corpus, and a test that expects the error would run on another route than the one measured here. Nothing outside
//   this file uses its objects, and no other cell reads what they leave. Its test codeunits have the highest ids of the pull request, so they
//   run last.
// Probe (AL Runner issue 10628): what a LATER test codeunit reads of a number sequence after a test drew numbers and then FAILED, under
//   Function isolation. SeqLaterCodeunitFunction.al has the passing tests, the shape of a cell, how to read a report, and which isolation
//   each CI leg gives.
// OBSERVE ROUND: no reading of these cells exists yet.
//
// Each cell and kind has its own sequence (made by "SQLR Fail Setup", 66253), its own writer and its own two readers. Test A notes the
//   numbers it drew, Current and its rows, and then raises an error; the log is not rolled back with the test. Where A inserts a row, it
//   does so after the last draw and before a Commit(). F2 and F4 do not count the rows ('a=not read'): F2 makes no table access
//   at all, F4 none after its Commit(). So F1 and F2 differ in the row and in the read, and a difference does not say which one counts.
// Cells, test A:
//   F1 Next, Next, a row, the error. F2 as F1 without any table access. F3 Range(3), a row, the error (range(3) = the first number of the block).
//   F4 Next, Next, a row, Commit(), the error.
//   F5 as F1, and a passing test B of the same codeunit reads like a reader and takes one Next. B writes no row.
// Failing tests of this file: A_FailsOnPurpose of every writer, and Z_Report of every second reader, which prints the cell.
// Neighbours: SqFailedRoutes.al of the isolation probe app has failed tests on the TestRunnerHub with Codeunit and Disabled isolation and lists
//   Function as not measured. SqCommitFail.al B5, B6 of the same app have a failed Next under a test runner codeunit with
//   TestIsolation = Function (61300).
// Object ids 66252-66283.
// BC versions: 27, 28, 29 by CI (not measured yet)

// The Range of F3. Only this file takes one.
codeunit 66252 "SQLR Fail Range"
{
    procedure Take(var Cell: Codeunit "SQLR Cell"; "Count": Integer)
    var
        Value: BigInteger;
    begin
        if not Cell.HasSequence() then
            exit;
        if Cell.CompanySpecificDefault() then
            Value := NumberSequence.Range(Cell.SequenceName(), "Count")
        else
            Value := NumberSequence.Range(Cell.SequenceName(), "Count", false);
        Cell.Note('range(' + Format("Count") + ')', Value);
    end;
}

codeunit 66253 "SQLR Fail Setup"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    trigger OnRun()
    begin
        MakeAll();
        Commit();
    end;

    local procedure CellNames() Names: List of [Text]
    begin
        Names.AddRange('F1C', 'F2C', 'F3C', 'F4C', 'F5C', 'F1F', 'F2F', 'F3F', 'F4F', 'F5F');
    end;

    local procedure MakeAll()
    var
        Cell: Codeunit "SQLR Cell";
        Name: Text;
    begin
        foreach Name in CellNames() do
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
        foreach Name in CellNames() do
            if not Cell.ExistsNow(Name) then
                Missing += Name + ' ';
        Observer.Observe('missing', Missing);
        Observer.Expect('missing', '');
        Observer.Verify();
    end;
}

codeunit 66254 "SQLR F1 C Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    // Next twice, then an error.
    [Test]
    procedure A_FailsOnPurpose()
    begin
        Cell.Open('F1C', 'a');
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.Close();
        Error('F1C: this error is the cell.');
    end;
}

codeunit 66255 "SQLR F1 C Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('F1C', 'r1');
    end;
}

codeunit 66256 "SQLR F1 C Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('F1C', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('F1C', Observer);
        Observer.Finish();
    end;
}

codeunit 66257 "SQLR F2 C Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    // Next twice, then an error. No row, and the test does not read the table.
    [Test]
    procedure A_FailsOnPurpose()
    begin
        Cell.Open('F2C', 'a');
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.CloseWithoutTable();
        Error('F2C: this error is the cell.');
    end;
}

codeunit 66258 "SQLR F2 C Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('F2C', 'r1');
    end;
}

codeunit 66259 "SQLR F2 C Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('F2C', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('F2C', Observer);
        Observer.Finish();
    end;
}

codeunit 66260 "SQLR F3 C Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";
        Range: Codeunit "SQLR Fail Range";

    // Range(3), then an error.
    [Test]
    procedure A_FailsOnPurpose()
    begin
        Cell.Open('F3C', 'a');
        Range.Take(Cell, 3);
        Cell.InsertRow();
        Cell.Close();
        Error('F3C: this error is the cell.');
    end;
}

codeunit 66261 "SQLR F3 C Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('F3C', 'r1');
    end;
}

codeunit 66262 "SQLR F3 C Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('F3C', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('F3C', Observer);
        Observer.Finish();
    end;
}

codeunit 66263 "SQLR F4 C Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    // Next twice, Commit(), then an error.
    [Test]
    procedure A_FailsOnPurpose()
    begin
        Cell.Open('F4C', 'a');
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.InsertRow();
        Commit();
        Cell.CloseWithoutTable();
        Error('F4C: this error is the cell.');
    end;
}

codeunit 66264 "SQLR F4 C Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('F4C', 'r1');
    end;
}

codeunit 66265 "SQLR F4 C Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('F4C', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('F4C', Observer);
        Observer.Finish();
    end;
}

codeunit 66266 "SQLR F5 C Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    // Next twice, then an error. Test B passes and takes one Next.
    [Test]
    procedure A_FailsOnPurpose()
    begin
        Cell.Open('F5C', 'a');
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.Close();
        Error('F5C: this error is the cell.');
    end;

    [Test]
    procedure B_ReadThenNext()
    begin
        Cell.ReadThenNext('F5C', 'b');
    end;
}

codeunit 66267 "SQLR F5 C Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('F5C', 'r1');
    end;
}

codeunit 66268 "SQLR F5 C Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('F5C', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('F5C', Observer);
        Observer.Finish();
    end;
}

codeunit 66269 "SQLR F1 F Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    // Next twice, then an error.
    [Test]
    procedure A_FailsOnPurpose()
    begin
        Cell.Open('F1F', 'a');
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.Close();
        Error('F1F: this error is the cell.');
    end;
}

codeunit 66270 "SQLR F1 F Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('F1F', 'r1');
    end;
}

codeunit 66271 "SQLR F1 F Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('F1F', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('F1F', Observer);
        Observer.Finish();
    end;
}

codeunit 66272 "SQLR F2 F Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    // Next twice, then an error. No row, and the test does not read the table.
    [Test]
    procedure A_FailsOnPurpose()
    begin
        Cell.Open('F2F', 'a');
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.CloseWithoutTable();
        Error('F2F: this error is the cell.');
    end;
}

codeunit 66273 "SQLR F2 F Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('F2F', 'r1');
    end;
}

codeunit 66274 "SQLR F2 F Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('F2F', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('F2F', Observer);
        Observer.Finish();
    end;
}

codeunit 66275 "SQLR F3 F Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";
        Range: Codeunit "SQLR Fail Range";

    // Range(3), then an error.
    [Test]
    procedure A_FailsOnPurpose()
    begin
        Cell.Open('F3F', 'a');
        Range.Take(Cell, 3);
        Cell.InsertRow();
        Cell.Close();
        Error('F3F: this error is the cell.');
    end;
}

codeunit 66276 "SQLR F3 F Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('F3F', 'r1');
    end;
}

codeunit 66277 "SQLR F3 F Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('F3F', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('F3F', Observer);
        Observer.Finish();
    end;
}

codeunit 66278 "SQLR F4 F Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    // Next twice, Commit(), then an error.
    [Test]
    procedure A_FailsOnPurpose()
    begin
        Cell.Open('F4F', 'a');
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.InsertRow();
        Commit();
        Cell.CloseWithoutTable();
        Error('F4F: this error is the cell.');
    end;
}

codeunit 66279 "SQLR F4 F Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('F4F', 'r1');
    end;
}

codeunit 66280 "SQLR F4 F Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('F4F', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('F4F', Observer);
        Observer.Finish();
    end;
}

codeunit 66281 "SQLR F5 F Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    // Next twice, then an error. Test B passes and takes one Next.
    [Test]
    procedure A_FailsOnPurpose()
    begin
        Cell.Open('F5F', 'a');
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.Close();
        Error('F5F: this error is the cell.');
    end;

    [Test]
    procedure B_ReadThenNext()
    begin
        Cell.ReadThenNext('F5F', 'b');
    end;
}

codeunit 66282 "SQLR F5 F Reader 1"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('F5F', 'r1');
    end;
}

codeunit 66283 "SQLR F5 F Reader 2"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Cell: Codeunit "SQLR Cell";

    [Test]
    procedure ReadThenNext()
    begin
        Cell.ReadThenNext('F5F', 'r2');
    end;

    [Test]
    procedure Z_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell.Report('F5F', Observer);
        Observer.Finish();
    end;
}
