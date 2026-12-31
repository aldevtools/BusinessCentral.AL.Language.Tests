codeunit 52162 "PNE Platform"
{
    EventSubscriberInstance = Manual;

    var
        L: Codeunit "PNE Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'SubstituteReport', '', false, false)]
    local procedure S1(ReportId: Integer)
    begin
        L.Add('SUB(' + Format(ReportId) + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'SelectReportLayoutCode', '', false, false)]
    local procedure S2(ObjectId: Integer; var LayoutCode: Text; var Success: Boolean)
    begin
        L.Add('SLC(' + Format(ObjectId) + ',' + LayoutCode + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'HasCustomLayout', '', false, false)]
    local procedure S3(ObjectID: Integer; var LayoutType: Option)
    begin
        L.Add('HCL(' + Format(ObjectID) + ',' + Format(LayoutType, 0, 9) + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'SelectedBuiltinLayoutType', '', false, false)]
    local procedure S4(ObjectID: Integer; var LayoutType: Option)
    begin
        L.Add('SBL(' + Format(ObjectID) + ',' + Format(LayoutType, 0, 9) + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetPrinterName', '', false, false)]
    local procedure S5(ReportID: Integer; var PrinterName: Text[250])
    begin
        L.Add('GPN(' + Format(ReportID) + ',' + PrinterName + ')');
        if L.Has('lpname') then
            PrinterName := 'PROBE PRINTER';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetPaperTrayForReport', '', false, false)]
    local procedure S6(ReportID: Integer; var FirstPage: Integer; var DefaultPage: Integer; var LastPage: Integer)
    begin
        L.Add('GPT(' + Format(ReportID) + ',' + Format(FirstPage) + Format(DefaultPage) + Format(LastPage) + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'SetupPrinters', '', false, false)]
    local procedure S7(var Printers: Dictionary of [Text[250], JsonObject])
    begin
        L.Add('SP(' + Format(Printers.Count()) + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetFilename', '', false, false)]
    local procedure S8(ReportID: Integer; Caption: Text[250]; FileExtension: Text[30]; var FileName: Text)
    begin
        L.Add('FN(' + Format(ReportID) + ',' + Caption + ',' + FileExtension + ',' + FileName + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentReady', '', false, false)]
    local procedure S9(ObjectId: Integer; ObjectPayload: JsonObject)
    begin
        L.Add('RDY(' + Format(ObjectId) + L.Pay(ObjectPayload) + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnIntermediateDocumentReady', '', false, false)]
    local procedure S10(ObjectId: Integer)
    begin
        L.Add('INT(' + Format(ObjectId) + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentDownload', '', false, false)]
    local procedure S11(ObjectId: Integer; ObjectPayload: JsonObject)
    begin
        L.Add('DL(' + Format(ObjectId) + L.Pay(ObjectPayload) + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentPrintReady', '', false, false)]
    local procedure S12(ObjectId: Integer; ObjectPayload: JsonObject)
    begin
        L.Add('PRDY(' + Format(ObjectId) + L.Pay(ObjectPayload) + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'ApplicationReportMergeStrategy', '', false, false)]
    local procedure S13(ObjectId: Integer; LayoutCode: Text)
    begin
        L.Add('MS(' + Format(ObjectId) + ',' + LayoutCode + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'FetchReportLayoutByCode', '', false, false)]
    local procedure S14(ObjectId: Integer; LayoutCode: Text)
    begin
        L.Add('FBL(' + Format(ObjectId) + ',' + LayoutCode + ')');
    end;
}

codeunit 52163 "PNE Forward"
{
    EventSubscriberInstance = Manual;

    var
        L: Codeunit "PNE Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPrinterName', '', false, false)]
    local procedure F1(ReportID: Integer; var PrinterName: Text[250]; PrinterSelection: Record "Printer Selection")
    begin
        L.Add('fPN(' + Format(ReportID) + ',' + PrinterName + ',' + PrinterSelection."Printer Name" + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPaperTrayForReport', '', false, false)]
    local procedure F2(ReportID: Integer; var FirstPage: Integer; var DefaultPage: Integer; var LastPage: Integer)
    begin
        L.Add('fTR(' + Format(ReportID) + ',' + Format(FirstPage) + Format(DefaultPage) + Format(LastPage) + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterSetupPrinters', '', false, false)]
    local procedure F3()
    begin
        L.Add('fSP');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnGetFilename', '', false, false)]
    local procedure F4()
    begin
        L.Add('fFN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterDocumentDownload', '', false, false)]
    local procedure F5()
    begin
        L.Add('fDL');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterDocumentPrintReady', '', false, false)]
    local procedure F6()
    begin
        L.Add('fPRDY');
    end;
}

codeunit 52164 "PNE fPN"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPrinterName', '', false, false)]
    local procedure F1(ReportID: Integer; var PrinterName: Text[250])
    var
        L: Codeunit "PNE Log";
    begin
        L.Add('fPN(' + Format(ReportID) + ',' + PrinterName + ')');
        if L.Has('fname') then
            PrinterName := 'PROBE PRINTER';
    end;
}

codeunit 52165 "PNE fTR"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPaperTrayForReport', '', false, false)]
    local procedure F2(ReportID: Integer; var FirstPage: Integer; var DefaultPage: Integer; var LastPage: Integer)
    var
        L: Codeunit "PNE Log";
    begin
        L.Add('fTR(' + Format(ReportID) + ',' + Format(FirstPage) + Format(DefaultPage) + Format(LastPage) + ')');
    end;
}

codeunit 52166 "PNE fFN"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnGetFilename', '', false, false)]
    local procedure F4(ReportID: Integer; FileExtension: Text[30]; var Filename: Text)
    var
        L: Codeunit "PNE Log";
    begin
        L.Add('fFN(' + Format(ReportID) + ',' + FileExtension + ',' + Filename + ')');
    end;
}

codeunit 52167 "PNE fPR"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterDocumentPrintReady', '', false, false)]
    local procedure F6(ObjectID: Integer; ObjectPayload: JsonObject; var Success: Boolean)
    var
        L: Codeunit "PNE Log";
    begin
        L.Add('fPRDY(' + Format(ObjectID) + ',' + Format(Success, 0, 9) + L.Pay(ObjectPayload) + ')');
    end;
}
