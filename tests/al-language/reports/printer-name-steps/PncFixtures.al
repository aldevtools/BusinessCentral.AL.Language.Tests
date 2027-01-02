// Tables, switch, log and listeners for the cells of "Test PNC Cells": what GetFilename gets for a record, a caption and a
// language, also when the listener is bound during the forward event.

table 62744 "PNC Row"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Txt; Text[20]) { }
    }
    keys
    {
        key(PK; "No.") { }
        key(ByTxt; Txt) { }
    }
}

table 62745 "PNC Other"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Txt; Text[20]) { }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

codeunit 52312 "PNC Log"
{
    SingleInstance = true;

    var
        Txt: Text;

    procedure Clear()
    begin
        Txt := '';
    end;

    procedure Add(S: Text)
    begin
        Txt += S + ';';
    end;

    procedure Get(): Text
    begin
        exit(Txt);
    end;

    procedure Short(S: Text): Text
    begin
        if StrLen(S) <= 40 then
            exit(S);
        exit(StrSubstNo('%1#%2~%3', StrLen(S), CopyStr(S, 1, 10), CopyStr(S, StrLen(S) - 11)));
    end;
}

codeunit 52313 "PNC Switch"
{
    SingleInstance = true;

    var
        Current: Text;

    procedure Set(NewMode: Text)
    begin
        Current := NewMode;
    end;

    procedure Mode(): Text
    begin
        exit(Current);
    end;
}

codeunit 52314 "PNC Listener"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetFilename', '', false, false)]
    local procedure OnFileName(Caption: Text[250]; var FileName: Text; ReportRecordRef: RecordRef)
    var
        Log: Codeunit "PNC Log";
        Sw: Codeunit "PNC Switch";
    begin
        Log.Add(StrSubstNo('C=%1|F=%2|N=%3',Log.Short(Caption), Log.Short(FileName), ReportRecordRef.Number()));
        if ReportRecordRef.Number() = 0 then
            exit;
        Log.Add(StrSubstNo('G=%1|1=%2|2=%3', ReportRecordRef.GetFilters(),
            Format(ReportRecordRef.Field(1).Value), Format(ReportRecordRef.Field(2).Value)));
        Log.Add(StrSubstNo('R=%1|V=%2', Format(ReportRecordRef.RecordId()), ReportRecordRef.GetView(false)));
        Log.Add(StrSubstNo('T=%1|M=%2', ReportRecordRef.IsTemporary(), ReportRecordRef.MarkedOnly()));
        if Sw.Mode() <> 'more' then
            exit;
        Log.Add(StrSubstNo('Count=%1', ReportRecordRef.Count()));
        ReportRecordRef.FilterGroup(2);
        Log.Add(StrSubstNo('G2=%1|V2=%2', ReportRecordRef.GetFilters(), ReportRecordRef.GetView(false)));
        ReportRecordRef.FilterGroup(0);
    end;
}

codeunit 52315 "PNC FileOnly Listener"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetFilename', '', false, false)]
    local procedure OnFileName(var FileName: Text)
    var
        Log: Codeunit "PNC Log";
    begin
        Log.Add(StrSubstNo('only F=%1', Log.Short(FileName)));
    end;
}

codeunit 52316 "PNC Forward Binder"
{
    EventSubscriberInstance = Manual;

    var
        Listener: Codeunit "PNC Listener";

    // The listener this codeunit binds is an instance of its own, so only this codeunit can unbind it.
    procedure Release()
    begin
        if UnbindSubscription(Listener) then;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnGetFilename', '', false, false)]
    local procedure OnForward()
    var
        Log: Codeunit "PNC Log";
    begin
        Log.Add('bind');
        if BindSubscription(Listener) then;
    end;
}

codeunit 52318 "PNC Company Listener"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'GetFilename', '', false, false)]
    local procedure OnFileName(ReportRecordRef: RecordRef)
    var
        Log: Codeunit "PNC Log";
        Company: Text;
        Buffer: Text;
    begin
        Company := 'own';
        if ReportRecordRef.CurrentCompany() <> CompanyName() then
            Company := 'other';
        Buffer := Format(ReportRecordRef.Field(1).Value);
        if ReportRecordRef.FindFirst() then
            Log.Add(StrSubstNo('Co=%1|1=%2|first=%3|Count=%4', Company, Buffer,
                Format(ReportRecordRef.Field(1).Value), ReportRecordRef.Count()))
        else
            Log.Add(StrSubstNo('Co=%1|1=%2|none', Company, Buffer));
    end;
}
