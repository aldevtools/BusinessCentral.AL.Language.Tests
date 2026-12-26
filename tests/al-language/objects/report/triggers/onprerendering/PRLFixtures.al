// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-triggers
// Scope: in-scope
// Fixtures used: "PRL Log", "Probe Observer"
// Fixtures of "PRL Layout Tests": the reports whose OnPreRendering triggers are under test, and their log.

codeunit 69601 "PRL Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        JsonTxt: Text;
        Flow: Integer;
        Writer: Integer;
        Nest: Integer;

    procedure Init()
    begin
        Entries := '';
        JsonTxt := '';
        Flow := 0;
        Writer := -1;
        Nest := 0;
    end;

    procedure SetPayload(NewWriter: Integer; NewJson: Text)
    begin
        Writer := NewWriter;
        JsonTxt := NewJson;
    end;

    procedure SetFlow(NewWriter: Integer; NewFlow: Integer)
    begin
        Writer := NewWriter;
        Flow := NewFlow;
    end;

    procedure SetNest(NewNest: Integer)
    begin
        Nest := NewNest;
    end;

    procedure NestMode(): Integer
    begin
        exit(Nest);
    end;

    procedure FlowFor(Who: Integer): Integer
    begin
        if Who = Writer then
            exit(Flow);
        exit(0);
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take(): Text
    begin
        exit(Entries);
    end;

    procedure Render(Who: Integer; var Payload: JsonObject)
    begin
        Add('r' + Format(Who));
        if (Who = Writer) and (JsonTxt <> '') then
            Payload.ReadFrom(JsonTxt);
    end;

    // Appends the trigger's name to the additionalDocuments member and logs what it saw there.
    procedure Append(Name: Text; var Payload: JsonObject)
    var
        Token: JsonToken;
        Docs: JsonArray;
        Seen: Text;
    begin
        if Payload.Get('additionalDocuments', Token) then
            Docs := Token.AsArray();
        Docs.WriteTo(Seen);
        Add(Name + Seen);
        Docs.Add(Name);
        if Payload.Contains('additionalDocuments') then
            Payload.Replace('additionalDocuments', Docs)
        else
            Payload.Add('additionalDocuments', Docs);
    end;
}

report 69600 "PRL Rdlc"
{
    UsageCategory = None;
    UseRequestPage = false;

    DefaultRenderingLayout = L;
    dataset
    {
        dataitem(T; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Id; Number) { }
            column(Txt; Number) { }
            column(Number; Number) { }
        }
    }

    rendering
    {
        layout(L)
        {
            Type = RDLC;
            LayoutFile = './objects/report/triggers/onprerendering/layouts/PRLR.rdlc';
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Render(0, RenderingPayload);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "PRL Log";
}

report 69601 "PRL Word"
{
    UsageCategory = None;
    UseRequestPage = false;

    DefaultRenderingLayout = L;
    dataset
    {
        dataitem(T; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Id; Number) { }
            column(Txt; Number) { }
            column(Number; Number) { }
        }
    }

    rendering
    {
        layout(L)
        {
            Type = Word;
            LayoutFile = './objects/report/triggers/onprerendering/layouts/PRLW.docx';
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Render(0, RenderingPayload);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "PRL Log";
}

report 69602 "PRL Excel"
{
    UsageCategory = None;
    UseRequestPage = false;

    DefaultRenderingLayout = L;
    dataset
    {
        dataitem(T; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Id; Number) { }
            column(Txt; Number) { }
            column(Number; Number) { }
        }
    }

    rendering
    {
        layout(L)
        {
            Type = Excel;
            LayoutFile = './objects/report/triggers/onprerendering/layouts/PRLX.xlsx';
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Render(0, RenderingPayload);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "PRL Log";
}

report 69603 "PRL None"
{
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(T; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Id; Number) { }
            column(Txt; Number) { }
            column(Number; Number) { }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Render(0, RenderingPayload);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "PRL Log";
}

report 69604 "PRL Rdlc X"
{
    UsageCategory = None;
    UseRequestPage = false;

    DefaultRenderingLayout = L;
    dataset
    {
        dataitem(T; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Id; Number) { }
            column(Txt; Number) { }
            column(Number; Number) { }
        }
    }

    rendering
    {
        layout(L)
        {
            Type = RDLC;
            LayoutFile = './objects/report/triggers/onprerendering/layouts/PRLR_PRLRdlcX.rdlc';
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Render(0, RenderingPayload);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "PRL Log";
}

report 69605 "PRL Word X"
{
    UsageCategory = None;
    UseRequestPage = false;

    DefaultRenderingLayout = L;
    dataset
    {
        dataitem(T; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Id; Number) { }
            column(Txt; Number) { }
            column(Number; Number) { }
        }
    }

    rendering
    {
        layout(L)
        {
            Type = Word;
            LayoutFile = './objects/report/triggers/onprerendering/layouts/PRLW_PRLWordX.docx';
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Render(0, RenderingPayload);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "PRL Log";
}

report 69606 "PRL Excel X"
{
    UsageCategory = None;
    UseRequestPage = false;

    DefaultRenderingLayout = L;
    dataset
    {
        dataitem(T; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Id; Number) { }
            column(Txt; Number) { }
            column(Number; Number) { }
        }
    }

    rendering
    {
        layout(L)
        {
            Type = Excel;
            LayoutFile = './objects/report/triggers/onprerendering/layouts/PRLX_PRLExcelX.xlsx';
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Render(0, RenderingPayload);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "PRL Log";
}

report 69607 "PRL None X"
{
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(T; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Id; Number) { }
            column(Txt; Number) { }
            column(Number; Number) { }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Render(0, RenderingPayload);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "PRL Log";
}

reportextension 69600 "PRL Rdlc XE" extends "PRL Rdlc X"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Render(1, RenderingPayload);
    end;

    var
        Log: Codeunit "PRL Log";
}

reportextension 69601 "PRL Word XE" extends "PRL Word X"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Render(1, RenderingPayload);
    end;

    var
        Log: Codeunit "PRL Log";
}

reportextension 69602 "PRL Excel XE" extends "PRL Excel X"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Render(1, RenderingPayload);
    end;

    var
        Log: Codeunit "PRL Log";
}

reportextension 69603 "PRL None XE" extends "PRL None X"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Render(1, RenderingPayload);
    end;

    var
        Log: Codeunit "PRL Log";
}
