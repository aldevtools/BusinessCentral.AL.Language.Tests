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
//   Before every call the caller inserts the row "CALLER" (no Commit).
// Call forms, each followed by GetLastErrorCode and GetLastErrorText and by the rows left in "SOW Row" ("caller=<Yes|No>
//   report=<Yes|No>"): bool = if Report.SaveAs(Id, '', Format, OutStream) then; run = if Codeunit.Run of a codeunit that
//   calls Report.SaveAs as a statement; try = a [TryFunction] that calls Report.SaveAs as a statement; assert = asserterror
//   Report.SaveAs(...). One test per layout set and format runs both sites.
// Facts: see the Expect lines of each test; the rule across the layout sets is summarized in the pull request.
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

// One cell: the report, the format and the error site; the four call forms in this order: bool, run, try, assert.
codeunit 74086 "SOW Cells"
{
    procedure Cell(var Observer: Codeunit "Probe Observer"; Rep: Integer; Site: Integer; Fmt: ReportFormat)
    var
        Mode: Codeunit "SOW Mode";
        Try: Codeunit "SOW Try";
        TempB: Record "SOW Row" temporary;
        OutS: OutStream;
        Prefix: Text;
        Ok: Boolean;
    begin
        Prefix := 'S' + Format(Site) + ' ';

        Start();
        Mode.Set(Rep, Site, Fmt);
        ClearLastError();
        TempB.Data.CreateOutStream(OutS);
        if Report.SaveAs(Rep, '', Fmt, OutS) then
            Observer.Observe(Prefix + 'bool', 'true, last=' + GetLastErrorText())
        else
            Observer.Observe(Prefix + 'bool', 'false, last=' + GetLastErrorCode() + '/' + GetLastErrorText());
        Observer.Observe(Prefix + 'bool rows', Rows());

        Start();
        Mode.Set(Rep, Site, Fmt);
        ClearLastError();
        if Codeunit.Run(Codeunit::"SOW Statement") then
            Observer.Observe(Prefix + 'run', 'returned')
        else
            Observer.Observe(Prefix + 'run', 'raised ' + GetLastErrorCode() + '/' + GetLastErrorText());
        Observer.Observe(Prefix + 'run rows', Rows());

        Start();
        Mode.Set(Rep, Site, Fmt);
        ClearLastError();
        Ok := Try.Save(Rep, Fmt);
        Observer.Observe(Prefix + 'try', Format(Ok) + ', last=' + GetLastErrorCode() + '/' + GetLastErrorText());
        Observer.Observe(Prefix + 'try rows', Rows());

        Start();
        Mode.Set(Rep, Site, Fmt);
        ClearLastError();
        TempB.Data.CreateOutStream(OutS);
        asserterror Report.SaveAs(Rep, '', Fmt, OutS);
        Observer.Observe(Prefix + 'assert', 'raised ' + GetLastErrorCode() + '/' + GetLastErrorText());
        Observer.Observe(Prefix + 'assert rows', Rows());
    end;

    local procedure Start()
    var
        Row: Record "SOW Row";
    begin
        Row.DeleteAll();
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

codeunit 74087 "SOW SaveAs Write Tests"
{
    Subtype = Test;

    // Each test: one layout set and one format, both error sites.

    [Test]
    procedure SaveAs_Word_OnPreReport_Pdf()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 1, ReportFormat::Pdf);
        Cells.Cell(Observer, Report::"SOW Word Rpt", 6, ReportFormat::Pdf);
        Observer.Finish();
    end;

    [Test]
    procedure SaveAs_Word_OnPreReport_Word()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 1, ReportFormat::Word);
        Cells.Cell(Observer, Report::"SOW Word Rpt", 6, ReportFormat::Word);
        Observer.Finish();
    end;

    [Test]
    procedure SaveAs_Word_OnPreReport_Xml()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Word Rpt", 1, ReportFormat::Xml);
        Cells.Cell(Observer, Report::"SOW Word Rpt", 6, ReportFormat::Xml);
        Observer.Finish();
    end;

    [Test]
    procedure SaveAs_Rdlc_OnPreReport_Pdf()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Rdlc Rpt", 1, ReportFormat::Pdf);
        Cells.Cell(Observer, Report::"SOW Rdlc Rpt", 6, ReportFormat::Pdf);
        Observer.Finish();
    end;

    [Test]
    procedure SaveAs_Rdlc_OnPreReport_Word()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Rdlc Rpt", 1, ReportFormat::Word);
        Cells.Cell(Observer, Report::"SOW Rdlc Rpt", 6, ReportFormat::Word);
        Observer.Finish();
    end;

    [Test]
    procedure SaveAs_Rdlc_OnPreReport_Xml()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Rdlc Rpt", 1, ReportFormat::Xml);
        Cells.Cell(Observer, Report::"SOW Rdlc Rpt", 6, ReportFormat::Xml);
        Observer.Finish();
    end;

    [Test]
    procedure SaveAs_Excel_OnPreReport_Pdf()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Excel Rpt", 1, ReportFormat::Pdf);
        Cells.Cell(Observer, Report::"SOW Excel Rpt", 6, ReportFormat::Pdf);
        Observer.Finish();
    end;

    [Test]
    procedure SaveAs_Excel_OnPreReport_Word()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Excel Rpt", 1, ReportFormat::Word);
        Cells.Cell(Observer, Report::"SOW Excel Rpt", 6, ReportFormat::Word);
        Observer.Finish();
    end;

    [Test]
    procedure SaveAs_Excel_OnPreReport_Xml()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Excel Rpt", 1, ReportFormat::Xml);
        Cells.Cell(Observer, Report::"SOW Excel Rpt", 6, ReportFormat::Xml);
        Observer.Finish();
    end;

    [Test]
    procedure SaveAs_Multi_OnPreReport_Pdf()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 1, ReportFormat::Pdf);
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 6, ReportFormat::Pdf);
        Observer.Finish();
    end;

    [Test]
    procedure SaveAs_Multi_OnPreReport_Word()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 1, ReportFormat::Word);
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 6, ReportFormat::Word);
        Observer.Finish();
    end;

    [Test]
    procedure SaveAs_Multi_OnPreReport_Xml()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 1, ReportFormat::Xml);
        Cells.Cell(Observer, Report::"SOW Multi Rpt", 6, ReportFormat::Xml);
        Observer.Finish();
    end;

    [Test]
    procedure SaveAs_Tri_OnPreReport_Pdf()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Tri Rpt", 1, ReportFormat::Pdf);
        Cells.Cell(Observer, Report::"SOW Tri Rpt", 6, ReportFormat::Pdf);
        Observer.Finish();
    end;

    [Test]
    procedure SaveAs_Tri_OnPreReport_Word()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Tri Rpt", 1, ReportFormat::Word);
        Cells.Cell(Observer, Report::"SOW Tri Rpt", 6, ReportFormat::Word);
        Observer.Finish();
    end;

    [Test]
    procedure SaveAs_Tri_OnPreReport_Xml()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Tri Rpt", 1, ReportFormat::Xml);
        Cells.Cell(Observer, Report::"SOW Tri Rpt", 6, ReportFormat::Xml);
        Observer.Finish();
    end;

    [Test]
    procedure SaveAs_Ext_OnPreReport_Pdf()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Ext Rpt", 1, ReportFormat::Pdf);
        Cells.Cell(Observer, Report::"SOW Ext Rpt", 6, ReportFormat::Pdf);
        Observer.Finish();
    end;

    [Test]
    procedure SaveAs_Ext_OnPreReport_Word()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Ext Rpt", 1, ReportFormat::Word);
        Cells.Cell(Observer, Report::"SOW Ext Rpt", 6, ReportFormat::Word);
        Observer.Finish();
    end;

    [Test]
    procedure SaveAs_Ext_OnPreReport_Xml()
    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "SOW Cells";
    begin
        Cells.Cell(Observer, Report::"SOW Ext Rpt", 1, ReportFormat::Xml);
        Cells.Cell(Observer, Report::"SOW Ext Rpt", 6, ReportFormat::Xml);
        Observer.Finish();
    end;
}
