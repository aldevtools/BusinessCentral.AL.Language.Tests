// Fixtures for "Test Report Printer Rows" (TestReportPrinterRows.al): reports, one call per route, a
// trail of report events, and manual subscribers. Manual binding keeps them away from every other test.
// The layout files are those of the report event tests in this folder.

report 58890 "LT RptPrn Rdlc"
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
            LayoutFile = './reports/report-events/LtRptPrn.rdlc';
        }
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT RptPrn Log";
    begin
        Log.PreReport();
    end;

    trigger OnPostReport()
    var
        Log: Codeunit "LT RptPrn Log";
    begin
        Log.Add('POST');
    end;
}

report 58891 "LT RptPrn Word"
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
            LayoutFile = './reports/report-events/LtRptPrn.docx';
        }
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT RptPrn Log";
    begin
        Log.PreReport();
    end;

    trigger OnPostReport()
    var
        Log: Codeunit "LT RptPrn Log";
    begin
        Log.Add('POST');
    end;
}

report 58892 "LT RptPrn Processing"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(I; Integer)
        {
            DataItemTableView = where(Number = const(1));
        }
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT RptPrn Log";
    begin
        Log.PreReport();
    end;

    trigger OnPostReport()
    var
        Log: Codeunit "LT RptPrn Log";
    begin
        Log.Add('POST');
    end;
}

codeunit 58893 "LT RptPrn Log"
{
    SingleInstance = true;

    var
        Trail: Text;
        ReportNo: Integer;
        Route: Integer;
        LateRowAt: Option "Never","PreReport","SubstituteReport";

    procedure Reset()
    begin
        Trail := '';
        LateRowAt := LateRowAt::"Never";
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

    procedure InsertRowAtPreReport()
    begin
        LateRowAt := LateRowAt::"PreReport";
    end;

    procedure InsertRowAtSubstituteReport()
    begin
        LateRowAt := LateRowAt::"SubstituteReport";
    end;

    procedure PreReport()
    begin
        Add('PRE');
        if LateRowAt = LateRowAt::"PreReport" then
            InsertLateRow();
    end;

    procedure SubstituteReport()
    begin
        Add('SUB');
        if LateRowAt = LateRowAt::"SubstituteReport" then
            InsertLateRow();
    end;

    // A row of the current user for the report that runs, inserted during the run.
    local procedure InsertLateRow()
    var
        PrinterSelection: Record "Printer Selection";
    begin
        LateRowAt := LateRowAt::"Never";
        PrinterSelection."User ID" := CopyStr(UserId(), 1, MaxStrLen(PrinterSelection."User ID"));
        PrinterSelection."Report ID" := ReportNo;
        PrinterSelection."Printer Name" := 'P-A';
        PrinterSelection.Insert(false);
        Add('ins');
    end;
}

// One call of one route. The test runs it with Codeunit.Run, so that an error is returned as text.
codeunit 58894 "LT RptPrn Call"
{
    trigger OnRun()
    var
        Log: Codeunit "LT RptPrn Log";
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
                Report.Print(ReportNo, '');
            5:
                Report.SaveAs(ReportNo, '', ReportFormat::Pdf, OutStr);
            7:
                Report.Run(ReportNo, true);
            9:
                Report.Print(ReportNo, '', 'ARG PRINTER');
        end;
        if TempBlob.Length() > 0 then
            Log.Add('out');
    end;
}

// The ReportManagement forwards.
codeunit 58895 "LT RptPrn Forward Subs"
{
    EventSubscriberInstance = Manual;

    var
        Log: Codeunit "LT RptPrn Log";

    // fPN(name|user of the row,report of the row): "me" is the current user, "r" the report that runs.
    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPrinterName', '', false, false)]
    local procedure OnAfterGetPrinterName(ReportID: Integer; var PrinterName: Text[250]; PrinterSelection: Record "Printer Selection")
    var
        RowUser: Text;
        RowReport: Text;
    begin
        if PrinterSelection."User ID" = UserId() then
            RowUser := 'me'
        else
            RowUser := PrinterSelection."User ID";
        if PrinterSelection."Report ID" = Log.GetReportNo() then
            RowReport := 'r'
        else
            RowReport := Format(PrinterSelection."Report ID", 0, 9);
        Log.Add('fPN(' + PrinterName + '|' + RowUser + ',' + RowReport + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPaperTrayForReport', '', false, false)]
    local procedure OnAfterGetPaperTrayForReport()
    begin
        Log.Add('fTR');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterSetupPrinters', '', false, false)]
    local procedure OnAfterSetupPrinters(var Printers: Dictionary of [Text[250], JsonObject])
    begin
        Log.Add('fSP' + Format(Printers.Count()));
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

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterHasCustomLayout', '', false, false)]
    local procedure OnAfterHasCustomLayout(var LayoutType: Option "None",RDLC,Word,Excel,Custom)
    begin
        if LayoutType <> LayoutType::"None" then
            Log.Add('fHCL=' + Format(LayoutType));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnSelectReportLayoutCode', '', false, false)]
    local procedure OnSelectReportLayoutCode()
    begin
        Log.Add('fSLC');
    end;
}

// The platform events of codeunit "Reporting Triggers".
codeunit 58896 "LT RptPrn Platform Subs"
{
    EventSubscriberInstance = Manual;

    var
        Log: Codeunit "LT RptPrn Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'SubstituteReport', '', false, false)]
    local procedure SubstituteReport()
    begin
        Log.SubstituteReport();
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

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentReady', '', false, false)]
    local procedure OnDocumentReady()
    begin
        Log.Add('RDY');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentDownload', '', false, false)]
    local procedure OnDocumentDownload()
    begin
        Log.Add('DL');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnIntermediateDocumentReady', '', false, false)]
    local procedure OnIntermediateDocumentReady()
    begin
        Log.Add('INT');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentPrintReady', '', false, false)]
    local procedure OnDocumentPrintReady(ObjectPayload: JsonObject)
    var
        Token: JsonToken;
        PrinterName: Text;
    begin
        if ObjectPayload.Get('printername', Token) then
            PrinterName := Token.AsValue().AsText();
        Log.Add('PRDY pn=' + PrinterName);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'CustomDocumentMergerEx', '', false, false)]
    local procedure CustomDocumentMergerEx()
    begin
        Log.Add('CDM');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'FetchReportLayoutByCode', '', false, false)]
    local procedure FetchReportLayoutByCode()
    begin
        Log.Add('FETCH');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetFilename', '', false, false)]
    local procedure GetFilename()
    begin
        Log.Add('FN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'ApplicationReportMergeStrategy', '', false, false)]
    local procedure ApplicationReportMergeStrategy()
    begin
        Log.Add('MS');
    end;
}
