// Fixtures of FrozenPageTests.al. Every card has ModifyAllowed = false and keeps InsertAllowed = true, and has two
// drill-down controls: DD changes the row before the refused move, DD2 makes the second change after it.
// The OnAfterGetRecord triggers of the two parts stay empty on purpose: a part with such a trigger is a measured page
// shape, but how often BC calls it is not stable, so nothing records it.
table 95301 "LT FZP Row"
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
        L: Codeunit "LT FZP Log";
    begin
        L.Add('tm' + Format("No."));
    end;
}

codeunit 95309 "LT FZP Log"
{
    SingleInstance = true;

    var
        Keep: Record "LT FZP Row" temporary;
        T: Text;
        Md: Text;
        IsOpen_: Boolean;
        Db_: Boolean;

    procedure Start(Db: Boolean)
    var
        I: Integer;
        Row: Record "LT FZP Row";
    begin
        T := '';
        Md := '';
        Db_ := Db;
        IsOpen_ := true;
        Keep.Reset();
        Keep.DeleteAll();
        Row.DeleteAll();
        if Db then
            for I := 1 to 3 do begin
                Row."No." := I;
                Row.Status := 'n' + Format(I);
                Row.Insert();
            end;
        Commit();
        ClearLastError();
    end;

    procedure Fill(var Rec: Record "LT FZP Row")
    var
        I: Integer;
    begin
        for I := 1 to 3 do begin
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

    procedure Open(): Boolean
    begin
        exit(IsOpen_);
    end;

    procedure After(Op: Text)
    begin
        if GetLastErrorText() = '~' then begin
            if Op = 'C' then
                IsOpen_ := false;
        end else
            Add('ERR[' + GetLastErrorCode() + ': ' + GetLastErrorText() + ']');
        ClearLastError();
    end;

    procedure Mode(New: Text)
    begin
        Md := New;
    end;

    procedure IsSave(): Boolean
    begin
        exit(Md = 'cV');
    end;

    procedure First_(var Rec: Record "LT FZP Row")
    begin
        Add('t');
        Rec.Status := 'c';
        Rec.Modify(true);
    end;

    procedure Second(var Rec: Record "LT FZP Row")
    var
        Tmp: Record "LT FZP Row" temporary;
        Row: Record "LT FZP Row";
    begin
        Add('u');
        case Md of
            'cA', 'cV':
                Rec.Status := 'd';
            'cM':
                begin
                    Rec.Status := 'd';
                    Rec.Modify(true);
                end;
            'cS':
                begin
                    Rec.Status := 'c';
                    Rec.Modify(true);
                end;
            'cO':
                if Rec.IsTemporary() then begin
                    Tmp.Copy(Rec, true);
                    Tmp.Reset();
                    Tmp.Get(Rec."No.");
                    Tmp.Status := 'd';
                    Tmp.Modify(true);
                end else begin
                    Row.Get(Rec."No.");
                    Row.Status := 'd';
                    Row.Modify(true);
                end;
            'cD':
                Rec.Delete(true);
            'cK':
                Rec.Rename(9);
        end;
    end;

    // The trace, then '|', then the stored rows: the database table, or the page's own temporary table.
    procedure Result(): Text
    var
        Row: Record "LT FZP Row";
        S: Text;
    begin
        if Db_ then begin
            if Row.FindSet() then
                repeat
                    S += ' ' + Format(Row."No.") + Row.Status;
                until Row.Next() = 0;
        end else begin
            Keep.Reset();
            if Keep.FindSet() then
                repeat
                    S += ' ' + Format(Keep."No.") + Keep.Status;
                until Keep.Next() = 0;
        end;
        exit(T + '|' + S);
    end;
}

page 95301 "LT FZP TempView"
{
    PageType = Card;
    SourceTable = "LT FZP Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.First_(Rec); end; }
            field(DD2; 'dd2') { trigger OnDrillDown() begin L.Second(Rec); if L.IsSave() then CurrPage.SaveRecord(); end; }
        }
    }

    var
        L: Codeunit "LT FZP Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.")); exit(true); end;
    trigger OnClosePage() begin L.Add('cl' + Format(Rec."No.")); end;
}

page 95302 "LT FZP DbView"
{
    PageType = Card;
    SourceTable = "LT FZP Row";
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.First_(Rec); end; }
            field(DD2; 'dd2') { trigger OnDrillDown() begin L.Second(Rec); if L.IsSave() then CurrPage.SaveRecord(); end; }
        }
    }

    var
        L: Codeunit "LT FZP Log";

    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.")); exit(true); end;
    trigger OnClosePage() begin L.Add('cl' + Format(Rec."No.")); end;
}

page 95303 "LT FZP Part"
{
    PageType = ListPart;
    SourceTable = "LT FZP Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec."No.") { }
            }
        }
    }

    trigger OnOpenPage()
    var
        I: Integer;
    begin
        for I := 1 to 2 do begin
            Rec."No." := I;
            Rec.Insert();
        end;
        Rec.FindFirst();
    end;

    trigger OnAfterGetRecord() begin end;
}

page 95304 "LT FZP DbPart"
{
    PageType = ListPart;
    SourceTable = "LT FZP Row";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(No; Rec."No.") { }
            }
        }
    }

    trigger OnAfterGetRecord() begin end;
}

page 95305 "LT FZP VisiblePart"
{
    PageType = Card;
    SourceTable = "LT FZP Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.First_(Rec); end; }
            field(DD2; 'dd2') { trigger OnDrillDown() begin L.Second(Rec); if L.IsSave() then CurrPage.SaveRecord(); end; }
            part(Lines; "LT FZP Part") { }
        }
    }

    var
        L: Codeunit "LT FZP Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.")); exit(true); end;
    trigger OnClosePage() begin L.Add('cl' + Format(Rec."No.")); end;
}

page 95306 "LT FZP HiddenPart"
{
    PageType = Card;
    SourceTable = "LT FZP Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.First_(Rec); end; }
            field(DD2; 'dd2') { trigger OnDrillDown() begin L.Second(Rec); if L.IsSave() then CurrPage.SaveRecord(); end; }
            part(Lines; "LT FZP Part") { Visible = false; }
        }
    }

    var
        L: Codeunit "LT FZP Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.")); exit(true); end;
    trigger OnClosePage() begin L.Add('cl' + Format(Rec."No.")); end;
}

page 95307 "LT FZP AfterGetRecord"
{
    PageType = Card;
    SourceTable = "LT FZP Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.First_(Rec); end; }
            field(DD2; 'dd2') { trigger OnDrillDown() begin L.Second(Rec); if L.IsSave() then CurrPage.SaveRecord(); end; }
        }
    }

    var
        L: Codeunit "LT FZP Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;
    trigger OnAfterGetRecord() begin L.Add('gr' + Format(Rec."No.")); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.")); exit(true); end;
    trigger OnClosePage() begin L.Add('cl' + Format(Rec."No.")); end;
}

page 95308 "LT FZP AfterGetCurr"
{
    PageType = Card;
    SourceTable = "LT FZP Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.First_(Rec); end; }
            field(DD2; 'dd2') { trigger OnDrillDown() begin L.Second(Rec); if L.IsSave() then CurrPage.SaveRecord(); end; }
        }
    }

    var
        L: Codeunit "LT FZP Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;
    trigger OnAfterGetCurrRecord() begin L.Add('gc' + Format(Rec."No.")); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.")); exit(true); end;
    trigger OnClosePage() begin L.Add('cl' + Format(Rec."No.")); end;
}

page 95309 "LT FZP PageModifyRecord"
{
    PageType = Card;
    SourceTable = "LT FZP Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.First_(Rec); end; }
            field(DD2; 'dd2') { trigger OnDrillDown() begin L.Second(Rec); if L.IsSave() then CurrPage.SaveRecord(); end; }
        }
    }

    var
        L: Codeunit "LT FZP Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;
    trigger OnModifyRecord(): Boolean begin L.Add('mr' + Format(Rec."No.")); exit(true); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.")); exit(true); end;
    trigger OnClosePage() begin L.Add('cl' + Format(Rec."No.")); end;
}

page 95310 "LT FZP ExtModifyRecord"
{
    PageType = Card;
    SourceTable = "LT FZP Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.First_(Rec); end; }
            field(DD2; 'dd2') { trigger OnDrillDown() begin L.Second(Rec); if L.IsSave() then CurrPage.SaveRecord(); end; }
        }
    }

    var
        L: Codeunit "LT FZP Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.")); exit(true); end;
    trigger OnClosePage() begin L.Add('cl' + Format(Rec."No.")); end;
}

pageextension 95300 "LT FZP ExtModifyRecord Ext" extends "LT FZP ExtModifyRecord"
{
    trigger OnModifyRecord(): Boolean
    var
        L: Codeunit "LT FZP Log";
    begin
        L.Add('xmr' + Format(Rec."No."));
        exit(true);
    end;
}

page 95311 "LT FZP DbPartGetRecord"
{
    PageType = Card;
    SourceTable = "LT FZP Row";
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.First_(Rec); end; }
            field(DD2; 'dd2') { trigger OnDrillDown() begin L.Second(Rec); if L.IsSave() then CurrPage.SaveRecord(); end; }
            part(Lines; "LT FZP DbPart") { }
        }
    }

    var
        L: Codeunit "LT FZP Log";

    trigger OnAfterGetRecord() begin L.Add('gr' + Format(Rec."No.")); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.")); exit(true); end;
    trigger OnClosePage() begin L.Add('cl' + Format(Rec."No.")); end;
}
