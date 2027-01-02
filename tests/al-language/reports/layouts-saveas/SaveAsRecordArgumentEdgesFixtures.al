// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
// Scope: in-scope
// Fixtures used: none shared. Used by test codeunit 88848 "SRE SaveAs Record Edge Tests" (SaveAsRecordArgumentEdges.al).
// Facts: reports whose only data item, if they have one, is over "SRE Row". Each notes its triggers in "SRE Log", whose mode decides
//   whether OnInitReport or the OnInit of the request page raises or quits.
// local object: the OnInitReport, request page and data items of the reports are what the tests compare.
// BC versions: 27 - 29

table 88882 "SRE Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 88883 "SRE Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Data; Blob) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 88846 "SRE Log"
{
    SingleInstance = true;

    var
        Steps: Text;
        Mode: Text;

    procedure Note(Step: Text)
    begin
        Steps += Step + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Steps;
        Steps := '';
    end;

    procedure SetMode(NewMode: Text)
    begin
        Mode := NewMode;
    end;

    procedure GetMode(): Text
    begin
        exit(Mode);
    end;
}

report 88873 "SRE Word Rpt"
{
    UsageCategory = None;
    WordLayout = './reports/layouts-saveas/SreWord.docx';
    DefaultLayout = Word;

    dataset
    {
        dataitem(Row; "SRE Row")
        {
            column(RowId; Id) { }
        }
    }

    requestpage
    {
        trigger OnInit()
        var
            Row: Record "SRE Row";
        begin
            Log.Note('pageinit');
            case Log.GetMode() of
                'page error':
                    Error('page init failed');
                'page empty error':
                    Error('');
                'page record error':
                    Row.Get(4712);
                'page zero':
                    Row.Id := 1 div Row.Id;
                'page testfield':
                    Row.TestField(Id);
            end;
        end;
    }

    trigger OnInitReport()
    var
        Row: Record "SRE Row";
    begin
        Log.Note('init');
        case Log.GetMode() of
            'error':
                Error('init failed');
            'empty error':
                Error('');
            'record error':
                Row.Get(4711);
            'zero':
                Row.Id := 1 div Row.Id;
            'testfield':
                Row.TestField(Id);
            'quit':
                CurrReport.Quit();
        end;
    end;

    trigger OnPreReport()
    begin
        Log.Note('pre');
    end;

    var
        Log: Codeunit "SRE Log";
}

report 88874 "SRE No Page Rpt"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "SRE Row")
        {
            column(RowId; Id) { }
        }
    }

    trigger OnInitReport()
    var
        Row: Record "SRE Row";
    begin
        Log.Note('init');
        case Log.GetMode() of
            'error':
                Error('init failed');
            'record error':
                Row.Get(4711);
            'quit':
                CurrReport.Quit();
        end;
    end;

    trigger OnPreReport()
    begin
        Log.Note('pre');
    end;

    var
        Log: Codeunit "SRE Log";
}

report 88875 "SRE No Item Rpt"
{
    UsageCategory = None;

    trigger OnInitReport()
    var
        Row: Record "SRE Row";
    begin
        Log.Note('init');
        case Log.GetMode() of
            'error':
                Error('init failed');
            'record error':
                Row.Get(4711);
            'quit':
                CurrReport.Quit();
        end;
    end;

    trigger OnPreReport()
    begin
        Log.Note('pre');
    end;

    var
        Log: Codeunit "SRE Log";
}

report 88877 "SRE Save Values Rpt"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "SRE Row")
        {
            column(RowId; Id) { }
        }
    }

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                field(ChoiceField; Choice) { ApplicationArea = All; Caption = 'Choice'; }
            }
        }

        trigger OnInit()
        begin
            Log.Note('pageinit=' + Choice);
            if Choice = '' then
                Choice := 'default';
        end;
    }

    trigger OnInitReport()
    begin
        Log.Note('init=' + Choice);
    end;

    trigger OnPreReport()
    begin
        Log.Note('pre=' + Choice);
    end;

    var
        Log: Codeunit "SRE Log";
        Choice: Text[30];
}

// One Report.SaveAs to a stream with a record argument.
codeunit 88847 "SRE Any Save"
{
    var
        Log: Codeunit "SRE Log";
        ReportId: Integer;
        Fmt: ReportFormat;
        Arg: Text;
        ByVariable: Boolean;
        ResultUsed: Boolean;
        Result: Text;

    procedure Prepare(NewReportId: Integer; NewFmt: ReportFormat; NewArg: Text; NewByVariable: Boolean; NewResultUsed: Boolean)
    begin
        ReportId := NewReportId;
        Fmt := NewFmt;
        Arg := NewArg;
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
        TempOut: Record "SRE Other" temporary;
        Row: Record "SRE Row";
        Other: Record "SRE Other";
        RecRef: RecordRef;
        V: Variant;
        OutS: OutStream;
        Lvl: Enum "SRE Level";
        Ok: Boolean;
    begin
        TempOut.Data.CreateOutStream(OutS);
        case Arg of
            'other':
                RecRef.Open(Database::"SRE Other");
            'own':
                RecRef.Open(Database::"SRE Row");
            'other, opened in another company':
                begin
                    RecRef.Open(Database::"SRE Other", false, 'My Company');
                    CheckSetup(RecRef.CurrentCompany() = 'My Company');
                end;
            'other, changed company':
                begin
                    RecRef.Open(Database::"SRE Other");
                    RecRef.ChangeCompany('My Company');
                    CheckSetup(RecRef.CurrentCompany() = 'My Company');
                end;
            'other, marked only':
                begin
                    Other.MarkedOnly(true);
                    RecRef.GetTable(Other);
                    CheckSetup(RecRef.MarkedOnly());
                end;
            'virtual table':
                RecRef.Open(Database::Integer);
            'variant record':
                V := Row;
            'variant enum':
                begin
                    Lvl := Lvl::Two;
                    V := Lvl;
                end;
            'variant recordid':
                V := Row.RecordId();
        end;
        ClearLastError();
        Log.Take();
        if CopyStr(Arg, 1, 7) = 'variant' then
            Ok := SaveVariant(OutS, V)
        else
            Ok := SaveRef(OutS, RecRef);
        if ResultUsed then
            Result := Format(Ok, 0, 9) + ' ' + GetLastErrorCode() + '/' + GetLastErrorText()
        else
            Result := 'returned';
        if TempOut.Data.Length > 0 then
            Result += ' (bytes)';
    end;

    local procedure CheckSetup(Holds: Boolean)
    begin
        if not Holds then
            Error('the setup of [%1] has no effect', Arg);
    end;

    local procedure SaveRef(var OutS: OutStream; var RecRef: RecordRef): Boolean
    var
        WordRpt: Report "SRE Word Rpt";
        NoPageRpt: Report "SRE No Page Rpt";
        NoItemRpt: Report "SRE No Item Rpt";
    begin
        if not ByVariable then begin
            if ResultUsed then
                exit(Report.SaveAs(ReportId, '', Fmt, OutS, RecRef));
            Report.SaveAs(ReportId, '', Fmt, OutS, RecRef);
            exit(false);
        end;
        case ReportId of
            Report::"SRE Word Rpt":
                if ResultUsed then
                    exit(WordRpt.SaveAs('', Fmt, OutS, RecRef))
                else
                    WordRpt.SaveAs('', Fmt, OutS, RecRef);
            Report::"SRE No Page Rpt":
                if ResultUsed then
                    exit(NoPageRpt.SaveAs('', Fmt, OutS, RecRef))
                else
                    NoPageRpt.SaveAs('', Fmt, OutS, RecRef);
            Report::"SRE No Item Rpt":
                if ResultUsed then
                    exit(NoItemRpt.SaveAs('', Fmt, OutS, RecRef))
                else
                    NoItemRpt.SaveAs('', Fmt, OutS, RecRef);
        end;
    end;

    local procedure SaveVariant(var OutS: OutStream; V: Variant): Boolean
    var
        WordRpt: Report "SRE Word Rpt";
        NoPageRpt: Report "SRE No Page Rpt";
        NoItemRpt: Report "SRE No Item Rpt";
    begin
        if not ByVariable then begin
            if ResultUsed then
                exit(Report.SaveAs(ReportId, '', Fmt, OutS, V));
            Report.SaveAs(ReportId, '', Fmt, OutS, V);
            exit(false);
        end;
        case ReportId of
            Report::"SRE Word Rpt":
                if ResultUsed then
                    exit(WordRpt.SaveAs('', Fmt, OutS, V))
                else
                    WordRpt.SaveAs('', Fmt, OutS, V);
            Report::"SRE No Page Rpt":
                if ResultUsed then
                    exit(NoPageRpt.SaveAs('', Fmt, OutS, V))
                else
                    NoPageRpt.SaveAs('', Fmt, OutS, V);
            Report::"SRE No Item Rpt":
                if ResultUsed then
                    exit(NoItemRpt.SaveAs('', Fmt, OutS, V))
                else
                    NoItemRpt.SaveAs('', Fmt, OutS, V);
        end;
    end;
}

enum 88884 "SRE Level"
{
    Extensible = false;

    value(0; One) { }
    value(1; Two) { }
}
