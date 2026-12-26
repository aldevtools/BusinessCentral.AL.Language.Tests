// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-triggers
// Scope: in-scope
// Fixtures used: "PRF Log", "Probe Observer"
// Fixtures of "PRF Flow Tests": the reports whose OnPreRendering triggers are under test, and their log.

codeunit 69605 "PRF Log"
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

report 69630 "PRF Flow"
{
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(T; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 3));
            column(Id; Number) { }
            column(Txt; Number) { }
            column(Number; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('row ' + Format(Number));
            end;
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Render(0, RenderingPayload);
        DoFlow(0);
        Log.Add('base end');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;
    local procedure DoFlow(Who: Integer)
    var
        Kind: Integer;
    begin
        Kind := Log.FlowFor(Who);
        if Kind = 0 then
            exit;
        Log.Add('flow ' + Format(Kind));
        case Kind of
            1:
                CurrReport.Quit();
            2:
                CurrReport.Break();
            3:
                CurrReport.Skip();
        end;
        Log.Add('after flow');
    end;

    var
        Log: Codeunit "PRF Log";
}

report 69631 "PRF Flow Proc"
{
    UsageCategory = None;
    UseRequestPage = false;
    ProcessingOnly = true;


    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Render(0, RenderingPayload);
        DoFlow(0);
        Log.Add('base end');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;
    local procedure DoFlow(Who: Integer)
    var
        Kind: Integer;
    begin
        Kind := Log.FlowFor(Who);
        if Kind = 0 then
            exit;
        Log.Add('flow ' + Format(Kind));
        case Kind of
            1:
                CurrReport.Quit();
            2:
                CurrReport.Break();
            3:
                CurrReport.Skip();
        end;
        Log.Add('after flow');
    end;

    var
        Log: Codeunit "PRF Log";
}

report 69632 "PRF Flow Outer"
{
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(O; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));
            column(No; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('outer row ' + Format(Number));
                Call(2);
                Log.Add('outer row done');
            end;
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('outer pre');
        Call(1);
    end;

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Add('outer render');
        Call(3);
        Log.Add('outer render done');
    end;

    trigger OnPostReport()
    begin
        Log.Add('outer post');
    end;

    local procedure Call(Where: Integer)
    var
        Blob: Codeunit System.Utilities."Temp Blob";
        Out: OutStream;
    begin
        if Log.NestMode() <> Where then
            exit;
        Blob.CreateOutStream(Out);
        Report.SaveAs(69630, '', ReportFormat::Xml, Out);
        Log.Add('inner back data=' + Format(Blob.HasValue(), 0, 9));
    end;

    var
        Log: Codeunit "PRF Log";
}

reportextension 69630 "PRF Flow E1" extends "PRF Flow"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Render(1, RenderingPayload);
        DoFlow(1);
        Log.Add('end 1');
    end;

    local procedure DoFlow(Who: Integer)
    var
        Kind: Integer;
    begin
        Kind := Log.FlowFor(Who);
        if Kind = 0 then
            exit;
        Log.Add('flow ' + Format(Kind));
        case Kind of
            1:
                CurrReport.Quit();
            2:
                CurrReport.Break();
            3:
                CurrReport.Skip();
        end;
        Log.Add('after flow');
    end;

    var
        Log: Codeunit "PRF Log";
}

reportextension 69631 "PRF Flow E2" extends "PRF Flow"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Render(2, RenderingPayload);
        DoFlow(2);
        Log.Add('end 2');
    end;

    local procedure DoFlow(Who: Integer)
    var
        Kind: Integer;
    begin
        Kind := Log.FlowFor(Who);
        if Kind = 0 then
            exit;
        Log.Add('flow ' + Format(Kind));
        case Kind of
            1:
                CurrReport.Quit();
            2:
                CurrReport.Break();
            3:
                CurrReport.Skip();
        end;
        Log.Add('after flow');
    end;

    var
        Log: Codeunit "PRF Log";
}

reportextension 69632 "PRF Flow Proc E" extends "PRF Flow Proc"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Render(1, RenderingPayload);
        DoFlow(1);
        Log.Add('end 1');
    end;

    local procedure DoFlow(Who: Integer)
    var
        Kind: Integer;
    begin
        Kind := Log.FlowFor(Who);
        if Kind = 0 then
            exit;
        Log.Add('flow ' + Format(Kind));
        case Kind of
            1:
                CurrReport.Quit();
            2:
                CurrReport.Break();
            3:
                CurrReport.Skip();
        end;
        Log.Add('after flow');
    end;

    var
        Log: Codeunit "PRF Log";
}
