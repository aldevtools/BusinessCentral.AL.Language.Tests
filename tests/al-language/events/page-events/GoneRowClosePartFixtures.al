// Fixtures of GoneRowClosePartTests.al: card and document pages with a part, closed by an action that deletes the page's row.
// The page triggers and static event subscribers write one line each into "LT GRP Log". The part named "LT GRP Lines P"
// raises an error in the trigger the log says ('pq' = its OnQueryClosePage, 'pc' = its OnClosePage). The parts XQ, XC and XB have a
// page extension that declares OnQueryClosePage, OnClosePage or both.

table 65315 "LT GRP Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 65316 "LT GRP Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; HeadId; Integer) { }
        field(2; LineNo; Integer) { }
    }
    keys { key(PK; HeadId, LineNo) { Clustered = true; } }
}

codeunit 65315 "LT GRP Log"
{
    SingleInstance = true;

    var
        Lines: Text;
        Place: Text;
        Armed: Integer;

    // Rows rows Base*100+10, Base*100+20, ... each with one line; Row is left on the first one.
    procedure Init(var Row: Record "LT GRP Head"; Base: Integer; Rows: Integer; NewPlace: Text)
    var
        Line: Record "LT GRP Line";
        I: Integer;
    begin
        Armed := 0;
        Place := '';
        Row.DeleteAll();
        Line.DeleteAll();
        for I := 1 to Rows do begin
            Row.Id := Base * 100 + I * 10;
            Row.Insert();
            Line.HeadId := Row.Id;
            Line.LineNo := 1;
            Line.Insert();
        end;
        Row.Get(Base * 100 + 10);
        Lines := '';
        Place := NewPlace;
        Armed := Base;
        ClearLastError();
    end;

    procedure Disarm()
    begin
        Armed := 0;
    end;

    procedure Add(Line: Text)
    begin
        Lines += Line + ';';
    end;

    procedure PartAct(Here: Text; HeadId: Integer)
    begin
        if (Here <> Place) or (Armed = 0) then
            exit;
        if (HeadId <> 0) and (HeadId div 100 <> Armed) then
            exit;
        Error('raised in ' + Here);
    end;

    // The row's number and whether the table still holds it.
    procedure State(var Row: Record "LT GRP Head"): Text
    var
        Stored: Record "LT GRP Head";
    begin
        exit(Format(Row.Id) + ' ' + Format(Stored.Get(Row.Id), 0, 9));
    end;

    procedure Done(Ok: Boolean)
    begin
        if Ok then
            Add('ok')
        else
            Add('raised');
        Add('err=' + GetLastErrorCode() + '|' + GetLastErrorText());
        ClearLastError();
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Lines;
        Lines := '';
        exit(Result);
    end;
}

codeunit 65316 "LT GRP Subs"
{
    var
        Log: Codeunit "LT GRP Log";

    local procedure Query(var Row: Record "LT GRP Head")
    begin
        Log.Add('E.query ' + Log.State(Row));
    end;

    local procedure Closed(var Row: Record "LT GRP Head")
    begin
        Log.Add('E.close ' + Log.State(Row));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRP Card P", 'OnQueryClosePageEvent', '', false, false)]
    local procedure CardPQuery(var Rec: Record "LT GRP Head"; var AllowClose: Boolean)
    begin
        Query(Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRP Card P", 'OnClosePageEvent', '', false, false)]
    local procedure CardPClose(var Rec: Record "LT GRP Head")
    begin
        Closed(Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRP Doc P", 'OnQueryClosePageEvent', '', false, false)]
    local procedure DocPQuery(var Rec: Record "LT GRP Head"; var AllowClose: Boolean)
    begin
        Query(Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRP Doc P", 'OnClosePageEvent', '', false, false)]
    local procedure DocPClose(var Rec: Record "LT GRP Head")
    begin
        Closed(Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRP Card XQ", 'OnQueryClosePageEvent', '', false, false)]
    local procedure CardXQQuery(var Rec: Record "LT GRP Head"; var AllowClose: Boolean)
    begin
        Query(Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRP Card XQ", 'OnClosePageEvent', '', false, false)]
    local procedure CardXQClose(var Rec: Record "LT GRP Head")
    begin
        Closed(Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRP Card XC", 'OnQueryClosePageEvent', '', false, false)]
    local procedure CardXCQuery(var Rec: Record "LT GRP Head"; var AllowClose: Boolean)
    begin
        Query(Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRP Card XC", 'OnClosePageEvent', '', false, false)]
    local procedure CardXCClose(var Rec: Record "LT GRP Head")
    begin
        Closed(Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRP Card XB", 'OnQueryClosePageEvent', '', false, false)]
    local procedure CardXBQuery(var Rec: Record "LT GRP Head"; var AllowClose: Boolean)
    begin
        Query(Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRP Card XB", 'OnClosePageEvent', '', false, false)]
    local procedure CardXBClose(var Rec: Record "LT GRP Head")
    begin
        Closed(Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRP Doc XB", 'OnQueryClosePageEvent', '', false, false)]
    local procedure DocXBQuery(var Rec: Record "LT GRP Head"; var AllowClose: Boolean)
    begin
        Query(Rec);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRP Doc XB", 'OnClosePageEvent', '', false, false)]
    local procedure DocXBClose(var Rec: Record "LT GRP Head")
    begin
        Closed(Rec);
    end;
}

page 65316 "LT GRP Lines P"
{
    PageType = ListPart;
    SourceTable = "LT GRP Line";

    layout { area(Content) { repeater(R) { field(LineNo; Rec.LineNo) { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('P.query ' + Format(CloseAction) + ' ' + Format(Rec.HeadId));
        Log.PartAct('pq', Rec.HeadId);
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('P.close ' + Format(Rec.HeadId));
        Log.PartAct('pc', Rec.HeadId);
    end;

    var
        Log: Codeunit "LT GRP Log";
}

page 65317 "LT GRP Lines XQ"
{
    PageType = ListPart;
    SourceTable = "LT GRP Line";

    layout { area(Content) { repeater(R) { field(LineNo; Rec.LineNo) { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('P.query ' + Format(Rec.HeadId));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('P.close ' + Format(Rec.HeadId));
    end;

    var
        Log: Codeunit "LT GRP Log";
}

page 65318 "LT GRP Lines XC"
{
    PageType = ListPart;
    SourceTable = "LT GRP Line";

    layout { area(Content) { repeater(R) { field(LineNo; Rec.LineNo) { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('P.query ' + Format(Rec.HeadId));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('P.close ' + Format(Rec.HeadId));
    end;

    var
        Log: Codeunit "LT GRP Log";
}

page 65319 "LT GRP Lines XB"
{
    PageType = ListPart;
    SourceTable = "LT GRP Line";

    layout { area(Content) { repeater(R) { field(LineNo; Rec.LineNo) { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('P.query ' + Format(Rec.HeadId));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('P.close ' + Format(Rec.HeadId));
    end;

    var
        Log: Codeunit "LT GRP Log";
}

pageextension 65315 "LT GRP Lines XQ Ext" extends "LT GRP Lines XQ"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        LogX.Add('X.query ' + Format(Rec.HeadId));
        exit(true);
    end;

    var
        LogX: Codeunit "LT GRP Log";
}

pageextension 65316 "LT GRP Lines XC Ext" extends "LT GRP Lines XC"
{
    trigger OnClosePage()
    begin
        LogX.Add('X.close ' + Format(Rec.HeadId));
    end;

    var
        LogX: Codeunit "LT GRP Log";
}

pageextension 65317 "LT GRP Lines XB Ext" extends "LT GRP Lines XB"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        LogX.Add('X.query ' + Format(Rec.HeadId));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        LogX.Add('X.close ' + Format(Rec.HeadId));
    end;

    var
        LogX: Codeunit "LT GRP Log";
}

page 65320 "LT GRP Card P"
{
    PageType = Card;
    SourceTable = "LT GRP Head";

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            part(P; "LT GRP Lines P") { ApplicationArea = All; SubPageLink = HeadId = field(Id); }
        }
    }
    actions { area(Processing) { action(Delete) { ApplicationArea = All; trigger OnAction() begin Rec.Delete(true); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('T.query ' + Format(CloseAction) + ' ' + Log.State(Rec));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('T.close ' + Log.State(Rec));
    end;

    var
        Log: Codeunit "LT GRP Log";
}

page 65321 "LT GRP Doc P"
{
    PageType = Document;
    SourceTable = "LT GRP Head";

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            part(P; "LT GRP Lines P") { ApplicationArea = All; SubPageLink = HeadId = field(Id); }
        }
    }
    actions { area(Processing) { action(Delete) { ApplicationArea = All; trigger OnAction() begin Rec.Delete(true); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('T.query ' + Format(CloseAction) + ' ' + Log.State(Rec));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('T.close ' + Log.State(Rec));
    end;

    var
        Log: Codeunit "LT GRP Log";
}

page 65322 "LT GRP Card XQ"
{
    PageType = Card;
    SourceTable = "LT GRP Head";

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            part(P; "LT GRP Lines XQ") { ApplicationArea = All; SubPageLink = HeadId = field(Id); }
        }
    }
    actions { area(Processing) { action(Delete) { ApplicationArea = All; trigger OnAction() begin Rec.Delete(true); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('T.query ' + Format(CloseAction) + ' ' + Log.State(Rec));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('T.close ' + Log.State(Rec));
    end;

    var
        Log: Codeunit "LT GRP Log";
}

page 65323 "LT GRP Card XC"
{
    PageType = Card;
    SourceTable = "LT GRP Head";

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            part(P; "LT GRP Lines XC") { ApplicationArea = All; SubPageLink = HeadId = field(Id); }
        }
    }
    actions { area(Processing) { action(Delete) { ApplicationArea = All; trigger OnAction() begin Rec.Delete(true); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('T.query ' + Format(CloseAction) + ' ' + Log.State(Rec));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('T.close ' + Log.State(Rec));
    end;

    var
        Log: Codeunit "LT GRP Log";
}

page 65324 "LT GRP Card XB"
{
    PageType = Card;
    SourceTable = "LT GRP Head";

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            part(P; "LT GRP Lines XB") { ApplicationArea = All; SubPageLink = HeadId = field(Id); }
        }
    }
    actions { area(Processing) { action(Delete) { ApplicationArea = All; trigger OnAction() begin Rec.Delete(true); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('T.query ' + Format(CloseAction) + ' ' + Log.State(Rec));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('T.close ' + Log.State(Rec));
    end;

    var
        Log: Codeunit "LT GRP Log";
}

page 65325 "LT GRP Doc XB"
{
    PageType = Document;
    SourceTable = "LT GRP Head";

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            part(P; "LT GRP Lines XB") { ApplicationArea = All; SubPageLink = HeadId = field(Id); }
        }
    }
    actions { area(Processing) { action(Delete) { ApplicationArea = All; trigger OnAction() begin Rec.Delete(true); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('T.query ' + Format(CloseAction) + ' ' + Log.State(Rec));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('T.close ' + Log.State(Rec));
    end;

    var
        Log: Codeunit "LT GRP Log";
}
