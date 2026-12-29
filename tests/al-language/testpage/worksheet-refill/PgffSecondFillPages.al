// Worksheet pages over the stored table "PGFF Row" for the second-fill tests: no row trigger, OnAfterGetRecord only,
// and ShowAsTree without row trigger. The header field Zone refills the table.
page 64300 "PGFF SF None"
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
        area(Processing)
        {
            action(Read) { trigger OnAction() begin Cfg.Add('M' + Format(Rec."Line No.") + '/' + Format(Rec.Indent)); end; }
            action(Move) { trigger OnAction() begin if Rec.Next() <> 0 then; Cfg.Add('A' + Format(Rec."Line No.")); end; }
            action(Change) { trigger OnAction() begin Cfg.Add('Y' + Format(Rec."Line No.")); Rec.Indent += 5; Rec.Modify(); end; }
        }
    }

    trigger OnOpenPage()
    begin
        Cfg.Open(Rec);
    end;

    var
        Cfg: Codeunit "PGFF Cfg";
        Zone: Text[80];

    local procedure Upd()
    begin
        case Cfg.Update() of
            1: CurrPage.Update(false);
            2: CurrPage.Update(true);
        end;
        Cfg.Add('E');
    end;
}

page 64301 "PGFF SF Agr"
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
            repeater(Lines)
            {
                Editable = false;
                field(LineNo; Rec."Line No.") { }
                field(Qty; Rec.Qty) { }
            }
        }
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

    local procedure Upd()
    begin
        case Cfg.Update() of
            1: CurrPage.Update(false);
            2: CurrPage.Update(true);
        end;
        Cfg.Add('E');
    end;
}

page 64302 "PGFF SF Tree None"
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
            repeater(Lines)
            {
                IndentationColumn = Rec.Indent;
                ShowAsTree = true;
                Editable = false;
                field(LineNo; Rec."Line No.") { }
                field(Qty; Rec.Qty) { }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Cfg.Open(Rec);
    end;

    var
        Cfg: Codeunit "PGFF Cfg";
        Zone: Text[80];

    local procedure Upd()
    begin
        case Cfg.Update() of
            1: CurrPage.Update(false);
            2: CurrPage.Update(true);
        end;
        Cfg.Add('E');
    end;
}
