// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-asserterror
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: what the later tests of a test codeunit read from a number sequence when a test between the draws and the reads fails (by an Error or at a
//   TestPage OpenView), traps an error or runs a codeunit, when the drawing test has other counts and orders of Range and Next beside a trapped
//   error, and when the trapped error is of another kind, under a test runner codeunit with TestIsolation = Function ("Isol Probe Runner Function",
//   61300).
// Fixtures used: the helpers "LT SQPR ..." of SqCodeunitRunFunction.al and "LT SQTE Errors" of SqTrappedErrorFunction.al; the helpers below
//   (table 55778, codeunits 55794, 55795 and 62970, page 55781).
// Probe (AL Runner issue 10628). The route, the form of a cell and the names of the values are those of SqCodeunitRunFunction.al. A trapped Error is an
//   asserterror around a literal Error, where the cell says nothing else.
// The last letter: C = company-specific, the overloads without CompanySpecific; F = CompanySpecific = false.
// Cells M: test A draws, test B is between the draws and the reads, test C reads and takes a Next.
//   M1 C: A: Range(3), Next. B: reads, then fails.
//   M1 F: as M1 C.
//   M3 C: A: Range(3), Next. B: only reads (the control).
//   M4 F: A: Range(3), Next, a row, a trapped Error. B: reads, then fails.
//   M2 C: A: Range(3), Next. B: reads, then fails at a TestPage OpenView: the page does not open.
//   M2 F: as M2 C.
//   M5 C: A: Range(3), Next, a row, a trapped Error. B: reads, then fails at a TestPage OpenView.
//   M6 C: A: Range(3), Next, a row, a trapped Error. B: only reads (the control of the cells with a trap).
//   M7 C: A: Range(3), Next. B: reads, then a trapped Error (asserterror).
//   M8 F: A: Range(3), Next, a row, a trapped Error. B: reads, then a trapped Error.
//   M9 C: A: Range(3), Next. B: reads, then a guarded Codeunit.Run that fails, its error caught ("LT SQPR Failing Writer").
//   M10 F: A: Range(3), Next, a row, a trapped Error. B: as M9 C.
//   M11 C: A: Range(3), Next. B: reads, then a guarded Codeunit.Run that ends well ("LT SQPR Row Writer").
//   M12 F: A: Range(3), Next, a row, a trapped Error. B: as M11 C.
// Cells L: test A draws beside a trapped Error, test B reads and takes a Next, test C only reads.
//   L1 C: A: Range(3), Range(3), Next, a row, a trapped Error.
//   L2 F: A: Next, Range(3), a row, a trapped Error.
//   L3 C: A: Range(3), Next, Next, a row, a trapped Error.
//   L4 F: A: Range(2), Next, a row, a trapped Error.
// Cells E: test A: Range(3), Next, a row, then a trapped error of another kind, whose GetLastErrorCode the line notes as code=; B reads and takes a Next;
//   C only reads.
//   E1 C: an Error in the OnInsert trigger of a table.
//   E2 F: an Error in an event subscriber.
//   E3 C: an Insert of a row whose key exists.
//   E4 F: an Evaluate without a return value that fails.
//   E5 C: NumberSequence.Current of a sequence that does not exist.
// Measured by an earlier CI run of this probe on BC 27.5, 28.5 and 29.0, the same on all three: no test in between, failed, a trapped error or
//   a run, and no trapped error of any kind undoes a draw; a trapped error undoes the rows since the last Commit(), and the end of a test all
//   rows. The code of E1 and E2 is Dialog, of E3 DB:RecordExists, of E4 (a failed Evaluate into an Integer) Evaluate, and of E5 AL, as
//   tests/al-language/metadata/platform-tables/PlTNumberSequence.al:310 pins for Current of a sequence that does not exist.
// M2 C, M2 F and M5 C each have a RunTests call of their own: a TestPage opened in a web-service session raises
//   System.NotSupportedException (the same on 27.5, 28.5 and 29.0), so the B test of each is named ..._FailsOnPurpose. The cells measure a test
//   that fails at OpenView: the page does not open. What follows a page that did open is not measured here. The draws around the failing test
//   are asserted as before.
//   Reader_TestPageDidNotOpen, the last test of each of the three, reads what the test runner recorded for test B (measured by an earlier CI
//   run in a web-service session; a session with a client is not measured).
// E3 C: its A test does the Insert of the row's key again and then reads the table in one local procedure, under one asserterror, and notes
//   'inserted' between the two. Measured by an earlier CI run: that Insert returns without an error (the table has no OnInsert, no BLOB and no
//   AutoIncrement, and the return value is not used), the log holds 'inserted' (a variable of the test codeunit, which the rollback of the
//   asserterror does not undo), and the next read of the table raises DB:RecordExists. An asserterror around Row.Insert() alone trapped
//   nothing: the asserterror itself failed with 'an error was expected inside an ASSERTERROR statement'.
// Not measured: a report or an XMLport in between; a run that fails inside a run; another isolation than Function.
// Object ids: table 55778, page 55781, codeunits 55794-55799 and 62951-62970: the helpers first, then the cells in the order of the RunTests
//   calls, then the helper that reads the test runner's line. The nightly runs the range 55800..55899 under three runners for SqPlainRow.al, so
//   no codeunit of this file is in it.
// BC versions: 27.5, 28.5 and 29.0 by CI

// A table whose OnInsert trigger fails (cell E1).
table 55778 "LT SQBS Trigger Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer)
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

    trigger OnInsert()
    var
        Errors: Codeunit "LT SQTE Errors";
    begin
        Error(Errors.OnPurpose());
    end;
}

// The event of cell E2.
codeunit 55794 "LT SQBS Events"
{
    procedure Ping()
    begin
        OnPing();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnPing()
    begin
    end;
}

// The subscriber of cell E2: it fails.
codeunit 55795 "LT SQBS Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT SQBS Events", 'OnPing', '', false, false)]
    local procedure FailOnPing()
    var
        Errors: Codeunit "LT SQTE Errors";
    begin
        Error(Errors.OnPurpose());
    end;
}

// The page of the cells M2 and M5.
page 55781 "LT SQBS Row Card"
{
    PageType = Card;
    SourceTable = "LT SQPR Row";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Cell; Rec.Cell)
            {
            }
            field(Id; Rec.Id)
            {
            }
        }
    }
}

// What the test runner recorded for a test in table "Test Method Line" (Result and the first line of the error), as WsSessionTestPages.al of
// the web-service probe reads it. "Test Runner - Mgt".PlatformAfterTestRun writes the line and commits, so a later test can read it. The
// Windows nightly runs this app in a session with a client, where the TestPage opens: GuiAllowed() tells the two apart.
codeunit 62970 "LT SQBS Runner Record"
{
    procedure CheckTestPageTest(CodeunitId: Integer; Method: Text)
    var
        TestMethodLine: Record "Test Method Line";
        ErrorStream: InStream;
        FirstLine: Text;
        Got: Text;
        Expected: Text;
    begin
        TestMethodLine.SetRange("Test Codeunit", CodeunitId);
        TestMethodLine.SetRange("Line Type", TestMethodLine."Line Type"::"Function");
        TestMethodLine.SetRange(Name, Method);
        if not TestMethodLine.FindLast() then
            Error('%1 %2: no line of the test runner', CodeunitId, Method);
        TestMethodLine.CalcFields("Error Message");
        if TestMethodLine."Error Message".HasValue() then begin
            TestMethodLine."Error Message".CreateInStream(ErrorStream, TextEncoding::UTF16);
            ErrorStream.ReadText(FirstLine);
        end;
        Got := Format(TestMethodLine.Result) + ': ' + FirstLine;
        if GuiAllowed() then
            Expected := 'Success: '
        else
            Expected := 'Failure: Unexpected CLR exception thrown.: System.NotSupportedException: Specified method is not supported.';
        if Got <> Expected then
            Error('%1 %2: the test runner recorded: %3', CodeunitId, Method, Got);
    end;
}

// A: Range(3), Next. B: reads, then fails.
codeunit 55796 "LT SQBS M1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('BSM1C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('BSM1C', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadsThenFails_FailsOnPurpose()
    begin
        Cell.ReadOnly('BSM1C', 'b');
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('BSM1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3; C: Current is S+3, Next gives S+4;
    //   Z: Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('BSM1C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: Range(3), Next. B: reads, then fails.
codeunit 55797 "LT SQBS M1 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('BSM1F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('BSM1F', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadsThenFails_FailsOnPurpose()
    begin
        Cell.ReadOnly('BSM1F', 'b');
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('BSM1F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3; C: Current is S+3, Next gives S+4;
    //   Z: Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('BSM1F', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: Range(3), Next. B: only reads (the control).
codeunit 55798 "LT SQBS M3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('BSM3C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('BSM3C', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_OnlyReads()
    begin
        Cell.ReadOnly('BSM3C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('BSM3C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3; C: Current is S+3, Next gives S+4;
    //   Z: Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('BSM3C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: Range(3), Next, a row, a trapped Error. B: reads, then fails.
codeunit 55799 "LT SQBS M4 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('BSM4F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('BSM4F', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.InsertRow();
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('BSM4F');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadsThenFails_FailsOnPurpose()
    begin
        Cell.ReadOnly('BSM4F', 'b');
        Error(Errors.OnPurpose());
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('BSM4F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3; C: Current is S+3, Next gives S+4;
    //   Z: Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('BSM4F', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: Range(3), Range(3), Next, a row, a trapped Error.
codeunit 62951 "LT SQBS L1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('BSL1C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('BSL1C', 'a');
        Cell.TakeRange(3);
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.InsertRow();
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('BSL1C');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('BSL1C', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('BSL1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Range(3) starts at S+3, Next gives S+6, Current is S+6; B: Current is S+6, Next gives
    //   S+7; C: Current is S+7; Z: Current is S+7; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('BSL1C', 'a:range(3)=S+0;range(3)=S+3;next=S+6;cur=S+6; | b:cur=S+6;next=S+7; | c:cur=S+7; | z:cur=S+7; # a=0 b=0 c=0 z=0');
    end;
}

// A: Next, Range(3), a row, a trapped Error.
codeunit 62952 "LT SQBS L2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('BSL2F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('BSL2F', 'a');
        Cell.TakeNext();
        Cell.TakeRange(3);
        Cell.InsertRow();
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('BSL2F');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('BSL2F', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('BSL2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Next gives S+0, Range(3) starts at S+1, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4;
    //   Z: Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('BSL2F', 'a:next=S+0;range(3)=S+1;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: Range(3), Next, Next, a row, a trapped Error.
codeunit 62953 "LT SQBS L3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('BSL3C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('BSL3C', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.TakeNext();
        Cell.InsertRow();
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('BSL3C');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('BSL3C', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('BSL3C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Next gives S+4, Current is S+4; B: Current is S+4, Next gives S+5; C:
    //   Current is S+5; Z: Current is S+5; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('BSL3C', 'a:range(3)=S+0;next=S+3;next=S+4;cur=S+4; | b:cur=S+4;next=S+5; | c:cur=S+5; | z:cur=S+5; # a=0 b=0 c=0 z=0');
    end;
}

// A: Range(2), Next, a row, a trapped Error.
codeunit 62954 "LT SQBS L4 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('BSL4F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('BSL4F', 'a');
        Cell.TakeRange(2);
        Cell.TakeNext();
        Cell.InsertRow();
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('BSL4F');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('BSL4F', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('BSL4F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(2) starts at S+0, Next gives S+2, Current is S+2; B: Current is S+2, Next gives S+3; C: Current is S+3;
    //   Z: Current is S+3; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('BSL4F', 'a:range(2)=S+0;next=S+2;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3; | z:cur=S+3; # a=0 b=0 c=0 z=0');
    end;
}

// A: Range(3), Next, a row, a trapped Error in the OnInsert trigger of a table.
codeunit 62955 "LT SQBS E1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('BSE1C');
    end;

    [Test]
    procedure A_Draw()
    var
        TriggerRow: Record "LT SQBS Trigger Row";
    begin
        Cell.Open('BSE1C', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.InsertRow();
        TriggerRow.Id := 1;
        asserterror TriggerRow.Insert(true);
        Errors.CheckTrapped('BSE1C');
        Cell.AddSteps('code=' + GetLastErrorCode() + ';');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('BSE1C', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('BSE1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, the trapped error code is Dialog, Current is S+3; B: Current is S+3,
    //   Next gives S+4; C: Current is S+4; Z: Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('BSE1C', 'a:range(3)=S+0;next=S+3;code=Dialog;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: Range(3), Next, a row, a trapped Error in an event subscriber.
codeunit 62956 "LT SQBS E2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('BSE2F');
    end;

    [Test]
    procedure A_Draw()
    var
        Events: Codeunit "LT SQBS Events";
    begin
        Cell.Open('BSE2F', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.InsertRow();
        asserterror Events.Ping();
        Errors.CheckTrapped('BSE2F');
        Cell.AddSteps('code=' + GetLastErrorCode() + ';');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('BSE2F', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('BSE2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, the trapped error code is Dialog, Current is S+3; B: Current is S+3,
    //   Next gives S+4; C: Current is S+4; Z: Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('BSE2F', 'a:range(3)=S+0;next=S+3;code=Dialog;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: Range(3), Next, a row, a trapped Insert of a row whose key exists.
codeunit 62957 "LT SQBS E3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('BSE3C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('BSE3C', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.InsertRow();
        asserterror InsertAgainAndRead();
        Cell.AddSteps('code=' + GetLastErrorCode() + ';');
        Cell.CloseDraw();
    end;

    // The Insert of the row's key again returns without an error; the read of the table after it raises the error.
    local procedure InsertAgainAndRead()
    var
        Row: Record "LT SQPR Row";
        Written: Record "LT SQPR Row";
    begin
        Row.Cell := 'BSE3C';
        Row.Id := 1;
        Row.Insert();
        Cell.AddSteps('inserted;');
        Written.SetRange(Cell, 'BSE3C');
        Written.FindFirst();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('BSE3C', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('BSE3C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, the Insert of the existing key returns, the trapped error code is
    //   DB:RecordExists, Current is S+3; B: Current is S+3, Next gives S+4; C: Current is S+4; Z: Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('BSE3C', 'a:range(3)=S+0;next=S+3;inserted;code=DB:RecordExists;cur=S+3; | ' +
            'b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: Range(3), Next, a row, a trapped Evaluate that fails.
codeunit 62958 "LT SQBS E4 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('BSE4F');
    end;

    [Test]
    procedure A_Draw()
    var
        Number: Integer;
    begin
        Cell.Open('BSE4F', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.InsertRow();
        asserterror Evaluate(Number, 'LT SQBS not a number');
        Cell.AddSteps('code=' + GetLastErrorCode() + ';');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('BSE4F', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('BSE4F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, the trapped error code is Evaluate, Current is S+3; B: Current is S+3,
    //   Next gives S+4; C: Current is S+4; Z: Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('BSE4F', 'a:range(3)=S+0;next=S+3;code=Evaluate;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: Range(3), Next, a row, a trapped NumberSequence.Current of a sequence that does not exist.
codeunit 62959 "LT SQBS E5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('BSE5C');
    end;

    [Test]
    procedure A_Draw()
    var
        Number: BigInteger;
    begin
        Cell.Open('BSE5C', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.InsertRow();
        asserterror Number := NumberSequence.Current('LTSQBS-missing');
        Cell.AddSteps('code=' + GetLastErrorCode() + ';');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('BSE5C', 'b');
    end;

    [Test]
    procedure C_OnlyReads()
    begin
        Cell.ReadOnly('BSE5C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, the trapped error code is AL, Current is S+3; B: Current is S+3, Next
    //   gives S+4; C: Current is S+4; Z: Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('BSE5C', 'a:range(3)=S+0;next=S+3;code=AL;cur=S+3; | b:cur=S+3;next=S+4; | c:cur=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: Range(3), Next. B: reads, then fails at a TestPage OpenView.
codeunit 62960 "LT SQBS M2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('BSM2C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('BSM2C', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadsThenTestPage_FailsOnPurpose()
    var
        Card: TestPage "LT SQBS Row Card";
    begin
        Cell.ReadOnly('BSM2C', 'b');
        Card.OpenView();
        Card.Close();
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('BSM2C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3; C: Current is S+3, Next gives S+4;
    //   Z: Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('BSM2C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;

    [Test]
    procedure Reader_TestPageDidNotOpen()
    // CLAIM: in a session without a client the test runner recorded test B as failed with System.NotSupportedException: OpenView did not open
    //   the page. In a session with a client it recorded a success.
    var
        Recorded: Codeunit "LT SQBS Runner Record";
    begin
        Recorded.CheckTestPageTest(Codeunit::"LT SQBS M2 C", 'B_ReadsThenTestPage_FailsOnPurpose');
    end;
}

// A: Range(3), Next. B: reads, then fails at a TestPage OpenView.
codeunit 62961 "LT SQBS M2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('BSM2F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('BSM2F', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadsThenTestPage_FailsOnPurpose()
    var
        Card: TestPage "LT SQBS Row Card";
    begin
        Cell.ReadOnly('BSM2F', 'b');
        Card.OpenView();
        Card.Close();
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('BSM2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3; C: Current is S+3, Next gives S+4;
    //   Z: Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('BSM2F', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;

    [Test]
    procedure Reader_TestPageDidNotOpen()
    // CLAIM: in a session without a client the test runner recorded test B as failed with System.NotSupportedException: OpenView did not open
    //   the page. In a session with a client it recorded a success.
    var
        Recorded: Codeunit "LT SQBS Runner Record";
    begin
        Recorded.CheckTestPageTest(Codeunit::"LT SQBS M2 F", 'B_ReadsThenTestPage_FailsOnPurpose');
    end;
}

// A: Range(3), Next, a row, a trapped Error. B: reads, then fails at a TestPage OpenView.
codeunit 62962 "LT SQBS M5 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";

    trigger OnRun()
    begin
        Cell.Make('BSM5C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('BSM5C', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.InsertRow();
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('BSM5C');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadsThenTestPage_FailsOnPurpose()
    var
        Card: TestPage "LT SQBS Row Card";
    begin
        Cell.ReadOnly('BSM5C', 'b');
        Card.OpenView();
        Card.Close();
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('BSM5C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3; C: Current is S+3, Next gives S+4;
    //   Z: Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('BSM5C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;

    [Test]
    procedure Reader_TestPageDidNotOpen()
    // CLAIM: in a session without a client the test runner recorded test B as failed with System.NotSupportedException: OpenView did not open
    //   the page. In a session with a client it recorded a success.
    var
        Recorded: Codeunit "LT SQBS Runner Record";
    begin
        Recorded.CheckTestPageTest(Codeunit::"LT SQBS M5 C", 'B_ReadsThenTestPage_FailsOnPurpose');
    end;
}

// A: Range(3), Next, a row, a trapped Error. B: only reads (the control of the cells with a trap).
codeunit 62963 "LT SQBS M6 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('BSM6C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('BSM6C', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.InsertRow();
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('BSM6C');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_OnlyReads()
    begin
        Cell.ReadOnly('BSM6C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('BSM6C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3; C: Current is S+3, Next gives S+4;
    //   Z: Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('BSM6C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: Range(3), Next. B: reads, then a trapped Error.
codeunit 62964 "LT SQBS M7 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('BSM7C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('BSM7C', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadsThenTraps()
    begin
        Cell.ReadOnly('BSM7C', 'b');
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('BSM7C');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('BSM7C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3; C: Current is S+3, Next gives S+4;
    //   Z: Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('BSM7C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: Range(3), Next, a row, a trapped Error. B: reads, then a trapped Error.
codeunit 62965 "LT SQBS M8 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('BSM8F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('BSM8F', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.InsertRow();
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('BSM8F');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadsThenTraps()
    begin
        Cell.ReadOnly('BSM8F', 'b');
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('BSM8F');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('BSM8F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3; C: Current is S+3, Next gives S+4;
    //   Z: Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('BSM8F', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: Range(3), Next. B: reads, then a guarded Codeunit.Run that fails, its error caught.
codeunit 62966 "LT SQBS M9 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('BSM9C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('BSM9C', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadsThenFailedRun()
    begin
        Cell.ReadOnly('BSM9C', 'b');
        Runs.Failing('BSM9C');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('BSM9C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3; C: Current is S+3, Next gives S+4;
    //   Z: Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('BSM9C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: Range(3), Next, a row, a trapped Error. B: reads, then a guarded Codeunit.Run that fails, its error caught.
codeunit 62967 "LT SQBS M10 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('BSM10F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('BSM10F', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.InsertRow();
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('BSM10F');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadsThenFailedRun()
    begin
        Cell.ReadOnly('BSM10F', 'b');
        Runs.Failing('BSM10F');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('BSM10F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3; C: Current is S+3, Next gives S+4;
    //   Z: Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('BSM10F', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: Range(3), Next. B: reads, then a guarded Codeunit.Run that ends well.
codeunit 62968 "LT SQBS M11 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('BSM11C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('BSM11C', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadsThenRun()
    begin
        Cell.ReadOnly('BSM11C', 'b');
        Runs.Guarded('BSM11C');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('BSM11C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3; C: Current is S+3, Next gives S+4;
    //   Z: Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('BSM11C', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// A: Range(3), Next, a row, a trapped Error. B: reads, then a guarded Codeunit.Run that ends well.
codeunit 62969 "LT SQBS M12 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";
        Errors: Codeunit "LT SQTE Errors";
        Runs: Codeunit "LT SQPR Runs";

    trigger OnRun()
    begin
        Cell.Make('BSM12F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('BSM12F', 'a');
        Cell.TakeRange(3);
        Cell.TakeNext();
        Cell.InsertRow();
        asserterror Error(Errors.OnPurpose());
        Errors.CheckTrapped('BSM12F');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadsThenRun()
    begin
        Cell.ReadOnly('BSM12F', 'b');
        Runs.Guarded('BSM12F');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('BSM12F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the cell reads A: Range(3) starts at S+0, Next gives S+3, Current is S+3; B: Current is S+3; C: Current is S+3, Next gives S+4;
    //   Z: Current is S+4; rows a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('BSM12F', 'a:range(3)=S+0;next=S+3;cur=S+3; | b:cur=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}
