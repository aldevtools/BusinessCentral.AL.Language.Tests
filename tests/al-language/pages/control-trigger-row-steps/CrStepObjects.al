// Fixtures: a card or list over temporary or database rows. Page names: first letter L list, C card, B card over the
// database table, A card with OnAfterGetRecord, G card with OnAfterGetCurrRecord, E card with a page extension that has
// both triggers, P card with one ListPart. Second letter: S saves (ModifyAllowed default), R refuses (ModifyAllowed =
// false), X records at Close (also InsertAllowed = false). A third letter N: the same page without OnQueryClosePage.
table 94082 "LT CRN Row"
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
        L: Codeunit "LT CRN Log";
    begin
        L.Add('TM' + Format("No.") + '=' + Status);
    end;
}

codeunit 67678 "LT CRN Log"
{
    SingleInstance = true;

    var
        T: Text;
        Open_: Boolean;
        OnLast: Boolean;

    procedure Start()
    begin
        T := '';
        Open_ := false;
        OnLast := false;
        ClearLastError();
    end;

    procedure OpenOnLast()
    begin
        OnLast := true;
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

    procedure Go(var Rec: Record "LT CRN Row")
    begin
        Add('t');
        Rec.Status := 'changed';
        Rec.Modify(true);
    end;

    procedure Fill(var Rec: Record "LT CRN Row")
    var
        I: Integer;
    begin
        for I := 1 to 3 do begin
            Rec.Init();
            Rec."No." := I;
            Rec.Status := 'new' + Format(I);
            Rec.Insert();
        end;
        if OnLast then
            Rec.FindLast()
        else
            Rec.FindFirst();
    end;

    procedure FillDb()
    var
        Row: Record "LT CRN Row";
    begin
        Row.DeleteAll();
        Fill(Row);
        Commit();
    end;

    procedure Rows(var Row: Record "LT CRN Row")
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
        Row: Record "LT CRN Row";
        S: Text;
    begin
        if Row.FindSet() then
            repeat
                S += Format(Row."No.") + '=' + Row.Status + ' ';
            until Row.Next() = 0;
        Add('db ' + S);
    end;
}

page 76114 "LT CRN Part"
{
    PageType = ListPart;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec."No.") { }
                field(Status; Rec.Status) { }
            }
        }
    }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnAfterGetRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('PR' + Format(Rec."No.")); end;
    trigger OnAfterGetCurrRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('PC' + Format(Rec."No.")); end;
}

page 76115 "LT CRN LR"
{
    PageType = List;
    SourceTable = "LT CRN Row";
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
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 76116 "LT CRN CS"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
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
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 76117 "LT CRN BS"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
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
        L: Codeunit "LT CRN Log";

    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() begin L.Add('closed' + Format(Rec."No.")); end;
}

page 76118 "LT CRN AS"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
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
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnAfterGetRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('GR' + Format(Rec."No.")); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 76119 "LT CRN GS"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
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
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnAfterGetCurrRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('GC' + Format(Rec."No.")); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 76120 "LT CRN ES"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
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
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

pageextension 76121 "LT CRN ES Ext" extends "LT CRN ES"
{
    trigger OnAfterGetRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('XR' + Format(Rec."No.")); end;
    trigger OnAfterGetCurrRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('XC' + Format(Rec."No.")); end;
}

page 76122 "LT CRN PS"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
            part(Lines; "LT CRN Part") { }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 76123 "LT CRN CR"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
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
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 76124 "LT CRN BR"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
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
        L: Codeunit "LT CRN Log";

    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() begin L.Add('closed' + Format(Rec."No.")); end;
}

page 76125 "LT CRN AR"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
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
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnAfterGetRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('GR' + Format(Rec."No.")); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 76126 "LT CRN GR"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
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
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnAfterGetCurrRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('GC' + Format(Rec."No.")); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 76127 "LT CRN ER"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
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
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

pageextension 76128 "LT CRN ER Ext" extends "LT CRN ER"
{
    trigger OnAfterGetRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('XR' + Format(Rec."No.")); end;
    trigger OnAfterGetCurrRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('XC' + Format(Rec."No.")); end;
}

page 76129 "LT CRN PR"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
            part(Lines; "LT CRN Part") { }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 76130 "LT CRN CX"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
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
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 76131 "LT CRN BX"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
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
        L: Codeunit "LT CRN Log";

    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() begin L.Add('closed' + Format(Rec."No.")); end;
}

page 76132 "LT CRN AX"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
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
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnAfterGetRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('GR' + Format(Rec."No.")); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 76133 "LT CRN GX"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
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
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnAfterGetCurrRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('GC' + Format(Rec."No.")); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 76134 "LT CRN EX"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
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
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

pageextension 76135 "LT CRN EX Ext" extends "LT CRN EX"
{
    trigger OnAfterGetRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('XR' + Format(Rec."No.")); end;
    trigger OnAfterGetCurrRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('XC' + Format(Rec."No.")); end;
}

page 76136 "LT CRN PX"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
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
            part(Lines; "LT CRN Part") { }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.") + ':' + Format(CloseAction)); exit(true); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 76137 "LT CRN LRN"
{
    PageType = List;
    SourceTable = "LT CRN Row";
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
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 76138 "LT CRN CSN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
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
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 76139 "LT CRN BSN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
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
        L: Codeunit "LT CRN Log";

    trigger OnClosePage() begin L.Add('closed' + Format(Rec."No.")); end;
}

page 76140 "LT CRN ASN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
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
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnAfterGetRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('GR' + Format(Rec."No.")); end;
    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 76141 "LT CRN GSN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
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
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnAfterGetCurrRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('GC' + Format(Rec."No.")); end;
    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 76142 "LT CRN ESN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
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
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

pageextension 76143 "LT CRN ESN Ext" extends "LT CRN ESN"
{
    trigger OnAfterGetRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('XR' + Format(Rec."No.")); end;
    trigger OnAfterGetCurrRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('XC' + Format(Rec."No.")); end;
}

page 76144 "LT CRN PSN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
            part(Lines; "LT CRN Part") { }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 76145 "LT CRN CRN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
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
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 76146 "LT CRN BRN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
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
        L: Codeunit "LT CRN Log";

    trigger OnClosePage() begin L.Add('closed' + Format(Rec."No.")); end;
}

page 76147 "LT CRN ARN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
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
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnAfterGetRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('GR' + Format(Rec."No.")); end;
    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 76148 "LT CRN GRN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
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
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnAfterGetCurrRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('GC' + Format(Rec."No.")); end;
    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 76149 "LT CRN ERN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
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
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

pageextension 76150 "LT CRN ERN Ext" extends "LT CRN ERN"
{
    trigger OnAfterGetRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('XR' + Format(Rec."No.")); end;
    trigger OnAfterGetCurrRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('XC' + Format(Rec."No.")); end;
}

page 76151 "LT CRN PRN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
            part(Lines; "LT CRN Part") { }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 76152 "LT CRN CXN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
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
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 76153 "LT CRN BXN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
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
        L: Codeunit "LT CRN Log";

    trigger OnClosePage() begin L.Add('closed' + Format(Rec."No.")); end;
}

page 76154 "LT CRN AXN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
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
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnAfterGetRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('GR' + Format(Rec."No.")); end;
    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 76155 "LT CRN GXN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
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
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnAfterGetCurrRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('GC' + Format(Rec."No.")); end;
    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

page 76156 "LT CRN EXN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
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
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}

pageextension 76157 "LT CRN EXN Ext" extends "LT CRN EXN"
{
    trigger OnAfterGetRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('XR' + Format(Rec."No.")); end;
    trigger OnAfterGetCurrRecord() var L2: Codeunit "LT CRN Log"; begin L2.Add('XC' + Format(Rec."No.")); end;
}

page 76158 "LT CRN PXN"
{
    PageType = Card;
    SourceTable = "LT CRN Row";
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
            part(Lines; "LT CRN Part") { }
        }
    }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var
        L: Codeunit "LT CRN Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CRN Row" temporary; begin L.Add('closed' + Format(Rec."No.")); T.Copy(Rec, true); L.Rows(T); end;
}
