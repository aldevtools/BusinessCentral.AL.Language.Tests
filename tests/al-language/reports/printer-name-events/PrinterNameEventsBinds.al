// The subscribers are all manual. "PNE Binds" binds them by key, from a test, from OnPreReport of a report, or
// from a subscriber during its own event, and unbinds what it bound.

codeunit 52151 "PNE Binds"
{
    SingleInstance = true;

    var
        BP: Codeunit "PNE BindP";
        BF: Codeunit "PNE BindF";
        TSP: Codeunit "PNE T SP";
        TDL: Codeunit "PNE T DL";
        TFN: Codeunit "PNE T FN";
        TPR: Codeunit "PNE T PR";
        TSLC: Codeunit "PNE T SLC";
        TFBL: Codeunit "PNE T FBL";
        TGPT: Codeunit "PNE T GPT";
        TGPN: Codeunit "PNE T GPN";
        LP: Codeunit "PNE Platform";
        LF: Codeunit "PNE Forward";
        FPN: Codeunit "PNE fPN";
        FTR: Codeunit "PNE fTR";
        FFN: Codeunit "PNE fFN";
        FPR: Codeunit "PNE fPR";
        P250: Codeunit "PNE P250";
        PT: Codeunit "PNE PText";
        P100: Codeunit "PNE P100";
        P300: Codeunit "PNE P300";
        F250: Codeunit "PNE F250";
        FT: Codeunit "PNE FText";
        F100: Codeunit "PNE F100";
        F300: Codeunit "PNE F300";
        OPR: Codeunit "PNE Obs";
        Bound: List of [Text];

    procedure BindList(Keys: Text)
    var
        K: Text;
    begin
        if Keys = '' then
            exit;
        foreach K in Keys.Split('+') do
            One(K, true);
    end;

    procedure UnbindAll()
    var
        K: Text;
    begin
        foreach K in Bound do
            One(K, false);
        Clear(Bound);
    end;

    local procedure One(K: Text; On: Boolean)
    begin
        if On then begin
            if Bound.Contains(K) then
                exit;
            Bound.Add(K);
        end;
        case K of
            'bP':
                if On then BindSubscription(BP) else UnbindSubscription(BP);
            'bF':
                if On then BindSubscription(BF) else UnbindSubscription(BF);
            'tSP':
                if On then BindSubscription(TSP) else UnbindSubscription(TSP);
            'tDL':
                if On then BindSubscription(TDL) else UnbindSubscription(TDL);
            'tFN':
                if On then BindSubscription(TFN) else UnbindSubscription(TFN);
            'tPR':
                if On then BindSubscription(TPR) else UnbindSubscription(TPR);
            'tSLC':
                if On then BindSubscription(TSLC) else UnbindSubscription(TSLC);
            'tFBL':
                if On then BindSubscription(TFBL) else UnbindSubscription(TFBL);
            'tGPT':
                if On then BindSubscription(TGPT) else UnbindSubscription(TGPT);
            'tGPN':
                if On then BindSubscription(TGPN) else UnbindSubscription(TGPN);
            'LP':
                if On then BindSubscription(LP) else UnbindSubscription(LP);
            'LF':
                if On then BindSubscription(LF) else UnbindSubscription(LF);
            'fPN':
                if On then BindSubscription(FPN) else UnbindSubscription(FPN);
            'fTR':
                if On then BindSubscription(FTR) else UnbindSubscription(FTR);
            'fFN':
                if On then BindSubscription(FFN) else UnbindSubscription(FFN);
            'fPR':
                if On then BindSubscription(FPR) else UnbindSubscription(FPR);
            'P250':
                if On then BindSubscription(P250) else UnbindSubscription(P250);
            'PT':
                if On then BindSubscription(PT) else UnbindSubscription(PT);
            'P100':
                if On then BindSubscription(P100) else UnbindSubscription(P100);
            'P300':
                if On then BindSubscription(P300) else UnbindSubscription(P300);
            'F250':
                if On then BindSubscription(F250) else UnbindSubscription(F250);
            'FT':
                if On then BindSubscription(FT) else UnbindSubscription(FT);
            'F100':
                if On then BindSubscription(F100) else UnbindSubscription(F100);
            'F300':
                if On then BindSubscription(F300) else UnbindSubscription(F300);
            'OPR':
                if On then BindSubscription(OPR) else UnbindSubscription(OPR);
        end;
    end;
}

codeunit 52152 "PNE BindP"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetPrinterName', '', false, false)]
    local procedure S(ReportID: Integer; var PrinterName: Text[250])
    var
        L: Codeunit "PNE Log";
        B: Codeunit "PNE Binds";
    begin
        L.Add('b.GPN(' + Format(ReportID) + ',' + PrinterName + ')');
        if L.Has('name') then
            PrinterName := 'PROBE PRINTER';
        B.BindList(L.Value('x='));
    end;
}

codeunit 52153 "PNE BindF"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPrinterName', '', false, false)]
    local procedure S(ReportID: Integer; var PrinterName: Text[250])
    var
        L: Codeunit "PNE Log";
        B: Codeunit "PNE Binds";
    begin
        L.Add('b.fPN(' + Format(ReportID) + ',' + PrinterName + ')');
        if L.Has('name') then
            PrinterName := 'PROBE PRINTER';
        B.BindList(L.Value('x='));
    end;
}

codeunit 52154 "PNE T SP"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'SetupPrinters', '', false, false)]
    local procedure S(var Printers: Dictionary of [Text[250], JsonObject])
    var
        L: Codeunit "PNE Log";
    begin
        L.Add('t.SP(' + Format(Printers.Count()) + ')');
    end;
}

codeunit 52155 "PNE T DL"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentDownload', '', false, false)]
    local procedure S(ObjectId: Integer; ObjectPayload: JsonObject; var Success: Boolean)
    var
        L: Codeunit "PNE Log";
    begin
        L.Add('t.DL(' + Format(ObjectId) + ',' + Format(Success, 0, 9) + L.Pay(ObjectPayload) + ')');
    end;
}

codeunit 52156 "PNE T FN"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetFilename', '', false, false)]
    local procedure S(ReportID: Integer; Caption: Text[250]; FileExtension: Text[30]; var FileName: Text; var Success: Boolean)
    var
        L: Codeunit "PNE Log";
    begin
        L.Add('t.FN(' + Format(ReportID) + ',' + Caption + ',' + FileExtension + ',' + FileName + ',' + Format(Success, 0, 9) + ')');
    end;
}

codeunit 52157 "PNE T PR"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentPrintReady', '', false, false)]
    local procedure S(ObjectId: Integer; ObjectPayload: JsonObject; var Success: Boolean)
    var
        L: Codeunit "PNE Log";
    begin
        L.Add('t.PRDY(' + Format(ObjectId) + ',' + Format(Success, 0, 9) + L.Pay(ObjectPayload) + ')');
    end;
}

codeunit 52158 "PNE T SLC"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'SelectReportLayoutCode', '', false, false)]
    local procedure S(ObjectId: Integer; var LayoutCode: Text; var Success: Boolean)
    var
        L: Codeunit "PNE Log";
    begin
        L.Add('t.SLC(' + Format(ObjectId) + ',' + LayoutCode + ',' + Format(Success, 0, 9) + ')');
    end;
}

codeunit 52159 "PNE T FBL"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'FetchReportLayoutByCode', '', false, false)]
    local procedure S(ObjectId: Integer; LayoutCode: Text; var Success: Boolean)
    var
        L: Codeunit "PNE Log";
    begin
        L.Add('t.FBL(' + Format(ObjectId) + ',' + LayoutCode + ',' + Format(Success, 0, 9) + ')');
    end;
}

codeunit 52160 "PNE T GPT"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetPaperTrayForReport', '', false, false)]
    local procedure S(ReportID: Integer; var FirstPage: Integer; var DefaultPage: Integer; var LastPage: Integer)
    var
        L: Codeunit "PNE Log";
    begin
        L.Add('t.GPT(' + Format(ReportID) + ',' + Format(FirstPage) + ',' + Format(DefaultPage) + ',' + Format(LastPage) + ')');
    end;
}

codeunit 52161 "PNE T GPN"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetPrinterName', '', false, false)]
    local procedure S(ReportID: Integer; var PrinterName: Text[250])
    var
        L: Codeunit "PNE Log";
    begin
        L.Add('t.GPN(' + Format(ReportID) + ',' + PrinterName + ')');
    end;
}
