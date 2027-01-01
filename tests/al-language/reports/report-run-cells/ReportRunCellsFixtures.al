// Table, reports, trail and hand-bound subscribers for "Test Report Run Cells" (TestReportRunCells.al).
// Manual binding keeps the subscribers away from every other test; what a subscriber changes or reads
// beyond the trail is switched on by the test. The layout files are copies of those in ../report-events.

table 59560 "LT RptRc Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; No; Integer) { }
    }
    keys { key(PK; No) { } }
}

report 59561 "LT RptRc Rdlc"
{
    DefaultRenderingLayout = Layout1;

    dataset
    {
        dataitem(T; "LT RptRc Row")
        {
            column(N; No) { }

            trigger OnPreDataItem()
            begin
                Log.Add('Tdi');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('Tagr');
            end;
        }
    }

    requestpage
    {
        layout { area(Content) { } }
    }

    rendering
    {
        layout(Layout1)
        {
            Type = RDLC;
            LayoutFile = './reports/report-run-cells/LtRptRcRdlc.rdlc';
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('Tpre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('Tpost');
    end;

    var
        Log: Codeunit "LT RptRc Log";
}

report 59562 "LT RptRc Word"
{
    DefaultRenderingLayout = Layout1;

    dataset
    {
        dataitem(T; "LT RptRc Row")
        {
            column(N; No) { }

            trigger OnPreDataItem()
            begin
                Log.Add('Tdi');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('Tagr');
            end;
        }
    }

    requestpage
    {
        layout { area(Content) { } }
    }

    rendering
    {
        layout(Layout1)
        {
            Type = Word;
            LayoutFile = './reports/report-run-cells/LtRptRcWord.docx';
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('Tpre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('Tpost');
    end;

    var
        Log: Codeunit "LT RptRc Log";
}

// Captions of 246, 247, 250, 251 and 256 characters: '0123456789' repeated.
report 59563 "LT RptRc Cap246"
{
    Caption = '012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345';
    DefaultRenderingLayout = Layout1;
    UseRequestPage = false;

    dataset { dataitem(T; "LT RptRc Row") { column(N; No) { } } }

    rendering
    {
        layout(Layout1)
        {
            Type = RDLC;
            LayoutFile = './reports/report-run-cells/LtRptRcCap246.rdlc';
        }
    }
}

report 59564 "LT RptRc Cap247"
{
    Caption = '0123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456';
    DefaultRenderingLayout = Layout1;
    UseRequestPage = false;

    dataset { dataitem(T; "LT RptRc Row") { column(N; No) { } } }

    rendering
    {
        layout(Layout1)
        {
            Type = RDLC;
            LayoutFile = './reports/report-run-cells/LtRptRcCap247.rdlc';
        }
    }
}

report 59565 "LT RptRc Cap250"
{
    Caption = '0123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789';
    DefaultRenderingLayout = Layout1;
    UseRequestPage = false;

    dataset { dataitem(T; "LT RptRc Row") { column(N; No) { } } }

    rendering
    {
        layout(Layout1)
        {
            Type = RDLC;
            LayoutFile = './reports/report-run-cells/LtRptRcCap250.rdlc';
        }
    }
}

report 59566 "LT RptRc Cap251"
{
    Caption = '01234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890';
    DefaultRenderingLayout = Layout1;
    UseRequestPage = false;

    dataset { dataitem(T; "LT RptRc Row") { column(N; No) { } } }

    rendering
    {
        layout(Layout1)
        {
            Type = RDLC;
            LayoutFile = './reports/report-run-cells/LtRptRcCap251.rdlc';
        }
    }
}

report 59567 "LT RptRc Cap256"
{
    Caption = '0123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345';
    DefaultRenderingLayout = Layout1;
    UseRequestPage = false;

    dataset { dataitem(T; "LT RptRc Row") { column(N; No) { } } }

    rendering
    {
        layout(Layout1)
        {
            Type = RDLC;
            LayoutFile = './reports/report-run-cells/LtRptRcCap256.rdlc';
        }
    }
}

report 59568 "LT RptRc Slash"
{
    Caption = 'A/B';
    DefaultRenderingLayout = Layout1;
    UseRequestPage = false;

    dataset { dataitem(T; "LT RptRc Row") { column(N; No) { } } }

    rendering
    {
        layout(Layout1)
        {
            Type = RDLC;
            LayoutFile = './reports/report-run-cells/LtRptRcSlash.rdlc';
        }
    }
}

report 59569 "LT RptRc Plain"
{
    Caption = 'Own Caption';
    DefaultRenderingLayout = Layout1;
    UseRequestPage = false;

    dataset { dataitem(T; "LT RptRc Row") { column(N; No) { } } }

    rendering
    {
        layout(Layout1)
        {
            Type = RDLC;
            LayoutFile = './reports/report-run-cells/LtRptRcPlain.rdlc';
        }
    }
}

codeunit 59561 "LT RptRc Log"
{
    SingleInstance = true;

    var
        Seen: Dictionary of [Text, Text];
        Trail: Text;
        Switches: Text;
        ReportNo: Integer;
        Route: Integer;
        ViewNo: Integer;

    procedure Reset()
    begin
        Trail := '';
        Switches := '';
        Clear(Seen);
    end;

    procedure Add(Token: Text)
    begin
        Trail += Token + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Trail;
        Trail := '';
    end;

    procedure HasToken(Token: Text): Boolean
    begin
        exit(Trail.Contains(Token + ';'));
    end;

    procedure SetSwitches(NewSwitches: Text)
    begin
        Switches := NewSwitches;
    end;

    procedure On(Switch: Text): Boolean
    begin
        exit(Switches.Contains(Switch));
    end;

    procedure See(Name: Text; Value: Text)
    begin
        Seen.Set(Name, Value);
    end;

    procedure Saw(Name: Text) Result: Text
    begin
        if not Seen.Get(Name, Result) then
            Result := '<not seen>';
    end;

    procedure SetCall(NewReportNo: Integer; NewRoute: Integer; NewViewNo: Integer)
    begin
        ReportNo := NewReportNo;
        Route := NewRoute;
        ViewNo := NewViewNo;
    end;

    procedure GetCall(var OutReportNo: Integer; var OutRoute: Integer; var OutViewNo: Integer)
    begin
        OutReportNo := ReportNo;
        OutRoute := Route;
        OutViewNo := ViewNo;
    end;
}

// One call of one route. The test runs it with Codeunit.Run, so that an error is returned as text.
// Routes: 1 Report.Run; 2 variable Run; 3 variable RunModal; 4 variable RunModal with a shown request
// page; 5 Report.RunModal with a record; 6 Report.Run with temporary records 7 and 8; 7 Report.Execute
// with a RecordRef filtered to No 2; 8 Report.Run with a record.
codeunit 59565 "LT RptRc Call"
{
    trigger OnRun()
    var
        Row: Record "LT RptRc Row";
        TempRow: Record "LT RptRc Row" temporary;
        Log: Codeunit "LT RptRc Log";
        RecRef: RecordRef;
        ReportNo: Integer;
        Route: Integer;
        ViewNo: Integer;
        Parameters: Text;
    begin
        Log.GetCall(ReportNo, Route, ViewNo);
        case Route of
            1:
                Report.Run(ReportNo, false);
            2, 3, 4:
                RunVariable(ReportNo, Route, ViewNo);
            5:
                begin
                    Row.Get(2);
                    Report.RunModal(ReportNo, false, false, Row);
                end;
            6:
                begin
                    TempRow.No := 7;
                    TempRow.Insert();
                    TempRow.No := 8;
                    TempRow.Insert();
                    Report.Run(ReportNo, false, false, TempRow);
                end;
            7:
                begin
                    Row.SetRange(No, 2);
                    RecRef.GetTable(Row);
                    Parameters := '<?xml version="1.0" standalone="yes"?><ReportParameters name="x" id="' + Format(ReportNo, 0, 9) +
                        '"><DataItems><DataItem name="T">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
                    Report.Execute(ReportNo, Parameters, RecRef);
                end;
            8:
                begin
                    Row.Get(2);
                    Report.Run(ReportNo, false, false, Row);
                end;
        end;
    end;

    // ViewNo 0: no SetTableView; else SetTableView filtered to that No.
    local procedure RunVariable(ReportNo: Integer; Route: Integer; ViewNo: Integer)
    var
        Row: Record "LT RptRc Row";
        Rdlc: Report "LT RptRc Rdlc";
        Word: Report "LT RptRc Word";
    begin
        if ViewNo <> 0 then
            Row.SetRange(No, ViewNo);
        if ReportNo = Report::"LT RptRc Word" then begin
            Word.UseRequestPage(Route = 4);
            if ViewNo <> 0 then
                Word.SetTableView(Row);
            if Route = 2 then
                Word.Run()
            else
                Word.RunModal();
        end else begin
            Rdlc.UseRequestPage(Route = 4);
            if ViewNo <> 0 then
                Rdlc.SetTableView(Row);
            if Route = 2 then
                Rdlc.Run()
            else
                Rdlc.RunModal();
        end;
    end;
}

// The platform events of codeunit "Reporting Triggers". Switches: "name" sets a printer name;
// "pp:<payload>" adds printers; "read", "text", "copy", "pay" read the document in OnDocumentReady
// (with "platform"), "read" and "copy" also in OnDocumentDownload; "file" records the GetFilename
// arguments; "len" records the caption lengths.
codeunit 59562 "LT RptRc Platform Subs"
{
    EventSubscriberInstance = Manual;

    var
        Log: Codeunit "LT RptRc Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'SubstituteReport', '', false, false)]
    local procedure SubstituteReport()
    begin
        Log.Add('SUB');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'SelectReportLayoutCode', '', false, false)]
    local procedure SelectReportLayoutCode()
    begin
        Log.Add('SLC');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'HasCustomLayout', '', false, false)]
    local procedure HasCustomLayout()
    begin
        Log.Add('HCL');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'SelectedBuiltinLayoutType', '', false, false)]
    local procedure SelectedBuiltinLayoutType()
    begin
        Log.Add('SBL');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetPrinterName', '', false, false)]
    local procedure GetPrinterName(ReportID: Integer; var PrinterName: Text[250])
    begin
        Log.Add('GPN');
        if Log.On('name') then
            PrinterName := 'PROBE PRINTER';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetPaperTrayForReport', '', false, false)]
    local procedure GetPaperTrayForReport()
    begin
        Log.Add('GPT');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'SetupPrinters', '', false, false)]
    local procedure SetupPrinters(var Printers: Dictionary of [Text[250], JsonObject])
    var
        Tray: Text;
        Good: Text;
    begin
        Log.Add('SP');
        if not Log.On('pp:') then
            exit;
        Tray := '{"papersourcekind":"AutomaticFeed","paperkind":"A4"}';
        Good := '{"version":1,"papertrays":[' + Tray + ']}';
        case true of
            Log.On('pp:nover'):
                Put(Printers, 'PROBE PRINTER', '{"papertrays":[' + Tray + ']}');
            Log.On('pp:ver0'):
                Put(Printers, 'PROBE PRINTER', '{"version":0,"papertrays":[' + Tray + ']}');
            Log.On('pp:ver2'):
                Put(Printers, 'PROBE PRINTER', '{"version":2,"papertrays":[' + Tray + ']}');
            Log.On('pp:notrays'):
                Put(Printers, 'PROBE PRINTER', '{"version":1}');
            Log.On('pp:emptytrays'):
                Put(Printers, 'PROBE PRINTER', '{"version":1,"papertrays":[]}');
            Log.On('pp:many'):
                Put(Printers, 'PROBE PRINTER', '{"version":1,"papertrays":[' + Tray + ',{"papersourcekind":"Upper","paperkind":"Letter"},{"papersourcekind":"Lower","paperkind":"A5"}]}');
            Log.On('pp:twogood'):
                begin
                    Put(Printers, 'PROBE PRINTER', Good);
                    Put(Printers, 'SECOND PRINTER', Good);
                end;
            Log.On('pp:twobad'):
                begin
                    Put(Printers, 'PROBE PRINTER', Good);
                    Put(Printers, 'SECOND PRINTER', '{}');
                end;
        end;
    end;

    local procedure Put(var Printers: Dictionary of [Text[250], JsonObject]; Name: Text[250]; Json: Text)
    var
        Payload: JsonObject;
    begin
        Payload.ReadFrom(Json);
        Printers.Add(Name, Payload);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'ApplicationReportMergeStrategy', '', false, false)]
    local procedure ApplicationReportMergeStrategy()
    begin
        Log.Add('MS');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetFilename', '', false, false)]
    local procedure GetFilenameWithoutParameters()
    begin
        // True when the forward OnGetFilename has run already.
        Log.See('parameterless', Format(Log.HasToken('fFN'), 0, 9));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetFilename', '', false, false)]
    local procedure GetFilename(ReportID: Integer; Caption: Text[250]; var Filename: Text; ReportRecordRef: RecordRef)
    var
        Look: Codeunit "LT RptRc Look";
    begin
        Log.Add('FN');
        if Log.On('file') then
            Log.See('platform', 'cap=' + Caption + ';file=' + Filename + ';ref=' + Look.Describe(ReportRecordRef));
        if Log.On('len') then
            Log.See('platform', Look.Lengths(Caption, Filename));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnIntermediateDocumentReady', '', false, false)]
    local procedure OnIntermediateDocumentReady()
    begin
        Log.Add('INT');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentReady', '', false, false)]
    local procedure OnDocumentReady(ObjectId: Integer; ObjectPayload: JsonObject; DocumentStream: InStream; var Success: Boolean)
    var
        Look: Codeunit "LT RptRc Look";
    begin
        Log.Add('RDY');
        if Log.On('platform') then
            Look.Document(ObjectPayload, DocumentStream);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentDownload', '', false, false)]
    local procedure OnDocumentDownload(ObjectPayload: JsonObject; DocumentStream: InStream; var Success: Boolean)
    var
        Look: Codeunit "LT RptRc Look";
    begin
        Log.Add('DL(in=' + Format(Success, 0, 9) + ')');
        Look.Download(DocumentStream);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentPrintReady', '', false, false)]
    local procedure OnDocumentPrintReady(ObjectPayload: JsonObject; DocumentStream: InStream; var Success: Boolean)
    begin
        Log.Add('PRDY(in=' + Format(Success, 0, 9) + ')');
    end;
}

// The ReportManagement forwards. With "forward" on, OnAfterDocumentReady reads the document.
codeunit 59563 "LT RptRc Forward Subs"
{
    EventSubscriberInstance = Manual;

    var
        Log: Codeunit "LT RptRc Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPrinterName', '', false, false)]
    local procedure OnAfterGetPrinterName()
    begin
        Log.Add('fPN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPaperTrayForReport', '', false, false)]
    local procedure OnAfterGetPaperTrayForReport()
    begin
        Log.Add('fTR');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterSetupPrinters', '', false, false)]
    local procedure OnAfterSetupPrinters()
    begin
        Log.Add('fSP');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnGetFilename', '', false, false)]
    local procedure OnGetFilename(ReportID: Integer; Caption: Text[250]; var Filename: Text; ReportRecordRef: RecordRef)
    var
        Look: Codeunit "LT RptRc Look";
    begin
        Log.Add('fFN');
        if Log.On('file') then
            Log.See('forward', 'cap=' + Caption + ';file=' + Filename + ';ref=' + Look.Describe(ReportRecordRef));
        if Log.On('len') then
            Log.See('forward', Look.Lengths(Caption, Filename));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterDocumentReady', '', false, false)]
    local procedure OnAfterDocumentReady(ObjectId: Integer; ObjectPayload: JsonObject; DocumentStream: InStream; var Success: Boolean)
    var
        Look: Codeunit "LT RptRc Look";
    begin
        if Log.On('forward') then
            Look.Document(ObjectPayload, DocumentStream);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterDocumentDownload', '', false, false)]
    local procedure OnAfterDocumentDownload(var Success: Boolean)
    begin
        Log.Add('fDL(in=' + Format(Success, 0, 9) + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterDocumentPrintReady', '', false, false)]
    local procedure OnAfterDocumentPrintReady()
    begin
        Log.Add('fPRDY');
    end;
}

// What the subscribers read of their arguments.
codeunit 59564 "LT RptRc Look"
{
    var
        Log: Codeunit "LT RptRc Log";

    // Adds LOOK to the trail and records what the switched-on read saw.
    procedure Document(Payload: JsonObject; InS: InStream)
    var
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        Copied: InStream;
        Token: JsonToken;
        Json: Text;
    begin
        Log.Add('LOOK');
        if Log.On('read') then begin
            Log.See('eos', Format(InS.EOS(), 0, 9));
            Log.See('length', Format(InS.Length(), 0, 9));
            Log.See('bytes', Bytes(InS, 5));
            Log.See('eosafter', Format(InS.EOS(), 0, 9));
        end;
        if Log.On('text') then begin
            Log.See('text', ReadFive(InS));
            Log.See('eosafter', Format(InS.EOS(), 0, 9));
        end;
        if Log.On('copy') then begin
            TempBlob.CreateOutStream(OutStr);
            CopyStream(OutStr, InS);
            TempBlob.CreateInStream(Copied);
            Log.See('copylength', Format(TempBlob.Length(), 0, 9));
            Log.See('copybytes', Bytes(Copied, 5));
            TempBlob.CreateInStream(Copied);
            Log.See('copytext', ReadFive(Copied));
        end;
        if Log.On('pay') then begin
            if Payload.Get('documenttype', Token) then
                Token.WriteTo(Json)
            else
                Json := 'none';
            Log.See('documenttype', Json);
            Log.See('keys', Format(Payload.Keys().Count(), 0, 9));
        end;
    end;

    procedure Download(InS: InStream)
    var
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        Copied: InStream;
    begin
        if Log.On('read') then
            Log.See('download', Bytes(InS, 4));
        if Log.On('copy') then begin
            TempBlob.CreateOutStream(OutStr);
            CopyStream(OutStr, InS);
            TempBlob.CreateInStream(Copied);
            Log.See('download', Bytes(Copied, 4));
        end;
    end;

    local procedure Bytes(var InS: InStream; HowMany: Integer) Result: Text
    var
        OneByte: Byte;
        K: Integer;
        ReadCount: Integer;
    begin
        for K := 1 to HowMany do begin
            OneByte := 0;
            ReadCount := InS.Read(OneByte);
            Result += Format(ReadCount) + ':' + Format(OneByte, 0, 9) + ',';
        end;
    end;

    local procedure ReadFive(var InS: InStream): Text
    var
        Value: Text;
        ReadCount: Integer;
    begin
        ReadCount := InS.ReadText(Value, 5);
        exit('n=' + Format(ReadCount) + ' t=' + Value);
    end;

    procedure Lengths(Caption: Text; Filename: Text): Text
    begin
        exit('caplen=' + Format(StrLen(Caption)) + ' captail=' + Tail(Caption) +
            ' filelen=' + Format(StrLen(Filename)) + ' filetail=' + Tail(Filename));
    end;

    local procedure Tail(Value: Text): Text
    begin
        if StrLen(Value) <= 12 then
            exit(Value);
        exit(CopyStr(Value, StrLen(Value) - 11));
    end;

    // '0' for a RecordRef that is not open; else table, filters, count, position, temporary, view.
    procedure Describe(RecRef: RecordRef): Text
    begin
        if RecRef.Number() = 0 then
            exit('0');
        exit(Format(RecRef.Number()) + '|' + RecRef.GetFilters() + '|n' + Format(RecRef.Count()) + '|' +
            RecRef.GetPosition(false) + '|t' + Format(RecRef.IsTemporary(), 0, 9) + '|' + RecRef.GetView(false));
    end;
}
