// Fixtures of FrozenStepTests.al. Every page has a temporary source table with rows 1..4 (Status n1..n4) and
// ModifyAllowed = false. The log keeps the trace of triggers and answers, and the rows of the page's temporary table.
table 96870 "LT FZS Row"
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

    trigger OnInsert()
    var
        L: Codeunit "LT FZS Log";
    begin
        L.Add('ti' + Format("No."));
    end;

    trigger OnModify()
    var
        L: Codeunit "LT FZS Log";
    begin
        L.Add('tm' + Format("No."));
    end;
}

codeunit 96870 "LT FZS Log"
{
    SingleInstance = true;

    var
        Keep: Record "LT FZS Row" temporary;
        T: Text;
        Md: Text;
        ActN: Text;

    procedure Start(NewMode: Text; NewAct: Text)
    begin
        T := '';
        Md := NewMode;
        ActN := NewAct;
        Keep.Reset();
        Keep.DeleteAll();
        Commit();
        ClearLastError();
    end;

    procedure Fill(var Rec: Record "LT FZS Row")
    var
        I: Integer;
    begin
        for I := 1 to 4 do begin
            Rec.Init();
            Rec."No." := I;
            Rec.Status := 'n' + Format(I);
            Rec.Insert();
        end;
        Rec.FindFirst();
        Keep.Copy(Rec, true);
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

    procedure First_(var Rec: Record "LT FZS Row")
    begin
        Add('t');
        Rec.Status := 'c';
        Rec.Modify(true);
    end;

    procedure Second(var Rec: Record "LT FZS Row")
    var
        Tmp: Record "LT FZS Row" temporary;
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
            'cO':
                begin
                    Tmp.Copy(Rec, true);
                    Tmp.Reset();
                    Tmp.Get(Rec."No.");
                    Tmp.Status := 'd';
                    Tmp.Modify(true);
                end;
            'cD':
                Rec.Delete(true);
            'cK':
                Rec.Rename(9);
        end;
    end;

    procedure Result(): Text
    var
        S: Text;
    begin
        Keep.Reset();
        if Keep.FindSet() then
            repeat
                S += ' ' + Format(Keep."No.") + Keep.Status;
            until Keep.Next() = 0;
        exit(T + '|' + S);
    end;
}

page 96870 "LT FZS CardGet"
{
    PageType = Card;
    SourceTable = "LT FZS Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.First_(Rec); end; }
            field(DD2; 'dd2') { trigger OnDrillDown() begin L.Second(Rec); case L.Act() of 'S': CurrPage.SaveRecord(); 'U': CurrPage.Update(); 'F': CurrPage.Update(false); 'X': CurrPage.Close(); end; L.Add('v' + Format(Rec."No.") + Rec.Status); end; }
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
        L: Codeunit "LT FZS Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin L.Add('nr'); end;
    trigger OnAfterGetRecord() begin L.Add('gr' + Format(Rec."No.")); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.")); exit(true); end;
    trigger OnClosePage() begin L.Add('cl' + Format(Rec."No.")); end;
}

page 96871 "LT FZS CardInsert"
{
    PageType = Card;
    SourceTable = "LT FZS Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.First_(Rec); end; }
            field(DD2; 'dd2') { trigger OnDrillDown() begin L.Second(Rec); case L.Act() of 'S': CurrPage.SaveRecord(); 'U': CurrPage.Update(); 'F': CurrPage.Update(false); 'X': CurrPage.Close(); end; L.Add('v' + Format(Rec."No.") + Rec.Status); end; }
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
        L: Codeunit "LT FZS Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin L.Add('ir' + Format(Rec."No.")); exit(true); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.")); exit(true); end;
    trigger OnClosePage() begin L.Add('cl' + Format(Rec."No.")); end;
}

page 96872 "LT FZS ListGet"
{
    PageType = List;
    SourceTable = "LT FZS Row";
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
                field(DD2; 'dd2') { trigger OnDrillDown() begin L.Second(Rec); case L.Act() of 'S': CurrPage.SaveRecord(); 'U': CurrPage.Update(); 'F': CurrPage.Update(false); 'X': CurrPage.Close(); end; L.Add('v' + Format(Rec."No.") + Rec.Status); end; }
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
        L: Codeunit "LT FZS Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;
    trigger OnAfterGetRecord() begin L.Add('gr' + Format(Rec."No.")); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.")); exit(true); end;
    trigger OnClosePage() begin L.Add('cl' + Format(Rec."No.")); end;
}

page 96873 "LT FZS ListPlain"
{
    PageType = List;
    SourceTable = "LT FZS Row";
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
                field(DD2; 'dd2') { trigger OnDrillDown() begin L.Second(Rec); case L.Act() of 'S': CurrPage.SaveRecord(); 'U': CurrPage.Update(); 'F': CurrPage.Update(false); 'X': CurrPage.Close(); end; L.Add('v' + Format(Rec."No.") + Rec.Status); end; }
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
        L: Codeunit "LT FZS Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.")); exit(true); end;
    trigger OnClosePage() begin L.Add('cl' + Format(Rec."No.")); end;
}
