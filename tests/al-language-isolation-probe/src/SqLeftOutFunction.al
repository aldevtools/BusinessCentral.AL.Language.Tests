namespace ALLanguage.IsolationProbe;

// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/numbersequence/numbersequence-data-type
// Scope: what the later tests of a codeunit read from a number sequence that was there before the tests, when the run leaves out a test of the
//   codeunit: its line of the test suite has Run = false, as in the AL Test Tool. Under a test runner codeunit with TestIsolation = Function
//   ("Isol Probe Runner Function", 61300) and under Microsoft's "Test Runner - Isol. Codeunit" (130450).
// Fixtures used: "LT SQPR Cell" of SqCodeunitRunFunction.al and "LT SQTE Errors" of SqTrappedErrorFunction.al. No helper of its own.
// Probe (AL Runner issue 9473). It runs by the job "BC WebService" of ci.yml, in a web-service session without a client. The web service
//   (tests/al-language-webservice-runner) leaves out every test whose name ends in _LeftOut, and raises an error when one of them has a result
//   after the run (RunTests of WsTestRunner.al). That check covers every cell. A left-out test after test A would also show in the cell's log: it
//   would take Range(100) and write a line "x:". One that is the first test of its codeunit (L2, L7, L8) would not, because the next test clears the log.
// Each cell runs three times: under 61300 before the other cells of the app, under 130450, and under 61300 again after them.
// The last letter: C = company-specific, the overloads without CompanySpecific; F = CompanySpecific = false.
//   L1 C: A: Range(3). B is left out. C reads and takes a Next.
//   L2 F: the first test is left out. A: Range(3). B reads and takes a Next.
//   L3 F: A: Range(3). B and C are left out. D reads and takes a Next.
//   L4 C: A: Range(3). B is left out. C reads and takes a Next. D is left out. E reads and takes a Next.
//   L5 F: A: a Next, Commit(), a Next. B is left out. C reads and takes a Next.
//   L6 C: A: Range(3), then fails. B is left out. C reads and takes a Next.
//   L7 F: the first test is left out. A: Range(3), then fails. B reads and takes a Next.
//   L8 C: the first test is left out. A only reads. B: Range(3). C is left out. D reads and takes a Next.
//   L9 F: the control, no test is left out. A: Range(3). B: Range(100). C reads and takes a Next.
// Values: S = the first number drawn in this run of the cell; every later number is relative to it. nostart = no number is drawn yet.
// Measured by the job "BC WebService" on BC 27.5, 28.5 and 29.0, the same in all three passes: a test that is left out changes nothing, and the
//   numbers the tests before it drew stay drawn.
// Not in this file: a left-out test around a Restart, a Delete, a Codeunit.Run, a trapped error or a report; IsolatedStorage.
// Object ids: codeunits 59830-59838, the cells in the order above.
// BC versions: 27.5, 28.5 and 29.0 by CI

// L1 C: A: Range(3). B is left out. C reads and takes a Next.
codeunit 59830 "LT SQLO L1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('LO1C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('LO1C', 'a');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Draw_LeftOut()
    begin
        Cell.Open('LO1C', 'x');
        Cell.TakeRange(100);
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.OpenAndRead('LO1C', 'c');
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of L1 C holds no line of a left-out test, and every later test reads on from the last number drawn: a:range(3)=S+0;cur=S+2; | c:cur=S+2;next=S+3;cur=S+3; | z:cur=S+3;
    begin
        Cell.VerifyCell('LO1C', 'a:range(3)=S+0;cur=S+2; | c:cur=S+2;next=S+3;cur=S+3; | z:cur=S+3; # a=0 c=0 z=0');
    end;
}

// L2 F: the first test is left out. A: Range(3). B reads and takes a Next.
codeunit 59831 "LT SQLO L2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('LO2F');
    end;

    [Test]
    procedure First_Draw_LeftOut()
    begin
        Cell.Open('LO2F', 'x');
        Cell.TakeRange(100);
        Cell.CloseDraw();
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('LO2F', 'a');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.OpenAndRead('LO2F', 'b');
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of L2 F holds no line of a left-out test, and every later test reads on from the last number drawn: a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3;cur=S+3; | z:cur=S+3;
    begin
        Cell.VerifyCell('LO2F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3;cur=S+3; | z:cur=S+3; # a=0 b=0 z=0');
    end;
}

// L3 F: A: Range(3). B and C are left out. D reads and takes a Next.
codeunit 59832 "LT SQLO L3 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('LO3F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('LO3F', 'a');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Draw_LeftOut()
    begin
        Cell.Open('LO3F', 'x');
        Cell.TakeRange(100);
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_Draw_LeftOut()
    begin
        Cell.Open('LO3F', 'x');
        Cell.TakeRange(100);
        Cell.CloseDraw();
    end;

    [Test]
    procedure D_ReadAndNext()
    begin
        Cell.OpenAndRead('LO3F', 'd');
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of L3 F holds no line of a left-out test, and every later test reads on from the last number drawn: a:range(3)=S+0;cur=S+2; | d:cur=S+2;next=S+3;cur=S+3; | z:cur=S+3;
    begin
        Cell.VerifyCell('LO3F', 'a:range(3)=S+0;cur=S+2; | d:cur=S+2;next=S+3;cur=S+3; | z:cur=S+3; # a=0 d=0 z=0');
    end;
}

// L4 C: A: Range(3). B is left out. C reads and takes a Next. D is left out. E reads and takes a Next.
codeunit 59833 "LT SQLO L4 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('LO4C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('LO4C', 'a');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Draw_LeftOut()
    begin
        Cell.Open('LO4C', 'x');
        Cell.TakeRange(100);
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.OpenAndRead('LO4C', 'c');
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure D_Draw_LeftOut()
    begin
        Cell.Open('LO4C', 'x');
        Cell.TakeRange(100);
        Cell.CloseDraw();
    end;

    [Test]
    procedure E_ReadAndNext()
    begin
        Cell.OpenAndRead('LO4C', 'e');
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of L4 C holds no line of a left-out test, and every later test reads on from the last number drawn: a:range(3)=S+0;cur=S+2; | c:cur=S+2;next=S+3;cur=S+3; | e:cur=S+3;next=S+4;cur=S+4; | z:cur=S+4;
    begin
        Cell.VerifyCell('LO4C', 'a:range(3)=S+0;cur=S+2; | c:cur=S+2;next=S+3;cur=S+3; | e:cur=S+3;next=S+4;cur=S+4; | z:cur=S+4; # a=0 c=0 e=0 z=0');
    end;
}

// L5 F: A: a Next, Commit(), a Next. B is left out. C reads and takes a Next.
codeunit 59834 "LT SQLO L5 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('LO5F');
    end;

    [Test]
    procedure A_DrawAroundCommit()
    begin
        Cell.Open('LO5F', 'a');
        Cell.TakeNext();
        Commit();
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Draw_LeftOut()
    begin
        Cell.Open('LO5F', 'x');
        Cell.TakeRange(100);
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.OpenAndRead('LO5F', 'c');
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of L5 F holds no line of a left-out test, and every later test reads on from the last number drawn: a:next=S+0;next=S+1;cur=S+1; | c:cur=S+1;next=S+2;cur=S+2; | z:cur=S+2;
    begin
        Cell.VerifyCell('LO5F', 'a:next=S+0;next=S+1;cur=S+1; | c:cur=S+1;next=S+2;cur=S+2; | z:cur=S+2; # a=0 c=0 z=0');
    end;
}

// L6 C: A: Range(3), then fails. B is left out. C reads and takes a Next.
codeunit 59835 "LT SQLO L6 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('LO6C');
    end;

    [Test]
    procedure A_DrawThenFail_FailsOnPurpose()
    begin
        Cell.Open('LO6C', 'a');
        Cell.TakeRange(3);
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_Draw_LeftOut()
    begin
        Cell.Open('LO6C', 'x');
        Cell.TakeRange(100);
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.OpenAndRead('LO6C', 'c');
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of L6 C holds no line of a left-out test, and every later test reads on from the last number drawn: a:range(3)=S+0;cur=S+2; | c:cur=S+2;next=S+3;cur=S+3; | z:cur=S+3;
    begin
        Cell.VerifyCell('LO6C', 'a:range(3)=S+0;cur=S+2; | c:cur=S+2;next=S+3;cur=S+3; | z:cur=S+3; # a=0 c=0 z=0');
    end;
}

// L7 F: the first test is left out. A: Range(3), then fails. B reads and takes a Next.
codeunit 59836 "LT SQLO L7 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('LO7F');
    end;

    [Test]
    procedure First_Draw_LeftOut()
    begin
        Cell.Open('LO7F', 'x');
        Cell.TakeRange(100);
        Cell.CloseDraw();
    end;

    [Test]
    procedure A_DrawThenFail_FailsOnPurpose()
    begin
        Cell.Open('LO7F', 'a');
        Cell.TakeRange(3);
        Cell.CloseDraw();
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.OpenAndRead('LO7F', 'b');
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of L7 F holds no line of a left-out test, and every later test reads on from the last number drawn: a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3;cur=S+3; | z:cur=S+3;
    begin
        Cell.VerifyCell('LO7F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;next=S+3;cur=S+3; | z:cur=S+3; # a=0 b=0 z=0');
    end;
}

// L8 C: the first test is left out. A only reads. B: Range(3). C is left out. D reads and takes a Next.
codeunit 59837 "LT SQLO L8 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('LO8C');
    end;

    [Test]
    procedure First_Draw_LeftOut()
    begin
        Cell.Open('LO8C', 'x');
        Cell.TakeRange(100);
        Cell.CloseDraw();
    end;

    [Test]
    procedure A_Read()
    begin
        Cell.ReadOnly('LO8C', 'a');
    end;

    [Test]
    procedure B_Draw()
    begin
        Cell.OpenAndRead('LO8C', 'b');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure D_Draw_LeftOut()
    begin
        Cell.Open('LO8C', 'x');
        Cell.TakeRange(100);
        Cell.CloseDraw();
    end;

    [Test]
    procedure D_ReadAndNext()
    begin
        Cell.OpenAndRead('LO8C', 'd');
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of L8 C holds no line of a left-out test, and every later test reads on from the last number drawn: a:nostart; | b:nostart;range(3)=S+0;cur=S+2; | d:cur=S+2;next=S+3;cur=S+3; | z:cur=S+3;
    begin
        Cell.VerifyCell('LO8C', 'a:nostart; | b:nostart;range(3)=S+0;cur=S+2; | d:cur=S+2;next=S+3;cur=S+3; | z:cur=S+3; # a=0 b=0 d=0 z=0');
    end;
}

// L9 F: the control, no test is left out. A: Range(3). B: Range(100). C reads and takes a Next.
codeunit 59838 "LT SQLO L9 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('LO9F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('LO9F', 'a');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Draw()
    begin
        Cell.OpenAndRead('LO9F', 'b');
        Cell.TakeRange(100);
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.OpenAndRead('LO9F', 'c');
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of L9 F holds no line of a left-out test, and every later test reads on from the last number drawn: a:range(3)=S+0;cur=S+2; | b:cur=S+2;range(100)=S+3;cur=S+102; | c:cur=S+102;next=S+103;cur=S+103; | z:cur=S+103;
    begin
        Cell.VerifyCell('LO9F', 'a:range(3)=S+0;cur=S+2; | b:cur=S+2;range(100)=S+3;cur=S+102; | c:cur=S+102;next=S+103;cur=S+103; | z:cur=S+103; # a=0 b=0 c=0 z=0');
    end;
}
