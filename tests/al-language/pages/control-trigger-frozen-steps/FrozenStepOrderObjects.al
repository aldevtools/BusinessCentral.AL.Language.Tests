// Fixtures of FrozenStepOrderTests.al. Every page opens on rows 1..4, Status n1..n4, Grp 99..96, and has
// ModifyAllowed = false. The log keeps the trace of triggers and answers, and fills the rows.
table 94170 "LT FZU Row"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Status; Text[30]) { }
        field(3; Grp; Integer) { }
    }
    keys
    {
        key(PK; "No.") { }
        key(K2; Grp) { }
    }

    trigger OnInsert()
    var
        L: Codeunit "LT FZU Log";
    begin
        L.Add('ti' + Format("No."));
    end;

    trigger OnModify()
    var
        L: Codeunit "LT FZU Log";
    begin
        L.Add('tm' + Format("No."));
    end;
}

codeunit 94153 "LT FZU Log"
{
    SingleInstance = true;

    var
        Keep: Record "LT FZU Row" temporary;
        T: Text;
        Md: Text;
        ActN: Text;
        Order: Text;
        Db: Boolean;
        RunNo: Integer;

    procedure CurrentRun(): Integer
    begin
        exit(RunNo);
    end;

    // A line of a page trigger. A list over database rows that an earlier test could not close stays open and reads its row
    // again when another page changes the table; its lines are not part of this test.
    procedure Own(PageRun: Integer; Line: Text)
    begin
        if PageRun = RunNo then
            Add(Line);
    end;

    procedure Start(NewMode: Text; NewAct: Text; NewOrder: Text; NewDb: Boolean)
    var
        R: Record "LT FZU Row";
    begin
        RunNo += 1;
        T := '';
        Md := NewMode;
        ActN := NewAct;
        Order := NewOrder;
        Db := NewDb;
        Keep.Reset();
        Keep.DeleteAll();
        R.DeleteAll();
        if Db then
            Insert4(R);
        Commit();
        ClearLastError();
    end;

    local procedure Insert4(var Rec: Record "LT FZU Row")
    var
        I: Integer;
    begin
        for I := 1 to 4 do begin
            Rec.Init();
            Rec."No." := I;
            Rec.Status := 'n' + Format(I);
            Rec.Grp := 100 - I;
            Rec.Insert();
        end;
    end;

    procedure Open(var Rec: Record "LT FZU Row")
    begin
        if not Db then begin
            Insert4(Rec);
            Rec.FindFirst();
            Keep.Copy(Rec, true);
        end;
        case Order of
            'K':
                Rec.SetCurrentKey(Grp);
            'Z':
                Rec.Ascending(false);
        end;
    end;

    procedure Add(Line: Text)
    begin
        T += Line + ' ';
    end;

    procedure B(Answer: Boolean)
    begin
        if Answer then
            Add('Y')
        else
            Add('N');
    end;

    procedure Cut()
    begin
        T := '';
    end;

    procedure After()
    begin
        if GetLastErrorText() <> '~' then
            Add('ERR[' + GetLastErrorCode() + ': ' + GetLastErrorText() + ']');
        ClearLastError();
    end;

    procedure Act(): Text
    begin
        exit(ActN);
    end;

    procedure First_(var Rec: Record "LT FZU Row")
    begin
        Add('t');
        Rec.Status := 'c';
        Rec.Modify(true);
    end;

    procedure Second(var Rec: Record "LT FZU Row")
    begin
        Add('u');
        case Md of
            'cA':
                Rec.Status := 'd';
            'cM':
                begin
                    Rec.Status := 'd';
                    Rec.Modify(true);
                end;
            'cD':
                Rec.Delete(true);
            'cK':
                Rec.Rename(9);
        end;
    end;

    procedure Result(): Text
    var
        R: Record "LT FZU Row";
        S: Text;
    begin
        if Db then begin
            if R.FindSet() then
                repeat
                    S += ' ' + Format(R."No.") + R.Status;
                until R.Next() = 0;
            exit(T + '|' + S);
        end;
        Keep.Reset();
        if Keep.FindSet() then
            repeat
                S += ' ' + Format(Keep."No.") + Keep.Status;
            until Keep.Next() = 0;
        exit(T + '|' + S);
    end;
}

// A: Card over temporary rows.
page 94170 "LT FZU CardGet"
{
    PageType = Card;
    SourceTable = "LT FZU Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.First_(Rec); end; }
            field(DD2; 'dd2') { trigger OnDrillDown() begin L.Second(Rec); case L.Act() of 'S': CurrPage.SaveRecord(); 'U': CurrPage.Update(); 'F': CurrPage.Update(false); end; L.Add('v' + Format(Rec."No.") + Rec.Status); end; }
            field(AE; 'ae') { trigger OnAssistEdit() begin L.Second(Rec); case L.Act() of 'S': CurrPage.SaveRecord(); 'U': CurrPage.Update(); 'F': CurrPage.Update(false); end; L.Add('v' + Format(Rec."No.") + Rec.Status); end; }
            field(LK; 'lk') { trigger OnLookup(var Text: Text): Boolean begin L.Second(Rec); case L.Act() of 'S': CurrPage.SaveRecord(); 'U': CurrPage.Update(); 'F': CurrPage.Update(false); end; L.Add('v' + Format(Rec."No.") + Rec.Status); exit(false); end; }
        }
    }

    var
        L: Codeunit "LT FZU Log";

    trigger OnOpenPage() begin L.Open(Rec); end;
    trigger OnAfterGetRecord() begin L.Add('gr' + Format(Rec."No.")); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.")); exit(true); end;
    trigger OnClosePage() begin L.Add('cl' + Format(Rec."No.")); end;
}

// G: List over temporary rows.
page 94171 "LT FZU ListGet"
{
    PageType = List;
    SourceTable = "LT FZU Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(No; Rec."No.") { }
                field(Status; Rec.Status) { }
                field(DD; 'dd') { trigger OnDrillDown() begin L.First_(Rec); end; }
                field(DD2; 'dd2') { trigger OnDrillDown() begin L.Second(Rec); case L.Act() of 'S': CurrPage.SaveRecord(); 'U': CurrPage.Update(); 'F': CurrPage.Update(false); end; L.Add('v' + Format(Rec."No.") + Rec.Status); end; }
                field(AE; 'ae') { trigger OnAssistEdit() begin L.Second(Rec); case L.Act() of 'S': CurrPage.SaveRecord(); 'U': CurrPage.Update(); 'F': CurrPage.Update(false); end; L.Add('v' + Format(Rec."No.") + Rec.Status); end; }
                field(LK; 'lk') { trigger OnLookup(var Text: Text): Boolean begin L.Second(Rec); case L.Act() of 'S': CurrPage.SaveRecord(); 'U': CurrPage.Update(); 'F': CurrPage.Update(false); end; L.Add('v' + Format(Rec."No.") + Rec.Status); exit(false); end; }
            }
        }
    }

    var
        L: Codeunit "LT FZU Log";

    trigger OnOpenPage() begin L.Open(Rec); end;
    trigger OnAfterGetRecord() begin L.Add('gr' + Format(Rec."No.")); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.")); exit(true); end;
    trigger OnClosePage() begin L.Add('cl' + Format(Rec."No.")); end;
}

// B: Card over database rows.
page 94172 "LT FZU CardDb"
{
    PageType = Card;
    SourceTable = "LT FZU Row";
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.First_(Rec); end; }
            field(DD2; 'dd2') { trigger OnDrillDown() begin L.Second(Rec); case L.Act() of 'S': CurrPage.SaveRecord(); 'U': CurrPage.Update(); 'F': CurrPage.Update(false); end; L.Add('v' + Format(Rec."No.") + Rec.Status); end; }
        }
    }

    var
        L: Codeunit "LT FZU Log";
        PageRun: Integer;

    trigger OnOpenPage() begin PageRun := L.CurrentRun(); L.Open(Rec); end;
    trigger OnAfterGetRecord() begin L.Own(PageRun, 'gr' + Format(Rec."No.")); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Own(PageRun, 'qc' + Format(Rec."No.")); exit(true); end;
    trigger OnClosePage() begin L.Own(PageRun, 'cl' + Format(Rec."No.")); end;
}

// D: List over database rows.
page 94173 "LT FZU ListDb"
{
    PageType = List;
    SourceTable = "LT FZU Row";
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(No; Rec."No.") { }
                field(Status; Rec.Status) { }
                field(DD; 'dd') { trigger OnDrillDown() begin L.First_(Rec); end; }
                field(DD2; 'dd2') { trigger OnDrillDown() begin L.Second(Rec); case L.Act() of 'S': CurrPage.SaveRecord(); 'U': CurrPage.Update(); 'F': CurrPage.Update(false); end; L.Add('v' + Format(Rec."No.") + Rec.Status); end; }
            }
        }
    }

    var
        L: Codeunit "LT FZU Log";
        PageRun: Integer;

    trigger OnOpenPage() begin PageRun := L.CurrentRun(); L.Open(Rec); end;
    trigger OnAfterGetRecord() begin L.Own(PageRun, 'gr' + Format(Rec."No.")); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Own(PageRun, 'qc' + Format(Rec."No.")); exit(true); end;
    trigger OnClosePage() begin L.Own(PageRun, 'cl' + Format(Rec."No.")); end;
}

// X: List over temporary rows, InsertAllowed = false.
page 94174 "LT FZU ListNoInsert"
{
    PageType = List;
    SourceTable = "LT FZU Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(No; Rec."No.") { }
                field(Status; Rec.Status) { }
                field(DD; 'dd') { trigger OnDrillDown() begin L.Second(Rec); end; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Go) { trigger OnAction() begin L.Add('go' + Format(Rec."No.") + Rec.Status); end; }
        }
    }

    var
        L: Codeunit "LT FZU Log";

    trigger OnOpenPage() begin L.Open(Rec); end;
    trigger OnAfterGetRecord() begin L.Add('gr' + Format(Rec."No.")); end;
    trigger OnClosePage() begin L.Add('cl' + Format(Rec."No.")); end;
}

// Y: List over database rows, InsertAllowed = false.
page 94175 "LT FZU ListNoInsertDb"
{
    PageType = List;
    SourceTable = "LT FZU Row";
    InsertAllowed = false;
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(No; Rec."No.") { }
                field(Status; Rec.Status) { }
                field(DD; 'dd') { trigger OnDrillDown() begin L.Second(Rec); end; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Go) { trigger OnAction() begin L.Add('go' + Format(Rec."No.") + Rec.Status); end; }
        }
    }

    var
        L: Codeunit "LT FZU Log";
        PageRun: Integer;

    trigger OnOpenPage() begin PageRun := L.CurrentRun(); L.Open(Rec); end;
    trigger OnAfterGetRecord() begin L.Own(PageRun, 'gr' + Format(Rec."No.")); end;
    trigger OnClosePage() begin L.Own(PageRun, 'cl' + Format(Rec."No.")); end;
}

// U: Card over temporary rows, InsertAllowed = false.
page 94176 "LT FZU CardNoInsert"
{
    PageType = Card;
    SourceTable = "LT FZU Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Second(Rec); end; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Go) { trigger OnAction() begin L.Add('go' + Format(Rec."No.") + Rec.Status); end; }
        }
    }

    var
        L: Codeunit "LT FZU Log";

    trigger OnOpenPage() begin L.Open(Rec); end;
    trigger OnAfterGetRecord() begin L.Add('gr' + Format(Rec."No.")); end;
    trigger OnClosePage() begin L.Add('cl' + Format(Rec."No.")); end;
}

// W: Card over database rows, InsertAllowed = false.
page 94177 "LT FZU CardNoInsertDb"
{
    PageType = Card;
    SourceTable = "LT FZU Row";
    InsertAllowed = false;
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Second(Rec); end; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Go) { trigger OnAction() begin L.Add('go' + Format(Rec."No.") + Rec.Status); end; }
        }
    }

    var
        L: Codeunit "LT FZU Log";
        PageRun: Integer;

    trigger OnOpenPage() begin PageRun := L.CurrentRun(); L.Open(Rec); end;
    trigger OnAfterGetRecord() begin L.Own(PageRun, 'gr' + Format(Rec."No.")); end;
    trigger OnClosePage() begin L.Own(PageRun, 'cl' + Format(Rec."No.")); end;
}
