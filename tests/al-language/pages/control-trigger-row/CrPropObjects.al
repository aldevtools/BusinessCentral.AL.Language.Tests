// Fixtures of CrPropTests.al. Page names: L list, C card; E editable, N Editable = false; m ModifyAllowed = false;
// then I/X InsertAllowed yes/no and D/X DeleteAllowed yes/no. "May" pages keep ModifyAllowed at its default.
table 79000 "LT CR Prop Row"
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
        L: Codeunit "LT CR Prop Log";
    begin
        L.Add('TM' + Format("No.") + '=' + Status);
    end;
}

codeunit 79022 "LT CR Prop Log"
{
    SingleInstance = true;

    var
        T: Text;
        M: Text;
        Open_: Boolean;

    procedure Start(NewMode: Text)
    begin
        T := '';
        M := NewMode;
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

    procedure Closed()
    begin
        if GetLastErrorText() = '~' then
            Open_ := false
        else
            Add('RAISE ' + GetLastErrorText());
        ClearLastError();
    end;

    procedure Go(var Rec: Record "LT CR Prop Row")
    begin
        Add('t');
        Rec.Status := 'changed';
        if M = 'M' then
            Rec.Modify(true);
    end;

    procedure Fill(var Rec: Record "LT CR Prop Row")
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

    procedure Rows(var Row: Record "LT CR Prop Row")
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

page 79316 "LT CR LEmID"
{
    PageType = List;
    SourceTable = "LT CR Prop Row";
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

    var
        L: Codeunit "LT CR Prop Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CR Prop Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end;
}

page 79317 "LT CR LEmXD"
{
    PageType = List;
    SourceTable = "LT CR Prop Row";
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

    var
        L: Codeunit "LT CR Prop Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CR Prop Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end;
}

page 79318 "LT CR LEmIX"
{
    PageType = List;
    SourceTable = "LT CR Prop Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    DeleteAllowed = false;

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

    var
        L: Codeunit "LT CR Prop Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CR Prop Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end;
}

page 79319 "LT CR LEmXX"
{
    PageType = List;
    SourceTable = "LT CR Prop Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    InsertAllowed = false;
    DeleteAllowed = false;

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

    var
        L: Codeunit "LT CR Prop Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CR Prop Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end;
}

page 79320 "LT CR LNmID"
{
    PageType = List;
    SourceTable = "LT CR Prop Row";
    SourceTableTemporary = true;
    Editable = false;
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

    var
        L: Codeunit "LT CR Prop Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CR Prop Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end;
}

page 79321 "LT CR LNmXD"
{
    PageType = List;
    SourceTable = "LT CR Prop Row";
    SourceTableTemporary = true;
    Editable = false;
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

    var
        L: Codeunit "LT CR Prop Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CR Prop Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end;
}

page 79322 "LT CR LNmIX"
{
    PageType = List;
    SourceTable = "LT CR Prop Row";
    SourceTableTemporary = true;
    Editable = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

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

    var
        L: Codeunit "LT CR Prop Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CR Prop Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end;
}

page 79323 "LT CR LNmXX"
{
    PageType = List;
    SourceTable = "LT CR Prop Row";
    SourceTableTemporary = true;
    Editable = false;
    ModifyAllowed = false;
    InsertAllowed = false;
    DeleteAllowed = false;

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

    var
        L: Codeunit "LT CR Prop Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CR Prop Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end;
}

// The same as LNmXX over a source that is not temporary.
page 79324 "LT CR LNmXX Db"
{
    PageType = List;
    SourceTable = "LT CR Prop Row";
    Editable = false;
    ModifyAllowed = false;
    InsertAllowed = false;
    DeleteAllowed = false;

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

    var
        L: Codeunit "LT CR Prop Log";

    trigger OnClosePage() var T: Record "LT CR Prop Row"; begin L.Rows(T); end;
}

page 79325 "LT CR LNID May"
{
    PageType = List;
    SourceTable = "LT CR Prop Row";
    SourceTableTemporary = true;
    Editable = false;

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

    var
        L: Codeunit "LT CR Prop Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CR Prop Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end;
}

page 79326 "LT CR LNXX May"
{
    PageType = List;
    SourceTable = "LT CR Prop Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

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

    var
        L: Codeunit "LT CR Prop Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CR Prop Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end;
}

page 79327 "LT CR CNmID"
{
    PageType = Card;
    SourceTable = "LT CR Prop Row";
    SourceTableTemporary = true;
    Editable = false;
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

    var
        L: Codeunit "LT CR Prop Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CR Prop Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end;
}

page 79328 "LT CR CNmXD"
{
    PageType = Card;
    SourceTable = "LT CR Prop Row";
    SourceTableTemporary = true;
    Editable = false;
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

    var
        L: Codeunit "LT CR Prop Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CR Prop Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end;
}

page 79329 "LT CR CNmIX"
{
    PageType = Card;
    SourceTable = "LT CR Prop Row";
    SourceTableTemporary = true;
    Editable = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }

    var
        L: Codeunit "LT CR Prop Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CR Prop Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end;
}

page 79330 "LT CR CNmXX"
{
    PageType = Card;
    SourceTable = "LT CR Prop Row";
    SourceTableTemporary = true;
    Editable = false;
    ModifyAllowed = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }

    var
        L: Codeunit "LT CR Prop Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CR Prop Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end;
}

page 79331 "LT CR CNID May"
{
    PageType = Card;
    SourceTable = "LT CR Prop Row";
    SourceTableTemporary = true;
    Editable = false;

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }

    var
        L: Codeunit "LT CR Prop Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CR Prop Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end;
}

page 79332 "LT CR CEmID"
{
    PageType = Card;
    SourceTable = "LT CR Prop Row";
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

    var
        L: Codeunit "LT CR Prop Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CR Prop Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end;
}

page 79333 "LT CR CEmXD"
{
    PageType = Card;
    SourceTable = "LT CR Prop Row";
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

    var
        L: Codeunit "LT CR Prop Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CR Prop Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end;
}

page 79334 "LT CR CEmIX"
{
    PageType = Card;
    SourceTable = "LT CR Prop Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }

    var
        L: Codeunit "LT CR Prop Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CR Prop Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end;
}

page 79335 "LT CR CEmXX"
{
    PageType = Card;
    SourceTable = "LT CR Prop Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { }
            field(Status; Rec.Status) { }
            field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; }
        }
    }

    var
        L: Codeunit "LT CR Prop Log";

    trigger OnOpenPage() begin L.Fill(Rec); end;

    trigger OnClosePage() var T: Record "LT CR Prop Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end;
}
