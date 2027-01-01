// Worksheet pages over the stored table "PGWF Row". Names: Agr = OnAfterGetRecord, Both = OnAfterGetRecord and
// OnAfterGetCurrRecord, None = no row trigger, Tree = ShowAsTree, Ind = IndentationColumn without ShowAsTree.
// The header field Zone refills the table.
page 94666 "PGWF Tree None"
{
    PageType = Worksheet;
    SourceTable = "PGWF Row";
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
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Fill) { trigger OnAction() begin Cfg.Refill(Rec); Upd(); end; }
            action(Nop) { trigger OnAction() begin Cfg.Add('M' + Format(Rec."Line No.")); end; }
        }
    }

    trigger OnOpenPage()
    begin
        Cfg.Open(Rec);
    end;

    var
        Cfg: Codeunit "PGWF Cfg";
        Zone: Text[80];
        Other: Text[80];

    local procedure Upd()
    begin
        case Cfg.Update() of
            1: CurrPage.Update(false);
            2: CurrPage.Update(true);
        end;
        Cfg.Add('E');
    end;
}

page 94669 "PGWF SF None"
{
    PageType = Worksheet;
    SourceTable = "PGWF Row";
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
            action(Idle) { trigger OnAction() begin end; }
        }
    }

    trigger OnOpenPage()
    begin
        Cfg.Open(Rec);
    end;

    var
        Cfg: Codeunit "PGWF Cfg";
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

page 94670 "PGWF SF Agr"
{
    PageType = Worksheet;
    SourceTable = "PGWF Row";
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
        Cfg: Codeunit "PGWF Cfg";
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

page 94688 "PGWF SF Both"
{
    PageType = Worksheet;
    SourceTable = "PGWF Row";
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

    trigger OnAfterGetCurrRecord()
    begin
        Cfg.AddCurr(Rec."Line No.", xRec."Line No.");
    end;

    var
        Cfg: Codeunit "PGWF Cfg";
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

page 94672 "PGWF SF Ind None"
{
    PageType = Worksheet;
    SourceTable = "PGWF Row";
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
                IndentationColumn = Rec.Indent;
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
        }
    }

    trigger OnOpenPage()
    begin
        Cfg.Open(Rec);
    end;

    var
        Cfg: Codeunit "PGWF Cfg";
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

page 94673 "PGWF SF Tree None"
{
    PageType = Worksheet;
    SourceTable = "PGWF Row";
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
                ShowAsTree = true;
                IndentationColumn = Rec.Indent;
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
        }
    }

    trigger OnOpenPage()
    begin
        Cfg.Open(Rec);
    end;

    var
        Cfg: Codeunit "PGWF Cfg";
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

page 94674 "PGWF SF Tree Agr"
{
    PageType = Worksheet;
    SourceTable = "PGWF Row";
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
                ShowAsTree = true;
                IndentationColumn = Rec.Indent;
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
        Cfg: Codeunit "PGWF Cfg";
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
