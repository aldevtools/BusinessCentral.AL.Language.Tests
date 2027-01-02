// Fixtures for "Test Report Printer Answers" (TestReportPrinterAnswers.al): a report with three layouts,
// a log that keeps the values the events carry, one call per route, and manual subscribers that can write
// the values. Manual binding keeps them away from every other test. The other reports are those of
// ReportPrinterRowsFixtures.al and of the Base Application.
// The ids of the subscriber codeunits are part of the test: "LT RptPick Low" stands before
// "LT RptPick Platform Subs" and "LT RptPick High" stands after it.

report 59500 "LT RptPick Three"
{
    DefaultRenderingLayout = W1;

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
        layout(W1)
        {
            Type = Word;
            LayoutFile = './reports/report-events/LtRptPickW1.docx';
        }
        layout(W2)
        {
            Type = Word;
            LayoutFile = './reports/report-events/LtRptPickW2.docx';
        }
        layout(R1)
        {
            Type = RDLC;
            LayoutFile = './reports/report-events/LtRptPickR1.rdlc';
        }
    }
}

codeunit 59500 "LT RptPick Log"
{
    SingleInstance = true;

    var
        Trail: Text;
        Flags: Text;
        ReportNo: Integer;
        Route: Integer;

    // What the subscribers write in the next run, as a comma-separated list.
    procedure SetCall(NewReportNo: Integer; NewRoute: Integer; NewFlags: Text)
    begin
        ReportNo := NewReportNo;
        Route := NewRoute;
        Flags := ',' + NewFlags + ',';
        Trail := '';
    end;

    procedure Has(Flag: Text): Boolean
    begin
        exit(Flags.Contains(',' + Flag + ','));
    end;

    procedure Add(Token: Text)
    begin
        Trail += Token + ' ';
    end;

    procedure Take() Result: Text
    begin
        Result := Trail;
        Trail := '';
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

// One call of one route: 1 Run, 3 RunModal, 4 Execute. The test runs it with Codeunit.Run, so that an
// error is returned as text. The Base Application documents run for the first document of their kind.
codeunit 59501 "LT RptPick Call"
{
    trigger OnRun()
    var
        Log: Codeunit "LT RptPick Log";
        SalesHeader: Record "Sales Header";
        SalesInvoiceHeader: Record "Sales Invoice Header";
        ReportNo: Integer;
    begin
        ReportNo := Log.GetReportNo();
        case ReportNo of
            1302, 1303, 1304:
                begin
                    case ReportNo of
                        1302:
                            SalesHeader.SetRange("Document Type", SalesHeader."Document Type"::Order);
                        1303:
                            SalesHeader.SetRange("Document Type", SalesHeader."Document Type"::Invoice);
                        1304:
                            SalesHeader.SetRange("Document Type", SalesHeader."Document Type"::Quote);
                    end;
                    SalesHeader.FindFirst();
                    SalesHeader.SetRecFilter();
                    RunFor(ReportNo, SalesHeader);
                end;
            1306:
                begin
                    SalesInvoiceHeader.FindFirst();
                    SalesInvoiceHeader.SetRecFilter();
                    RunFor(ReportNo, SalesInvoiceHeader);
                end;
            else
                case Log.GetRoute() of
                    1:
                        Report.Run(ReportNo, false);
                    3:
                        Report.RunModal(ReportNo, false);
                    4:
                        Report.Execute(ReportNo, '');
                end;
        end;
    end;

    local procedure RunFor(ReportNo: Integer; Document: Variant)
    var
        Log: Codeunit "LT RptPick Log";
        RecRef: RecordRef;
    begin
        case Log.GetRoute() of
            1:
                Report.Run(ReportNo, false, false, Document);
            3:
                Report.RunModal(ReportNo, false, false, Document);
            4:
                begin
                    RecRef.GetTable(Document);
                    Report.Execute(ReportNo, '', RecRef);
                end;
        end;
    end;
}

codeunit 59504 "LT RptPick Low"
{
    EventSubscriberInstance = Manual;

    var
        Log: Codeunit "LT RptPick Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetPrinterName', '', false, false)]
    local procedure GetPrinterName(var PrinterName: Text[250])
    begin
        Log.Add('low(' + PrinterName + ')');
        PrinterName := 'LOW';
    end;
}

// The platform events of codeunit "Reporting Triggers", with the values they carry. Flags: 'name' and
// 'blank' write the printer name, 'tray' and 'traybad' write the paper trays.
codeunit 59505 "LT RptPick Platform Subs"
{
    EventSubscriberInstance = Manual;

    var
        Log: Codeunit "LT RptPick Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'SubstituteReport', '', false, false)]
    local procedure SubstituteReport(ReportId: Integer; RunMode: Option Normal,ParametersOnly,Execute,Print,SaveAs,RunModal)
    begin
        Log.Add('SUB(' + Format(ReportId, 0, 9) + ',' + Format(RunMode) + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'SelectReportLayoutCode', '', false, false)]
    local procedure SelectReportLayoutCode(var LayoutCode: Text; var LayoutType: Option "None",RDLC,Word,Excel,Custom)
    begin
        Log.Add('SLC(' + LayoutCode + ',' + Format(LayoutType) + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'HasCustomLayout', '', false, false)]
    local procedure HasCustomLayout(var LayoutType: Option "None",RDLC,Word,Excel,Custom)
    begin
        Log.Add('HCL(' + Format(LayoutType) + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'SelectedBuiltinLayoutType', '', false, false)]
    local procedure SelectedBuiltinLayoutType(var LayoutType: Option "None",RDLC,Word,Excel,Custom)
    begin
        Log.Add('SBL(' + Format(LayoutType) + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetPrinterName', '', false, false)]
    local procedure GetPrinterName(ReportID: Integer; var PrinterName: Text[250])
    begin
        Log.Add('GPN(' + Format(ReportID, 0, 9) + ',' + PrinterName + ')');
        if Log.Has('blank') then
            PrinterName := '';
        if Log.Has('name') then
            PrinterName := 'PROBE PRINTER';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetPaperTrayForReport', '', false, false)]
    local procedure GetPaperTrayForReport(var FirstPage: Integer; var DefaultPage: Integer; var LastPage: Integer)
    begin
        Log.Add('GPT(' + Format(FirstPage, 0, 9) + ',' + Format(DefaultPage, 0, 9) + ',' + Format(LastPage, 0, 9) + ')');
        if Log.Has('tray') then begin
            FirstPage := 3;
            DefaultPage := 4;
            LastPage := 5;
        end;
        if Log.Has('traybad') then begin
            FirstPage := -1;
            DefaultPage := 999999;
            LastPage := -2147483647;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'SetupPrinters', '', false, false)]
    local procedure SetupPrinters(var Printers: Dictionary of [Text[250], JsonObject])
    begin
        Log.Add('SP(' + Format(Printers.Count(), 0, 9) + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetFilename', '', false, false)]
    local procedure GetFilename()
    begin
        Log.Add('FN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentReady', '', false, false)]
    local procedure OnDocumentReady()
    begin
        Log.Add('RDY');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnIntermediateDocumentReady', '', false, false)]
    local procedure OnIntermediateDocumentReady()
    begin
        Log.Add('INT');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentDownload', '', false, false)]
    local procedure OnDocumentDownload()
    begin
        Log.Add('DL');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentPrintReady', '', false, false)]
    local procedure OnDocumentPrintReady(ObjectPayload: JsonObject)
    var
        Token: JsonToken;
        PrinterName: Text;
    begin
        if ObjectPayload.Get('printername', Token) then
            PrinterName := Token.AsValue().AsText();
        Log.Add('PRDY(' + PrinterName + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'ApplicationReportMergeStrategy', '', false, false)]
    local procedure ApplicationReportMergeStrategy(LayoutCode: Text)
    begin
        Log.Add('MS(' + LayoutCode + ')');
    end;
}

// The ReportManagement forwards. Flags: 'fname' and 'fblank' write the printer name, 'ftray' the trays.
codeunit 59506 "LT RptPick Forward Subs"
{
    EventSubscriberInstance = Manual;

    var
        Log: Codeunit "LT RptPick Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPrinterName', '', false, false)]
    local procedure OnAfterGetPrinterName(ReportID: Integer; var PrinterName: Text[250]; PrinterSelection: Record "Printer Selection")
    begin
        Log.Add('fPN(' + Format(ReportID, 0, 9) + ',' + PrinterName + ',ps=' + PrinterSelection."Printer Name" + '/' +
            Format(PrinterSelection."Report ID", 0, 9) + ')');
        if Log.Has('fblank') then
            PrinterName := '';
        if Log.Has('fname') then
            PrinterName := 'FWD PRINTER';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPaperTrayForReport', '', false, false)]
    local procedure OnAfterGetPaperTrayForReport(var FirstPage: Integer; var DefaultPage: Integer; var LastPage: Integer)
    begin
        Log.Add('fTR(' + Format(FirstPage, 0, 9) + ',' + Format(DefaultPage, 0, 9) + ',' + Format(LastPage, 0, 9) + ')');
        if Log.Has('ftray') then begin
            FirstPage := 6;
            DefaultPage := 7;
            LastPage := 8;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterSetupPrinters', '', false, false)]
    local procedure OnAfterSetupPrinters()
    begin
        Log.Add('fSP');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnGetFilename', '', false, false)]
    local procedure OnGetFilename()
    begin
        Log.Add('fFN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterDocumentDownload', '', false, false)]
    local procedure OnAfterDocumentDownload()
    begin
        Log.Add('fDL');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterDocumentPrintReady', '', false, false)]
    local procedure OnAfterDocumentPrintReady()
    begin
        Log.Add('fPRDY');
    end;
}

// A second OnAfterGetPrinterName subscriber, after the first one by codeunit id.
codeunit 59507 "LT RptPick Forward Late"
{
    EventSubscriberInstance = Manual;

    var
        Log: Codeunit "LT RptPick Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPrinterName', '', false, false)]
    local procedure OnAfterGetPrinterName(ReportID: Integer; var PrinterName: Text[250])
    begin
        Log.Add('late.fPN(' + Format(ReportID, 0, 9) + ',' + PrinterName + ')');
    end;
}

codeunit 59510 "LT RptPick High"
{
    EventSubscriberInstance = Manual;

    var
        Log: Codeunit "LT RptPick Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetPrinterName', '', false, false)]
    local procedure GetPrinterName(var PrinterName: Text[250])
    begin
        Log.Add('high(' + PrinterName + ')');
    end;
}
