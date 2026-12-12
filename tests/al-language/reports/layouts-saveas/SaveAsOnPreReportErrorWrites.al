// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-getlasterrortext-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 74075..74088 (SOW Row, SOW Mode, SOW Word Rpt, SOW Rdlc Rpt,
//   SOW Excel Rpt, SOW Multi Rpt, SOW Tri Rpt, SOW Ext Rpt, SOW Ext Layouts, SOW Statement, SOW Try, SOW Cells, SOW SaveAs
//   Write Tests)
// local object: the report's layout set (one Word, one RDLC, one Excel layout; Word and RDLC; Word, RDLC and Excel with RDLC
//   as the default; a Word report whose report extension adds an RDLC and an Excel layout) and the way the caller meets the
//   error (the Boolean form, Codeunit.Run, a TryFunction, asserterror) are what is under test. The layout files are generated
//   by the compiler.
// singleinstance-shared-on-purpose: "SOW Mode" carries the report, format and error site from the cells into the report triggers.
// Probe (al-runner issue 10523): an error raised in OnPreReport while Report.SaveAs runs, for a report with several layouts or a
//   report extension that adds layouts, the way Microsoft's "Standard Sales - Invoice" does when no document filter is set.
//   SaveAsTriggerErrors.al measures one layout, one data item and no row written. Here: what the caller sees of the error and
//   of the rows written before it.
// Error sites ("SOW Mode"): 1 OnPreReport Error('E1'); 6 OnPreReport inserts the row "REPORT" into "SOW Row", then Error('E6').
//   Before every call the caller deletes all rows, commits, and inserts the row "CALLER" (uncommitted); the RunAfterCommit form commits it first.
// Call forms, each followed by GetLastErrorCode and GetLastErrorText and by the rows left in "SOW Row" ("caller=<Yes|No>
//   report=<Yes|No>"): bool = if Report.SaveAs(Id, '', Format, OutStream) then; run (RunAfterCommit) = if Codeunit.Run of a codeunit that
//   calls Report.SaveAs as a statement, after Commit; try = a [TryFunction] that calls Report.SaveAs as a statement; assert = asserterror
//   Report.SaveAs(...). One test per layout set, format, site and call form.
// Facts (the same on 27.5, 28.5 and 29.0, and for every layout set):
//   - The Boolean form answers false and the error stays the last error (Dialog/E1, E6; for the Excel layout as Pdf and Word
//     ReportUnsupportedFormat, the trigger is never reached). The rows written before the call and by OnPreReport before its
//     error are kept ("caller=Yes report=Yes"). The same in a [TryFunction]: false, the error as the last error, both rows kept.
//   - asserterror raises the same error and rolls both rows back (every test starts with DeleteAll() and a Commit(), then inserts
//     the caller's row: "caller=No report=No").
//   - Codeunit.Run after a Commit: false, the error as the last error; the caller's committed row stays and OnPreReport's row is
//     rolled back ("caller=Yes report=No").
//   - Held (not a test, it fails the test with 'An error occurred and the transaction is stopped.' on 27.5, 28.5 and 29.0 for
//     every layout set, format and site): Codeunit.Run of the same codeunit while the caller's transaction holds an uncommitted
//     write (the caller's row, or only DeleteAll()).
//   - Round 2, the caller's transaction at the call (tests ..._NoWrite_, _Committed_, _Pending_; Word and Multi, Pdf): with nothing
//     written, or the caller's row committed, the Boolean and Try forms give the same answers as with a pending row. Site 6: the
//     OnPreReport row is kept in the transaction the Insert opened (report=Yes) and is gone after a later error in the test (not
//     committed). Site 1: no row. asserterror: the OnPreReport row is gone, a committed caller row stays. Site 7 (OnPreReport Commit,
//     then Error): the pending caller row is committed (survives a later error), the answer is false / raised E7. Site 8 (insert,
//     Commit, Error): the OnPreReport row is committed and survives, also in the asserterror form.
// BC versions: 27.5, 28.5, 29.0

table 74075 "SOW Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[20]) { }
        field(2; Data; Blob) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

codeunit 74076 "SOW Mode"
{
    SingleInstance = true;

    var
        Site: Integer;
        Fmt: ReportFormat;
        RepId: Integer;

    procedure Set(NewRep: Integer; NewSite: Integer; NewFmt: ReportFormat)
    begin
        RepId := NewRep;
        Site := NewSite;
        Fmt := NewFmt;
    end;

    procedure GetFmt(): ReportFormat
    begin
        exit(Fmt);
    end;

    procedure GetRep(): Integer
    begin
        exit(RepId);
    end;

    procedure Fire()
    var
        Row: Record "SOW Row";
    begin
        case Site of
            1:
                Error('E1');
            6:
                begin
                    Row.Init();
                    Row.Code := 'REPORT';
                    Row.Insert();
                    Error('E6');
                end;
            7:
                begin
                    Commit();
                    Error('E7');
                end;
            8:
                begin
                    Row.Init();
                    Row.Code := 'REPORT';
                    Row.Insert();
                    Commit();
                    Error('E8');
                end;
        end;
    end;
}

report 74077 "SOW Word Rpt"
{
    UsageCategory = None;
    DefaultRenderingLayout = Word;

    dataset
    {
        dataitem(Int; Integer)
        {
            column(N; Number) { }

            trigger OnPreDataItem()
            begin
                SetRange(Number, 1, 1);
            end;
        }
    }

    rendering
    {
        layout(Word)
        {
            Type = Word;
            LayoutFile = './reports/layouts-saveas/LtSowWord.docx';
        }
    }

    trigger OnPreReport()
    begin
        Mode.Fire();
    end;

    var
        Mode: Codeunit "SOW Mode";
}

report 74078 "SOW Rdlc Rpt"
{
    UsageCategory = None;
    DefaultRenderingLayout = Rdlc;

    dataset
    {
        dataitem(Int; Integer)
        {
            column(N; Number) { }

            trigger OnPreDataItem()
            begin
                SetRange(Number, 1, 1);
            end;
        }
    }

    rendering
    {
        layout(Rdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtSowRdlc.rdl';
        }
    }

    trigger OnPreReport()
    begin
        Mode.Fire();
    end;

    var
        Mode: Codeunit "SOW Mode";
}

report 74079 "SOW Excel Rpt"
{
    UsageCategory = None;
    DefaultRenderingLayout = Excel;

    dataset
    {
        dataitem(Int; Integer)
        {
            column(N; Number) { }

            trigger OnPreDataItem()
            begin
                SetRange(Number, 1, 1);
            end;
        }
    }

    rendering
    {
        layout(Excel)
        {
            Type = Excel;
            LayoutFile = './reports/layouts-saveas/LtSowExcel.xlsx';
        }
    }

    trigger OnPreReport()
    begin
        Mode.Fire();
    end;

    var
        Mode: Codeunit "SOW Mode";
}

report 74080 "SOW Multi Rpt"
{
    UsageCategory = None;
    DefaultRenderingLayout = MWord;

    dataset
    {
        dataitem(Head; Integer)
        {
            column(N; Number) { }

            dataitem(Line; Integer)
            {
                DataItemLink = Number = field(Number);
                column(M; Number) { }
            }

            trigger OnPreDataItem()
            begin
                SetRange(Number, 1, 1);
            end;
        }
        dataitem(Tail; Integer)
        {
            column(T; Number) { }

            trigger OnPreDataItem()
            begin
                SetRange(Number, 1, 1);
            end;
        }
    }

    rendering
    {
        layout(MWord)
        {
            Type = Word;
            LayoutFile = './reports/layouts-saveas/LtSowMWord.docx';
        }
        layout(MRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtSowMRdlc.rdl';
        }
    }

    trigger OnPreReport()
    begin
        Mode.Fire();
    end;

    var
        Mode: Codeunit "SOW Mode";
}

report 74081 "SOW Tri Rpt"
{
    UsageCategory = None;
    DefaultRenderingLayout = TRdlc;

    dataset
    {
        dataitem(Head; Integer)
        {
            column(N; Number) { }

            dataitem(Line; Integer)
            {
                DataItemLink = Number = field(Number);
                column(M; Number) { }
            }

            trigger OnPreDataItem()
            begin
                SetRange(Number, 1, 1);
            end;
        }
        dataitem(Tail; Integer)
        {
            column(T; Number) { }

            trigger OnPreDataItem()
            begin
                SetRange(Number, 1, 1);
            end;
        }
    }

    rendering
    {
        layout(TWord)
        {
            Type = Word;
            LayoutFile = './reports/layouts-saveas/LtSowTWord.docx';
        }
        layout(TRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtSowTRdlc.rdl';
        }
        layout(TExcel)
        {
            Type = Excel;
            LayoutFile = './reports/layouts-saveas/LtSowTExcel.xlsx';
        }
    }

    trigger OnPreReport()
    begin
        Mode.Fire();
    end;

    var
        Mode: Codeunit "SOW Mode";
}

report 74082 "SOW Ext Rpt"
{
    UsageCategory = None;
    DefaultRenderingLayout = EWord;

    dataset
    {
        dataitem(Int; Integer)
        {
            column(N; Number) { }

            trigger OnPreDataItem()
            begin
                SetRange(Number, 1, 1);
            end;
        }
    }

    rendering
    {
        layout(EWord)
        {
            Type = Word;
            LayoutFile = './reports/layouts-saveas/LtSowEWord.docx';
        }
    }

    trigger OnPreReport()
    begin
        Mode.Fire();
    end;

    var
        Mode: Codeunit "SOW Mode";
}

reportextension 74083 "SOW Ext Layouts" extends "SOW Ext Rpt"
{
    rendering
    {
        layout(XRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/layouts-saveas/LtSowXRdlc.rdl';
        }
        layout(XExcel)
        {
            Type = Excel;
            LayoutFile = './reports/layouts-saveas/LtSowXExcel.xlsx';
        }
    }
}

codeunit 74084 "SOW Statement"
{
    trigger OnRun()
    var
        Mode: Codeunit "SOW Mode";
        TempB: Record "SOW Row" temporary;
        OutS: OutStream;
    begin
        TempB.Data.CreateOutStream(OutS);
        Report.SaveAs(Mode.GetRep(), '', Mode.GetFmt(), OutS);
    end;
}

codeunit 74085 "SOW Try"
{
    [TryFunction]
    procedure Save(Rep: Integer; Fmt: ReportFormat)
    var
        TempB: Record "SOW Row" temporary;
        OutS: OutStream;
    begin
        TempB.Data.CreateOutStream(OutS);
        Report.SaveAs(Rep, '', Fmt, OutS);
    end;
}

// One cell: the report, the format, the error site and one call form (1 bool, 3 try, 4 assert, 5 run after a Commit).
codeunit 74086 "SOW Cells"
{
    procedure Cell(var Observer: Codeunit "Probe Observer"; Rep: Integer; Site: Integer; Fmt: ReportFormat; Form: Integer)
    var
        Mode: Codeunit "SOW Mode";
        Try: Codeunit "SOW Try";
        TempB: Record "SOW Row" temporary;
        OutS: OutStream;
        Ok: Boolean;
    begin
        Start();
        if Form = 5 then
            Commit();
        Mode.Set(Rep, Site, Fmt);
        ClearLastError();
        TempB.Data.CreateOutStream(OutS);
        case Form of
            1:
                if Report.SaveAs(Rep, '', Fmt, OutS) then
                    Observer.Observe('bool', 'true, last=' + GetLastErrorText())
                else
                    Observer.Observe('bool', 'false, last=' + GetLastErrorCode() + '/' + GetLastErrorText());
            5:
                if Codeunit.Run(Codeunit::"SOW Statement") then
                    Observer.Observe('run', 'returned')
                else
                    Observer.Observe('run', 'raised ' + GetLastErrorCode() + '/' + GetLastErrorText());
            3:
                begin
                    Ok := Try.Save(Rep, Fmt);
                    Observer.Observe('try', Format(Ok) + ', last=' + GetLastErrorCode() + '/' + GetLastErrorText());
                end;
            4:
                begin
                    asserterror Report.SaveAs(Rep, '', Fmt, OutS);
                    Observer.Observe('assert', 'raised ' + GetLastErrorCode() + '/' + GetLastErrorText());
                end;
        end;
        Observer.Observe('rows', Rows());
    end;

    local procedure Start()
    var
        Row: Record "SOW Row";
    begin
        Row.DeleteAll();
        Commit();
        Row.Init();
        Row.Code := 'CALLER';
        Row.Insert();
    end;

    local procedure Rows(): Text
    var
        Row: Record "SOW Row";
    begin
        exit('caller=' + Format(Row.Get('CALLER')) + ' report=' + Format(Row.Get('REPORT')));
    end;
}

// Round 2: the state of the caller's transaction at the call. State 1 nothing written (DeleteAll, Commit), 2 the caller's row inserted and
// committed, 3 the caller's row inserted and not committed (the state of "SOW Cells"). Sites 7 (OnPreReport Commit, then Error('E7')) and 8
// (OnPreReport inserts the row REPORT, Commit, Error('E8')). After the call a later error is raised in the test, to show which rows were committed.
codeunit 74088 "SOW Caller Cells"
{
    procedure Cell(var Observer: Codeunit "Probe Observer"; Rep: Integer; Site: Integer; Fmt: ReportFormat; Form: Integer; State: Integer)
    var
        Mode: Codeunit "SOW Mode";
        Try: Codeunit "SOW Try";
        TempB: Record "SOW Row" temporary;
        OutS: OutStream;
        Ok: Boolean;
    begin
        Start(State);
        Mode.Set(Rep, Site, Fmt);
        ClearLastError();
        TempB.Data.CreateOutStream(OutS);
        case Form of
            1:
                if Report.SaveAs(Rep, '', Fmt, OutS) then
                    Observer.Observe('bool', 'true, last=' + GetLastErrorText())
                else
                    Observer.Observe('bool', 'false, last=' + GetLastErrorCode() + '/' + GetLastErrorText());
            3:
                begin
                    Ok := Try.Save(Rep, Fmt);
                    Observer.Observe('try', Format(Ok) + ', last=' + GetLastErrorCode() + '/' + GetLastErrorText());
                end;
            4:
                begin
                    asserterror Report.SaveAs(Rep, '', Fmt, OutS);
                    Observer.Observe('assert', 'raised ' + GetLastErrorCode() + '/' + GetLastErrorText());
                end;
        end;
        Observer.Observe('rows', Rows());
        asserterror Error('LATER');
        Observer.Observe('later', Rows());
    end;

    local procedure Start(State: Integer)
    var
        Row: Record "SOW Row";
    begin
        Row.DeleteAll();
        Commit();
        if State = 1 then
            exit;
        Row.Init();
        Row.Code := 'CALLER';
        Row.Insert();
        if State = 2 then
            Commit();
    end;

    local procedure Rows(): Text
    var
        Row: Record "SOW Row";
    begin
        exit('caller=' + Format(Row.Get('CALLER')) + ' report=' + Format(Row.Get('REPORT')));
    end;
}

codeunit 74087 "SOW SaveAs Write Tests"
{
    Subtype = Test;

    // Test name: layout set, format, error site, call form.

    [Test]
    procedure SaveAs_Word_Pdf_S1_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 1, ReportFormat::Pdf, 1);
        Observer.Expect('bool', 'false, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Pdf_S1_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 1, ReportFormat::Pdf, 5);
        Observer.Expect('run', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Pdf_S1_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 1, ReportFormat::Pdf, 3);
        Observer.Expect('try', 'No, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Pdf_S1_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 1, ReportFormat::Pdf, 4);
        Observer.Expect('assert', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Pdf_S6_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 6, ReportFormat::Pdf, 1);
        Observer.Expect('bool', 'false, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Pdf_S6_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 6, ReportFormat::Pdf, 5);
        Observer.Expect('run', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Pdf_S6_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 6, ReportFormat::Pdf, 3);
        Observer.Expect('try', 'No, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Pdf_S6_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 6, ReportFormat::Pdf, 4);
        Observer.Expect('assert', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Word_S1_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 1, ReportFormat::Word, 1);
        Observer.Expect('bool', 'false, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Word_S1_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 1, ReportFormat::Word, 5);
        Observer.Expect('run', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Word_S1_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 1, ReportFormat::Word, 3);
        Observer.Expect('try', 'No, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Word_S1_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 1, ReportFormat::Word, 4);
        Observer.Expect('assert', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Word_S6_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 6, ReportFormat::Word, 1);
        Observer.Expect('bool', 'false, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Word_S6_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 6, ReportFormat::Word, 5);
        Observer.Expect('run', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Word_S6_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 6, ReportFormat::Word, 3);
        Observer.Expect('try', 'No, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Word_S6_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 6, ReportFormat::Word, 4);
        Observer.Expect('assert', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Xml_S1_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 1, ReportFormat::Xml, 1);
        Observer.Expect('bool', 'false, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Xml_S1_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 1, ReportFormat::Xml, 5);
        Observer.Expect('run', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Xml_S1_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 1, ReportFormat::Xml, 3);
        Observer.Expect('try', 'No, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Xml_S1_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 1, ReportFormat::Xml, 4);
        Observer.Expect('assert', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Xml_S6_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 6, ReportFormat::Xml, 1);
        Observer.Expect('bool', 'false, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Xml_S6_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 6, ReportFormat::Xml, 5);
        Observer.Expect('run', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Xml_S6_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 6, ReportFormat::Xml, 3);
        Observer.Expect('try', 'No, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Xml_S6_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 6, ReportFormat::Xml, 4);
        Observer.Expect('assert', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Rdlc_Pdf_S1_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Rdlc Rpt", 1, ReportFormat::Pdf, 1);
        Observer.Expect('bool', 'false, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Rdlc_Pdf_S1_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Rdlc Rpt", 1, ReportFormat::Pdf, 5);
        Observer.Expect('run', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Rdlc_Pdf_S1_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Rdlc Rpt", 1, ReportFormat::Pdf, 3);
        Observer.Expect('try', 'No, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Rdlc_Pdf_S1_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Rdlc Rpt", 1, ReportFormat::Pdf, 4);
        Observer.Expect('assert', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Rdlc_Pdf_S6_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Rdlc Rpt", 6, ReportFormat::Pdf, 1);
        Observer.Expect('bool', 'false, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Rdlc_Pdf_S6_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Rdlc Rpt", 6, ReportFormat::Pdf, 5);
        Observer.Expect('run', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Rdlc_Pdf_S6_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Rdlc Rpt", 6, ReportFormat::Pdf, 3);
        Observer.Expect('try', 'No, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Rdlc_Pdf_S6_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Rdlc Rpt", 6, ReportFormat::Pdf, 4);
        Observer.Expect('assert', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Rdlc_Word_S1_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Rdlc Rpt", 1, ReportFormat::Word, 1);
        Observer.Expect('bool', 'false, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Rdlc_Word_S1_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Rdlc Rpt", 1, ReportFormat::Word, 5);
        Observer.Expect('run', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Rdlc_Word_S1_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Rdlc Rpt", 1, ReportFormat::Word, 3);
        Observer.Expect('try', 'No, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Rdlc_Word_S1_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Rdlc Rpt", 1, ReportFormat::Word, 4);
        Observer.Expect('assert', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Rdlc_Word_S6_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Rdlc Rpt", 6, ReportFormat::Word, 1);
        Observer.Expect('bool', 'false, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Rdlc_Word_S6_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Rdlc Rpt", 6, ReportFormat::Word, 5);
        Observer.Expect('run', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Rdlc_Word_S6_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Rdlc Rpt", 6, ReportFormat::Word, 3);
        Observer.Expect('try', 'No, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Rdlc_Word_S6_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Rdlc Rpt", 6, ReportFormat::Word, 4);
        Observer.Expect('assert', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Rdlc_Xml_S1_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Rdlc Rpt", 1, ReportFormat::Xml, 1);
        Observer.Expect('bool', 'false, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Rdlc_Xml_S1_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Rdlc Rpt", 1, ReportFormat::Xml, 5);
        Observer.Expect('run', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Rdlc_Xml_S1_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Rdlc Rpt", 1, ReportFormat::Xml, 3);
        Observer.Expect('try', 'No, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Rdlc_Xml_S1_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Rdlc Rpt", 1, ReportFormat::Xml, 4);
        Observer.Expect('assert', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Rdlc_Xml_S6_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Rdlc Rpt", 6, ReportFormat::Xml, 1);
        Observer.Expect('bool', 'false, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Rdlc_Xml_S6_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Rdlc Rpt", 6, ReportFormat::Xml, 5);
        Observer.Expect('run', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Rdlc_Xml_S6_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Rdlc Rpt", 6, ReportFormat::Xml, 3);
        Observer.Expect('try', 'No, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Rdlc_Xml_S6_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Rdlc Rpt", 6, ReportFormat::Xml, 4);
        Observer.Expect('assert', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Excel_Pdf_S1_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Excel Rpt", 1, ReportFormat::Pdf, 1);
        Observer.Expect('bool', 'false, last=ReportUnsupportedFormat/The Pdf output format is not supported by the current report layout format.');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Excel_Pdf_S1_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Excel Rpt", 1, ReportFormat::Pdf, 5);
        Observer.Expect('run', 'raised ReportUnsupportedFormat/The Pdf output format is not supported by the current report layout format.');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Excel_Pdf_S1_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Excel Rpt", 1, ReportFormat::Pdf, 3);
        Observer.Expect('try', 'No, last=ReportUnsupportedFormat/The Pdf output format is not supported by the current report layout format.');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Excel_Pdf_S1_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Excel Rpt", 1, ReportFormat::Pdf, 4);
        Observer.Expect('assert', 'raised ReportUnsupportedFormat/The Pdf output format is not supported by the current report layout format.');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Excel_Pdf_S6_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Excel Rpt", 6, ReportFormat::Pdf, 1);
        Observer.Expect('bool', 'false, last=ReportUnsupportedFormat/The Pdf output format is not supported by the current report layout format.');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Excel_Pdf_S6_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Excel Rpt", 6, ReportFormat::Pdf, 5);
        Observer.Expect('run', 'raised ReportUnsupportedFormat/The Pdf output format is not supported by the current report layout format.');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Excel_Pdf_S6_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Excel Rpt", 6, ReportFormat::Pdf, 3);
        Observer.Expect('try', 'No, last=ReportUnsupportedFormat/The Pdf output format is not supported by the current report layout format.');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Excel_Pdf_S6_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Excel Rpt", 6, ReportFormat::Pdf, 4);
        Observer.Expect('assert', 'raised ReportUnsupportedFormat/The Pdf output format is not supported by the current report layout format.');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Excel_Word_S1_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Excel Rpt", 1, ReportFormat::Word, 1);
        Observer.Expect('bool', 'false, last=ReportUnsupportedFormat/The Word output format is not supported by the current report layout format.');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Excel_Word_S1_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Excel Rpt", 1, ReportFormat::Word, 5);
        Observer.Expect('run', 'raised ReportUnsupportedFormat/The Word output format is not supported by the current report layout format.');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Excel_Word_S1_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Excel Rpt", 1, ReportFormat::Word, 3);
        Observer.Expect('try', 'No, last=ReportUnsupportedFormat/The Word output format is not supported by the current report layout format.');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Excel_Word_S1_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Excel Rpt", 1, ReportFormat::Word, 4);
        Observer.Expect('assert', 'raised ReportUnsupportedFormat/The Word output format is not supported by the current report layout format.');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Excel_Word_S6_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Excel Rpt", 6, ReportFormat::Word, 1);
        Observer.Expect('bool', 'false, last=ReportUnsupportedFormat/The Word output format is not supported by the current report layout format.');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Excel_Word_S6_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Excel Rpt", 6, ReportFormat::Word, 5);
        Observer.Expect('run', 'raised ReportUnsupportedFormat/The Word output format is not supported by the current report layout format.');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Excel_Word_S6_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Excel Rpt", 6, ReportFormat::Word, 3);
        Observer.Expect('try', 'No, last=ReportUnsupportedFormat/The Word output format is not supported by the current report layout format.');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Excel_Word_S6_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Excel Rpt", 6, ReportFormat::Word, 4);
        Observer.Expect('assert', 'raised ReportUnsupportedFormat/The Word output format is not supported by the current report layout format.');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Excel_Xml_S1_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Excel Rpt", 1, ReportFormat::Xml, 1);
        Observer.Expect('bool', 'false, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Excel_Xml_S1_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Excel Rpt", 1, ReportFormat::Xml, 5);
        Observer.Expect('run', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Excel_Xml_S1_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Excel Rpt", 1, ReportFormat::Xml, 3);
        Observer.Expect('try', 'No, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Excel_Xml_S1_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Excel Rpt", 1, ReportFormat::Xml, 4);
        Observer.Expect('assert', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Excel_Xml_S6_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Excel Rpt", 6, ReportFormat::Xml, 1);
        Observer.Expect('bool', 'false, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Excel_Xml_S6_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Excel Rpt", 6, ReportFormat::Xml, 5);
        Observer.Expect('run', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Excel_Xml_S6_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Excel Rpt", 6, ReportFormat::Xml, 3);
        Observer.Expect('try', 'No, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Excel_Xml_S6_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Excel Rpt", 6, ReportFormat::Xml, 4);
        Observer.Expect('assert', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Pdf_S1_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 1, ReportFormat::Pdf, 1);
        Observer.Expect('bool', 'false, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Pdf_S1_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 1, ReportFormat::Pdf, 5);
        Observer.Expect('run', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Pdf_S1_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 1, ReportFormat::Pdf, 3);
        Observer.Expect('try', 'No, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Pdf_S1_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 1, ReportFormat::Pdf, 4);
        Observer.Expect('assert', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Pdf_S6_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 6, ReportFormat::Pdf, 1);
        Observer.Expect('bool', 'false, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Pdf_S6_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 6, ReportFormat::Pdf, 5);
        Observer.Expect('run', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Pdf_S6_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 6, ReportFormat::Pdf, 3);
        Observer.Expect('try', 'No, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Pdf_S6_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 6, ReportFormat::Pdf, 4);
        Observer.Expect('assert', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Word_S1_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 1, ReportFormat::Word, 1);
        Observer.Expect('bool', 'false, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Word_S1_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 1, ReportFormat::Word, 5);
        Observer.Expect('run', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Word_S1_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 1, ReportFormat::Word, 3);
        Observer.Expect('try', 'No, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Word_S1_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 1, ReportFormat::Word, 4);
        Observer.Expect('assert', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Word_S6_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 6, ReportFormat::Word, 1);
        Observer.Expect('bool', 'false, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Word_S6_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 6, ReportFormat::Word, 5);
        Observer.Expect('run', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Word_S6_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 6, ReportFormat::Word, 3);
        Observer.Expect('try', 'No, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Word_S6_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 6, ReportFormat::Word, 4);
        Observer.Expect('assert', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Xml_S1_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 1, ReportFormat::Xml, 1);
        Observer.Expect('bool', 'false, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Xml_S1_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 1, ReportFormat::Xml, 5);
        Observer.Expect('run', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Xml_S1_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 1, ReportFormat::Xml, 3);
        Observer.Expect('try', 'No, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Xml_S1_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 1, ReportFormat::Xml, 4);
        Observer.Expect('assert', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Xml_S6_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 6, ReportFormat::Xml, 1);
        Observer.Expect('bool', 'false, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Xml_S6_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 6, ReportFormat::Xml, 5);
        Observer.Expect('run', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Xml_S6_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 6, ReportFormat::Xml, 3);
        Observer.Expect('try', 'No, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Xml_S6_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 6, ReportFormat::Xml, 4);
        Observer.Expect('assert', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Tri_Pdf_S1_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Tri Rpt", 1, ReportFormat::Pdf, 1);
        Observer.Expect('bool', 'false, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Tri_Pdf_S1_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Tri Rpt", 1, ReportFormat::Pdf, 5);
        Observer.Expect('run', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Tri_Pdf_S1_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Tri Rpt", 1, ReportFormat::Pdf, 3);
        Observer.Expect('try', 'No, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Tri_Pdf_S1_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Tri Rpt", 1, ReportFormat::Pdf, 4);
        Observer.Expect('assert', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Tri_Pdf_S6_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Tri Rpt", 6, ReportFormat::Pdf, 1);
        Observer.Expect('bool', 'false, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Tri_Pdf_S6_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Tri Rpt", 6, ReportFormat::Pdf, 5);
        Observer.Expect('run', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Tri_Pdf_S6_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Tri Rpt", 6, ReportFormat::Pdf, 3);
        Observer.Expect('try', 'No, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Tri_Pdf_S6_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Tri Rpt", 6, ReportFormat::Pdf, 4);
        Observer.Expect('assert', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Tri_Word_S1_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Tri Rpt", 1, ReportFormat::Word, 1);
        Observer.Expect('bool', 'false, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Tri_Word_S1_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Tri Rpt", 1, ReportFormat::Word, 5);
        Observer.Expect('run', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Tri_Word_S1_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Tri Rpt", 1, ReportFormat::Word, 3);
        Observer.Expect('try', 'No, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Tri_Word_S1_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Tri Rpt", 1, ReportFormat::Word, 4);
        Observer.Expect('assert', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Tri_Word_S6_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Tri Rpt", 6, ReportFormat::Word, 1);
        Observer.Expect('bool', 'false, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Tri_Word_S6_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Tri Rpt", 6, ReportFormat::Word, 5);
        Observer.Expect('run', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Tri_Word_S6_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Tri Rpt", 6, ReportFormat::Word, 3);
        Observer.Expect('try', 'No, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Tri_Word_S6_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Tri Rpt", 6, ReportFormat::Word, 4);
        Observer.Expect('assert', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Tri_Xml_S1_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Tri Rpt", 1, ReportFormat::Xml, 1);
        Observer.Expect('bool', 'false, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Tri_Xml_S1_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Tri Rpt", 1, ReportFormat::Xml, 5);
        Observer.Expect('run', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Tri_Xml_S1_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Tri Rpt", 1, ReportFormat::Xml, 3);
        Observer.Expect('try', 'No, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Tri_Xml_S1_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Tri Rpt", 1, ReportFormat::Xml, 4);
        Observer.Expect('assert', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Tri_Xml_S6_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Tri Rpt", 6, ReportFormat::Xml, 1);
        Observer.Expect('bool', 'false, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Tri_Xml_S6_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Tri Rpt", 6, ReportFormat::Xml, 5);
        Observer.Expect('run', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Tri_Xml_S6_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Tri Rpt", 6, ReportFormat::Xml, 3);
        Observer.Expect('try', 'No, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Tri_Xml_S6_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Tri Rpt", 6, ReportFormat::Xml, 4);
        Observer.Expect('assert', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Ext_Pdf_S1_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Ext Rpt", 1, ReportFormat::Pdf, 1);
        Observer.Expect('bool', 'false, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Ext_Pdf_S1_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Ext Rpt", 1, ReportFormat::Pdf, 5);
        Observer.Expect('run', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Ext_Pdf_S1_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Ext Rpt", 1, ReportFormat::Pdf, 3);
        Observer.Expect('try', 'No, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Ext_Pdf_S1_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Ext Rpt", 1, ReportFormat::Pdf, 4);
        Observer.Expect('assert', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Ext_Pdf_S6_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Ext Rpt", 6, ReportFormat::Pdf, 1);
        Observer.Expect('bool', 'false, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Ext_Pdf_S6_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Ext Rpt", 6, ReportFormat::Pdf, 5);
        Observer.Expect('run', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Ext_Pdf_S6_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Ext Rpt", 6, ReportFormat::Pdf, 3);
        Observer.Expect('try', 'No, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Ext_Pdf_S6_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Ext Rpt", 6, ReportFormat::Pdf, 4);
        Observer.Expect('assert', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Ext_Word_S1_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Ext Rpt", 1, ReportFormat::Word, 1);
        Observer.Expect('bool', 'false, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Ext_Word_S1_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Ext Rpt", 1, ReportFormat::Word, 5);
        Observer.Expect('run', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Ext_Word_S1_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Ext Rpt", 1, ReportFormat::Word, 3);
        Observer.Expect('try', 'No, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Ext_Word_S1_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Ext Rpt", 1, ReportFormat::Word, 4);
        Observer.Expect('assert', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Ext_Word_S6_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Ext Rpt", 6, ReportFormat::Word, 1);
        Observer.Expect('bool', 'false, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Ext_Word_S6_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Ext Rpt", 6, ReportFormat::Word, 5);
        Observer.Expect('run', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Ext_Word_S6_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Ext Rpt", 6, ReportFormat::Word, 3);
        Observer.Expect('try', 'No, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Ext_Word_S6_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Ext Rpt", 6, ReportFormat::Word, 4);
        Observer.Expect('assert', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Ext_Xml_S1_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Ext Rpt", 1, ReportFormat::Xml, 1);
        Observer.Expect('bool', 'false, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Ext_Xml_S1_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Ext Rpt", 1, ReportFormat::Xml, 5);
        Observer.Expect('run', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Ext_Xml_S1_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Ext Rpt", 1, ReportFormat::Xml, 3);
        Observer.Expect('try', 'No, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Ext_Xml_S1_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Ext Rpt", 1, ReportFormat::Xml, 4);
        Observer.Expect('assert', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Ext_Xml_S6_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Ext Rpt", 6, ReportFormat::Xml, 1);
        Observer.Expect('bool', 'false, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Ext_Xml_S6_RunAfterCommit()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Ext Rpt", 6, ReportFormat::Xml, 5);
        Observer.Expect('run', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Ext_Xml_S6_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Ext Rpt", 6, ReportFormat::Xml, 3);
        Observer.Expect('try', 'No, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Ext_Xml_S6_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Ext Rpt", 6, ReportFormat::Xml, 4);
        Observer.Expect('assert', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Pdf_S6_NoWrite_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 6, ReportFormat::Pdf, 1, 1);
        Observer.Expect('bool', 'false, last=Dialog/E6');
        Observer.Expect('rows', 'caller=No report=Yes');
        Observer.Expect('later', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Pdf_S6_NoWrite_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 6, ReportFormat::Pdf, 1, 1);
        Observer.Expect('bool', 'false, last=Dialog/E6');
        Observer.Expect('rows', 'caller=No report=Yes');
        Observer.Expect('later', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Pdf_S6_NoWrite_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 6, ReportFormat::Pdf, 3, 1);
        Observer.Expect('try', 'No, last=Dialog/E6');
        Observer.Expect('rows', 'caller=No report=Yes');
        Observer.Expect('later', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Pdf_S6_NoWrite_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 6, ReportFormat::Pdf, 3, 1);
        Observer.Expect('try', 'No, last=Dialog/E6');
        Observer.Expect('rows', 'caller=No report=Yes');
        Observer.Expect('later', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Pdf_S6_NoWrite_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 6, ReportFormat::Pdf, 4, 1);
        Observer.Expect('assert', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Expect('later', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Pdf_S6_NoWrite_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 6, ReportFormat::Pdf, 4, 1);
        Observer.Expect('assert', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Expect('later', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Pdf_S6_Committed_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 6, ReportFormat::Pdf, 1, 2);
        Observer.Expect('bool', 'false, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Expect('later', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Pdf_S6_Committed_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 6, ReportFormat::Pdf, 1, 2);
        Observer.Expect('bool', 'false, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Expect('later', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Pdf_S6_Committed_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 6, ReportFormat::Pdf, 3, 2);
        Observer.Expect('try', 'No, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Expect('later', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Pdf_S6_Committed_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 6, ReportFormat::Pdf, 3, 2);
        Observer.Expect('try', 'No, last=Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Expect('later', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Pdf_S6_Committed_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 6, ReportFormat::Pdf, 4, 2);
        Observer.Expect('assert', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Expect('later', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Pdf_S6_Committed_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 6, ReportFormat::Pdf, 4, 2);
        Observer.Expect('assert', 'raised Dialog/E6');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Expect('later', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Pdf_S1_NoWrite_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 1, ReportFormat::Pdf, 1, 1);
        Observer.Expect('bool', 'false, last=Dialog/E1');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Expect('later', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Pdf_S1_NoWrite_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 1, ReportFormat::Pdf, 1, 1);
        Observer.Expect('bool', 'false, last=Dialog/E1');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Expect('later', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Pdf_S1_NoWrite_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 1, ReportFormat::Pdf, 3, 1);
        Observer.Expect('try', 'No, last=Dialog/E1');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Expect('later', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Pdf_S1_NoWrite_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 1, ReportFormat::Pdf, 3, 1);
        Observer.Expect('try', 'No, last=Dialog/E1');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Expect('later', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Pdf_S1_NoWrite_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 1, ReportFormat::Pdf, 4, 1);
        Observer.Expect('assert', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Expect('later', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Pdf_S1_NoWrite_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 1, ReportFormat::Pdf, 4, 1);
        Observer.Expect('assert', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Expect('later', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Pdf_S1_Committed_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 1, ReportFormat::Pdf, 1, 2);
        Observer.Expect('bool', 'false, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Expect('later', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Pdf_S1_Committed_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 1, ReportFormat::Pdf, 1, 2);
        Observer.Expect('bool', 'false, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Expect('later', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Pdf_S1_Committed_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 1, ReportFormat::Pdf, 3, 2);
        Observer.Expect('try', 'No, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Expect('later', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Pdf_S1_Committed_Try()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 1, ReportFormat::Pdf, 3, 2);
        Observer.Expect('try', 'No, last=Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Expect('later', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Pdf_S1_Committed_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 1, ReportFormat::Pdf, 4, 2);
        Observer.Expect('assert', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Expect('later', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Pdf_S1_Committed_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 1, ReportFormat::Pdf, 4, 2);
        Observer.Expect('assert', 'raised Dialog/E1');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Expect('later', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Pdf_S7_Pending_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 7, ReportFormat::Pdf, 1, 3);
        Observer.Expect('bool', 'false, last=Dialog/E7');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Expect('later', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Pdf_S7_Pending_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 7, ReportFormat::Pdf, 1, 3);
        Observer.Expect('bool', 'false, last=Dialog/E7');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Expect('later', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Pdf_S7_Pending_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 7, ReportFormat::Pdf, 4, 3);
        Observer.Expect('assert', 'raised Dialog/E7');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Expect('later', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Pdf_S7_Pending_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 7, ReportFormat::Pdf, 4, 3);
        Observer.Expect('assert', 'raised Dialog/E7');
        Observer.Expect('rows', 'caller=Yes report=No');
        Observer.Expect('later', 'caller=Yes report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Pdf_S7_NoWrite_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 7, ReportFormat::Pdf, 1, 1);
        Observer.Expect('bool', 'false, last=Dialog/E7');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Expect('later', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Pdf_S7_NoWrite_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 7, ReportFormat::Pdf, 1, 1);
        Observer.Expect('bool', 'false, last=Dialog/E7');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Expect('later', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Word_Pdf_S7_NoWrite_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 7, ReportFormat::Pdf, 4, 1);
        Observer.Expect('assert', 'raised Dialog/E7');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Expect('later', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Pdf_S7_NoWrite_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 7, ReportFormat::Pdf, 4, 1);
        Observer.Expect('assert', 'raised Dialog/E7');
        Observer.Expect('rows', 'caller=No report=No');
        Observer.Expect('later', 'caller=No report=No');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Pdf_S8_Pending_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 8, ReportFormat::Pdf, 1, 3);
        Observer.Expect('bool', 'false, last=Dialog/E8');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Expect('later', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Pdf_S8_Pending_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 8, ReportFormat::Pdf, 4, 3);
        Observer.Expect('assert', 'raised Dialog/E8');
        Observer.Expect('rows', 'caller=Yes report=Yes');
        Observer.Expect('later', 'caller=Yes report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Pdf_S8_NoWrite_Bool()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 8, ReportFormat::Pdf, 1, 1);
        Observer.Expect('bool', 'false, last=Dialog/E8');
        Observer.Expect('rows', 'caller=No report=Yes');
        Observer.Expect('later', 'caller=No report=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_Multi_Pdf_S8_NoWrite_Assert()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Caller Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 8, ReportFormat::Pdf, 4, 1);
        Observer.Expect('assert', 'raised Dialog/E8');
        Observer.Expect('rows', 'caller=No report=Yes');
        Observer.Expect('later', 'caller=No report=Yes');
        Observer.Verify();
    end;
}
