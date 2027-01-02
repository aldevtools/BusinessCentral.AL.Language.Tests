// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
// Scope: in-scope
// Fixtures used: table 80041 "RXD Row" of RxdDeclFixtures.al; own copies (Sxt*) of its layout files and of _fixtures/layouts/SrlPlain.xlsx; table 77380 "SAE Blob" of
//   SaveAsTriggerErrors.al; codeunit 88054 "SXT Mode" of SaveAsOtherTableRecord.al. Used by test codeunit 88057.
// Facts: reports whose data items are over "RXD Row" (and Integer) but not over "SAE Blob". Each notes OnInitReport and OnPreReport in
//   "SXT Mode". They differ in the layout they declare: Word and RDLC, RDLC only, Excel only, none (and processing-only), and one has a
//   reportextension with a column, a data item over Integer and an OnPreReport.
// local object: the layout, ProcessingOnly, the triggers and the extension of the reports are what the tests compare.
// BC versions: 27 - 29

report 88100 "SXT Word Rpt"
{
    UsageCategory = None;
    WordLayout = './reports/layouts-saveas/SxtWord.docx';
    RDLCLayout = './reports/layouts-saveas/SxtWord.rdl';
    DefaultLayout = Word;

    dataset
    {
        dataitem(Row; "RXD Row")
        {
            column(RowId; Id) { }
            column(RowTxt; Txt) { }
        }
    }

    requestpage
    {
        trigger OnInit()
        begin
            Mode.Note('pageinit');
        end;

        trigger OnOpenPage()
        begin
            Mode.Note('pageopen');
        end;
    }

    trigger OnInitReport()
    begin
        Mode.Note('init');
    end;

    trigger OnPreReport()
    begin
        Mode.Note('pre');
    end;

    var
        Mode: Codeunit "SXT Mode";
}

report 88101 "SXT Rdlc Rpt"
{
    UsageCategory = None;
    RDLCLayout = './reports/layouts-saveas/SxtRdlc.rdl';
    DefaultLayout = RDLC;

    dataset
    {
        dataitem(Row; "RXD Row")
        {
            column(RowId; Id) { }
            column(RowTxt; Txt) { }
        }
    }

    trigger OnInitReport()
    begin
        Mode.Note('init');
    end;

    trigger OnPreReport()
    begin
        Mode.Note('pre');
    end;

    var
        Mode: Codeunit "SXT Mode";
}

report 88102 "SXT Excel Rpt"
{
    UsageCategory = None;
    DefaultRenderingLayout = ExcelOnly;

    dataset
    {
        dataitem(Row; "RXD Row")
        {
            column(Number; Id) { }
        }
    }

    rendering
    {
        layout(ExcelOnly)
        {
            Type = Excel;
            LayoutFile = './reports/layouts-saveas/SxtExcel.xlsx';
        }
    }

    trigger OnInitReport()
    begin
        Mode.Note('init');
    end;

    trigger OnPreReport()
    begin
        Mode.Note('pre');
    end;

    var
        Mode: Codeunit "SXT Mode";
}

report 88103 "SXT No Layout Rpt"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "RXD Row")
        {
            column(RowId; Id) { }
            column(RowTxt; Txt) { }
        }
    }

    trigger OnInitReport()
    begin
        Mode.Note('init');
    end;

    trigger OnPreReport()
    begin
        Mode.Note('pre');
    end;

    var
        Mode: Codeunit "SXT Mode";
}

report 88104 "SXT Processing Rpt"
{
    UsageCategory = None;
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "RXD Row")
        {
            column(RowId; Id) { }
            column(RowTxt; Txt) { }
        }
    }

    trigger OnInitReport()
    begin
        Mode.Note('init');
    end;

    trigger OnPreReport()
    begin
        Mode.Note('pre');
    end;

    var
        Mode: Codeunit "SXT Mode";
}

report 88105 "SXT Extended Rpt"
{
    UsageCategory = None;
    WordLayout = './reports/layouts-saveas/SxtExtended.docx';
    RDLCLayout = './reports/layouts-saveas/SxtExtended.rdl';
    DefaultLayout = Word;

    dataset
    {
        dataitem(Row; "RXD Row")
        {
            column(RowId; Id) { }
            column(RowTxt; Txt) { }
        }
    }

    trigger OnInitReport()
    begin
        Mode.Note('init');
    end;

    trigger OnPreReport()
    begin
        Mode.Note('pre');
    end;

    var
        Mode: Codeunit "SXT Mode";
}

reportextension 88106 "SXT Extended Ext" extends "SXT Extended Rpt"
{
    dataset
    {
        add(Row)
        {
            column(MoreTxt; Txt) { }
        }
        addlast(Row)
        {
            dataitem(Added; Integer)
            {
                DataItemTableView = where(Number = const(1));
                column(AddedNo; Number) { }
            }
        }
    }

    trigger OnPreReport()
    begin
        ExtMode.Note('extpre');
    end;

    var
        ExtMode: Codeunit "SXT Mode";
}

// One Report.SaveAs, run by Codeunit.Run so a raise shows apart from false. Prepare says which; GetResult is read after a run
// that raised nothing.
codeunit 88117 "SXT Any Save"
{
    var
        ReportId: Integer;
        Fmt: ReportFormat;
        Parameters: Text;
        // 1: a RecordRef of "SAE Blob"; 2: a Variant holding a record of "SAE Blob"; 3: a Variant holding a record of "RXD Row"; 4: a RecordRef of "RXD Row".
        ArgForm: Integer;
        ByVariable: Boolean;
        ResultUsed: Boolean;
        Result: Text;

    procedure Prepare(NewReportId: Integer; NewFmt: ReportFormat; NewParameters: Text; NewArgForm: Integer; NewByVariable: Boolean; NewResultUsed: Boolean)
    begin
        ReportId := NewReportId;
        Fmt := NewFmt;
        Parameters := NewParameters;
        ArgForm := NewArgForm;
        ByVariable := NewByVariable;
        ResultUsed := NewResultUsed;
        Result := '';
    end;

    procedure GetResult(): Text
    begin
        exit(Result);
    end;

    trigger OnRun()
    var
        TempB: Record "SAE Blob" temporary;
        Blob: Record "SAE Blob";
        Row: Record "RXD Row";
        RecRef: RecordRef;
        V: Variant;
        OutS: OutStream;
        Ok: Boolean;
    begin
        TempB.Data.CreateOutStream(OutS);
        case ArgForm of
            1:
                RecRef.Open(Database::"SAE Blob");
            2:
                V := Blob;
            3:
                V := Row;
            4:
                RecRef.Open(Database::"RXD Row");
        end;
        ClearLastError();
        if ArgForm in [1, 4] then
            Ok := SaveRef(OutS, RecRef)
        else
            Ok := SaveVariant(OutS, V);
        if not ResultUsed then
            Result := 'returned'
        else
            Result := Format(Ok, 0, 9) + ' ' + GetLastErrorCode() + '/' + GetLastErrorText();
        if TempB.Data.Length > 0 then
            Result += ' (bytes)';
    end;

    local procedure SaveRef(var OutS: OutStream; var RecRef: RecordRef): Boolean
    var
        WordRpt: Report "SXT Word Rpt";
        RdlcRpt: Report "SXT Rdlc Rpt";
        ExcelRpt: Report "SXT Excel Rpt";
        NoLayoutRpt: Report "SXT No Layout Rpt";
        ProcessingRpt: Report "SXT Processing Rpt";
        ExtendedRpt: Report "SXT Extended Rpt";
    begin
        if not ByVariable then begin
            if ResultUsed then
                exit(Report.SaveAs(ReportId, Parameters, Fmt, OutS, RecRef));
            Report.SaveAs(ReportId, Parameters, Fmt, OutS, RecRef);
            exit(false);
        end;
        case ReportId of
            Report::"SXT Word Rpt":
                if ResultUsed then
                    exit(WordRpt.SaveAs(Parameters, Fmt, OutS, RecRef))
                else
                    WordRpt.SaveAs(Parameters, Fmt, OutS, RecRef);
            Report::"SXT Rdlc Rpt":
                if ResultUsed then
                    exit(RdlcRpt.SaveAs(Parameters, Fmt, OutS, RecRef))
                else
                    RdlcRpt.SaveAs(Parameters, Fmt, OutS, RecRef);
            Report::"SXT Excel Rpt":
                if ResultUsed then
                    exit(ExcelRpt.SaveAs(Parameters, Fmt, OutS, RecRef))
                else
                    ExcelRpt.SaveAs(Parameters, Fmt, OutS, RecRef);
            Report::"SXT No Layout Rpt":
                if ResultUsed then
                    exit(NoLayoutRpt.SaveAs(Parameters, Fmt, OutS, RecRef))
                else
                    NoLayoutRpt.SaveAs(Parameters, Fmt, OutS, RecRef);
            Report::"SXT Processing Rpt":
                if ResultUsed then
                    exit(ProcessingRpt.SaveAs(Parameters, Fmt, OutS, RecRef))
                else
                    ProcessingRpt.SaveAs(Parameters, Fmt, OutS, RecRef);
            Report::"SXT Extended Rpt":
                if ResultUsed then
                    exit(ExtendedRpt.SaveAs(Parameters, Fmt, OutS, RecRef))
                else
                    ExtendedRpt.SaveAs(Parameters, Fmt, OutS, RecRef);
        end;
    end;

    local procedure SaveVariant(var OutS: OutStream; V: Variant): Boolean
    var
        WordRpt: Report "SXT Word Rpt";
        RdlcRpt: Report "SXT Rdlc Rpt";
        ExcelRpt: Report "SXT Excel Rpt";
        NoLayoutRpt: Report "SXT No Layout Rpt";
        ProcessingRpt: Report "SXT Processing Rpt";
        ExtendedRpt: Report "SXT Extended Rpt";
    begin
        if not ByVariable then begin
            if ResultUsed then
                exit(Report.SaveAs(ReportId, Parameters, Fmt, OutS, V));
            Report.SaveAs(ReportId, Parameters, Fmt, OutS, V);
            exit(false);
        end;
        case ReportId of
            Report::"SXT Word Rpt":
                if ResultUsed then
                    exit(WordRpt.SaveAs(Parameters, Fmt, OutS, V))
                else
                    WordRpt.SaveAs(Parameters, Fmt, OutS, V);
            Report::"SXT Rdlc Rpt":
                if ResultUsed then
                    exit(RdlcRpt.SaveAs(Parameters, Fmt, OutS, V))
                else
                    RdlcRpt.SaveAs(Parameters, Fmt, OutS, V);
            Report::"SXT Excel Rpt":
                if ResultUsed then
                    exit(ExcelRpt.SaveAs(Parameters, Fmt, OutS, V))
                else
                    ExcelRpt.SaveAs(Parameters, Fmt, OutS, V);
            Report::"SXT No Layout Rpt":
                if ResultUsed then
                    exit(NoLayoutRpt.SaveAs(Parameters, Fmt, OutS, V))
                else
                    NoLayoutRpt.SaveAs(Parameters, Fmt, OutS, V);
            Report::"SXT Processing Rpt":
                if ResultUsed then
                    exit(ProcessingRpt.SaveAs(Parameters, Fmt, OutS, V))
                else
                    ProcessingRpt.SaveAs(Parameters, Fmt, OutS, V);
            Report::"SXT Extended Rpt":
                if ResultUsed then
                    exit(ExtendedRpt.SaveAs(Parameters, Fmt, OutS, V))
                else
                    ExtendedRpt.SaveAs(Parameters, Fmt, OutS, V);
        end;
    end;
}
