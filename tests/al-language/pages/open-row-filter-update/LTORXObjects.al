// Fixtures of "LT ORX Tests" (79840): a header control filters the page's own rows and calls CurrPage.Update(false).
// The pages differ in PageType, temporary source, InsertAllowed and OnAfterGetCurrRecord. The log is that test
// codeunit's own. `R4-7` = OnAfterGetRecord of the rows 4 to 7 in turn.

table 79850 "LT ORX Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { DataClassification = SystemMetadata; }
        field(2; Batch; Integer) { DataClassification = SystemMetadata; }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 79841 "LT ORX Log"
{
    SingleInstance = true;

    var
        Trace: Text;
        Expr: Text;
        Initial: Text;
        Pos: Integer;
        Kind: Text;
        FromNo: Integer;
        ToNo: Integer;
        Step: Integer;
        InsertNo: Integer;
        InsertBatch: Integer;

    // The rows of one test: 1..Count, plus row 9999 when asked. No. and Batch hold the same number.
    procedure Start(Count: Integer; With9999: Boolean; NewPos: Integer; NewInitial: Text)
    var
        Row: Record "LT ORX Row";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to Count do
            Put(I);
        if With9999 then
            Put(9999);
        Commit();
        Trace := '';
        Expr := '';
        Kind := '';
        Pos := NewPos;
        Initial := NewInitial;
    end;

    local procedure Put(I: Integer)
    var
        Row: Record "LT ORX Row";
    begin
        Row."No." := I;
        Row.Batch := I;
        Row.Insert();
    end;

    // The rows of "LT ORX ListInsert": 11..10+ViewCount with Batch 1, then 101..160 with Batch 2. NewInsertNo = the row
    // the filter's OnValidate inserts (0 = none), with NewInsertBatch.
    procedure StartSplit(ViewCount: Integer; NewInsertNo: Integer; NewInsertBatch: Integer)
    var
        Row: Record "LT ORX Row";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 11 to 10 + ViewCount do
            PutBatch(I, 1);
        for I := 101 to 160 do
            PutBatch(I, 2);
        Commit();
        Trace := '';
        Kind := '';
        InsertNo := NewInsertNo;
        InsertBatch := NewInsertBatch;
    end;

    procedure InsertNew()
    begin
        if InsertNo <> 0 then
            PutBatch(InsertNo, InsertBatch);
    end;

    local procedure PutBatch(No: Integer; Batch: Integer)
    var
        Row: Record "LT ORX Row";
    begin
        Row."No." := No;
        Row.Batch := Batch;
        Row.Insert();
    end;

    // Runs of consecutive rows of OnAfterGetRecord are written as R3-9.
    procedure Trg(K: Text; No: Integer)
    begin
        if (K = 'R') and (Kind = K) then
            if ((Step = 0) and (Abs(No - ToNo) = 1)) or ((Step <> 0) and (No = ToNo + Step)) then begin
                Step := No - ToNo;
                ToNo := No;
                exit;
            end;
        Flush();
        Kind := K;
        FromNo := No;
        ToNo := No;
        Step := 0;
    end;

    local procedure Flush()
    begin
        if Kind = '' then
            exit;
        Trace += Kind + Format(FromNo);
        if ToNo <> FromNo then
            Trace += '-' + Format(ToNo);
        Trace += ';';
        Kind := '';
    end;

    procedure Add(T: Text)
    begin
        Flush();
        Trace += T + ';';
    end;

    procedure Get(): Text
    begin
        Flush();
        exit(Trace);
    end;

    procedure SetExpr(T: Text)
    begin
        Expr := T;
    end;

    procedure GetExpr(): Text
    begin
        exit(Expr);
    end;

    procedure GetInitial(): Text
    begin
        exit(Initial);
    end;

    procedure GetPos(): Integer
    begin
        exit(Pos);
    end;
}

page 79850 "LT ORX List"
{
    PageType = List;
    SourceTable = "LT ORX Row";

    layout
    {
        area(Content)
        {
            field(SelCtl; Sel)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('V' + Format(Rec."No."));
                    Rec.SetFilter(Batch, Log.GetExpr());
                    CurrPage.Update(false);
                    Log.Add('v' + Format(Rec."No."));
                end;
            }
            repeater(Lines)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A' + Format(Rec."No.") + '[' + ConvertStr(Rec.GetFilter(Batch), '|', '/') + ']');
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        if Log.GetInitial() <> '' then
            Rec.SetFilter(Batch, Log.GetInitial());
        if Log.GetPos() > 0 then
            Rec.Get(Log.GetPos());
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Trg('R', Rec."No.");
    end;

    var
        Log: Codeunit "LT ORX Log";
        Sel: Integer;
}

page 79851 "LT ORX ListNoIns"
{
    PageType = List;
    SourceTable = "LT ORX Row";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            field(SelCtl; Sel)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('V' + Format(Rec."No."));
                    Rec.SetFilter(Batch, Log.GetExpr());
                    CurrPage.Update(false);
                    Log.Add('v' + Format(Rec."No."));
                end;
            }
            repeater(Lines)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A' + Format(Rec."No.") + '[' + ConvertStr(Rec.GetFilter(Batch), '|', '/') + ']');
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Row: Record "LT ORX Row";
    begin
        Log.Add('O');
        Row.FindSet();
        repeat
            Rec := Row;
            Rec.Insert();
        until Row.Next() = 0;
        Rec.FindFirst();
        if Log.GetInitial() <> '' then
            Rec.SetFilter(Batch, Log.GetInitial());
        if Log.GetPos() > 0 then
            Rec.Get(Log.GetPos());
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Trg('R', Rec."No.");
    end;

    var
        Log: Codeunit "LT ORX Log";
        Sel: Integer;
}

page 79852 "LT ORX SheetNoIns"
{
    PageType = Worksheet;
    SourceTable = "LT ORX Row";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            field(SelCtl; Sel)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('V' + Format(Rec."No."));
                    Rec.SetFilter(Batch, Log.GetExpr());
                    CurrPage.Update(false);
                    Log.Add('v' + Format(Rec."No."));
                end;
            }
            repeater(Lines)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A' + Format(Rec."No.") + '[' + ConvertStr(Rec.GetFilter(Batch), '|', '/') + ']');
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Row: Record "LT ORX Row";
    begin
        Log.Add('O');
        Row.FindSet();
        repeat
            Rec := Row;
            Rec.Insert();
        until Row.Next() = 0;
        Rec.FindFirst();
        if Log.GetInitial() <> '' then
            Rec.SetFilter(Batch, Log.GetInitial());
        if Log.GetPos() > 0 then
            Rec.Get(Log.GetPos());
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Trg('R', Rec."No.");
    end;

    var
        Log: Codeunit "LT ORX Log";
        Sel: Integer;
}

page 79853 "LT ORX Sheet"
{
    PageType = Worksheet;
    SourceTable = "LT ORX Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field(SelCtl; Sel)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('V' + Format(Rec."No."));
                    Rec.SetFilter(Batch, Log.GetExpr());
                    CurrPage.Update(false);
                    Log.Add('v' + Format(Rec."No."));
                end;
            }
            repeater(Lines)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A' + Format(Rec."No.") + '[' + ConvertStr(Rec.GetFilter(Batch), '|', '/') + ']');
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Row: Record "LT ORX Row";
    begin
        Log.Add('O');
        Row.FindSet();
        repeat
            Rec := Row;
            Rec.Insert();
        until Row.Next() = 0;
        Rec.FindFirst();
        if Log.GetInitial() <> '' then
            Rec.SetFilter(Batch, Log.GetInitial());
        if Log.GetPos() > 0 then
            Rec.Get(Log.GetPos());
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Trg('R', Rec."No.");
    end;

    var
        Log: Codeunit "LT ORX Log";
        Sel: Integer;
}

page 79854 "LT ORX SheetCurr"
{
    PageType = Worksheet;
    SourceTable = "LT ORX Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field(SelCtl; Sel)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('V' + Format(Rec."No."));
                    Rec.SetFilter(Batch, Log.GetExpr());
                    CurrPage.Update(false);
                    Log.Add('v' + Format(Rec."No."));
                end;
            }
            repeater(Lines)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A' + Format(Rec."No.") + '[' + ConvertStr(Rec.GetFilter(Batch), '|', '/') + ']');
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Row: Record "LT ORX Row";
    begin
        Log.Add('O');
        Row.FindSet();
        repeat
            Rec := Row;
            Rec.Insert();
        until Row.Next() = 0;
        Rec.FindFirst();
        if Log.GetInitial() <> '' then
            Rec.SetFilter(Batch, Log.GetInitial());
        if Log.GetPos() > 0 then
            Rec.Get(Log.GetPos());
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
        Log: Codeunit "LT ORX Log";
        Sel: Integer;
}

// Opened on the rows with Batch 1; the header control may insert one row and then removes that filter.
page 79855 "LT ORX ListInsert"
{
    PageType = List;
    SourceTable = "LT ORX Row";

    layout
    {
        area(Content)
        {
            field(SelCtl; Sel)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('V' + Format(Rec."No."));
                    Log.InsertNew();
                    Rec.SetRange(Batch);
                    CurrPage.Update(false);
                    Log.Add('v' + Format(Rec."No."));
                end;
            }
            repeater(Lines)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A' + Format(Rec."No."));
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        Rec.SetRange(Batch, 1);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Trg('R', Rec."No.");
    end;

    var
        Log: Codeunit "LT ORX Log";
        Sel: Integer;
}

page 79856 "LT ORX ListNew"
{
    PageType = List;
    SourceTable = "LT ORX Row";

    layout
    {
        area(Content)
        {
            field(SelCtl; Sel)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Log.Add('V' + Format(Rec."No."));
                    Rec.SetFilter(Batch, Log.GetExpr());
                    CurrPage.Update(false);
                    Log.Add('v' + Format(Rec."No."));
                end;
            }
            repeater(Lines)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Look)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('A' + Format(Rec."No.") + '[' + ConvertStr(Rec.GetFilter(Batch), '|', '/') + ']');
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        if Log.GetInitial() <> '' then
            Rec.SetFilter(Batch, Log.GetInitial());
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
        Log: Codeunit "LT ORX Log";
        Sel: Integer;
}
