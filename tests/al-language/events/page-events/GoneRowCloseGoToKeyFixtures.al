// Fixtures of GoneRowCloseGoToKeyTests.al: a Card closed by an action that deletes its row, the row reached by
// SetRecord and/or TestPage.GoToKey. Every trigger and subscriber writes the row it sees to "LT GPK Trace".
table 97797 "LT GPK Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Num; Integer) { }
    }
    keys { key(PK; Id) { } }
}

table 97798 "LT GPK Line"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; No; Integer) { }
    }
    keys { key(PK; Id, No) { } }
}

codeunit 95730 "LT GPK Trace"
{
    SingleInstance = true;

    var
        Log: Text;
        View: Text;
        Route: Text;
        Rows: Integer;
        Pos: Integer;
        Deleted: Boolean;

    procedure Start(NewRoute: Text; NewView: Text; NewRows: Integer; NewPos: Integer)
    var
        Row: Record "LT GPK Row";
        Line: Record "LT GPK Line";
        I: Integer;
    begin
        Log := '';
        Route := NewRoute;
        View := NewView;
        Rows := NewRows;
        Pos := NewPos;
        Deleted := false;
        Row.DeleteAll();
        Line.DeleteAll();
        Fill(Row);
        for I := 1 to Rows do begin
            Line.Id := I;
            Line.No := 1;
            Line.Insert();
        end;
    end;

    procedure Fill(var Row: Record "LT GPK Row")
    var
        I: Integer;
    begin
        for I := 1 to Rows do begin
            Row.Id := I;
            Row.Num := 7;
            Row.Insert();
        end;
        if Row.FindFirst() then;
    end;

    procedure ViewName(): Text
    begin
        exit(View);
    end;

    procedure RouteName(): Text
    begin
        exit(Route);
    end;

    procedure Position(): Integer
    begin
        exit(Pos);
    end;

    procedure Add(Line: Text)
    begin
        Log += Line + ';';
    end;

    procedure MarkDeleted()
    begin
        Deleted := true;
    end;

    // A row or a part line read after the delete.
    procedure Read(What: Text; Id: Integer)
    begin
        if Deleted then
            Add(What + Format(Id));
    end;

    procedure Take(): Text
    begin
        exit(Log);
    end;

    procedure State(var Row: Record "LT GPK Row"): Text
    begin
        exit(Format(Row.Id) + ':' + Format(Row.Num) + 'c' + Format(Row.Count()));
    end;

    procedure Db(): Text
    var
        Row: Record "LT GPK Row";
        Sum: Integer;
    begin
        if Row.FindSet() then
            repeat
                Sum += Row.Id;
            until Row.Next() = 0;
        exit(Format(Row.Count()) + '/' + Format(Sum, 0, 9));
    end;
}

codeunit 95731 "LT GPK Ops"
{
    var
        T: Codeunit "LT GPK Trace";

    procedure Apply(var Row: Record "LT GPK Row")
    begin
        T.Add('in ' + T.State(Row));
        if T.ViewName() = 'reset' then
            Row.Reset();
        Row.Delete();
        T.MarkDeleted();
        T.Add('did ' + T.State(Row));
    end;
}

codeunit 95732 "LT GPK Run"
{
    TableNo = "LT GPK Row";

    trigger OnRun()
    var
        Ops: Codeunit "LT GPK Ops";
    begin
        Ops.Apply(Rec);
    end;
}

page 97941 "LT GPK Lines"
{
    PageType = ListPart;
    ApplicationArea = All;
    SourceTable = "LT GPK Line";
    layout { area(Content) { repeater(G) { field(No; Rec.No) { } } } }
    trigger OnAfterGetRecord() begin T.Read('p', Rec.Id); end;

    var
        T: Codeunit "LT GPK Trace";
}

page 97942 "LT GPK Facts"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "LT GPK Line";
    layout { area(Content) { field(No; Rec.No) { } } }
    trigger OnAfterGetRecord() begin T.Read('p', Rec.Id); end;

    var
        T: Codeunit "LT GPK Trace";
}

// T, TL, TC: temporary, triggers and subscribers. D, DL, DC: database, triggers and subscribers.
// N, NL, NC: database, triggers, no subscriber. B, BL, BC: database, no trigger and no subscriber.
// L: with a ListPart. C: with a CardPart.
page 97943 "LT GPK T"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GPK Row";
    SourceTableTemporary = true;
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; }
            action(DelR) { RunObject = codeunit "LT GPK Run"; }
        }
    }
    trigger OnOpenPage() begin T.Fill(Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('q ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('x ' + T.State(Rec)); end;
    trigger OnAfterGetRecord() begin T.Read('r', Rec.Id); end;
    trigger OnAfterGetCurrRecord() begin T.Read('c', Rec.Id); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GPK Trace";
        Ops: Codeunit "LT GPK Ops";
}

page 97944 "LT GPK TL"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GPK Row";
    SourceTableTemporary = true;
    SourceTableView = where(Num = const(7));
    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { }
            part(Lines; "LT GPK Lines") { SubPageLink = Id = field(Id); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; }
            action(DelR) { RunObject = codeunit "LT GPK Run"; }
        }
    }
    trigger OnOpenPage() begin T.Fill(Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('q ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('x ' + T.State(Rec)); end;
    trigger OnAfterGetRecord() begin T.Read('r', Rec.Id); end;
    trigger OnAfterGetCurrRecord() begin T.Read('c', Rec.Id); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GPK Trace";
        Ops: Codeunit "LT GPK Ops";
}

page 97945 "LT GPK TC"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GPK Row";
    SourceTableTemporary = true;
    SourceTableView = where(Num = const(7));
    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { }
            part(Lines; "LT GPK Facts") { SubPageLink = Id = field(Id); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; }
            action(DelR) { RunObject = codeunit "LT GPK Run"; }
        }
    }
    trigger OnOpenPage() begin T.Fill(Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('q ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('x ' + T.State(Rec)); end;
    trigger OnAfterGetRecord() begin T.Read('r', Rec.Id); end;
    trigger OnAfterGetCurrRecord() begin T.Read('c', Rec.Id); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GPK Trace";
        Ops: Codeunit "LT GPK Ops";
}

page 97946 "LT GPK D"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GPK Row";
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; }
            action(DelR) { RunObject = codeunit "LT GPK Run"; }
        }
    }
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('q ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('x ' + T.State(Rec)); end;
    trigger OnAfterGetRecord() begin T.Read('r', Rec.Id); end;
    trigger OnAfterGetCurrRecord() begin T.Read('c', Rec.Id); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GPK Trace";
        Ops: Codeunit "LT GPK Ops";
}

page 97947 "LT GPK DL"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GPK Row";
    SourceTableView = where(Num = const(7));
    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { }
            part(Lines; "LT GPK Lines") { SubPageLink = Id = field(Id); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; }
            action(DelR) { RunObject = codeunit "LT GPK Run"; }
        }
    }
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('q ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('x ' + T.State(Rec)); end;
    trigger OnAfterGetRecord() begin T.Read('r', Rec.Id); end;
    trigger OnAfterGetCurrRecord() begin T.Read('c', Rec.Id); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GPK Trace";
        Ops: Codeunit "LT GPK Ops";
}

page 97127 "LT GPK DC"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GPK Row";
    SourceTableView = where(Num = const(7));
    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { }
            part(Lines; "LT GPK Facts") { SubPageLink = Id = field(Id); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; }
            action(DelR) { RunObject = codeunit "LT GPK Run"; }
        }
    }
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('q ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('x ' + T.State(Rec)); end;
    trigger OnAfterGetRecord() begin T.Read('r', Rec.Id); end;
    trigger OnAfterGetCurrRecord() begin T.Read('c', Rec.Id); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GPK Trace";
        Ops: Codeunit "LT GPK Ops";
}

page 97128 "LT GPK N"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GPK Row";
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; }
            action(DelR) { RunObject = codeunit "LT GPK Run"; }
        }
    }
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('q ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('x ' + T.State(Rec)); end;
    trigger OnAfterGetRecord() begin T.Read('r', Rec.Id); end;
    trigger OnAfterGetCurrRecord() begin T.Read('c', Rec.Id); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GPK Trace";
        Ops: Codeunit "LT GPK Ops";
}

page 97129 "LT GPK NL"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GPK Row";
    SourceTableView = where(Num = const(7));
    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { }
            part(Lines; "LT GPK Lines") { SubPageLink = Id = field(Id); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; }
            action(DelR) { RunObject = codeunit "LT GPK Run"; }
        }
    }
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('q ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('x ' + T.State(Rec)); end;
    trigger OnAfterGetRecord() begin T.Read('r', Rec.Id); end;
    trigger OnAfterGetCurrRecord() begin T.Read('c', Rec.Id); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GPK Trace";
        Ops: Codeunit "LT GPK Ops";
}

page 97948 "LT GPK NC"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GPK Row";
    SourceTableView = where(Num = const(7));
    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { }
            part(Lines; "LT GPK Facts") { SubPageLink = Id = field(Id); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; }
            action(DelR) { RunObject = codeunit "LT GPK Run"; }
        }
    }
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('q ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('x ' + T.State(Rec)); end;
    trigger OnAfterGetRecord() begin T.Read('r', Rec.Id); end;
    trigger OnAfterGetCurrRecord() begin T.Read('c', Rec.Id); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GPK Trace";
        Ops: Codeunit "LT GPK Ops";
}

page 97949 "LT GPK B"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GPK Row";
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; }
            action(DelR) { RunObject = codeunit "LT GPK Run"; }
        }
    }
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GPK Trace";
        Ops: Codeunit "LT GPK Ops";
}

page 97132 "LT GPK BL"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GPK Row";
    SourceTableView = where(Num = const(7));
    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { }
            part(Lines; "LT GPK Lines") { SubPageLink = Id = field(Id); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; }
            action(DelR) { RunObject = codeunit "LT GPK Run"; }
        }
    }
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GPK Trace";
        Ops: Codeunit "LT GPK Ops";
}

page 97133 "LT GPK BC"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GPK Row";
    SourceTableView = where(Num = const(7));
    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { }
            part(Lines; "LT GPK Facts") { SubPageLink = Id = field(Id); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; }
            action(DelR) { RunObject = codeunit "LT GPK Run"; }
        }
    }
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GPK Trace";
        Ops: Codeunit "LT GPK Ops";
}

codeunit 95733 "LT GPK Subs"
{
    var
        T: Codeunit "LT GPK Trace";

    [EventSubscriber(ObjectType::Page, Page::"LT GPK T", 'OnQueryClosePageEvent', '', false, false)]
    local procedure EqT(var Rec: Record "LT GPK Row"; var AllowClose: Boolean)
    begin
        T.Add('Eq ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GPK T", 'OnClosePageEvent', '', false, false)]
    local procedure EcT(var Rec: Record "LT GPK Row")
    begin
        T.Add('Ec ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GPK TL", 'OnQueryClosePageEvent', '', false, false)]
    local procedure EqTL(var Rec: Record "LT GPK Row"; var AllowClose: Boolean)
    begin
        T.Add('Eq ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GPK TL", 'OnClosePageEvent', '', false, false)]
    local procedure EcTL(var Rec: Record "LT GPK Row")
    begin
        T.Add('Ec ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GPK TC", 'OnQueryClosePageEvent', '', false, false)]
    local procedure EqTC(var Rec: Record "LT GPK Row"; var AllowClose: Boolean)
    begin
        T.Add('Eq ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GPK TC", 'OnClosePageEvent', '', false, false)]
    local procedure EcTC(var Rec: Record "LT GPK Row")
    begin
        T.Add('Ec ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GPK D", 'OnQueryClosePageEvent', '', false, false)]
    local procedure EqD(var Rec: Record "LT GPK Row"; var AllowClose: Boolean)
    begin
        T.Add('Eq ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GPK D", 'OnClosePageEvent', '', false, false)]
    local procedure EcD(var Rec: Record "LT GPK Row")
    begin
        T.Add('Ec ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GPK DL", 'OnQueryClosePageEvent', '', false, false)]
    local procedure EqDL(var Rec: Record "LT GPK Row"; var AllowClose: Boolean)
    begin
        T.Add('Eq ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GPK DL", 'OnClosePageEvent', '', false, false)]
    local procedure EcDL(var Rec: Record "LT GPK Row")
    begin
        T.Add('Ec ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GPK DC", 'OnQueryClosePageEvent', '', false, false)]
    local procedure EqDC(var Rec: Record "LT GPK Row"; var AllowClose: Boolean)
    begin
        T.Add('Eq ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GPK DC", 'OnClosePageEvent', '', false, false)]
    local procedure EcDC(var Rec: Record "LT GPK Row")
    begin
        T.Add('Ec ' + T.State(Rec));
    end;
}

// R: OnAfterGetRecord only. C: OnAfterGetCurrRecord only. X: both in a page extension. S: subscribers of both events.
// Q: both triggers and no close trigger. QL: Q with a ListPart. None of them has a close event subscriber.
page 97134 "LT GPK R"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GPK Row";
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions { area(Processing) { action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; } } }
    trigger OnAfterGetRecord() begin T.Read('r', Rec.Id); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GPK Trace";
        Ops: Codeunit "LT GPK Ops";
}

page 97135 "LT GPK C"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GPK Row";
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions { area(Processing) { action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; } } }
    trigger OnAfterGetCurrRecord() begin T.Read('c', Rec.Id); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GPK Trace";
        Ops: Codeunit "LT GPK Ops";
}

page 97136 "LT GPK X"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GPK Row";
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions { area(Processing) { action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; } } }
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GPK Trace";
        Ops: Codeunit "LT GPK Ops";
}

pageextension 97120 "LT GPK X Ext" extends "LT GPK X"
{
    trigger OnAfterGetRecord() begin T.Read('r', Rec.Id); end;
    trigger OnAfterGetCurrRecord() begin T.Read('c', Rec.Id); end;

    var
        T: Codeunit "LT GPK Trace";
}

page 97137 "LT GPK S"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GPK Row";
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions { area(Processing) { action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; } } }
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GPK Trace";
        Ops: Codeunit "LT GPK Ops";
}

codeunit 95734 "LT GPK S Subs"
{
    var
        T: Codeunit "LT GPK Trace";

    [EventSubscriber(ObjectType::Page, Page::"LT GPK S", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure GetS(var Rec: Record "LT GPK Row")
    begin
        T.Read('r', Rec.Id);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GPK S", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure CurrS(var Rec: Record "LT GPK Row")
    begin
        T.Read('c', Rec.Id);
    end;
}

page 97138 "LT GPK Q"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GPK Row";
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions { area(Processing) { action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; } } }
    trigger OnAfterGetRecord() begin T.Read('r', Rec.Id); end;
    trigger OnAfterGetCurrRecord() begin T.Read('c', Rec.Id); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GPK Trace";
        Ops: Codeunit "LT GPK Ops";
}

page 97139 "LT GPK QL"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GPK Row";
    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { }
            part(Lines; "LT GPK Lines") { SubPageLink = Id = field(Id); }
        }
    }
    actions { area(Processing) { action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; } } }
    trigger OnAfterGetRecord() begin T.Read('r', Rec.Id); end;
    trigger OnAfterGetCurrRecord() begin T.Read('c', Rec.Id); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GPK Trace";
        Ops: Codeunit "LT GPK Ops";
}

// Subscribers of both close events and no page trigger.
page 97950 "LT GPK BS"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GPK Row";
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions { area(Processing) { action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; } } }
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GPK Trace";
        Ops: Codeunit "LT GPK Ops";
}

codeunit 95735 "LT GPK BS Subs"
{
    var
        T: Codeunit "LT GPK Trace";

    [EventSubscriber(ObjectType::Page, Page::"LT GPK BS", 'OnQueryClosePageEvent', '', false, false)]
    local procedure EqBS(var Rec: Record "LT GPK Row"; var AllowClose: Boolean)
    begin
        T.Add('Eq ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GPK BS", 'OnClosePageEvent', '', false, false)]
    local procedure EcBS(var Rec: Record "LT GPK Row")
    begin
        T.Add('Ec ' + T.State(Rec));
    end;
}
