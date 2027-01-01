// Pages for "LT ORQ Tests": one page per trigger set, so that the row, the Editable call and the filter come from the test.

codeunit 79905 "LT ORQ Log"
{
    SingleInstance = true;

    var
        Expr: Text;
        At: Integer;
        Edit: Integer;
        Counting: Boolean;
        Reads: Integer;
        Lowest: Integer;
        Calls: Text;

    // NewAt = 0: no Rec.Get in OnOpenPage. NewEdit: 1 = CurrPage.Editable true, 2 = false, 0 = no call.
    procedure Reset(NewExpr: Text; NewAt: Integer; NewEdit: Integer)
    begin
        Expr := NewExpr;
        At := NewAt;
        Edit := NewEdit;
        Counting := false;
        Reads := 0;
        Lowest := 0;
        Calls := '';
    end;

    procedure GetExpr(): Text
    begin
        exit(Expr);
    end;

    procedure GetAt(): Integer
    begin
        exit(At);
    end;

    procedure GetEdit(): Integer
    begin
        exit(Edit);
    end;

    // Triggers count from the header control's OnValidate on.
    procedure Start()
    begin
        Counting := true;
    end;

    procedure Stop()
    begin
        Counting := false;
    end;

    procedure Trg(Kind: Text; No: Integer)
    begin
        if not Counting then
            exit;
        Calls += Kind + Format(No) + ';';
        if Kind <> 'R' then
            exit;
        Reads += 1;
        if (Lowest = 0) or (No < Lowest) then
            Lowest := No;
    end;

    procedure GetCalls(): Text
    begin
        exit(Calls);
    end;

    procedure GetReads(): Text
    begin
        exit(Format(Reads) + ' rows read, lowest ' + Format(Lowest));
    end;
}

page 79917 "LT ORQ None"
{
    PageType = List;
    SourceTable = "LT ORS Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(SelCtl; Sel)
            {
                trigger OnValidate()
                begin
                    Log.Start();
                    Rec.SetFilter(Batch, Log.GetExpr());
                    CurrPage.Update(false);
                end;
            }
            repeater(Lines)
            {
                field(NoCtl; Rec."No.") { }
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Log.GetAt() > 0 then
            Rec.Get(Log.GetAt());
        if Log.GetEdit() = 1 then
            CurrPage.Editable := true;
        if Log.GetEdit() = 2 then
            CurrPage.Editable := false;
    end;

    var
        Log: Codeunit "LT ORQ Log";
        Sel: Integer;
}

page 79918 "LT ORQ New"
{
    PageType = List;
    SourceTable = "LT ORS Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(SelCtl; Sel)
            {
                trigger OnValidate()
                begin
                    Log.Start();
                    Rec.SetFilter(Batch, Log.GetExpr());
                    CurrPage.Update(false);
                end;
            }
            repeater(Lines)
            {
                field(NoCtl; Rec."No.") { }
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Log.GetAt() > 0 then
            Rec.Get(Log.GetAt());
        if Log.GetEdit() = 1 then
            CurrPage.Editable := true;
        if Log.GetEdit() = 2 then
            CurrPage.Editable := false;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Trg('N', Rec."No.");
    end;

    var
        Log: Codeunit "LT ORQ Log";
        Sel: Integer;
}

page 79919 "LT ORQ NewGet"
{
    PageType = List;
    SourceTable = "LT ORS Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(SelCtl; Sel)
            {
                trigger OnValidate()
                begin
                    Log.Start();
                    Rec.SetFilter(Batch, Log.GetExpr());
                    CurrPage.Update(false);
                end;
            }
            repeater(Lines)
            {
                field(NoCtl; Rec."No.") { }
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Log.GetAt() > 0 then
            Rec.Get(Log.GetAt());
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Trg('N', Rec."No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Trg('R', Rec."No.");
    end;

    var
        Log: Codeunit "LT ORQ Log";
        Sel: Integer;
}

page 79920 "LT ORQ GetCurr"
{
    PageType = List;
    SourceTable = "LT ORS Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(SelCtl; Sel)
            {
                trigger OnValidate()
                begin
                    Log.Start();
                    Rec.SetFilter(Batch, Log.GetExpr());
                    CurrPage.Update(false);
                end;
            }
            repeater(Lines)
            {
                field(NoCtl; Rec."No.") { }
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Log.GetAt() > 0 then
            Rec.Get(Log.GetAt());
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Trg('R', Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Trg('C', Rec."No.");
    end;

    var
        Log: Codeunit "LT ORQ Log";
        Sel: Integer;
}

page 79921 "LT ORQ All"
{
    PageType = List;
    SourceTable = "LT ORS Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(SelCtl; Sel)
            {
                trigger OnValidate()
                begin
                    Log.Start();
                    Rec.SetFilter(Batch, Log.GetExpr());
                    CurrPage.Update(false);
                end;
            }
            repeater(Lines)
            {
                field(NoCtl; Rec."No.") { }
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Log.GetAt() > 0 then
            Rec.Get(Log.GetAt());
        if Log.GetEdit() = 2 then
            CurrPage.Editable := false;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Trg('N', Rec."No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Trg('R', Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Trg('C', Rec."No.");
    end;

    var
        Log: Codeunit "LT ORQ Log";
        Sel: Integer;
}

page 79922 "LT ORQ Get"
{
    PageType = List;
    SourceTable = "LT ORS Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(SelCtl; Sel)
            {
                trigger OnValidate()
                begin
                    Log.Start();
                    Rec.SetFilter(Batch, Log.GetExpr());
                    CurrPage.Update(false);
                end;
            }
            repeater(Lines)
            {
                field(NoCtl; Rec."No.") { }
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Log.GetAt() > 0 then
            Rec.Get(Log.GetAt());
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Trg('R', Rec."No.");
    end;

    var
        Log: Codeunit "LT ORQ Log";
        Sel: Integer;
}
