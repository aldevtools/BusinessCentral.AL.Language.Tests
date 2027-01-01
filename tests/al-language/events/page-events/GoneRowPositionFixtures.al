// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-trigger-events
// Scope: in-scope
// Used by: GoneRowPositionTests.al (codeunit "LT GPO Tests"), which holds the description of the cells.
// local object: the pages are what the cells measure (temporary or database source, with or without one part) with the
//   codeunit an action runs, static subscribers on the pages and the single-instance log. Only that test codeunit uses it.
// BC versions: 27 to 29 (CI matrix)

table 92750 "LT GPO Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Num; Integer) { }
        field(3; Ord; Integer) { }
    }
    keys
    {
        key(PK; Id) { }
        key(ByOrd; Ord) { }
    }
}

table 92751 "LT GPO Line"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; No; Integer) { }
    }
    keys { key(PK; Id, No) { } }
}

codeunit 92750 "LT GPO Trace"
{
    SingleInstance = true;

    var
        Log: Text;
        View: Text;
        Route: Text;
        Rows: Integer;
        Pos: Integer;
        Nav: Boolean;

    procedure Start(NewRoute: Text; NewView: Text; NewRows: Integer; NewPos: Integer; NewNav: Boolean)
    var
        Row: Record "LT GPO Row";
        Line: Record "LT GPO Line";
        I: Integer;
    begin
        Log := '';
        Route := NewRoute;
        View := NewView;
        Rows := NewRows;
        Pos := NewPos;
        Nav := NewNav;
        Row.DeleteAll();
        Line.DeleteAll();
        Fill(Row);
        for I := 1 to Rows do begin
            Line.Id := I;
            Line.No := 1;
            Line.Insert();
        end;
    end;

    procedure Fill(var Row: Record "LT GPO Row")
    var
        I: Integer;
    begin
        for I := 1 to Rows do begin
            Row.Id := I;
            Row.Num := 7;
            Row.Ord := 1000 - I;
            Row.Insert();
        end;
        if Row.FindFirst() then;
    end;

    procedure FillAt(var Row: Record "LT GPO Row")
    begin
        Fill(Row);
        if not Nav then
            Row.Get(Pos);
    end;

    procedure ViewName(): Text
    begin
        exit(View);
    end;

    procedure RouteName(): Text
    begin
        exit(Route);
    end;

    procedure RowCount(): Integer
    begin
        exit(Rows);
    end;

    procedure Position(): Integer
    begin
        exit(Pos);
    end;

    procedure Navigates(): Boolean
    begin
        exit(Nav);
    end;

    procedure Add(Line: Text)
    begin
        Log += Line + ';';
    end;

    procedure Take(): Text
    begin
        exit(Log);
    end;

    procedure State(var Row: Record "LT GPO Row"): Text
    begin
        exit(Format(Row.Id) + ':' + Format(Row.Num) + 'c' + Format(Row.Count()));
    end;

    procedure Db(): Text
    var
        Row: Record "LT GPO Row";
        Sum: Integer;
    begin
        if Row.FindSet() then
            repeat
                Sum += Row.Id;
            until Row.Next() = 0;
        exit(Format(Row.Count()) + '/' + Format(Sum, 0, 9));
    end;
}

codeunit 92751 "LT GPO Ops"
{
    var
        T: Codeunit "LT GPO Trace";

    procedure Apply(var Row: Record "LT GPO Row")
    var
        Cur: Integer;
        Other: Integer;
    begin
        T.Add('in ' + T.State(Row));
        case T.ViewName() of
            'none':
                ;
            'all':
                Row.SetRange(Id, 1, 99);
            'rin':
                Row.SetRange(Id, Row.Id);
            'rout':
                Row.SetRange(Id, 99);
            'reset':
                Row.Reset();
            'key':
                Row.SetCurrentKey(Ord);
            'desc':
                Row.Ascending(false);
            'mdel':
                begin
                    Row.Mark(true);
                    Row.MarkedOnly(true);
                end;
            'moth':
                begin
                    Cur := Row.Id;
                    if Cur < T.RowCount() then
                        Other := Cur + 1
                    else
                        Other := Cur - 1;
                    Row.Get(Other);
                    Row.Mark(true);
                    Row.Get(Cur);
                    Row.MarkedOnly(true);
                end;
        end;
        Row.Delete();
        T.Add('did ' + T.State(Row));
    end;
}

codeunit 92752 "LT GPO Run"
{
    TableNo = "LT GPO Row";

    trigger OnRun()
    var
        Ops: Codeunit "LT GPO Ops";
    begin
        Ops.Apply(Rec);
    end;
}

codeunit 92753 "LT GPO Subs"
{
    var
        T: Codeunit "LT GPO Trace";

    [EventSubscriber(ObjectType::Page, Page::"LT GPO Temp", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QueryTemp(var Rec: Record "LT GPO Row"; var AllowClose: Boolean)
    begin
        T.Add('Eq ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GPO Temp", 'OnClosePageEvent', '', false, false)]
    local procedure CloseTemp(var Rec: Record "LT GPO Row")
    begin
        T.Add('Ec ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GPO Temp Part", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QueryTempPart(var Rec: Record "LT GPO Row"; var AllowClose: Boolean)
    begin
        T.Add('Eq ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GPO Temp Part", 'OnClosePageEvent', '', false, false)]
    local procedure CloseTempPart(var Rec: Record "LT GPO Row")
    begin
        T.Add('Ec ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GPO Db", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QueryDb(var Rec: Record "LT GPO Row"; var AllowClose: Boolean)
    begin
        T.Add('Eq ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GPO Db", 'OnClosePageEvent', '', false, false)]
    local procedure CloseDb(var Rec: Record "LT GPO Row")
    begin
        T.Add('Ec ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GPO Db Part", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QueryDbPart(var Rec: Record "LT GPO Row"; var AllowClose: Boolean)
    begin
        T.Add('Eq ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT GPO Db Part", 'OnClosePageEvent', '', false, false)]
    local procedure CloseDbPart(var Rec: Record "LT GPO Row")
    begin
        T.Add('Ec ' + T.State(Rec));
    end;
}

page 92750 "LT GPO Lines"
{
    PageType = ListPart;
    ApplicationArea = All;
    SourceTable = "LT GPO Line";
    layout { area(Content) { repeater(G) { field(No; Rec.No) { } } } }
}

page 92751 "LT GPO Temp"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GPO Row";
    SourceTableTemporary = true;
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions { area(Processing) { action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; } } }
    trigger OnOpenPage() begin T.FillAt(Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('q ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('x ' + T.State(Rec)); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GPO Trace";
        Ops: Codeunit "LT GPO Ops";
}

page 92752 "LT GPO Temp Part"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GPO Row";
    SourceTableTemporary = true;
    SourceTableView = where(Num = const(7));
    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { }
            part(Lines; "LT GPO Lines") { SubPageLink = Id = field(Id); }
        }
    }
    actions { area(Processing) { action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; } } }
    trigger OnOpenPage() begin T.FillAt(Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('q ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('x ' + T.State(Rec)); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GPO Trace";
        Ops: Codeunit "LT GPO Ops";
}

page 92753 "LT GPO Db"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GPO Row";
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; }
            action(DelR) { RunObject = codeunit "LT GPO Run"; }
        }
    }
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('q ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('x ' + T.State(Rec)); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GPO Trace";
        Ops: Codeunit "LT GPO Ops";
}

page 92754 "LT GPO Db Part"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "LT GPO Row";
    SourceTableView = where(Num = const(7));
    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { }
            part(Lines; "LT GPO Lines") { SubPageLink = Id = field(Id); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DelA) { trigger OnAction() begin Ops.Apply(Rec); end; }
            action(DelR) { RunObject = codeunit "LT GPO Run"; }
        }
    }
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('q ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('x ' + T.State(Rec)); end;
    procedure Now(): Text begin exit(T.State(Rec)); end;

    var
        T: Codeunit "LT GPO Trace";
        Ops: Codeunit "LT GPO Ops";
}
