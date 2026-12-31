// Fixtures of CrMoveTests.al: card and list pages over temporary and database rows, one per save rule.
// Page names: L list, C temporary card, B card over the database table. Second letter: S saves (ModifyAllowed default),
// R refuses (ModifyAllowed = false), X records at Close (also InsertAllowed = false).
table 88550 "LT CRM Row"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Status; Text[30]) { }
    }
    keys
    {
        key(PK; "No.") { }
    }

    trigger OnModify()
    var
        L: Codeunit "LT CRM Log";
    begin
        L.Add('TM' + Format("No.") + '=' + Status);
    end;
}

codeunit 88551 "LT CRM Log"
{
    SingleInstance = true;

    var
        T: Text;
        Open_: Boolean;

    procedure Start()
    begin
        T := '';
        Open_ := false;
        ClearLastError();
    end;

    procedure Add(Line: Text)
    begin
        T += Line + '|';
    end;

    procedure Err()
    begin
        if GetLastErrorText() <> '' then
            Add('E ' + GetLastErrorCode() + ': ' + GetLastErrorText());
        ClearLastError();
    end;

    procedure Trace(): Text
    begin
        exit(T);
    end;

    procedure IsOpen(): Boolean
    begin
        exit(Open_);
    end;

    procedure SetOpen(New: Boolean)
    begin
        Open_ := New;
    end;

    procedure After_(IsClose: Boolean)
    begin
        if GetLastErrorText() = '~' then begin
            if IsClose then
                Open_ := false;
        end else
            Add('RAISE ' + GetLastErrorText());
        ClearLastError();
    end;

    procedure Go(var Rec: Record "LT CRM Row")
    begin
        Add('t');
        Rec.Status := 'changed';
        Rec.Modify(true);
    end;

    procedure Fill(var Rec: Record "LT CRM Row")
    var
        I: Integer;
    begin
        for I := 1 to 3 do begin
            Rec.Init();
            Rec."No." := I;
            Rec.Status := 'new' + Format(I);
            Rec.Insert();
        end;
        Rec.FindFirst();
    end;

    procedure FillDb()
    var
        Row: Record "LT CRM Row";
    begin
        Row.DeleteAll();
        Fill(Row);
        Commit();
    end;

    procedure Rows(var Row: Record "LT CRM Row")
    var
        S: Text;
    begin
        Row.Reset();
        if Row.FindSet() then
            repeat
                S += Format(Row."No.") + '=' + Row.Status + ' ';
            until Row.Next() = 0;
        Add('rows ' + S);
    end;

    procedure Db()
    var
        Row: Record "LT CRM Row";
        S: Text;
    begin
        if Row.FindSet() then
            repeat
                S += Format(Row."No.") + '=' + Row.Status + ' ';
            until Row.Next() = 0;
        Add('db ' + S);
    end;
}

page 88555 "LT CRM LR"
{
    PageType = List;
    SourceTable = "LT CRM Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec."No.") { }
                field(Status; Rec.Status) { }
                field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
            }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRM Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CRM Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end;
}

page 88556 "LT CRM CR"
{
    PageType = Card;
    SourceTable = "LT CRM Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRM Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CRM Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end;
}

page 88557 "LT CRM CS"
{
    PageType = Card;
    SourceTable = "LT CRM Row";
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRM Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CRM Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end;
}

page 88558 "LT CRM CX"
{
    PageType = Card;
    SourceTable = "LT CRM Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    InsertAllowed = false;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRM Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CRM Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end;
}

page 88559 "LT CRM LS"
{
    PageType = List;
    SourceTable = "LT CRM Row";
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec."No.") { }
                field(Status; Rec.Status) { }
                field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
            }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRM Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CRM Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end;
}

page 88560 "LT CRM LX"
{
    PageType = List;
    SourceTable = "LT CRM Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    InsertAllowed = false;
    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec."No.") { }
                field(Status; Rec.Status) { }
                field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
            }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRM Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CRM Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end;
}

page 88561 "LT CRM BS"
{
    PageType = Card;
    SourceTable = "LT CRM Row";
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRM Log";

    trigger OnClosePage() begin L.Add('closed'); end;
}

page 88562 "LT CRM BR"
{
    PageType = Card;
    SourceTable = "LT CRM Row";
    ModifyAllowed = false;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRM Log";

    trigger OnClosePage() begin L.Add('closed'); end;
}

page 88563 "LT CRM BX"
{
    PageType = Card;
    SourceTable = "LT CRM Row";
    ModifyAllowed = false;
    InsertAllowed = false;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRM Log";

    trigger OnClosePage() begin L.Add('closed'); end;
}
