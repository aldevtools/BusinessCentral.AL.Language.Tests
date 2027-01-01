// Fixtures for "PNE Test": which events a report run raises for the printer name and the paper tray, and which
// subscribers it calls. One small fixture set, driven by setup values in "PNE Log" (al-runner 12693, 12757).

table 60076 "PNE Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; No; Integer) { } }
    keys { key(PK; No) { } }
}

codeunit 52150 "PNE Log"
{
    SingleInstance = true;

    var
        Txt: Text;
        Flags: Text;
        ReportNo: Integer;
        Route: Integer;

    procedure Add(S: Text)
    begin
        Txt += S + ';';
    end;

    procedure Take(): Text
    begin
        exit(Txt.TrimEnd(';'));
    end;

    procedure Setup(R: Integer; Rt: Integer; F: Text)
    begin
        ReportNo := R;
        Route := Rt;
        Flags := ',' + F + ',';
        Txt := '';
    end;

    procedure Get(var R: Integer; var Rt: Integer)
    begin
        R := ReportNo;
        Rt := Route;
    end;

    procedure Has(F: Text): Boolean
    begin
        exit(Flags.Contains(',' + F + ','));
    end;

    procedure Value(Prefix: Text): Text
    var
        P: Text;
    begin
        foreach P in Flags.Split(',') do
            if P.StartsWith(Prefix) then
                exit(CopyStr(P, StrLen(Prefix) + 1));
        exit('');
    end;

    procedure Pay(P: JsonObject): Text
    var
        T: Text;
        K: Text;
        V: JsonToken;
        S: Text;
    begin
        foreach K in P.Keys() do
            if (K = 'printername') or (CopyStr(K, 1, 6) = 'layout') then begin
                P.Get(K, V);
                if (K = 'printername') and V.IsValue() then
                    T += 'printernamelen=' + Format(StrLen(V.AsValue().AsText())) + ',';
                V.WriteTo(S);
                T += K + '=' + CopyStr(S, 1, 30) + ',';
            end;
        exit('{' + T + '}');
    end;
}

report 60113 "PNE Rdlc"
{
    DefaultRenderingLayout = Lay;
    dataset
    {
        dataitem(T; "PNE Row")
        {
            column(N; No) { }
            trigger OnAfterGetRecord()
            begin
                L.Add('Tagr');
            end;
        }
    }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'PneRdlc.rdlc'; } }

    trigger OnPreReport()
    var
        B: Codeunit "PNE Binds";
    begin
        L.Add('Tpre');
        B.BindList(L.Value('pre='));
    end;

    trigger OnPostReport()
    begin
        L.Add('Tpost');
    end;

    var
        L: Codeunit "PNE Log";
}

report 60114 "PNE Word"
{
    DefaultRenderingLayout = Lay;
    dataset
    {
        dataitem(T; "PNE Row")
        {
            column(N; No) { }
            trigger OnAfterGetRecord()
            begin
                L.Add('Tagr');
            end;
        }
    }
    rendering { layout(Lay) { Type = Word; LayoutFile = 'PneWord.docx'; } }

    trigger OnPreReport()
    var
        B: Codeunit "PNE Binds";
    begin
        L.Add('Tpre');
        B.BindList(L.Value('pre='));
    end;

    trigger OnPostReport()
    begin
        L.Add('Tpost');
    end;

    var
        L: Codeunit "PNE Log";
}

report 60115 "PNE ExtR"
{
    DefaultRenderingLayout = Lay;
    dataset
    {
        dataitem(T; "PNE Row") { column(N; No) { } }
    }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'PneExtRBase.rdlc'; } }
}

reportextension 60043 "PNE ExtR Ext" extends "PNE ExtR"
{
    rendering { layout(XWord) { Type = Word; LayoutFile = 'PneExtRAdded.docx'; } }
}

report 60116 "PNE ExtW"
{
    DefaultRenderingLayout = Lay;
    dataset
    {
        dataitem(T; "PNE Row") { column(N; No) { } }
    }
    rendering { layout(Lay) { Type = Word; LayoutFile = 'PneExtWBase.docx'; } }
}

reportextension 60044 "PNE ExtW Ext" extends "PNE ExtW"
{
    rendering { layout(XRdlc) { Type = RDLC; LayoutFile = 'PneExtWAdded.rdlc'; } }
}

report 60117 "PNE ExtC"
{
    DefaultRenderingLayout = Lay;
    dataset
    {
        dataitem(T; "PNE Row") { column(N; No) { } }
    }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'PneExtC.rdlc'; } }
}

reportextension 60045 "PNE ExtC Ext" extends "PNE ExtC"
{
    dataset
    {
        add(T) { column(N2; No) { } }
    }
}

codeunit 52177 "PNE Runner"
{
    trigger OnRun()
    var
        L: Codeunit "PNE Log";
        R: Integer;
        Route: Integer;
    begin
        L.Get(R, Route);
        case Route of
            1:
                Report.Run(R, false);
            2:
                Report.RunModal(R, false);
        end;
    end;
}
