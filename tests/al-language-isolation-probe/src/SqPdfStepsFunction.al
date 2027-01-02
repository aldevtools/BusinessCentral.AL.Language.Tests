// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: what the later tests of a test codeunit read from a number sequence that was there before the tests, after a report saved as Pdf whose own code
//   commits, runs a codeunit, traps an error or saves another report, under a test runner codeunit with TestIsolation = Function ("Isol Probe Runner
//   Function", 61300).
// Fixtures used: the helpers of SqCodeunitRunFunction.al ("LT SQPR Cell"), of SqReportStepsFunction.al ("LT SQRP State"), of SqTrappedErrorFunction.al
//   ("LT SQTE Errors") and of SqReportsAndDrawsFunction.al ("LT SQBR Blob"); the layout reports/LtSqpdDocument.docx; the helpers below.
// Probe (AL Runner issue 10628). It runs by the job "BC WebService" of ci.yml, runner 61300, in a web-service session without a client.
//   SqReportStepsFunction.al measures such steps in a report that is run or saved as Xml; SqSendFormsFunction.al has a report saved as Pdf without them.
// The form of a cell and the names of the values are those of SqCodeunitRunFunction.al. Test A draws, saves the report, draws again and inserts a row; the
//   report takes a Next and then does its step. Tests B and C each read the rows and Current, then take a Next and insert a row, and Z compares the whole
//   log of the cell. Every sequence is company-specific.
// Cells: the letter D = saved as Pdf, E = saved as Xml, the contrast; the digit is the step of the report; the last letter says how test A draws.
//   0 no step of its own (D only). 1 a Commit(). 2 a guarded Codeunit.Run that ends well. 3 a guarded Codeunit.Run that fails. 4 a second report, saved
//     as Xml.
//   N = Next. R = Range(3). M = a Commit() before each Next.
// Values: S = the first number drawn in this run of the cell; every later number is relative to it.
// Expected: no number is undone, also none that the report took, and the end of every test takes its rows back. Measured so on BC 28.4 (W1, on Linux) for
//   every cell, with the same steps in an app of its own. The CI run of this file measures BC 27.5, 28.5 and 29.0.
// Not in this file: a report with a request page or an RDLC layout; SaveAs as Word or Excel; a page (datatypes/numbersequence/data-type/
//   SeqPageOperationFunction.al of the main corpus app: a web-service session opens no page).
// Object ids: reports 55888-55889, codeunits 55888-55891 (helpers) and 55819-55829, 55856-55869, 55892-55893 (the cells, in the order above).
// BC versions: 27.5, 28.5 and 29.0 by CI

// singleinstance-shared-on-purpose: a report has no parameter for its step, so the test names it here just before it saves the report.
codeunit 55888 "LT SQPD Step"
{
    SingleInstance = true;

    var
        StepName: Text;

    procedure Set(NewStepName: Text)
    begin
        StepName := NewStepName;
    end;

    procedure Take()
    var
        Save: Codeunit "LT SQPD Save";
        Errors: Codeunit "LT SQTE Errors";
    begin
        case StepName of
            'commit':
                Commit();
            'run':
                if not Codeunit.Run(Codeunit::"LT SQPD Good Run") then
                    Error('the run failed: %1', GetLastErrorText());
            'trap':
                begin
                    if Codeunit.Run(Codeunit::"LT SQPD Bad Run") then
                        Error('the run did not fail');
                    Errors.CheckTrapped('LT SQPD');
                end;
            'report':
                Save.InnerAsXml();
        end;
    end;
}

codeunit 55889 "LT SQPD Good Run"
{
    trigger OnRun()
    begin
    end;
}

codeunit 55890 "LT SQPD Bad Run"
{
    trigger OnRun()
    var
        Errors: Codeunit "LT SQTE Errors";
    begin
        Error(Errors.OnPurpose());
    end;
}

codeunit 55891 "LT SQPD Save"
{
    // What the report drew is added to the line of test A.
    procedure AsPdf(CellName: Text; StepName: Text; var Cell: Codeunit "LT SQPR Cell")
    var
        TempBlob: Record "LT SQBR Blob" temporary;
        Target: OutStream;
    begin
        Prepare(CellName, StepName);
        TempBlob.Content.CreateOutStream(Target);
        CheckSaved(Report.SaveAs(Report::"LT SQPD Document", '', ReportFormat::Pdf, Target), TempBlob);
        Finish(Cell);
    end;

    procedure AsXml(CellName: Text; StepName: Text; var Cell: Codeunit "LT SQPR Cell")
    var
        TempBlob: Record "LT SQBR Blob" temporary;
        Target: OutStream;
    begin
        Prepare(CellName, StepName);
        TempBlob.Content.CreateOutStream(Target);
        CheckSaved(Report.SaveAs(Report::"LT SQPD Document", '', ReportFormat::Xml, Target), TempBlob);
        Finish(Cell);
    end;

    procedure InnerAsXml()
    var
        TempBlob: Record "LT SQBR Blob" temporary;
        Target: OutStream;
    begin
        TempBlob.Content.CreateOutStream(Target);
        CheckSaved(Report.SaveAs(Report::"LT SQPD Inner", '', ReportFormat::Xml, Target), TempBlob);
    end;

    local procedure Prepare(CellName: Text; StepName: Text)
    var
        State: Codeunit "LT SQRP State";
        Step: Codeunit "LT SQPD Step";
    begin
        State.StartCell(CellName);
        Step.Set(StepName);
    end;

    local procedure CheckSaved(Saved: Boolean; var TempBlob: Record "LT SQBR Blob" temporary)
    begin
        if not Saved then
            Error('the report was not saved: %1', GetLastErrorText());
        if not TempBlob.Content.HasValue() then
            Error('the saved report is empty');
    end;

    local procedure Finish(var Cell: Codeunit "LT SQPR Cell")
    var
        State: Codeunit "LT SQRP State";
    begin
        Cell.AddSteps(State.Take());
    end;
}

report 55888 "LT SQPD Document"
{
    DefaultRenderingLayout = Doc;
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Rows; Integer)
        {
            DataItemTableView = where(Number = const(1));

            column(Number; Number)
            {
            }

            trigger OnAfterGetRecord()
            var
                State: Codeunit "LT SQRP State";
                Step: Codeunit "LT SQPD Step";
            begin
                State.Draw();
                Step.Take();
            end;
        }
    }

    rendering
    {
        layout(Doc)
        {
            Type = Word;
            LayoutFile = './reports/LtSqpdDocument.docx';
        }
    }
}

report 55889 "LT SQPD Inner"
{
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Rows; Integer)
        {
            DataItemTableView = where(Number = const(1));

            column(Number; Number)
            {
            }
        }
    }
}

// D0N: Next; the report saved as Pdf takes a Next and does no step of its own; Next.
codeunit 55819 "LT SQPD D0N"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('PD0NC');
    end;

    [Test]
    procedure A_DrawAndReport()
    var
        Save: Codeunit "LT SQPD Save";
    begin
        Cell.Open('PD0NC', 'a');
        Cell.TakeNext();
        Save.AsPdf('PD0NC', '', Cell);
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('PD0NC', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('PD0NC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: no number is undone by the end of a test, also not the one that the report took, and each test end takes its rows back.
    begin
        Cell.VerifyCell('PD0NC', 'a:next=S+0;next=S+1;next=S+2;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

// D0R: Range(3); the report saved as Pdf takes a Next and does no step of its own; Range(3).
codeunit 55820 "LT SQPD D0R"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('PD0RC');
    end;

    [Test]
    procedure A_DrawAndReport()
    var
        Save: Codeunit "LT SQPD Save";
    begin
        Cell.Open('PD0RC', 'a');
        Cell.TakeRange(3);
        Save.AsPdf('PD0RC', '', Cell);
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('PD0RC', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('PD0RC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: no number is undone by the end of a test, also not the one that the report took, and each test end takes its rows back.
    begin
        Cell.VerifyCell('PD0RC', 'a:range(3)=S+0;next=S+3;range(3)=S+4;cur=S+6; | b:cur=S+6;next=S+7; | c:cur=S+7;next=S+8; | z:cur=S+8; # a=1 b=0 c=0 z=0');
    end;
}

// D0M: Commit(), then Next; the report saved as Pdf takes a Next and does no step of its own; Commit(), then Next.
codeunit 55821 "LT SQPD D0M"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('PD0MC');
    end;

    [Test]
    procedure A_DrawAndReport()
    var
        Save: Codeunit "LT SQPD Save";
    begin
        Cell.Open('PD0MC', 'a');
        Commit();
        Cell.TakeNext();
        Save.AsPdf('PD0MC', '', Cell);
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('PD0MC', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('PD0MC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: no number is undone by the end of a test, also not the one that the report took, and each test end takes its rows back.
    begin
        Cell.VerifyCell('PD0MC', 'a:next=S+0;next=S+1;next=S+2;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

// D1N: Next; the report saved as Pdf takes a Next and does a Commit(); Next.
codeunit 55822 "LT SQPD D1N"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('PD1NC');
    end;

    [Test]
    procedure A_DrawAndReport()
    var
        Save: Codeunit "LT SQPD Save";
    begin
        Cell.Open('PD1NC', 'a');
        Cell.TakeNext();
        Save.AsPdf('PD1NC', 'commit', Cell);
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('PD1NC', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('PD1NC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: no number is undone by the end of a test, also not the one that the report took, and each test end takes its rows back.
    begin
        Cell.VerifyCell('PD1NC', 'a:next=S+0;next=S+1;next=S+2;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

// D1R: Range(3); the report saved as Pdf takes a Next and does a Commit(); Range(3).
codeunit 55823 "LT SQPD D1R"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('PD1RC');
    end;

    [Test]
    procedure A_DrawAndReport()
    var
        Save: Codeunit "LT SQPD Save";
    begin
        Cell.Open('PD1RC', 'a');
        Cell.TakeRange(3);
        Save.AsPdf('PD1RC', 'commit', Cell);
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('PD1RC', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('PD1RC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: no number is undone by the end of a test, also not the one that the report took, and each test end takes its rows back.
    begin
        Cell.VerifyCell('PD1RC', 'a:range(3)=S+0;next=S+3;range(3)=S+4;cur=S+6; | b:cur=S+6;next=S+7; | c:cur=S+7;next=S+8; | z:cur=S+8; # a=1 b=0 c=0 z=0');
    end;
}

// D1M: Commit(), then Next; the report saved as Pdf takes a Next and does a Commit(); Commit(), then Next.
codeunit 55824 "LT SQPD D1M"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('PD1MC');
    end;

    [Test]
    procedure A_DrawAndReport()
    var
        Save: Codeunit "LT SQPD Save";
    begin
        Cell.Open('PD1MC', 'a');
        Commit();
        Cell.TakeNext();
        Save.AsPdf('PD1MC', 'commit', Cell);
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('PD1MC', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('PD1MC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: no number is undone by the end of a test, also not the one that the report took, and each test end takes its rows back.
    begin
        Cell.VerifyCell('PD1MC', 'a:next=S+0;next=S+1;next=S+2;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

// D2N: Next; the report saved as Pdf takes a Next and does a guarded Codeunit.Run that ends well; Next.
codeunit 55825 "LT SQPD D2N"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('PD2NC');
    end;

    [Test]
    procedure A_DrawAndReport()
    var
        Save: Codeunit "LT SQPD Save";
    begin
        Cell.Open('PD2NC', 'a');
        Cell.TakeNext();
        Save.AsPdf('PD2NC', 'run', Cell);
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('PD2NC', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('PD2NC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: no number is undone by the end of a test, also not the one that the report took, and each test end takes its rows back.
    begin
        Cell.VerifyCell('PD2NC', 'a:next=S+0;next=S+1;next=S+2;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

// D2R: Range(3); the report saved as Pdf takes a Next and does a guarded Codeunit.Run that ends well; Range(3).
codeunit 55826 "LT SQPD D2R"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('PD2RC');
    end;

    [Test]
    procedure A_DrawAndReport()
    var
        Save: Codeunit "LT SQPD Save";
    begin
        Cell.Open('PD2RC', 'a');
        Cell.TakeRange(3);
        Save.AsPdf('PD2RC', 'run', Cell);
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('PD2RC', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('PD2RC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: no number is undone by the end of a test, also not the one that the report took, and each test end takes its rows back.
    begin
        Cell.VerifyCell('PD2RC', 'a:range(3)=S+0;next=S+3;range(3)=S+4;cur=S+6; | b:cur=S+6;next=S+7; | c:cur=S+7;next=S+8; | z:cur=S+8; # a=1 b=0 c=0 z=0');
    end;
}

// D2M: Commit(), then Next; the report saved as Pdf takes a Next and does a guarded Codeunit.Run that ends well; Commit(), then Next.
codeunit 55827 "LT SQPD D2M"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('PD2MC');
    end;

    [Test]
    procedure A_DrawAndReport()
    var
        Save: Codeunit "LT SQPD Save";
    begin
        Cell.Open('PD2MC', 'a');
        Commit();
        Cell.TakeNext();
        Save.AsPdf('PD2MC', 'run', Cell);
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('PD2MC', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('PD2MC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: no number is undone by the end of a test, also not the one that the report took, and each test end takes its rows back.
    begin
        Cell.VerifyCell('PD2MC', 'a:next=S+0;next=S+1;next=S+2;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

// D3N: Next; the report saved as Pdf takes a Next and does a guarded Codeunit.Run that fails; Next.
codeunit 55828 "LT SQPD D3N"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('PD3NC');
    end;

    [Test]
    procedure A_DrawAndReport()
    var
        Save: Codeunit "LT SQPD Save";
    begin
        Cell.Open('PD3NC', 'a');
        Cell.TakeNext();
        Save.AsPdf('PD3NC', 'trap', Cell);
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('PD3NC', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('PD3NC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: no number is undone by the end of a test, also not the one that the report took, and each test end takes its rows back.
    begin
        Cell.VerifyCell('PD3NC', 'a:next=S+0;next=S+1;next=S+2;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

// D3R: Range(3); the report saved as Pdf takes a Next and does a guarded Codeunit.Run that fails; Range(3).
codeunit 55829 "LT SQPD D3R"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('PD3RC');
    end;

    [Test]
    procedure A_DrawAndReport()
    var
        Save: Codeunit "LT SQPD Save";
    begin
        Cell.Open('PD3RC', 'a');
        Cell.TakeRange(3);
        Save.AsPdf('PD3RC', 'trap', Cell);
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('PD3RC', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('PD3RC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: no number is undone by the end of a test, also not the one that the report took, and each test end takes its rows back.
    begin
        Cell.VerifyCell('PD3RC', 'a:range(3)=S+0;next=S+3;range(3)=S+4;cur=S+6; | b:cur=S+6;next=S+7; | c:cur=S+7;next=S+8; | z:cur=S+8; # a=1 b=0 c=0 z=0');
    end;
}

// D3M: Commit(), then Next; the report saved as Pdf takes a Next and does a guarded Codeunit.Run that fails; Commit(), then Next.
codeunit 55856 "LT SQPD D3M"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('PD3MC');
    end;

    [Test]
    procedure A_DrawAndReport()
    var
        Save: Codeunit "LT SQPD Save";
    begin
        Cell.Open('PD3MC', 'a');
        Commit();
        Cell.TakeNext();
        Save.AsPdf('PD3MC', 'trap', Cell);
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('PD3MC', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('PD3MC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: no number is undone by the end of a test, also not the one that the report took, and each test end takes its rows back.
    begin
        Cell.VerifyCell('PD3MC', 'a:next=S+0;next=S+1;next=S+2;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

// D4N: Next; the report saved as Pdf takes a Next and does a second report, saved as Xml; Next.
codeunit 55857 "LT SQPD D4N"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('PD4NC');
    end;

    [Test]
    procedure A_DrawAndReport()
    var
        Save: Codeunit "LT SQPD Save";
    begin
        Cell.Open('PD4NC', 'a');
        Cell.TakeNext();
        Save.AsPdf('PD4NC', 'report', Cell);
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('PD4NC', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('PD4NC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: no number is undone by the end of a test, also not the one that the report took, and each test end takes its rows back.
    begin
        Cell.VerifyCell('PD4NC', 'a:next=S+0;next=S+1;next=S+2;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

// D4R: Range(3); the report saved as Pdf takes a Next and does a second report, saved as Xml; Range(3).
codeunit 55858 "LT SQPD D4R"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('PD4RC');
    end;

    [Test]
    procedure A_DrawAndReport()
    var
        Save: Codeunit "LT SQPD Save";
    begin
        Cell.Open('PD4RC', 'a');
        Cell.TakeRange(3);
        Save.AsPdf('PD4RC', 'report', Cell);
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('PD4RC', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('PD4RC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: no number is undone by the end of a test, also not the one that the report took, and each test end takes its rows back.
    begin
        Cell.VerifyCell('PD4RC', 'a:range(3)=S+0;next=S+3;range(3)=S+4;cur=S+6; | b:cur=S+6;next=S+7; | c:cur=S+7;next=S+8; | z:cur=S+8; # a=1 b=0 c=0 z=0');
    end;
}

// D4M: Commit(), then Next; the report saved as Pdf takes a Next and does a second report, saved as Xml; Commit(), then Next.
codeunit 55859 "LT SQPD D4M"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('PD4MC');
    end;

    [Test]
    procedure A_DrawAndReport()
    var
        Save: Codeunit "LT SQPD Save";
    begin
        Cell.Open('PD4MC', 'a');
        Commit();
        Cell.TakeNext();
        Save.AsPdf('PD4MC', 'report', Cell);
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('PD4MC', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('PD4MC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: no number is undone by the end of a test, also not the one that the report took, and each test end takes its rows back.
    begin
        Cell.VerifyCell('PD4MC', 'a:next=S+0;next=S+1;next=S+2;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

// E1N: Next; the report saved as Xml takes a Next and does a Commit(); Next.
codeunit 55860 "LT SQPD E1N"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('PE1NC');
    end;

    [Test]
    procedure A_DrawAndReport()
    var
        Save: Codeunit "LT SQPD Save";
    begin
        Cell.Open('PE1NC', 'a');
        Cell.TakeNext();
        Save.AsXml('PE1NC', 'commit', Cell);
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('PE1NC', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('PE1NC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: no number is undone by the end of a test, also not the one that the report took, and each test end takes its rows back.
    begin
        Cell.VerifyCell('PE1NC', 'a:next=S+0;next=S+1;next=S+2;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

// E1R: Range(3); the report saved as Xml takes a Next and does a Commit(); Range(3).
codeunit 55861 "LT SQPD E1R"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('PE1RC');
    end;

    [Test]
    procedure A_DrawAndReport()
    var
        Save: Codeunit "LT SQPD Save";
    begin
        Cell.Open('PE1RC', 'a');
        Cell.TakeRange(3);
        Save.AsXml('PE1RC', 'commit', Cell);
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('PE1RC', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('PE1RC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: no number is undone by the end of a test, also not the one that the report took, and each test end takes its rows back.
    begin
        Cell.VerifyCell('PE1RC', 'a:range(3)=S+0;next=S+3;range(3)=S+4;cur=S+6; | b:cur=S+6;next=S+7; | c:cur=S+7;next=S+8; | z:cur=S+8; # a=1 b=0 c=0 z=0');
    end;
}

// E1M: Commit(), then Next; the report saved as Xml takes a Next and does a Commit(); Commit(), then Next.
codeunit 55862 "LT SQPD E1M"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('PE1MC');
    end;

    [Test]
    procedure A_DrawAndReport()
    var
        Save: Codeunit "LT SQPD Save";
    begin
        Cell.Open('PE1MC', 'a');
        Commit();
        Cell.TakeNext();
        Save.AsXml('PE1MC', 'commit', Cell);
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('PE1MC', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('PE1MC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: no number is undone by the end of a test, also not the one that the report took, and each test end takes its rows back.
    begin
        Cell.VerifyCell('PE1MC', 'a:next=S+0;next=S+1;next=S+2;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

// E2N: Next; the report saved as Xml takes a Next and does a guarded Codeunit.Run that ends well; Next.
codeunit 55863 "LT SQPD E2N"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('PE2NC');
    end;

    [Test]
    procedure A_DrawAndReport()
    var
        Save: Codeunit "LT SQPD Save";
    begin
        Cell.Open('PE2NC', 'a');
        Cell.TakeNext();
        Save.AsXml('PE2NC', 'run', Cell);
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('PE2NC', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('PE2NC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: no number is undone by the end of a test, also not the one that the report took, and each test end takes its rows back.
    begin
        Cell.VerifyCell('PE2NC', 'a:next=S+0;next=S+1;next=S+2;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

// E2R: Range(3); the report saved as Xml takes a Next and does a guarded Codeunit.Run that ends well; Range(3).
codeunit 55864 "LT SQPD E2R"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('PE2RC');
    end;

    [Test]
    procedure A_DrawAndReport()
    var
        Save: Codeunit "LT SQPD Save";
    begin
        Cell.Open('PE2RC', 'a');
        Cell.TakeRange(3);
        Save.AsXml('PE2RC', 'run', Cell);
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('PE2RC', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('PE2RC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: no number is undone by the end of a test, also not the one that the report took, and each test end takes its rows back.
    begin
        Cell.VerifyCell('PE2RC', 'a:range(3)=S+0;next=S+3;range(3)=S+4;cur=S+6; | b:cur=S+6;next=S+7; | c:cur=S+7;next=S+8; | z:cur=S+8; # a=1 b=0 c=0 z=0');
    end;
}

// E2M: Commit(), then Next; the report saved as Xml takes a Next and does a guarded Codeunit.Run that ends well; Commit(), then Next.
codeunit 55865 "LT SQPD E2M"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('PE2MC');
    end;

    [Test]
    procedure A_DrawAndReport()
    var
        Save: Codeunit "LT SQPD Save";
    begin
        Cell.Open('PE2MC', 'a');
        Commit();
        Cell.TakeNext();
        Save.AsXml('PE2MC', 'run', Cell);
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('PE2MC', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('PE2MC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: no number is undone by the end of a test, also not the one that the report took, and each test end takes its rows back.
    begin
        Cell.VerifyCell('PE2MC', 'a:next=S+0;next=S+1;next=S+2;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

// E3N: Next; the report saved as Xml takes a Next and does a guarded Codeunit.Run that fails; Next.
codeunit 55866 "LT SQPD E3N"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('PE3NC');
    end;

    [Test]
    procedure A_DrawAndReport()
    var
        Save: Codeunit "LT SQPD Save";
    begin
        Cell.Open('PE3NC', 'a');
        Cell.TakeNext();
        Save.AsXml('PE3NC', 'trap', Cell);
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('PE3NC', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('PE3NC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: no number is undone by the end of a test, also not the one that the report took, and each test end takes its rows back.
    begin
        Cell.VerifyCell('PE3NC', 'a:next=S+0;next=S+1;next=S+2;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

// E3R: Range(3); the report saved as Xml takes a Next and does a guarded Codeunit.Run that fails; Range(3).
codeunit 55867 "LT SQPD E3R"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('PE3RC');
    end;

    [Test]
    procedure A_DrawAndReport()
    var
        Save: Codeunit "LT SQPD Save";
    begin
        Cell.Open('PE3RC', 'a');
        Cell.TakeRange(3);
        Save.AsXml('PE3RC', 'trap', Cell);
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('PE3RC', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('PE3RC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: no number is undone by the end of a test, also not the one that the report took, and each test end takes its rows back.
    begin
        Cell.VerifyCell('PE3RC', 'a:range(3)=S+0;next=S+3;range(3)=S+4;cur=S+6; | b:cur=S+6;next=S+7; | c:cur=S+7;next=S+8; | z:cur=S+8; # a=1 b=0 c=0 z=0');
    end;
}

// E3M: Commit(), then Next; the report saved as Xml takes a Next and does a guarded Codeunit.Run that fails; Commit(), then Next.
codeunit 55868 "LT SQPD E3M"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('PE3MC');
    end;

    [Test]
    procedure A_DrawAndReport()
    var
        Save: Codeunit "LT SQPD Save";
    begin
        Cell.Open('PE3MC', 'a');
        Commit();
        Cell.TakeNext();
        Save.AsXml('PE3MC', 'trap', Cell);
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('PE3MC', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('PE3MC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: no number is undone by the end of a test, also not the one that the report took, and each test end takes its rows back.
    begin
        Cell.VerifyCell('PE3MC', 'a:next=S+0;next=S+1;next=S+2;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

// E4N: Next; the report saved as Xml takes a Next and does a second report, saved as Xml; Next.
codeunit 55869 "LT SQPD E4N"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('PE4NC');
    end;

    [Test]
    procedure A_DrawAndReport()
    var
        Save: Codeunit "LT SQPD Save";
    begin
        Cell.Open('PE4NC', 'a');
        Cell.TakeNext();
        Save.AsXml('PE4NC', 'report', Cell);
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('PE4NC', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('PE4NC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: no number is undone by the end of a test, also not the one that the report took, and each test end takes its rows back.
    begin
        Cell.VerifyCell('PE4NC', 'a:next=S+0;next=S+1;next=S+2;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}

// E4R: Range(3); the report saved as Xml takes a Next and does a second report, saved as Xml; Range(3).
codeunit 55892 "LT SQPD E4R"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('PE4RC');
    end;

    [Test]
    procedure A_DrawAndReport()
    var
        Save: Codeunit "LT SQPD Save";
    begin
        Cell.Open('PE4RC', 'a');
        Cell.TakeRange(3);
        Save.AsXml('PE4RC', 'report', Cell);
        Cell.TakeRange(3);
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('PE4RC', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('PE4RC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: no number is undone by the end of a test, also not the one that the report took, and each test end takes its rows back.
    begin
        Cell.VerifyCell('PE4RC', 'a:range(3)=S+0;next=S+3;range(3)=S+4;cur=S+6; | b:cur=S+6;next=S+7; | c:cur=S+7;next=S+8; | z:cur=S+8; # a=1 b=0 c=0 z=0');
    end;
}

// E4M: Commit(), then Next; the report saved as Xml takes a Next and does a second report, saved as Xml; Commit(), then Next.
codeunit 55893 "LT SQPD E4M"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cell: Codeunit "LT SQPR Cell";

    trigger OnRun()
    begin
        Cell.Make('PE4MC');
    end;

    [Test]
    procedure A_DrawAndReport()
    var
        Save: Codeunit "LT SQPD Save";
    begin
        Cell.Open('PE4MC', 'a');
        Commit();
        Cell.TakeNext();
        Save.AsXml('PE4MC', 'report', Cell);
        Commit();
        Cell.TakeNext();
        Cell.InsertRow();
        Cell.CloseDraw();
    end;

    [Test]
    procedure B_ReadAndNext()
    begin
        Cell.ReadThenNext('PE4MC', 'b');
    end;

    [Test]
    procedure C_ReadAndNext()
    begin
        Cell.ReadThenNext('PE4MC', 'c');
    end;

    [Test]
    procedure Z_Report()
    // CLAIM: no number is undone by the end of a test, also not the one that the report took, and each test end takes its rows back.
    begin
        Cell.VerifyCell('PE4MC', 'a:next=S+0;next=S+1;next=S+2;cur=S+2; | b:cur=S+2;next=S+3; | c:cur=S+3;next=S+4; | z:cur=S+4; # a=1 b=0 c=0 z=0');
    end;
}
