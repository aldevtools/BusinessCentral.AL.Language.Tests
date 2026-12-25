// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 79783-79795 (WLE Info, WLE Line, FactBox pages, Worksheets, WLE Log, WLE Task, WLE Tests);
//   enum 79781 "WLE Doc" in cross-app fixture A (WleXaDoc.al), enumextension 79782 "WLE Doc Ext" in cross-app fixture B (WleXbDocExt.al)
// Probe: from al-runner issue 8230 (a search Worksheet whose test filters a Boolean or Enum field with a text that starts with '='). The file
//   WorksheetLanding.al measured where a TestPage stands after the dropped call. This file measures the neighbors: the Enum field with an enumextension
//   (the filter text is a name of a base value, a name of an extension value, a caption with a space, an ordinal, with and without the leading '=');
//   multi-word enum member names with and without quotes after '='; FactBox pages with OnFindRecord, with OnFindRecord, OnAfterGetRecord and
//   OnOpenPage, and with a page background task enqueued in OnAfterGetCurrRecord; a Boolean '=No' dropped followed by an Enum '=Order' dropped,
//   by a real Enum filter; and a dropped text after a real filter on the same field.
// Rows of the temporary source (table WLE Line; Id, DocType, IsHist, Name): 1 Quote No R1, 2 Order No R2, 3 Mock Yes R3, 4 ExtVal Yes R4,
//   5 Multi Ext No R5, 6 Blanket Order Yes R6. Every cell opens the page, fills it, goes to row 3, calls SetFilter on the Filter part of the TestPage,
//   then reads the filter texts, the current Id and the trigger log, then Next(), First() and the Ids reached by Next() from the first row.
// local object: the page shapes (Worksheet, temporary source, FactBox on another table, trigger sets) and the enum extension are what the tests check.
// What BC did: see the assertions (measured by the pull request's CI run).
// The enum and its extension are in two different apps, as in the reporter's setup. An earlier standalone comparison with both in one app gave the
//   same observations on 27.5, 28.5 and 29.0; 22 tests have got a continuation since, which that comparison did not cover.
// BC versions: 27.5, 28.5, 29.0

table 79783 "WLE Info"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[30]) { }
        field(2; Descr; Text[30]) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

table 79784 "WLE Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; DocType; Enum "WLE Doc") { }
        field(3; IsHist; Boolean) { }
        field(4; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    local procedure AddRow(NewId: Integer; NewType: Enum "WLE Doc"; NewHist: Boolean)
    var
        Info: Record "WLE Info";
    begin
        Rec.Init();
        Rec.Id := NewId;
        Rec.DocType := NewType;
        Rec.IsHist := NewHist;
        Rec.Name := 'R' + Format(NewId);
        Rec.Insert();
        Info.Init();
        Info.Code := Rec.Name;
        Info.Descr := 'I' + Format(NewId);
        Info.Insert();
    end;

    procedure SixRows()
    var
        Info: Record "WLE Info";
    begin
        Rec.Reset();
        Rec.DeleteAll();
        Info.DeleteAll();
        AddRow(1, "WLE Doc"::Quote, false);
        AddRow(2, "WLE Doc"::"Order", false);
        AddRow(3, "WLE Doc"::Mock, true);
        AddRow(4, "WLE Doc"::ExtVal, true);
        AddRow(5, "WLE Doc"::"Multi Ext", false);
        AddRow(6, "WLE Doc"::"Blanket Order", true);
    end;
}

page 79785 "WLE FB Base"
{
    PageType = CardPart;
    SourceTable = "WLE Info";
    Caption = 'WLE FB Base';

    layout
    {
        area(Content)
        {
            field(CodeCtl; Rec.Code) { ApplicationArea = All; }
            field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLE Log";
    begin
        Log.Add('F.AGR:' + Rec.Code);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLE Log";
    begin
        Log.Add('F.AGCR:' + Rec.Code);
    end;
}

page 79786 "WLE FB Find"
{
    PageType = CardPart;
    SourceTable = "WLE Info";
    Caption = 'WLE FB Find';

    layout
    {
        area(Content)
        {
            field(CodeCtl; Rec.Code) { ApplicationArea = All; }
            field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLE Log";
    begin
        Log.Add('F.Find:' + Which);
        exit(Rec.Find(Which));
    end;
}

page 79787 "WLE FB Full"
{
    PageType = CardPart;
    SourceTable = "WLE Info";
    Caption = 'WLE FB Full';

    layout
    {
        area(Content)
        {
            field(CodeCtl; Rec.Code) { ApplicationArea = All; }
            field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "WLE Log";
    begin
        Log.Add('F.Open');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLE Log";
    begin
        Log.Add('F.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLE Log";
    begin
        Log.Add('F.AGR:' + Rec.Code);
    end;
}

page 79788 "WLE FB Task"
{
    PageType = CardPart;
    SourceTable = "WLE Info";
    Caption = 'WLE FB Task';

    layout
    {
        area(Content)
        {
            field(CodeCtl; Rec.Code) { ApplicationArea = All; }
            field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
        }
    }

    var
        TaskId: Integer;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLE Log";
        Params: Dictionary of [Text, Text];
    begin
        Log.Add('F.AGCR:' + Rec.Code);
        Params.Add('code', Rec.Code);
        CurrPage.EnqueueBackgroundTask(TaskId, Codeunit::"WLE Task", Params, 0, PageBackgroundTaskErrorLevel::Ignore);
        Log.Add('F.Enq');
    end;

    trigger OnPageBackgroundTaskCompleted(DoneTaskId: Integer; Results: Dictionary of [Text, Text])
    var
        Log: Codeunit "WLE Log";
        Val: Text;
    begin
        if Results.Get('code', Val) then;
        Log.Add('F.Done:' + Val);
    end;

    trigger OnPageBackgroundTaskError(ErrTaskId: Integer; ErrorCode: Text; ErrorText: Text; ErrorCallStack: Text; var IsHandled: Boolean)
    var
        Log: Codeunit "WLE Log";
    begin
        Log.Add('F.Err:' + ErrorCode);
        IsHandled := true;
    end;
}

page 79789 "WLE WS Base"
{
    PageType = Worksheet;
    SourceTable = "WLE Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLE WS Base';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocTypeCtl; Rec.DocType) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "WLE FB Base")
            {
                ApplicationArea = All;
                SubPageLink = Code = field(Name);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Reset();
                    Rec.SixRows();
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLE Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLE Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLE Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLE Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 79790 "WLE WS Find"
{
    PageType = Worksheet;
    SourceTable = "WLE Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLE WS Find';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocTypeCtl; Rec.DocType) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "WLE FB Find")
            {
                ApplicationArea = All;
                SubPageLink = Code = field(Name);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Reset();
                    Rec.SixRows();
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLE Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLE Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLE Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLE Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 79791 "WLE WS Full"
{
    PageType = Worksheet;
    SourceTable = "WLE Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLE WS Full';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocTypeCtl; Rec.DocType) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "WLE FB Full")
            {
                ApplicationArea = All;
                SubPageLink = Code = field(Name);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Reset();
                    Rec.SixRows();
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLE Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLE Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLE Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLE Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

page 79792 "WLE WS Task"
{
    PageType = Worksheet;
    SourceTable = "WLE Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    Caption = 'WLE WS Task';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocTypeCtl; Rec.DocType) { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "WLE FB Task")
            {
                ApplicationArea = All;
                SubPageLink = Code = field(Name);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Reset();
                    Rec.SixRows();
                    if Rec.FindFirst() then;
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Log: Codeunit "WLE Log";
    begin
        Log.Add('H.Find:' + Which);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Log: Codeunit "WLE Log";
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('H.Next:' + Format(Steps) + '>' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "WLE Log";
    begin
        Log.Add('H.AGR:' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "WLE Log";
    begin
        Log.Add('H.AGCR:' + Format(Rec.Id));
    end;
}

codeunit 79793 "WLE Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Entries;
        Entries := '';
        if Result = '' then
            exit('-');
        exit(Result);
    end;
}

codeunit 79794 "WLE Task"
{
    trigger OnRun()
    var
        Params: Dictionary of [Text, Text];
        Res: Dictionary of [Text, Text];
        Val: Text;
    begin
        Params := Page.GetBackgroundParameters();
        if Params.Get('code', Val) then;
        Res.Add('code', Val);
        Page.SetBackgroundTaskResult(Res);
    end;
}

codeunit 79795 "WLE Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "WLE Log";

    local procedure Initialize()
    var
        Line: Record "WLE Line";
        Info: Record "WLE Info";
    begin
        Line.DeleteAll();
        Info.DeleteAll();
        Log.Take();
        ClearLastError();
    end;

    [TryFunction]
    local procedure TrySetB(var P: TestPage "WLE WS Base"; Fld: Text; Txt: Text)
    begin
        if Fld = 'enum' then
            P.Filter.SetFilter(DocType, Txt)
        else
            P.Filter.SetFilter(IsHist, Txt);
    end;

    local procedure RunB(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLE WS Base";
        Pfx: Text;
        Ids: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Pfx := Mode + '.' + Cell + '.';
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        case Cell of
            'n_name_base':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', '=Order');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'n_name_mock':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', '=Mock');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'n_name_ext':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', '=ExtVal');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'n_cap_mock':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', '=Mock Document');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'n_cap_ext':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', '=Ext Value');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'n_ord_base':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', '=1');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'n_ord_ext':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', '=10');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'p_name_base':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', 'Order');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'p_name_mock':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', 'Mock');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'p_name_ext':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', 'ExtVal');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'p_cap_mock':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', 'Mock Document');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'p_cap_ext':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', 'Ext Value');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'p_ord_base':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', '1');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'p_ord_ext':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', '10');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'm_eq_blanket':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', '=Blanket Order');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'm_eq_blanket_q':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', '="Blanket Order"');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'm_eq_blanket_pre':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', '=Blanket');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'm_eq_multi':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', '=Multi Ext');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'm_eq_multi_q':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', '="Multi Ext"');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'm_p_blanket':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', 'Blanket Order');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'm_p_blanket_q':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', '"Blanket Order"');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'm_p_multi':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', 'Multi Ext');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'm_p_multi_q':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', '"Multi Ext"');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'm_p_blanket_pre':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', 'Blanket');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'c_nocall':
                begin
                    P.GoToKey(3);
                    Log.Take();
                end;
            'c_empty':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', '');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            's_bool_enum':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'bool', '=No');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                    Ok := TrySetB(P, 'enum', '=Order');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            's_bool_enum_real':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'bool', '=No');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                    Ok := TrySetB(P, 'enum', '=Order');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                    Ok := TrySetB(P, 'enum', '<>Order');
                    O.Observe(Pfx + 's3', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err3');
                    O.Observe(Pfx + 'log3', Log.Take());
                end;
            's_bool_real':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'bool', '=No');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                    Ok := TrySetB(P, 'enum', '<>Order');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            's_real_drop_enum':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', '<>Order');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                    Ok := TrySetB(P, 'enum', '=Order');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            's_real_drop_bool':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'bool', 'Yes');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                    Ok := TrySetB(P, 'bool', '=No');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            's_enum_drop_bool':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', '=Order');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                    Ok := TrySetB(P, 'bool', '=No');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            's_real_enum_drop_bool':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', '<>Order');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                    Ok := TrySetB(P, 'bool', '=No');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            's_bool_drop_real':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'bool', '=No');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                    Ok := TrySetB(P, 'bool', 'Yes');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            's_real_empty_enum':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', '<>Order');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                    Ok := TrySetB(P, 'enum', '');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            's_real_empty_bool':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'bool', 'Yes');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                    Ok := TrySetB(P, 'bool', '');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
            'n_only':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', '=');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'n_space':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', '= Order');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'r_ne_cap_ext':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', '<>Ext Value');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'r_ne_name_ext':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', '<>ExtVal');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'r_or_cap':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', 'Order|Ext Value');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'r_or_name':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', 'Order|ExtVal');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'r_eq_or':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', '=Order|=Quote');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'r_range_ord':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', '1..10');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            's_drop_drop_same':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetB(P, 'enum', '=Order');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                    Ok := TrySetB(P, 'enum', '=Quote');
                    O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err2');
                    O.Observe(Pfx + 'log2', Log.Take());
                end;
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < 10) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
    end;

    [TryFunction]
    local procedure TrySetF(var P: TestPage "WLE WS Find"; Fld: Text; Txt: Text)
    begin
        if Fld = 'enum' then
            P.Filter.SetFilter(DocType, Txt)
        else
            P.Filter.SetFilter(IsHist, Txt);
    end;

    local procedure RunF(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLE WS Find";
        Pfx: Text;
        Ids: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Pfx := Mode + '.' + Cell + '.';
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        case Cell of
            'c_nocall':
                begin
                    P.GoToKey(3);
                    Log.Take();
                end;
            'c_empty':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetF(P, 'enum', '');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'drop_enum':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetF(P, 'enum', '=Order');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'drop_bool':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetF(P, 'bool', '=0');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'real_enum':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetF(P, 'enum', '<>Order');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < 10) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
    end;

    [TryFunction]
    local procedure TrySetU(var P: TestPage "WLE WS Full"; Fld: Text; Txt: Text)
    begin
        if Fld = 'enum' then
            P.Filter.SetFilter(DocType, Txt)
        else
            P.Filter.SetFilter(IsHist, Txt);
    end;

    local procedure RunU(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLE WS Full";
        Pfx: Text;
        Ids: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Pfx := Mode + '.' + Cell + '.';
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        case Cell of
            'c_nocall':
                begin
                    P.GoToKey(3);
                    Log.Take();
                end;
            'c_empty':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetU(P, 'enum', '');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'drop_enum':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetU(P, 'enum', '=Order');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'drop_bool':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetU(P, 'bool', '=0');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'real_enum':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetU(P, 'enum', '<>Order');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < 10) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
    end;

    [TryFunction]
    local procedure TrySetT(var P: TestPage "WLE WS Task"; Fld: Text; Txt: Text)
    begin
        if Fld = 'enum' then
            P.Filter.SetFilter(DocType, Txt)
        else
            P.Filter.SetFilter(IsHist, Txt);
    end;

    local procedure RunT(Mode: Text; Cell: Text; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLE WS Task";
        Pfx: Text;
        Ids: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Pfx := Mode + '.' + Cell + '.';
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        case Cell of
            'c_nocall':
                begin
                    P.GoToKey(3);
                    Log.Take();
                end;
            'c_empty':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetT(P, 'enum', '');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'drop_enum':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetT(P, 'enum', '=Order');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'drop_bool':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetT(P, 'bool', '=0');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
            'real_enum':
                begin
                    P.GoToKey(3);
                    Log.Take();
                    Ok := TrySetT(P, 'enum', '<>Order');
                    O.Observe(Pfx + 's1', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.Filter.GetFilter(IsHist) + '|' + P.IdCtl.Value());
                    if not Ok then
                        O.ObserveError(Pfx + 'err1');
                    O.Observe(Pfx + 'log1', Log.Take());
                end;
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < 10) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
    end;

    [Test]
    procedure Cell_B_Edit_n_name_base()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'n_name_base', Observer);
        Observer.Expect('Edit.n_name_base.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.n_name_base.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.n_name_base.s1', 'Yes|||1');
        Observer.Expect('Edit.n_name_base.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.n_name_base.next', 'Yes:2');
        Observer.Expect('Edit.n_name_base.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.n_name_base.first', 'Yes:1');
        Observer.Expect('Edit.n_name_base.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.n_name_base.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_n_name_base()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'n_name_base', Observer);
        Observer.Expect('View.n_name_base.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.n_name_base.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.n_name_base.s1', 'Yes|||1');
        Observer.Expect('View.n_name_base.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.n_name_base.next', 'Yes:2');
        Observer.Expect('View.n_name_base.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.n_name_base.first', 'Yes:1');
        Observer.Expect('View.n_name_base.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.n_name_base.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_n_name_mock()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'n_name_mock', Observer);
        Observer.Expect('Edit.n_name_mock.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.n_name_mock.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.n_name_mock.s1', 'Yes|||1');
        Observer.Expect('Edit.n_name_mock.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.n_name_mock.next', 'Yes:2');
        Observer.Expect('Edit.n_name_mock.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.n_name_mock.first', 'Yes:1');
        Observer.Expect('Edit.n_name_mock.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.n_name_mock.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_n_name_mock()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'n_name_mock', Observer);
        Observer.Expect('View.n_name_mock.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.n_name_mock.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.n_name_mock.s1', 'Yes|||1');
        Observer.Expect('View.n_name_mock.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.n_name_mock.next', 'Yes:2');
        Observer.Expect('View.n_name_mock.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.n_name_mock.first', 'Yes:1');
        Observer.Expect('View.n_name_mock.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.n_name_mock.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_n_name_ext()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'n_name_ext', Observer);
        Observer.Expect('Edit.n_name_ext.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.n_name_ext.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.n_name_ext.s1', 'Yes|||1');
        Observer.Expect('Edit.n_name_ext.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.n_name_ext.next', 'Yes:2');
        Observer.Expect('Edit.n_name_ext.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.n_name_ext.first', 'Yes:1');
        Observer.Expect('Edit.n_name_ext.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.n_name_ext.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_n_name_ext()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'n_name_ext', Observer);
        Observer.Expect('View.n_name_ext.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.n_name_ext.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.n_name_ext.s1', 'Yes|||1');
        Observer.Expect('View.n_name_ext.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.n_name_ext.next', 'Yes:2');
        Observer.Expect('View.n_name_ext.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.n_name_ext.first', 'Yes:1');
        Observer.Expect('View.n_name_ext.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.n_name_ext.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_n_cap_mock()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'n_cap_mock', Observer);
        Observer.Expect('Edit.n_cap_mock.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.n_cap_mock.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.n_cap_mock.s1', 'Yes|||1');
        Observer.Expect('Edit.n_cap_mock.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.n_cap_mock.next', 'Yes:2');
        Observer.Expect('Edit.n_cap_mock.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.n_cap_mock.first', 'Yes:1');
        Observer.Expect('Edit.n_cap_mock.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.n_cap_mock.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_n_cap_mock()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'n_cap_mock', Observer);
        Observer.Expect('View.n_cap_mock.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.n_cap_mock.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.n_cap_mock.s1', 'Yes|||1');
        Observer.Expect('View.n_cap_mock.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.n_cap_mock.next', 'Yes:2');
        Observer.Expect('View.n_cap_mock.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.n_cap_mock.first', 'Yes:1');
        Observer.Expect('View.n_cap_mock.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.n_cap_mock.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_n_cap_ext()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'n_cap_ext', Observer);
        Observer.Expect('Edit.n_cap_ext.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.n_cap_ext.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.n_cap_ext.s1', 'Yes|||1');
        Observer.Expect('Edit.n_cap_ext.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.n_cap_ext.next', 'Yes:2');
        Observer.Expect('Edit.n_cap_ext.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.n_cap_ext.first', 'Yes:1');
        Observer.Expect('Edit.n_cap_ext.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.n_cap_ext.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_n_cap_ext()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'n_cap_ext', Observer);
        Observer.Expect('View.n_cap_ext.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.n_cap_ext.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.n_cap_ext.s1', 'Yes|||1');
        Observer.Expect('View.n_cap_ext.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.n_cap_ext.next', 'Yes:2');
        Observer.Expect('View.n_cap_ext.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.n_cap_ext.first', 'Yes:1');
        Observer.Expect('View.n_cap_ext.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.n_cap_ext.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_n_ord_base()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'n_ord_base', Observer);
        Observer.Expect('Edit.n_ord_base.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.n_ord_base.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.n_ord_base.s1', 'Yes|||1');
        Observer.Expect('Edit.n_ord_base.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.n_ord_base.next', 'Yes:2');
        Observer.Expect('Edit.n_ord_base.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.n_ord_base.first', 'Yes:1');
        Observer.Expect('Edit.n_ord_base.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.n_ord_base.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_n_ord_base()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'n_ord_base', Observer);
        Observer.Expect('View.n_ord_base.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.n_ord_base.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.n_ord_base.s1', 'Yes|||1');
        Observer.Expect('View.n_ord_base.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.n_ord_base.next', 'Yes:2');
        Observer.Expect('View.n_ord_base.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.n_ord_base.first', 'Yes:1');
        Observer.Expect('View.n_ord_base.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.n_ord_base.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_n_ord_ext()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'n_ord_ext', Observer);
        Observer.Expect('Edit.n_ord_ext.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.n_ord_ext.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.n_ord_ext.s1', 'Yes|||1');
        Observer.Expect('Edit.n_ord_ext.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.n_ord_ext.next', 'Yes:2');
        Observer.Expect('Edit.n_ord_ext.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.n_ord_ext.first', 'Yes:1');
        Observer.Expect('Edit.n_ord_ext.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.n_ord_ext.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_n_ord_ext()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'n_ord_ext', Observer);
        Observer.Expect('View.n_ord_ext.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.n_ord_ext.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.n_ord_ext.s1', 'Yes|||1');
        Observer.Expect('View.n_ord_ext.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.n_ord_ext.next', 'Yes:2');
        Observer.Expect('View.n_ord_ext.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.n_ord_ext.first', 'Yes:1');
        Observer.Expect('View.n_ord_ext.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.n_ord_ext.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_p_name_base()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'p_name_base', Observer);
        Observer.Expect('Edit.p_name_base.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.p_name_base.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.p_name_base.s1', 'Yes|Order||2');
        Observer.Expect('Edit.p_name_base.log1', 'H.Find:-;H.AGR:2;H.Next:1>0;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.p_name_base.next', 'Yes:0');
        Observer.Expect('Edit.p_name_base.nextlog', 'H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.p_name_base.first', 'Yes:2');
        Observer.Expect('Edit.p_name_base.firstlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.p_name_base.ids', '2,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_p_name_base()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'p_name_base', Observer);
        Observer.Expect('View.p_name_base.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.p_name_base.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.p_name_base.s1', 'Yes|Order||2');
        Observer.Expect('View.p_name_base.log1', 'H.Find:-;H.AGR:2;H.Next:1>0;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.p_name_base.next', 'Yes:0');
        Observer.Expect('View.p_name_base.nextlog', 'H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.p_name_base.first', 'Yes:2');
        Observer.Expect('View.p_name_base.firstlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.p_name_base.ids', '2,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_p_name_mock()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'p_name_mock', Observer);
        Observer.Expect('Edit.p_name_mock.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.p_name_mock.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.p_name_mock.s1', 'Yes|||1');
        Observer.Expect('Edit.p_name_mock.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.p_name_mock.next', 'Yes:2');
        Observer.Expect('Edit.p_name_mock.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.p_name_mock.first', 'Yes:1');
        Observer.Expect('Edit.p_name_mock.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.p_name_mock.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_p_name_mock()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'p_name_mock', Observer);
        Observer.Expect('View.p_name_mock.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.p_name_mock.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.p_name_mock.s1', 'Yes|||1');
        Observer.Expect('View.p_name_mock.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.p_name_mock.next', 'Yes:2');
        Observer.Expect('View.p_name_mock.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.p_name_mock.first', 'Yes:1');
        Observer.Expect('View.p_name_mock.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.p_name_mock.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_p_name_ext()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'p_name_ext', Observer);
        Observer.Expect('Edit.p_name_ext.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.p_name_ext.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.p_name_ext.s1', 'Yes|||1');
        Observer.Expect('Edit.p_name_ext.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.p_name_ext.next', 'Yes:2');
        Observer.Expect('Edit.p_name_ext.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.p_name_ext.first', 'Yes:1');
        Observer.Expect('Edit.p_name_ext.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.p_name_ext.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_p_name_ext()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'p_name_ext', Observer);
        Observer.Expect('View.p_name_ext.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.p_name_ext.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.p_name_ext.s1', 'Yes|||1');
        Observer.Expect('View.p_name_ext.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.p_name_ext.next', 'Yes:2');
        Observer.Expect('View.p_name_ext.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.p_name_ext.first', 'Yes:1');
        Observer.Expect('View.p_name_ext.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.p_name_ext.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_p_cap_mock()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'p_cap_mock', Observer);
        Observer.Expect('Edit.p_cap_mock.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.p_cap_mock.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.p_cap_mock.s1', 'Yes|Mock Document||3');
        Observer.Expect('Edit.p_cap_mock.log1', 'H.Find:-;H.AGR:3;H.Next:1>0;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.p_cap_mock.next', 'Yes:0');
        Observer.Expect('Edit.p_cap_mock.nextlog', 'H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.p_cap_mock.first', 'Yes:3');
        Observer.Expect('Edit.p_cap_mock.firstlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('Edit.p_cap_mock.ids', '3,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_p_cap_mock()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'p_cap_mock', Observer);
        Observer.Expect('View.p_cap_mock.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.p_cap_mock.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.p_cap_mock.s1', 'Yes|Mock Document||3');
        Observer.Expect('View.p_cap_mock.log1', 'H.Find:-;H.AGR:3;H.Next:1>0;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.p_cap_mock.next', 'Yes:0');
        Observer.Expect('View.p_cap_mock.nextlog', 'H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.p_cap_mock.first', 'Yes:3');
        Observer.Expect('View.p_cap_mock.firstlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('View.p_cap_mock.ids', '3,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_p_cap_ext()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'p_cap_ext', Observer);
        Observer.Expect('Edit.p_cap_ext.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.p_cap_ext.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.p_cap_ext.s1', 'Yes|Ext Value||4');
        Observer.Expect('Edit.p_cap_ext.log1', 'H.Find:-;H.AGR:4;H.Next:1>0;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.p_cap_ext.next', 'Yes:0');
        Observer.Expect('Edit.p_cap_ext.nextlog', 'H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.p_cap_ext.first', 'Yes:4');
        Observer.Expect('Edit.p_cap_ext.firstlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.p_cap_ext.ids', '4,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_p_cap_ext()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'p_cap_ext', Observer);
        Observer.Expect('View.p_cap_ext.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.p_cap_ext.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.p_cap_ext.s1', 'Yes|Ext Value||4');
        Observer.Expect('View.p_cap_ext.log1', 'H.Find:-;H.AGR:4;H.Next:1>0;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.p_cap_ext.next', 'Yes:0');
        Observer.Expect('View.p_cap_ext.nextlog', 'H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.p_cap_ext.first', 'Yes:4');
        Observer.Expect('View.p_cap_ext.firstlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.p_cap_ext.ids', '4,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_p_ord_base()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'p_ord_base', Observer);
        Observer.Expect('Edit.p_ord_base.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.p_ord_base.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.p_ord_base.s1', 'Yes|Order||2');
        Observer.Expect('Edit.p_ord_base.log1', 'H.Find:-;H.AGR:2;H.Next:1>0;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.p_ord_base.next', 'Yes:0');
        Observer.Expect('Edit.p_ord_base.nextlog', 'H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.p_ord_base.first', 'Yes:2');
        Observer.Expect('Edit.p_ord_base.firstlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.p_ord_base.ids', '2,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_p_ord_base()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'p_ord_base', Observer);
        Observer.Expect('View.p_ord_base.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.p_ord_base.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.p_ord_base.s1', 'Yes|Order||2');
        Observer.Expect('View.p_ord_base.log1', 'H.Find:-;H.AGR:2;H.Next:1>0;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.p_ord_base.next', 'Yes:0');
        Observer.Expect('View.p_ord_base.nextlog', 'H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.p_ord_base.first', 'Yes:2');
        Observer.Expect('View.p_ord_base.firstlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.p_ord_base.ids', '2,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_p_ord_ext()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'p_ord_ext', Observer);
        Observer.Expect('Edit.p_ord_ext.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.p_ord_ext.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.p_ord_ext.s1', 'Yes|Ext Value||4');
        Observer.Expect('Edit.p_ord_ext.log1', 'H.Find:-;H.AGR:4;H.Next:1>0;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.p_ord_ext.next', 'Yes:0');
        Observer.Expect('Edit.p_ord_ext.nextlog', 'H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.p_ord_ext.first', 'Yes:4');
        Observer.Expect('Edit.p_ord_ext.firstlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.p_ord_ext.ids', '4,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_p_ord_ext()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'p_ord_ext', Observer);
        Observer.Expect('View.p_ord_ext.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.p_ord_ext.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.p_ord_ext.s1', 'Yes|Ext Value||4');
        Observer.Expect('View.p_ord_ext.log1', 'H.Find:-;H.AGR:4;H.Next:1>0;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.p_ord_ext.next', 'Yes:0');
        Observer.Expect('View.p_ord_ext.nextlog', 'H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.p_ord_ext.first', 'Yes:4');
        Observer.Expect('View.p_ord_ext.firstlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.p_ord_ext.ids', '4,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_m_eq_blanket()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'm_eq_blanket', Observer);
        Observer.Expect('Edit.m_eq_blanket.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.m_eq_blanket.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.m_eq_blanket.s1', 'Yes|||1');
        Observer.Expect('Edit.m_eq_blanket.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.m_eq_blanket.next', 'Yes:2');
        Observer.Expect('Edit.m_eq_blanket.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.m_eq_blanket.first', 'Yes:1');
        Observer.Expect('Edit.m_eq_blanket.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.m_eq_blanket.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_m_eq_blanket()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'm_eq_blanket', Observer);
        Observer.Expect('View.m_eq_blanket.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.m_eq_blanket.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.m_eq_blanket.s1', 'Yes|||1');
        Observer.Expect('View.m_eq_blanket.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.m_eq_blanket.next', 'Yes:2');
        Observer.Expect('View.m_eq_blanket.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.m_eq_blanket.first', 'Yes:1');
        Observer.Expect('View.m_eq_blanket.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.m_eq_blanket.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_m_eq_blanket_q()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'm_eq_blanket_q', Observer);
        Observer.Expect('Edit.m_eq_blanket_q.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.m_eq_blanket_q.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.m_eq_blanket_q.s1', 'Yes|||1');
        Observer.Expect('Edit.m_eq_blanket_q.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.m_eq_blanket_q.next', 'Yes:2');
        Observer.Expect('Edit.m_eq_blanket_q.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.m_eq_blanket_q.first', 'Yes:1');
        Observer.Expect('Edit.m_eq_blanket_q.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.m_eq_blanket_q.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_m_eq_blanket_q()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'm_eq_blanket_q', Observer);
        Observer.Expect('View.m_eq_blanket_q.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.m_eq_blanket_q.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.m_eq_blanket_q.s1', 'Yes|||1');
        Observer.Expect('View.m_eq_blanket_q.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.m_eq_blanket_q.next', 'Yes:2');
        Observer.Expect('View.m_eq_blanket_q.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.m_eq_blanket_q.first', 'Yes:1');
        Observer.Expect('View.m_eq_blanket_q.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.m_eq_blanket_q.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_m_eq_blanket_pre()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'm_eq_blanket_pre', Observer);
        Observer.Expect('Edit.m_eq_blanket_pre.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.m_eq_blanket_pre.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.m_eq_blanket_pre.s1', 'Yes|||1');
        Observer.Expect('Edit.m_eq_blanket_pre.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.m_eq_blanket_pre.next', 'Yes:2');
        Observer.Expect('Edit.m_eq_blanket_pre.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.m_eq_blanket_pre.first', 'Yes:1');
        Observer.Expect('Edit.m_eq_blanket_pre.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.m_eq_blanket_pre.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_m_eq_blanket_pre()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'm_eq_blanket_pre', Observer);
        Observer.Expect('View.m_eq_blanket_pre.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.m_eq_blanket_pre.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.m_eq_blanket_pre.s1', 'Yes|||1');
        Observer.Expect('View.m_eq_blanket_pre.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.m_eq_blanket_pre.next', 'Yes:2');
        Observer.Expect('View.m_eq_blanket_pre.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.m_eq_blanket_pre.first', 'Yes:1');
        Observer.Expect('View.m_eq_blanket_pre.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.m_eq_blanket_pre.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_m_eq_multi()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'm_eq_multi', Observer);
        Observer.Expect('Edit.m_eq_multi.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.m_eq_multi.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.m_eq_multi.s1', 'Yes|||1');
        Observer.Expect('Edit.m_eq_multi.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.m_eq_multi.next', 'Yes:2');
        Observer.Expect('Edit.m_eq_multi.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.m_eq_multi.first', 'Yes:1');
        Observer.Expect('Edit.m_eq_multi.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.m_eq_multi.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_m_eq_multi()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'm_eq_multi', Observer);
        Observer.Expect('View.m_eq_multi.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.m_eq_multi.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.m_eq_multi.s1', 'Yes|||1');
        Observer.Expect('View.m_eq_multi.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.m_eq_multi.next', 'Yes:2');
        Observer.Expect('View.m_eq_multi.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.m_eq_multi.first', 'Yes:1');
        Observer.Expect('View.m_eq_multi.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.m_eq_multi.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_m_eq_multi_q()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'm_eq_multi_q', Observer);
        Observer.Expect('Edit.m_eq_multi_q.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.m_eq_multi_q.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.m_eq_multi_q.s1', 'Yes|||1');
        Observer.Expect('Edit.m_eq_multi_q.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.m_eq_multi_q.next', 'Yes:2');
        Observer.Expect('Edit.m_eq_multi_q.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.m_eq_multi_q.first', 'Yes:1');
        Observer.Expect('Edit.m_eq_multi_q.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.m_eq_multi_q.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_m_eq_multi_q()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'm_eq_multi_q', Observer);
        Observer.Expect('View.m_eq_multi_q.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.m_eq_multi_q.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.m_eq_multi_q.s1', 'Yes|||1');
        Observer.Expect('View.m_eq_multi_q.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.m_eq_multi_q.next', 'Yes:2');
        Observer.Expect('View.m_eq_multi_q.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.m_eq_multi_q.first', 'Yes:1');
        Observer.Expect('View.m_eq_multi_q.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.m_eq_multi_q.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_m_p_blanket()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'm_p_blanket', Observer);
        Observer.Expect('Edit.m_p_blanket.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.m_p_blanket.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.m_p_blanket.s1', 'Yes|Blanket Order||6');
        Observer.Expect('Edit.m_p_blanket.log1', 'H.Find:-;H.AGR:6;H.Next:1>0;H.Find:=;H.AGR:6;H.AGCR:6;F.AGR:R6;F.AGCR:R6;');
        Observer.Expect('Edit.m_p_blanket.next', 'Yes:0');
        Observer.Expect('Edit.m_p_blanket.nextlog', 'H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.m_p_blanket.first', 'Yes:6');
        Observer.Expect('Edit.m_p_blanket.firstlog', 'H.AGR:6;H.Find:=;H.AGR:6;H.AGCR:6;F.AGR:R6;F.AGCR:R6;');
        Observer.Expect('Edit.m_p_blanket.ids', '6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_m_p_blanket()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'm_p_blanket', Observer);
        Observer.Expect('View.m_p_blanket.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.m_p_blanket.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.m_p_blanket.s1', 'Yes|Blanket Order||6');
        Observer.Expect('View.m_p_blanket.log1', 'H.Find:-;H.AGR:6;H.Next:1>0;H.Find:=;H.AGR:6;H.AGCR:6;F.AGR:R6;F.AGCR:R6;');
        Observer.Expect('View.m_p_blanket.next', 'Yes:0');
        Observer.Expect('View.m_p_blanket.nextlog', 'H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.m_p_blanket.first', 'Yes:6');
        Observer.Expect('View.m_p_blanket.firstlog', 'H.AGR:6;H.Find:=;H.AGR:6;H.AGCR:6;F.AGR:R6;F.AGCR:R6;');
        Observer.Expect('View.m_p_blanket.ids', '6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_m_p_blanket_q()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'm_p_blanket_q', Observer);
        Observer.Expect('Edit.m_p_blanket_q.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.m_p_blanket_q.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.m_p_blanket_q.s1', 'Yes|||1');
        Observer.Expect('Edit.m_p_blanket_q.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.m_p_blanket_q.next', 'Yes:2');
        Observer.Expect('Edit.m_p_blanket_q.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.m_p_blanket_q.first', 'Yes:1');
        Observer.Expect('Edit.m_p_blanket_q.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.m_p_blanket_q.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_m_p_blanket_q()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'm_p_blanket_q', Observer);
        Observer.Expect('View.m_p_blanket_q.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.m_p_blanket_q.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.m_p_blanket_q.s1', 'Yes|||1');
        Observer.Expect('View.m_p_blanket_q.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.m_p_blanket_q.next', 'Yes:2');
        Observer.Expect('View.m_p_blanket_q.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.m_p_blanket_q.first', 'Yes:1');
        Observer.Expect('View.m_p_blanket_q.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.m_p_blanket_q.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_m_p_multi()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'm_p_multi', Observer);
        Observer.Expect('Edit.m_p_multi.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.m_p_multi.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.m_p_multi.s1', 'Yes|Multi Ext||5');
        Observer.Expect('Edit.m_p_multi.log1', 'H.Find:-;H.AGR:5;H.Next:1>0;H.Find:=;H.AGR:5;H.AGCR:5;F.AGR:R5;F.AGCR:R5;');
        Observer.Expect('Edit.m_p_multi.next', 'Yes:0');
        Observer.Expect('Edit.m_p_multi.nextlog', 'H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.m_p_multi.first', 'Yes:5');
        Observer.Expect('Edit.m_p_multi.firstlog', 'H.AGR:5;H.Find:=;H.AGR:5;H.AGCR:5;F.AGR:R5;F.AGCR:R5;');
        Observer.Expect('Edit.m_p_multi.ids', '5,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_m_p_multi()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'm_p_multi', Observer);
        Observer.Expect('View.m_p_multi.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.m_p_multi.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.m_p_multi.s1', 'Yes|Multi Ext||5');
        Observer.Expect('View.m_p_multi.log1', 'H.Find:-;H.AGR:5;H.Next:1>0;H.Find:=;H.AGR:5;H.AGCR:5;F.AGR:R5;F.AGCR:R5;');
        Observer.Expect('View.m_p_multi.next', 'Yes:0');
        Observer.Expect('View.m_p_multi.nextlog', 'H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.m_p_multi.first', 'Yes:5');
        Observer.Expect('View.m_p_multi.firstlog', 'H.AGR:5;H.Find:=;H.AGR:5;H.AGCR:5;F.AGR:R5;F.AGCR:R5;');
        Observer.Expect('View.m_p_multi.ids', '5,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_m_p_multi_q()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'm_p_multi_q', Observer);
        Observer.Expect('Edit.m_p_multi_q.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.m_p_multi_q.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.m_p_multi_q.s1', 'Yes|||1');
        Observer.Expect('Edit.m_p_multi_q.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.m_p_multi_q.next', 'Yes:2');
        Observer.Expect('Edit.m_p_multi_q.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.m_p_multi_q.first', 'Yes:1');
        Observer.Expect('Edit.m_p_multi_q.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.m_p_multi_q.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_m_p_multi_q()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'm_p_multi_q', Observer);
        Observer.Expect('View.m_p_multi_q.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.m_p_multi_q.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.m_p_multi_q.s1', 'Yes|||1');
        Observer.Expect('View.m_p_multi_q.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.m_p_multi_q.next', 'Yes:2');
        Observer.Expect('View.m_p_multi_q.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.m_p_multi_q.first', 'Yes:1');
        Observer.Expect('View.m_p_multi_q.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.m_p_multi_q.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_m_p_blanket_pre()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'm_p_blanket_pre', Observer);
        Observer.Expect('Edit.m_p_blanket_pre.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.m_p_blanket_pre.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.m_p_blanket_pre.s1', 'Yes|||1');
        Observer.Expect('Edit.m_p_blanket_pre.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.m_p_blanket_pre.next', 'Yes:2');
        Observer.Expect('Edit.m_p_blanket_pre.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.m_p_blanket_pre.first', 'Yes:1');
        Observer.Expect('Edit.m_p_blanket_pre.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.m_p_blanket_pre.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_m_p_blanket_pre()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'm_p_blanket_pre', Observer);
        Observer.Expect('View.m_p_blanket_pre.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.m_p_blanket_pre.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.m_p_blanket_pre.s1', 'Yes|||1');
        Observer.Expect('View.m_p_blanket_pre.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.m_p_blanket_pre.next', 'Yes:2');
        Observer.Expect('View.m_p_blanket_pre.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.m_p_blanket_pre.first', 'Yes:1');
        Observer.Expect('View.m_p_blanket_pre.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.m_p_blanket_pre.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_c_nocall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'c_nocall', Observer);
        Observer.Expect('Edit.c_nocall.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.c_nocall.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.c_nocall.next', 'Yes:4');
        Observer.Expect('Edit.c_nocall.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.c_nocall.first', 'Yes:1');
        Observer.Expect('Edit.c_nocall.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.c_nocall.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_c_nocall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'c_nocall', Observer);
        Observer.Expect('View.c_nocall.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.c_nocall.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.c_nocall.next', 'Yes:4');
        Observer.Expect('View.c_nocall.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.c_nocall.first', 'Yes:1');
        Observer.Expect('View.c_nocall.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.c_nocall.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_c_empty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'c_empty', Observer);
        Observer.Expect('Edit.c_empty.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.c_empty.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.c_empty.s1', 'Yes|||1');
        Observer.Expect('Edit.c_empty.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.c_empty.next', 'Yes:2');
        Observer.Expect('Edit.c_empty.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.c_empty.first', 'Yes:1');
        Observer.Expect('Edit.c_empty.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.c_empty.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_c_empty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'c_empty', Observer);
        Observer.Expect('View.c_empty.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.c_empty.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.c_empty.s1', 'Yes|||1');
        Observer.Expect('View.c_empty.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.c_empty.next', 'Yes:2');
        Observer.Expect('View.c_empty.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.c_empty.first', 'Yes:1');
        Observer.Expect('View.c_empty.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.c_empty.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_s_bool_enum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 's_bool_enum', Observer);
        Observer.Expect('Edit.s_bool_enum.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.s_bool_enum.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.s_bool_enum.s1', 'Yes|||1');
        Observer.Expect('Edit.s_bool_enum.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.s_bool_enum.s2', 'Yes|||1');
        Observer.Expect('Edit.s_bool_enum.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.s_bool_enum.next', 'Yes:2');
        Observer.Expect('Edit.s_bool_enum.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.s_bool_enum.first', 'Yes:1');
        Observer.Expect('Edit.s_bool_enum.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.s_bool_enum.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_s_bool_enum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 's_bool_enum', Observer);
        Observer.Expect('View.s_bool_enum.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.s_bool_enum.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.s_bool_enum.s1', 'Yes|||1');
        Observer.Expect('View.s_bool_enum.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.s_bool_enum.s2', 'Yes|||1');
        Observer.Expect('View.s_bool_enum.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.s_bool_enum.next', 'Yes:2');
        Observer.Expect('View.s_bool_enum.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.s_bool_enum.first', 'Yes:1');
        Observer.Expect('View.s_bool_enum.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.s_bool_enum.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_s_bool_enum_real()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 's_bool_enum_real', Observer);
        Observer.Expect('Edit.s_bool_enum_real.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.s_bool_enum_real.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.s_bool_enum_real.s1', 'Yes|||1');
        Observer.Expect('Edit.s_bool_enum_real.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.s_bool_enum_real.s2', 'Yes|||1');
        Observer.Expect('Edit.s_bool_enum_real.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.s_bool_enum_real.s3', 'Yes|<>1||1');
        Observer.Expect('Edit.s_bool_enum_real.log3', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.s_bool_enum_real.next', 'Yes:3');
        Observer.Expect('Edit.s_bool_enum_real.nextlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('Edit.s_bool_enum_real.first', 'Yes:1');
        Observer.Expect('Edit.s_bool_enum_real.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.s_bool_enum_real.ids', '1,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_s_bool_enum_real()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 's_bool_enum_real', Observer);
        Observer.Expect('View.s_bool_enum_real.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.s_bool_enum_real.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.s_bool_enum_real.s1', 'Yes|||1');
        Observer.Expect('View.s_bool_enum_real.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.s_bool_enum_real.s2', 'Yes|||1');
        Observer.Expect('View.s_bool_enum_real.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.s_bool_enum_real.s3', 'Yes|<>1||1');
        Observer.Expect('View.s_bool_enum_real.log3', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.s_bool_enum_real.next', 'Yes:3');
        Observer.Expect('View.s_bool_enum_real.nextlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('View.s_bool_enum_real.first', 'Yes:1');
        Observer.Expect('View.s_bool_enum_real.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.s_bool_enum_real.ids', '1,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_s_bool_real()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 's_bool_real', Observer);
        Observer.Expect('Edit.s_bool_real.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.s_bool_real.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.s_bool_real.s1', 'Yes|||1');
        Observer.Expect('Edit.s_bool_real.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.s_bool_real.s2', 'Yes|<>1||1');
        Observer.Expect('Edit.s_bool_real.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.s_bool_real.next', 'Yes:3');
        Observer.Expect('Edit.s_bool_real.nextlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('Edit.s_bool_real.first', 'Yes:1');
        Observer.Expect('Edit.s_bool_real.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.s_bool_real.ids', '1,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_s_bool_real()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 's_bool_real', Observer);
        Observer.Expect('View.s_bool_real.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.s_bool_real.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.s_bool_real.s1', 'Yes|||1');
        Observer.Expect('View.s_bool_real.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.s_bool_real.s2', 'Yes|<>1||1');
        Observer.Expect('View.s_bool_real.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.s_bool_real.next', 'Yes:3');
        Observer.Expect('View.s_bool_real.nextlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('View.s_bool_real.first', 'Yes:1');
        Observer.Expect('View.s_bool_real.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.s_bool_real.ids', '1,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_s_real_drop_enum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 's_real_drop_enum', Observer);
        Observer.Expect('Edit.s_real_drop_enum.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.s_real_drop_enum.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.s_real_drop_enum.s1', 'Yes|<>1||1');
        Observer.Expect('Edit.s_real_drop_enum.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.s_real_drop_enum.s2', 'Yes|<>1||1');
        Observer.Expect('Edit.s_real_drop_enum.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.s_real_drop_enum.next', 'Yes:3');
        Observer.Expect('Edit.s_real_drop_enum.nextlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('Edit.s_real_drop_enum.first', 'Yes:1');
        Observer.Expect('Edit.s_real_drop_enum.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.s_real_drop_enum.ids', '1,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_s_real_drop_enum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 's_real_drop_enum', Observer);
        Observer.Expect('View.s_real_drop_enum.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.s_real_drop_enum.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.s_real_drop_enum.s1', 'Yes|<>1||1');
        Observer.Expect('View.s_real_drop_enum.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.s_real_drop_enum.s2', 'Yes|<>1||1');
        Observer.Expect('View.s_real_drop_enum.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.s_real_drop_enum.next', 'Yes:3');
        Observer.Expect('View.s_real_drop_enum.nextlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('View.s_real_drop_enum.first', 'Yes:1');
        Observer.Expect('View.s_real_drop_enum.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.s_real_drop_enum.ids', '1,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_s_real_drop_bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 's_real_drop_bool', Observer);
        Observer.Expect('Edit.s_real_drop_bool.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.s_real_drop_bool.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.s_real_drop_bool.s1', 'Yes||Yes|3');
        Observer.Expect('Edit.s_real_drop_bool.log1', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.s_real_drop_bool.s2', 'Yes||Yes|3');
        Observer.Expect('Edit.s_real_drop_bool.log2', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.s_real_drop_bool.next', 'Yes:4');
        Observer.Expect('Edit.s_real_drop_bool.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.s_real_drop_bool.first', 'Yes:3');
        Observer.Expect('Edit.s_real_drop_bool.firstlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('Edit.s_real_drop_bool.ids', '3,4,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_s_real_drop_bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 's_real_drop_bool', Observer);
        Observer.Expect('View.s_real_drop_bool.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.s_real_drop_bool.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.s_real_drop_bool.s1', 'Yes||Yes|3');
        Observer.Expect('View.s_real_drop_bool.log1', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.s_real_drop_bool.s2', 'Yes||Yes|3');
        Observer.Expect('View.s_real_drop_bool.log2', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.s_real_drop_bool.next', 'Yes:4');
        Observer.Expect('View.s_real_drop_bool.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.s_real_drop_bool.first', 'Yes:3');
        Observer.Expect('View.s_real_drop_bool.firstlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('View.s_real_drop_bool.ids', '3,4,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_s_enum_drop_bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 's_enum_drop_bool', Observer);
        Observer.Expect('Edit.s_enum_drop_bool.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.s_enum_drop_bool.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.s_enum_drop_bool.s1', 'Yes|||1');
        Observer.Expect('Edit.s_enum_drop_bool.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.s_enum_drop_bool.s2', 'Yes|||1');
        Observer.Expect('Edit.s_enum_drop_bool.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.s_enum_drop_bool.next', 'Yes:2');
        Observer.Expect('Edit.s_enum_drop_bool.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.s_enum_drop_bool.first', 'Yes:1');
        Observer.Expect('Edit.s_enum_drop_bool.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.s_enum_drop_bool.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_s_enum_drop_bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 's_enum_drop_bool', Observer);
        Observer.Expect('View.s_enum_drop_bool.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.s_enum_drop_bool.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.s_enum_drop_bool.s1', 'Yes|||1');
        Observer.Expect('View.s_enum_drop_bool.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.s_enum_drop_bool.s2', 'Yes|||1');
        Observer.Expect('View.s_enum_drop_bool.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.s_enum_drop_bool.next', 'Yes:2');
        Observer.Expect('View.s_enum_drop_bool.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.s_enum_drop_bool.first', 'Yes:1');
        Observer.Expect('View.s_enum_drop_bool.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.s_enum_drop_bool.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_s_real_enum_drop_bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 's_real_enum_drop_bool', Observer);
        Observer.Expect('Edit.s_real_enum_drop_bool.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.s_real_enum_drop_bool.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.s_real_enum_drop_bool.s1', 'Yes|<>1||1');
        Observer.Expect('Edit.s_real_enum_drop_bool.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.s_real_enum_drop_bool.s2', 'Yes|<>1||1');
        Observer.Expect('Edit.s_real_enum_drop_bool.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.s_real_enum_drop_bool.next', 'Yes:3');
        Observer.Expect('Edit.s_real_enum_drop_bool.nextlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('Edit.s_real_enum_drop_bool.first', 'Yes:1');
        Observer.Expect('Edit.s_real_enum_drop_bool.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.s_real_enum_drop_bool.ids', '1,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_s_real_enum_drop_bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 's_real_enum_drop_bool', Observer);
        Observer.Expect('View.s_real_enum_drop_bool.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.s_real_enum_drop_bool.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.s_real_enum_drop_bool.s1', 'Yes|<>1||1');
        Observer.Expect('View.s_real_enum_drop_bool.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.s_real_enum_drop_bool.s2', 'Yes|<>1||1');
        Observer.Expect('View.s_real_enum_drop_bool.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.s_real_enum_drop_bool.next', 'Yes:3');
        Observer.Expect('View.s_real_enum_drop_bool.nextlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('View.s_real_enum_drop_bool.first', 'Yes:1');
        Observer.Expect('View.s_real_enum_drop_bool.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.s_real_enum_drop_bool.ids', '1,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_s_bool_drop_real()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 's_bool_drop_real', Observer);
        Observer.Expect('Edit.s_bool_drop_real.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.s_bool_drop_real.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.s_bool_drop_real.s1', 'Yes|||1');
        Observer.Expect('Edit.s_bool_drop_real.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.s_bool_drop_real.s2', 'Yes||Yes|3');
        Observer.Expect('Edit.s_bool_drop_real.log2', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('Edit.s_bool_drop_real.next', 'Yes:4');
        Observer.Expect('Edit.s_bool_drop_real.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.s_bool_drop_real.first', 'Yes:3');
        Observer.Expect('Edit.s_bool_drop_real.firstlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('Edit.s_bool_drop_real.ids', '3,4,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_s_bool_drop_real()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 's_bool_drop_real', Observer);
        Observer.Expect('View.s_bool_drop_real.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.s_bool_drop_real.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.s_bool_drop_real.s1', 'Yes|||1');
        Observer.Expect('View.s_bool_drop_real.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.s_bool_drop_real.s2', 'Yes||Yes|3');
        Observer.Expect('View.s_bool_drop_real.log2', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('View.s_bool_drop_real.next', 'Yes:4');
        Observer.Expect('View.s_bool_drop_real.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.s_bool_drop_real.first', 'Yes:3');
        Observer.Expect('View.s_bool_drop_real.firstlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('View.s_bool_drop_real.ids', '3,4,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_s_real_empty_enum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 's_real_empty_enum', Observer);
        Observer.Expect('Edit.s_real_empty_enum.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.s_real_empty_enum.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.s_real_empty_enum.s1', 'Yes|<>1||1');
        Observer.Expect('Edit.s_real_empty_enum.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.s_real_empty_enum.s2', 'Yes|||1');
        Observer.Expect('Edit.s_real_empty_enum.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.s_real_empty_enum.next', 'Yes:2');
        Observer.Expect('Edit.s_real_empty_enum.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.s_real_empty_enum.first', 'Yes:1');
        Observer.Expect('Edit.s_real_empty_enum.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.s_real_empty_enum.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_s_real_empty_enum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 's_real_empty_enum', Observer);
        Observer.Expect('View.s_real_empty_enum.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.s_real_empty_enum.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.s_real_empty_enum.s1', 'Yes|<>1||1');
        Observer.Expect('View.s_real_empty_enum.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.s_real_empty_enum.s2', 'Yes|||1');
        Observer.Expect('View.s_real_empty_enum.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.s_real_empty_enum.next', 'Yes:2');
        Observer.Expect('View.s_real_empty_enum.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.s_real_empty_enum.first', 'Yes:1');
        Observer.Expect('View.s_real_empty_enum.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.s_real_empty_enum.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_s_real_empty_bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 's_real_empty_bool', Observer);
        Observer.Expect('Edit.s_real_empty_bool.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.s_real_empty_bool.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.s_real_empty_bool.s1', 'Yes||Yes|3');
        Observer.Expect('Edit.s_real_empty_bool.log1', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.s_real_empty_bool.s2', 'Yes|||1');
        Observer.Expect('Edit.s_real_empty_bool.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.s_real_empty_bool.next', 'Yes:2');
        Observer.Expect('Edit.s_real_empty_bool.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.s_real_empty_bool.first', 'Yes:1');
        Observer.Expect('Edit.s_real_empty_bool.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.s_real_empty_bool.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_s_real_empty_bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 's_real_empty_bool', Observer);
        Observer.Expect('View.s_real_empty_bool.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.s_real_empty_bool.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.s_real_empty_bool.s1', 'Yes||Yes|3');
        Observer.Expect('View.s_real_empty_bool.log1', 'H.Find:-;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.s_real_empty_bool.s2', 'Yes|||1');
        Observer.Expect('View.s_real_empty_bool.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.s_real_empty_bool.next', 'Yes:2');
        Observer.Expect('View.s_real_empty_bool.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.s_real_empty_bool.first', 'Yes:1');
        Observer.Expect('View.s_real_empty_bool.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.s_real_empty_bool.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_n_only()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'n_only', Observer);
        Observer.Expect('Edit.n_only.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.n_only.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.n_only.s1', 'Yes|||1');
        Observer.Expect('Edit.n_only.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.n_only.next', 'Yes:2');
        Observer.Expect('Edit.n_only.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.n_only.first', 'Yes:1');
        Observer.Expect('Edit.n_only.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.n_only.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_n_only()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'n_only', Observer);
        Observer.Expect('View.n_only.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.n_only.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.n_only.s1', 'Yes|||1');
        Observer.Expect('View.n_only.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.n_only.next', 'Yes:2');
        Observer.Expect('View.n_only.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.n_only.first', 'Yes:1');
        Observer.Expect('View.n_only.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.n_only.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_n_space()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'n_space', Observer);
        Observer.Expect('Edit.n_space.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.n_space.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.n_space.s1', 'Yes|||1');
        Observer.Expect('Edit.n_space.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.n_space.next', 'Yes:2');
        Observer.Expect('Edit.n_space.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.n_space.first', 'Yes:1');
        Observer.Expect('Edit.n_space.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.n_space.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_n_space()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'n_space', Observer);
        Observer.Expect('View.n_space.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.n_space.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.n_space.s1', 'Yes|||1');
        Observer.Expect('View.n_space.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.n_space.next', 'Yes:2');
        Observer.Expect('View.n_space.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.n_space.first', 'Yes:1');
        Observer.Expect('View.n_space.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.n_space.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_r_ne_cap_ext()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'r_ne_cap_ext', Observer);
        Observer.Expect('Edit.r_ne_cap_ext.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.r_ne_cap_ext.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.r_ne_cap_ext.s1', 'Yes|<>10||1');
        Observer.Expect('Edit.r_ne_cap_ext.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.r_ne_cap_ext.next', 'Yes:2');
        Observer.Expect('Edit.r_ne_cap_ext.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.r_ne_cap_ext.first', 'Yes:1');
        Observer.Expect('Edit.r_ne_cap_ext.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.r_ne_cap_ext.ids', '1,2,3,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_r_ne_cap_ext()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'r_ne_cap_ext', Observer);
        Observer.Expect('View.r_ne_cap_ext.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.r_ne_cap_ext.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.r_ne_cap_ext.s1', 'Yes|<>10||1');
        Observer.Expect('View.r_ne_cap_ext.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.r_ne_cap_ext.next', 'Yes:2');
        Observer.Expect('View.r_ne_cap_ext.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.r_ne_cap_ext.first', 'Yes:1');
        Observer.Expect('View.r_ne_cap_ext.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.r_ne_cap_ext.ids', '1,2,3,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_r_ne_name_ext()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'r_ne_name_ext', Observer);
        Observer.Expect('Edit.r_ne_name_ext.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.r_ne_name_ext.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.r_ne_name_ext.s1', 'Yes|<>10||1');
        Observer.Expect('Edit.r_ne_name_ext.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.r_ne_name_ext.next', 'Yes:2');
        Observer.Expect('Edit.r_ne_name_ext.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.r_ne_name_ext.first', 'Yes:1');
        Observer.Expect('Edit.r_ne_name_ext.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.r_ne_name_ext.ids', '1,2,3,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_r_ne_name_ext()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'r_ne_name_ext', Observer);
        Observer.Expect('View.r_ne_name_ext.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.r_ne_name_ext.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.r_ne_name_ext.s1', 'Yes|<>10||1');
        Observer.Expect('View.r_ne_name_ext.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.r_ne_name_ext.next', 'Yes:2');
        Observer.Expect('View.r_ne_name_ext.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.r_ne_name_ext.first', 'Yes:1');
        Observer.Expect('View.r_ne_name_ext.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.r_ne_name_ext.ids', '1,2,3,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_r_or_cap()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'r_or_cap', Observer);
        Observer.Expect('Edit.r_or_cap.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.r_or_cap.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.r_or_cap.s1', 'Yes|Order|Ext Value||2');
        Observer.Expect('Edit.r_or_cap.log1', 'H.Find:-;H.AGR:2;H.Next:1>1;H.AGR:4;H.Next:1>0;H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.r_or_cap.next', 'Yes:4');
        Observer.Expect('Edit.r_or_cap.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('Edit.r_or_cap.first', 'Yes:2');
        Observer.Expect('Edit.r_or_cap.firstlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.r_or_cap.ids', '2,4,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_r_or_cap()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'r_or_cap', Observer);
        Observer.Expect('View.r_or_cap.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.r_or_cap.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.r_or_cap.s1', 'Yes|Order|Ext Value||2');
        Observer.Expect('View.r_or_cap.log1', 'H.Find:-;H.AGR:2;H.Next:1>1;H.AGR:4;H.Next:1>0;H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.r_or_cap.next', 'Yes:4');
        Observer.Expect('View.r_or_cap.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGR:R4;F.AGCR:R4;');
        Observer.Expect('View.r_or_cap.first', 'Yes:2');
        Observer.Expect('View.r_or_cap.firstlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.r_or_cap.ids', '2,4,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_r_or_name()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'r_or_name', Observer);
        Observer.Expect('Edit.r_or_name.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.r_or_name.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.r_or_name.s1', 'Yes|Order||2');
        Observer.Expect('Edit.r_or_name.log1', 'H.Find:-;H.AGR:2;H.Next:1>0;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.r_or_name.next', 'Yes:0');
        Observer.Expect('Edit.r_or_name.nextlog', 'H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.r_or_name.first', 'Yes:2');
        Observer.Expect('Edit.r_or_name.firstlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.r_or_name.ids', '2,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_r_or_name()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'r_or_name', Observer);
        Observer.Expect('View.r_or_name.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.r_or_name.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.r_or_name.s1', 'Yes|Order||2');
        Observer.Expect('View.r_or_name.log1', 'H.Find:-;H.AGR:2;H.Next:1>0;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.r_or_name.next', 'Yes:0');
        Observer.Expect('View.r_or_name.nextlog', 'H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.r_or_name.first', 'Yes:2');
        Observer.Expect('View.r_or_name.firstlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.r_or_name.ids', '2,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_r_eq_or()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'r_eq_or', Observer);
        Observer.Expect('Edit.r_eq_or.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.r_eq_or.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.r_eq_or.s1', 'Yes|||1');
        Observer.Expect('Edit.r_eq_or.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.r_eq_or.next', 'Yes:2');
        Observer.Expect('Edit.r_eq_or.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.r_eq_or.first', 'Yes:1');
        Observer.Expect('Edit.r_eq_or.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.r_eq_or.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_r_eq_or()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'r_eq_or', Observer);
        Observer.Expect('View.r_eq_or.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.r_eq_or.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.r_eq_or.s1', 'Yes|||1');
        Observer.Expect('View.r_eq_or.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.r_eq_or.next', 'Yes:2');
        Observer.Expect('View.r_eq_or.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.r_eq_or.first', 'Yes:1');
        Observer.Expect('View.r_eq_or.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.r_eq_or.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_r_range_ord()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 'r_range_ord', Observer);
        Observer.Expect('Edit.r_range_ord.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.r_range_ord.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.r_range_ord.s1', 'Yes|1..10||2');
        Observer.Expect('Edit.r_range_ord.log1', 'H.Find:-;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.r_range_ord.next', 'Yes:3');
        Observer.Expect('Edit.r_range_ord.nextlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('Edit.r_range_ord.first', 'Yes:2');
        Observer.Expect('Edit.r_range_ord.firstlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.r_range_ord.ids', '2,3,4,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_r_range_ord()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 'r_range_ord', Observer);
        Observer.Expect('View.r_range_ord.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.r_range_ord.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.r_range_ord.s1', 'Yes|1..10||2');
        Observer.Expect('View.r_range_ord.log1', 'H.Find:-;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.r_range_ord.next', 'Yes:3');
        Observer.Expect('View.r_range_ord.nextlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGR:R3;F.AGCR:R3;');
        Observer.Expect('View.r_range_ord.first', 'Yes:2');
        Observer.Expect('View.r_range_ord.firstlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.r_range_ord.ids', '2,3,4,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_Edit_s_drop_drop_same()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('Edit', 's_drop_drop_same', Observer);
        Observer.Expect('Edit.s_drop_drop_same.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('Edit.s_drop_drop_same.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.s_drop_drop_same.s1', 'Yes|||1');
        Observer.Expect('Edit.s_drop_drop_same.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.s_drop_drop_same.s2', 'Yes|||1');
        Observer.Expect('Edit.s_drop_drop_same.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.s_drop_drop_same.next', 'Yes:2');
        Observer.Expect('Edit.s_drop_drop_same.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.s_drop_drop_same.first', 'Yes:1');
        Observer.Expect('Edit.s_drop_drop_same.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.s_drop_drop_same.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_B_View_s_drop_drop_same()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunB('View', 's_drop_drop_same', Observer);
        Observer.Expect('View.s_drop_drop_same.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;');
        Observer.Expect('View.s_drop_drop_same.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.s_drop_drop_same.s1', 'Yes|||1');
        Observer.Expect('View.s_drop_drop_same.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.s_drop_drop_same.s2', 'Yes|||1');
        Observer.Expect('View.s_drop_drop_same.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.s_drop_drop_same.next', 'Yes:2');
        Observer.Expect('View.s_drop_drop_same.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.s_drop_drop_same.first', 'Yes:1');
        Observer.Expect('View.s_drop_drop_same.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.s_drop_drop_same.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_F_Edit_c_nocall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunF('Edit', 'c_nocall', Observer);
        Observer.Expect('Edit.c_nocall.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;');
        Observer.Expect('Edit.c_nocall.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.Find:=;');
        Observer.Expect('Edit.c_nocall.next', 'Yes:4');
        Observer.Expect('Edit.c_nocall.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.Find:-;');
        Observer.Expect('Edit.c_nocall.first', 'Yes:1');
        Observer.Expect('Edit.c_nocall.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;');
        Observer.Expect('Edit.c_nocall.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_F_View_c_nocall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunF('View', 'c_nocall', Observer);
        Observer.Expect('View.c_nocall.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;');
        Observer.Expect('View.c_nocall.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.Find:=;');
        Observer.Expect('View.c_nocall.next', 'Yes:4');
        Observer.Expect('View.c_nocall.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.Find:-;');
        Observer.Expect('View.c_nocall.first', 'Yes:1');
        Observer.Expect('View.c_nocall.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;');
        Observer.Expect('View.c_nocall.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_F_Edit_c_empty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunF('Edit', 'c_empty', Observer);
        Observer.Expect('Edit.c_empty.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;');
        Observer.Expect('Edit.c_empty.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.Find:=;');
        Observer.Expect('Edit.c_empty.s1', 'Yes|||1');
        Observer.Expect('Edit.c_empty.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;');
        Observer.Expect('Edit.c_empty.next', 'Yes:2');
        Observer.Expect('Edit.c_empty.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.Find:-;');
        Observer.Expect('Edit.c_empty.first', 'Yes:1');
        Observer.Expect('Edit.c_empty.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;');
        Observer.Expect('Edit.c_empty.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_F_View_c_empty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunF('View', 'c_empty', Observer);
        Observer.Expect('View.c_empty.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;');
        Observer.Expect('View.c_empty.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.Find:=;');
        Observer.Expect('View.c_empty.s1', 'Yes|||1');
        Observer.Expect('View.c_empty.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;');
        Observer.Expect('View.c_empty.next', 'Yes:2');
        Observer.Expect('View.c_empty.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.Find:-;');
        Observer.Expect('View.c_empty.first', 'Yes:1');
        Observer.Expect('View.c_empty.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;');
        Observer.Expect('View.c_empty.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_F_Edit_drop_enum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunF('Edit', 'drop_enum', Observer);
        Observer.Expect('Edit.drop_enum.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;');
        Observer.Expect('Edit.drop_enum.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.Find:=;');
        Observer.Expect('Edit.drop_enum.s1', 'Yes|||1');
        Observer.Expect('Edit.drop_enum.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;');
        Observer.Expect('Edit.drop_enum.next', 'Yes:2');
        Observer.Expect('Edit.drop_enum.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.Find:-;');
        Observer.Expect('Edit.drop_enum.first', 'Yes:1');
        Observer.Expect('Edit.drop_enum.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;');
        Observer.Expect('Edit.drop_enum.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_F_View_drop_enum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunF('View', 'drop_enum', Observer);
        Observer.Expect('View.drop_enum.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;');
        Observer.Expect('View.drop_enum.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.Find:=;');
        Observer.Expect('View.drop_enum.s1', 'Yes|||1');
        Observer.Expect('View.drop_enum.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;');
        Observer.Expect('View.drop_enum.next', 'Yes:2');
        Observer.Expect('View.drop_enum.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.Find:-;');
        Observer.Expect('View.drop_enum.first', 'Yes:1');
        Observer.Expect('View.drop_enum.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;');
        Observer.Expect('View.drop_enum.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_F_Edit_drop_bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunF('Edit', 'drop_bool', Observer);
        Observer.Expect('Edit.drop_bool.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;');
        Observer.Expect('Edit.drop_bool.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.Find:=;');
        Observer.Expect('Edit.drop_bool.s1', 'Yes|||1');
        Observer.Expect('Edit.drop_bool.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;');
        Observer.Expect('Edit.drop_bool.next', 'Yes:2');
        Observer.Expect('Edit.drop_bool.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.Find:-;');
        Observer.Expect('Edit.drop_bool.first', 'Yes:1');
        Observer.Expect('Edit.drop_bool.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;');
        Observer.Expect('Edit.drop_bool.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_F_View_drop_bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunF('View', 'drop_bool', Observer);
        Observer.Expect('View.drop_bool.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;');
        Observer.Expect('View.drop_bool.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.Find:=;');
        Observer.Expect('View.drop_bool.s1', 'Yes|||1');
        Observer.Expect('View.drop_bool.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;');
        Observer.Expect('View.drop_bool.next', 'Yes:2');
        Observer.Expect('View.drop_bool.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.Find:-;');
        Observer.Expect('View.drop_bool.first', 'Yes:1');
        Observer.Expect('View.drop_bool.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;');
        Observer.Expect('View.drop_bool.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_F_Edit_real_enum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunF('Edit', 'real_enum', Observer);
        Observer.Expect('Edit.real_enum.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;');
        Observer.Expect('Edit.real_enum.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.Find:=;');
        Observer.Expect('Edit.real_enum.s1', 'Yes|<>1||1');
        Observer.Expect('Edit.real_enum.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;');
        Observer.Expect('Edit.real_enum.next', 'Yes:3');
        Observer.Expect('Edit.real_enum.nextlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.Find:-;');
        Observer.Expect('Edit.real_enum.first', 'Yes:1');
        Observer.Expect('Edit.real_enum.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;');
        Observer.Expect('Edit.real_enum.ids', '1,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_F_View_real_enum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunF('View', 'real_enum', Observer);
        Observer.Expect('View.real_enum.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;');
        Observer.Expect('View.real_enum.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.Find:=;');
        Observer.Expect('View.real_enum.s1', 'Yes|<>1||1');
        Observer.Expect('View.real_enum.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;');
        Observer.Expect('View.real_enum.next', 'Yes:3');
        Observer.Expect('View.real_enum.nextlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.Find:-;');
        Observer.Expect('View.real_enum.first', 'Yes:1');
        Observer.Expect('View.real_enum.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;');
        Observer.Expect('View.real_enum.ids', '1,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_U_Edit_c_nocall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunU('Edit', 'c_nocall', Observer);
        Observer.Expect('Edit.c_nocall.open', 'F.Open;H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;');
        Observer.Expect('Edit.c_nocall.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Find:=;F.AGR:R1;');
        Observer.Expect('Edit.c_nocall.next', 'Yes:4');
        Observer.Expect('Edit.c_nocall.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.Find:-;F.AGR:R4;');
        Observer.Expect('Edit.c_nocall.first', 'Yes:1');
        Observer.Expect('Edit.c_nocall.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;F.AGR:R1;');
        Observer.Expect('Edit.c_nocall.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_U_View_c_nocall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunU('View', 'c_nocall', Observer);
        Observer.Expect('View.c_nocall.open', 'F.Open;H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;');
        Observer.Expect('View.c_nocall.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Find:=;F.AGR:R1;');
        Observer.Expect('View.c_nocall.next', 'Yes:4');
        Observer.Expect('View.c_nocall.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.Find:-;F.AGR:R4;');
        Observer.Expect('View.c_nocall.first', 'Yes:1');
        Observer.Expect('View.c_nocall.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;F.AGR:R1;');
        Observer.Expect('View.c_nocall.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_U_Edit_c_empty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunU('Edit', 'c_empty', Observer);
        Observer.Expect('Edit.c_empty.open', 'F.Open;H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;');
        Observer.Expect('Edit.c_empty.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Find:=;F.AGR:R1;');
        Observer.Expect('Edit.c_empty.s1', 'Yes|||1');
        Observer.Expect('Edit.c_empty.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;F.AGR:R1;');
        Observer.Expect('Edit.c_empty.next', 'Yes:2');
        Observer.Expect('Edit.c_empty.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.Find:-;F.AGR:R2;');
        Observer.Expect('Edit.c_empty.first', 'Yes:1');
        Observer.Expect('Edit.c_empty.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;F.AGR:R1;');
        Observer.Expect('Edit.c_empty.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_U_View_c_empty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunU('View', 'c_empty', Observer);
        Observer.Expect('View.c_empty.open', 'F.Open;H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;');
        Observer.Expect('View.c_empty.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Find:=;F.AGR:R1;');
        Observer.Expect('View.c_empty.s1', 'Yes|||1');
        Observer.Expect('View.c_empty.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;F.AGR:R1;');
        Observer.Expect('View.c_empty.next', 'Yes:2');
        Observer.Expect('View.c_empty.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.Find:-;F.AGR:R2;');
        Observer.Expect('View.c_empty.first', 'Yes:1');
        Observer.Expect('View.c_empty.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;F.AGR:R1;');
        Observer.Expect('View.c_empty.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_U_Edit_drop_enum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunU('Edit', 'drop_enum', Observer);
        Observer.Expect('Edit.drop_enum.open', 'F.Open;H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;');
        Observer.Expect('Edit.drop_enum.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Find:=;F.AGR:R1;');
        Observer.Expect('Edit.drop_enum.s1', 'Yes|||1');
        Observer.Expect('Edit.drop_enum.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;F.AGR:R1;');
        Observer.Expect('Edit.drop_enum.next', 'Yes:2');
        Observer.Expect('Edit.drop_enum.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.Find:-;F.AGR:R2;');
        Observer.Expect('Edit.drop_enum.first', 'Yes:1');
        Observer.Expect('Edit.drop_enum.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;F.AGR:R1;');
        Observer.Expect('Edit.drop_enum.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_U_View_drop_enum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunU('View', 'drop_enum', Observer);
        Observer.Expect('View.drop_enum.open', 'F.Open;H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;');
        Observer.Expect('View.drop_enum.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Find:=;F.AGR:R1;');
        Observer.Expect('View.drop_enum.s1', 'Yes|||1');
        Observer.Expect('View.drop_enum.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;F.AGR:R1;');
        Observer.Expect('View.drop_enum.next', 'Yes:2');
        Observer.Expect('View.drop_enum.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.Find:-;F.AGR:R2;');
        Observer.Expect('View.drop_enum.first', 'Yes:1');
        Observer.Expect('View.drop_enum.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;F.AGR:R1;');
        Observer.Expect('View.drop_enum.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_U_Edit_drop_bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunU('Edit', 'drop_bool', Observer);
        Observer.Expect('Edit.drop_bool.open', 'F.Open;H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;');
        Observer.Expect('Edit.drop_bool.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Find:=;F.AGR:R1;');
        Observer.Expect('Edit.drop_bool.s1', 'Yes|||1');
        Observer.Expect('Edit.drop_bool.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;F.AGR:R1;');
        Observer.Expect('Edit.drop_bool.next', 'Yes:2');
        Observer.Expect('Edit.drop_bool.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.Find:-;F.AGR:R2;');
        Observer.Expect('Edit.drop_bool.first', 'Yes:1');
        Observer.Expect('Edit.drop_bool.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;F.AGR:R1;');
        Observer.Expect('Edit.drop_bool.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_U_View_drop_bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunU('View', 'drop_bool', Observer);
        Observer.Expect('View.drop_bool.open', 'F.Open;H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;');
        Observer.Expect('View.drop_bool.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Find:=;F.AGR:R1;');
        Observer.Expect('View.drop_bool.s1', 'Yes|||1');
        Observer.Expect('View.drop_bool.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;F.AGR:R1;');
        Observer.Expect('View.drop_bool.next', 'Yes:2');
        Observer.Expect('View.drop_bool.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.Find:-;F.AGR:R2;');
        Observer.Expect('View.drop_bool.first', 'Yes:1');
        Observer.Expect('View.drop_bool.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;F.AGR:R1;');
        Observer.Expect('View.drop_bool.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_U_Edit_real_enum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunU('Edit', 'real_enum', Observer);
        Observer.Expect('Edit.real_enum.open', 'F.Open;H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;');
        Observer.Expect('Edit.real_enum.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Find:=;F.AGR:R1;');
        Observer.Expect('Edit.real_enum.s1', 'Yes|<>1||1');
        Observer.Expect('Edit.real_enum.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;F.AGR:R1;');
        Observer.Expect('Edit.real_enum.next', 'Yes:3');
        Observer.Expect('Edit.real_enum.nextlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.Find:-;F.AGR:R3;');
        Observer.Expect('Edit.real_enum.first', 'Yes:1');
        Observer.Expect('Edit.real_enum.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;F.AGR:R1;');
        Observer.Expect('Edit.real_enum.ids', '1,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_U_View_real_enum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunU('View', 'real_enum', Observer);
        Observer.Expect('View.real_enum.open', 'F.Open;H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;');
        Observer.Expect('View.real_enum.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Find:=;F.AGR:R1;');
        Observer.Expect('View.real_enum.s1', 'Yes|<>1||1');
        Observer.Expect('View.real_enum.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;F.AGR:R1;');
        Observer.Expect('View.real_enum.next', 'Yes:3');
        Observer.Expect('View.real_enum.nextlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.Find:-;F.AGR:R3;');
        Observer.Expect('View.real_enum.first', 'Yes:1');
        Observer.Expect('View.real_enum.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:-;F.AGR:R1;');
        Observer.Expect('View.real_enum.ids', '1,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_T_Edit_c_nocall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunT('Edit', 'c_nocall', Observer);
        Observer.Expect('Edit.c_nocall.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;F.Done:;F.Enq;');
        Observer.Expect('Edit.c_nocall.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGCR:R1;F.Done:R1;F.Enq;F.AGCR:R1;F.Done:R1;F.Enq;');
        Observer.Expect('Edit.c_nocall.next', 'Yes:4');
        Observer.Expect('Edit.c_nocall.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGCR:R4;F.Done:R4;F.Enq;');
        Observer.Expect('Edit.c_nocall.first', 'Yes:1');
        Observer.Expect('Edit.c_nocall.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGCR:R1;F.Done:R1;F.Enq;');
        Observer.Expect('Edit.c_nocall.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_T_View_c_nocall()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunT('View', 'c_nocall', Observer);
        Observer.Expect('View.c_nocall.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;F.Done:;F.Enq;');
        Observer.Expect('View.c_nocall.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGCR:R1;F.Done:R1;F.Enq;F.AGCR:R1;F.Done:R1;F.Enq;');
        Observer.Expect('View.c_nocall.next', 'Yes:4');
        Observer.Expect('View.c_nocall.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;F.AGCR:R4;F.Done:R4;F.Enq;');
        Observer.Expect('View.c_nocall.first', 'Yes:1');
        Observer.Expect('View.c_nocall.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGCR:R1;F.Done:R1;F.Enq;');
        Observer.Expect('View.c_nocall.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_T_Edit_c_empty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunT('Edit', 'c_empty', Observer);
        Observer.Expect('Edit.c_empty.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;F.Done:;F.Enq;');
        Observer.Expect('Edit.c_empty.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGCR:R1;F.Done:R1;F.Enq;F.AGCR:R1;F.Done:R1;F.Enq;');
        Observer.Expect('Edit.c_empty.s1', 'Yes|||1');
        Observer.Expect('Edit.c_empty.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGCR:R1;F.Done:R1;F.Enq;');
        Observer.Expect('Edit.c_empty.next', 'Yes:2');
        Observer.Expect('Edit.c_empty.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGCR:R2;F.Done:R2;F.Enq;');
        Observer.Expect('Edit.c_empty.first', 'Yes:1');
        Observer.Expect('Edit.c_empty.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGCR:R1;F.Done:R1;F.Enq;');
        Observer.Expect('Edit.c_empty.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_T_View_c_empty()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunT('View', 'c_empty', Observer);
        Observer.Expect('View.c_empty.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;F.Done:;F.Enq;');
        Observer.Expect('View.c_empty.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGCR:R1;F.Done:R1;F.Enq;F.AGCR:R1;F.Done:R1;F.Enq;');
        Observer.Expect('View.c_empty.s1', 'Yes|||1');
        Observer.Expect('View.c_empty.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGCR:R1;F.Done:R1;F.Enq;');
        Observer.Expect('View.c_empty.next', 'Yes:2');
        Observer.Expect('View.c_empty.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGCR:R2;F.Done:R2;F.Enq;');
        Observer.Expect('View.c_empty.first', 'Yes:1');
        Observer.Expect('View.c_empty.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGCR:R1;F.Done:R1;F.Enq;');
        Observer.Expect('View.c_empty.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_T_Edit_drop_enum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunT('Edit', 'drop_enum', Observer);
        Observer.Expect('Edit.drop_enum.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;F.Done:;F.Enq;');
        Observer.Expect('Edit.drop_enum.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGCR:R1;F.Done:R1;F.Enq;F.AGCR:R1;F.Done:R1;F.Enq;');
        Observer.Expect('Edit.drop_enum.s1', 'Yes|||1');
        Observer.Expect('Edit.drop_enum.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGCR:R1;F.Done:R1;F.Enq;');
        Observer.Expect('Edit.drop_enum.next', 'Yes:2');
        Observer.Expect('Edit.drop_enum.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGCR:R2;F.Done:R2;F.Enq;');
        Observer.Expect('Edit.drop_enum.first', 'Yes:1');
        Observer.Expect('Edit.drop_enum.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGCR:R1;F.Done:R1;F.Enq;');
        Observer.Expect('Edit.drop_enum.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_T_View_drop_enum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunT('View', 'drop_enum', Observer);
        Observer.Expect('View.drop_enum.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;F.Done:;F.Enq;');
        Observer.Expect('View.drop_enum.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGCR:R1;F.Done:R1;F.Enq;F.AGCR:R1;F.Done:R1;F.Enq;');
        Observer.Expect('View.drop_enum.s1', 'Yes|||1');
        Observer.Expect('View.drop_enum.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGCR:R1;F.Done:R1;F.Enq;');
        Observer.Expect('View.drop_enum.next', 'Yes:2');
        Observer.Expect('View.drop_enum.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGCR:R2;F.Done:R2;F.Enq;');
        Observer.Expect('View.drop_enum.first', 'Yes:1');
        Observer.Expect('View.drop_enum.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGCR:R1;F.Done:R1;F.Enq;');
        Observer.Expect('View.drop_enum.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_T_Edit_drop_bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunT('Edit', 'drop_bool', Observer);
        Observer.Expect('Edit.drop_bool.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;F.Done:;F.Enq;');
        Observer.Expect('Edit.drop_bool.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGCR:R1;F.Done:R1;F.Enq;F.AGCR:R1;F.Done:R1;F.Enq;');
        Observer.Expect('Edit.drop_bool.s1', 'Yes|||1');
        Observer.Expect('Edit.drop_bool.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGCR:R1;F.Done:R1;F.Enq;');
        Observer.Expect('Edit.drop_bool.next', 'Yes:2');
        Observer.Expect('Edit.drop_bool.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGCR:R2;F.Done:R2;F.Enq;');
        Observer.Expect('Edit.drop_bool.first', 'Yes:1');
        Observer.Expect('Edit.drop_bool.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGCR:R1;F.Done:R1;F.Enq;');
        Observer.Expect('Edit.drop_bool.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_T_View_drop_bool()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunT('View', 'drop_bool', Observer);
        Observer.Expect('View.drop_bool.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;F.Done:;F.Enq;');
        Observer.Expect('View.drop_bool.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGCR:R1;F.Done:R1;F.Enq;F.AGCR:R1;F.Done:R1;F.Enq;');
        Observer.Expect('View.drop_bool.s1', 'Yes|||1');
        Observer.Expect('View.drop_bool.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGCR:R1;F.Done:R1;F.Enq;');
        Observer.Expect('View.drop_bool.next', 'Yes:2');
        Observer.Expect('View.drop_bool.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGCR:R2;F.Done:R2;F.Enq;');
        Observer.Expect('View.drop_bool.first', 'Yes:1');
        Observer.Expect('View.drop_bool.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGCR:R1;F.Done:R1;F.Enq;');
        Observer.Expect('View.drop_bool.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_T_Edit_real_enum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunT('Edit', 'real_enum', Observer);
        Observer.Expect('Edit.real_enum.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;F.Done:;F.Enq;');
        Observer.Expect('Edit.real_enum.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGCR:R1;F.Done:R1;F.Enq;F.AGCR:R1;F.Done:R1;F.Enq;');
        Observer.Expect('Edit.real_enum.s1', 'Yes|<>1||1');
        Observer.Expect('Edit.real_enum.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGCR:R1;F.Done:R1;F.Enq;');
        Observer.Expect('Edit.real_enum.next', 'Yes:3');
        Observer.Expect('Edit.real_enum.nextlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGCR:R3;F.Done:R3;F.Enq;');
        Observer.Expect('Edit.real_enum.first', 'Yes:1');
        Observer.Expect('Edit.real_enum.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGCR:R1;F.Done:R1;F.Enq;');
        Observer.Expect('Edit.real_enum.ids', '1,3,4,5,6,0');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_T_View_real_enum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunT('View', 'real_enum', Observer);
        Observer.Expect('View.real_enum.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;F.Done:;F.Enq;');
        Observer.Expect('View.real_enum.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGCR:R1;F.Done:R1;F.Enq;F.AGCR:R1;F.Done:R1;F.Enq;');
        Observer.Expect('View.real_enum.s1', 'Yes|<>1||1');
        Observer.Expect('View.real_enum.log1', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGCR:R1;F.Done:R1;F.Enq;');
        Observer.Expect('View.real_enum.next', 'Yes:3');
        Observer.Expect('View.real_enum.nextlog', 'H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;F.AGCR:R3;F.Done:R3;F.Enq;');
        Observer.Expect('View.real_enum.first', 'Yes:1');
        Observer.Expect('View.real_enum.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGCR:R1;F.Done:R1;F.Enq;');
        Observer.Expect('View.real_enum.ids', '1,3,4,5,6,0');
        Observer.Verify();
    end;

}
