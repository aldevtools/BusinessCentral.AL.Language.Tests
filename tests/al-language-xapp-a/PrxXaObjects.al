// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-triggers
// Scope: in-scope
// Fixtures used: none
// Reports and log of "PRX Order Tests" (order of OnPreRendering between apps).

codeunit 79963 "PRX Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Init()
    begin
        Entries := '';
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take(): Text
    begin
        exit(Entries);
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

report 79950 "PRX Dlo"
{
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(T; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Id; Number) { }
        }
    }

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Append('base', RenderingPayload);
    end;

    var
        Log: Codeunit "PRX Log";
}

report 79951 "PRX Dhi"
{
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(T; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Id; Number) { }
        }
    }

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Append('base', RenderingPayload);
    end;

    var
        Log: Codeunit "PRX Log";
}

report 79952 "PRX Ind1"
{
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(T; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Id; Number) { }
        }
    }

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Append('base', RenderingPayload);
    end;

    var
        Log: Codeunit "PRX Log";
}

report 79953 "PRX Ind2"
{
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(T; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Id; Number) { }
        }
    }

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Append('base', RenderingPayload);
    end;

    var
        Log: Codeunit "PRX Log";
}

report 79954 "PRX Mix"
{
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(T; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Id; Number) { }
        }
    }

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Append('base', RenderingPayload);
    end;

    var
        Log: Codeunit "PRX Log";
}
