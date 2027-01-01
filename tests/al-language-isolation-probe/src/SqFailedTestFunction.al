// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
// Scope: what the later tests of a test codeunit read from a number sequence that was there before the tests, when a test of the codeunit fails: the test
//   that draws, a test before it, or a test between the draws and the reads, under a test runner codeunit with TestIsolation = Function
//   ("Isol Probe Runner Function", 61300).
// Fixtures used: the helpers of SqCodeunitRunFunction.al ("LT SQPR Cell", "LT SQPR Runs", "LT SQPR Row"), of SqTrappedErrorFunction.al ("LT SQTE Errors") and
//   of SqReportsAndDrawsFunction.al ("LT SQBR Steps", "LT SQBR Quiet Report"). No helper of its own.
// Probe (AL Runner issue 10628). It runs by the job "BC WebService" of ci.yml, runner 61300, in a web-service session without a client.
// The form of a cell and the names of the values are those of SqCodeunitRunFunction.al: the OnRun of a cell codeunit makes the sequence and commits when it
//   is missing; the later tests each read the rows and Current, then take a Next and insert a row; Z compares the whole log of the cell. The log is
//   a variable of a SingleInstance codeunit, so a test that fails keeps its line. A test that fails on purpose has a name that ends in
//   _FailsOnPurpose, and its error is its last statement.
// The last letter: C = company-specific, the overloads without CompanySpecific; F = CompanySpecific = false.
//   X1 C: A: Range(3), then fails. B: Commit(), Range(3), Next, and passes.
//   X1 F: A: Range(3), then fails. B: Next, a row, and passes.
//   X2 C: A: Range(3), then fails. B: Range(3), then fails.
//   X3 F: A: Range(3), and passes. B: Range(3), then fails.
//   X4 C: A: Range(3), Commit(), Next, a row, then fails by an Error.
//   X4T F: As X4 C, but A fails by a TestField.
//   X4G C: As X4 C, but A fails by a Get.
//   X5 F: A: a row, Commit(), then fails. B: Commit(), Next.
//   X6 C: A: Range(3), and Next of a second sequence. B: reads the second sequence only, then fails.
//   X7 C: A: a guarded Codeunit.Run that inserts a row and ends well, Range(3), then fails.
//   X7U F: A: Range(3), an unguarded Codeunit.Run that inserts a row, then fails.
//   X7A C: A: a row, an unguarded Codeunit.Run that inserts a row, then fails, without a draw. B: Commit(), Next.
//   X7B F: A: as X7A C. B: Range(3), Next, a row, without a Commit().
//   X7W C: A: a row, an unguarded Codeunit.Run that inserts a row, Range(3), then fails.
//   X8 C: A: Range(3), a trapped Error (asserterror), then fails.
//   X8R F: A: Range(3), a guarded Codeunit.Run that inserts a row, commits and fails, then fails itself.
//   X9 C: A: Range(3), a processing-only report, then fails.
//   X9S F: A: Range(3), a report saved as Xml, then fails.
//   F1 C: A: Next, then fails.
//   F2 F: A: Commit(), Next, Commit(), Next, then fails.
//   F3 C: A: a row, Next, a row, then fails.
//   G1 C: A: fails. B: Commit(), Next.
//   G2 F: A: a row, then fails. B: Commit(), Next.
//   H1 C: A: Range(3). B: fails and never touches the sequence.
// Values: S = the first number drawn in this run of the cell; every later number is relative to it. nostart = no number is drawn yet.
// Measured by the job "BC WebService" of corpus pull request 3105 on BC 27.5, 28.5 and 29.0, the same on all three: a test that fails undoes no number, and the end of every test
//   undoes its rows.
// Not in this file: a test that fails under another TransactionModel; Restart and Delete; a sequence that a test makes itself; a TestPage (cells M2
//   and M5 of SqBesideShapesFunction.al); another isolation than Function.
// Object ids: codeunits 56332-56355, the cells in the order above.
// BC versions: 27.5, 28.5 and 29.0 by CI

// X1 C: A: Range(3), then fails. B: Commit(), Range(3), Next, and passes.
codeunit 56332 "LT SQFT X1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('FTX1C');
    end;

    [Test]
    procedure A_DrawThenFail_FailsOnPurpose()
    begin
        Cell.Open('FTX1C', 'a');
        Cell.TakeRange(3);
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_Draw()
    begin
        Cell.OpenAndRead('FTX1C', 'b');
        Commit();
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX1C', 'c');
    end;

    [Test]
    procedure D_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX1C', 'd');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Current is S+2; b: Current is S+2, Range(3) starts at S+3, Next gives S+6, Current is S+6; c:
    //   Current is S+6, Next gives S+7; d: Current is S+7, Next gives S+8; z: Current is S+8; rows a=0 b=0 c=0 d=0 z=0.
    begin
        Cell.VerifyCell('FTX1C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;range(3)=S+3;next=S+6;cur=S+6; | c:cur=S+6;next=S+7; | d:cur=S+7;next=S+8; | z:cur=S+8; # a=0 b=0 c=0 d=0 z=0');
    end;
}

// X1 F: A: Range(3), then fails. B: Next, a row, and passes.
codeunit 56333 "LT SQFT X1 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('FTX1F');
    end;

    [Test]
    procedure A_DrawThenFail_FailsOnPurpose()
    begin
        Cell.Open('FTX1F', 'a');
        Cell.TakeRange(3);
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_Draw()
    begin
        Cell.OpenAndRead('FTX1F', 'b');
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX1F', 'c');
    end;

    [Test]
    procedure D_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX1F', 'd');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Current is S+2; b: Current is S+2, Next gives S+3, Current is S+3; c: Current is S+3, Next
    //   gives S+4; d: Current is S+4, Next gives S+5; z: Current is S+5; rows a=0 b=1 c=0 d=0 z=0.
    begin
        Cell.VerifyCell('FTX1F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3;cur=S+3; | c:cur=S+3;next=S+4; | d:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=1 c=0 d=0 z=0');
    end;
}

// X2 C: A: Range(3), then fails. B: Range(3), then fails.
codeunit 56334 "LT SQFT X2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('FTX2C');
    end;

    [Test]
    procedure A_DrawThenFail_FailsOnPurpose()
    begin
        Cell.Open('FTX2C', 'a');
        Cell.TakeRange(3);
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_DrawThenFail_FailsOnPurpose()
    begin
        Cell.OpenAndRead('FTX2C', 'b');
        Cell.TakeRange(3);
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX2C', 'c');
    end;

    [Test]
    procedure D_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX2C', 'd');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Current is S+2; b: Current is S+2, Range(3) starts at S+3, Current is S+5; c: Current is S+5,
    //   Next gives S+6; d: Current is S+6, Next gives S+7; z: Current is S+7; rows a=0 b=0 c=0 d=0 z=0.
    begin
        Cell.VerifyCell('FTX2C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;range(3)=S+3;cur=S+5; | c:cur=S+5;next=S+6; | d:cur=S+6;next=S+7; | z:cur=S+7; # a=0 b=0 c=0 d=0 z=0');
    end;
}

// X3 F: A: Range(3), and passes. B: Range(3), then fails.
codeunit 56335 "LT SQFT X3 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('FTX3F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('FTX3F', 'a');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_DrawThenFail_FailsOnPurpose()
    begin
        Cell.OpenAndRead('FTX3F', 'b');
        Cell.TakeRange(3);
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX3F', 'c');
    end;

    [Test]
    procedure D_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX3F', 'd');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Current is S+2; b: Current is S+2, Range(3) starts at S+3, Current is S+5; c: Current is S+5,
    //   Next gives S+6; d: Current is S+6, Next gives S+7; z: Current is S+7; rows a=0 b=0 c=0 d=0 z=0.
    begin
        Cell.VerifyCell('FTX3F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;range(3)=S+3;cur=S+5; | c:cur=S+5;next=S+6; | d:cur=S+6;next=S+7; | z:cur=S+7; # a=0 b=0 c=0 d=0 z=0');
    end;
}

// X4 C: A: Range(3), Commit(), Next, a row, then fails by an Error.
codeunit 56336 "LT SQFT X4 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('FTX4C');
    end;

    [Test]
    procedure A_DrawThenFail_FailsOnPurpose()
    begin
        Cell.Open('FTX4C', 'a');
        Cell.TakeRange(3);
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX4C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX4C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Next gives S+3, Current is S+3; b: Current is S+3, Next gives S+4; c: Current is S+4, Next
    //   gives S+5; z: Current is S+5; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('FTX4C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=1 b=0 c=0 z=0');
    end;
}

// X4T F: As X4 C, but A fails by a TestField.
codeunit 56337 "LT SQFT X4T F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('FTX4TF');
    end;

    [Test]
    procedure A_DrawThenFail_FailsOnPurpose()
    var
        Row: Record "LT SQPR Row";
    begin
        Cell.Open('FTX4TF', 'a');
        Cell.TakeRange(3);
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
        Row.TestField(Id);
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX4TF', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX4TF', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Next gives S+3, Current is S+3; b: Current is S+3, Next gives S+4; c: Current is S+4, Next
    //   gives S+5; z: Current is S+5; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('FTX4TF', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=1 b=0 c=0 z=0');
    end;
}

// X4G C: As X4 C, but A fails by a Get.
codeunit 56338 "LT SQFT X4G C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('FTX4GC');
    end;

    [Test]
    procedure A_DrawThenFail_FailsOnPurpose()
    var
        Row: Record "LT SQPR Row";
    begin
        Cell.Open('FTX4GC', 'a');
        Cell.TakeRange(3);
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
        Row.Get('NOROW', 1);
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX4GC', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX4GC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Next gives S+3, Current is S+3; b: Current is S+3, Next gives S+4; c: Current is S+4, Next
    //   gives S+5; z: Current is S+5; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('FTX4GC', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=1 b=0 c=0 z=0');
    end;
}

// X5 F: A: a row, Commit(), then fails. B: Commit(), Next.
codeunit 56339 "LT SQFT X5 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('FTX5F');
    end;

    [Test]
    procedure A_Fail_FailsOnPurpose()
    begin
        Cell.Open('FTX5F', 'a');
        Cell.InsertRow();
        Commit();
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_Draw()
    begin
        Cell.Open('FTX5F', 'b');
        Commit();
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX5F', 'c');
    end;

    [Test]
    procedure D_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX5F', 'd');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: no number drawn yet; b: Next gives S+0, Current is S+0; c: Current is S+0, Next gives S+1; d: Current is S+1, Next
    //   gives S+2; z: Current is S+2; rows a=1 b=0 c=0 d=0 z=0.
    begin
        Cell.VerifyCell('FTX5F', 'a:nostart; | b:next=S+0;cur=S+0; | c:cur=S+0;next=S+1; | d:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 d=0 z=0');
    end;
}

// X6 C: A: Range(3), and Next of a second sequence. B: reads the second sequence only, then fails.
codeunit 56340 "LT SQFT X6 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";
        Other: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('FTX6C');
        Other.Make('FTO6C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('FTX6C', 'a');
        Cell.TakeRange(3);
        Cell.CloseDraw();
        Other.Open('FTO6C', 'a');
        Other.TakeNext();
        Other.CloseDraw();
    end;

    [Test]
    procedure B_ReadOtherThenFail_FailsOnPurpose()
    begin
        Other.ReadOnly('FTO6C', 'b');
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX6C', 'c');
    end;

    [Test]
    procedure D_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX6C', 'd');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Current is S+2; c: Current is S+2, Next gives S+3; d: Current is S+3, Next gives S+4; z:
    //   Current is S+4; rows a=0 c=0 d=0 z=0.
    // The second sequence reads a: Next gives S+0, Current is S+0; b: Current is S+0; z: Current is S+0; rows a=0 b=0 z=0.
    begin
        Cell.VerifyCell('FTX6C', 'a:range(3)=S+0;cur=S+2; | c:cur=S+2;next=S+3; | d:cur=S+3;next=S+4; | z:cur=S+4; # a=0 c=0 d=0 z=0');
        Other.VerifyCell('FTO6C', 'a:next=S+0;cur=S+0; | b:cur=S+0; | z:cur=S+0; # a=0 b=0 z=0');
    end;
}

// X7 C: A: a guarded Codeunit.Run that inserts a row and ends well, Range(3), then fails.
codeunit 56341 "LT SQFT X7 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('FTX7C');
    end;

    [Test]
    procedure A_DrawThenFail_FailsOnPurpose()
    begin
        Cell.Open('FTX7C', 'a');
        Runs.Guarded('FTX7C');
        Cell.TakeRange(3);
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX7C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX7C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Current is S+2; b: Current is S+2, Next gives S+3; c: Current is S+3, Next gives S+4; z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('FTX7C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

// X7U F: A: Range(3), an unguarded Codeunit.Run that inserts a row, then fails.
codeunit 56342 "LT SQFT X7U F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('FTX7UF');
    end;

    [Test]
    procedure A_DrawThenFail_FailsOnPurpose()
    begin
        Cell.Open('FTX7UF', 'a');
        Cell.TakeRange(3);
        Runs.Unguarded('FTX7UF');
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX7UF', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX7UF', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Current is S+2; b: Current is S+2, Next gives S+3; c: Current is S+3, Next gives S+4; z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('FTX7UF', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

// X7A C: A: a row, an unguarded Codeunit.Run that inserts a row, then fails, without a draw. B: Commit(), Next.
codeunit 56343 "LT SQFT X7A C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('FTX7AC');
    end;

    [Test]
    procedure A_RunThenFail_FailsOnPurpose()
    begin
        Cell.Open('FTX7AC', 'a');
        Cell.InsertRow();
        Runs.Unguarded('FTX7AC');
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_Draw()
    begin
        Cell.Open('FTX7AC', 'b');
        Commit();
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX7AC', 'c');
    end;

    [Test]
    procedure D_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX7AC', 'd');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: no number drawn yet; b: Next gives S+0, Current is S+0; c: Current is S+0, Next gives S+1; d: Current is S+1, Next
    //   gives S+2; z: Current is S+2; rows a=2 b=0 c=0 d=0 z=0.
    begin
        Cell.VerifyCell('FTX7AC', 'a:nostart; | b:next=S+0;cur=S+0; | c:cur=S+0;next=S+1; | d:cur=S+1;next=S+2; | z:cur=S+2; # a=2 b=0 c=0 d=0 z=0');
    end;
}

// X7B F: A: as X7A C. B: Range(3), Next, a row, without a Commit().
codeunit 56344 "LT SQFT X7B F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('FTX7BF');
    end;

    [Test]
    procedure A_RunThenFail_FailsOnPurpose()
    begin
        Cell.Open('FTX7BF', 'a');
        Cell.InsertRow();
        Runs.Unguarded('FTX7BF');
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_Draw()
    begin
        Cell.Open('FTX7BF', 'b');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX7BF', 'c');
    end;

    [Test]
    procedure D_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX7BF', 'd');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: no number drawn yet; b: Range(3) starts at S+0, Next gives S+3, Current is S+3; c: Current is S+3, Next gives S+4; d:
    //   Current is S+4, Next gives S+5; z: Current is S+5; rows a=2 b=1 c=0 d=0 z=0.
    begin
        Cell.VerifyCell('FTX7BF', 'a:nostart; | b:range(3)=S+0;next=S+3;cur=S+3; | c:cur=S+3;next=S+4; | d:cur=S+4;next=S+5; | z:cur=S+5; # a=2 b=1 c=0 d=0 z=0');
    end;
}

// X7W C: A: a row, an unguarded Codeunit.Run that inserts a row, Range(3), then fails.
codeunit 56345 "LT SQFT X7W C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('FTX7WC');
    end;

    [Test]
    procedure A_DrawThenFail_FailsOnPurpose()
    begin
        Cell.Open('FTX7WC', 'a');
        Cell.InsertRow();
        Runs.Unguarded('FTX7WC');
        Cell.TakeRange(3);
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX7WC', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX7WC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Current is S+2; b: Current is S+2, Next gives S+3; c: Current is S+3, Next gives S+4; z:
    //   Current is S+4; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('FTX7WC', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

// X8 C: A: Range(3), a trapped Error (asserterror), then fails.
codeunit 56346 "LT SQFT X8 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('FTX8C');
    end;

    [Test]
    procedure A_DrawThenFail_FailsOnPurpose()
    begin
        Cell.Open('FTX8C', 'a');
        Cell.TakeRange(3);
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('FTX8C');
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX8C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX8C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Current is S+2; b: Current is S+2, Next gives S+3; c: Current is S+3, Next gives S+4; z:
    //   Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('FTX8C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// X8R F: A: Range(3), a guarded Codeunit.Run that inserts a row, commits and fails, then fails itself.
codeunit 56347 "LT SQFT X8R F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('FTX8RF');
    end;

    [Test]
    procedure A_DrawThenFail_FailsOnPurpose()
    begin
        Cell.Open('FTX8RF', 'a');
        Cell.TakeRange(3);
        Runs.Failing('FTX8RF');
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX8RF', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX8RF', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Current is S+2; b: Current is S+2, Next gives S+3; c: Current is S+3, Next gives S+4; z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('FTX8RF', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

// X9 C: A: Range(3), a processing-only report, then fails.
codeunit 56348 "LT SQFT X9 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('FTX9C');
    end;

    [Test]
    procedure A_DrawThenFail_FailsOnPurpose()
    begin
        Cell.Open('FTX9C', 'a');
        Cell.TakeRange(3);
        Report.Run(Report::"LT SQBR Quiet Report", false);
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX9C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX9C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Current is S+2; b: Current is S+2, Next gives S+3; c: Current is S+3, Next gives S+4; z:
    //   Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('FTX9C', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// X9S F: A: Range(3), a report saved as Xml, then fails.
codeunit 56349 "LT SQFT X9S F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";
        Steps: Codeunit "LT SQBR Steps";

    trigger OnRun()
    begin
        Cell.Make('FTX9SF');
    end;

    [Test]
    procedure A_DrawThenFail_FailsOnPurpose()
    begin
        Cell.Open('FTX9SF', 'a');
        Cell.TakeRange(3);
        Steps.SaveAsXml();
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX9SF', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FTX9SF', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Current is S+2; b: Current is S+2, Next gives S+3; c: Current is S+3, Next gives S+4; z:
    //   Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('FTX9SF', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// F1 C: A: Next, then fails.
codeunit 56350 "LT SQFT F1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('FTF1C');
    end;

    [Test]
    procedure A_DrawThenFail_FailsOnPurpose()
    begin
        Cell.Open('FTF1C', 'a');
        Cell.TakeNext();
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('FTF1C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FTF1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Next gives S+0, Current is S+0; b: Current is S+0, Next gives S+1; c: Current is S+1, Next gives S+2; z: Current is
    //   S+2; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('FTF1C', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=0 b=0 c=0 z=0');
    end;
}

// F2 F: A: Commit(), Next, Commit(), Next, then fails.
codeunit 56351 "LT SQFT F2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('FTF2F');
    end;

    [Test]
    procedure A_DrawThenFail_FailsOnPurpose()
    begin
        Cell.Open('FTF2F', 'a');
        Commit();
        Cell.TakeNext();
        Commit();
        Cell.TakeNext();
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('FTF2F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FTF2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Next gives S+0, Next gives S+1, Current is S+1; b: Current is S+1, Next gives S+2; c: Current is S+2, Next gives S+3;
    //   z: Current is S+3; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('FTF2F', 'a:next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3; # a=0 b=0 c=0 z=0');
    end;
}

// F3 C: A: a row, Next, a row, then fails.
codeunit 56352 "LT SQFT F3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('FTF3C');
    end;

    [Test]
    procedure A_DrawThenFail_FailsOnPurpose()
    begin
        Cell.Open('FTF3C', 'a');
        Cell.InsertRow();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('FTF3C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FTF3C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Next gives S+0, Current is S+0; b: Current is S+0, Next gives S+1; c: Current is S+1, Next gives S+2; z: Current is
    //   S+2; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('FTF3C', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=2 b=0 c=0 z=0');
    end;
}

// G1 C: A: fails. B: Commit(), Next.
codeunit 56353 "LT SQFT G1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('FTG1C');
    end;

    [Test]
    procedure A_Fail_FailsOnPurpose()
    begin
        Cell.Open('FTG1C', 'a');
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_Draw()
    begin
        Cell.Open('FTG1C', 'b');
        Commit();
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FTG1C', 'c');
    end;

    [Test]
    procedure D_ReadAndNext()
    begin
        Cell.ReadThenNext('FTG1C', 'd');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: no number drawn yet; b: Next gives S+0, Current is S+0; c: Current is S+0, Next gives S+1; d: Current is S+1, Next
    //   gives S+2; z: Current is S+2; rows a=0 b=0 c=0 d=0 z=0.
    begin
        Cell.VerifyCell('FTG1C', 'a:nostart; | b:next=S+0;cur=S+0; | c:cur=S+0;next=S+1; | d:cur=S+1;next=S+2; | z:cur=S+2; # a=0 b=0 c=0 d=0 z=0');
    end;
}

// G2 F: A: a row, then fails. B: Commit(), Next.
codeunit 56354 "LT SQFT G2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('FTG2F');
    end;

    [Test]
    procedure A_Fail_FailsOnPurpose()
    begin
        Cell.Open('FTG2F', 'a');
        Cell.InsertRow();
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_Draw()
    begin
        Cell.Open('FTG2F', 'b');
        Commit();
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FTG2F', 'c');
    end;

    [Test]
    procedure D_ReadAndNext()
    begin
        Cell.ReadThenNext('FTG2F', 'd');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: no number drawn yet; b: Next gives S+0, Current is S+0; c: Current is S+0, Next gives S+1; d: Current is S+1, Next
    //   gives S+2; z: Current is S+2; rows a=1 b=0 c=0 d=0 z=0.
    begin
        Cell.VerifyCell('FTG2F', 'a:nostart; | b:next=S+0;cur=S+0; | c:cur=S+0;next=S+1; | d:cur=S+1;next=S+2; | z:cur=S+2; # a=1 b=0 c=0 d=0 z=0');
    end;
}

// H1 C: A: Range(3). B: fails and never touches the sequence.
codeunit 56355 "LT SQFT H1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('FTH1C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('FTH1C', 'a');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Fail_FailsOnPurpose()
    begin
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('FTH1C', 'c');
    end;

    [Test]
    procedure D_ReadAndNext()
    begin
        Cell.ReadThenNext('FTH1C', 'd');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads a: Range(3) starts at S+0, Current is S+2; c: Current is S+2, Next gives S+3; d: Current is S+3, Next gives S+4; z:
    //   Current is S+4; rows a=0 c=0 d=0 z=0.
    begin
        Cell.VerifyCell('FTH1C', 'a:range(3)=S+0;cur=S+2; | c:cur=S+2;next=S+3; | d:cur=S+3;next=S+4; | z:cur=S+4; # a=0 c=0 d=0 z=0');
    end;
}
