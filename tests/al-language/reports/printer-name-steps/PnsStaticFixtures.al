// Static and manual subscribers to ReportManagement's printer name and paper tray events that bind or unbind another one
// while their event runs (al-runner 12693). The object ids are part of the fixture: subscribers run in codeunit id order.
// Every subscriber answers only for report "PNS Rdlc".

codeunit 52250 "PNS Log"
{
    SingleInstance = true;

    var
        Txt: Text;
        Who: Text;
        Ev: Text;
        Target: Text;
        Unbind: Boolean;
        TL: Codeunit "PNS TL";
        MT: Codeunit "PNS MT";
        TH: Codeunit "PNS TH";

    procedure Setup(NewWho: Text; NewEv: Text; NewTarget: Text; NewUnbind: Boolean)
    begin
        Who := NewWho;
        Ev := NewEv;
        Target := NewTarget;
        Unbind := NewUnbind;
        Txt := '';
        if Unbind then
            Change(true);
    end;

    procedure Add(S: Text)
    begin
        Txt += S + ';';
    end;

    procedure Hit(Tag: Text; AtEv: Text)
    begin
        Add(Tag + '.' + AtEv);
        if (Tag <> Who) or (AtEv <> Ev) then
            exit;
        if Unbind then
            Change(false)
        else
            Change(true);
    end;

    local procedure Change(Bind: Boolean)
    var
        B: Boolean;
    begin
        case Target of
            'TL':
                if Bind then
                    B := BindSubscription(TL)
                else
                    B := UnbindSubscription(TL);
            'MT':
                if Bind then
                    B := BindSubscription(MT)
                else
                    B := UnbindSubscription(MT);
            'TH':
                if Bind then
                    B := BindSubscription(TH)
                else
                    B := UnbindSubscription(TH);
        end;
    end;

    procedure UnbindAll()
    var
        B: Boolean;
    begin
        B := UnbindSubscription(TL);
        B := UnbindSubscription(MT);
        B := UnbindSubscription(TH);
    end;

    procedure Take(): Text
    begin
        exit(Txt.TrimEnd(';'));
    end;
}

report 60156 "PNS Rdlc"
{
    DefaultRenderingLayout = Lay;
    UseRequestPage = false;
    dataset
    {
        dataitem(T; "PNT Row")
        {
            column(N; No) { }
        }
    }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'PnsL.rdlc'; } }

    trigger OnPreReport()
    var
        L: Codeunit "PNS Log";
    begin
        L.Add('PRE');
    end;
}

codeunit 52251 "PNS TL"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPrinterName', '', false, false)]
    local procedure OnF(ReportID: Integer)
    var
        L: Codeunit "PNS Log";
    begin
        if ReportID = Report::"PNS Rdlc" then
            L.Add('TL.F');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPaperTrayForReport', '', false, false)]
    local procedure OnTF(ReportID: Integer)
    var
        L: Codeunit "PNS Log";
    begin
        if ReportID = Report::"PNS Rdlc" then
            L.Add('TL.TF');
    end;
}

codeunit 52252 "PNS F SL"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPrinterName', '', false, false)]
    local procedure OnF(ReportID: Integer)
    var
        L: Codeunit "PNS Log";
    begin
        if ReportID = Report::"PNS Rdlc" then
            L.Hit('sl', 'F');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPaperTrayForReport', '', false, false)]
    local procedure OnTF(ReportID: Integer)
    var
        L: Codeunit "PNS Log";
    begin
        if ReportID = Report::"PNS Rdlc" then
            L.Hit('sl', 'TF');
    end;
}

codeunit 52253 "PNS F IL"
{
    SingleInstance = true;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPrinterName', '', false, false)]
    local procedure OnF(ReportID: Integer)
    var
        L: Codeunit "PNS Log";
    begin
        if ReportID = Report::"PNS Rdlc" then
            L.Hit('il', 'F');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPaperTrayForReport', '', false, false)]
    local procedure OnTF(ReportID: Integer)
    var
        L: Codeunit "PNS Log";
    begin
        if ReportID = Report::"PNS Rdlc" then
            L.Hit('il', 'TF');
    end;
}

codeunit 52256 "PNS MB"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPrinterName', '', false, false)]
    local procedure OnF(ReportID: Integer)
    var
        L: Codeunit "PNS Log";
    begin
        if ReportID = Report::"PNS Rdlc" then
            L.Hit('mb', 'F');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPaperTrayForReport', '', false, false)]
    local procedure OnTF(ReportID: Integer)
    var
        L: Codeunit "PNS Log";
    begin
        if ReportID = Report::"PNS Rdlc" then
            L.Hit('mb', 'TF');
    end;
}

codeunit 52257 "PNS MT"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPrinterName', '', false, false)]
    local procedure OnF(ReportID: Integer)
    var
        L: Codeunit "PNS Log";
    begin
        if ReportID = Report::"PNS Rdlc" then
            L.Add('MT.F');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPaperTrayForReport', '', false, false)]
    local procedure OnTF(ReportID: Integer)
    var
        L: Codeunit "PNS Log";
    begin
        if ReportID = Report::"PNS Rdlc" then
            L.Add('MT.TF');
    end;
}

codeunit 52258 "PNS F SH"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPrinterName', '', false, false)]
    local procedure OnF(ReportID: Integer)
    var
        L: Codeunit "PNS Log";
    begin
        if ReportID = Report::"PNS Rdlc" then
            L.Hit('sh', 'F');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPaperTrayForReport', '', false, false)]
    local procedure OnTF(ReportID: Integer)
    var
        L: Codeunit "PNS Log";
    begin
        if ReportID = Report::"PNS Rdlc" then
            L.Hit('sh', 'TF');
    end;
}

codeunit 52259 "PNS TH"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPrinterName', '', false, false)]
    local procedure OnF(ReportID: Integer)
    var
        L: Codeunit "PNS Log";
    begin
        if ReportID = Report::"PNS Rdlc" then
            L.Add('TH.F');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterGetPaperTrayForReport', '', false, false)]
    local procedure OnTF(ReportID: Integer)
    var
        L: Codeunit "PNS Log";
    begin
        if ReportID = Report::"PNS Rdlc" then
            L.Add('TH.TF');
    end;
}
