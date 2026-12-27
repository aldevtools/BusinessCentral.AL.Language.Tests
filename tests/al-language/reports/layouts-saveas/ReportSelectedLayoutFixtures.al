// Fixtures for ReportSelectedLayoutTests.Codeunit.al: what Report.SaveAs does after Design-time Report Selection.SetSelectedLayout
// (al-runner 12252). A layout named broken holds the text box =Fields!DoesNotExist.Value, so it cannot render: a save that fails shows
// that Business Central rendered that layout.

// singleinstance-shared-on-purpose: the five test codeunits log through it, and every save clears the log before it runs, so
// nothing is carried from one test to the next.
codeunit 79500 "RSL Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Clear()
    begin
        Entries := '';
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry.Replace(Format(AppId()), '{app}') + ';';
    end;

    procedure All(): Text
    begin
        exit(Entries);
    end;

    procedure AppId(): Guid
    var
        Info: ModuleInfo;
    begin
        NavApp.GetCurrentModuleInfo(Info);
        exit(Info.Id());
    end;
}

// Only logs, and only for the reports of this file and report "Chart of Accounts".
codeunit 79501 "RSL Subscribers"
{
    local procedure Ours(ObjectId: Integer): Boolean
    begin
        exit(ObjectId in [Report::"RSL Two Working", Report::"RSL Broken Default", Report::"RSL Working Default", Report::"Chart of Accounts"]);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'SelectReportLayoutCode', '', false, false)]
    local procedure SelectLayoutCode(ObjectId: Integer; var LayoutCode: Text; var LayoutType: Option "None",RDLC,Word,Excel,Custom; var Success: Boolean)
    var
        Log: Codeunit "RSL Log";
    begin
        if Ours(ObjectId) then
            Log.Add('SelectReportLayoutCode(' + LayoutCode + ',' + Format(LayoutType) + ',' + Format(Success) + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'SelectedBuiltinLayoutType', '', false, false)]
    local procedure BuiltinType(ObjectID: Integer; var LayoutType: Option "None",RDLC,Word,Excel,Custom)
    var
        Log: Codeunit "RSL Log";
    begin
        if Ours(ObjectID) then
            Log.Add('SelectedBuiltinLayoutType(' + Format(LayoutType) + ')');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentReady', '', false, false)]
    local procedure DocumentReady(ObjectId: Integer; ObjectPayload: JsonObject; DocumentStream: InStream; var TargetStream: OutStream; var Success: Boolean)
    var
        Log: Codeunit "RSL Log";
        Token: JsonToken;
        Name: Text;
    begin
        if not Ours(ObjectId) then
            exit;
        if ObjectPayload.Get('layoutname', Token) then
            Name := Token.AsValue().AsText();
        // The built-in layout of the base report is named differently from one version to the next.
        if (ObjectId = Report::"Chart of Accounts") and not Name.StartsWith('Rsl') then
            Name := 'base';
        Log.Add('OnDocumentReady(' + Format(Success) + ',' + Name + ')');
    end;
}

codeunit 79502 "RSL Saves"
{
    var
        Log: Codeunit "RSL Log";
        Selection: Codeunit "Design-time Report Selection";

    procedure AppId(): Guid
    begin
        exit(Log.AppId());
    end;

    // Save, read the selection back, save again. Each save is a statement, so a failing one raises its error.
    procedure TwoSaves(var Observer: Codeunit "Probe Observer"; ReportId: Integer; Fmt: ReportFormat)
    begin
        OneSave(Observer, 'first', ReportId, Fmt);
        Held(Observer);
        OneSave(Observer, 'second', ReportId, Fmt);
        Selection.ClearLayoutSelection();
    end;

    procedure OneSave(var Observer: Codeunit "Probe Observer"; Name: Text; ReportId: Integer; Fmt: ReportFormat)
    var
        TempBlob: Codeunit "Temp Blob";
        Result: Text;
    begin
        Log.Clear();
        ClearLastError();
        if TrySaveStatement(ReportId, Fmt, TempBlob) then
            Result := 'ok ' + Head(TempBlob)
        else
            Result := 'error ' + LastError();
        Observer.Observe(Name, Result);
        Observer.Observe(Name + ' events', Log.All());
    end;

    // The same with the return value of Report.SaveAs used.
    procedure ReturnValueSave(var Observer: Codeunit "Probe Observer"; ReportId: Integer; Fmt: ReportFormat)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        RecRef: RecordRef;
        Saved: Boolean;
    begin
        TempBlob.CreateOutStream(OutS);
        Filtered(ReportId, RecRef);
        Log.Clear();
        ClearLastError();
        Saved := Report.SaveAs(ReportId, '', Fmt, OutS, RecRef);
        Observer.Observe('returned', Format(Saved, 0, 9) + ' ' + Head(TempBlob));
        Observer.Observe('error', LastError());
        Observer.Observe('events', Log.All());
        Held(Observer);
        Selection.ClearLayoutSelection();
    end;

    procedure Held(var Observer: Codeunit "Probe Observer")
    var
        Info: ModuleInfo;
        AppIdText: Text;
    begin
        AppIdText := Format(Selection.GetSelectedAppID());
        AppIdText := AppIdText.Replace(Format(Log.AppId()), '{app}');
        Observer.Observe('held', Selection.GetSelectedLayout() + '|' + AppIdText);
    end;

    // A failing render: only the error code area is kept. The text and the rest of the code come from the report renderer of the
    // server, which differs between builds. The other errors come from Business Central itself and are kept whole.
    local procedure LastError(): Text
    begin
        if GetLastErrorCode().StartsWith('ReportingService') then
            exit('rendering');
        exit('[' + GetLastErrorCode() + '] ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TrySaveStatement(ReportId: Integer; Fmt: ReportFormat; var TempBlob: Codeunit "Temp Blob")
    var
        OutS: OutStream;
        RecRef: RecordRef;
    begin
        TempBlob.CreateOutStream(OutS);
        Filtered(ReportId, RecRef);
        Report.SaveAs(ReportId, '', Fmt, OutS, RecRef);
    end;

    local procedure Filtered(ReportId: Integer; var RecRef: RecordRef)
    var
        Int: Record Integer;
        Account: Record "G/L Account";
    begin
        if ReportId = Report::"Chart of Accounts" then begin
            if Account.FindFirst() then
                Account.SetRange("No.", Account."No.");
            RecRef.GetTable(Account);
        end else begin
            Int.SetRange(Number, 1, 2);
            RecRef.GetTable(Int);
        end;
    end;

    local procedure Head(var TempBlob: Codeunit "Temp Blob"): Text
    var
        InS: InStream;
        Txt: Text;
    begin
        if TempBlob.Length() = 0 then
            exit('empty');
        TempBlob.CreateInStream(InS, TextEncoding::Windows);
        InS.ReadText(Txt, 60);
        if Txt.StartsWith('%PDF-') then
            exit('pdf');
        if Txt.StartsWith('PK') then
            exit('zip');
        if Txt.Contains('<?xml') then
            exit('xml');
        exit('other');
    end;
}

report 79400 "RSL Two Working"
{
    DefaultRenderingLayout = RslFirstLayout;

    dataset
    {
        dataitem(Int; Integer)
        {
            column(Number; Number) { }
        }
    }

    rendering
    {
        layout(RslFirstLayout) { Type = RDLC; LayoutFile = './reports/layouts-saveas/RslFirst.rdlc'; }
        layout(RslSecondLayout) { Type = RDLC; LayoutFile = './reports/layouts-saveas/RslSecond.rdlc'; }
    }

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    var
        Log: Codeunit "RSL Log";
    begin
        Log.Add('OnPreRendering');
    end;
}

report 79401 "RSL Broken Default"
{
    DefaultRenderingLayout = RslBrokenLayout;

    dataset
    {
        dataitem(Int; Integer)
        {
            column(Number; Number) { }
        }
    }

    rendering
    {
        layout(RslBrokenLayout) { Type = RDLC; LayoutFile = './reports/layouts-saveas/RslBroken.rdlc'; }
        layout(RslWorkingLayout) { Type = RDLC; LayoutFile = './reports/layouts-saveas/RslWorking.rdlc'; }
    }

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    var
        Log: Codeunit "RSL Log";
    begin
        Log.Add('OnPreRendering');
    end;
}

report 79402 "RSL Working Default"
{
    DefaultRenderingLayout = RslGoodLayout;

    dataset
    {
        dataitem(Int; Integer)
        {
            column(Number; Number) { }
        }
    }

    rendering
    {
        layout(RslGoodLayout) { Type = RDLC; LayoutFile = './reports/layouts-saveas/RslGood.rdlc'; }
        layout(RslBadLayout) { Type = RDLC; LayoutFile = './reports/layouts-saveas/RslBad.rdlc'; }
    }

    trigger OnPreRendering(var RenderingPayload: JsonObject)
    var
        Log: Codeunit "RSL Log";
    begin
        Log.Add('OnPreRendering');
    end;
}

reportextension 79403 "RSL Chart Of Accounts Ext" extends "Chart of Accounts"
{
    rendering
    {
        layout(RslExtBroken) { Type = RDLC; LayoutFile = './reports/layouts-saveas/RslExtBroken.rdlc'; }
        layout(RslExtWorking) { Type = RDLC; LayoutFile = './reports/layouts-saveas/RslExtWorking.rdlc'; }
    }
}
