// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-asserterror
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: what the later tests of a test codeunit read from a number sequence when a test trapped an error: before, after, between or around its draws, or
//   in a test before the one that draws, under a test runner codeunit with TestIsolation = Function ("Isol Probe Runner Function", 61300).
// Fixtures used: the helpers "LT SQPR ..." of SqCodeunitRunFunction.al
// Probe (AL Runner issue 10628, follow-up of AL Runner pull request 10827). The route, the form of a cell and the names of the values are those of
//   SqCodeunitRunFunction.al. A trapped Error is an asserterror around a literal Error, where the cell says nothing else.
// The last letter: C = company-specific, the overloads without CompanySpecific; F = CompanySpecific = false. K = with a Commit().
// In the cells A, B5 to B7 and D test A does the steps, test B reads and takes a Next, and test C only reads. In C8 tests C and D are the two later tests; in C9
//   test D only reads.
//   A1 C: A: a row, a trapped Error, Range(3), Next.
//   A1K F: A: a row, Commit(), a trapped Error, Range(3), Next.
//   A2 C: A: Range(3), Next, a row, a trapped Error.
//   A2K F: A: Range(3), Next, a row, Commit(), a trapped Error.
//   A3 F: A: Range(3), a row, a trapped Error, Next.
//   A3K C: A: Range(3), a row, Commit(), a trapped Error, Next.
//   B6 C: A: a row, a trapped run that inserts a row and fails before it draws, then the drawing run, guarded.
//   C8 C: A: a row, a trapped Error, no draw. B: Range(3), Next.
//   C8K F: A: a row, Commit(), a trapped Error, no draw. B: Range(3), Next.
//   C9 C: A, B and C each: the drawing run, guarded, a row, a trapped Error.
//   C9 F: A, B and C each: the drawing run, unguarded, a row, a trapped Error.
//   D1 C: A: Range(3), Next, a row, a trapped TestField on an empty field.
//   D2 F: A: Range(3), Next, a row, a trapped Get without a row.
// In these the error ends the code that drew. Each has a RunTests call of its own, because a codeunit may give no result there (each gave one):
//   A4 C: A: a row, then a trapped procedure: Range(3), Next, Error.
//   A4K F: A: a row, then a trapped procedure: Range(3), Next, Commit(), Error.
//   B5 F: A: a row, then a trapped run, unguarded: Range(3), Next, a row, Error.
//   B5K C: A: a row, then a trapped run, unguarded: Range(3), Next, a row, Commit(), Error.
//   B7 C: A: a row, Commit(), then a guarded run that fails: Range(3), Next, a row, Error.
//   B7K F: A: a row, Commit(), then a guarded run that fails: Range(3), Next, a row, Commit(), Error.
//   A4K C: A: as A4K F.
//   A4 F: A: as A4 C.
//   B5K F: A: as B5K C.
//   B5 C: A: as B5 F.
// The drawing run is "LT SQPR Number Taker": Range(3), Commit(), Next, two rows, Commit().
// MEASURED in run 49961772401 (head 93958c75), the same on 27.5, 28.5 and 29.0, every cell as predicted: no trapped error undoes a draw.
//   A trapped error undoes the rows since the last Commit(), and the end of a test all rows.
// Not measured: a failed draw; a trapped error in a TestPage, a report or an XMLport; a nested asserterror; another isolation than Function.
// Object ids 55750-55774: the helpers first, then the cells in the order above.
// The names A_Draw, B_ReadAndNext, C_OnlyReads, Z_Report and the like follow the isolation-probe app, as in SqRangeCommitFunction.al: the tests carry the
//   cell's state in this order. Each Z_Report has a CLAIM line that reads its log in words.
// BC versions: 27.5, 28.5 and 29.0 by CI

// The error of the cells, and the check that it is the error that was trapped.
codeunit 55750 "LT SQTE Errors"
{
    var
        OnPurposeLbl: Label 'LT SQTE the error is on purpose', Locked = true;

    procedure OnPurpose(): Text
    begin
        exit(OnPurposeLbl);
    end;

    procedure CheckTrapped(CellName: Text)
    begin
        if GetLastErrorText() <> OnPurposeLbl then
            Error('%1: another error: %2', CellName, GetLastErrorText());
    end;

    procedure CheckTrappedCode(CellName: Text; Expected: Text)
    begin
        if GetLastErrorCode() <> Expected then
            Error('%1: another error: %2: %3', CellName, GetLastErrorCode(), GetLastErrorText());
    end;
}

// The run that fails. It notes its draws in an instance of its own, and the test adds them to its line.
codeunit 55751 "LT SQTE Failing Run"
{
    var
        Draws: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";
        CommitsFirst: Boolean;
        TakesNumbers: Boolean;

    trigger OnRun()
    begin
        if TakesNumbers then begin
            Draws.TakeRange(3);
            Draws.TakeNext();
        end;
        Draws.InsertRow();
        if CommitsFirst then
            Commit();
        Error(Errors.OnPurpose());
    end;

    procedure Prepare(CellName: Text; NewTakesNumbers: Boolean; NewCommitsFirst: Boolean)
    begin
        Draws.Attach(CellName);
        TakesNumbers := NewTakesNumbers;
        CommitsFirst := NewCommitsFirst;
    end;

    procedure Steps(): Text
    begin
        exit(Draws.Steps());
    end;
}

// A: a row, a trapped Error, Range(3), Next.
codeunit 55752 "LT SQTE A1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('TA1C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('TA1C', 'a');
        Cell.InsertRow();
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('TA1C');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('TA1C', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('TA1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4; Z:
    //   Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TA1C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: a row, Commit(), a trapped Error, Range(3), Next.
codeunit 55753 "LT SQTE A1K F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('TA1KF');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('TA1KF', 'a');
        Cell.InsertRow();
        Commit();
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('TA1KF');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('TA1KF', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('TA1KF', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4; Z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TA1KF', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

// A: Range(3), Next, a row, a trapped Error.
codeunit 55754 "LT SQTE A2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('TA2C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('TA2C', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.InsertRow();
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('TA2C');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('TA2C', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('TA2C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4; Z:
    //   Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TA2C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: Range(3), Next, a row, Commit(), a trapped Error.
codeunit 55755 "LT SQTE A2K F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('TA2KF');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('TA2KF', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.InsertRow();
        Commit();
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('TA2KF');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('TA2KF', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('TA2KF', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4; Z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TA2KF', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

// A: Range(3), a row, a trapped Error, Next.
codeunit 55756 "LT SQTE A3 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('TA3F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('TA3F', 'a');
        Cell.TakeRange(3);
        Cell.InsertRow();
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('TA3F');
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('TA3F', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('TA3F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4; Z:
    //   Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TA3F', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: Range(3), a row, Commit(), a trapped Error, Next.
codeunit 55757 "LT SQTE A3K C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('TA3KC');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('TA3KC', 'a');
        Cell.TakeRange(3);
        Cell.InsertRow();
        Commit();
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('TA3KC');
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('TA3KC', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('TA3KC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4; Z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TA3KC', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

// A: a row, a trapped run that inserts a row and fails before it draws, then the drawing run, guarded.
codeunit 55758 "LT SQTE B6 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Runs: Codeunit "LT SQPR Runs";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('TB6C');
    end;

    [Test]
    procedure A_Draw()
    var
        FailingRun: Codeunit "LT SQTE Failing Run";
    begin
        Cell.Open('TB6C', 'a');
        Cell.InsertRow();
        FailingRun.Prepare('TB6C', false, false);
        asserterror FailingRun.Run();
        Errors.CheckTrapped('TB6C');
        Runs.TakeGuarded('TB6C', Cell, false);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('TB6C', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('TB6C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4; Z:
    //   Current is S+4; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TB6C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

// A: a row, a trapped Error, no draw. B: Range(3), Next.
codeunit 55759 "LT SQTE C8 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('TC8C');
    end;

    [Test]
    procedure A_TrapsError()
    begin
        Cell.Open('TC8C', 'a');
        Cell.InsertRow();
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('TC8C');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Draw()
    begin
        Cell.OpenAndRead('TC8C', 'b');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('TC8C', 'c');
    end;

    [Test]
    procedure D_OnlyReads()
    begin
        Cell.ReadOnly('TC8C', 'd');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: no number drawn yet, so Current is not read; B: no number drawn yet at the start of the test, then Range(3) starts
    //   at S+0, Next gives S+3, Current is S+3; C: Current is S+3, Next gives S+4; D: Current is S+4; Z: Current is S+4; rows a=0 b=0 c=0 d=0 z=0.
    begin
        Cell.VerifyCell('TC8C', 'a:nostart; | b:nostart;range(3)=S+0;next=S+3;cur=S+3; | c:cur=S+3;next=S+4; | d:cur=S+4; | z:cur=S+4; # a=0 b=0 c=0 d=0 z=0');
    end;
}

// A: a row, Commit(), a trapped Error, no draw. B: Range(3), Next.
codeunit 55760 "LT SQTE C8K F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('TC8KF');
    end;

    [Test]
    procedure A_TrapsError()
    begin
        Cell.Open('TC8KF', 'a');
        Cell.InsertRow();
        Commit();
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('TC8KF');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Draw()
    begin
        Cell.OpenAndRead('TC8KF', 'b');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('TC8KF', 'c');
    end;

    [Test]
    procedure D_OnlyReads()
    begin
        Cell.ReadOnly('TC8KF', 'd');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: no number drawn yet, so Current is not read; B: no number drawn yet at the start of the test, then Range(3) starts
    //   at S+0, Next gives S+3, Current is S+3; C: Current is S+3, Next gives S+4; D: Current is S+4; Z: Current is S+4; rows a=1 b=0 c=0 d=0 z=0.
    begin
        Cell.VerifyCell('TC8KF', 'a:nostart; | b:nostart;range(3)=S+0;next=S+3;cur=S+3; | c:cur=S+3;next=S+4; | d:cur=S+4; | z:cur=S+4; # a=1 b=0 c=0 d=0 z=0');
    end;
}

// A, B and C each: the drawing run, guarded, a row, a trapped Error.
codeunit 55761 "LT SQTE C9 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Runs: Codeunit "LT SQPR Runs";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('TC9C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('TC9C', 'a');
        Runs.TakeGuarded('TC9C', Cell, false);
        Cell.InsertRow();
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('TC9C');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Draw()
    begin
        Cell.OpenAndRead('TC9C', 'b');
        Runs.TakeGuarded('TC9C', Cell, false);
        Cell.InsertRow();
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('TC9C');
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_Draw()
    begin
        Cell.OpenAndRead('TC9C', 'c');
        Runs.TakeGuarded('TC9C', Cell, false);
        Cell.InsertRow();
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('TC9C');
        Cell.CloseDraw();
    end;

    [Test]
    procedure D_OnlyReads()
    begin
        Cell.ReadOnly('TC9C', 'd');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Range(3) starts at S+4, Next gives S+7,
    //   Current is S+7; C: Current is S+7, Range(3) starts at S+8, Next gives S+11, Current is S+11; D: Current is S+11; Z: Current is S+11; rows
    //   a=2 b=2 c=2 d=0 z=0.
    begin
        Cell.VerifyCell('TC9C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;range(3)=S+4;next=S+7;cur=S+7; | c:cur=S+7;range(3)=S+8;next=S+11;cur=S+11; | d:cur=S+11; | z:cur=S+11; # a=2 b=2 c=2 d=0 z=0');
    end;
}

// A, B and C each: the drawing run, unguarded, a row, a trapped Error.
codeunit 55762 "LT SQTE C9 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Runs: Codeunit "LT SQPR Runs";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('TC9F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('TC9F', 'a');
        Runs.TakeUnguarded('TC9F', Cell, false);
        Cell.InsertRow();
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('TC9F');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Draw()
    begin
        Cell.OpenAndRead('TC9F', 'b');
        Runs.TakeUnguarded('TC9F', Cell, false);
        Cell.InsertRow();
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('TC9F');
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_Draw()
    begin
        Cell.OpenAndRead('TC9F', 'c');
        Runs.TakeUnguarded('TC9F', Cell, false);
        Cell.InsertRow();
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('TC9F');
        Cell.CloseDraw();
    end;

    [Test]
    procedure D_OnlyReads()
    begin
        Cell.ReadOnly('TC9F', 'd');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Range(3) starts at S+4, Next gives S+7,
    //   Current is S+7; C: Current is S+7, Range(3) starts at S+8, Next gives S+11, Current is S+11; D: Current is S+11; Z: Current is S+11; rows
    //   a=2 b=2 c=2 d=0 z=0.
    begin
        Cell.VerifyCell('TC9F', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;range(3)=S+4;next=S+7;cur=S+7; | c:cur=S+7;range(3)=S+8;next=S+11;cur=S+11; | d:cur=S+11; | z:cur=S+11; # a=2 b=2 c=2 d=0 z=0');
    end;
}

// A: Range(3), Next, a row, a trapped TestField on an empty field.
codeunit 55763 "LT SQTE D1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('TD1C');
    end;

    [Test]
    procedure A_Draw()
    var
        Row: Record "LT SQPR Row";
    begin
        Cell.Open('TD1C', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.InsertRow();
        asserterror Row.TestField(Id);
        Errors.CheckTrappedCode('TD1C', 'TestField');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('TD1C', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('TD1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4; Z:
    //   Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TD1C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: Range(3), Next, a row, a trapped Get without a row.
codeunit 55764 "LT SQTE D2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('TD2F');
    end;

    [Test]
    procedure A_Draw()
    var
        Row: Record "LT SQPR Row";
    begin
        Cell.Open('TD2F', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.InsertRow();
        asserterror Row.Get('NO ROW', 1);
        Errors.CheckTrappedCode('TD2F', 'DB:RecordNotFound');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('TD2F', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('TD2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4; Z:
    //   Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TD2F', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: a row, then a trapped procedure: Range(3), Next, Error.
codeunit 55765 "LT SQTE A4 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('TA4C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('TA4C', 'a');
        Cell.InsertRow();
        asserterror DrawAndFail();
        Errors.CheckTrapped('TA4C');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('TA4C', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('TA4C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4; Z:
    //   Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TA4C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;

    local procedure DrawAndFail()
    begin
        Cell.TakeRange(3);
        Cell.TakeNext();
        Error(Errors.OnPurpose());
    end;
}

// A: a row, then a trapped procedure: Range(3), Next, Commit(), Error.
codeunit 55766 "LT SQTE A4K F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('TA4KF');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('TA4KF', 'a');
        Cell.InsertRow();
        asserterror DrawAndFail();
        Errors.CheckTrapped('TA4KF');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('TA4KF', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('TA4KF', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4; Z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TA4KF', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;

    local procedure DrawAndFail()
    begin
        Cell.TakeRange(3);
        Cell.TakeNext();
        Commit();
        Error(Errors.OnPurpose());
    end;
}

// A: a row, then a trapped run, unguarded: Range(3), Next, a row, Error.
codeunit 55767 "LT SQTE B5 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('TB5F');
    end;

    [Test]
    procedure A_Draw()
    var
        FailingRun: Codeunit "LT SQTE Failing Run";
    begin
        Cell.Open('TB5F', 'a');
        Cell.InsertRow();
        FailingRun.Prepare('TB5F', true, false);
        asserterror FailingRun.Run();
        Errors.CheckTrapped('TB5F');
        Cell.AddSteps(FailingRun.Steps());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('TB5F', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('TB5F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4; Z:
    //   Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TB5F', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: a row, then a trapped run, unguarded: Range(3), Next, a row, Commit(), Error.
codeunit 55768 "LT SQTE B5K C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('TB5KC');
    end;

    [Test]
    procedure A_Draw()
    var
        FailingRun: Codeunit "LT SQTE Failing Run";
    begin
        Cell.Open('TB5KC', 'a');
        Cell.InsertRow();
        FailingRun.Prepare('TB5KC', true, true);
        asserterror FailingRun.Run();
        Errors.CheckTrapped('TB5KC');
        Cell.AddSteps(FailingRun.Steps());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('TB5KC', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('TB5KC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4; Z:
    //   Current is S+4; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TB5KC', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

// A: a row, Commit(), then a guarded run that fails: Range(3), Next, a row, Error.
codeunit 55769 "LT SQTE B7 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('TB7C');
    end;

    [Test]
    procedure A_Draw()
    var
        FailingRun: Codeunit "LT SQTE Failing Run";
    begin
        Cell.Open('TB7C', 'a');
        Cell.InsertRow();
        Commit();
        FailingRun.Prepare('TB7C', true, false);
        if FailingRun.Run() then
            Error('%1: the run did not fail', 'TB7C');
        Errors.CheckTrapped('TB7C');
        Cell.AddSteps(FailingRun.Steps());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('TB7C', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('TB7C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4; Z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TB7C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

// A: a row, Commit(), then a guarded run that fails: Range(3), Next, a row, Commit(), Error.
codeunit 55770 "LT SQTE B7K F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('TB7KF');
    end;

    [Test]
    procedure A_Draw()
    var
        FailingRun: Codeunit "LT SQTE Failing Run";
    begin
        Cell.Open('TB7KF', 'a');
        Cell.InsertRow();
        Commit();
        FailingRun.Prepare('TB7KF', true, true);
        if FailingRun.Run() then
            Error('%1: the run did not fail', 'TB7KF');
        Errors.CheckTrapped('TB7KF');
        Cell.AddSteps(FailingRun.Steps());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('TB7KF', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('TB7KF', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4; Z:
    //   Current is S+4; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TB7KF', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

// A: as A4K F.
codeunit 55771 "LT SQTE A4K C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('TA4KC');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('TA4KC', 'a');
        Cell.InsertRow();
        asserterror DrawAndFail();
        Errors.CheckTrapped('TA4KC');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('TA4KC', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('TA4KC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4; Z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TA4KC', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;

    local procedure DrawAndFail()
    begin
        Cell.TakeRange(3);
        Cell.TakeNext();
        Commit();
        Error(Errors.OnPurpose());
    end;
}

// A: as A4 C.
codeunit 55772 "LT SQTE A4 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('TA4F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('TA4F', 'a');
        Cell.InsertRow();
        asserterror DrawAndFail();
        Errors.CheckTrapped('TA4F');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('TA4F', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('TA4F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4; Z:
    //   Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TA4F', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;

    local procedure DrawAndFail()
    begin
        Cell.TakeRange(3);
        Cell.TakeNext();
        Error(Errors.OnPurpose());
    end;
}

// A: as B5K C.
codeunit 55773 "LT SQTE B5K F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('TB5KF');
    end;

    [Test]
    procedure A_Draw()
    var
        FailingRun: Codeunit "LT SQTE Failing Run";
    begin
        Cell.Open('TB5KF', 'a');
        Cell.InsertRow();
        FailingRun.Prepare('TB5KF', true, true);
        asserterror FailingRun.Run();
        Errors.CheckTrapped('TB5KF');
        Cell.AddSteps(FailingRun.Steps());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('TB5KF', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('TB5KF', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4; Z:
    //   Current is S+4; rows a=2 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TB5KF', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=2 b=0 c=0 z=0');
    end;
}

// A: as B5 F.
codeunit 55774 "LT SQTE B5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('TB5C');
    end;

    [Test]
    procedure A_Draw()
    var
        FailingRun: Codeunit "LT SQTE Failing Run";
    begin
        Cell.Open('TB5C', 'a');
        Cell.InsertRow();
        FailingRun.Prepare('TB5C', true, false);
        asserterror FailingRun.Run();
        Errors.CheckTrapped('TB5C');
        Cell.AddSteps(FailingRun.Steps());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('TB5C', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('TB5C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4; Z:
    //   Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TB5C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}
