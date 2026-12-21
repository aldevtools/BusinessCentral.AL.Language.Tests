// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-asserterror
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: what the later tests of a test codeunit read from a number sequence when a test trapped an error of another kind than a literal Error, a
//   TestField or a Get (the kinds of SqTrappedErrorFunction.al), and when a test trapped two or more errors, under a test runner codeunit with
//   TestIsolation = Function ("Isol Probe Runner Function", 61300).
// Fixtures used: the helpers "LT SQPR ..." of SqCodeunitRunFunction.al, "LT SQTE Errors" of SqTrappedErrorFunction.al
// Probe (AL Runner issue 10628, the error kinds a trap can have). The route, the form of a cell and the names of the values are those of
//   SqTrappedErrorFunction.al. Each trap checks the code of the error it trapped; the codes are those other corpus tests read
//   (ProbeRecordTexts.Codeunit.al: DB:RecordExists, DB:RecordNotFound for Modify, NCLCSRTS:TableErrorStr; RcAErrors.al: DB:NothingInsideFilter;
//   LTErTTryBasics.Codeunit.al: AL:DivideByZero).
// The last letter: C = company-specific, the overloads without CompanySpecific; F = CompanySpecific = false. K = with a Commit().
// In every cell test A does the steps, test B reads and takes a Next, and test C only reads.
//   E1 C: A: Range(3), Next, a row, a trapped FieldError.
//   E2 F: A: Range(3), Next, a row, a trapped Insert of the row's key again.
//   E3 C: A: Range(3), Next, a row, a trapped Modify without a row.
//   E4 F: A: Range(3), Next, a row, a trapped FindSet on a filter without rows.
//   E5 C: A: Range(3), Next, a row, a trapped division by zero.
//   E6 C: A: a row, a trapped Insert of the row's key again, Range(3), Next.
//   E7 F: A: a row, a trapped division by zero, Range(3), Next.
//   N2 C: A: Range(3), Next, a row, two trapped Errors.
//   N2X F: A: Range(3), Next, a row, a trapped Insert of the row's key again, a trapped division by zero.
//   NM C: A: Range(3), Next, a row, four trapped errors: an Error, a TestField, a Get without a row, a FieldError.
//   NMK F: A: Range(3), Next, a row, Commit(), the four trapped errors of NM C.
// PREDICTED (not measured yet), as in SqTrappedErrorFunction.al: no trapped error undoes a draw, for each kind and count in the cells above;
//   a trapped error undoes the rows since the last Commit(), and the end of a test all rows. Each kind runs in the flavor (C or F) its cell
//   names only. A Modify without a row (E3, C) and a FindSet without rows (E4, F) are read in one flavor, and a FieldError alone in C
//   (E1; in F only among the four errors of NMK), so a claim for another flavor needs its own cell.
// Not measured: a trapped error in a TestPage, a report or an XMLport; a nested asserterror; a collectible error; another isolation than Function.
// Object ids 55819-55829 (a free block of the app's range 55800-55899; 55750-55799 is full with corpus PRs 2342 and 2346): the cells in
//   the order above.
// OBSERVE state: in E2 F, E6 C and N2X F the trapped Insert of the row's key again raised nothing at the statement (the earlier run: 'an error was
//   expected inside an ASSERTERROR statement'), so these three A tests now do a plain Insert, then read the cell's rows in a try function and end
//   with an error that shows the readings. Hypothesis, NOT measured: BC buffers the insert (the table has no OnInsert, no BLOB and no
//   AutoIncrement, and the return value is not used), and the duplicate key error shows when the buffer is flushed, at the next statement on
//   the table. The other eight cells are unchanged.
// BC versions: 27.5, 28.5 and 29.0 by CI

// A: Range(3), Next, a row, a trapped FieldError.
codeunit 55819 "LT SQTK E1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('KE1C');
    end;

    [Test]
    procedure A_Draw()
    var
        Row: Record "LT SQPR Row";
    begin
        Cell.Open('KE1C', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.InsertRow();
        asserterror Row.FieldError(Id, 'is not allowed');
        Errors.CheckTrappedCode('KE1C', 'NCLCSRTS:TableErrorStr');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('KE1C', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('KE1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4; Z:
    //   Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('KE1C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: Range(3), Next, a row, a trapped Insert of the row's key again.
codeunit 55820 "LT SQTK E2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('KE2F');
    end;

    [Test]
    procedure A_Draw()
    var
        Row: Record "LT SQPR Row";
        Seen: Text;
        FlushOk: Boolean;
    begin
        Cell.Open('KE2F', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.InsertRow();
        Row.Cell := 'KE2F';
        Row.Id := 1;
        Row.Insert();
        Seen := 'insert returned';
        FlushOk := FlushRead();
        Seen += '; flush read ok=' + Format(FlushOk) + ' code=' + GetLastErrorCode() + ' text=' + GetLastErrorText();
        Seen += '; rows=' + RowIds();
        Cell.CloseDraw();
        Error('OBSERVE KE2F: %1', Seen);
    end;

    // OBSERVE: a read of the cell's rows, in a try function so that the error it may raise is seen and the test goes on.
    [TryFunction]
    local procedure FlushRead()
    var
        Row: Record "LT SQPR Row";
    begin
        Row.SetRange(Cell, 'KE2F');
        Row.FindFirst();
    end;

    local procedure RowIds(): Text
    var
        Row: Record "LT SQPR Row";
        Ids: Text;
    begin
        Row.SetRange(Cell, 'KE2F');
        if Row.FindSet() then
            repeat
                Ids += Format(Row.Id) + ',';
            until Row.Next() = 0;
        exit('[' + Ids + ']');
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('KE2F', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('KE2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4; Z:
    //   Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('KE2F', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: Range(3), Next, a row, a trapped Modify without a row.
codeunit 55821 "LT SQTK E3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('KE3C');
    end;

    [Test]
    procedure A_Draw()
    var
        Row: Record "LT SQPR Row";
    begin
        Cell.Open('KE3C', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.InsertRow();
        Row.Cell := 'NOROW';
        Row.Id := 1;
        asserterror Row.Modify();
        Errors.CheckTrappedCode('KE3C', 'DB:RecordNotFound');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('KE3C', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('KE3C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4; Z:
    //   Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('KE3C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: Range(3), Next, a row, a trapped FindSet on a filter without rows.
codeunit 55822 "LT SQTK E4 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('KE4F');
    end;

    [Test]
    procedure A_Draw()
    var
        Row: Record "LT SQPR Row";
    begin
        Cell.Open('KE4F', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.InsertRow();
        Row.SetRange(Cell, 'NOROW');
        asserterror Row.FindSet();
        Errors.CheckTrappedCode('KE4F', 'DB:NothingInsideFilter');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('KE4F', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('KE4F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4; Z:
    //   Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('KE4F', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: Range(3), Next, a row, a trapped division by zero.
codeunit 55823 "LT SQTK E5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('KE5C');
    end;

    [Test]
    procedure A_Draw()
    var
        Quotient: Integer;
        Zero: Integer;
    begin
        Cell.Open('KE5C', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.InsertRow();
        Zero := 0;
        asserterror Quotient := 1 div Zero;
        Errors.CheckTrappedCode('KE5C', 'AL:DivideByZero');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('KE5C', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('KE5C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4; Z:
    //   Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('KE5C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: a row, a trapped Insert of the row's key again, Range(3), Next.
codeunit 55824 "LT SQTK E6 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('KE6C');
    end;

    [Test]
    procedure A_Draw()
    var
        Row: Record "LT SQPR Row";
        Seen: Text;
        FlushOk: Boolean;
    begin
        Cell.Open('KE6C', 'a');
        Cell.InsertRow();
        Row.Cell := 'KE6C';
        Row.Id := 1;
        Row.Insert();
        Seen := 'insert returned';
        FlushOk := FlushRead();
        Seen += '; flush read ok=' + Format(FlushOk) + ' code=' + GetLastErrorCode() + ' text=' + GetLastErrorText();
        Seen += '; rows=' + RowIds();
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.CloseDraw();
        Error('OBSERVE KE6C: %1', Seen);
    end;

    // OBSERVE: a read of the cell's rows, in a try function so that the error it may raise is seen and the test goes on.
    [TryFunction]
    local procedure FlushRead()
    var
        Row: Record "LT SQPR Row";
    begin
        Row.SetRange(Cell, 'KE6C');
        Row.FindFirst();
    end;

    local procedure RowIds(): Text
    var
        Row: Record "LT SQPR Row";
        Ids: Text;
    begin
        Row.SetRange(Cell, 'KE6C');
        if Row.FindSet() then
            repeat
                Ids += Format(Row.Id) + ',';
            until Row.Next() = 0;
        exit('[' + Ids + ']');
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('KE6C', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('KE6C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4; Z:
    //   Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('KE6C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: a row, a trapped division by zero, Range(3), Next.
codeunit 55825 "LT SQTK E7 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('KE7F');
    end;

    [Test]
    procedure A_Draw()
    var
        Quotient: Integer;
        Zero: Integer;
    begin
        Cell.Open('KE7F', 'a');
        Cell.InsertRow();
        Zero := 0;
        asserterror Quotient := 1 div Zero;
        Errors.CheckTrappedCode('KE7F', 'AL:DivideByZero');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('KE7F', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('KE7F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4; Z:
    //   Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('KE7F', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: Range(3), Next, a row, two trapped Errors.
codeunit 55826 "LT SQTK N2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('KN2C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('KN2C', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.InsertRow();
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('KN2C');
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('KN2C');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('KN2C', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('KN2C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4; Z:
    //   Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('KN2C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: Range(3), Next, a row, a trapped Insert of the row's key again, a trapped division by zero.
codeunit 55827 "LT SQTK N2X F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('KN2XF');
    end;

    [Test]
    procedure A_Draw()
    var
        Row: Record "LT SQPR Row";
        Seen: Text;
        FlushOk: Boolean;
        Quotient: Integer;
        Zero: Integer;
    begin
        Cell.Open('KN2XF', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.InsertRow();
        Row.Cell := 'KN2XF';
        Row.Id := 1;
        Row.Insert();
        Seen := 'insert returned';
        FlushOk := FlushRead();
        Seen += '; flush read ok=' + Format(FlushOk) + ' code=' + GetLastErrorCode() + ' text=' + GetLastErrorText();
        Seen += '; rows=' + RowIds();
        Zero := 0;
        asserterror Quotient := 1 div Zero;
        Errors.CheckTrappedCode('KN2XF', 'AL:DivideByZero');
        Cell.CloseDraw();
        Error('OBSERVE KN2XF: %1', Seen);
    end;

    // OBSERVE: a read of the cell's rows, in a try function so that the error it may raise is seen and the test goes on.
    [TryFunction]
    local procedure FlushRead()
    var
        Row: Record "LT SQPR Row";
    begin
        Row.SetRange(Cell, 'KN2XF');
        Row.FindFirst();
    end;

    local procedure RowIds(): Text
    var
        Row: Record "LT SQPR Row";
        Ids: Text;
    begin
        Row.SetRange(Cell, 'KN2XF');
        if Row.FindSet() then
            repeat
                Ids += Format(Row.Id) + ',';
            until Row.Next() = 0;
        exit('[' + Ids + ']');
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('KN2XF', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('KN2XF', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4; Z:
    //   Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('KN2XF', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: Range(3), Next, a row, four trapped errors: an Error, a TestField, a Get without a row, a FieldError.
codeunit 55828 "LT SQTK NM C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('KNMC');
    end;

    [Test]
    procedure A_Draw()
    var
        Row: Record "LT SQPR Row";
    begin
        Cell.Open('KNMC', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.InsertRow();
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('KNMC');
        asserterror Row.TestField(Id);
        Errors.CheckTrappedCode('KNMC', 'TestField');
        asserterror Row.Get('NOROW', 1);
        Errors.CheckTrappedCode('KNMC', 'DB:RecordNotFound');
        asserterror Row.FieldError(Id, 'is not allowed');
        Errors.CheckTrappedCode('KNMC', 'NCLCSRTS:TableErrorStr');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('KNMC', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('KNMC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4; Z:
    //   Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('KNMC', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: Range(3), Next, a row, Commit(), the four trapped errors of NM C.
codeunit 55829 "LT SQTK NMK F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('KNMKF');
    end;

    [Test]
    procedure A_Draw()
    var
        Row: Record "LT SQPR Row";
    begin
        Cell.Open('KNMKF', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.InsertRow();
        Commit();
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('KNMKF');
        asserterror Row.TestField(Id);
        Errors.CheckTrappedCode('KNMKF', 'TestField');
        asserterror Row.Get('NOROW', 1);
        Errors.CheckTrappedCode('KNMKF', 'DB:RecordNotFound');
        asserterror Row.FieldError(Id, 'is not allowed');
        Errors.CheckTrappedCode('KNMKF', 'NCLCSRTS:TableErrorStr');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('KNMKF', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('KNMKF', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4; Z:
    //   Current is S+4; rows a=1 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('KNMKF', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}
