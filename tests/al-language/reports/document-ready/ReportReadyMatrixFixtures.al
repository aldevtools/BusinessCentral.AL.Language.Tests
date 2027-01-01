// Fixtures of TestReportReadyMatrix.al. The reports log their triggers in "LT ReadyMx Log"; two dataset rows each.
codeunit 52393 "LT ReadyMx Log"
{
    SingleInstance = true;

    var
        Subscriber: Codeunit "LT ReadyMx Subscriber";
        Trace: Text;
        Seen: Text;
        BindAt: Text;
        UnbindAt: Text;
        ErrorAt: Text;
        QuitAt: Text;
        SetLanguageAt: Text;
        Replace: Boolean;

    procedure Reset()
    begin
        Trace := '';
        Seen := '';
        if UnbindSubscription(Subscriber) then;
    end;

    // Leaves nothing behind in the session after a run: no binding and no mode. Keeps what the run logged.
    procedure Release()
    begin
        BindAt := '';
        UnbindAt := '';
        ErrorAt := '';
        QuitAt := '';
        SetLanguageAt := '';
        Replace := false;
        if UnbindSubscription(Subscriber) then;
    end;

    procedure SetBindAt(Step: Text)
    begin
        BindAt := Step;
    end;

    procedure SetUnbindAt(Step: Text)
    begin
        UnbindAt := Step;
    end;

    procedure SetErrorAt(Step: Text)
    begin
        ErrorAt := Step;
    end;

    procedure SetQuitAt(Step: Text)
    begin
        QuitAt := Step;
    end;

    procedure SetLanguageSetAt(Step: Text)
    begin
        SetLanguageAt := Step;
    end;

    procedure SetReplace()
    begin
        Replace := true;
    end;

    procedure Bind()
    begin
        if BindSubscription(Subscriber) then;
    end;

    procedure Step(Name: Text)
    begin
        Trace += Name + ',';
        if Name in ['Pre', 'Ready', 'Post'] then
            Seen += Name + '=' + Values() + ';';
        if Name = BindAt then
            Bind();
        if Name = UnbindAt then
            if UnbindSubscription(Subscriber) then;
        if Name = SetLanguageAt then
            GlobalLanguage(1030);
        if Name = ErrorAt then
            Error('ERR-%1', Name);
    end;

    // A decimal and a date as Format writes them, GlobalLanguage and WindowsLanguage.
    procedure Values(): Text
    begin
        exit(StrSubstNo('%1|%2|%3|%4', Format(1234.5), Format(DMY2Date(3, 4, 2026)), GlobalLanguage(), WindowsLanguage()));
    end;

    procedure Quits(Name: Text): Boolean
    begin
        exit(Name = QuitAt);
    end;

    procedure Replacing(): Boolean
    begin
        exit(Replace);
    end;

    procedure GetTrace(): Text
    begin
        exit(Trace);
    end;

    procedure GetSeen(): Text
    begin
        exit(Seen);
    end;
}

codeunit 52392 "LT ReadyMx Subscriber"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterDocumentReady', '', false, false)]
    local procedure OnAfterDocumentReady(ObjectId: Integer; ObjectPayload: JsonObject; DocumentStream: InStream; var TargetStream: OutStream; var Success: Boolean)
    var
        Log: Codeunit "LT ReadyMx Log";
    begin
        // Only the reports of this file: the event is published for every report document of the session.
        if not (ObjectId in [Report::"LT ReadyMx Rdlc", Report::"LT ReadyMx Word", Report::"LT ReadyMx Excel",
            Report::"LT ReadyMx Region Rdlc", Report::"LT ReadyMx Region Word", Report::"LT ReadyMx Ext Rdlc",
            Report::"LT ReadyMx Ext Word"])
        then
            exit;
        Log.Step('Ready');
        if Log.Replacing() then begin
            TargetStream.WriteText('REPL');
            Success := true;
        end;
    end;
}

report 52388 "LT ReadyMx Rdlc"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/document-ready/LtReadyMxRdlc.rdlc';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            column(TextC; 'v') { }

            trigger OnAfterGetRecord()
            begin
                Log.Step('Get' + Format(Number));
            end;

            trigger OnPostDataItem()
            begin
                Log.Step('PostItem');
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Step('Init');
    end;

    trigger OnPreReport()
    begin
        Log.Step('Pre');
    end;

    trigger OnPostReport()
    begin
        Log.Step('Post');
        if Log.Quits('Post') then
            CurrReport.Quit();
    end;

    var
        Log: Codeunit "LT ReadyMx Log";
}

report 52389 "LT ReadyMx Word"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/document-ready/LtReadyMxWord.docx';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            column(TextC; 'v') { }

            trigger OnAfterGetRecord()
            begin
                Log.Step('Get' + Format(Number));
            end;

            trigger OnPostDataItem()
            begin
                Log.Step('PostItem');
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Step('Init');
    end;

    trigger OnPreReport()
    begin
        Log.Step('Pre');
    end;

    trigger OnPostReport()
    begin
        Log.Step('Post');
        if Log.Quits('Post') then
            CurrReport.Quit();
    end;

    var
        Log: Codeunit "LT ReadyMx Log";
}

report 52390 "LT ReadyMx Excel"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = MxExcel;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            column(TextC; 'v') { }

            trigger OnAfterGetRecord()
            begin
                Log.Step('Get' + Format(Number));
            end;

            trigger OnPostDataItem()
            begin
                Log.Step('PostItem');
            end;
        }
    }

    rendering
    {
        layout(MxExcel)
        {
            Type = Excel;
            LayoutFile = './reports/document-ready/LtReadyMxExcel.xlsx';
        }
    }

    trigger OnInitReport()
    begin
        Log.Step('Init');
    end;

    trigger OnPreReport()
    begin
        Log.Step('Pre');
    end;

    trigger OnPostReport()
    begin
        Log.Step('Post');
        if Log.Quits('Post') then
            CurrReport.Quit();
    end;

    var
        Log: Codeunit "LT ReadyMx Log";
}

report 52391 "LT ReadyMx Region Rdlc"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/document-ready/LtReadyMxRegionRdlc.rdlc';
    FormatRegion = 'de-DE';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            column(TextC; 'v') { }
        }
    }

    trigger OnPreReport()
    begin
        Log.Step('Pre');
    end;

    trigger OnPostReport()
    begin
        Log.Step('Post');
    end;

    var
        Log: Codeunit "LT ReadyMx Log";
}

report 52392 "LT ReadyMx Region Word"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/document-ready/LtReadyMxRegionWord.docx';
    FormatRegion = 'de-DE';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            column(TextC; 'v') { }
        }
    }

    trigger OnPreReport()
    begin
        Log.Step('Pre');
    end;

    trigger OnPostReport()
    begin
        Log.Step('Post');
    end;

    var
        Log: Codeunit "LT ReadyMx Log";
}

report 52395 "LT ReadyMx Ext Rdlc"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = RDLC;
    RDLCLayout = './reports/document-ready/LtReadyMxExtRdlc.rdlc';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            column(TextC; 'v') { }
        }
    }

    trigger OnPostReport()
    begin
        Log.Step('Post');
        if Log.Quits('Post') then
            CurrReport.Quit();
    end;

    var
        Log: Codeunit "LT ReadyMx Log";
}

reportextension 52388 "LT ReadyMx Ext Rdlc Ext" extends "LT ReadyMx Ext Rdlc"
{
    trigger OnPostReport()
    begin
        ExtLog.Step('XPost');
        if ExtLog.Quits('XPost') then
            CurrReport.Quit();
    end;

    var
        ExtLog: Codeunit "LT ReadyMx Log";
}

report 52394 "LT ReadyMx Ext Word"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultLayout = Word;
    WordLayout = './reports/document-ready/LtReadyMxExtWord.docx';

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 2));
            column(TextC; 'v') { }
        }
    }

    trigger OnPostReport()
    begin
        Log.Step('Post');
        if Log.Quits('Post') then
            CurrReport.Quit();
    end;

    var
        Log: Codeunit "LT ReadyMx Log";
}

reportextension 52389 "LT ReadyMx Ext Word Ext" extends "LT ReadyMx Ext Word"
{
    trigger OnPostReport()
    begin
        ExtLog.Step('XPost');
        if ExtLog.Quits('XPost') then
            CurrReport.Quit();
    end;

    var
        ExtLog: Codeunit "LT ReadyMx Log";
}
