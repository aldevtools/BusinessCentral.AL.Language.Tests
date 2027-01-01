// Fixtures of FrozenStepMoreTests.al. The pages open on rows 1..4 (30 rows in the 'b' shapes), Status n1..n, and have
// ModifyAllowed = false. The log keeps the trace of triggers and answers, and fills the rows.
table 94151 "LT FZT Row"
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
        L: Codeunit "LT FZT Log";
    begin
        L.Add('ti' + Format("No."));
    end;

    trigger OnModify()
    var
        L: Codeunit "LT FZT Log";
    begin
        L.Add('tm' + Format("No."));
    end;
}

table 94152 "LT FZT Line"
{
    fields
    {
        field(1; "No."; Integer) { }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

codeunit 94151 "LT FZT Log"
{
    SingleInstance = true;

    var
        Keep: Record "LT FZT Row" temporary;
        T: Text;
        Md: Text;
        ActN: Text;
        Rows: Integer;
        Db: Boolean;
        RunNo: Integer;

    // A line of OnAfterGetRecord of a page over database rows. A page that an earlier test could not close stays open and
    // reads its row again when the table changes; its lines are not part of the current test. A page takes the number of the
    // test at its first line.
    procedure Own(var PageRun: Integer; Line: Text)
    begin
        if PageRun = 0 then
            PageRun := RunNo;
        if PageRun = RunNo then
            Add(Line);
    end;

    procedure Start(NewMode: Text; NewAct: Text; NewRows: Integer)
    begin
        RunNo += 1;
        T := '';
        Md := NewMode;
        ActN := NewAct;
        Rows := NewRows;
        Db := false;
        Keep.Reset();
        Keep.DeleteAll();
        Commit();
        ClearLastError();
    end;

    local procedure Insert4(var Rec: Record "LT FZT Row")
    var
        I: Integer;
    begin
        for I := 1 to Rows do begin
            Rec.Init();
            Rec."No." := I;
            Rec.Status := 'n' + Format(I);
            Rec.Grp := 100 - I;
            Rec.Insert();
        end;
    end;

    procedure Fill(var Rec: Record "LT FZT Row")
    begin
        Insert4(Rec);
        Rec.FindFirst();
        Keep.Copy(Rec, true);
    end;

    procedure FillDb()
    var
        R: Record "LT FZT Row";
    begin
        R.DeleteAll();
        Insert4(R);
        Db := true;
        Commit();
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

    procedure First_(var Rec: Record "LT FZT Row")
    begin
        Add('t');
        Rec.Status := 'c';
        Rec.Modify(true);
    end;

    procedure Second(var Rec: Record "LT FZT Row")
    begin
        Add('u');
        case Md of
            'cA':
                Rec.Status := 'd';
            'cD':
                Rec.Delete(true);
        end;
    end;

    procedure Result(): Text
    var
        R: Record "LT FZT Row";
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

// A: Card with OnAfterGetRecord.
page 94151 "LT FZT CardGet"
{
    PageType = Card;
    SourceTable = "LT FZT Row";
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
        }
    }

    var
        L: Codeunit "LT FZT Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;
    trigger OnAfterGetRecord() begin L.Add('gr' + Format(Rec."No.")); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.")); exit(true); end;
    trigger OnClosePage() begin L.Add('cl' + Format(Rec."No.")); end;
}

// J: Card whose OnInsertRecord returns false.
page 94152 "LT FZT CardInsertNo"
{
    PageType = Card;
    SourceTable = "LT FZT Row";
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
        }
    }

    var
        L: Codeunit "LT FZT Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin L.Add('ir' + Format(Rec."No.") + Format(BelowxRec) + Format(xRec."No.")); exit(false); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.")); exit(true); end;
    trigger OnClosePage() begin L.Add('cl' + Format(Rec."No.")); end;
}

// M: List whose OnInsertRecord returns true.
page 94153 "LT FZT ListInsert"
{
    PageType = List;
    SourceTable = "LT FZT Row";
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
            }
        }
    }

    var
        L: Codeunit "LT FZT Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin L.Add('ir' + Format(Rec."No.") + Format(BelowxRec) + Format(xRec."No.")); exit(true); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.")); exit(true); end;
    trigger OnClosePage() begin L.Add('cl' + Format(Rec."No.")); end;
}

// E: Card; the extension has OnInsertRecord.
page 94154 "LT FZT CardExtInsert"
{
    PageType = Card;
    SourceTable = "LT FZT Row";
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
        }
    }

    var
        L: Codeunit "LT FZT Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.")); exit(true); end;
    trigger OnClosePage() begin L.Add('cl' + Format(Rec."No.")); end;
}

pageextension 94151 "LT FZT CardExtInsert Ext" extends "LT FZT CardExtInsert"
{
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        XL: Codeunit "LT FZT Log";
    begin
        XL.Add('xir' + Format(Rec."No.") + Format(BelowxRec));
        exit(true);
    end;
}

// G: List with OnAfterGetRecord, an action and a control trigger that change nothing.
page 94155 "LT FZT ListGet"
{
    PageType = List;
    SourceTable = "LT FZT Row";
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
                field(DN; 'dn') { trigger OnDrillDown() begin L.Add('dn' + Format(Rec."No.") + Rec.Status); end; }
                field(DD; 'dd') { trigger OnDrillDown() begin L.First_(Rec); end; }
                field(DD2; 'dd2') { trigger OnDrillDown() begin L.Second(Rec); case L.Act() of 'S': CurrPage.SaveRecord(); 'U': CurrPage.Update(); 'F': CurrPage.Update(false); end; L.Add('v' + Format(Rec."No.") + Rec.Status); end; }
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
        L: Codeunit "LT FZT Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;
    trigger OnAfterGetRecord() begin L.Add('gr' + Format(Rec."No.")); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.")); exit(true); end;
    trigger OnClosePage() begin L.Add('cl' + Format(Rec."No.")); end;
}

// W: as G, with Editable = false.
page 94156 "LT FZT ListReadOnly"
{
    PageType = List;
    SourceTable = "LT FZT Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    Editable = false;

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
        L: Codeunit "LT FZT Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;
    trigger OnAfterGetRecord() begin L.Add('gr' + Format(Rec."No.")); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.")); exit(true); end;
    trigger OnClosePage() begin L.Add('cl' + Format(Rec."No.")); end;
}

// H: List; only the extension has OnAfterGetRecord.
page 94157 "LT FZT ListExtGet"
{
    PageType = List;
    SourceTable = "LT FZT Row";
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
            }
        }
    }

    var
        L: Codeunit "LT FZT Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.")); exit(true); end;
    trigger OnClosePage() begin L.Add('cl' + Format(Rec."No.")); end;
}

pageextension 94152 "LT FZT ListExtGet Ext" extends "LT FZT ListExtGet"
{
    trigger OnAfterGetRecord()
    var
        XL: Codeunit "LT FZT Log";
    begin
        XL.Add('xgr' + Format(Rec."No."));
    end;
}

// Q: List with OnAfterGetRecord in the order of a second key: rows 4, 3, 2, 1.
page 94158 "LT FZT ListByGrp"
{
    PageType = List;
    SourceTable = "LT FZT Row";
    SourceTableTemporary = true;
    SourceTableView = sorting(Grp);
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
        L: Codeunit "LT FZT Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;
    trigger OnAfterGetRecord() begin L.Add('gr' + Format(Rec."No.")); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.")); exit(true); end;
    trigger OnClosePage() begin L.Add('cl' + Format(Rec."No.")); end;
}

page 94159 "LT FZT Lines"
{
    PageType = ListPart;
    SourceTable = "LT FZT Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(No; Rec."No.") { }
            }
        }
    }
}

// V: as G, with a list part.
page 94160 "LT FZT ListWithPart"
{
    PageType = List;
    SourceTable = "LT FZT Row";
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
            }
            part(Lines; "LT FZT Lines") { }
        }
    }

    var
        L: Codeunit "LT FZT Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;
    trigger OnAfterGetRecord() begin L.Add('gr' + Format(Rec."No.")); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.")); exit(true); end;
    trigger OnClosePage() begin L.Add('cl' + Format(Rec."No.")); end;
}

// D: as G, over database rows.
page 94161 "LT FZT ListDb"
{
    PageType = List;
    SourceTable = "LT FZT Row";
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
        L: Codeunit "LT FZT Log";
        PageRun: Integer;

    trigger OnAfterGetRecord() begin L.Own(PageRun, 'gr' + Format(Rec."No.")); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin L.Add('qc' + Format(Rec."No.")); exit(true); end;
    trigger OnClosePage() begin L.Add('cl' + Format(Rec."No.")); end;
}
