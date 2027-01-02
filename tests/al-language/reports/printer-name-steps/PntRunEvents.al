// Subscribers to every platform event a report run raises, and reports with UseRequestPage = false (al-runner 12693).

codeunit 52291 "PNT Plat All"
{
    EventSubscriberInstance = Manual;

    var
        L: Codeunit "PNT Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetPrinterName', '', false, false)]
    local procedure OnName() begin L.Add('N'); end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetPaperTrayForReport', '', false, false)]
    local procedure OnTray() begin L.Add('T'); end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetFilename', '', false, false)]
    local procedure OnFile() begin L.Add('GF'); end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'ApplicationReportMergeStrategy', '', false, false)]
    local procedure OnStrategy() begin L.Add('M'); end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'SetupPrinters', '', false, false)]
    local procedure OnSetup() begin L.Add('S'); end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentReady', '', false, false)]
    local procedure OnReady() begin L.Add('R'); end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentDownload', '', false, false)]
    local procedure OnDownload() begin L.Add('D'); end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentPrintReady', '', false, false)]
    local procedure OnPrint() begin L.Add('P'); end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'CustomDocumentMergerEx', '', false, false)]
    local procedure OnMerger() begin L.Add('X'); end;
}

// The same events with what BC passes. An entry on a var parameter shows its value on entry.
codeunit 52292 "PNT Plat Args"
{
    EventSubscriberInstance = Manual;

    var
        L: Codeunit "PNT Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetFilename', '', false, false)]
    local procedure OnFile(ReportID: Integer; Caption: Text[250]; ObjectPayload: JsonObject; FileExtension: Text[30]; ReportRecordRef: RecordRef; var FileName: Text; var Success: Boolean)
    var
        RecordText: Text;
    begin
        if not RecordOf(ReportRecordRef, RecordText) then
            RecordText := 'none';
        L.Add(StrSubstNo('GF(%1,%2,%3,%4,%5,%6,%7)', ReportID, Caption, KeysOf(ObjectPayload), FileExtension, RecordText, FileName, Success));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'ApplicationReportMergeStrategy', '', false, false)]
    local procedure OnStrategy(ObjectId: Integer; LayoutCode: Text; var InApplication: Boolean)
    begin
        L.Add(StrSubstNo('M(%1,%2,%3)', ObjectId, LayoutCode, InApplication));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'SetupPrinters', '', false, false)]
    local procedure OnSetup(var Printers: Dictionary of [Text[250], JsonObject])
    begin
        L.Add(StrSubstNo('S(%1)', Printers.Count()));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentReady', '', false, false)]
    local procedure OnReady(ObjectId: Integer; ObjectPayload: JsonObject; var Success: Boolean)
    begin
        L.Add(StrSubstNo('R(%1,%2,%3)', ObjectId, TypeOf(ObjectPayload), Success));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentDownload', '', false, false)]
    local procedure OnDownload(ObjectId: Integer; ObjectPayload: JsonObject; var Success: Boolean)
    begin
        L.Add(StrSubstNo('D(%1,%2,%3)', ObjectId, TypeOf(ObjectPayload), Success));
    end;

    [TryFunction]
    local procedure RecordOf(Ref: RecordRef; var R: Text)
    begin
        R := StrSubstNo('%1/%2', Ref.Number(), Ref.GetView(false));
    end;

    local procedure KeysOf(Payload: JsonObject) R: Text
    var
        K: Text;
    begin
        foreach K in Payload.Keys() do
            R += K + ' ';
        exit(R.TrimEnd(' '));
    end;

    local procedure TypeOf(Payload: JsonObject): Text
    var
        T: JsonToken;
    begin
        if not Payload.Get('documenttype', T) then
            exit('no documenttype');
        exit(T.AsValue().AsText());
    end;
}

codeunit 52293 "PNT GetFile Set"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetFilename', '', false, false)]
    local procedure OnFile(var FileName: Text; var Success: Boolean)
    var
        L: Codeunit "PNT Log";
    begin
        L.Add('GFset');
        FileName := 'PntOut.pdf';
        Success := true;
    end;
}

codeunit 52294 "PNT Setup Arg"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'SetupPrinters', '', false, false)]
    local procedure OnSetup(var Printers: Dictionary of [Text[250], JsonObject])
    var
        L: Codeunit "PNT Log";
    begin
        L.Add(StrSubstNo('S(%1)', Printers.Count()));
    end;
}

codeunit 52295 "PNT Setup Add"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'SetupPrinters', '', false, false)]
    local procedure OnSetup(var Printers: Dictionary of [Text[250], JsonObject])
    var
        L: Codeunit "PNT Log";
        Printer: JsonObject;
        Trays: JsonArray;
        Tray: JsonObject;
    begin
        Tray.Add('papersourcekind', 1);
        Tray.Add('paperkind', 9);
        Trays.Add(Tray);
        Printer.Add('version', 1);
        Printer.Add('description', 'PNT');
        Printer.Add('papertrays', Trays);
        Printers.Add('PNT Printer', Printer);
        L.Add('Sadd');
    end;
}

// Binds the target of the log while OnGetFilename runs.
codeunit 52296 "PNT Binder File"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnGetFilename', '', false, false)]
    local procedure OnFile(ReportID: Integer)
    var
        L: Codeunit "PNT Log";
    begin
        L.Add('bo.OF');
        L.At('OF');
    end;
}

report 60157 "PNT No Page"
{
    DefaultRenderingLayout = Lay;
    UseRequestPage = false;
    dataset
    {
        dataitem(A; "PNT Row")
        {
            column(N; No) { }
            trigger OnAfterGetRecord() begin L.Add('A'); end;
        }
    }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'PntFalseL.rdlc'; } }
    trigger OnPreReport() begin L.Add('PRE'); end;
    trigger OnPostReport() begin L.Add('POST'); end;
    var
        L: Codeunit "PNT Log";
}

report 60158 "PNT Word No Page"
{
    DefaultRenderingLayout = Lay;
    UseRequestPage = false;
    dataset
    {
        dataitem(A; "PNT Row")
        {
            column(N; No) { }
            trigger OnAfterGetRecord() begin L.Add('A'); end;
        }
    }
    rendering { layout(Lay) { Type = Word; LayoutFile = 'PntWFalse.docx'; } }
    trigger OnPreReport() begin L.Add('PRE'); end;
    trigger OnPostReport() begin L.Add('POST'); end;
    var
        L: Codeunit "PNT Log";
}
