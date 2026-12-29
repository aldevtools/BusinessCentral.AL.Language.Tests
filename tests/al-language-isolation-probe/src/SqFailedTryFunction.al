// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-handling-errors-using-try-methods
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: what the later tests of a test codeunit read from a number sequence after a test drew from it and a TryFunction of that test, or of the test
//   before it, failed with an error that is no failed draw, under a test runner codeunit with TestIsolation = Function ("Isol Probe Runner Function", 61300).
// Fixtures used: table "LT SQRS Row" and codeunit "LT SQRS Cell" of SqRangeSpreadFunction.al
// Probe (AL Runner issue 10628, the third review of AL Runner pull request 10827). In SqRangeCommitFunction.al every TryFunction succeeds. The route, the
//   form of a cell, the names of the values and the meaning of S are those of SqRangeSpreadFunction.al.
// Cells, test A. C = company-specific, the overloads without CompanySpecific; F = CompanySpecific = false. The test goes on after every failed TryFunction.
//   TE1 C: Next, a TryFunction that fails with a literal Error, Range(3).
//   TE1 F: Next, a TryFunction that fails with a literal Error, Range(3).
//   TE2 C: Next, Commit(), a TryFunction that fails with a literal Error, Commit(), Range(3).
//   TE2 F: Next, Commit(), a TryFunction that fails with a literal Error, Commit(), Range(3).
//   TG1 C: Next, a TryFunction that fails with a Get without a row, Range(3).
//   TG1 F: Next, a TryFunction that fails with a Get without a row, Range(3).
//   TG2 C: Next, Commit(), a TryFunction that fails with a Get without a row, Commit(), Range(3).
//   TG2 F: Next, Commit(), a TryFunction that fails with a Get without a row, Commit(), Range(3).
//   TW C: Next, a row, a TryFunction that fails with a literal Error, Range(3).
//   TW F: Next, a row, a TryFunction that fails with a literal Error, Range(3).
//   TI1 C: Next, a TryFunction that fails with an Insert into a temporary record and then an Error, Range(3).
//   TI1 F: Next, a TryFunction that fails with an Insert into a temporary record and then an Error, Range(3).
//   TI2 C: Next, Commit(), a TryFunction that fails with an Insert into a temporary record and then an Error, Commit(), Range(3).
//   TI2 F: Next, Commit(), a TryFunction that fails with an Insert into a temporary record and then an Error, Commit(), Range(3).
//   TM C: All three failed TryFunctions before the first draw and after the last one: Next, Range(3) between them.
//   TP C: Commit(), Next, Range(3), after a test that inserts a row and has all three failed TryFunctions.
//   TD1 C: Next, a TryFunction that takes a Next and then fails with a literal Error, Range(3).
//   TD2 F: Next, Commit(), a TryFunction that takes a Range(3) and then fails with a literal Error, Commit(), Next.
//   TB1 C: Next, an asserterror around a TryFunction with an Insert into the table, Range(3).
//   TB2 F: Next, Commit(), an asserterror around a TryFunction with an Insert into the table, Commit(), Range(3).
// An Insert into a table of the database: with the service tier's default, DisableWriteInsideTryFunctions = true, the Insert raises TryFunctionWrite and the
//   TryFunction does not trap it (CuTryTests.al, LTR7143Writer.Codeunit.al). So a test that goes on after it has an asserterror around it (TB1, TB2), and a
//   TryFunction that inserts, raises and returns false has a temporary record (TI1, TI2).
// No Initialize() and no DeleteAll(), on purpose: tests A, B, C and Z carry the cell's state in this order, and the witness rows show what
//   each test end rolls back; a cleanup at the start of a test would hide a row that leaked. Each Z_Report has a CLAIM line that reads its log.
// MEASURED in run 50656859771 (head be4c1dd1a; only comments changed since), job "BC WebService", the same on 27.5, 28.5 and 29.0, every cell as predicted: no draw is undone, in the
//   failed TryFunction or before it, and also not by the rollback of the asserterror. A row written before a failed TryFunction stays in test A and is
//   rolled back at the end of the test, as in the two other files.
// Not measured: a failed draw in a TryFunction (a Range(0) gives no result in this session, SqRangeSpreadFunction.al); a write that the service tier
//   allows in a TryFunction; a run in a failed TryFunction; a nested TryFunction.
// Object ids 65563-65583: the helper, then the cells in the order above.
// BC versions: 27.5, 28.5 and 29.0 by CI

// The failed TryFunctions of the cells. One that ends in another way than its cell says fails the test.
codeunit 65563 "LT SQRS Failed Try"
{
    var
        OnPurposeLbl: Label 'LT SQRS the TryFunction fails on purpose', Locked = true;

    procedure LiteralError(CellName: Text)
    begin
        if TryLiteralError() then
            Error('%1: the TryFunction did not fail', CellName);
        CheckText(CellName, OnPurposeLbl);
    end;

    procedure MissingRow(CellName: Text)
    begin
        if TryMissingRow() then
            Error('%1: the TryFunction did not fail', CellName);
        if GetLastErrorCode() <> 'DB:RecordNotFound' then
            Error('%1: the TryFunction failed with %2: %3', CellName, GetLastErrorCode(), GetLastErrorText());
    end;

    procedure InsertThenError(CellName: Text)
    begin
        if TryInsertThenError() then
            Error('%1: the TryFunction did not fail', CellName);
        CheckText(CellName, OnPurposeLbl);
    end;

    procedure BlockedInsert(CellName: Text)
    var
        Ok: Boolean;
    begin
        asserterror Ok := TryInsertRow(CellName);
        if Ok or (GetLastErrorCode() <> 'TryFunctionWrite') then
            Error('%1: the Insert gave %2 and %3: %4', CellName, Ok, GetLastErrorCode(), GetLastErrorText());
    end;

    procedure NextThenError(var Cell: Codeunit "LT SQRS Cell"; CellName: Text)
    begin
        if TryNextThenError(Cell) then
            Error('%1: the TryFunction did not fail', CellName);
        CheckText(CellName, OnPurposeLbl);
    end;

    procedure RangeThenError(var Cell: Codeunit "LT SQRS Cell"; CellName: Text)
    begin
        if TryRangeThenError(Cell) then
            Error('%1: the TryFunction did not fail', CellName);
        CheckText(CellName, OnPurposeLbl);
    end;

    local procedure CheckText(CellName: Text; Expected: Text)
    begin
        if StrPos(GetLastErrorText(), Expected) <> 1 then
            Error('%1: the TryFunction failed with %2: %3', CellName, GetLastErrorCode(), GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryLiteralError()
    begin
        Error(OnPurposeLbl);
    end;

    [TryFunction]
    local procedure TryMissingRow()
    var
        Row: Record "LT SQRS Row";
    begin
        Row.Get('NOROW', 1);
    end;

    [TryFunction]
    local procedure TryInsertThenError()
    var
        TempRow: Record "LT SQRS Row" temporary;
    begin
        TempRow.Insert();
        Error(OnPurposeLbl);
    end;

    [TryFunction]
    local procedure TryInsertRow(CellName: Text)
    var
        Row: Record "LT SQRS Row";
    begin
        Row.Cell := CopyStr(CellName, 1, MaxStrLen(Row.Cell));
        Row.Id := 99;
        Row.Insert();
    end;

    [TryFunction]
    local procedure TryNextThenError(var Cell: Codeunit "LT SQRS Cell")
    begin
        Cell.TakeNext();
        Error(OnPurposeLbl);
    end;

    [TryFunction]
    local procedure TryRangeThenError(var Cell: Codeunit "LT SQRS Cell")
    begin
        Cell.TakeRange(3);
        Error(OnPurposeLbl);
    end;
}

// Next, a TryFunction that fails with a literal Error, Range(3).
codeunit 65564 "LT SQRS TE1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";
        Errors: Codeunit "LT SQRS Failed Try";

    trigger OnRun()
    begin
        Cell.Make('TE1C', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('TE1C', 'a');
        Cell.TakeNext();
        Errors.LiteralError('TE1C');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('TE1C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('TE1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Range(3) starts at S+1, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4, Next
    //   gives S+5; Z: Current is S+5; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TE1C', 'a:next=S+0;range(3)=S+1;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}

// Next, a TryFunction that fails with a literal Error, Range(3).
codeunit 65565 "LT SQRS TE1 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";
        Errors: Codeunit "LT SQRS Failed Try";

    trigger OnRun()
    begin
        Cell.Make('TE1F', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('TE1F', 'a');
        Cell.TakeNext();
        Errors.LiteralError('TE1F');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('TE1F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('TE1F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Range(3) starts at S+1, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4, Next
    //   gives S+5; Z: Current is S+5; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TE1F', 'a:next=S+0;range(3)=S+1;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}

// Next, Commit(), a TryFunction that fails with a literal Error, Commit(), Range(3).
codeunit 65566 "LT SQRS TE2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";
        Errors: Codeunit "LT SQRS Failed Try";

    trigger OnRun()
    begin
        Cell.Make('TE2C', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('TE2C', 'a');
        Cell.TakeNext();
        Commit();
        Errors.LiteralError('TE2C');
        Commit();
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('TE2C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('TE2C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Range(3) starts at S+1, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4, Next
    //   gives S+5; Z: Current is S+5; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TE2C', 'a:next=S+0;range(3)=S+1;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}

// Next, Commit(), a TryFunction that fails with a literal Error, Commit(), Range(3).
codeunit 65567 "LT SQRS TE2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";
        Errors: Codeunit "LT SQRS Failed Try";

    trigger OnRun()
    begin
        Cell.Make('TE2F', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('TE2F', 'a');
        Cell.TakeNext();
        Commit();
        Errors.LiteralError('TE2F');
        Commit();
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('TE2F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('TE2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Range(3) starts at S+1, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4, Next
    //   gives S+5; Z: Current is S+5; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TE2F', 'a:next=S+0;range(3)=S+1;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}

// Next, a TryFunction that fails with a Get without a row, Range(3).
codeunit 65568 "LT SQRS TG1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";
        Errors: Codeunit "LT SQRS Failed Try";

    trigger OnRun()
    begin
        Cell.Make('TG1C', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('TG1C', 'a');
        Cell.TakeNext();
        Errors.MissingRow('TG1C');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('TG1C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('TG1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Range(3) starts at S+1, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4, Next
    //   gives S+5; Z: Current is S+5; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TG1C', 'a:next=S+0;range(3)=S+1;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}

// Next, a TryFunction that fails with a Get without a row, Range(3).
codeunit 65569 "LT SQRS TG1 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";
        Errors: Codeunit "LT SQRS Failed Try";

    trigger OnRun()
    begin
        Cell.Make('TG1F', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('TG1F', 'a');
        Cell.TakeNext();
        Errors.MissingRow('TG1F');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('TG1F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('TG1F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Range(3) starts at S+1, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4, Next
    //   gives S+5; Z: Current is S+5; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TG1F', 'a:next=S+0;range(3)=S+1;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}

// Next, Commit(), a TryFunction that fails with a Get without a row, Commit(), Range(3).
codeunit 65570 "LT SQRS TG2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";
        Errors: Codeunit "LT SQRS Failed Try";

    trigger OnRun()
    begin
        Cell.Make('TG2C', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('TG2C', 'a');
        Cell.TakeNext();
        Commit();
        Errors.MissingRow('TG2C');
        Commit();
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('TG2C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('TG2C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Range(3) starts at S+1, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4, Next
    //   gives S+5; Z: Current is S+5; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TG2C', 'a:next=S+0;range(3)=S+1;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}

// Next, Commit(), a TryFunction that fails with a Get without a row, Commit(), Range(3).
codeunit 65571 "LT SQRS TG2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";
        Errors: Codeunit "LT SQRS Failed Try";

    trigger OnRun()
    begin
        Cell.Make('TG2F', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('TG2F', 'a');
        Cell.TakeNext();
        Commit();
        Errors.MissingRow('TG2F');
        Commit();
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('TG2F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('TG2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Range(3) starts at S+1, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4, Next
    //   gives S+5; Z: Current is S+5; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TG2F', 'a:next=S+0;range(3)=S+1;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}

// Next, a row, a TryFunction that fails with a literal Error, Range(3).
codeunit 65572 "LT SQRS TW C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";
        Errors: Codeunit "LT SQRS Failed Try";

    trigger OnRun()
    begin
        Cell.Make('TWC', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('TWC', 'a');
        Cell.TakeNext();
        Cell.InsertRow();
        Errors.LiteralError('TWC');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('TWC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('TWC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Range(3) starts at S+1, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4, Next
    //   gives S+5; Z: Current is S+5; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TWC', 'a:next=S+0;range(3)=S+1;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=1 b=0 c=0 z=0');
    end;
}

// Next, a row, a TryFunction that fails with a literal Error, Range(3).
codeunit 65573 "LT SQRS TW F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";
        Errors: Codeunit "LT SQRS Failed Try";

    trigger OnRun()
    begin
        Cell.Make('TWF', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('TWF', 'a');
        Cell.TakeNext();
        Cell.InsertRow();
        Errors.LiteralError('TWF');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('TWF', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('TWF', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Range(3) starts at S+1, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4, Next
    //   gives S+5; Z: Current is S+5; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TWF', 'a:next=S+0;range(3)=S+1;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=1 b=0 c=0 z=0');
    end;
}

// Next, a TryFunction that fails with an Insert into a temporary record and then an Error, Range(3).
codeunit 65574 "LT SQRS TI1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";
        Errors: Codeunit "LT SQRS Failed Try";

    trigger OnRun()
    begin
        Cell.Make('TI1C', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('TI1C', 'a');
        Cell.TakeNext();
        Errors.InsertThenError('TI1C');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('TI1C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('TI1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Range(3) starts at S+1, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4, Next
    //   gives S+5; Z: Current is S+5; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TI1C', 'a:next=S+0;range(3)=S+1;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}

// Next, a TryFunction that fails with an Insert into a temporary record and then an Error, Range(3).
codeunit 65575 "LT SQRS TI1 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";
        Errors: Codeunit "LT SQRS Failed Try";

    trigger OnRun()
    begin
        Cell.Make('TI1F', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('TI1F', 'a');
        Cell.TakeNext();
        Errors.InsertThenError('TI1F');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('TI1F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('TI1F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Range(3) starts at S+1, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4, Next
    //   gives S+5; Z: Current is S+5; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TI1F', 'a:next=S+0;range(3)=S+1;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}

// Next, Commit(), a TryFunction that fails with an Insert into a temporary record and then an Error, Commit(), Range(3).
codeunit 65576 "LT SQRS TI2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";
        Errors: Codeunit "LT SQRS Failed Try";

    trigger OnRun()
    begin
        Cell.Make('TI2C', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('TI2C', 'a');
        Cell.TakeNext();
        Commit();
        Errors.InsertThenError('TI2C');
        Commit();
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('TI2C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('TI2C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Range(3) starts at S+1, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4, Next
    //   gives S+5; Z: Current is S+5; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TI2C', 'a:next=S+0;range(3)=S+1;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}

// Next, Commit(), a TryFunction that fails with an Insert into a temporary record and then an Error, Commit(), Range(3).
codeunit 65577 "LT SQRS TI2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";
        Errors: Codeunit "LT SQRS Failed Try";

    trigger OnRun()
    begin
        Cell.Make('TI2F', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('TI2F', 'a');
        Cell.TakeNext();
        Commit();
        Errors.InsertThenError('TI2F');
        Commit();
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('TI2F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('TI2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Range(3) starts at S+1, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4, Next
    //   gives S+5; Z: Current is S+5; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TI2F', 'a:next=S+0;range(3)=S+1;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}

// All three failed TryFunctions before the first draw and after the last one: Next, Range(3) between them.
codeunit 65578 "LT SQRS TM C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";
        Errors: Codeunit "LT SQRS Failed Try";

    trigger OnRun()
    begin
        Cell.Make('TMC', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('TMC', 'a');
        Errors.LiteralError('TMC');
        Errors.MissingRow('TMC');
        Errors.InsertThenError('TMC');
        Cell.TakeNext();
        Cell.TakeRange(3);
        Errors.LiteralError('TMC');
        Errors.MissingRow('TMC');
        Errors.InsertThenError('TMC');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('TMC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('TMC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Range(3) starts at S+1, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4, Next
    //   gives S+5; Z: Current is S+5; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TMC', 'a:next=S+0;range(3)=S+1;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}

// Commit(), Next, Range(3), after a test that inserts a row and has all three failed TryFunctions.
codeunit 65579 "LT SQRS TP C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";
        Errors: Codeunit "LT SQRS Failed Try";

    trigger OnRun()
    begin
        Cell.Make('TPC', 100L, 1, false);
    end;

    [Test]
    procedure First_WritesAndFails()
    begin
        Cell.WriteOnly('TPC');
        Errors.LiteralError('TPC');
        Errors.MissingRow('TPC');
        Errors.InsertThenError('TPC');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('TPC', 'a');
        Commit();
        Cell.TakeNext();
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('TPC', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('TPC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Range(3) starts at S+1, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4, Next
    //   gives S+5; Z: Current is S+5; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TPC', 'a:next=S+0;range(3)=S+1;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}

// Next, a TryFunction that takes a Next and then fails with a literal Error, Range(3).
codeunit 65580 "LT SQRS TD1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";
        Errors: Codeunit "LT SQRS Failed Try";

    trigger OnRun()
    begin
        Cell.Make('TD1C', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('TD1C', 'a');
        Cell.TakeNext();
        Errors.NextThenError(Cell, 'TD1C');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('TD1C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('TD1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Next gives S+1, Range(3) starts at S+2, Current is S+4; B: Current is S+4, Next gives S+5; C: Current
    //   is S+5, Next gives S+6; Z: Current is S+6; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TD1C', 'a:next=S+0;next=S+1;range(3)=S+2;cur=S+4; | b:cur=S+4;next=S+5; | c:cur=S+5;next=S+6; | z:cur=S+6; # a=0 b=0 c=0 z=0');
    end;
}

// Next, Commit(), a TryFunction that takes a Range(3) and then fails with a literal Error, Commit(), Next.
codeunit 65581 "LT SQRS TD2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";
        Errors: Codeunit "LT SQRS Failed Try";

    trigger OnRun()
    begin
        Cell.Make('TD2F', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('TD2F', 'a');
        Cell.TakeNext();
        Commit();
        Errors.RangeThenError(Cell, 'TD2F');
        Commit();
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('TD2F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('TD2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Range(3) starts at S+1, Next gives S+4, Current is S+4; B: Current is S+4, Next gives S+5; C: Current
    //   is S+5, Next gives S+6; Z: Current is S+6; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TD2F', 'a:next=S+0;range(3)=S+1;next=S+4;cur=S+4; | b:cur=S+4;next=S+5; | c:cur=S+5;next=S+6; | z:cur=S+6; # a=0 b=0 c=0 z=0');
    end;
}

// Next, an asserterror around a TryFunction with an Insert into the table, Range(3).
codeunit 65582 "LT SQRS TB1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";
        Errors: Codeunit "LT SQRS Failed Try";

    trigger OnRun()
    begin
        Cell.Make('TB1C', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('TB1C', 'a');
        Cell.TakeNext();
        Errors.BlockedInsert('TB1C');
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('TB1C', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('TB1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Range(3) starts at S+1, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4, Next
    //   gives S+5; Z: Current is S+5; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TB1C', 'a:next=S+0;range(3)=S+1;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}

// Next, Commit(), an asserterror around a TryFunction with an Insert into the table, Commit(), Range(3).
codeunit 65583 "LT SQRS TB2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQRS Cell";
        Errors: Codeunit "LT SQRS Failed Try";

    trigger OnRun()
    begin
        Cell.Make('TB2F', 100L, 1, false);
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('TB2F', 'a');
        Cell.TakeNext();
        Commit();
        Errors.BlockedInsert('TB2F');
        Commit();
        Cell.TakeRange(3);
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_Read()
    begin
        Cell.ReadThenNext('TB2F', 'b');
    end;

    [Test]
    procedure C_Read()
    begin
        Cell.ReadThenNext('TB2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Range(3) starts at S+1, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4, Next
    //   gives S+5; Z: Current is S+5; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('TB2F', 'a:next=S+0;range(3)=S+1;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4;next=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}
