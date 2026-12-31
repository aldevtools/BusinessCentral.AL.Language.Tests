// Fixtures for "Test Report Events" (TestReportEvents.al): one report per layout kind, the call routes,
// and manual subscribers. Manual binding keeps them away from every other test of the app.

report 58980 "LT RptEv Rdlc"
{
    DefaultRenderingLayout = Layout1;

    dataset
    {
        dataitem(I; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(N; Number) { }
        }
    }

    rendering
    {
        layout(Layout1)
        {
            Type = RDLC;
            LayoutFile = './reports/report-events/LtRptEv.rdlc';
        }
    }
}

report 58981 "LT RptEv Word"
{
    DefaultRenderingLayout = Layout1;

    dataset
    {
        dataitem(I; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(N; Number) { }
        }
    }

    rendering
    {
        layout(Layout1)
        {
            Type = Word;
            LayoutFile = './reports/report-events/LtRptEv.docx';
        }
    }
}

report 58982 "LT RptEv Excel"
{
    DefaultRenderingLayout = Layout1;

    dataset
    {
        dataitem(I; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Number; Number) { }
        }
    }

    rendering
    {
        layout(Layout1)
        {
            Type = Excel;
            LayoutFile = './reports/report-events/LtRptEv.xlsx';
        }
    }
}

report 58983 "LT RptEv Processing"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(I; Integer)
        {
            DataItemTableView = where(Number = const(1));
        }
    }
}

codeunit 58861 "LT RptEv Log"
{
    SingleInstance = true;

    var
        Trail: Text;
        Change: Option "None",PrinterName,PaperTray,AddPrinter,DownloadSuccess;
        ReportNo: Integer;
        Route: Integer;

    procedure Reset()
    begin
        Trail := '';
        Change := Change::"None";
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

    procedure SetChange(NewChange: Option "None",PrinterName,PaperTray,AddPrinter,DownloadSuccess)
    begin
        Change := NewChange;
    end;

    procedure GetChange(): Integer
    begin
        exit(Change);
    end;

    procedure SetCall(NewReportNo: Integer; NewRoute: Integer)
    begin
        ReportNo := NewReportNo;
        Route := NewRoute;
    end;

    procedure GetReportNo(): Integer
    begin
        exit(ReportNo);
    end;

    procedure GetRoute(): Integer
    begin
        exit(Route);
    end;
}

// One call of one route. The test runs it with Codeunit.Run, so that an error is returned as text.
codeunit 58862 "LT RptEv Call"
{
    trigger OnRun()
    var
        Log: Codeunit "LT RptEv Log";
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        ReportNo: Integer;
    begin
        ReportNo := Log.GetReportNo();
        TempBlob.CreateOutStream(OutStr);
        case Log.GetRoute() of
            1:
                Report.Run(ReportNo, false);
            2:
                Report.RunModal(ReportNo, false);
            3:
                Report.Execute(ReportNo, '');
            4:
                Report.SaveAs(ReportNo, '', ReportFormat::Pdf, OutStr);
            5:
                Report.SaveAs(ReportNo, '', ReportFormat::Word, OutStr);
            6:
                Report.SaveAs(ReportNo, '', ReportFormat::Excel, OutStr);
            7:
                Report.SaveAs(ReportNo, '', ReportFormat::Html, OutStr);
            8:
                Report.SaveAs(ReportNo, '', ReportFormat::Xml, OutStr);
        end;
    end;
}

// The ReportManagement forwards. A token ends in "!" when the forward got another report id.
codeunit 58863 "LT RptEv Forward Subs"
{
    EventSubscriberInstance = Manual;

    var
        Log: Codeunit "LT RptEv Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPrinterName', '', false, false)]
    local procedure OnAfterGetPrinterName(ReportID: Integer; var PrinterName: Text[250])
    begin
        Log.Add('fPN(in=' + PrinterName + ')' + Mark(ReportID));
        if Log.GetChange() = 1 then
            PrinterName := 'PROBE PRINTER';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPaperTrayForReport', '', false, false)]
    local procedure OnAfterGetPaperTrayForReport(ReportID: Integer; var FirstPage: Integer; var DefaultPage: Integer; var LastPage: Integer)
    begin
        Log.Add(StrSubstNo('fTR(in=%1/%2/%3)', FirstPage, DefaultPage, LastPage) + Mark(ReportID));
        if Log.GetChange() = 2 then begin
            FirstPage := 7;
            DefaultPage := 8;
            LastPage := 9;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterSetupPrinters', '', false, false)]
    local procedure OnAfterSetupPrinters(var Printers: Dictionary of [Text[250], JsonObject])
    var
        EmptyPayload: JsonObject;
    begin
        Log.Add('fSP(in=' + Format(Printers.Count()) + ')');
        if Log.GetChange() = 3 then
            Printers.Add('PROBE PRINTER', EmptyPayload);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterDocumentDownload', '', false, false)]
    local procedure OnAfterDocumentDownload(ObjectId: Integer; ObjectPayload: JsonObject; var Success: Boolean)
    begin
        Log.Add('fDL(in=' + Format(Success, 0, 9) + ')' + Mark(ObjectId));
        if Log.GetChange() = 4 then
            Success := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterDocumentPrintReady', '', false, false)]
    local procedure OnAfterDocumentPrintReady()
    begin
        Log.Add('fPRDY');
    end;

    local procedure Mark(ReportID: Integer): Text
    begin
        if ReportID <> Log.GetReportNo() then
            exit('!');
    end;
}

// The platform events of codeunit "Reporting Triggers".
codeunit 58864 "LT RptEv Platform Subs"
{
    EventSubscriberInstance = Manual;

    var
        Log: Codeunit "LT RptEv Log";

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
    local procedure GetPrinterName()
    begin
        Log.Add('GPN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetPaperTrayForReport', '', false, false)]
    local procedure GetPaperTrayForReport()
    begin
        Log.Add('GPT');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'SetupPrinters', '', false, false)]
    local procedure SetupPrinters()
    begin
        Log.Add('SP');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'ApplicationReportMergeStrategy', '', false, false)]
    local procedure ApplicationReportMergeStrategy()
    begin
        Log.Add('MS');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetFilename', '', false, false)]
    local procedure GetFilename()
    begin
        Log.Add('FN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnIntermediateDocumentReady', '', false, false)]
    local procedure OnIntermediateDocumentReady()
    begin
        Log.Add('INT');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentReady', '', false, false)]
    local procedure OnDocumentReady()
    begin
        Log.Add('RDY');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentDownload', '', false, false)]
    local procedure OnDocumentDownload(ObjectPayload: JsonObject; var Success: Boolean)
    begin
        Log.Add('DL(in=' + Format(Success, 0, 9) + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentPrintReady', '', false, false)]
    local procedure OnDocumentPrintReady()
    begin
        Log.Add('PRDY');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'CustomDocumentMergerEx', '', false, false)]
    local procedure CustomDocumentMergerEx()
    begin
        Log.Add('CDM');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'FetchReportLayoutByCode', '', false, false)]
    local procedure FetchReportLayoutByCode()
    begin
        Log.Add('FRL');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'WordDocumentMergerAppMode', '', false, false)]
    local procedure WordDocumentMergerAppMode()
    begin
        Log.Add('WMA');
    end;

#if BC29PLUS
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetCompanyMetadata', '', false, false)]
    local procedure GetCompanyMetadata()
    begin
        Log.Add('GCM');
    end;
#endif
}
