// GetPrinterName (P*) and ReportManagement.OnAfterGetPrinterName (F*) subscribers that declare PrinterName as
// Text[250], Text, Text[100] and Text[300]. Each logs MaxStrLen and the length it got, and writes "w=" characters.

codeunit 52168 "PNE P250"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetPrinterName', '', false, false)]
    local procedure S(var PrinterName: Text[250])
    var
        L: Codeunit "PNE Log";
        N: Integer;
    begin
        L.Add('P250 max=' + Format(MaxStrLen(PrinterName)) + ' in=' + Format(StrLen(PrinterName)));
        if Evaluate(N, L.Value('w=')) then begin
            PrinterName := PadStr('', N, 'x');
            L.Add('wrote=' + Format(StrLen(PrinterName)));
        end;
    end;
}

codeunit 52169 "PNE PText"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetPrinterName', '', false, false)]
    local procedure S(var PrinterName: Text)
    var
        L: Codeunit "PNE Log";
        N: Integer;
    begin
        L.Add('PText max=' + Format(MaxStrLen(PrinterName)) + ' in=' + Format(StrLen(PrinterName)));
        if Evaluate(N, L.Value('w=')) then begin
            PrinterName := PadStr('', N, 'x');
            L.Add('wrote=' + Format(StrLen(PrinterName)));
        end;
    end;
}

codeunit 52170 "PNE P100"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetPrinterName', '', false, false)]
    local procedure S(var PrinterName: Text[100])
    var
        L: Codeunit "PNE Log";
        N: Integer;
    begin
        L.Add('P100 max=' + Format(MaxStrLen(PrinterName)) + ' in=' + Format(StrLen(PrinterName)));
        if Evaluate(N, L.Value('w=')) then begin
            PrinterName := PadStr('', N, 'x');
            L.Add('wrote=' + Format(StrLen(PrinterName)));
        end;
    end;
}

codeunit 52171 "PNE P300"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetPrinterName', '', false, false)]
    local procedure S(var PrinterName: Text[300])
    var
        L: Codeunit "PNE Log";
        N: Integer;
    begin
        L.Add('P300 max=' + Format(MaxStrLen(PrinterName)) + ' in=' + Format(StrLen(PrinterName)));
        if Evaluate(N, L.Value('w=')) then begin
            PrinterName := PadStr('', N, 'x');
            L.Add('wrote=' + Format(StrLen(PrinterName)));
        end;
    end;
}

codeunit 52172 "PNE F250"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPrinterName', '', false, false)]
    local procedure S(var PrinterName: Text[250])
    var
        L: Codeunit "PNE Log";
        N: Integer;
    begin
        L.Add('F250 max=' + Format(MaxStrLen(PrinterName)) + ' in=' + Format(StrLen(PrinterName)));
        if Evaluate(N, L.Value('w=')) then begin
            PrinterName := PadStr('', N, 'x');
            L.Add('wrote=' + Format(StrLen(PrinterName)));
        end;
    end;
}

codeunit 52173 "PNE FText"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPrinterName', '', false, false)]
    local procedure S(var PrinterName: Text)
    var
        L: Codeunit "PNE Log";
        N: Integer;
    begin
        L.Add('FText max=' + Format(MaxStrLen(PrinterName)) + ' in=' + Format(StrLen(PrinterName)));
        if Evaluate(N, L.Value('w=')) then begin
            PrinterName := PadStr('', N, 'x');
            L.Add('wrote=' + Format(StrLen(PrinterName)));
        end;
    end;
}

codeunit 52174 "PNE F100"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPrinterName', '', false, false)]
    local procedure S(var PrinterName: Text[100])
    var
        L: Codeunit "PNE Log";
        N: Integer;
    begin
        L.Add('F100 max=' + Format(MaxStrLen(PrinterName)) + ' in=' + Format(StrLen(PrinterName)));
        if Evaluate(N, L.Value('w=')) then begin
            PrinterName := PadStr('', N, 'x');
            L.Add('wrote=' + Format(StrLen(PrinterName)));
        end;
    end;
}

codeunit 52175 "PNE F300"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPrinterName', '', false, false)]
    local procedure S(var PrinterName: Text[300])
    var
        L: Codeunit "PNE Log";
        N: Integer;
    begin
        L.Add('F300 max=' + Format(MaxStrLen(PrinterName)) + ' in=' + Format(StrLen(PrinterName)));
        if Evaluate(N, L.Value('w=')) then begin
            PrinterName := PadStr('', N, 'x');
            L.Add('wrote=' + Format(StrLen(PrinterName)));
        end;
    end;
}

codeunit 52176 "PNE Obs"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentPrintReady', '', false, false)]
    local procedure S(ObjectPayload: JsonObject)
    var
        L: Codeunit "PNE Log";
    begin
        L.Add('obs.PRDY' + L.Pay(ObjectPayload));
    end;
}
