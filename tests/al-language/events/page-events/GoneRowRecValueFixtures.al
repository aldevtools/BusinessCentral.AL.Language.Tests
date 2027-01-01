// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-events
// Scope: in-scope
// Used by: GoneRowRecValueTests.al (codeunit "LT GRR Tests"), which holds the description of the cells.
// local object: the pages are what the cells measure (temporary or database source, SourceTableView, own close triggers,
//   a part, subscribers) with the codeunit an action runs and the single-instance log. Only that test codeunit uses the log.
// BC versions: 27 to 29 (CI matrix)

table 91180 "LT GRR Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Num; Integer) { }
    }
    keys
    {
        key(PK; Id) { }
        key(ByNum; Num) { }
    }
}

table 91181 "LT GRR Line"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; No; Integer) { }
    }
    keys { key(PK; Id, No) { } }
}

codeunit 91180 "LT GRR Trace"
{
    SingleInstance = true;

    var
        Log: Text;
        Op: Text;
        RunObj: Boolean;
        Rows: Integer;

    procedure Start(NewOp: Text; NewRows: Integer; NewRunObj: Boolean)
    var
        Row: Record "LT GRR Row";
        Line: Record "LT GRR Line";
        I: Integer;
    begin
        Log := '';
        Op := NewOp;
        Rows := NewRows;
        RunObj := NewRunObj;
        Row.DeleteAll();
        Line.DeleteAll();
        Fill(Row);
        for I := 1 to Rows do begin
            Line.Id := I;
            Line.No := 1;
            Line.Insert();
        end;
    end;

    procedure Fill(var Row: Record "LT GRR Row")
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

    procedure MarkOnOpen(var Row: Record "LT GRR Row")
    begin
        if Op <> 'MarkOpen' then
            exit;
        if Row.FindSet() then
            repeat
                Row.Mark(true);
            until Row.Next() = 0;
        Row.MarkedOnly(true);
        if Row.FindFirst() then;
    end;

    procedure Which(): Text
    begin
        exit(Op);
    end;

    procedure UsesRunObject(): Boolean
    begin
        exit(RunObj);
    end;

    procedure Add(Line: Text)
    begin
        Log += Line + ';';
    end;

    procedure Take(): Text
    begin
        exit(Log);
    end;

    procedure State(var Row: Record "LT GRR Row"): Text
    begin
        exit(Format(Row.Id) + ':' + Format(Row.Num) + ' c' + Format(Row.Count()));
    end;
}

codeunit 91181 "LT GRR Ops"
{
    var
        T: Codeunit "LT GRR Trace";

    procedure Apply(var Row: Record "LT GRR Row")
    begin
        case T.Which() of
            'Del', 'MarkOpen':
                Row.Delete();
            'WDel':
                begin
                    Row.Num := 9;
                    Row.Delete();
                end;
            'VDel':
                begin
                    Row.Validate(Num, 9);
                    Row.Delete();
                end;
            'DelW':
                begin
                    Row.Delete();
                    Row.Num := 9;
                end;
            'MarkDel':
                begin
                    Row.Mark(true);
                    Row.MarkedOnly(true);
                    Row.Delete();
                end;
            'RangeIn':
                begin
                    Row.SetRange(Id, Row.Id);
                    Row.Delete();
                end;
            'RangeOut':
                begin
                    Row.SetRange(Id, 99);
                    Row.Delete();
                end;
            'Reset':
                begin
                    Row.Reset();
                    Row.Delete();
                end;
            'Key':
                begin
                    Row.SetCurrentKey(Num);
                    Row.Delete();
                end;
            'Desc':
                begin
                    Row.Ascending(false);
                    Row.Delete();
                end;
            else
                Error('unknown op %1', T.Which());
        end;
        T.Add('did ' + T.State(Row));
    end;
}

codeunit 91182 "LT GRR Run"
{
    TableNo = "LT GRR Row";

    trigger OnRun()
    var
        T: Codeunit "LT GRR Trace";
        Ops: Codeunit "LT GRR Ops";
    begin
        T.Add('run ' + T.State(Rec) + ' ' + Format(Rec.IsTemporary(), 0, 9));
        Ops.Apply(Rec);
    end;
}

codeunit 91183 "LT GRR Subs"
{
    EventSubscriberInstance = Manual;

    var
        T: Codeunit "LT GRR Trace";

    [EventSubscriber(ObjectType::Page, Page::"LT GRR TBS", 'OnQueryClosePageEvent', '', false, false)]
    local procedure Q1(var Rec: Record "LT GRR Row"; var AllowClose: Boolean)
    begin
        T.Add('E.query ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRR TBS", 'OnClosePageEvent', '', false, false)]
    local procedure C1(var Rec: Record "LT GRR Row")
    begin
        T.Add('E.close ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRR TNS", 'OnQueryClosePageEvent', '', false, false)]
    local procedure Q2(var Rec: Record "LT GRR Row"; var AllowClose: Boolean)
    begin
        T.Add('E.query ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRR TNS", 'OnClosePageEvent', '', false, false)]
    local procedure C2(var Rec: Record "LT GRR Row")
    begin
        T.Add('E.close ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRR DBS", 'OnQueryClosePageEvent', '', false, false)]
    local procedure Q3(var Rec: Record "LT GRR Row"; var AllowClose: Boolean)
    begin
        T.Add('E.query ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRR DBS", 'OnClosePageEvent', '', false, false)]
    local procedure C3(var Rec: Record "LT GRR Row")
    begin
        T.Add('E.close ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRR DNS", 'OnQueryClosePageEvent', '', false, false)]
    local procedure Q4(var Rec: Record "LT GRR Row"; var AllowClose: Boolean)
    begin
        T.Add('E.query ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GRR DNS", 'OnClosePageEvent', '', false, false)]
    local procedure C4(var Rec: Record "LT GRR Row")
    begin
        T.Add('E.close ' + T.State(Rec));
    end;
}

page 91180 "LT GRR TB"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRR Row";
    SourceTableTemporary = true;
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions { area(Processing) { action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; } } }
    trigger OnOpenPage() begin T.Fill(Rec); T.MarkOnOpen(Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRR Trace";
        Ops: Codeunit "LT GRR Ops";
}

page 91181 "LT GRR TN"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRR Row";
    SourceTableTemporary = true;
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions { area(Processing) { action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; } } }
    trigger OnOpenPage() begin T.Fill(Rec); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRR Trace";
        Ops: Codeunit "LT GRR Ops";
}

page 91182 "LT GRR DB"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRR Row";
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; }
            action(DelR) { RunObject = codeunit "LT GRR Run"; }
        }
    }
    trigger OnOpenPage() begin T.MarkOnOpen(Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRR Trace";
        Ops: Codeunit "LT GRR Ops";
}

page 91183 "LT GRR DN"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRR Row";
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; }
            action(DelR) { RunObject = codeunit "LT GRR Run"; }
        }
    }
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRR Trace";
        Ops: Codeunit "LT GRR Ops";
}

page 91184 "LT GRR TBS"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRR Row";
    SourceTableTemporary = true;
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions { area(Processing) { action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; } } }
    trigger OnOpenPage() begin T.Fill(Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRR Trace";
        Ops: Codeunit "LT GRR Ops";
}

page 91185 "LT GRR TNS"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRR Row";
    SourceTableTemporary = true;
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions { area(Processing) { action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; } } }
    trigger OnOpenPage() begin T.Fill(Rec); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRR Trace";
        Ops: Codeunit "LT GRR Ops";
}

page 91186 "LT GRR DBS"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRR Row";
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; }
            action(DelR) { RunObject = codeunit "LT GRR Run"; }
        }
    }
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRR Trace";
        Ops: Codeunit "LT GRR Ops";
}

page 91187 "LT GRR DNS"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRR Row";
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; }
            action(DelR) { RunObject = codeunit "LT GRR Run"; }
        }
    }
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRR Trace";
        Ops: Codeunit "LT GRR Ops";
}

page 91188 "LT GRR TL"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRR Row";
    SourceTableTemporary = true;
    SourceTableView = where(Num = const(7));
    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { }
            part(Lines; "LT GRR List Part") { SubPageLink = Id = field(Id); }
        }
    }
    actions { area(Processing) { action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; } } }
    trigger OnOpenPage() begin T.Fill(Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRR Trace";
        Ops: Codeunit "LT GRR Ops";
}

page 91189 "LT GRR TC"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRR Row";
    SourceTableTemporary = true;
    SourceTableView = where(Num = const(7));
    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { }
            part(Lines; "LT GRR Card Part") { SubPageLink = Id = field(Id); }
        }
    }
    actions { area(Processing) { action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; } } }
    trigger OnOpenPage() begin T.Fill(Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRR Trace";
        Ops: Codeunit "LT GRR Ops";
}

page 91190 "LT GRR DL"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRR Row";
    SourceTableView = where(Num = const(7));
    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { }
            part(Lines; "LT GRR List Part") { SubPageLink = Id = field(Id); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; }
            action(DelR) { RunObject = codeunit "LT GRR Run"; }
        }
    }
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRR Trace";
        Ops: Codeunit "LT GRR Ops";
}

page 91191 "LT GRR DC"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRR Row";
    SourceTableView = where(Num = const(7));
    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { }
            part(Lines; "LT GRR Card Part") { SubPageLink = Id = field(Id); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; }
            action(DelR) { RunObject = codeunit "LT GRR Run"; }
        }
    }
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRR Trace";
        Ops: Codeunit "LT GRR Ops";
}

page 91192 "LT GRR TV0"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRR Row";
    SourceTableTemporary = true;
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions { area(Processing) { action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; } } }
    trigger OnOpenPage() begin T.Fill(Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRR Trace";
        Ops: Codeunit "LT GRR Ops";
}

page 91193 "LT GRR DV0"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GRR Row";
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; }
            action(DelR) { RunObject = codeunit "LT GRR Run"; }
        }
    }
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('query ' + Format(CloseAction) + ' ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('close ' + T.State(Rec)); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GRR Trace";
        Ops: Codeunit "LT GRR Ops";
}

page 91194 "LT GRR List Part"
{
    PageType = ListPart;
    ApplicationArea = All;
    SourceTable = "LT GRR Line";
    layout { area(Content) { repeater(R) { field(NoCtl; Rec.No) { } } } }
}

page 91195 "LT GRR Card Part"
{
    PageType = CardPart;
    ApplicationArea = All;
    SourceTable = "LT GRR Line";
    layout { area(Content) { field(NoCtl; Rec.No) { } } }
}
