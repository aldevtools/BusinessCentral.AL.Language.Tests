// BC Documentation:
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-asserterror
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: what the later tests of a test codeunit read from a number sequence when the test draws with Next only, a Commit() before each Next, and
//   then has a trapped error, a report saved as PDF, or a procedure under asserterror that does a guarded run of its own, under a test runner
//   codeunit with TestIsolation = Function ("Isol Probe Runner Function", 61300).
// Fixtures used: the helpers of SqAssertErrorRunFunction.al ("LT SQAE Cell", "LT SQAE Log", "LT SQAE Row", "LT SQAE Failing Run") and of
//   SqReportsAndDrawsFunction.al ("LT SQBR Steps", "LT SQBR Blob"); the layout reports/LtSqsfDocument.docx.
// Probe (AL Runner issue 10628). It runs by the job "BC WebService" of ci.yml, runner 61300, in a web-service session without a client, and by the
//   Windows nightly. The form of a cell is that of SqAssertErrorRunFunction.al: test A does the steps, tests B and C read the rows and Current
//   and take a Next, and test Z compares the whole log of the cell: the numbers, ' # ', the rows.
// The last letter: C = company-specific, the overloads without CompanySpecific; F = CompanySpecific = false.
//   X1C: Commit(), Next, Commit(), Next, a row, then a trapped Error.
//   X1F: As X1C.
//   X2C: Commit(), Next, Commit(), Next, Commit(), then a guarded run that inserts a row and fails.
//   X2F: As X2C.
//   R3C: Commit(), Next, Commit(), then a guarded run that saves a report and then fails.
//   R1F: Commit(), Next, Commit(), then the same report directly in the test.
//   R2C: Commit(), Next, Commit(), then the same report in a guarded run that ends well.
//   B1F: Commit(), Next, then asserterror Send, where Send commits, does a guarded run that fails, and raises its own error.
//   B2C: As B1F, after three times Commit(), Next.
//   B2BF: As B2C, with a guarded run that ends well first inside the same asserterror.
//   B3C: Twice Commit(), Next, a guarded run that ends well, then as B1F.
//   D1C: Commit(), Next, then asserterror Mail.Send: a guarded outer run traps the failure of a guarded inner run and ends well; then Send raises.
//   E1F: An earlier test under TransactionModel::AutoRollback that draws nothing; then a test draws Commit(), Next; two tests read.
//   E2C: As E1F, but the AutoRollback test works on a temporary table, and an ordinary table through a temporary record: inserts whose
//     OnInsert trigger reads the last entry number through a RecordRef, a Blob written and read back, Modify, Delete and Count. It draws
//     nothing and writes no database row.
// In E1F and E2C the tests are named A (the AutoRollback test), B (the draw), C and D (the reads); the log calls the draw a and the reads b and c.
// The report of the R cells has a dataset on a table row, a Word layout and no request page. It is saved with Report.SaveAs(Id, '',
//   ReportFormat::Pdf, OutStream, RecordRef), after the row is written and committed in the same procedure, and its OnPostReport takes a Next of a
//   second sequence. saved = what SaveAs returned; content = the stream is not empty; sidenext and sidecur are relative to that second
//   sequence's first number T.
// Values: S = the first number drawn in this run of the cell; every later number is relative to it.
// Measured by CI run 51012561923 on BC 27.5, 28.5 and 29.0, the same on all three: no draw is undone; a trapped error undoes the rows since the
//   last Commit(); the end of a test undoes all rows.
// Object ids 64801-64802 (tables), 64805 (report), 64830-64833 and 64845-64846 (helpers) and 64834-64844, 64847-64849 (the cells: in
//   the order above, E2C last).
// BC versions: 27.5, 28.5 and 29.0 by CI
table 64801 "LT SQSF Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer)
        {
        }
        field(2; Writes; Integer)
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

report 64805 "LT SQSF Document"
{
    DefaultRenderingLayout = Doc;
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Rows; "LT SQSF Row")
        {
            column(Id; Id)
            {
            }
        }
    }

    rendering
    {
        layout(Doc)
        {
            Type = Word;
            LayoutFile = './reports/LtSqsfDocument.docx';
        }
    }

    trigger OnPostReport()
    var
        Side: Codeunit "LT SQSF Side";
    begin
        Side.Draw();
    end;
}

// singleinstance-shared-on-purpose: the second sequence of an R cell. The report draws it, and the tests of the cell read it later. Each cell
// codeunit resets the entry of its own cell in its test A.
codeunit 64830 "LT SQSF Side"
{
    SingleInstance = true;

    var
        Starts: Dictionary of [Text, BigInteger];
        CellName: Text;
        Note: Text;

    procedure Make(NewCellName: Text)
    begin
        CellName := NewCellName;
        if Kind() = 'F' then begin
            if not NumberSequence.Exists(SequenceName(), false) then
                NumberSequence.Insert(SequenceName(), 500, 1, false);
        end else
            if not NumberSequence.Exists(SequenceName()) then
                NumberSequence.Insert(SequenceName(), 500, 1);
    end;

    procedure Reset(NewCellName: Text)
    begin
        CellName := NewCellName;
        Note := '';
        if Starts.Remove(CellName) then;
    end;

    procedure Draw()
    var
        Value: BigInteger;
    begin
        if Kind() = 'F' then
            Value := NumberSequence.Next(SequenceName(), false)
        else
            Value := NumberSequence.Next(SequenceName());
        if Starts.Add(CellName, Value) then;
        Note += 'sidenext=' + Relative(Value) + ';';
    end;

    // What the report noted since the last call.
    procedure Take() Result: Text
    begin
        Result := Note;
        Note := '';
    end;

    procedure Read(): Text
    begin
        if not Starts.ContainsKey(CellName) then
            exit('sidenone;');
        if Kind() = 'F' then
            exit('sidecur=' + Relative(NumberSequence.Current(SequenceName(), false)) + ';');
        exit('sidecur=' + Relative(NumberSequence.Current(SequenceName())) + ';');
    end;

    local procedure Kind(): Text
    begin
        exit(CopyStr(CellName, StrLen(CellName), 1));
    end;

    local procedure SequenceName(): Text
    begin
        exit('LTSQSF-' + CellName);
    end;

    local procedure Relative(Value: BigInteger): Text
    var
        Start: BigInteger;
    begin
        Start := Starts.Get(CellName);
        if Value >= Start then
            exit('T+' + Format(Value - Start, 0, 9));
        exit('T-' + Format(Start - Value, 0, 9));
    end;
}

// Writes the row, commits and saves the report as PDF. As a run it then fails, when its cell says so.
codeunit 64831 "LT SQSF Render"
{
    TableNo = "LT SQSF Row";

    var
        Draws: Codeunit "LT SQAE Cell";
        Fails: Boolean;
        RunFailsLbl: Label 'LT SQSF the run fails on purpose', Locked = true;

    trigger OnRun()
    begin
        Save();
        if Fails then
            Error(RunFailsLbl);
    end;

    procedure Prepare(CellName: Text; NewFails: Boolean)
    begin
        Draws.Attach(CellName);
        Fails := NewFails;
    end;

    procedure Save()
    var
        Row: Record "LT SQSF Row";
        TempBlob: Record "LT SQBR Blob" temporary;
        Side: Codeunit "LT SQSF Side";
        RecRef: RecordRef;
        Target: OutStream;
        Saved: Boolean;
    begin
        if not Row.Get(1) then begin
            Row.Id := 1;
            Row.Insert();
        end;
        Row.Writes += 1;
        Row.Modify();
        Commit();
        Row.SetRecFilter();
        RecRef.GetTable(Row);
        TempBlob.Content.CreateOutStream(Target);
        Saved := Report.SaveAs(Report::"LT SQSF Document", '', ReportFormat::Pdf, Target, RecRef);
        Draws.AddSteps(Side.Take());
        Draws.AddSteps('saved=' + Format(Saved) + ';content=' + Format(TempBlob.Content.HasValue()) + ';');
    end;

    procedure CheckFailed(CellName: Text)
    begin
        if GetLastErrorText() <> RunFailsLbl then
            Error('%1: the run failed with another error: %2', CellName, GetLastErrorText());
    end;

    procedure Steps(): Text
    begin
        exit(Draws.Steps());
    end;
}

// An ordinary procedure that commits, does a guarded run that fails, and raises an error of its own.
codeunit 64832 "LT SQSF Send"
{
    var
        SendLbl: Label 'LT SQSF the send fails on purpose', Locked = true;

    procedure Send(CellName: Text)
    var
        Row: Record "LT SQAE Row";
        FailingRun: Codeunit "LT SQAE Failing Run";
    begin
        Row.Cell := CopyStr(CellName, 1, MaxStrLen(Row.Cell));
        Row.Id := 1000;
        FailingRun.Prepare(CellName, false);
        Commit();
        if not FailingRun.Run(Row) then
            Error(SendLbl);
    end;

    procedure SendWell()
    begin
        Commit();
        if not Codeunit.Run(Codeunit::"LT SQSF Ends Well") then
            Error('the run failed: %1', GetLastErrorText());
    end;

    procedure WellThenSend(CellName: Text)
    begin
        SendWell();
        Send(CellName);
    end;

    procedure CheckSend(CellName: Text)
    begin
        if GetLastErrorText() <> SendLbl then
            Error('%1: another error: %2', CellName, GetLastErrorText());
    end;
}

codeunit 64833 "LT SQSF Ends Well"
{
    trigger OnRun()
    begin
    end;
}

// A guarded run of its own that traps the failure of a guarded run in it, and ends well.
codeunit 64845 "LT SQSF Dispatcher"
{
    var
        CellName: Text;
        Success: Boolean;

    trigger OnRun()
    var
        Row: Record "LT SQAE Row";
        FailingRun: Codeunit "LT SQAE Failing Run";
    begin
        Row.Cell := CopyStr(CellName, 1, MaxStrLen(Row.Cell));
        Row.Id := 1000;
        FailingRun.Prepare(CellName, false);
        Commit();
        Success := FailingRun.Run(Row);
        Commit();
    end;

    procedure Prepare(NewCellName: Text)
    begin
        CellName := NewCellName;
    end;

    procedure GetSuccess(): Boolean
    begin
        exit(Success);
    end;
}

// An ordinary procedure: it commits, runs the dispatcher guarded, and raises an error of its own when the inner run failed.
codeunit 64846 "LT SQSF Mail"
{
    var
        MailLbl: Label 'LT SQSF the mail was not sent, on purpose', Locked = true;

    procedure Send(CellName: Text)
    var
        Dispatcher: Codeunit "LT SQSF Dispatcher";
    begin
        Dispatcher.Prepare(CellName);
        Commit();
        if not Dispatcher.Run() then
            Error('%1: the outer run failed: %2', CellName, GetLastErrorText());
        if not Dispatcher.GetSuccess() then
            Error(MailLbl);
    end;

    procedure CheckSend(CellName: Text)
    begin
        if GetLastErrorText() <> MailLbl then
            Error('%1: another error: %2', CellName, GetLastErrorText());
    end;
}

// Commit(), Next, Commit(), Next, a row, then a trapped Error.
codeunit 64834 "LT SQSF X1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQBR Steps";

    trigger OnRun()
    begin
        Cell.Make('X1C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('X1C', 'a');
        Commit();
        Cell.TakeNext();
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        asserterror Steps.Trap();
        Steps.CheckTrapped('X1C');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('X1C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('X1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Next gives S+0, Next gives S+1, Current is S+1; b: Current is S+1, Next gives S+2; c: Current is
    //   S+2, Next gives S+3; z: Current is S+3; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('X1C', 'a:next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3; # a=0 b=0 c=0 z=0');
    end;
}

// As X1C.
codeunit 64835 "LT SQSF X1 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQBR Steps";

    trigger OnRun()
    begin
        Cell.Make('X1F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('X1F', 'a');
        Commit();
        Cell.TakeNext();
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        asserterror Steps.Trap();
        Steps.CheckTrapped('X1F');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('X1F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('X1F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Next gives S+0, Next gives S+1, Current is S+1; b: Current is S+1, Next gives S+2; c: Current is
    //   S+2, Next gives S+3; z: Current is S+3; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('X1F', 'a:next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3; # a=0 b=0 c=0 z=0');
    end;
}

// Commit(), Next, Commit(), Next, Commit(), then a guarded run that inserts a row and fails.
codeunit 64836 "LT SQSF X2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQBR Steps";

    trigger OnRun()
    begin
        Cell.Make('X2C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('X2C', 'a');
        Commit();
        Cell.TakeNext();
        Commit();
        Cell.TakeNext();
        Commit();
        Steps.FailGuarded('X2C');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('X2C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('X2C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Next gives S+0, Next gives S+1, Current is S+1; b: Current is S+1, Next gives S+2; c: Current is
    //   S+2, Next gives S+3; z: Current is S+3; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('X2C', 'a:next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3; # a=0 b=0 c=0 z=0');
    end;
}

// As X2C.
codeunit 64837 "LT SQSF X2 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Steps: Codeunit "LT SQBR Steps";

    trigger OnRun()
    begin
        Cell.Make('X2F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('X2F', 'a');
        Commit();
        Cell.TakeNext();
        Commit();
        Cell.TakeNext();
        Commit();
        Steps.FailGuarded('X2F');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('X2F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('X2F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Next gives S+0, Next gives S+1, Current is S+1; b: Current is S+1, Next gives S+2; c: Current is
    //   S+2, Next gives S+3; z: Current is S+3; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('X2F', 'a:next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3; # a=0 b=0 c=0 z=0');
    end;
}

// Commit(), Next, Commit(), then a guarded run that saves a report and then fails.
codeunit 64838 "LT SQSF R3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Render: Codeunit "LT SQSF Render";
        Side: Codeunit "LT SQSF Side";

    trigger OnRun()
    begin
        Side.Make('R3C');
        Cell.Make('R3C');
    end;

    [Test]
    procedure A_Draw()
    var
        Row: Record "LT SQSF Row";
    begin
        Cell.Open('R3C', 'a');
        Side.Reset('R3C');
        Commit();
        Cell.TakeNext();
        Commit();
        Render.Prepare('R3C', true);
        if Render.Run(Row) then
            Error('R3C: the run did not fail');
        Render.CheckFailed('R3C');
        Cell.AddSteps(Render.Steps());
        Cell.AddSteps(Side.Read());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.OpenAndRead('R3C', 'b');
        Cell.AddSteps(Side.Read());
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('R3C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Next gives S+0, the report's Next of the second sequence gives T+0, SaveAs returns true, the saved
    //   stream is not empty, the second sequence's Current is T+0, Current is S+0; b: Current is S+0, the second sequence's Current is T+0,
    //   Next gives S+1, Current is S+1; c: Current is S+1, Next gives S+2; z: Current is S+2; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('R3C', 'a:next=S+0;sidenext=T+0;saved=Yes;content=Yes;sidecur=T+0;cur=S+0;' +
            ' | b:cur=S+0;sidecur=T+0;next=S+1;cur=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=0 b=0 c=0 z=0');
    end;
}

// Commit(), Next, Commit(), then the same report directly in the test.
codeunit 64839 "LT SQSF R1 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Render: Codeunit "LT SQSF Render";
        Side: Codeunit "LT SQSF Side";

    trigger OnRun()
    begin
        Side.Make('R1F');
        Cell.Make('R1F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('R1F', 'a');
        Side.Reset('R1F');
        Commit();
        Cell.TakeNext();
        Commit();
        Render.Prepare('R1F', false);
        Render.Save();
        Cell.AddSteps(Render.Steps());
        Cell.AddSteps(Side.Read());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.OpenAndRead('R1F', 'b');
        Cell.AddSteps(Side.Read());
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('R1F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Next gives S+0, the report's Next of the second sequence gives T+0, SaveAs returns true, the saved
    //   stream is not empty, the second sequence's Current is T+0, Current is S+0; b: Current is S+0, the second sequence's Current is T+0,
    //   Next gives S+1, Current is S+1; c: Current is S+1, Next gives S+2; z: Current is S+2; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('R1F', 'a:next=S+0;sidenext=T+0;saved=Yes;content=Yes;sidecur=T+0;cur=S+0;' +
            ' | b:cur=S+0;sidecur=T+0;next=S+1;cur=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=0 b=0 c=0 z=0');
    end;
}

// Commit(), Next, Commit(), then the same report in a guarded run that ends well.
codeunit 64840 "LT SQSF R2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Render: Codeunit "LT SQSF Render";
        Side: Codeunit "LT SQSF Side";

    trigger OnRun()
    begin
        Side.Make('R2C');
        Cell.Make('R2C');
    end;

    [Test]
    procedure A_Draw()
    var
        Row: Record "LT SQSF Row";
    begin
        Cell.Open('R2C', 'a');
        Side.Reset('R2C');
        Commit();
        Cell.TakeNext();
        Commit();
        Render.Prepare('R2C', false);
        if not Render.Run(Row) then
            Error('R2C: the run failed: %1', GetLastErrorText());
        Cell.AddSteps(Render.Steps());
        Cell.AddSteps(Side.Read());
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.OpenAndRead('R2C', 'b');
        Cell.AddSteps(Side.Read());
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('R2C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Next gives S+0, the report's Next of the second sequence gives T+0, SaveAs returns true, the saved
    //   stream is not empty, the second sequence's Current is T+0, Current is S+0; b: Current is S+0, the second sequence's Current is T+0,
    //   Next gives S+1, Current is S+1; c: Current is S+1, Next gives S+2; z: Current is S+2; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('R2C', 'a:next=S+0;sidenext=T+0;saved=Yes;content=Yes;sidecur=T+0;cur=S+0;' +
            ' | b:cur=S+0;sidecur=T+0;next=S+1;cur=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=0 b=0 c=0 z=0');
    end;
}

// Commit(), Next, then asserterror Send, where Send commits, does a guarded run that fails, and raises its own error.
codeunit 64841 "LT SQSF B1 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Send: Codeunit "LT SQSF Send";

    trigger OnRun()
    begin
        Cell.Make('B1F');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('B1F', 'a');
        Commit();
        Cell.TakeNext();
        asserterror Send.Send('B1F');
        Send.CheckSend('B1F');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('B1F', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('B1F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Next gives S+0, Current is S+0; b: Current is S+0, Next gives S+1; c: Current is S+1, Next gives
    //   S+2; z: Current is S+2; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('B1F', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=0 b=0 c=0 z=0');
    end;
}

// As B1F, after three times Commit(), Next.
codeunit 64842 "LT SQSF B2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Send: Codeunit "LT SQSF Send";

    trigger OnRun()
    begin
        Cell.Make('B2C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('B2C', 'a');
        Commit();
        Cell.TakeNext();
        Commit();
        Cell.TakeNext();
        Commit();
        Cell.TakeNext();
        asserterror Send.Send('B2C');
        Send.CheckSend('B2C');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('B2C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('B2C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Next gives S+0, Next gives S+1, Next gives S+2, Current is S+2; b: Current is S+2, Next gives S+3;
    //   c: Current is S+3, Next gives S+4; z: Current is S+4; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('B2C', 'a:next=S+0;next=S+1;next=S+2;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// As B2C, with a guarded run that ends well first inside the same asserterror.
codeunit 64843 "LT SQSF B2B F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Send: Codeunit "LT SQSF Send";

    trigger OnRun()
    begin
        Cell.Make('B2BF');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('B2BF', 'a');
        Commit();
        Cell.TakeNext();
        Commit();
        Cell.TakeNext();
        Commit();
        Cell.TakeNext();
        asserterror Send.WellThenSend('B2BF');
        Send.CheckSend('B2BF');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('B2BF', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('B2BF', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Next gives S+0, Next gives S+1, Next gives S+2, Current is S+2; b: Current is S+2, Next gives S+3;
    //   c: Current is S+3, Next gives S+4; z: Current is S+4; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('B2BF', 'a:next=S+0;next=S+1;next=S+2;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=0 b=0 c=0 z=0');
    end;
}

// Twice Commit(), Next, a guarded run that ends well, then as B1F.
codeunit 64844 "LT SQSF B3 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Send: Codeunit "LT SQSF Send";

    trigger OnRun()
    begin
        Cell.Make('B3C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('B3C', 'a');
        Commit();
        Cell.TakeNext();
        Commit();
        Cell.TakeNext();
        Send.SendWell();
        asserterror Send.Send('B3C');
        Send.CheckSend('B3C');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('B3C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('B3C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Next gives S+0, Next gives S+1, Current is S+1; b: Current is S+1, Next gives S+2; c: Current is
    //   S+2, Next gives S+3; z: Current is S+3; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('B3C', 'a:next=S+0;next=S+1;cur=S+1; | b:cur=S+1;next=S+2; | c:cur=S+2;next=S+3; | z:cur=S+3; # a=0 b=0 c=0 z=0');
    end;
}

// Commit(), Next, then asserterror Mail.Send: a guarded outer run traps the failure of a guarded inner run and ends well; then Send raises.
codeunit 64847 "LT SQSF D1 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";
        Mail: Codeunit "LT SQSF Mail";

    trigger OnRun()
    begin
        Cell.Make('D1C');
    end;

    [Test]
    procedure A_Draw()
    begin
        Cell.Open('D1C', 'a');
        Commit();
        Cell.TakeNext();
        asserterror Mail.Send('D1C');
        Mail.CheckSend('D1C');
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('D1C', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('D1C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Next gives S+0, Current is S+0; b: Current is S+0, Next gives S+1; c: Current is S+1, Next gives
    //   S+2; z: Current is S+2; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('D1C', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=0 b=0 c=0 z=0');
    end;
}

// An earlier test under TransactionModel::AutoRollback that draws nothing; then a test draws Commit(), Next; two tests read.
codeunit 64848 "LT SQSF E1 F"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";

    trigger OnRun()
    begin
        Cell.Make('E1F');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure A_AutoRollbackDrawsNothing()
    begin
    end;

    [Test]
    procedure B_Draw()
    begin
        Cell.Open('E1F', 'a');
        Commit();
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('E1F', 'b');
    end;

    [Test]
    procedure D_ReadAndNext()
    begin
        Cell.ReadThenNext('E1F', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Next gives S+0, Current is S+0; b: Current is S+0, Next gives S+1; c: Current is S+1, Next gives
    //   S+2; z: Current is S+2; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('E1F', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=0 b=0 c=0 z=0');
    end;
}

// The temporary table of E2C: OnInsert numbers a row after the last one.
table 64802 "LT SQSF Entry"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;

    fields
    {
        field(1; "Entry No."; Integer)
        {
        }
        field(2; Content; Blob)
        {
        }
        field(3; Changes; Integer)
        {
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
    }

    trigger OnInsert()
    var
        Last: RecordRef;
        LastNo: Integer;
    begin
        Last.GetTable(Rec);
        if Last.FindLast() then
            LastNo := Last.Field(1).Value();
        "Entry No." := LastNo + 1;
    end;
}

// An earlier test under TransactionModel::AutoRollback that works on a temporary table and draws nothing; then as E1F.
codeunit 64849 "LT SQSF E2 C"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQAE Cell";

    trigger OnRun()
    begin
        Cell.Make('E2C');
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoRollback)]
    procedure A_AutoRollbackOnTemporaryRows()
    var
        Entry: Record "LT SQSF Entry" temporary;
        Row: Record "LT SQSF Row" temporary;
        Target: OutStream;
        Source: InStream;
        Content: Text;
    begin
        Entry.Init();
        Entry.Insert(true);
        Entry.Init();
        Entry."Entry No." := 0;
        Entry.Insert(true);

        Entry.Get(1);
        Entry.Content.CreateOutStream(Target);
        Target.WriteText('temporary');
        Entry.Changes := 1;
        Entry.Modify(false);

        Entry.Get(1);
        Entry.CalcFields(Content);
        Entry.Content.CreateInStream(Source);
        Source.ReadText(Content);
        if (Content <> 'temporary') or (Entry.Changes <> 1) then
            Error('E2C: the row reads "%1", %2', Content, Entry.Changes);

        Entry.Get(2);
        Entry.Delete();
        if Entry.Count() <> 1 then
            Error('E2C: %1 rows are left', Entry.Count());

        Row.Id := 1;
        Row.Insert(true);
        Row.Writes := 1;
        Row.Modify();
        Row.Delete();
        if not Row.IsEmpty() then
            Error('E2C: the temporary record of "LT SQSF Row" is not empty');
    end;

    [Test]
    procedure B_Draw()
    begin
        Cell.Open('E2C', 'a');
        Commit();
        Cell.TakeNext();
        Cell.CloseDraw();
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('E2C', 'b');
    end;

    [Test]
    procedure D_ReadAndNext()
    begin
        Cell.ReadThenNext('E2C', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: the log of the cell reads a: Next gives S+0, Current is S+0; b: Current is S+0, Next gives S+1; c: Current is S+1, Next gives
    //   S+2; z: Current is S+2; rows left a=0 b=0 c=0 z=0.
    begin
        Cell.VerifyCell('E2C', 'a:next=S+0;cur=S+0; | b:cur=S+0;next=S+1; | c:cur=S+1;next=S+2; | z:cur=S+2; # a=0 b=0 c=0 z=0');
    end;
}
