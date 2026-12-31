// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
// Scope: whether the number of steps in a test that fails, their order and their mix matter for what the later tests of the codeunit read from a number
//   sequence that was there before the tests, under a test runner codeunit with TestIsolation = Function ("Isol Probe Runner Function", 61300).
//   SqFailedTestFunction.al has one Codeunit.Run, one trapped error or one report in the failed test; here there are two, five, and mixes of them.
// Fixtures used: the helpers of SqCodeunitRunFunction.al ("LT SQPR Cell", "LT SQPR Runs"), of SqTrappedErrorFunction.al ("LT SQTE Errors"), of
//   SqReportsAndDrawsFunction.al ("LT SQBR Steps", "LT SQBR Quiet Report") and of SqReportStepsFunction.al ("LT SQRP State", "LT SQRP Commit Report").
//   No helper of its own.
// Probe (AL Runner issue 10628). It runs by the job "BC WebService" of ci.yml, runner 61300, in a web-service session without a client.
// The form of a cell and the names of the values are those of SqFailedTestFunction.al.
// The last letter: C = company-specific, the overloads without CompanySpecific; F = CompanySpecific = false.
//   N1 C: A: two unguarded Codeunit.Run that each insert a row, Range(3), then fails.
//   N2 F: A: Range(3), five unguarded Codeunit.Run that each insert a row, then fails.
//   N3 C: A: a trapped Error (asserterror), Range(3), a trapped Error, then fails.
//   N4 F: A: Range(3), five trapped errors, then fails.
//   N5 C: A: a processing-only report, Range(3), the report again, then fails.
//   N6 F: A: the report five times, Range(3), then fails.
//   N7 C: A: a run that inserts a row, a trapped Error, a report, Range(3), the same three steps again, then fails.
//   N8 F: A: a row, Commit(), a run that inserts a row, Next, Commit(), a trapped Error, a report, a row, Range(3), then fails.
//   N9 C: A: two unguarded runs and a guarded one that each take Range(3), commit, take a Next, insert rows and commit, then fails.
//   N10 F: A: two guarded runs that each insert a row, commit and fail, Range(3), a third one, then fails.
//   N11 C: A: Range(3), a report that commits and takes a Next, twice, then fails.
//   N12 C: A: a run that inserts a row, a trapped Error, a report, then fails, without a draw. B: Commit(), Range(3).
//   N13 F: A: Range(3), and passes. B: a run that inserts a row, a trapped Error, a report, a row, then fails, without a draw.
//   N14 C: A: Range(3), twice a trapped Error after a Next in the same code, then fails.
//   N15 F: A: a report saved as Xml twice, Range(3), the same once more, then fails.
// Values: S = the first number drawn in this run of the cell; every later number is relative to it. nostart = no number is drawn yet.
// Every expected value is a prediction until the job "BC WebService" has run: a test that fails undoes no number, whatever it did before.
// Not in this file: a test that fails under another TransactionModel; a page; Restart and Delete; another isolation than Function.
// Object ids: codeunits 59815-59829, the cells in the order above.
// BC versions: 27.5, 28.5 and 29.0 by CI
// Measured by the job "BC WebService" of corpus pull request 3133 (run 52899999937) on BC 27.5, 28.5 and 29.0, the same on all three: no number is undone in
//   any cell, whatever the number, the order and the mix of the steps.

// N1 C: A: two unguarded Codeunit.Run that each insert a row, Range(3), then fails.
codeunit 59815 "LT SQFN N1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('FNN1C');
    end;

    [Test]
    procedure A_StepsThenFail_FailsOnPurpose()
    begin
        Cell.Open('FNN1C', 'a');
        Runs.Unguarded('FNN1C');
        Runs.Unguarded('FNN1C');
        Cell.TakeRange(3);
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('FNN1C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FNN1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Current is S+2; b: Current is S+2, Next gives S+3; c: Current is S+3, Next gives S+4; z:
    //   Current is S+4; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('FNN1C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

// N2 F: A: Range(3), five unguarded Codeunit.Run that each insert a row, then fails.
codeunit 59816 "LT SQFN N2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('FNN2F');
    end;

    [Test]
    procedure A_StepsThenFail_FailsOnPurpose()
    begin
        Cell.Open('FNN2F', 'a');
        Cell.TakeRange(3);
        Runs.Unguarded('FNN2F');
        Runs.Unguarded('FNN2F');
        Runs.Unguarded('FNN2F');
        Runs.Unguarded('FNN2F');
        Runs.Unguarded('FNN2F');
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('FNN2F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FNN2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Current is S+2; b: Current is S+2, Next gives S+3; c: Current is S+3, Next gives S+4; z:
    //   Current is S+4; rows a=5 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('FNN2F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=5 b=0 c=0 z=0');
    end;
}

// N3 C: A: a trapped Error (asserterror), Range(3), a trapped Error, then fails.
codeunit 59817 "LT SQFN N3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('FNN3C');
    end;

    [Test]
    procedure A_StepsThenFail_FailsOnPurpose()
    begin
        Cell.Open('FNN3C', 'a');
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('FNN3C');
        Cell.TakeRange(3);
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('FNN3C');
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('FNN3C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FNN3C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Current is S+2; b: Current is S+2, Next gives S+3; c: Current is S+3, Next gives S+4; z:
    //   Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('FNN3C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// N4 F: A: Range(3), five trapped errors, then fails.
codeunit 59818 "LT SQFN N4 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('FNN4F');
    end;

    [Test]
    procedure A_StepsThenFail_FailsOnPurpose()
    begin
        Cell.Open('FNN4F', 'a');
        Cell.TakeRange(3);
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('FNN4F');
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('FNN4F');
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('FNN4F');
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('FNN4F');
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('FNN4F');
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('FNN4F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FNN4F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Current is S+2; b: Current is S+2, Next gives S+3; c: Current is S+3, Next gives S+4; z:
    //   Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('FNN4F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// N5 C: A: a processing-only report, Range(3), the report again, then fails.
codeunit 59819 "LT SQFN N5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('FNN5C');
    end;

    [Test]
    procedure A_StepsThenFail_FailsOnPurpose()
    begin
        Cell.Open('FNN5C', 'a');
        Report.Run(Report::"LT SQBR Quiet Report", false);
        Cell.TakeRange(3);
        Report.Run(Report::"LT SQBR Quiet Report", false);
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('FNN5C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FNN5C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Current is S+2; b: Current is S+2, Next gives S+3; c: Current is S+3, Next gives S+4; z:
    //   Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('FNN5C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// N6 F: A: the report five times, Range(3), then fails.
codeunit 59820 "LT SQFN N6 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('FNN6F');
    end;

    [Test]
    procedure A_StepsThenFail_FailsOnPurpose()
    begin
        Cell.Open('FNN6F', 'a');
        Report.Run(Report::"LT SQBR Quiet Report", false);
        Report.Run(Report::"LT SQBR Quiet Report", false);
        Report.Run(Report::"LT SQBR Quiet Report", false);
        Report.Run(Report::"LT SQBR Quiet Report", false);
        Report.Run(Report::"LT SQBR Quiet Report", false);
        Cell.TakeRange(3);
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('FNN6F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FNN6F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Current is S+2; b: Current is S+2, Next gives S+3; c: Current is S+3, Next gives S+4; z:
    //   Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('FNN6F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// N7 C: A: a run that inserts a row, a trapped Error, a report, Range(3), the same three steps again, then fails.
codeunit 59821 "LT SQFN N7 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('FNN7C');
    end;

    [Test]
    procedure A_StepsThenFail_FailsOnPurpose()
    begin
        Cell.Open('FNN7C', 'a');
        Runs.Unguarded('FNN7C');
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('FNN7C');
        Report.Run(Report::"LT SQBR Quiet Report", false);
        Cell.TakeRange(3);
        Runs.Unguarded('FNN7C');
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('FNN7C');
        Report.Run(Report::"LT SQBR Quiet Report", false);
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('FNN7C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FNN7C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Current is S+2; b: Current is S+2, Next gives S+3; c: Current is S+3, Next gives S+4; z:
    //   Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('FNN7C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// N8 F: A: a row, Commit(), a run that inserts a row, Next, Commit(), a trapped Error, a report, a row, Range(3), then fails.
codeunit 59822 "LT SQFN N8 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('FNN8F');
    end;

    [Test]
    procedure A_StepsThenFail_FailsOnPurpose()
    begin
        Cell.Open('FNN8F', 'a');
        Cell.InsertRow();
        Commit();
        Runs.Unguarded('FNN8F');
        Cell.TakeNext();
        Commit();
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('FNN8F');
        Report.Run(Report::"LT SQBR Quiet Report", false);
        Cell.InsertRow();
        Cell.TakeRange(3);
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('FNN8F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FNN8F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Next gives S+0, Range(3) starts at S+1, Current is S+3; b: Current is S+3, Next gives S+4; c: Current is S+4, Next
    //   gives S+5; z: Current is S+5; rows a=3 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('FNN8F', 'a:next=S+0;range(3)=S+1;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=3 b=0 c=0 z=0');
    end;
}

// N9 C: A: two unguarded runs and a guarded one that each take Range(3), commit, take a Next, insert rows and commit, then fails.
codeunit 59823 "LT SQFN N9 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('FNN9C');
    end;

    [Test]
    procedure A_StepsThenFail_FailsOnPurpose()
    begin
        Cell.Open('FNN9C', 'a');
        Runs.TakeUnguarded('FNN9C', Cell, false);
        Runs.TakeUnguarded('FNN9C', Cell, false);
        Runs.TakeGuarded('FNN9C', Cell, false);
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('FNN9C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FNN9C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Next gives S+3, Range(3) starts at S+4, Next gives S+7, Range(3) starts at S+8, Next gives
    //   S+11, Current is S+11; b: Current is S+11, Next gives S+12; c: Current is S+12, Next gives S+13; z: Current is S+13; rows a=6 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('FNN9C', 'a:range(3)=S+0;next=S+3;range(3)=S+4;next=S+7;range(3)=S+8;next=S+11;cur=S+11; | b:cur=S+11;next=S+12; | c:cur=S+12;next=S+13; | z:cur=S+13; # a=6 b=0 c=0 z=0');
    end;
}

// N10 F: A: two guarded runs that each insert a row, commit and fail, Range(3), a third one, then fails.
codeunit 59824 "LT SQFN N10 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('FNN10F');
    end;

    [Test]
    procedure A_StepsThenFail_FailsOnPurpose()
    begin
        Cell.Open('FNN10F', 'a');
        Runs.Failing('FNN10F');
        Runs.Failing('FNN10F');
        Cell.TakeRange(3);
        Runs.Failing('FNN10F');
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('FNN10F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FNN10F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Current is S+2; b: Current is S+2, Next gives S+3; c: Current is S+3, Next gives S+4; z:
    //   Current is S+4; rows a=3 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('FNN10F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=3 b=0 c=0 z=0');
    end;
}

// N11 C: A: Range(3), a report that commits and takes a Next, twice, then fails.
codeunit 59825 "LT SQFN N11 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";
        State: Codeunit "LT SQRP State";

    trigger OnRun()
    begin
        Cell.Make('FNN11C');
    end;

    [Test]
    procedure A_StepsThenFail_FailsOnPurpose()
    begin
        Cell.Open('FNN11C', 'a');
        State.StartCell('FNN11C');
        Cell.TakeRange(3);
        Report.Run(Report::"LT SQRP Commit Report", false);
        Cell.AddSteps(State.Take());
        Report.Run(Report::"LT SQRP Commit Report", false);
        Cell.AddSteps(State.Take());
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('FNN11C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FNN11C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Next gives S+3, Next gives S+4, Current is S+4; b: Current is S+4, Next gives S+5; c: Current
    //   is S+5, Next gives S+6; z: Current is S+6; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('FNN11C', 'a:range(3)=S+0;next=S+3;next=S+4;cur=S+4; | b:cur=S+4;next=S+5; | c:cur=S+5;next=S+6; | z:cur=S+6; # a=0 b=0 c=0 z=0');
    end;
}

// N12 C: A: a run that inserts a row, a trapped Error, a report, then fails, without a draw. B: Commit(), Range(3).
codeunit 59826 "LT SQFN N12 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('FNN12C');
    end;

    [Test]
    procedure A_StepsThenFail_FailsOnPurpose()
    begin
        Cell.Open('FNN12C', 'a');
        Runs.Unguarded('FNN12C');
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('FNN12C');
        Report.Run(Report::"LT SQBR Quiet Report", false);
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_Draw()
    begin
        Cell.OpenAndRead('FNN12C', 'b');
        Commit();
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FNN12C', 'c');
    end;

    [Test]
    procedure D_ReadAndNext()
    begin
        Cell.ReadThenNext('FNN12C', 'd');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: no number is drawn yet; b: no number is drawn yet, Range(3) starts at S+0, Current is S+2; c: Current is S+2, Next
    //   gives S+3; d: Current is S+3, Next gives S+4; z: Current is S+4; rows a=0 b=0 c=0 d=0 z=0.
    begin
        Cell.VerifyCell('FNN12C', 'a:nostart; | b:nostart;range(3)=S+0;cur=S+2; | c:cur=S+2;next=S+3; | d:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 d=0 z=0');
    end;
}

// N13 F: A: Range(3), and passes. B: a run that inserts a row, a trapped Error, a report, a row, then fails, without a draw.
codeunit 59827 "LT SQFN N13 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('FNN13F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('FNN13F', 'a');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_StepsThenFail_FailsOnPurpose()
    begin
        Cell.OpenAndRead('FNN13F', 'b');
        Runs.Unguarded('FNN13F');
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('FNN13F');
        Report.Run(Report::"LT SQBR Quiet Report", false);
        Cell.InsertRow();
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FNN13F', 'c');
    end;

    [Test]
    procedure D_ReadAndNext()
    begin
        Cell.ReadThenNext('FNN13F', 'd');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Current is S+2; b: Current is S+2, Current is S+2; c: Current is S+2, Next gives S+3; d:
    //   Current is S+3, Next gives S+4; z: Current is S+4; rows a=0 b=1 c=0 d=0 z=0.
    begin
        Cell.VerifyCell('FNN13F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;cur=S+2; | c:cur=S+2;next=S+3; | d:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=1 c=0 d=0 z=0');
    end;
}

// N14 C: A: Range(3), twice a trapped Error after a Next in the same code, then fails.
codeunit 59828 "LT SQFN N14 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('FNN14C');
    end;

    [Test]
    procedure A_StepsThenFail_FailsOnPurpose()
    begin
        Cell.Open('FNN14C', 'a');
        Cell.TakeRange(3);
        asserterror DrawThenFail();
        Errors.CheckTrapped('FNN14C');
        asserterror DrawThenFail();
        Errors.CheckTrapped('FNN14C');
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('FNN14C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FNN14C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Next gives S+3, Next gives S+4, Current is S+4; b: Current is S+4, Next gives S+5; c: Current
    //   is S+5, Next gives S+6; z: Current is S+6; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('FNN14C', 'a:range(3)=S+0;next=S+3;next=S+4;cur=S+4; | b:cur=S+4;next=S+5; | c:cur=S+5;next=S+6; | z:cur=S+6; # a=0 b=0 c=0 z=0');
    end;

    local procedure DrawThenFail()
    begin
        Cell.TakeNext();
        Error(Errors.OnPurpose());
    end;
}

// N15 F: A: a report saved as Xml twice, Range(3), the same once more, then fails.
codeunit 59829 "LT SQFN N15 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";
        Steps: Codeunit "LT SQBR Steps";

    trigger OnRun()
    begin
        Cell.Make('FNN15F');
    end;

    [Test]
    procedure A_StepsThenFail_FailsOnPurpose()
    begin
        Cell.Open('FNN15F', 'a');
        Steps.SaveAsXml();
        Steps.SaveAsXml();
        Cell.TakeRange(3);
        Steps.SaveAsXml();
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('FNN15F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FNN15F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Current is S+2; b: Current is S+2, Next gives S+3; c: Current is S+3, Next gives S+4; z:
    //   Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('FNN15F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}
