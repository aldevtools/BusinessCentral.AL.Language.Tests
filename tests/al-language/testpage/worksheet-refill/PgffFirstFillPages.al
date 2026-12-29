// Worksheet pages over the stored table "PGFF Row" that fill their own rows. Names: Agr = OnAfterGetRecord, None = no row
// trigger, Tree = ShowAsTree with OnAfterGetRecord, Var = a page variable set per row. The header field Zone refills the table.
page 64313 "PGFF Agr"
{
    PageType = Worksheet;
    SourceTable = "PGFF Row";
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Zone; Zone) { trigger OnValidate() begin Refill(); end; }
            field(Other; Other) { }
            repeater(Lines)
            {
                Editable = false;
                field(LineNo; Rec."Line No.") { }
                field(Qty; Rec.Qty) { }
            }
        }
    }
    actions
    {
        area(Processing) { action(Fill) { trigger OnAction() begin Refill(); end; } }
    }

    trigger OnOpenPage()
    begin
        Cfg.Open(Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Cfg.Add('R' + Format(Rec."Line No."));
    end;

    var
        Cfg: Codeunit "PGFF Cfg";
        Zone: Text[80];
        Other: Text[80];

    local procedure Refill()
    begin
        Cfg.Refill(Rec);
        case Cfg.Update() of
            1: CurrPage.Update(false);
            2: CurrPage.Update(true);
        end;
        Cfg.Add('E');
    end;
}

page 64319 "PGFF None"
{
    PageType = Worksheet;
    SourceTable = "PGFF Row";
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Zone; Zone) { trigger OnValidate() begin Refill(); end; }
            field(Other; Other) { }
            repeater(Lines)
            {
                Editable = false;
                field(LineNo; Rec."Line No.") { }
                field(Qty; Rec.Qty) { }
            }
        }
    }
    actions
    {
        area(Processing) { action(Fill) { trigger OnAction() begin Refill(); end; } }
    }

    trigger OnOpenPage()
    begin
        Cfg.Open(Rec);
    end;

    var
        Cfg: Codeunit "PGFF Cfg";
        Zone: Text[80];
        Other: Text[80];

    local procedure Refill()
    begin
        Cfg.Refill(Rec);
        case Cfg.Update() of
            1: CurrPage.Update(false);
            2: CurrPage.Update(true);
        end;
        Cfg.Add('E');
    end;
}

page 64320 "PGFF Tree"
{
    PageType = Worksheet;
    SourceTable = "PGFF Row";
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Zone; Zone) { trigger OnValidate() begin Refill(); end; }
            field(Other; Other) { }
            repeater(Lines)
            {
                Editable = false;
                ShowAsTree = true;
                IndentationColumn = Rec.Indent;
                field(LineNo; Rec."Line No.") { }
                field(Qty; Rec.Qty) { }
            }
        }
    }
    actions
    {
        area(Processing) { action(Fill) { trigger OnAction() begin Refill(); end; } }
    }

    trigger OnOpenPage()
    begin
        Cfg.Open(Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Cfg.Add('R' + Format(Rec."Line No."));
    end;

    var
        Cfg: Codeunit "PGFF Cfg";
        Zone: Text[80];
        Other: Text[80];

    local procedure Refill()
    begin
        Cfg.Refill(Rec);
        case Cfg.Update() of
            1: CurrPage.Update(false);
            2: CurrPage.Update(true);
        end;
        Cfg.Add('E');
    end;
}

page 64321 "PGFF Flat Var"
{
    PageType = Worksheet;
    SourceTable = "PGFF Row";
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Zone; Zone) { trigger OnValidate() begin Cfg.Refill(Rec); Upd(); end; }
            field(Other; Other) { }
            repeater(Lines)
            {
                Editable = false;
                field(LineNo; Rec."Line No.") { }
                field(Qty; Rec.Qty) { }
                field(Shown; Shown) { }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Fill) { trigger OnAction() begin Cfg.Refill(Rec); Upd(); end; }
            action(Nop) { trigger OnAction() begin Cfg.Add('M' + Format(Rec."Line No.") + '/' + Format(Shown)); end; }
        }
    }

    trigger OnOpenPage()
    begin
        Cfg.Open(Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Cfg.Add('R' + Format(Rec."Line No."));
        Rec.CalcFields(Qty);
        Shown := Rec."Line No." * 100 + Rec.Qty;
    end;

    var
        Cfg: Codeunit "PGFF Cfg";
        Zone: Text[80];
        Other: Text[80];
        Shown: Integer;

    local procedure Upd()
    begin
        case Cfg.Update() of
            1: CurrPage.Update(false);
            2: CurrPage.Update(true);
        end;
        Cfg.Add('E');
    end;
}

page 64322 "PGFF Tree Var"
{
    PageType = Worksheet;
    SourceTable = "PGFF Row";
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Zone; Zone) { trigger OnValidate() begin Cfg.Refill(Rec); Upd(); end; }
            field(Other; Other) { }
            repeater(Lines)
            {
                Editable = false;
                ShowAsTree = true;
                IndentationColumn = Rec.Indent;
                field(LineNo; Rec."Line No.") { }
                field(Qty; Rec.Qty) { }
                field(Shown; Shown) { }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Fill) { trigger OnAction() begin Cfg.Refill(Rec); Upd(); end; }
            action(Nop) { trigger OnAction() begin Cfg.Add('M' + Format(Rec."Line No.") + '/' + Format(Shown)); end; }
        }
    }

    trigger OnOpenPage()
    begin
        Cfg.Open(Rec);
    end;

    trigger OnAfterGetRecord()
    begin
        Cfg.Add('R' + Format(Rec."Line No."));
        Rec.CalcFields(Qty);
        Shown := Rec."Line No." * 100 + Rec.Qty;
    end;

    var
        Cfg: Codeunit "PGFF Cfg";
        Zone: Text[80];
        Other: Text[80];
        Shown: Integer;

    local procedure Upd()
    begin
        case Cfg.Update() of
            1: CurrPage.Update(false);
            2: CurrPage.Update(true);
        end;
        Cfg.Add('E');
    end;
}
