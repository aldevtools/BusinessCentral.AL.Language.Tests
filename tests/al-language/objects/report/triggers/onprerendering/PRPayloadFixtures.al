// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-triggers
// Fixtures of "PR Payload Tests": what one OnPreRendering payload carries between a report and two reportextensions.

codeunit 69310 "PR Payload Log" // local object: records what each trigger under test saw
{
    SingleInstance = true;

    var
        Entries: Text;
        ModeNo: Integer;

    procedure Init(NewMode: Integer)
    begin
        ModeNo := NewMode;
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

    procedure Keys(Payload: JsonObject) Result: Text
    var
        Name: Text;
    begin
        foreach Name in Payload.Keys() do
            Result += Name + ',';
    end;

    // Who: 0 is the report's own trigger, 1 the extension with the lower object id, 2 the one with the higher.
    procedure Act(Who: Integer; var Payload: JsonObject)
    var
        Items: JsonArray;
        Inner: JsonObject;
        Nothing: JsonValue;
    begin
        if (ModeNo = 4) and (Who = 1) then
            Payload.Add('version', '1.0.0.0');
        if (ModeNo = 5) and (Who = 1) then
            Payload.Add('version', '9.9');
        if (ModeNo = 6) and (Who = 1) then
            Payload.Add('saveformat', 5);
        if (ModeNo = 7) and (Who = 1) then
            Payload.Add('primaryDocument', 'x');
        if (ModeNo = 8) and (Who = 1) then
            Payload.Add('attachments', Items);
        if (ModeNo = 9) and (Who = 1) then
            Payload.Add('additionalDocuments', Items);
        if (ModeNo = 10) and (Who = 1) then begin
            Items.Add('abc');
            Payload.Add('additionalDocuments', Items);
        end;
        if (ModeNo = 11) and (Who = 1) then begin
            Nothing.SetValueToNull();
            Payload.Add('additionalDocuments', Nothing);
        end;
        if (ModeNo = 12) and (Who = 1) then
            Payload.Add('protection', Inner);
        if (ModeNo = 13) and (Who = 1) then begin
            Inner.Add('user', 'a');
            Inner.Add('admin', 'b');
            Payload.Add('protection', Inner);
        end;
        if (ModeNo = 14) and (Who = 1) then begin
            Payload.Add('version', '1.0.0.0');
            Payload.Add('additionalDocuments', Items);
        end;
        if (ModeNo = 20) and (Who = 1) then
            Payload.Add('Foo', 'x');
        if (ModeNo = 21) and (Who = 1) then
            Payload.Add('foo', Items);
        if (ModeNo = 22) and (Who = 1) then
            Payload.Add('Version', '1.0.0.0');
        if (ModeNo = 23) and (Who = 1) then
            Payload.Add('saveFormat', 'pdf');
        if (ModeNo = 24) and (Who = 1) then
            Payload.Add('attachment', Items);
        if (ModeNo = 25) and (Who = 1) then
            Payload.Add('relationship', 'x');
        if (ModeNo = 26) and (Who = 1) then begin
            Payload.Add('version', '1.0.0.0');
            Payload.Add('Foo', 'x');
        end;
        if (ModeNo = 27) and (Who = 1) then
            Payload.Add('version', 5);
        if (ModeNo = 28) and (Who = 1) then
            Payload.Add('saveformat', 'pdf');
        if (ModeNo = 29) and (Who = 1) then
            Payload.Add('saveformat', 'nonsense');
        if (ModeNo = 30) and (Who = 1) then
            Payload.Add('primaryDocument', 5);
        if (ModeNo = 31) and (Who = 1) then
            Payload.Add('attachments', 'text');
        if (ModeNo = 32) and (Who = 1) then begin
            Items.Add('x');
            Payload.Add('attachments', Items);
        end;
        if (ModeNo = 33) and (Who = 1) then
            Payload.Add('additionalDocuments', 'text');
        if (ModeNo = 34) and (Who = 1) then begin
            Items.Add(5);
            Payload.Add('additionalDocuments', Items);
        end;
        if (ModeNo = 35) and (Who = 1) then
            Payload.Add('protection', 'text');
        if (ModeNo = 36) and (Who = 1) then begin
            Inner.Add('Foo', 'a');
            Payload.Add('protection', Inner);
        end;
        if (ModeNo = 37) and (Who = 1) then
            Payload.ReadFrom('{"Foo":"x"}');
        if (ModeNo = 40) and (Who = 0) then
            Payload.Add('Foo', 'x');
        if (ModeNo = 41) and (Who = 0) then
            Payload.Add('Foo', 'x');
        if (ModeNo = 41) and (Who = 1) then
            Payload.Remove('Foo');
        if (ModeNo = 42) and (Who = 1) then
            Payload.Add('Foo', 'x');
        if (ModeNo = 42) and (Who = 2) then
            Payload.Remove('Foo');
        if (ModeNo = 43) and (Who = 0) then
            Payload.Add('Foo', 'x');
        if (ModeNo = 43) and (Who = 1) then
            Clear(Payload);
        if (ModeNo = 44) and (Who = 1) then
            Error('ext boom');
        if (ModeNo = 45) and (Who = 0) then
            Error('base boom');
    end;
}

report 69311 "PR Payload Base" // local object: its own trigger is under test
{
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(RowNo; Number) { }
        }
    }

    trigger OnPreReport()
    begin
        Log.Add('base pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('base post');
    end;

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Add('base render [' + Log.Keys(RenderingPayload) + ']');
        Log.Act(0, RenderingPayload);
    end;

    var
        Log: Codeunit "PR Payload Log";
}

// Declared before "PR Payload Ext A" on purpose: the higher object id comes first in the source.
reportextension 69313 "PR Payload Ext B" extends "PR Payload Base" // local object: its trigger is under test
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Add('extB [' + Log.Keys(RenderingPayload) + ']');
        Log.Act(2, RenderingPayload);
    end;

    var
        Log: Codeunit "PR Payload Log";
}

reportextension 69312 "PR Payload Ext A" extends "PR Payload Base" // local object: its trigger is under test
{
    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Add('extA [' + Log.Keys(RenderingPayload) + ']');
        Log.Act(1, RenderingPayload);
    end;

    var
        Log: Codeunit "PR Payload Log";
}

report 69314 "PR Payload Proc" // local object: a ProcessingOnly report with the trigger
{
    UsageCategory = None;
    UseRequestPage = false;
    ProcessingOnly = true;

    trigger OnPreReport()
    begin
        Log.Add('proc pre');
    end;

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    begin
        Log.Add('proc render');
        RenderingPayload.Add('Foo', 'x');
    end;

    var
        Log: Codeunit "PR Payload Log";
}
