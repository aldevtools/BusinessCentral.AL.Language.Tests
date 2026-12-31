// Runs where only ReportManagement's integration events have listeners (al-runner 12693).

table 60150 "PNT Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; No; Integer) { } }
    keys { key(PK; No) { } }
}

table 60151 "PNT Row2"
{
    DataClassification = SystemMetadata;
    fields { field(1; No; Integer) { } }
    keys { key(PK; No) { } }
}

codeunit 52270 "PNT Log"
{
    SingleInstance = true;

    var
        Txt: Text;
        ReportNo: Integer;
        Route: Integer;
        BindAt: Text;
        Target: Text;
        NameL: Codeunit "PNT Fwd Name";
        AllL: Codeunit "PNT Fwd All";
        GF: Codeunit "PNT GetFile";
        OnF: Codeunit "PNT OnFile";
        BinderLo: Codeunit "PNT Binder Lo";
        BinderHi: Codeunit "PNT Binder Hi";
        SetupP: Codeunit "PNT T Setup";
        DownloadP: Codeunit "PNT T Download";
        MergeP: Codeunit "PNT T Merger";
        StrategyP: Codeunit "PNT T Strategy";
        ReadyP: Codeunit "PNT T PrintReady";
        DocP: Codeunit "PNT T DocReady";
        SetupF: Codeunit "PNT T fSetup";
        DownloadF: Codeunit "PNT T fDownload";
        MergeF: Codeunit "PNT T fMerger";
        ReadyF: Codeunit "PNT T fPrintReady";
        DocF: Codeunit "PNT T fDocReady";

    procedure Setup(NewReport: Integer; NewRoute: Integer; NewBindAt: Text; NewTarget: Text)
    begin
        ReportNo := NewReport;
        Route := NewRoute;
        BindAt := NewBindAt;
        Target := NewTarget;
        Txt := '';
    end;

    procedure Get(var R: Integer; var Rt: Integer)
    begin
        R := ReportNo;
        Rt := Route;
    end;

    procedure Add(S: Text)
    begin
        Txt += S + ';';
    end;

    procedure At(Ev: Text)
    begin
        if Ev <> BindAt then
            exit;
        Add('bind');
        Bind(Target);
    end;

    procedure Bind(K: Text)
    var
        B: Boolean;
    begin
        case K of
            'fN':
                B := BindSubscription(NameL);
            'fAll':
                B := BindSubscription(AllL);
            'GF':
                B := BindSubscription(GF);
            'OF':
                B := BindSubscription(OnF);
            'bLo':
                B := BindSubscription(BinderLo);
            'bHi':
                B := BindSubscription(BinderHi);
            'Setup':
                B := BindSubscription(SetupP);
            'Download':
                B := BindSubscription(DownloadP);
            'Merger':
                B := BindSubscription(MergeP);
            'Strategy':
                B := BindSubscription(StrategyP);
            'PrintReady':
                B := BindSubscription(ReadyP);
            'DocReady':
                B := BindSubscription(DocP);
            'fSetup':
                B := BindSubscription(SetupF);
            'fDownload':
                B := BindSubscription(DownloadF);
            'fMerger':
                B := BindSubscription(MergeF);
            'fPrintReady':
                B := BindSubscription(ReadyF);
            'fDocReady':
                B := BindSubscription(DocF);
        end;
    end;

    procedure BindList(Keys: Text)
    var
        K: Text;
    begin
        if Keys = '' then
            exit;
        foreach K in Keys.Split('+') do
            Bind(K);
    end;

    procedure UnbindAll()
    var
        B: Boolean;
    begin
        B := UnbindSubscription(NameL);
        B := UnbindSubscription(AllL);
        B := UnbindSubscription(GF);
        B := UnbindSubscription(OnF);
        B := UnbindSubscription(BinderLo);
        B := UnbindSubscription(BinderHi);
        B := UnbindSubscription(SetupP);
        B := UnbindSubscription(DownloadP);
        B := UnbindSubscription(MergeP);
        B := UnbindSubscription(StrategyP);
        B := UnbindSubscription(ReadyP);
        B := UnbindSubscription(DocP);
        B := UnbindSubscription(SetupF);
        B := UnbindSubscription(DownloadF);
        B := UnbindSubscription(MergeF);
        B := UnbindSubscription(ReadyF);
        B := UnbindSubscription(DocF);
    end;

    procedure Take(): Text
    begin
        exit(Txt.TrimEnd(';'));
    end;
}

codeunit 52271 "PNT Runner"
{
    trigger OnRun()
    var
        L: Codeunit "PNT Log";
        One: Report "PNT One";
        Word: Report "PNT Word";
        Two: Report "PNT Two";
        Alone: Report "PNT Detail Alone";
        Detail: Report "PNT Detail";
        DetailOff: Report "PNT Detail Off";
        R: Integer;
        Route: Integer;
    begin
        L.Get(R, Route);
        case Route of
            1:
                Report.Run(R, false);
            2:
                Report.RunModal(R, false);
            3:
                Report.Execute(R, '');
            4:
                case R of
                    Report::"PNT One":
                        begin
                            One.UseRequestPage(false);
                            One.Run();
                        end;
                    Report::"PNT Two":
                        begin
                            Two.UseRequestPage(false);
                            Two.Run();
                        end;
                    Report::"PNT Word":
                        begin
                            Word.UseRequestPage(false);
                            Word.Run();
                        end;
                end;
            5:
                case R of
                    Report::"PNT One":
                        begin
                            One.UseRequestPage(false);
                            One.RunModal();
                        end;
                    Report::"PNT Two":
                        begin
                            Two.UseRequestPage(false);
                            Two.RunModal();
                        end;
                    Report::"PNT Word":
                        begin
                            Word.UseRequestPage(false);
                            Word.RunModal();
                        end;
                end;
        end;
    end;
}

codeunit 52272 "PNT Fwd Name"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPrinterName', '', false, false)]
    local procedure OnName()
    var
        L: Codeunit "PNT Log";
    begin
        L.Add('fN');
    end;
}

codeunit 52273 "PNT Fwd All"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPrinterName', '', false, false)]
    local procedure OnName()
    var
        L: Codeunit "PNT Log";
    begin
        L.Add('fN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPaperTrayForReport', '', false, false)]
    local procedure OnTray()
    var
        L: Codeunit "PNT Log";
    begin
        L.Add('fT');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterSetupPrinters', '', false, false)]
    local procedure OnSetup()
    var
        L: Codeunit "PNT Log";
    begin
        L.Add('fS');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterDocumentDownload', '', false, false)]
    local procedure OnDownload()
    var
        L: Codeunit "PNT Log";
    begin
        L.Add('fD');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterDocumentPrintReady', '', false, false)]
    local procedure OnPrint()
    var
        L: Codeunit "PNT Log";
    begin
        L.Add('fP');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterDocumentReady', '', false, false)]
    local procedure OnDoc()
    var
        L: Codeunit "PNT Log";
    begin
        L.Add('fR');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnCustomDocumentMergerEx', '', false, false)]
    local procedure OnMerge()
    var
        L: Codeunit "PNT Log";
    begin
        L.Add('fM');
    end;
}

codeunit 52274 "PNT GetFile"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetFilename', '', false, false)]
    local procedure OnFile()
    var
        L: Codeunit "PNT Log";
    begin
        L.Add('GF');
    end;
}

codeunit 52275 "PNT OnFile"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnGetFilename', '', false, false)]
    local procedure OnFile()
    var
        L: Codeunit "PNT Log";
    begin
        L.Add('OF');
    end;
}

codeunit 52276 "PNT Binder Lo"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPrinterName', '', false, false)]
    local procedure OnName()
    var
        L: Codeunit "PNT Log";
    begin
        L.Add('lo.F');
        L.At('F');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPaperTrayForReport', '', false, false)]
    local procedure OnTray()
    var
        L: Codeunit "PNT Log";
    begin
        L.Add('lo.TF');
        L.At('TF');
    end;
}

codeunit 52277 "PNT T Setup"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'SetupPrinters', '', false, false)]
    local procedure OnIt()
    var
        L: Codeunit "PNT Log";
    begin
        L.Add('Setup');
    end;
}

codeunit 52278 "PNT T Download"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentDownload', '', false, false)]
    local procedure OnIt()
    var
        L: Codeunit "PNT Log";
    begin
        L.Add('Download');
    end;
}

codeunit 52279 "PNT T Merger"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'CustomDocumentMergerEx', '', false, false)]
    local procedure OnIt()
    var
        L: Codeunit "PNT Log";
    begin
        L.Add('Merger');
    end;
}

codeunit 52280 "PNT T Strategy"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'ApplicationReportMergeStrategy', '', false, false)]
    local procedure OnIt()
    var
        L: Codeunit "PNT Log";
    begin
        L.Add('Strategy');
    end;
}

codeunit 52281 "PNT T PrintReady"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentPrintReady', '', false, false)]
    local procedure OnIt()
    var
        L: Codeunit "PNT Log";
    begin
        L.Add('PrintReady');
    end;
}

codeunit 52282 "PNT T DocReady"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentReady', '', false, false)]
    local procedure OnIt()
    var
        L: Codeunit "PNT Log";
    begin
        L.Add('DocReady');
    end;
}

codeunit 52283 "PNT T fSetup"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterSetupPrinters', '', false, false)]
    local procedure OnIt()
    var
        L: Codeunit "PNT Log";
    begin
        L.Add('fSetup');
    end;
}

codeunit 52284 "PNT T fDownload"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterDocumentDownload', '', false, false)]
    local procedure OnIt()
    var
        L: Codeunit "PNT Log";
    begin
        L.Add('fDownload');
    end;
}

codeunit 52285 "PNT T fMerger"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnCustomDocumentMergerEx', '', false, false)]
    local procedure OnIt()
    var
        L: Codeunit "PNT Log";
    begin
        L.Add('fMerger');
    end;
}

codeunit 52286 "PNT T fPrintReady"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterDocumentPrintReady', '', false, false)]
    local procedure OnIt()
    var
        L: Codeunit "PNT Log";
    begin
        L.Add('fPrintReady');
    end;
}

codeunit 52287 "PNT T fDocReady"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterDocumentReady', '', false, false)]
    local procedure OnIt()
    var
        L: Codeunit "PNT Log";
    begin
        L.Add('fDocReady');
    end;
}

codeunit 52289 "PNT Binder Hi"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPrinterName', '', false, false)]
    local procedure OnName()
    var
        L: Codeunit "PNT Log";
    begin
        L.Add('hi.F');
        L.At('F');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPaperTrayForReport', '', false, false)]
    local procedure OnTray()
    var
        L: Codeunit "PNT Log";
    begin
        L.Add('hi.TF');
        L.At('TF');
    end;
}
