// Pages for "LT ORB Tests": a header control filters with CurrPage.Update(false); the log records every row trigger.
// R / NR / RC / All = OnAfterGetRecord alone, with OnNewRecord, with OnAfterGetCurrRecord, all three. W = Worksheet on a
// temporary table, W/I = the same with InsertAllowed = false. LRCI/LAI/SRCI/SAI = List or Worksheet with InsertAllowed = false.

codeunit 79860 "LT ORB Log"
{
    SingleInstance = true;

    var
        Trace: Text;
        Expr: Text;
        Initial: Text;
        Pos: Integer;
        Edit: Integer;
        Kind: Text;
        FromNo: Integer;
        ToNo: Integer;
        Step: Integer;

    procedure Reset(NewPos: Integer; NewEdit: Integer; NewInitial: Text)
    begin
        Trace := '';
        Expr := '';
        Kind := '';
        Pos := NewPos;
        Edit := NewEdit;
        Initial := NewInitial;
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

    procedure GetEdit(): Integer
    begin
        exit(Edit);
    end;
}

page 79862 "LT ORB R"
{
    PageType = List;
    SourceTable = "LT ORS Row";

    layout
    {
        area(Content)
        {
            field(SelCtl; Sel)
            {
                trigger OnValidate()
                begin
                    Log.Add('V' + Format(Rec."No."));
                    Rec.SetFilter(Batch, Log.GetExpr());
                    CurrPage.Update(false);
                    Log.Add('v' + Format(Rec."No."));
                end;
            }
            repeater(Lines) { field(NoCtl; Rec."No.") { } }
        }
    }
    actions { area(Processing) { action(Look) { trigger OnAction() begin Log.Add('A' + Format(Rec."No.")); end; } } }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        if Log.GetInitial() <> '' then
            Rec.SetFilter(Batch, Log.GetInitial());
        if Log.GetPos() > 0 then
            Rec.Get(Log.GetPos());
    end;

    trigger OnAfterGetRecord() begin Log.Trg('R', Rec."No."); end;

    var
        Log: Codeunit "LT ORB Log";
        Sel: Integer;
}

page 79863 "LT ORB NR"
{
    PageType = List;
    SourceTable = "LT ORS Row";

    layout
    {
        area(Content)
        {
            field(SelCtl; Sel)
            {
                trigger OnValidate()
                begin
                    Log.Add('V' + Format(Rec."No."));
                    Rec.SetFilter(Batch, Log.GetExpr());
                    CurrPage.Update(false);
                    Log.Add('v' + Format(Rec."No."));
                end;
            }
            repeater(Lines) { field(NoCtl; Rec."No.") { } }
        }
    }
    actions { area(Processing) { action(Look) { trigger OnAction() begin Log.Add('A' + Format(Rec."No.")); end; } } }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        if Log.GetInitial() <> '' then
            Rec.SetFilter(Batch, Log.GetInitial());
        if Log.GetPos() > 0 then
            Rec.Get(Log.GetPos());
    end;

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Trg('N', Rec."No."); end;

    trigger OnAfterGetRecord() begin Log.Trg('R', Rec."No."); end;

    var
        Log: Codeunit "LT ORB Log";
        Sel: Integer;
}

page 79864 "LT ORB RC"
{
    PageType = List;
    SourceTable = "LT ORS Row";

    layout
    {
        area(Content)
        {
            field(SelCtl; Sel)
            {
                trigger OnValidate()
                begin
                    Log.Add('V' + Format(Rec."No."));
                    Rec.SetFilter(Batch, Log.GetExpr());
                    CurrPage.Update(false);
                    Log.Add('v' + Format(Rec."No."));
                end;
            }
            repeater(Lines) { field(NoCtl; Rec."No.") { } }
        }
    }
    actions { area(Processing) { action(Look) { trigger OnAction() begin Log.Add('A' + Format(Rec."No.")); end; } } }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        if Log.GetInitial() <> '' then
            Rec.SetFilter(Batch, Log.GetInitial());
        if Log.GetPos() > 0 then
            Rec.Get(Log.GetPos());
    end;

    trigger OnAfterGetRecord() begin Log.Trg('R', Rec."No."); end;

    trigger OnAfterGetCurrRecord() begin Log.Trg('C', Rec."No."); end;

    var
        Log: Codeunit "LT ORB Log";
        Sel: Integer;
}

page 79865 "LT ORB All"
{
    PageType = List;
    SourceTable = "LT ORS Row";

    layout
    {
        area(Content)
        {
            field(SelCtl; Sel)
            {
                trigger OnValidate()
                begin
                    Log.Add('V' + Format(Rec."No."));
                    Rec.SetFilter(Batch, Log.GetExpr());
                    CurrPage.Update(false);
                    Log.Add('v' + Format(Rec."No."));
                end;
            }
            repeater(Lines) { field(NoCtl; Rec."No.") { } }
        }
    }
    actions { area(Processing) { action(Look) { trigger OnAction() begin Log.Add('A' + Format(Rec."No.")); end; } } }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        if Log.GetInitial() <> '' then
            Rec.SetFilter(Batch, Log.GetInitial());
        if Log.GetPos() > 0 then
            Rec.Get(Log.GetPos());
    end;

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Trg('N', Rec."No."); end;

    trigger OnAfterGetRecord() begin Log.Trg('R', Rec."No."); end;

    trigger OnAfterGetCurrRecord() begin Log.Trg('C', Rec."No."); end;

    var
        Log: Codeunit "LT ORB Log";
        Sel: Integer;
}

page 79866 "LT ORB W"
{
    PageType = Worksheet;
    SourceTable = "LT ORS Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field(SelCtl; Sel)
            {
                trigger OnValidate()
                begin
                    Log.Add('V' + Format(Rec."No."));
                    Rec.SetFilter(Batch, Log.GetExpr());
                    CurrPage.Update(false);
                    Log.Add('v' + Format(Rec."No."));
                end;
            }
            repeater(Lines) { field(NoCtl; Rec."No.") { } }
        }
    }
    actions { area(Processing) { action(Look) { trigger OnAction() begin Log.Add('A' + Format(Rec."No.")); end; } } }

    trigger OnOpenPage()
    var
        Row: Record "LT ORS Row";
    begin
        Log.Add('O');
        Row.FindSet();
        repeat
            Rec := Row;
            Rec.Insert();
        until Row.Next() = 0;
        if Log.GetPos() > 0 then
            Rec.Get(Log.GetPos())
        else
            Rec.FindFirst();
        if Log.GetEdit() = 1 then
            CurrPage.Editable := true;
        if Log.GetEdit() = 2 then
            CurrPage.Editable := false;
    end;

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Trg('N', Rec."No."); end;

    trigger OnAfterGetRecord() begin Log.Trg('R', Rec."No."); end;

    trigger OnAfterGetCurrRecord() begin Log.Trg('C', Rec."No."); end;

    var
        Log: Codeunit "LT ORB Log";
        Sel: Integer;
}

page 79867 "LT ORB WI"
{
    PageType = Worksheet;
    SourceTable = "LT ORS Row";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            field(SelCtl; Sel)
            {
                trigger OnValidate()
                begin
                    Log.Add('V' + Format(Rec."No."));
                    Rec.SetFilter(Batch, Log.GetExpr());
                    CurrPage.Update(false);
                    Log.Add('v' + Format(Rec."No."));
                end;
            }
            repeater(Lines) { field(NoCtl; Rec."No.") { } }
        }
    }
    actions { area(Processing) { action(Look) { trigger OnAction() begin Log.Add('A' + Format(Rec."No.")); end; } } }

    trigger OnOpenPage()
    var
        Row: Record "LT ORS Row";
    begin
        Log.Add('O');
        Row.FindSet();
        repeat
            Rec := Row;
            Rec.Insert();
        until Row.Next() = 0;
        if Log.GetPos() > 0 then
            Rec.Get(Log.GetPos())
        else
            Rec.FindFirst();
    end;

    trigger OnAfterGetRecord() begin Log.Trg('R', Rec."No."); end;

    var
        Log: Codeunit "LT ORB Log";
        Sel: Integer;
}

page 79868 "LT ORB LRCI"
{
    PageType = List;
    SourceTable = "LT ORS Row";
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            field(SelCtl; Sel)
            {
                trigger OnValidate()
                begin
                    Log.Add('V' + Format(Rec."No."));
                    Rec.SetFilter(Batch, Log.GetExpr());
                    CurrPage.Update(false);
                    Log.Add('v' + Format(Rec."No."));
                end;
            }
            repeater(Lines) { field(NoCtl; Rec."No.") { } }
        }
    }
    actions { area(Processing) { action(Look) { trigger OnAction() begin Log.Add('A' + Format(Rec."No.")); end; } } }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        if Log.GetPos() > 0 then
            Rec.Get(Log.GetPos());
        if Log.GetEdit() = 1 then
            CurrPage.Editable := true;
    end;

    trigger OnAfterGetRecord() begin Log.Trg('R', Rec."No."); end;

    trigger OnAfterGetCurrRecord() begin Log.Trg('C', Rec."No."); end;

    var
        Log: Codeunit "LT ORB Log";
        Sel: Integer;
}

page 79869 "LT ORB LAI"
{
    PageType = List;
    SourceTable = "LT ORS Row";
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            field(SelCtl; Sel)
            {
                trigger OnValidate()
                begin
                    Log.Add('V' + Format(Rec."No."));
                    Rec.SetFilter(Batch, Log.GetExpr());
                    CurrPage.Update(false);
                    Log.Add('v' + Format(Rec."No."));
                end;
            }
            repeater(Lines) { field(NoCtl; Rec."No.") { } }
        }
    }
    actions { area(Processing) { action(Look) { trigger OnAction() begin Log.Add('A' + Format(Rec."No.")); end; } } }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        if Log.GetPos() > 0 then
            Rec.Get(Log.GetPos());
        if Log.GetEdit() = 1 then
            CurrPage.Editable := true;
    end;

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Trg('N', Rec."No."); end;

    trigger OnAfterGetRecord() begin Log.Trg('R', Rec."No."); end;

    trigger OnAfterGetCurrRecord() begin Log.Trg('C', Rec."No."); end;

    var
        Log: Codeunit "LT ORB Log";
        Sel: Integer;
}

page 79870 "LT ORB SRCI"
{
    PageType = Worksheet;
    SourceTable = "LT ORS Row";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            field(SelCtl; Sel)
            {
                trigger OnValidate()
                begin
                    Log.Add('V' + Format(Rec."No."));
                    Rec.SetFilter(Batch, Log.GetExpr());
                    CurrPage.Update(false);
                    Log.Add('v' + Format(Rec."No."));
                end;
            }
            repeater(Lines) { field(NoCtl; Rec."No.") { } }
        }
    }
    actions { area(Processing) { action(Look) { trigger OnAction() begin Log.Add('A' + Format(Rec."No.")); end; } } }

    trigger OnOpenPage()
    var
        Row: Record "LT ORS Row";
    begin
        Log.Add('O');
        Row.FindSet();
        repeat
            Rec := Row;
            Rec.Insert();
        until Row.Next() = 0;
        if Log.GetPos() > 0 then
            Rec.Get(Log.GetPos())
        else
            Rec.FindFirst();
        if Log.GetEdit() = 1 then
            CurrPage.Editable := true;
    end;

    trigger OnAfterGetRecord() begin Log.Trg('R', Rec."No."); end;

    trigger OnAfterGetCurrRecord() begin Log.Trg('C', Rec."No."); end;

    var
        Log: Codeunit "LT ORB Log";
        Sel: Integer;
}

page 79871 "LT ORB SAI"
{
    PageType = Worksheet;
    SourceTable = "LT ORS Row";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            field(SelCtl; Sel)
            {
                trigger OnValidate()
                begin
                    Log.Add('V' + Format(Rec."No."));
                    Rec.SetFilter(Batch, Log.GetExpr());
                    CurrPage.Update(false);
                    Log.Add('v' + Format(Rec."No."));
                end;
            }
            repeater(Lines) { field(NoCtl; Rec."No.") { } }
        }
    }
    actions { area(Processing) { action(Look) { trigger OnAction() begin Log.Add('A' + Format(Rec."No.")); end; } } }

    trigger OnOpenPage()
    var
        Row: Record "LT ORS Row";
    begin
        Log.Add('O');
        Row.FindSet();
        repeat
            Rec := Row;
            Rec.Insert();
        until Row.Next() = 0;
        if Log.GetPos() > 0 then
            Rec.Get(Log.GetPos())
        else
            Rec.FindFirst();
        if Log.GetEdit() = 1 then
            CurrPage.Editable := true;
    end;

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Trg('N', Rec."No."); end;

    trigger OnAfterGetRecord() begin Log.Trg('R', Rec."No."); end;

    trigger OnAfterGetCurrRecord() begin Log.Trg('C', Rec."No."); end;

    var
        Log: Codeunit "LT ORB Log";
        Sel: Integer;
}
