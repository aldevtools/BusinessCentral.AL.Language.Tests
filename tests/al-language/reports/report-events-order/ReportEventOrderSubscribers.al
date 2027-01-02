// The trail and the event subscribers of "Test Report Event Order". The subscribers of codeunits 59461 to
// 59463 are bound statically and write nothing unless a test of that codeunit is running a report.
// Codeunit 59464 is bound by hand; its id is higher than the static one, which binds and unbinds it.

codeunit 59460 "LT RptOrd Log"
{
    SingleInstance = true;

    var
        Manual: Codeunit "LT RptOrd Manual";
        Trail: Text;
        ModeText: Text;
        SubText: Text;
        Lengths: Text;
        Active: Boolean;
        Bound: Boolean;
        ReportNo: Integer;
        Start: Integer;
        Supp: Integer;
        View: Integer;

    procedure Setup(NewReportNo: Integer; NewStart: Integer; NewSupp: Integer; NewView: Integer; NewMode: Text; NewSubs: Text)
    begin
        Unbind();
        ReportNo := NewReportNo;
        Start := NewStart;
        Supp := NewSupp;
        View := NewView;
        ModeText := NewMode;
        SubText := NewSubs;
        Trail := '';
        Lengths := '';
        Active := true;
        if Sub('prebound') or Sub('unbind@') or ModeText.StartsWith('unbind:') then
            Bind();
    end;

    procedure Stop() Result: Text
    begin
        Result := Trail;
        Unbind();
        Trail := '';
        ModeText := '';
        SubText := '';
        Active := false;
    end;

    procedure GetCall(var OutReportNo: Integer; var OutStart: Integer; var OutSupp: Integer; var OutView: Integer)
    begin
        OutReportNo := ReportNo;
        OutStart := Start;
        OutSupp := Supp;
        OutView := View;
    end;

    procedure GetLengths(): Text
    begin
        exit(Lengths);
    end;

    procedure Add(Token: Text)
    begin
        if Active then
            Trail += Token + ';';
    end;

    procedure Trig(Name: Text)
    begin
        Add('T' + Name);
        if Mode('bind:' + Name) then
            Bind();
        if Mode('unbind:' + Name) then
            Unbind();
        if Mode('err:' + Name) then
            Error('E ' + Name);
    end;

    procedure At(EventName: Text)
    begin
        if Sub('bind@' + EventName) then
            Bind();
        if Sub('unbind@' + EventName) then
            Unbind();
    end;

    procedure Mode(Value: Text): Boolean
    begin
        exit(ModeText = Value);
    end;

    procedure Sub(Value: Text): Boolean
    begin
        exit(SubText.Contains(Value));
    end;

    procedure Peek(DocumentStream: InStream)
    var
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        InStr: InStream;
    begin
        if Sub('read') then begin
            Lengths += Format(DocumentStream.Length()) + ';';
            Add('eos0=' + Format(DocumentStream.EOS()) + ' b=' + FirstFour(DocumentStream) + ' eos=' + Format(DocumentStream.EOS()));
        end;
        if Sub('copy') then begin
            TempBlob.CreateOutStream(OutStr);
            CopyStream(OutStr, DocumentStream);
            TempBlob.CreateInStream(InStr);
            Lengths += Format(TempBlob.Length()) + ';';
            Add('copy b=' + FirstFour(InStr));
        end;
    end;

    local procedure FirstFour(var InStr: InStream) Result: Text
    var
        OneByte: Byte;
        Index: Integer;
        ReadCount: Integer;
    begin
        for Index := 1 to 4 do begin
            OneByte := 0;
            ReadCount := InStr.Read(OneByte);
            Result += Format(ReadCount) + ':' + Format(OneByte, 0, 9) + ',';
        end;
    end;

    local procedure Bind()
    begin
        if Bound then
            exit;
        BindSubscription(Manual);
        Bound := true;
    end;

    local procedure Unbind()
    begin
        if not Bound then
            exit;
        UnbindSubscription(Manual);
        Bound := false;
    end;
}

codeunit 59461 "LT RptOrd Platform Subs"
{
    var
        Log: Codeunit "LT RptOrd Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'SubstituteReport', '', false, false)]
    local procedure SubstituteReport()
    begin
        Log.Add('SUB');
        Log.At('SUB');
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
    local procedure GetPrinterName(var PrinterName: Text[250])
    begin
        Log.Add('GPN');
        Log.At('GPN');
        if Log.Sub('name') then
            PrinterName := 'PROBE PRINTER';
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
    local procedure GetFilename(var Filename: Text; var Success: Boolean)
    begin
        Log.Add('FN');
        if Log.Sub('fn') then begin
            Filename := 'changed.bin';
            Success := true;
        end;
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
        Log.At('RDY');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentDownload', '', false, false)]
    local procedure OnDocumentDownload(DocumentStream: InStream; var Success: Boolean)
    begin
        // "DL-": Success was false on entry.
        if Success then
            Log.Add('DL in=true')
        else
            Log.Add('DL-');
        Log.Peek(DocumentStream);
        if Log.Sub('succ') then
            Success := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentPrintReady', '', false, false)]
    local procedure OnDocumentPrintReady(DocumentStream: InStream; var Success: Boolean)
    begin
        if Success then
            Log.Add('PRDY in=true')
        else
            Log.Add('PRDY-');
        Log.Peek(DocumentStream);
        if Log.Sub('succ') then
            Success := true;
    end;
}

// The ReportManagement forwards.
codeunit 59462 "LT RptOrd Forward Subs"
{
    var
        Log: Codeunit "LT RptOrd Log";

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
    local procedure OnGetFilename()
    begin
        Log.Add('fFN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterDocumentDownload', '', false, false)]
    local procedure OnAfterDocumentDownload(var Success: Boolean)
    begin
        if Success then
            Log.Add('fDL in=true')
        else
            Log.Add('fDL-');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterDocumentPrintReady', '', false, false)]
    local procedure OnAfterDocumentPrintReady()
    begin
        Log.Add('fPRDY');
    end;
}

// Adds a printer entry to the SetupPrinters dictionary.
codeunit 59463 "LT RptOrd Adder"
{
    var
        Log: Codeunit "LT RptOrd Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'SetupPrinters', '', false, false)]
    local procedure AddPrinter(var Printers: Dictionary of [Text[250], JsonObject])
    var
        Payload: JsonObject;
    begin
        if Log.Sub('add:full') then
            Payload.ReadFrom('{"version":1,"papertrays":[{"papersourcekind":"AutomaticFeed","paperkind":"A4"}]}');
        if Log.Sub('add:') then
            Printers.Add('PROBE PRINTER', Payload);
    end;
}

codeunit 59464 "LT RptOrd Manual"
{
    EventSubscriberInstance = Manual;

    var
        Log: Codeunit "LT RptOrd Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'SubstituteReport', '', false, false)]
    local procedure SubstituteReport()
    begin
        Log.Add('m.SUB');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetPrinterName', '', false, false)]
    local procedure GetPrinterName()
    begin
        Log.Add('m.GPN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetPaperTrayForReport', '', false, false)]
    local procedure GetPaperTrayForReport()
    begin
        Log.Add('m.GPT');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'SetupPrinters', '', false, false)]
    local procedure SetupPrinters()
    begin
        Log.Add('m.SP');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetFilename', '', false, false)]
    local procedure GetFilename()
    begin
        Log.Add('m.FN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentReady', '', false, false)]
    local procedure OnDocumentReady()
    begin
        Log.Add('m.RDY');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentDownload', '', false, false)]
    local procedure OnDocumentDownload()
    begin
        Log.Add('m.DL');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentPrintReady', '', false, false)]
    local procedure OnDocumentPrintReady()
    begin
        Log.Add('m.PRDY');
    end;
}

// One report call. The test runs it with Codeunit.Run, so that an error is returned as text.
codeunit 59465 "LT RptOrd Call"
{
    trigger OnRun()
    var
        Row: Record "LT RptOrd Row";
        Log: Codeunit "LT RptOrd Log";
        ReportNo: Integer;
        Start: Integer;
        Supp: Integer;
        View: Integer;
        Parameters: Text;
    begin
        Log.GetCall(ReportNo, Start, Supp, View);
        if View = 1 then
            Row.SetRange(No, 1);
        if View = 2 then
            Row.SetRange(No, 9);
        // Start: 1 Report.Run, 2 Run of a report variable, 3 RunModal, 4 Execute, 5 Execute with parameters.
        // Supp: 1 no argument, 2 request page argument false, 3 request page argument true.
        case Start of
            1:
                if View > 0 then
                    Report.Run(ReportNo, false, false, Row)
                else
                    if Supp = 1 then
                        Report.Run(ReportNo)
                    else
                        Report.Run(ReportNo, Supp = 3);
            2:
                RunVariable(ReportNo, Supp = 3);
            3:
                if Supp = 1 then
                    Report.RunModal(ReportNo)
                else
                    Report.RunModal(ReportNo, Supp = 3);
            4:
                Report.Execute(ReportNo, '');
            5:
                begin
                    Parameters := '<?xml version="1.0" standalone="yes"?><ReportParameters name="LT RptOrd Rdlc" id="' +
                        Format(ReportNo, 0, 9) + '"><DataItems><DataItem name="I">VERSION(1) SORTING(Field1) WHERE(Field1=1(1))</DataItem></DataItems></ReportParameters>';
                    if ReportNo = Report::"LT RptOrd Word" then
                        Parameters := Parameters.Replace('LT RptOrd Rdlc', 'LT RptOrd Word');
                    if ReportNo = Report::"LT RptOrd Excel" then
                        Parameters := Parameters.Replace('LT RptOrd Rdlc', 'LT RptOrd Excel');
                    Report.Execute(ReportNo, Parameters);
                end;
        end;
    end;

    local procedure RunVariable(ReportNo: Integer; ShowPage: Boolean)
    var
        Rdlc: Report "LT RptOrd Rdlc";
        WordReport: Report "LT RptOrd Word";
        ExcelReport: Report "LT RptOrd Excel";
    begin
        case ReportNo of
            Report::"LT RptOrd Rdlc":
                begin
                    Rdlc.UseRequestPage(ShowPage);
                    Rdlc.Run();
                end;
            Report::"LT RptOrd Word":
                begin
                    WordReport.UseRequestPage(ShowPage);
                    WordReport.Run();
                end;
            Report::"LT RptOrd Excel":
                begin
                    ExcelReport.UseRequestPage(ShowPage);
                    ExcelReport.Run();
                end;
        end;
    end;
}
