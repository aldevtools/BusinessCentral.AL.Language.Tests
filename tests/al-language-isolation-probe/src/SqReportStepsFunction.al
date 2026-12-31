// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-run-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: what the later tests of a test codeunit read from a number sequence that was there before the tests, after a report whose own code commits, runs a
//   codeunit, traps an error or runs another report, and after a test under TransactionModel::AutoRollback that wrote a row, under a test runner
//   codeunit with TestIsolation = Function ("Isol Probe Runner Function", 61300).
// Fixtures used: the helpers of SqCodeunitRunFunction.al ("LT SQPR Cell"), of SqTrappedErrorFunction.al ("LT SQTE Errors") and of
//   SqReportsAndDrawsFunction.al ("LT SQBR Blob"); the helpers below.
// Probe (AL Runner issue 10628). It runs by the job "BC WebService" of ci.yml, runner 61300, in a web-service session without a client.
// The form of a cell and the names of the values are those of SqCodeunitRunFunction.al. In the cells R, test A takes Range(3) and then runs the report,
//     tests B
//   and C each read the rows and Current, then take a Next and insert a row, and Z compares the whole log of the cell. Every report is without a
//   request page; those of R1 to R7 and R9 are ProcessingOnly and do everything in OnPreReport.
// The last letter: C = company-specific, the overloads without CompanySpecific; F = CompanySpecific = false.
//   R1 C: the report does Commit(), then a Next.
//   R2 F: the report runs a codeunit that takes a Next (Codeunit.Run, unguarded), then takes a Next.
//   R3 C: as R2 F, with a guarded Codeunit.Run.
//   R4 F: the report has a guarded Codeunit.Run that takes a Next and fails, then takes a Next.
//   R5 C: the report has an asserterror around a procedure that takes a Next and fails, then takes a Next.
//   R6 F: the report runs the report of R1 C, then takes a Next.
//   R7 C: Report.RunModal of the report of R1 C.
//   R8 F: a row, Commit(), then Report.SaveAs as Xml with a record filter: the data item runs a codeunit that takes a Next, changes the row and commits,
//     and OnPostReport takes a Next.
//   R9 C: as R1 C, but the report runs inside an unguarded Codeunit.Run.
//   M1 F: a test under TransactionModel::AutoRollback inserts a row. The next test: Commit(), Next.
// In M1 F the tests are named A (the AutoRollback test), B (the draw), C and D (the reads); the log calls the draw a and the reads b and c.
// Values: S = the first number drawn in this run of the cell; every later number is relative to it.
// Measured by CI run 52822958243 on BC 27.5, 28.5 and 29.0, the same on all three: no number is undone, also none that the report, its run or its
//   inner report took.
// Not in this file: a report with a request page; SaveAs as Pdf, Word or Excel; a run or a trapped error inside the codeunit that the report runs.
// Object ids: table 56361, reports 56361-56367, codeunits 56361-56365 and 56376 (helpers) and 56366-56375 (the cells, in the order above).
// BC versions: 27.5, 28.5 and 29.0 by CI

// The row that the report of R8 F reads and changes.
table 56361 "LT SQRP Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer)
        {
        }
        field(2; Printed; Integer)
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

// singleinstance-shared-on-purpose: a report has no parameter for the cell, so the test names it here just before the run and takes the draws that the
// report and its runs noted right after it. Each cell codeunit starts it again in its test A.
codeunit 56361 "LT SQRP State"
{
    SingleInstance = true;

    var
        CellName: Text;
        Steps: Text;

    procedure StartCell(NewCellName: Text)
    begin
        CellName := NewCellName;
        Steps := '';
    end;

    procedure Draw()
    var
        Draws: Codeunit "LT SQPR Cell";
    begin
        Draws.Attach(CellName);
        Draws.TakeNext();
        Steps += Draws.Steps();
    end;

    // The draws since StartCell. An error that is trapped does not undo them: they are variables.
    procedure Take() Result: Text
    begin
        Result := Steps;
        Steps := '';
    end;
}

codeunit 56362 "LT SQRP Draw"
{
    trigger OnRun()
    var
        State: Codeunit "LT SQRP State";
    begin
        State.Draw();
    end;
}

codeunit 56363 "LT SQRP Draw Then Fail"
{
    trigger OnRun()
    var
        State: Codeunit "LT SQRP State";
        Errors: Codeunit "LT SQTE Errors";
    begin
        State.Draw();
        Error(Errors.OnPurpose());
    end;
}

// The codeunit that the data item of R8 F runs.
codeunit 56364 "LT SQRP Change Row"
{
    TableNo = "LT SQRP Row";

    trigger OnRun()
    var
        State: Codeunit "LT SQRP State";
    begin
        State.Draw();
        Rec.Printed += 1;
        Rec.Modify();
        Commit();
    end;
}

codeunit 56365 "LT SQRP Save"
{
    procedure SaveAsXml()
    var
        Row: Record "LT SQRP Row";
        TempBlob: Record "LT SQBR Blob" temporary;
        RecRef: RecordRef;
        Target: OutStream;
    begin
        Row.Id := 1;
        Row.Insert();
        Commit();
        Row.SetRecFilter();
        RecRef.GetTable(Row);
        TempBlob.Content.CreateOutStream(Target);
        if not Report.SaveAs(Report::"LT SQRP Row Report", '', ReportFormat::Xml, Target, RecRef) then
            Error('the report was not saved: %1', GetLastErrorText());
        Row.Get(1);
        if Row.Printed <> 1 then
            Error('the report changed the row %1 times', Row.Printed);
    end;
}

codeunit 56376 "LT SQRP Report Run"
{
    trigger OnRun()
    begin
        Report.Run(Report::"LT SQRP Commit Report", false);
    end;
}

report 56361 "LT SQRP Commit Report"
{
    ProcessingOnly = true;
    UsageCategory = None;
    UseRequestPage = false;

    trigger OnPreReport()
    var
        State: Codeunit "LT SQRP State";
    begin
        Commit();
        State.Draw();
    end;
}

report 56362 "LT SQRP Run Report"
{
    ProcessingOnly = true;
    UsageCategory = None;
    UseRequestPage = false;

    trigger OnPreReport()
    var
        State: Codeunit "LT SQRP State";
    begin
        Codeunit.Run(Codeunit::"LT SQRP Draw");
        State.Draw();
    end;
}

report 56363 "LT SQRP Guarded Report"
{
    ProcessingOnly = true;
    UsageCategory = None;
    UseRequestPage = false;

    trigger OnPreReport()
    var
        State: Codeunit "LT SQRP State";
    begin
        if not Codeunit.Run(Codeunit::"LT SQRP Draw") then
            Error('the run failed: %1', GetLastErrorText());
        State.Draw();
    end;
}

report 56364 "LT SQRP Failing Run Report"
{
    ProcessingOnly = true;
    UsageCategory = None;
    UseRequestPage = false;

    trigger OnPreReport()
    var
        State: Codeunit "LT SQRP State";
        Errors: Codeunit "LT SQTE Errors";
    begin
        if Codeunit.Run(Codeunit::"LT SQRP Draw Then Fail") then
            Error('the run did not fail');
        Errors.CheckTrapped('R4');
        State.Draw();
    end;
}

report 56365 "LT SQRP Trap Report"
{
    ProcessingOnly = true;
    UsageCategory = None;
    UseRequestPage = false;

    trigger OnPreReport()
    var
        State: Codeunit "LT SQRP State";
        Errors: Codeunit "LT SQTE Errors";
    begin
        asserterror DrawThenFail();
        Errors.CheckTrapped('R5');
        State.Draw();
    end;

    local procedure DrawThenFail()
    var
        State: Codeunit "LT SQRP State";
        Errors: Codeunit "LT SQTE Errors";
    begin
        State.Draw();
        Error(Errors.OnPurpose());
    end;
}

report 56366 "LT SQRP Outer Report"
{
    ProcessingOnly = true;
    UsageCategory = None;
    UseRequestPage = false;

    trigger OnPreReport()
    var
        State: Codeunit "LT SQRP State";
    begin
        Report.Run(Report::"LT SQRP Commit Report", false);
        State.Draw();
    end;
}

report 56367 "LT SQRP Row Report"
{
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Rows; "LT SQRP Row")
        {
            column(Id; Id)
            {
            }

            trigger OnAfterGetRecord()
            begin
                Codeunit.Run(Codeunit::"LT SQRP Change Row", Rows);
            end;
        }
    }

    trigger OnPostReport()
    var
        State: Codeunit "LT SQRP State";
    begin
        State.Draw();
    end;
}

// R1 C: the report does Commit(), then a Next.
codeunit 56366 "LT SQRP R1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        State: Codeunit "LT SQRP State";

    trigger OnRun()
    begin
        Cell.Make('RSR1C');
    end;

    [Test]
    procedure A_DrawAndReport()
    begin
        Cell.Open('RSR1C', 'a');
        State.StartCell('RSR1C');
        Cell.TakeRange(3);
        Report.Run(Report::"LT SQRP Commit Report", false);
        Cell.AddSteps(State.Take());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('RSR1C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('RSR1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Next gives S+3, Current is S+3; b: Current is S+3, Next gives S+4; c: Current is S+4, Next
    //   gives S+5; z: Current is S+5; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('RSR1C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}

// R2 F: the report runs a codeunit that takes a Next (Codeunit.Run, unguarded), then takes a Next.
codeunit 56367 "LT SQRP R2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        State: Codeunit "LT SQRP State";

    trigger OnRun()
    begin
        Cell.Make('RSR2F');
    end;

    [Test]
    procedure A_DrawAndReport()
    begin
        Cell.Open('RSR2F', 'a');
        State.StartCell('RSR2F');
        Cell.TakeRange(3);
        Report.Run(Report::"LT SQRP Run Report", false);
        Cell.AddSteps(State.Take());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('RSR2F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('RSR2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Next gives S+3, Next gives S+4, Current is S+4; b: Current is S+4, Next gives S+5; c: Current
    //   is S+5, Next gives S+6; z: Current is S+6; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('RSR2F', 'a:range(3)=S+0;next=S+3;next=S+4;cur=S+4; | b:cur=S+4;next=S+5; | c:cur=S+5;next=S+6; | z:cur=S+6; # a=0 b=0 c=0 z=0');
    end;
}

// R3 C: as R2 F, with a guarded Codeunit.Run.
codeunit 56368 "LT SQRP R3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        State: Codeunit "LT SQRP State";

    trigger OnRun()
    begin
        Cell.Make('RSR3C');
    end;

    [Test]
    procedure A_DrawAndReport()
    begin
        Cell.Open('RSR3C', 'a');
        State.StartCell('RSR3C');
        Cell.TakeRange(3);
        Report.Run(Report::"LT SQRP Guarded Report", false);
        Cell.AddSteps(State.Take());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('RSR3C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('RSR3C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Next gives S+3, Next gives S+4, Current is S+4; b: Current is S+4, Next gives S+5; c: Current
    //   is S+5, Next gives S+6; z: Current is S+6; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('RSR3C', 'a:range(3)=S+0;next=S+3;next=S+4;cur=S+4; | b:cur=S+4;next=S+5; | c:cur=S+5;next=S+6; | z:cur=S+6; # a=0 b=0 c=0 z=0');
    end;
}

// R4 F: the report has a guarded Codeunit.Run that takes a Next and fails, then takes a Next.
codeunit 56369 "LT SQRP R4 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        State: Codeunit "LT SQRP State";

    trigger OnRun()
    begin
        Cell.Make('RSR4F');
    end;

    [Test]
    procedure A_DrawAndReport()
    begin
        Cell.Open('RSR4F', 'a');
        State.StartCell('RSR4F');
        Cell.TakeRange(3);
        Report.Run(Report::"LT SQRP Failing Run Report", false);
        Cell.AddSteps(State.Take());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('RSR4F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('RSR4F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Next gives S+3, Next gives S+4, Current is S+4; b: Current is S+4, Next gives S+5; c: Current
    //   is S+5, Next gives S+6; z: Current is S+6; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('RSR4F', 'a:range(3)=S+0;next=S+3;next=S+4;cur=S+4; | b:cur=S+4;next=S+5; | c:cur=S+5;next=S+6; | z:cur=S+6; # a=0 b=0 c=0 z=0');
    end;
}

// R5 C: the report has an asserterror around a procedure that takes a Next and fails, then takes a Next.
codeunit 56370 "LT SQRP R5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        State: Codeunit "LT SQRP State";

    trigger OnRun()
    begin
        Cell.Make('RSR5C');
    end;

    [Test]
    procedure A_DrawAndReport()
    begin
        Cell.Open('RSR5C', 'a');
        State.StartCell('RSR5C');
        Cell.TakeRange(3);
        Report.Run(Report::"LT SQRP Trap Report", false);
        Cell.AddSteps(State.Take());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('RSR5C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('RSR5C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Next gives S+3, Next gives S+4, Current is S+4; b: Current is S+4, Next gives S+5; c: Current
    //   is S+5, Next gives S+6; z: Current is S+6; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('RSR5C', 'a:range(3)=S+0;next=S+3;next=S+4;cur=S+4; | b:cur=S+4;next=S+5; | c:cur=S+5;next=S+6; | z:cur=S+6; # a=0 b=0 c=0 z=0');
    end;
}

// R6 F: the report runs the report of R1 C, then takes a Next.
codeunit 56371 "LT SQRP R6 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        State: Codeunit "LT SQRP State";

    trigger OnRun()
    begin
        Cell.Make('RSR6F');
    end;

    [Test]
    procedure A_DrawAndReport()
    begin
        Cell.Open('RSR6F', 'a');
        State.StartCell('RSR6F');
        Cell.TakeRange(3);
        Report.Run(Report::"LT SQRP Outer Report", false);
        Cell.AddSteps(State.Take());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('RSR6F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('RSR6F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Next gives S+3, Next gives S+4, Current is S+4; b: Current is S+4, Next gives S+5; c: Current
    //   is S+5, Next gives S+6; z: Current is S+6; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('RSR6F', 'a:range(3)=S+0;next=S+3;next=S+4;cur=S+4; | b:cur=S+4;next=S+5; | c:cur=S+5;next=S+6; | z:cur=S+6; # a=0 b=0 c=0 z=0');
    end;
}

// R7 C: Report.RunModal of the report of R1 C.
codeunit 56372 "LT SQRP R7 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        State: Codeunit "LT SQRP State";

    trigger OnRun()
    begin
        Cell.Make('RSR7C');
    end;

    [Test]
    procedure A_DrawAndReport()
    begin
        Cell.Open('RSR7C', 'a');
        State.StartCell('RSR7C');
        Cell.TakeRange(3);
        Report.RunModal(Report::"LT SQRP Commit Report", false);
        Cell.AddSteps(State.Take());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('RSR7C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('RSR7C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Next gives S+3, Current is S+3; b: Current is S+3, Next gives S+4; c: Current is S+4, Next
    //   gives S+5; z: Current is S+5; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('RSR7C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}

// R8 F: a row, Commit(), then Report.SaveAs as Xml with a record filter: the data item runs a codeunit that takes a Next, changes the row and commits, and OnPostReport takes a Next.
codeunit 56373 "LT SQRP R8 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        State: Codeunit "LT SQRP State";
        Save: Codeunit "LT SQRP Save";

    trigger OnRun()
    begin
        Cell.Make('RSR8F');
    end;

    [Test]
    procedure A_DrawAndReport()
    begin
        Cell.Open('RSR8F', 'a');
        State.StartCell('RSR8F');
        Cell.TakeRange(3);
        Save.SaveAsXml();
        Cell.AddSteps(State.Take());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('RSR8F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('RSR8F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Next gives S+3, Next gives S+4, Current is S+4; b: Current is S+4, Next gives S+5; c: Current
    //   is S+5, Next gives S+6; z: Current is S+6; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('RSR8F', 'a:range(3)=S+0;next=S+3;next=S+4;cur=S+4; | b:cur=S+4;next=S+5; | c:cur=S+5;next=S+6; | z:cur=S+6; # a=0 b=0 c=0 z=0');
    end;
}

// R9 C: as R1 C, but the report runs inside an unguarded Codeunit.Run.
codeunit 56374 "LT SQRP R9 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        State: Codeunit "LT SQRP State";

    trigger OnRun()
    begin
        Cell.Make('RSR9C');
    end;

    [Test]
    procedure A_DrawAndReport()
    begin
        Cell.Open('RSR9C', 'a');
        State.StartCell('RSR9C');
        Cell.TakeRange(3);
        Codeunit.Run(Codeunit::"LT SQRP Report Run");
        Cell.AddSteps(State.Take());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('RSR9C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('RSR9C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Next gives S+3, Current is S+3; b: Current is S+3, Next gives S+4; c: Current is S+4, Next
    //   gives S+5; z: Current is S+5; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('RSR9C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}

// M1 F: a test under TransactionModel::AutoRollback inserts a row. The next test: Commit(), Next.
codeunit 56375 "LT SQRP M1 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('RSM1F');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure A_AutoRollbackWritesRow()
    begin
        Cell.Attach('RSM1F');
        Cell.InsertRow();
    end;

    [Test]
    procedure B_Draw()
    begin
        Cell.Open('RSM1F', 'a');
        Commit();
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('RSM1F', 'b');
    end;

    [Test]
    procedure D_ReadAndNext()
    begin
        Cell.ReadThenNext('RSM1F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Next gives S+0, Current is S+0; b: Current is S+0, Next gives S+1; c: Current is S+1, Next gives S+2; z: Current is
    //   S+2; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('RSM1F', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=0 b=0 c=0 z=0');
    end;
}
