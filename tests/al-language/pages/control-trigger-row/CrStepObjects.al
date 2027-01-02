// Fixtures of CrStepTests.al. L list, C card; S saves (ModifyAllowed at its default), R refuses
// (ModifyAllowed = false), X records at Close (ModifyAllowed = false and InsertAllowed = false).
table 79001 "LT CR Step Row"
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
        L: Codeunit "LT CR Step Log";
    begin
        L.Add('TM' + Format("No.") + '=' + Status);
    end;
}

codeunit 79024 "LT CR Step Log"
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

    procedure Go(var Rec: Record "LT CR Step Row")
    begin
        Add('t');
        Rec.Status := 'changed';
        Rec.Modify(true);
    end;

    procedure Act(var Rec: Record "LT CR Step Row")
    begin
        Add('x' + Rec.Status);
        Rec.Status := 'acted';
        Rec.Modify(true);
    end;

    procedure Fill(var Rec: Record "LT CR Step Row")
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

    procedure Rows(var Row: Record "LT CR Step Row")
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
}

page 79336 "LT CR Step LS"
{
    PageType = List;
    SourceTable = "LT CR Step Row";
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
    actions
    {
        area(Processing)
        {
            action(X) { trigger OnAction() begin L.Act(Rec); end; }
            action(NOP) { trigger OnAction() begin L.Add('n'); end; }
        }
    }

    var
        L: Codeunit "LT CR Step Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CR Step Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end;
}

page 79337 "LT CR Step LR"
{
    PageType = List;
    SourceTable = "LT CR Step Row";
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
    actions
    {
        area(Processing)
        {
            action(X) { trigger OnAction() begin L.Act(Rec); end; }
            action(NOP) { trigger OnAction() begin L.Add('n'); end; }
        }
    }

    var
        L: Codeunit "LT CR Step Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CR Step Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end;
}

page 79338 "LT CR Step LX"
{
    PageType = List;
    SourceTable = "LT CR Step Row";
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
    actions
    {
        area(Processing)
        {
            action(X) { trigger OnAction() begin L.Act(Rec); end; }
            action(NOP) { trigger OnAction() begin L.Add('n'); end; }
        }
    }

    var
        L: Codeunit "LT CR Step Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CR Step Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end;
}

page 79339 "LT CR Step CS"
{
    PageType = Card;
    SourceTable = "LT CR Step Row";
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
    actions
    {
        area(Processing)
        {
            action(X) { trigger OnAction() begin L.Act(Rec); end; }
            action(NOP) { trigger OnAction() begin L.Add('n'); end; }
        }
    }

    var
        L: Codeunit "LT CR Step Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CR Step Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end;
}

page 79340 "LT CR Step CR"
{
    PageType = Card;
    SourceTable = "LT CR Step Row";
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
    actions
    {
        area(Processing)
        {
            action(X) { trigger OnAction() begin L.Act(Rec); end; }
            action(NOP) { trigger OnAction() begin L.Add('n'); end; }
        }
    }

    var
        L: Codeunit "LT CR Step Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CR Step Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end;
}

page 79341 "LT CR Step CX"
{
    PageType = Card;
    SourceTable = "LT CR Step Row";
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
    actions
    {
        area(Processing)
        {
            action(X) { trigger OnAction() begin L.Act(Rec); end; }
            action(NOP) { trigger OnAction() begin L.Add('n'); end; }
        }
    }

    var
        L: Codeunit "LT CR Step Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CR Step Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end;
}
