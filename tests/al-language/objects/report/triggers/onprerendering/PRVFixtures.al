// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-triggers
// Scope: in-scope
// Fixtures used: "PRV Log", "Probe Observer"
// Fixtures of "PRV Value Tests": the reports whose OnPreRendering triggers are under test, and their log.

codeunit 69603 "PRV Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        JsonTxt: Text;
        Flow: Integer;
        Writer: Integer;
        Nest: Integer;
        AddedMember: Text;
        AddedDecimal: Boolean;

    procedure Init()
    begin
        Entries := '';
        JsonTxt := '';
        Flow := 0;
        Writer := -1;
        Nest := 0;
        AddedMember := '';
    end;

    procedure SetPayload(NewWriter: Integer; NewJson: Text)
    begin
        Writer := NewWriter;
        JsonTxt := NewJson;
    end;

    // The writer adds the number 1 with AL code, as a Decimal or as an Integer, to saveformat or relationship.
    procedure SetAdded(NewWriter: Integer; NewMember: Text; AsDecimal: Boolean)
    begin
        Writer := NewWriter;
        AddedMember := NewMember;
        AddedDecimal := AsDecimal;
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
        if (Who = Writer) and (AddedMember <> '') then
            AddNumber(Payload);
    end;

    local procedure AddNumber(var Payload: JsonObject)
    var
        Attachment: JsonObject;
        Attachments: JsonArray;
        Dec: Decimal;
        Int: Integer;
    begin
        Dec := 1.0;
        Int := 1;
        if AddedMember = 'relationship' then begin
            if AddedDecimal then
                Attachment.Add(AddedMember, Dec)
            else
                Attachment.Add(AddedMember, Int);
            Attachments.Add(Attachment);
            Payload.Add('attachments', Attachments);
        end else
            if AddedDecimal then
                Payload.Add(AddedMember, Dec)
            else
                Payload.Add(AddedMember, Int);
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

report 69610 "PRV Rdlc"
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
            LayoutFile = './objects/report/triggers/onprerendering/layouts/PRVR.rdlc';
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
        Log: Codeunit "PRV Log";
}

report 69611 "PRV None"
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
        Log: Codeunit "PRV Log";
}

report 69612 "PRV Rdlc X"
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
            LayoutFile = './objects/report/triggers/onprerendering/layouts/PRVR_PRVRdlcX.rdlc';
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
        Log: Codeunit "PRV Log";
}

report 69613 "PRV Val"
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
        Log: Codeunit "PRV Log";
}

report 69614 "PRV Val Proc"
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
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "PRV Log";
}

report 69615 "PRV Outer None"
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
        Inner(1);
    end;

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Render(0, RenderingPayload);
        Inner(2);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    local procedure Inner(Where: Integer)
    var
        Blob: Codeunit System.Utilities."Temp Blob";
        Out: OutStream;
        Ok: Boolean;
    begin
        // NestMode: hundreds = the trigger that calls, units 1 = statement, 2 = used result
        if Log.NestMode() div 100 <> Where then
            exit;
        Blob.CreateOutStream(Out);
        Log.Add('inner call');
        if Log.NestMode() mod 100 = 1 then
            Report.SaveAs(69613, '', ReportFormat::Xml, Out)
        else begin
            Ok := Report.SaveAs(69613, '', ReportFormat::Xml, Out);
            Log.Add('inner returned ' + Format(Ok, 0, 9) + ' data=' + Format(Blob.HasValue(), 0, 9) + ' text=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
        end;
        Log.Add('after inner');
    end;

    var
        Log: Codeunit "PRV Log";
}

report 69616 "PRV Outer Rdlc"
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
            LayoutFile = './objects/report/triggers/onprerendering/layouts/PRVR_PRVOuterRdlc.rdlc';
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
        Inner(1);
    end;

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Render(0, RenderingPayload);
        Inner(2);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    local procedure Inner(Where: Integer)
    var
        Blob: Codeunit System.Utilities."Temp Blob";
        Out: OutStream;
        Ok: Boolean;
    begin
        // NestMode: hundreds = the trigger that calls, units 1 = statement, 2 = used result
        if Log.NestMode() div 100 <> Where then
            exit;
        Blob.CreateOutStream(Out);
        Log.Add('inner call');
        if Log.NestMode() mod 100 = 1 then
            Report.SaveAs(69613, '', ReportFormat::Xml, Out)
        else begin
            Ok := Report.SaveAs(69613, '', ReportFormat::Xml, Out);
            Log.Add('inner returned ' + Format(Ok, 0, 9) + ' data=' + Format(Blob.HasValue(), 0, 9) + ' text=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
        end;
        Log.Add('after inner');
    end;

    var
        Log: Codeunit "PRV Log";
}

report 69617 "PRV Outer Word"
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
            LayoutFile = './objects/report/triggers/onprerendering/layouts/PRVW.docx';
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('pre');
        Inner(1);
    end;

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Render(0, RenderingPayload);
        Inner(2);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    local procedure Inner(Where: Integer)
    var
        Blob: Codeunit System.Utilities."Temp Blob";
        Out: OutStream;
        Ok: Boolean;
    begin
        // NestMode: hundreds = the trigger that calls, units 1 = statement, 2 = used result
        if Log.NestMode() div 100 <> Where then
            exit;
        Blob.CreateOutStream(Out);
        Log.Add('inner call');
        if Log.NestMode() mod 100 = 1 then
            Report.SaveAs(69613, '', ReportFormat::Xml, Out)
        else begin
            Ok := Report.SaveAs(69613, '', ReportFormat::Xml, Out);
            Log.Add('inner returned ' + Format(Ok, 0, 9) + ' data=' + Format(Blob.HasValue(), 0, 9) + ' text=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
        end;
        Log.Add('after inner');
    end;

    var
        Log: Codeunit "PRV Log";
}

report 69618 "PRV Outer NoneX"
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
        Inner(1);
    end;

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Render(0, RenderingPayload);
        Inner(2);
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    local procedure Inner(Where: Integer)
    var
        Blob: Codeunit System.Utilities."Temp Blob";
        Out: OutStream;
        Ok: Boolean;
    begin
        // NestMode: hundreds = the trigger that calls, units 1 = statement, 2 = used result
        if Log.NestMode() div 100 <> Where then
            exit;
        Blob.CreateOutStream(Out);
        Log.Add('inner call');
        if Log.NestMode() mod 100 = 1 then
            Report.SaveAs(69613, '', ReportFormat::Xml, Out)
        else begin
            Ok := Report.SaveAs(69613, '', ReportFormat::Xml, Out);
            Log.Add('inner returned ' + Format(Ok, 0, 9) + ' data=' + Format(Blob.HasValue(), 0, 9) + ' text=' + GetLastErrorText() + ' code=' + GetLastErrorCode());
        end;
        Log.Add('after inner');
    end;

    var
        Log: Codeunit "PRV Log";
}

reportextension 69610 "PRV Rdlc XE" extends "PRV Rdlc X"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Render(1, RenderingPayload);
    end;

    var
        Log: Codeunit "PRV Log";
}

reportextension 69611 "PRV Val E" extends "PRV Val"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Render(1, RenderingPayload);
    end;

    var
        Log: Codeunit "PRV Log";
}

reportextension 69612 "PRV Val Proc E" extends "PRV Val Proc"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Render(1, RenderingPayload);
    end;

    var
        Log: Codeunit "PRV Log";
}

reportextension 69613 "PRV Outer NoneXE" extends "PRV Outer NoneX"
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Render(5, RenderingPayload);
    end;

    var
        Log: Codeunit "PRV Log";
}
