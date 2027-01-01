// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-triggers
// Scope: in-scope
// Fixtures used: "PRI Log", "Probe Observer"
// Fixtures of "PRI File Tests": the reports whose OnPreRendering triggers are under test, and their log.

codeunit 61240 "PRI Log"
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

report 61240 "PRI Rdlc"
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
            LayoutFile = './report/onprerendering/layouts/PRIR.rdlc';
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
        Log: Codeunit "PRI Log";
}

report 61241 "PRI Word"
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
            LayoutFile = './report/onprerendering/layouts/PRIW.docx';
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
        Log: Codeunit "PRI Log";
}

report 61243 "PRI Excel"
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
            LayoutFile = './report/onprerendering/layouts/PRIX.xlsx';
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
        Log: Codeunit "PRI Log";
}

report 61244 "PRI None"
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
        Log: Codeunit "PRI Log";
}

report 61245 "PRI Rdlc X"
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
            LayoutFile = './report/onprerendering/layouts/PRIR_PRIRdlcX.rdlc';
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
        Log: Codeunit "PRI Log";
}

report 61246 "PRI Word X"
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
            LayoutFile = './report/onprerendering/layouts/PRIW_PRIWordX.docx';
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
        Log: Codeunit "PRI Log";
}

report 61247 "PRI Excel X"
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
            LayoutFile = './report/onprerendering/layouts/PRIX_PRIExcelX.xlsx';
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
        Log: Codeunit "PRI Log";
}

report 61248 "PRI None X"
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
        Log: Codeunit "PRI Log";
}

reportextension 61240 "PRI Rdlc XE" extends "PRI Rdlc X"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Render(1, RenderingPayload);
    end;

    var
        Log: Codeunit "PRI Log";
}

reportextension 61241 "PRI Word XE" extends "PRI Word X"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Render(1, RenderingPayload);
    end;

    var
        Log: Codeunit "PRI Log";
}

reportextension 61242 "PRI Excel XE" extends "PRI Excel X"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Render(1, RenderingPayload);
    end;

    var
        Log: Codeunit "PRI Log";
}

reportextension 61243 "PRI None XE" extends "PRI None X"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Render(1, RenderingPayload);
    end;

    var
        Log: Codeunit "PRI Log";
}
