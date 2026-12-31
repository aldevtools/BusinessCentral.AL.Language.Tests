// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-triggers
// Scope: in-scope
// Fixtures used: "PRO Log", "Probe Observer"
// Fixtures of "PRO Order Tests": the reports whose OnPreRendering triggers are under test, and their log.

codeunit 69607 "PRO Log"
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

report 69634 "PRO Three"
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
        Log.Append('base', RenderingPayload);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "PRO Log";
}

report 69635 "PRO Two"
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
        Log.Append('base', RenderingPayload);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "PRO Log";
}

reportextension 69640 "PRO Three C" extends "PRO Three"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Append('e69640', RenderingPayload);
    end;

    var
        Log: Codeunit "PRO Log";
}

reportextension 69641 "PRO Three B" extends "PRO Three"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Append('e69641', RenderingPayload);
    end;

    var
        Log: Codeunit "PRO Log";
}

reportextension 69642 "PRO Three A" extends "PRO Three"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Append('e69642', RenderingPayload);
    end;

    var
        Log: Codeunit "PRO Log";
}

reportextension 69643 "PRO Two Z" extends "PRO Two"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Append('e69643', RenderingPayload);
    end;

    var
        Log: Codeunit "PRO Log";
}

reportextension 69644 "PRO Two A" extends "PRO Two"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Append('e69644', RenderingPayload);
    end;

    var
        Log: Codeunit "PRO Log";
}
