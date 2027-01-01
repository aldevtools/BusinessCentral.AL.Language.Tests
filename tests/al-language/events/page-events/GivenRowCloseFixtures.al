// Objects of "GVR_Given Row Close" (GivenRowCloseTests.al): pages that are closed by an action that deletes the row
// they show. Each OnClosePageEvent subscriber logs the row it gets as "Id:Num" followed by "c" and the record's Count.
table 97000 "GVR_Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Num; Integer) { }
    }
    keys { key(PK; Id) { } }
}

codeunit 97002 "GVR_Trace"
{
    SingleInstance = true;

    var
        Log: Text;
        OpenMove: Text;

    procedure Start(Rows: Integer)
    var
        Row: Record "GVR_Row";
    begin
        Log := '';
        OpenMove := '';
        Row.DeleteAll();
        Fill(Row, Rows);
    end;

    procedure Fill(var Row: Record "GVR_Row"; Rows: Integer)
    var
        I: Integer;
    begin
        for I := 1 to Rows do begin
            Row.Id := I;
            Row.Num := 7;
            Row.Insert();
        end;
    end;

    // The OnOpenPage of the pages "GVR_Read" and "GVR_Read Quiet" moves Rec to the 'last' or 'first' row.
    procedure MoveOnOpen(NewMove: Text)
    begin
        OpenMove := NewMove;
    end;

    procedure Opened(var Row: Record "GVR_Row")
    begin
        Add('o ' + State(Row));
        if OpenMove = 'last' then
            Row.FindLast();
        if OpenMove = 'first' then
            Row.FindFirst();
    end;

    procedure Add(Line: Text)
    begin
        Log += Line + ';';
    end;

    procedure Take(): Text
    begin
        exit(Log);
    end;

    procedure State(var Row: Record "GVR_Row"): Text
    begin
        exit(Format(Row.Id) + ':' + Format(Row.Num) + 'c' + Format(Row.Count()));
    end;

    procedure Stored(): Text
    var
        Row: Record "GVR_Row";
        Sum: Integer;
    begin
        if Row.FindSet() then
            repeat
                Sum += Row.Id;
            until Row.Next() = 0;
        exit(Format(Row.Count()) + '/' + Format(Sum, 0, 9));
    end;
}

codeunit 97005 "GVR_Run"
{
    TableNo = "GVR_Row";

    trigger OnRun()
    begin
        Rec.Delete();
    end;
}

page 97000 "GVR_Db"
{
    PageType = Card;
    SourceTable = "GVR_Row";
    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            field(NumCtl; Rec.Num) { ApplicationArea = All; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DelA) { ApplicationArea = All; trigger OnAction() begin Rec.Delete(); end; }
            action(DelR) { ApplicationArea = All; RunObject = codeunit "GVR_Run"; }
        }
    }
}

// OnOpenPage moves Rec away from the row the page was given.
page 97001 "GVR_Move"
{
    PageType = Card;
    SourceTable = "GVR_Row";
    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } field(NumCtl; Rec.Num) { ApplicationArea = All; } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { ApplicationArea = All; trigger OnAction() begin Rec.Delete(); end; }
            action(DelR) { ApplicationArea = All; RunObject = codeunit "GVR_Run"; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.FindLast();
    end;
}

page 97003 "GVR_Temp"
{
    PageType = Card;
    SourceTable = "GVR_Row";
    SourceTableTemporary = true;
    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } field(NumCtl; Rec.Num) { ApplicationArea = All; } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { ApplicationArea = All; trigger OnAction() begin Rec.Delete(); end; }
            action(DelR) { ApplicationArea = All; RunObject = codeunit "GVR_Run"; }
        }
    }

    trigger OnOpenPage()
    var
        T: Codeunit "GVR_Trace";
        Given: Integer;
    begin
        Given := Rec.Id;
        T.Fill(Rec, 5);
        if not Rec.Get(Given) then
            Rec.FindFirst();
    end;
}

page 97004 "GVR_Doc"
{
    PageType = Document;
    SourceTable = "GVR_Row";
    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { ApplicationArea = All; trigger OnAction() begin Rec.Delete(); end; }
            action(DelR) { ApplicationArea = All; RunObject = codeunit "GVR_Run"; }
        }
    }
}

// No event subscriber.
page 97005 "GVR_Quiet"
{
    PageType = Card;
    SourceTable = "GVR_Row";
    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { ApplicationArea = All; trigger OnAction() begin Rec.Delete(); end; }
            action(DelR) { ApplicationArea = All; RunObject = codeunit "GVR_Run"; }
        }
    }
}

page 97006 "GVR_Lines"
{
    PageType = ListPart;
    SourceTable = "GVR_Row";
    layout { area(Content) { repeater(G) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } } }
}

page 97007 "GVR_With Part"
{
    PageType = Card;
    SourceTable = "GVR_Row";
    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            part(Lines; "GVR_Lines") { ApplicationArea = All; SubPageLink = Id = field(Id); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DelA) { ApplicationArea = All; trigger OnAction() begin Rec.Delete(); end; }
            action(DelR) { ApplicationArea = All; RunObject = codeunit "GVR_Run"; }
        }
    }
}

// The OnAction narrows the view after the delete.
page 97008 "GVR_Narrow"
{
    PageType = Card;
    SourceTable = "GVR_Row";
    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { ApplicationArea = All; trigger OnAction() begin Rec.Delete(); Rec.SetRange(Id, 1, 2); end; }
            action(DelR) { ApplicationArea = All; RunObject = codeunit "GVR_Run"; }
        }
    }
}

// A card that runs code when it reads a row, has close triggers and a SourceTableView.
page 97009 "GVR_Read"
{
    PageType = Card;
    SourceTable = "GVR_Row";
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { ApplicationArea = All; trigger OnAction() begin Rec.Delete(); end; }
            action(DelR) { ApplicationArea = All; RunObject = codeunit "GVR_Run"; }
        }
    }

    trigger OnOpenPage() begin T.Opened(Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('q ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('x ' + T.State(Rec)); end;
    trigger OnAfterGetRecord() begin Reads += 1; end;
    trigger OnAfterGetCurrRecord() begin Reads += 1; end;

    procedure Now(): Text
    begin
        exit(T.State(Rec));
    end;

    var
        T: Codeunit "GVR_Trace";
        Reads: Integer;
}

// The same card without event subscribers.
page 97010 "GVR_Read Quiet"
{
    PageType = Card;
    SourceTable = "GVR_Row";
    SourceTableView = where(Num = const(7));
    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { ApplicationArea = All; trigger OnAction() begin Rec.Delete(); end; }
            action(DelR) { ApplicationArea = All; RunObject = codeunit "GVR_Run"; }
        }
    }

    trigger OnOpenPage() begin T.Opened(Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin T.Add('q ' + T.State(Rec)); exit(true); end;
    trigger OnClosePage() begin T.Add('x ' + T.State(Rec)); end;
    trigger OnAfterGetRecord() begin Reads += 1; end;
    trigger OnAfterGetCurrRecord() begin Reads += 1; end;

    procedure Now(): Text
    begin
        exit(T.State(Rec));
    end;

    var
        T: Codeunit "GVR_Trace";
        Reads: Integer;
}

codeunit 97006 "GVR_Subs"
{
    var
        T: Codeunit "GVR_Trace";

    [EventSubscriber(ObjectType::Page, Page::"GVR_Db", 'OnClosePageEvent', '', false, false)]
    local procedure CloseDb(var Rec: Record "GVR_Row")
    begin
        T.Add('Ec ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"GVR_Move", 'OnClosePageEvent', '', false, false)]
    local procedure CloseMove(var Rec: Record "GVR_Row")
    begin
        T.Add('Ec ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"GVR_Temp", 'OnClosePageEvent', '', false, false)]
    local procedure CloseTemp(var Rec: Record "GVR_Row")
    begin
        T.Add('Ec ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"GVR_Doc", 'OnClosePageEvent', '', false, false)]
    local procedure CloseDoc(var Rec: Record "GVR_Row")
    begin
        T.Add('Ec ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"GVR_With Part", 'OnClosePageEvent', '', false, false)]
    local procedure ClosePart(var Rec: Record "GVR_Row")
    begin
        T.Add('Ec ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"GVR_Narrow", 'OnClosePageEvent', '', false, false)]
    local procedure CloseNarrow(var Rec: Record "GVR_Row")
    begin
        T.Add('Ec ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"GVR_Read", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QueryCloseRead(var Rec: Record "GVR_Row"; var AllowClose: Boolean)
    begin
        T.Add('Eq ' + T.State(Rec));
    end;

    [EventSubscriber(ObjectType::Page, Page::"GVR_Read", 'OnClosePageEvent', '', false, false)]
    local procedure CloseRead(var Rec: Record "GVR_Row")
    begin
        T.Add('Ec ' + T.State(Rec));
    end;
}
