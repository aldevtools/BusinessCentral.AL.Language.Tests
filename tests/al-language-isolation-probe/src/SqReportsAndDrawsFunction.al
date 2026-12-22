// BC Documentation:
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-asserterror
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: what the later tests of a test codeunit read from a number sequence after a trapped error, a guarded Codeunit.Run that fails, or a report
//   run, under a test runner codeunit with TestIsolation = Function ("Isol Probe Runner Function", 61300).
// Fixtures used: the helpers of SqAssertErrorRunFunction.al ("LT SQAE Cell", "LT SQAE Log", "LT SQAE Row", "LT SQAE Failing Run",
//   "LT SQAE Steps"); the Company table.
// Probe (AL Runner issue 10628). It runs by the job "BC WebService" of ci.yml, runner 61300, in a web-service session without a client, and by the
//   Windows nightly. The form of a cell is that of SqAssertErrorRunFunction.al: the OnRun of a cell codeunit makes the sequence, seed 100 and
//   increment 1, and commits when it is missing; test A does the steps, tests B and C each read the rows and Current, then take a Next and insert a
//   row, and test Z compares the whole log of the cell: the numbers, ' # ', the rows. In the H cells test A runs a report and test B draws.
// The last letter: C = company-specific, the overloads without CompanySpecific; F = CompanySpecific = false.
// Draws beside a trapped error (asserterror Error) or beside "if Codeunit.Run(X) then;", X failing. In T1 to T6 the test inserts a row before the
// trap, which the trap undoes. In T7 and T8 the failing run inserts its own row: a row of the test would open a write transaction before the run.
//   T1C: Range(3) alone, a row, then a trapped Error.
//   T2F: A row, a trapped Error, then Range(3) alone.
//   T3C: Range(1) alone, a row, then a trapped Error.
//   T4F: Range(10), Next, a row, then a trapped Error.
//   T5C: Commit(), Next, a row, then a trapped Error.
//   T6F: Next, a row, a trapped Error, Next.
//   T7C: Range(3) alone, then a guarded run that fails.
//   T8F: A guarded run that fails, then Range(3) alone.
// A report in an earlier test than the draw:
//   H1C: the quiet report.
//   H2F: the report with TransactionType = Update.
// A guarded run that fails inside another run: the outer codeunit does "if not Codeunit.Run(X) then Error(..)" (M5: the outer run is guarded too).
//   M1C: asserterror around the outer run, then Range(3), Next.
//   M2F: Range(3), Next, then asserterror around the outer run.
//   M3C: A row, Commit(), Range(3), Next, then asserterror around the outer run.
//   M4F: Range(3), asserterror around the outer run whose codeunit takes a Next after the failed run, then Next.
//   M5C: Range(3), the outer run guarded (if Codeunit.Run(Y) then), Next.
// A report beside Range(3), Next in one test. No request page and no TestPage: a web-service session has no client.
//   J1C: A report saved as Xml, then Range(3), Next.
//   J2F: Range(3), Next, then a report saved as Xml.
//   J3F: A report with a dataitem over the Company table, then Range(3), Next.
//   J4C: Range(3), Next, then a report with a dataitem over the Company table.
//   J5C: A report that inserts a row, then Range(3), Next.
//   J6F: Range(3), Next, then a report that inserts a row.
//   J7F: Report.RunModal without a request page, then Range(3), Next.
//   J8C: Range(3), Next, then Report.RunModal without a request page.
// Other draws beside a guarded run that fails inside an asserterror ("LT SQAE Steps".RunFailsThenError):
//   P1F: Range(3) alone, then asserterror around the guarded failed run.
//   P2C: Commit(), Next, then as P1.
//   P3F: Range(1) alone, then as P1.
//   P4C: Next, Range(3), then as P1.
// Values: S = the first number drawn in this run of the cell; every later number is relative to it.
// Measured by CI run 51012561923 on BC 27.5, 28.5 and 29.0, the same on all three: no draw is undone; a trapped error undoes the rows since the
//   last Commit(); the end of a test undoes all rows.
// Object ids 64800 (table), 64800-64804 (reports), 64800-64802 (helpers) and 64803-64829 (the cells, in the order above).
// BC versions: 27.5, 28.5 and 29.0 by CI
table 64800 "LT SQBR Blob"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;

    fields
    {
        field(1; Id; Integer)
        {
        }
        field(2; Content; Blob)
        {
        }
    }

    keys
    {
        key(PK; Id)
        {
            Clustered = true;
        }
    }
}

// singleinstance-shared-on-purpose: a report of this file notes here that it ran, and the test that ran it takes the note at once. The cell
// name is set by the test that runs the writing report, just before the run.
codeunit 64800 "LT SQBR Mark"
{
    SingleInstance = true;

    var
        Note: Text;
        CellName: Text;

    procedure Hit()
    begin
        Note := 'report ran;';
    end;

    procedure Take() Result: Text
    begin
        Result := Note;
        Note := '';
    end;

    procedure SetCell(NewCellName: Text)
    begin
        CellName := NewCellName;
    end;

    procedure Cell(): Text
    begin
        exit(CellName);
    end;
}

// The trapped errors of the cells, and the report that is saved as Xml.
codeunit 64801 "LT SQBR Steps"
{
    var
        TrapLbl: Label 'LT SQBR the trapped error is on purpose', Locked = true;
        OuterRunLbl: Label 'LT SQBR the outer run fails on purpose', Locked = true;

    procedure Trap()
    begin
        Error(TrapLbl);
    end;

    procedure CheckTrapped(CellName: Text)
    begin
        if GetLastErrorText() <> TrapLbl then
            Error('%1: another error: %2', CellName, GetLastErrorText());
    end;

    procedure OuterRunFails(): Text
    begin
        exit(OuterRunLbl);
    end;

    procedure CheckOuterRun(CellName: Text)
    begin
        if GetLastErrorText() <> OuterRunLbl then
            Error('%1: the outer run failed with another error: %2', CellName, GetLastErrorText());
    end;

    // "if Codeunit.Run(X) then;", X failing.
    procedure FailGuarded(CellName: Text)
    var
        Row: Record "LT SQAE Row";
        FailingRun: Codeunit "LT SQAE Failing Run";
        Errors: Codeunit "LT SQAE Steps";
    begin
        Row.Cell := CopyStr(CellName, 1, MaxStrLen(Row.Cell));
        Row.Id := 1000;
        FailingRun.Prepare(CellName, false);
        if FailingRun.Run(Row) then
            Error('%1: the run did not fail', CellName);
        if GetLastErrorText() <> Errors.RunFails() then
            Error('%1: the run failed with another error: %2', CellName, GetLastErrorText());
    end;

    // "if Codeunit.Run(Y) then;", Y failing after its own guarded run.
    procedure FailGuardedOuter(CellName: Text)
    var
        OuterRun: Codeunit "LT SQBR Outer Run";
    begin
        OuterRun.Prepare(CellName, false);
        if OuterRun.Run() then
            Error('%1: the outer run did not fail', CellName);
        CheckOuterRun(CellName);
    end;

    procedure SaveAsXml()
    var
        TempBlob: Record "LT SQBR Blob" temporary;
        Target: OutStream;
    begin
        TempBlob.Content.CreateOutStream(Target);
        Report.SaveAs(Report::"LT SQBR Dataset Report", '', ReportFormat::Xml, Target);
        if not TempBlob.Content.HasValue() then
            Error('the report saved no Xml');
    end;
}

// Y: a guarded run of the failing codeunit, then an error of its own, with a Next before it when its cell says so.
codeunit 64802 "LT SQBR Outer Run"
{
    var
        Draws: Codeunit "LT SQAE Cell";
        TakesNumber: Boolean;
        CellName: Text;

    trigger OnRun()
    var
        Row: Record "LT SQAE Row";
        FailingRun: Codeunit "LT SQAE Failing Run";
        Steps: Codeunit "LT SQBR Steps";
    begin
        Row.Cell := CopyStr(CellName, 1, MaxStrLen(Row.Cell));
        Row.Id := 1000;
        FailingRun.Prepare(CellName, false);
        if FailingRun.Run(Row) then
            Error('%1: the inner run did not fail', CellName);
        if TakesNumber then
            Draws.TakeNext();
        Error(Steps.OuterRunFails());
    end;

    procedure Prepare(NewCellName: Text; NewTakesNumber: Boolean)
    begin
        CellName := NewCellName;
        Draws.Attach(NewCellName);
        TakesNumber := NewTakesNumber;
    end;

    procedure Steps(): Text
    begin
        exit(Draws.Steps());
    end;
}

report 64800 "LT SQBR Quiet Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    trigger OnPreReport()
    var
        Mark: Codeunit "LT SQBR Mark";
    begin
        Mark.Hit();
    end;
}

report 64801 "LT SQBR Update Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;
    TransactionType = Update;

    trigger OnPreReport()
    var
        Mark: Codeunit "LT SQBR Mark";
    begin
        Mark.Hit();
    end;
}

report 64802 "LT SQBR Dataset Report"
{
    UseRequestPage = false;

    dataset
    {
        dataitem(Company; Company)
        {
            column(CompanyName; Name)
            {
            }

            trigger OnAfterGetRecord()
            var
                Mark: Codeunit "LT SQBR Mark";
            begin
                Mark.Hit();
            end;
        }
    }
}

report 64803 "LT SQBR Reading Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Company; Company)
        {
            trigger OnAfterGetRecord()
            var
                Mark: Codeunit "LT SQBR Mark";
            begin
                Mark.Hit();
            end;
        }
    }
}

report 64804 "LT SQBR Writing Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    trigger OnPreReport()
    var
        Mark: Codeunit "LT SQBR Mark";
        Cell: Codeunit "LT SQAE Cell";
    begin
        Cell.Attach(Mark.Cell());
        Cell.InsertRow();
        Mark.Hit();
    end;
}

// Range(3) alone, a row, then a trapped Error.
codeunit 64803 "LT SQBR T1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQBR Steps";

    trigger OnRun()
    begin
        Cell.Make('T1C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('T1C', 'a');
        Cell.TakeRange(3);
        Cell.InsertRow();
        asserterror Steps.Trap();
        Steps.CheckTrapped('T1C');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('T1C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('T1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Range(3) starts at S+0, Current is S+2; b: Current is S+2, Next gives S+3; c: Current is S+3, Next
    //   gives S+4; z: Current is S+4; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('T1C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A row, a trapped Error, then Range(3) alone.
codeunit 64804 "LT SQBR T2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQBR Steps";

    trigger OnRun()
    begin
        Cell.Make('T2F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('T2F', 'a');
        Cell.InsertRow();
        asserterror Steps.Trap();
        Steps.CheckTrapped('T2F');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('T2F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('T2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Range(3) starts at S+0, Current is S+2; b: Current is S+2, Next gives S+3; c: Current is S+3, Next
    //   gives S+4; z: Current is S+4; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('T2F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// Range(1) alone, a row, then a trapped Error.
codeunit 64805 "LT SQBR T3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQBR Steps";

    trigger OnRun()
    begin
        Cell.Make('T3C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('T3C', 'a');
        Cell.TakeRange(1);
        Cell.InsertRow();
        asserterror Steps.Trap();
        Steps.CheckTrapped('T3C');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('T3C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('T3C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Range(1) starts at S+0, Current is S+0; b: Current is S+0, Next gives S+1; c: Current is S+1, Next
    //   gives S+2; z: Current is S+2; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('T3C', 'a:range(1)=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=0 b=0 c=0 z=0');
    end;
}

// Range(10), Next, a row, then a trapped Error.
codeunit 64806 "LT SQBR T4 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQBR Steps";

    trigger OnRun()
    begin
        Cell.Make('T4F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('T4F', 'a');
        Cell.TakeRange(10);
        Cell.TakeNext();
        Cell.InsertRow();
        asserterror Steps.Trap();
        Steps.CheckTrapped('T4F');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('T4F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('T4F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Range(10) starts at S+0, Next gives S+10, Current is S+10; b: Current is S+10, Next gives S+11; c:
    //   Current is S+11, Next gives S+12; z: Current is S+12; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('T4F', 'a:range(10)=S+0;next=S+10;cur=S+10; | b:cur=S+10;next=S+11; | c:cur=S+11;next=S+12; | z:cur=S+12; # a=0 b=0 c=0 z=0');
    end;
}

// Commit(), Next, a row, then a trapped Error.
codeunit 64807 "LT SQBR T5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQBR Steps";

    trigger OnRun()
    begin
        Cell.Make('T5C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('T5C', 'a');
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        asserterror Steps.Trap();
        Steps.CheckTrapped('T5C');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('T5C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('T5C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Next gives S+0, Current is S+0; b: Current is S+0, Next gives S+1; c: Current is S+1, Next gives
    //   S+2; z: Current is S+2; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('T5C', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=0 b=0 c=0 z=0');
    end;
}

// Next, a row, a trapped Error, Next.
codeunit 64808 "LT SQBR T6 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQBR Steps";

    trigger OnRun()
    begin
        Cell.Make('T6F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('T6F', 'a');
        Cell.TakeNext();
        Cell.InsertRow();
        asserterror Steps.Trap();
        Steps.CheckTrapped('T6F');
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('T6F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('T6F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Next gives S+0, Next gives S+1, Current is S+1; b: Current is S+1, Next gives S+2; c: Current is
    //   S+2, Next gives S+3; z: Current is S+3; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('T6F', 'a:next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3; # a=0 b=0 c=0 z=0');
    end;
}

// Range(3) alone, then a guarded run that fails.
codeunit 64809 "LT SQBR T7 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQBR Steps";

    trigger OnRun()
    begin
        Cell.Make('T7C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('T7C', 'a');
        Cell.TakeRange(3);
        Steps.FailGuarded('T7C');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('T7C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('T7C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Range(3) starts at S+0, Current is S+2; b: Current is S+2, Next gives S+3; c: Current is S+3, Next
    //   gives S+4; z: Current is S+4; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('T7C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A guarded run that fails, then Range(3) alone.
codeunit 64810 "LT SQBR T8 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQBR Steps";

    trigger OnRun()
    begin
        Cell.Make('T8F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('T8F', 'a');
        Steps.FailGuarded('T8F');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('T8F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('T8F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Range(3) starts at S+0, Current is S+2; b: Current is S+2, Next gives S+3; c: Current is S+3, Next
    //   gives S+4; z: Current is S+4; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('T8F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// Test A runs the quiet report and draws nothing; test B draws Range(3), Next; test C reads and takes a Next.
codeunit 64811 "LT SQBR H1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Mark: Codeunit "LT SQBR Mark";

    trigger OnRun()
    begin
        Cell.Make('H1C');
    end;

    [Test]
    procedure A_Report()
    begin
        Cell.Open('H1C', 'a');
        Report.Run(Report::"LT SQBR Quiet Report", false);
        Cell.AddSteps(Mark.Take());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Draw()
    begin
        Cell.Open('H1C', 'b');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('H1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: the report ran, no number drawn yet; b: Range(3) starts at S+0, Next gives S+3, Current is S+3; c:
    //   Current is S+3, Next gives S+4; z: Current is S+4; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('H1C', 'a:report ran;nostart; | b:range(3)=S+0;next=S+3;cur=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// Test A runs the report with TransactionType = Update and draws nothing; test B draws Range(3), Next; test C reads and takes a Next.
codeunit 64812 "LT SQBR H2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Mark: Codeunit "LT SQBR Mark";

    trigger OnRun()
    begin
        Cell.Make('H2F');
    end;

    [Test]
    procedure A_Report()
    begin
        Cell.Open('H2F', 'a');
        Report.Run(Report::"LT SQBR Update Report", false);
        Cell.AddSteps(Mark.Take());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Draw()
    begin
        Cell.Open('H2F', 'b');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('H2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: the report ran, no number drawn yet; b: Range(3) starts at S+0, Next gives S+3, Current is S+3; c:
    //   Current is S+3, Next gives S+4; z: Current is S+4; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('H2F', 'a:report ran;nostart; | b:range(3)=S+0;next=S+3;cur=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// asserterror around the outer run, then Range(3), Next.
codeunit 64813 "LT SQBR M1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQBR Steps";
        OuterRun: Codeunit "LT SQBR Outer Run";

    trigger OnRun()
    begin
        Cell.Make('M1C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('M1C', 'a');
        OuterRun.Prepare('M1C', false);
        asserterror OuterRun.Run();
        Steps.CheckOuterRun('M1C');
        Cell.AddSteps(OuterRun.Steps());
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('M1C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('M1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Range(3) starts at S+0, Next gives S+3, Current is S+3; b: Current is S+3, Next gives S+4; c:
    //   Current is S+4, Next gives S+5; z: Current is S+5; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('M1C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}

// Range(3), Next, then asserterror around the outer run.
codeunit 64814 "LT SQBR M2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQBR Steps";
        OuterRun: Codeunit "LT SQBR Outer Run";

    trigger OnRun()
    begin
        Cell.Make('M2F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('M2F', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        OuterRun.Prepare('M2F', false);
        asserterror OuterRun.Run();
        Steps.CheckOuterRun('M2F');
        Cell.AddSteps(OuterRun.Steps());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('M2F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('M2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Range(3) starts at S+0, Next gives S+3, Current is S+3; b: Current is S+3, Next gives S+4; c:
    //   Current is S+4, Next gives S+5; z: Current is S+5; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('M2F', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}

// A row, Commit(), Range(3), Next, then asserterror around the outer run.
codeunit 64815 "LT SQBR M3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQBR Steps";
        OuterRun: Codeunit "LT SQBR Outer Run";

    trigger OnRun()
    begin
        Cell.Make('M3C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('M3C', 'a');
        Cell.InsertRow();
        Commit();
        Cell.TakeRange(3);
        Cell.TakeNext();
        OuterRun.Prepare('M3C', false);
        asserterror OuterRun.Run();
        Steps.CheckOuterRun('M3C');
        Cell.AddSteps(OuterRun.Steps());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('M3C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('M3C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Range(3) starts at S+0, Next gives S+3, Current is S+3; b: Current is S+3, Next gives S+4; c:
    //   Current is S+4, Next gives S+5; z: Current is S+5; rows left a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('M3C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=1 b=0 c=0 z=0');
    end;
}

// Range(3), asserterror around the outer run whose codeunit takes a Next after the failed run, then Next.
codeunit 64816 "LT SQBR M4 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQBR Steps";
        OuterRun: Codeunit "LT SQBR Outer Run";

    trigger OnRun()
    begin
        Cell.Make('M4F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('M4F', 'a');
        Cell.TakeRange(3);
        OuterRun.Prepare('M4F', true);
        asserterror OuterRun.Run();
        Steps.CheckOuterRun('M4F');
        Cell.AddSteps(OuterRun.Steps());
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('M4F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('M4F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Range(3) starts at S+0, Next gives S+3, Next gives S+4, Current is S+4; b: Current is S+4, Next
    //   gives S+5; c: Current is S+5, Next gives S+6; z: Current is S+6; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('M4F', 'a:range(3)=S+0;next=S+3;next=S+4;cur=S+4; | b:cur=S+4;next=S+5; | c:cur=S+5;next=S+6; | z:cur=S+6;' +
            ' # a=0 b=0 c=0 z=0');
    end;
}

// Range(3), the outer run guarded (if Codeunit.Run(Y) then), Next.
codeunit 64817 "LT SQBR M5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQBR Steps";

    trigger OnRun()
    begin
        Cell.Make('M5C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('M5C', 'a');
        Cell.TakeRange(3);
        Steps.FailGuardedOuter('M5C');
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('M5C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('M5C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Range(3) starts at S+0, Next gives S+3, Current is S+3; b: Current is S+3, Next gives S+4; c:
    //   Current is S+4, Next gives S+5; z: Current is S+5; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('M5C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}

// A report saved as Xml, then Range(3), Next.
codeunit 64818 "LT SQBR J1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQBR Steps";
        Mark: Codeunit "LT SQBR Mark";

    trigger OnRun()
    begin
        Cell.Make('J1C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('J1C', 'a');
        Steps.SaveAsXml();
        Cell.AddSteps(Mark.Take());
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('J1C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('J1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: the report ran, Range(3) starts at S+0, Next gives S+3, Current is S+3; b: Current is S+3, Next
    //   gives S+4; c: Current is S+4, Next gives S+5; z: Current is S+5; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('J1C', 'a:report ran;range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5;' +
            ' # a=0 b=0 c=0 z=0');
    end;
}

// Range(3), Next, then a report saved as Xml.
codeunit 64819 "LT SQBR J2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQBR Steps";
        Mark: Codeunit "LT SQBR Mark";

    trigger OnRun()
    begin
        Cell.Make('J2F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('J2F', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Steps.SaveAsXml();
        Cell.AddSteps(Mark.Take());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('J2F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('J2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Range(3) starts at S+0, Next gives S+3, the report ran, Current is S+3; b: Current is S+3, Next
    //   gives S+4; c: Current is S+4, Next gives S+5; z: Current is S+5; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('J2F', 'a:range(3)=S+0;next=S+3;report ran;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5;' +
            ' # a=0 b=0 c=0 z=0');
    end;
}

// A report with a dataitem over the Company table, then Range(3), Next.
codeunit 64820 "LT SQBR J3 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Mark: Codeunit "LT SQBR Mark";

    trigger OnRun()
    begin
        Cell.Make('J3F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('J3F', 'a');
        Report.Run(Report::"LT SQBR Reading Report", false);
        Cell.AddSteps(Mark.Take());
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('J3F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('J3F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: the report ran, Range(3) starts at S+0, Next gives S+3, Current is S+3; b: Current is S+3, Next
    //   gives S+4; c: Current is S+4, Next gives S+5; z: Current is S+5; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('J3F', 'a:report ran;range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5;' +
            ' # a=0 b=0 c=0 z=0');
    end;
}

// Range(3), Next, then a report with a dataitem over the Company table.
codeunit 64821 "LT SQBR J4 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Mark: Codeunit "LT SQBR Mark";

    trigger OnRun()
    begin
        Cell.Make('J4C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('J4C', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Report.Run(Report::"LT SQBR Reading Report", false);
        Cell.AddSteps(Mark.Take());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('J4C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('J4C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Range(3) starts at S+0, Next gives S+3, the report ran, Current is S+3; b: Current is S+3, Next
    //   gives S+4; c: Current is S+4, Next gives S+5; z: Current is S+5; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('J4C', 'a:range(3)=S+0;next=S+3;report ran;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5;' +
            ' # a=0 b=0 c=0 z=0');
    end;
}

// A report that inserts a row, then Range(3), Next.
codeunit 64822 "LT SQBR J5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Mark: Codeunit "LT SQBR Mark";

    trigger OnRun()
    begin
        Cell.Make('J5C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('J5C', 'a');
        Mark.SetCell('J5C');
        Report.Run(Report::"LT SQBR Writing Report", false);
        Cell.AddSteps(Mark.Take());
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('J5C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('J5C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: the report ran, Range(3) starts at S+0, Next gives S+3, Current is S+3; b: Current is S+3, Next
    //   gives S+4; c: Current is S+4, Next gives S+5; z: Current is S+5; rows left a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('J5C', 'a:report ran;range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5;' +
            ' # a=1 b=0 c=0 z=0');
    end;
}

// Range(3), Next, then a report that inserts a row.
codeunit 64823 "LT SQBR J6 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Mark: Codeunit "LT SQBR Mark";

    trigger OnRun()
    begin
        Cell.Make('J6F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('J6F', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Mark.SetCell('J6F');
        Report.Run(Report::"LT SQBR Writing Report", false);
        Cell.AddSteps(Mark.Take());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('J6F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('J6F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Range(3) starts at S+0, Next gives S+3, the report ran, Current is S+3; b: Current is S+3, Next
    //   gives S+4; c: Current is S+4, Next gives S+5; z: Current is S+5; rows left a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('J6F', 'a:range(3)=S+0;next=S+3;report ran;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5;' +
            ' # a=1 b=0 c=0 z=0');
    end;
}

// Report.RunModal without a request page, then Range(3), Next.
codeunit 64824 "LT SQBR J7 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Mark: Codeunit "LT SQBR Mark";

    trigger OnRun()
    begin
        Cell.Make('J7F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('J7F', 'a');
        Report.RunModal(Report::"LT SQBR Quiet Report", false);
        Cell.AddSteps(Mark.Take());
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('J7F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('J7F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: the report ran, Range(3) starts at S+0, Next gives S+3, Current is S+3; b: Current is S+3, Next
    //   gives S+4; c: Current is S+4, Next gives S+5; z: Current is S+5; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('J7F', 'a:report ran;range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5;' +
            ' # a=0 b=0 c=0 z=0');
    end;
}

// Range(3), Next, then Report.RunModal without a request page.
codeunit 64825 "LT SQBR J8 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Mark: Codeunit "LT SQBR Mark";

    trigger OnRun()
    begin
        Cell.Make('J8C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('J8C', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Report.RunModal(Report::"LT SQBR Quiet Report", false);
        Cell.AddSteps(Mark.Take());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('J8C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('J8C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Range(3) starts at S+0, Next gives S+3, the report ran, Current is S+3; b: Current is S+3, Next
    //   gives S+4; c: Current is S+4, Next gives S+5; z: Current is S+5; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('J8C', 'a:range(3)=S+0;next=S+3;report ran;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5;' +
            ' # a=0 b=0 c=0 z=0');
    end;
}

// Range(3) alone, then asserterror around the guarded failed run.
codeunit 64826 "LT SQBR P1 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Errors: Codeunit "LT SQAE Steps";

    trigger OnRun()
    begin
        Cell.Make('P1F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('P1F', 'a');
        Cell.TakeRange(3);
        asserterror Errors.RunFailsThenError(Cell, 'P1F', false, false);
        Errors.CheckTrapped('P1F');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('P1F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('P1F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Range(3) starts at S+0, Current is S+2; b: Current is S+2, Next gives S+3; c: Current is S+3, Next
    //   gives S+4; z: Current is S+4; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('P1F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// Commit(), Next, then as P1.
codeunit 64827 "LT SQBR P2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Errors: Codeunit "LT SQAE Steps";

    trigger OnRun()
    begin
        Cell.Make('P2C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('P2C', 'a');
        Commit();
        Cell.TakeNext();
        asserterror Errors.RunFailsThenError(Cell, 'P2C', false, false);
        Errors.CheckTrapped('P2C');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('P2C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('P2C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Next gives S+0, Current is S+0; b: Current is S+0, Next gives S+1; c: Current is S+1, Next gives
    //   S+2; z: Current is S+2; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('P2C', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=0 b=0 c=0 z=0');
    end;
}

// Range(1) alone, then as P1.
codeunit 64828 "LT SQBR P3 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Errors: Codeunit "LT SQAE Steps";

    trigger OnRun()
    begin
        Cell.Make('P3F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('P3F', 'a');
        Cell.TakeRange(1);
        asserterror Errors.RunFailsThenError(Cell, 'P3F', false, false);
        Errors.CheckTrapped('P3F');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('P3F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('P3F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Range(1) starts at S+0, Current is S+0; b: Current is S+0, Next gives S+1; c: Current is S+1, Next
    //   gives S+2; z: Current is S+2; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('P3F', 'a:range(1)=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=0 b=0 c=0 z=0');
    end;
}

// Next, Range(3), then as P1.
codeunit 64829 "LT SQBR P4 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Errors: Codeunit "LT SQAE Steps";

    trigger OnRun()
    begin
        Cell.Make('P4C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('P4C', 'a');
        Cell.TakeNext();
        Cell.TakeRange(3);
        asserterror Errors.RunFailsThenError(Cell, 'P4C', false, false);
        Errors.CheckTrapped('P4C');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('P4C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('P4C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Next gives S+0, Range(3) starts at S+1, Current is S+3; b: Current is S+3, Next gives S+4; c:
    //   Current is S+4, Next gives S+5; z: Current is S+5; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('P4C', 'a:next=S+0;range(3)=S+1;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}
