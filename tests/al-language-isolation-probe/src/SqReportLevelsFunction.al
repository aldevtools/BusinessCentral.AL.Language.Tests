// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-run-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: whether it matters for a number sequence that was there before the tests how deep a Commit(), a Codeunit.Run, a trapped error or a report is
//   inside a report or a run, by which call the report was started, and whether a Commit() stands before a draw after a row under
//   TransactionModel::AutoRollback, or such a row or a report stands between the draws and the reads; under a test runner codeunit with TestIsolation = Function ("Isol Probe Runner Function", 61300).
//   SqReportStepsFunction.al has these steps one level deep.
// Fixtures used: the helpers of SqCodeunitRunFunction.al ("LT SQPR Cell"), of SqTrappedErrorFunction.al ("LT SQTE Errors"), of
//   SqReportsAndDrawsFunction.al ("LT SQBR Blob") and of SqReportStepsFunction.al ("LT SQRP State" and the runs and reports "LT SQRP ..."); the
//   helpers below.
// Probe (AL Runner issue 10628). It runs by the job "BC WebService" of ci.yml, runner 61300, in a web-service session without a client.
// The form of a cell and the names of the values are those of SqReportStepsFunction.al; the cells R1 C to R6 F named below are cells of that file. Every
//   report is without a request page.
// The last letter: C = company-specific, the overloads without CompanySpecific; F = CompanySpecific = false.
//   L1 C: A: Range(3), an unguarded run in an unguarded run that starts the report that commits.
//   L2 F: A: Range(3), as L1 C with three runs.
//   L3 C: A: Range(3), as L1 C with the outer run guarded.
//   L4 F: A: Range(3), a guarded run that starts the report that commits.
//   L5 C: A: Range(3), a report that runs a report that runs the report that commits.
//   L6 F: A: Range(3), a report with a run in a run; the inner one takes a Next, the outer one commits.
//   L7 C: A: Range(3), a report with a run that traps an error after a Next.
//   L8 F: A: Range(3), a report with a run that starts the report that commits.
//   L9 C: A: Range(3), a report that runs the reports of R2 F to R6 F.
//   L10 F: A: Range(3), an unguarded run that traps an error after a Next, without a report.
//   S1 C: A: Range(3), the reports of R2 F to R6 F by Report.RunModal.
//   S2 F: A: Range(3), an unguarded run that starts the reports of R2 F to R6 F.
//   S3 C: A: Range(3), a report saved as Xml that commits, runs a codeunit unguarded and guarded, traps an error and runs a report.
//   S4 F: A: Range(3), a report with two Commit(), two unguarded runs, two guarded runs and two trapped errors.
//   S5 C: A: Range(3), a guarded run that starts the reports of R2 F to R6 F.
//   M2 C: A: a row under TransactionModel::AutoRollback. B: Range(3), without a Commit() before it.
//   M3 F: A and B: each a row under TransactionModel::AutoRollback. C: Next, a row, Range(3).
//   M4 C: A: Range(3). B: a processing-only report and the report that commits and takes a Next, and passes.
//   M5 F: A: Range(3). B: reads Current and inserts a row under TransactionModel::AutoRollback.
// Values: S = the first number drawn in this run of the cell; every later number is relative to it. nostart = no number is drawn yet.
// Every expected value is a prediction until the job "BC WebService" has run: no number is undone at any level.
// Not in this file: a report with a request page; SaveAs as Pdf, Word or Excel; a page; another isolation than Function.
// Object ids: codeunits 56377-56381 and 56389 and reports 56382-56388 (helpers), codeunits 52656-52674, the cells in the order above.
// BC versions: 27.5, 28.5 and 29.0 by CI
// Measured by the job "BC WebService" of corpus pull request 3133 (run 52899999937) on BC 27.5, 28.5 and 29.0, the same on all three: no number is undone in
//   any cell, at any measured depth (up to three runs and the report they start, or three nested reports), by any of the calls and with or without the Commit() before the draw.

// A run around the run that starts "LT SQRP Commit Report".
codeunit 56377 "LT SQRL Second Run"
{
    trigger OnRun()
    begin
        Codeunit.Run(Codeunit::"LT SQRP Report Run");
    end;
}

// One more run around it.
codeunit 56378 "LT SQRL Third Run"
{
    trigger OnRun()
    begin
        Codeunit.Run(Codeunit::"LT SQRL Second Run");
    end;
}

// A run around the run that takes a Next; it commits.
codeunit 56379 "LT SQRL Draw Run"
{
    trigger OnRun()
    begin
        Codeunit.Run(Codeunit::"LT SQRP Draw");
        Commit();
    end;
}

// A run that traps an error after a Next.
codeunit 56380 "LT SQRL Trap Run"
{
    trigger OnRun()
    var
        Errors: Codeunit "LT SQTE Errors";
    begin
        asserterror DrawThenFail();
        Errors.CheckTrapped('LT SQRL');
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

// A run that starts the five reports of SqReportStepsFunction.al that run a codeunit, trap an error or run a report.
codeunit 56381 "LT SQRL Steps Run"
{
    trigger OnRun()
    begin
        Report.Run(Report::"LT SQRP Run Report", false);
        Report.Run(Report::"LT SQRP Guarded Report", false);
        Report.Run(Report::"LT SQRP Failing Run Report", false);
        Report.Run(Report::"LT SQRP Trap Report", false);
        Report.Run(Report::"LT SQRP Outer Report", false);
    end;
}

// A report around the report that runs "LT SQRP Commit Report".
report 56382 "LT SQRL Third Report"
{
    ProcessingOnly = true;
    UsageCategory = None;
    UseRequestPage = false;

    trigger OnPreReport()
    var
        State: Codeunit "LT SQRP State";
    begin
        Report.Run(Report::"LT SQRP Outer Report", false);
        State.Draw();
    end;
}

// A report with a run in a run.
report 56383 "LT SQRL Deep Run Report"
{
    ProcessingOnly = true;
    UsageCategory = None;
    UseRequestPage = false;

    trigger OnPreReport()
    var
        State: Codeunit "LT SQRP State";
    begin
        Codeunit.Run(Codeunit::"LT SQRL Draw Run");
        State.Draw();
    end;
}

// A report with a run that traps an error.
report 56384 "LT SQRL Trap Run Report"
{
    ProcessingOnly = true;
    UsageCategory = None;
    UseRequestPage = false;

    trigger OnPreReport()
    var
        State: Codeunit "LT SQRP State";
    begin
        Codeunit.Run(Codeunit::"LT SQRL Trap Run");
        State.Draw();
    end;
}

// A report with a run that starts a report that commits.
report 56385 "LT SQRL Report Run Report"
{
    ProcessingOnly = true;
    UsageCategory = None;
    UseRequestPage = false;

    trigger OnPreReport()
    var
        State: Codeunit "LT SQRP State";
    begin
        Codeunit.Run(Codeunit::"LT SQRP Report Run");
        State.Draw();
    end;
}

// A report that runs the five reports of "LT SQRL Steps Run".
report 56386 "LT SQRL Steps Report"
{
    ProcessingOnly = true;
    UsageCategory = None;
    UseRequestPage = false;

    trigger OnPreReport()
    begin
        Report.Run(Report::"LT SQRP Run Report", false);
        Report.Run(Report::"LT SQRP Guarded Report", false);
        Report.Run(Report::"LT SQRP Failing Run Report", false);
        Report.Run(Report::"LT SQRP Trap Report", false);
        Report.Run(Report::"LT SQRP Outer Report", false);
    end;
}

// A report with two of each step in its own code, and a Next at the end.
report 56387 "LT SQRL Many Steps Report"
{
    ProcessingOnly = true;
    UsageCategory = None;
    UseRequestPage = false;

    trigger OnPreReport()
    var
        State: Codeunit "LT SQRP State";
        Errors: Codeunit "LT SQTE Errors";
    begin
        Commit();
        Commit();
        Codeunit.Run(Codeunit::"LT SQRP Draw");
        Codeunit.Run(Codeunit::"LT SQRP Draw");
        if not Codeunit.Run(Codeunit::"LT SQRP Draw") then
            Error('the run failed: %1', GetLastErrorText());
        if not Codeunit.Run(Codeunit::"LT SQRP Draw") then
            Error('the run failed: %1', GetLastErrorText());
        asserterror DrawThenFail();
        Errors.CheckTrapped('LT SQRL');
        asserterror DrawThenFail();
        Errors.CheckTrapped('LT SQRL');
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

// The report that is saved as Xml: every step in its own code, and a Next at the end.
report 56388 "LT SQRL Xml Report"
{
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Numbers; Integer)
        {
            DataItemTableView = where(Number = const(1));

            column(Number; Number)
            {
            }
        }
    }

    trigger OnPreReport()
    var
        State: Codeunit "LT SQRP State";
        Errors: Codeunit "LT SQTE Errors";
    begin
        Commit();
        Codeunit.Run(Codeunit::"LT SQRP Draw");
        if not Codeunit.Run(Codeunit::"LT SQRP Draw") then
            Error('the run failed: %1', GetLastErrorText());
        asserterror DrawThenFail();
        Errors.CheckTrapped('LT SQRL');
        Report.Run(Report::"LT SQRP Outer Report", false);
        State.Draw();
        Commit();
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

codeunit 56389 "LT SQRL Save"
{
    procedure SaveAsXml()
    var
        TempBlob: Record "LT SQBR Blob" temporary;
        Target: OutStream;
    begin
        TempBlob.Content.CreateOutStream(Target);
        if not Report.SaveAs(Report::"LT SQRL Xml Report", '', ReportFormat::Xml, Target) then
            Error('the report was not saved: %1', GetLastErrorText());
    end;
}

// L1 C: A: Range(3), an unguarded run in an unguarded run that starts the report that commits.
codeunit 52656 "LT SQRL L1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        State: Codeunit "LT SQRP State";

    trigger OnRun()
    begin
        Cell.Make('RLL1C');
    end;

    [Test]
    procedure A_DrawAndSteps()
    begin
        Cell.Open('RLL1C', 'a');
        State.StartCell('RLL1C');
        Cell.TakeRange(3);
        Codeunit.Run(Codeunit::"LT SQRL Second Run");
        Cell.AddSteps(State.Take());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('RLL1C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('RLL1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Next gives S+3, Current is S+3; b: Current is S+3, Next gives S+4; c: Current is S+4, Next
    //   gives S+5; z: Current is S+5; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('RLL1C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}

// L2 F: A: Range(3), as L1 C with three runs.
codeunit 52657 "LT SQRL L2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        State: Codeunit "LT SQRP State";

    trigger OnRun()
    begin
        Cell.Make('RLL2F');
    end;

    [Test]
    procedure A_DrawAndSteps()
    begin
        Cell.Open('RLL2F', 'a');
        State.StartCell('RLL2F');
        Cell.TakeRange(3);
        Codeunit.Run(Codeunit::"LT SQRL Third Run");
        Cell.AddSteps(State.Take());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('RLL2F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('RLL2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Next gives S+3, Current is S+3; b: Current is S+3, Next gives S+4; c: Current is S+4, Next
    //   gives S+5; z: Current is S+5; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('RLL2F', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}

// L3 C: A: Range(3), as L1 C with the outer run guarded.
codeunit 52658 "LT SQRL L3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        State: Codeunit "LT SQRP State";

    trigger OnRun()
    begin
        Cell.Make('RLL3C');
    end;

    [Test]
    procedure A_DrawAndSteps()
    begin
        Cell.Open('RLL3C', 'a');
        State.StartCell('RLL3C');
        Cell.TakeRange(3);
        if not Codeunit.Run(Codeunit::"LT SQRL Second Run") then
            Error('the run failed: %1', GetLastErrorText());
        Cell.AddSteps(State.Take());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('RLL3C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('RLL3C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Next gives S+3, Current is S+3; b: Current is S+3, Next gives S+4; c: Current is S+4, Next
    //   gives S+5; z: Current is S+5; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('RLL3C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}

// L4 F: A: Range(3), a guarded run that starts the report that commits.
codeunit 52659 "LT SQRL L4 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        State: Codeunit "LT SQRP State";

    trigger OnRun()
    begin
        Cell.Make('RLL4F');
    end;

    [Test]
    procedure A_DrawAndSteps()
    begin
        Cell.Open('RLL4F', 'a');
        State.StartCell('RLL4F');
        Cell.TakeRange(3);
        if not Codeunit.Run(Codeunit::"LT SQRP Report Run") then
            Error('the run failed: %1', GetLastErrorText());
        Cell.AddSteps(State.Take());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('RLL4F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('RLL4F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Next gives S+3, Current is S+3; b: Current is S+3, Next gives S+4; c: Current is S+4, Next
    //   gives S+5; z: Current is S+5; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('RLL4F', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}

// L5 C: A: Range(3), a report that runs a report that runs the report that commits.
codeunit 52660 "LT SQRL L5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        State: Codeunit "LT SQRP State";

    trigger OnRun()
    begin
        Cell.Make('RLL5C');
    end;

    [Test]
    procedure A_DrawAndSteps()
    begin
        Cell.Open('RLL5C', 'a');
        State.StartCell('RLL5C');
        Cell.TakeRange(3);
        Report.Run(Report::"LT SQRL Third Report", false);
        Cell.AddSteps(State.Take());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('RLL5C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('RLL5C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Next gives S+3, Next gives S+4, Next gives S+5, Current is S+5; b: Current is S+5, Next gives
    //   S+6; c: Current is S+6, Next gives S+7; z: Current is S+7; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('RLL5C', 'a:range(3)=S+0;next=S+3;next=S+4;next=S+5;cur=S+5; | b:cur=S+5;next=S+6; | c:cur=S+6;next=S+7; | z:cur=S+7; # a=0 b=0 c=0 z=0');
    end;
}

// L6 F: A: Range(3), a report with a run in a run; the inner one takes a Next, the outer one commits.
codeunit 52661 "LT SQRL L6 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        State: Codeunit "LT SQRP State";

    trigger OnRun()
    begin
        Cell.Make('RLL6F');
    end;

    [Test]
    procedure A_DrawAndSteps()
    begin
        Cell.Open('RLL6F', 'a');
        State.StartCell('RLL6F');
        Cell.TakeRange(3);
        Report.Run(Report::"LT SQRL Deep Run Report", false);
        Cell.AddSteps(State.Take());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('RLL6F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('RLL6F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Next gives S+3, Next gives S+4, Current is S+4; b: Current is S+4, Next gives S+5; c: Current
    //   is S+5, Next gives S+6; z: Current is S+6; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('RLL6F', 'a:range(3)=S+0;next=S+3;next=S+4;cur=S+4; | b:cur=S+4;next=S+5; | c:cur=S+5;next=S+6; | z:cur=S+6; # a=0 b=0 c=0 z=0');
    end;
}

// L7 C: A: Range(3), a report with a run that traps an error after a Next.
codeunit 52662 "LT SQRL L7 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        State: Codeunit "LT SQRP State";

    trigger OnRun()
    begin
        Cell.Make('RLL7C');
    end;

    [Test]
    procedure A_DrawAndSteps()
    begin
        Cell.Open('RLL7C', 'a');
        State.StartCell('RLL7C');
        Cell.TakeRange(3);
        Report.Run(Report::"LT SQRL Trap Run Report", false);
        Cell.AddSteps(State.Take());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('RLL7C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('RLL7C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Next gives S+3, Next gives S+4, Current is S+4; b: Current is S+4, Next gives S+5; c: Current
    //   is S+5, Next gives S+6; z: Current is S+6; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('RLL7C', 'a:range(3)=S+0;next=S+3;next=S+4;cur=S+4; | b:cur=S+4;next=S+5; | c:cur=S+5;next=S+6; | z:cur=S+6; # a=0 b=0 c=0 z=0');
    end;
}

// L8 F: A: Range(3), a report with a run that starts the report that commits.
codeunit 52663 "LT SQRL L8 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        State: Codeunit "LT SQRP State";

    trigger OnRun()
    begin
        Cell.Make('RLL8F');
    end;

    [Test]
    procedure A_DrawAndSteps()
    begin
        Cell.Open('RLL8F', 'a');
        State.StartCell('RLL8F');
        Cell.TakeRange(3);
        Report.Run(Report::"LT SQRL Report Run Report", false);
        Cell.AddSteps(State.Take());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('RLL8F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('RLL8F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Next gives S+3, Next gives S+4, Current is S+4; b: Current is S+4, Next gives S+5; c: Current
    //   is S+5, Next gives S+6; z: Current is S+6; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('RLL8F', 'a:range(3)=S+0;next=S+3;next=S+4;cur=S+4; | b:cur=S+4;next=S+5; | c:cur=S+5;next=S+6; | z:cur=S+6; # a=0 b=0 c=0 z=0');
    end;
}

// L9 C: A: Range(3), a report that runs the reports of R2 F to R6 F.
codeunit 52664 "LT SQRL L9 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        State: Codeunit "LT SQRP State";

    trigger OnRun()
    begin
        Cell.Make('RLL9C');
    end;

    [Test]
    procedure A_DrawAndSteps()
    begin
        Cell.Open('RLL9C', 'a');
        State.StartCell('RLL9C');
        Cell.TakeRange(3);
        Report.Run(Report::"LT SQRL Steps Report", false);
        Cell.AddSteps(State.Take());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('RLL9C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('RLL9C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Next gives S+3, Next gives S+4, Next gives S+5, Next gives S+6, Next gives S+7, Next gives
    //   S+8, Next gives S+9, Next gives S+10, Next gives S+11, Next gives S+12, Current is S+12; b: Current is S+12, Next gives S+13; c: Current is
    //   S+13, Next gives S+14; z: Current is S+14; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('RLL9C', 'a:range(3)=S+0;next=S+3;next=S+4;next=S+5;next=S+6;next=S+7;next=S+8;next=S+9;next=S+10;next=S+11;next=S+12;cur=S+12; | b:cur=S+12;next=S+13; | c:cur=S+13;next=S+14; | z:cur=S+14; # a=0 b=0 c=0 z=0');
    end;
}

// L10 F: A: Range(3), an unguarded run that traps an error after a Next, without a report.
codeunit 52665 "LT SQRL L10 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        State: Codeunit "LT SQRP State";

    trigger OnRun()
    begin
        Cell.Make('RLL10F');
    end;

    [Test]
    procedure A_DrawAndSteps()
    begin
        Cell.Open('RLL10F', 'a');
        State.StartCell('RLL10F');
        Cell.TakeRange(3);
        Codeunit.Run(Codeunit::"LT SQRL Trap Run");
        Cell.AddSteps(State.Take());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('RLL10F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('RLL10F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Next gives S+3, Current is S+3; b: Current is S+3, Next gives S+4; c: Current is S+4, Next
    //   gives S+5; z: Current is S+5; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('RLL10F', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}

// S1 C: A: Range(3), the reports of R2 F to R6 F by Report.RunModal.
codeunit 52666 "LT SQRL S1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        State: Codeunit "LT SQRP State";

    trigger OnRun()
    begin
        Cell.Make('RLS1C');
    end;

    [Test]
    procedure A_DrawAndSteps()
    begin
        Cell.Open('RLS1C', 'a');
        State.StartCell('RLS1C');
        Cell.TakeRange(3);
        Report.RunModal(Report::"LT SQRP Run Report", false);
        Report.RunModal(Report::"LT SQRP Guarded Report", false);
        Report.RunModal(Report::"LT SQRP Failing Run Report", false);
        Report.RunModal(Report::"LT SQRP Trap Report", false);
        Report.RunModal(Report::"LT SQRP Outer Report", false);
        Cell.AddSteps(State.Take());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('RLS1C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('RLS1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Next gives S+3, Next gives S+4, Next gives S+5, Next gives S+6, Next gives S+7, Next gives
    //   S+8, Next gives S+9, Next gives S+10, Next gives S+11, Next gives S+12, Current is S+12; b: Current is S+12, Next gives S+13; c: Current is
    //   S+13, Next gives S+14; z: Current is S+14; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('RLS1C', 'a:range(3)=S+0;next=S+3;next=S+4;next=S+5;next=S+6;next=S+7;next=S+8;next=S+9;next=S+10;next=S+11;next=S+12;cur=S+12; | b:cur=S+12;next=S+13; | c:cur=S+13;next=S+14; | z:cur=S+14; # a=0 b=0 c=0 z=0');
    end;
}

// S2 F: A: Range(3), an unguarded run that starts the reports of R2 F to R6 F.
codeunit 52667 "LT SQRL S2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        State: Codeunit "LT SQRP State";

    trigger OnRun()
    begin
        Cell.Make('RLS2F');
    end;

    [Test]
    procedure A_DrawAndSteps()
    begin
        Cell.Open('RLS2F', 'a');
        State.StartCell('RLS2F');
        Cell.TakeRange(3);
        Codeunit.Run(Codeunit::"LT SQRL Steps Run");
        Cell.AddSteps(State.Take());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('RLS2F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('RLS2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Next gives S+3, Next gives S+4, Next gives S+5, Next gives S+6, Next gives S+7, Next gives
    //   S+8, Next gives S+9, Next gives S+10, Next gives S+11, Next gives S+12, Current is S+12; b: Current is S+12, Next gives S+13; c: Current is
    //   S+13, Next gives S+14; z: Current is S+14; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('RLS2F', 'a:range(3)=S+0;next=S+3;next=S+4;next=S+5;next=S+6;next=S+7;next=S+8;next=S+9;next=S+10;next=S+11;next=S+12;cur=S+12; | b:cur=S+12;next=S+13; | c:cur=S+13;next=S+14; | z:cur=S+14; # a=0 b=0 c=0 z=0');
    end;
}

// S3 C: A: Range(3), a report saved as Xml that commits, runs a codeunit unguarded and guarded, traps an error and runs a report.
codeunit 52668 "LT SQRL S3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Save: Codeunit "LT SQRL Save";
        State: Codeunit "LT SQRP State";

    trigger OnRun()
    begin
        Cell.Make('RLS3C');
    end;

    [Test]
    procedure A_DrawAndSteps()
    begin
        Cell.Open('RLS3C', 'a');
        State.StartCell('RLS3C');
        Cell.TakeRange(3);
        Save.SaveAsXml();
        Cell.AddSteps(State.Take());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('RLS3C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('RLS3C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Next gives S+3, Next gives S+4, Next gives S+5, Next gives S+6, Next gives S+7, Next gives
    //   S+8, Current is S+8; b: Current is S+8, Next gives S+9; c: Current is S+9, Next gives S+10; z: Current is S+10; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('RLS3C', 'a:range(3)=S+0;next=S+3;next=S+4;next=S+5;next=S+6;next=S+7;next=S+8;cur=S+8; | b:cur=S+8;next=S+9; | c:cur=S+9;next=S+10; | z:cur=S+10; # a=0 b=0 c=0 z=0');
    end;
}

// S4 F: A: Range(3), a report with two Commit(), two unguarded runs, two guarded runs and two trapped errors.
codeunit 52669 "LT SQRL S4 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        State: Codeunit "LT SQRP State";

    trigger OnRun()
    begin
        Cell.Make('RLS4F');
    end;

    [Test]
    procedure A_DrawAndSteps()
    begin
        Cell.Open('RLS4F', 'a');
        State.StartCell('RLS4F');
        Cell.TakeRange(3);
        Report.Run(Report::"LT SQRL Many Steps Report", false);
        Cell.AddSteps(State.Take());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('RLS4F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('RLS4F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Next gives S+3, Next gives S+4, Next gives S+5, Next gives S+6, Next gives S+7, Next gives
    //   S+8, Next gives S+9, Current is S+9; b: Current is S+9, Next gives S+10; c: Current is S+10, Next gives S+11; z: Current is S+11; rows a=0
    //   b=0 c=0 z=0.
    begin
        Cell.VerifyCell('RLS4F', 'a:range(3)=S+0;next=S+3;next=S+4;next=S+5;next=S+6;next=S+7;next=S+8;next=S+9;cur=S+9; | b:cur=S+9;next=S+10; | c:cur=S+10;next=S+11; | z:cur=S+11; # a=0 b=0 c=0 z=0');
    end;
}

// S5 C: A: Range(3), a guarded run that starts the reports of R2 F to R6 F.
codeunit 52670 "LT SQRL S5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        State: Codeunit "LT SQRP State";

    trigger OnRun()
    begin
        Cell.Make('RLS5C');
    end;

    [Test]
    procedure A_DrawAndSteps()
    begin
        Cell.Open('RLS5C', 'a');
        State.StartCell('RLS5C');
        Cell.TakeRange(3);
        if not Codeunit.Run(Codeunit::"LT SQRL Steps Run") then
            Error('the run failed: %1', GetLastErrorText());
        Cell.AddSteps(State.Take());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('RLS5C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('RLS5C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Next gives S+3, Next gives S+4, Next gives S+5, Next gives S+6, Next gives S+7, Next gives
    //   S+8, Next gives S+9, Next gives S+10, Next gives S+11, Next gives S+12, Current is S+12; b: Current is S+12, Next gives S+13; c: Current is
    //   S+13, Next gives S+14; z: Current is S+14; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('RLS5C', 'a:range(3)=S+0;next=S+3;next=S+4;next=S+5;next=S+6;next=S+7;next=S+8;next=S+9;next=S+10;next=S+11;next=S+12;cur=S+12; | b:cur=S+12;next=S+13; | c:cur=S+13;next=S+14; | z:cur=S+14; # a=0 b=0 c=0 z=0');
    end;
}

// M2 C: A: a row under TransactionModel::AutoRollback. B: Range(3), without a Commit() before it.
codeunit 52671 "LT SQRL M2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('RLM2C');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure A_AutoRollbackWritesRow()
    begin
        Cell.Open('RLM2C', 'a');
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Draw()
    begin
        Cell.OpenAndRead('RLM2C', 'b');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('RLM2C', 'c');
    end;

    [Test]
    procedure D_ReadAndNext()
    begin
        Cell.ReadThenNext('RLM2C', 'd');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: no number is drawn yet; b: no number is drawn yet, Range(3) starts at S+0, Current is S+2; c: Current is S+2, Next
    //   gives S+3; d: Current is S+3, Next gives S+4; z: Current is S+4; rows a=1 b=0 c=0 d=0 z=0.
    begin
        Cell.VerifyCell('RLM2C', 'a:nostart; | b:nostart;range(3)=S+0;cur=S+2; | c:cur=S+2;next=S+3; | d:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 d=0 z=0');
    end;
}

// M3 F: A and B: each a row under TransactionModel::AutoRollback. C: Next, a row, Range(3).
codeunit 52672 "LT SQRL M3 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('RLM3F');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure A_AutoRollbackWritesRow()
    begin
        Cell.Open('RLM3F', 'a');
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure B_AutoRollbackWritesRow()
    begin
        Cell.OpenAndRead('RLM3F', 'b');
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_Draw()
    begin
        Cell.OpenAndRead('RLM3F', 'c');
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure D_ReadAndNext()
    begin
        Cell.ReadThenNext('RLM3F', 'd');
    end;

    [Test]
    procedure E_ReadAndNext()
    begin
        Cell.ReadThenNext('RLM3F', 'e');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: no number is drawn yet; b: no number is drawn yet, no number is drawn yet; c: no number is drawn yet, Next gives S+0,
    //   Range(3) starts at S+1, Current is S+3; d: Current is S+3, Next gives S+4; e: Current is S+4, Next gives S+5; z: Current is S+5; rows a=1 b=1
    //   c=1 d=0 e=0 z=0.
    begin
        Cell.VerifyCell('RLM3F', 'a:nostart; | b:nostart;nostart; | c:nostart;next=S+0;range(3)=S+1;cur=S+3; | d:cur=S+3;next=S+4; | e:cur=S+4;next=S+5; | z:cur=S+5; # a=1 b=1 c=1 d=0 e=0 z=0');
    end;
}

// M4 C: A: Range(3). B: a processing-only report and the report that commits and takes a Next, and passes.
codeunit 52673 "LT SQRL M4 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        State: Codeunit "LT SQRP State";

    trigger OnRun()
    begin
        Cell.Make('RLM4C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('RLM4C', 'a');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Reports()
    begin
        Cell.OpenAndRead('RLM4C', 'b');
        State.StartCell('RLM4C');
        Report.Run(Report::"LT SQBR Quiet Report", false);
        Report.Run(Report::"LT SQRP Commit Report", false);
        Cell.AddSteps(State.Take());
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('RLM4C', 'c');
    end;

    [Test]
    procedure D_ReadAndNext()
    begin
        Cell.ReadThenNext('RLM4C', 'd');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Current is S+2; b: Current is S+2, Next gives S+3, Current is S+3; c: Current is S+3, Next
    //   gives S+4; d: Current is S+4, Next gives S+5; z: Current is S+5; rows a=0 b=0 c=0 d=0 z=0.
    begin
        Cell.VerifyCell('RLM4C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3;cur=S+3; | c:cur=S+3;next=S+4; | d:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 d=0 z=0');
    end;
}

// M5 F: A: Range(3). B: reads Current and inserts a row under TransactionModel::AutoRollback.
codeunit 52674 "LT SQRL M5 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('RLM5F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('RLM5F', 'a');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure B_AutoRollbackWritesRow()
    begin
        Cell.OpenAndRead('RLM5F', 'b');
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('RLM5F', 'c');
    end;

    [Test]
    procedure D_ReadAndNext()
    begin
        Cell.ReadThenNext('RLM5F', 'd');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Current is S+2; b: Current is S+2, Current is S+2; c: Current is S+2, Next gives S+3; d:
    //   Current is S+3, Next gives S+4; z: Current is S+4; rows a=0 b=1 c=0 d=0 z=0.
    begin
        Cell.VerifyCell('RLM5F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;cur=S+2; | c:cur=S+2;next=S+3; | d:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=1 c=0 d=0 z=0');
    end;
}
