// Pages of PgwmRefillRuleTests.al. Flat = no IndentationColumn, Ind = IndentationColumn, Tree = ShowAsTree.
// None = no row trigger, Agr = OnAfterGetRecord, Both = OnAfterGetRecord and OnAfterGetCurrRecord.
page 93025"PGWM Flat None"
{
    PageType = Worksheet;
    SourceTable = "PGWM Row";
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Zone; Zone) { trigger OnValidate() begin Cfg.Refill(Rec); Post(); end; }
            field(Other; Other) { trigger OnValidate() begin Cfg.Add('Z'); end; }
            repeater(Lines) { Editable = false; field(LineNo; Rec."Line No.") { } field(Qty; Rec.Qty) { } }
        }
    }
    actions
    {
        area(Processing)
        {
            action(AR) { trigger OnAction() begin Cfg.Add('M' + Format(Rec."Line No.")); end; }
            action(AG) { trigger OnAction() begin Rec.SetRange("Line No.", 102, 103); Cfg.Add('G' + Format(Rec."Line No.")); end; }
            action(AK) { trigger OnAction() begin Rec.SetCurrentKey(Sort); Cfg.Add('K' + Format(Rec."Line No.")); end; }
            action(AM) { trigger OnAction() begin Cfg.MarkTwo(Rec); end; }
            action(AY) { trigger OnAction() begin Rec.Qty += 50; Rec.Modify(false); Cfg.Add('Y' + Format(Rec."Line No.")); end; }
        }
    }

    trigger OnOpenPage() begin Cfg.Open(Rec); end;

    var
        Cfg: Codeunit "PGWM Cfg";
        Zone: Text[80];
        Other: Text[80];

    local procedure Post()
    begin
        if Cfg.Has('S') then
            CurrPage.SaveRecord();
        case Cfg.Update() of
            1:
                CurrPage.Update(false);
            2:
                CurrPage.Update(true);
        end;
        Cfg.Add('E');
    end;
}

page 93026"PGWM Flat Agr"
{
    PageType = Worksheet;
    SourceTable = "PGWM Row";
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Zone; Zone) { trigger OnValidate() begin Cfg.Refill(Rec); Post(); end; }
            field(Other; Other) { trigger OnValidate() begin Cfg.Add('Z'); end; }
            repeater(Lines) { Editable = false; field(LineNo; Rec."Line No.") { } field(Qty; Rec.Qty) { } }
        }
    }
    actions
    {
        area(Processing)
        {
            action(AR) { trigger OnAction() begin Cfg.Add('M' + Format(Rec."Line No.")); end; }
            action(AG) { trigger OnAction() begin Rec.SetRange("Line No.", 102, 103); Cfg.Add('G' + Format(Rec."Line No.")); end; }
            action(AK) { trigger OnAction() begin Rec.SetCurrentKey(Sort); Cfg.Add('K' + Format(Rec."Line No.")); end; }
            action(AD) { trigger OnAction() begin Rec.Ascending(false); Cfg.Add('D' + Format(Rec."Line No.")); end; }
            action(AM) { trigger OnAction() begin Cfg.MarkTwo(Rec); end; }
            action(AY) { trigger OnAction() begin Rec.Qty += 50; Rec.Modify(false); Cfg.Add('Y' + Format(Rec."Line No.")); end; }
        }
    }

    trigger OnOpenPage() begin Cfg.Open(Rec); end;
    trigger OnAfterGetRecord() begin Cfg.Add('R' + Format(Rec."Line No.")); end;

    var
        Cfg: Codeunit "PGWM Cfg";
        Zone: Text[80];
        Other: Text[80];

    local procedure Post()
    begin
        if Cfg.Has('S') then
            CurrPage.SaveRecord();
        case Cfg.Update() of
            1:
                CurrPage.Update(false);
            2:
                CurrPage.Update(true);
        end;
        Cfg.Add('E');
    end;
}

page 93027"PGWM Flat Both"
{
    PageType = Worksheet;
    SourceTable = "PGWM Row";
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Zone; Zone) { trigger OnValidate() begin Cfg.Refill(Rec); Post(); end; }
            repeater(Lines) { Editable = false; field(LineNo; Rec."Line No.") { } field(Qty; Rec.Qty) { } }
        }
    }
    actions
    {
        area(Processing)
        {
            action(AR) { trigger OnAction() begin Cfg.Add('M' + Format(Rec."Line No.")); end; }
            action(AG) { trigger OnAction() begin Rec.SetRange("Line No.", 102, 103); Cfg.Add('G' + Format(Rec."Line No.")); end; }
        }
    }

    trigger OnOpenPage() begin Cfg.Open(Rec); end;
    trigger OnAfterGetRecord() begin Cfg.Add('R' + Format(Rec."Line No.")); end;
    trigger OnAfterGetCurrRecord() begin Cfg.Add('C' + Format(Rec."Line No.")); end;

    var
        Cfg: Codeunit "PGWM Cfg";
        Zone: Text[80];

    local procedure Post()
    begin
        if Cfg.Has('S') then
            CurrPage.SaveRecord();
        case Cfg.Update() of
            1:
                CurrPage.Update(false);
            2:
                CurrPage.Update(true);
        end;
        Cfg.Add('E');
    end;
}

page 93028"PGWM Ind None"
{
    PageType = Worksheet;
    SourceTable = "PGWM Row";
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Zone; Zone) { trigger OnValidate() begin Cfg.Refill(Rec); Post(); end; }
            repeater(Lines) { IndentationColumn = Rec.Indent; Editable = false; field(LineNo; Rec."Line No.") { } field(Qty; Rec.Qty) { } }
        }
    }
    actions
    {
        area(Processing)
        {
            action(AR) { trigger OnAction() begin Cfg.Add('M' + Format(Rec."Line No.")); end; }
            action(AG) { trigger OnAction() begin Rec.SetRange("Line No.", 102, 103); Cfg.Add('G' + Format(Rec."Line No.")); end; }
            action(AM) { trigger OnAction() begin Cfg.MarkTwo(Rec); end; }
        }
    }

    trigger OnOpenPage() begin Cfg.Open(Rec); end;

    var
        Cfg: Codeunit "PGWM Cfg";
        Zone: Text[80];

    local procedure Post()
    begin
        if Cfg.Has('S') then
            CurrPage.SaveRecord();
        case Cfg.Update() of
            1:
                CurrPage.Update(false);
            2:
                CurrPage.Update(true);
        end;
        Cfg.Add('E');
    end;
}

page 93029"PGWM Ind Agr"
{
    PageType = Worksheet;
    SourceTable = "PGWM Row";
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Zone; Zone) { trigger OnValidate() begin Cfg.Refill(Rec); Post(); end; }
            field(Other; Other) { trigger OnValidate() begin Cfg.Add('Z'); end; }
            repeater(Lines) { IndentationColumn = Rec.Indent; Editable = false; field(LineNo; Rec."Line No.") { } field(Qty; Rec.Qty) { } }
        }
    }
    actions
    {
        area(Processing)
        {
            action(AR) { trigger OnAction() begin Cfg.Add('M' + Format(Rec."Line No.")); end; }
            action(AG) { trigger OnAction() begin Rec.SetRange("Line No.", 102, 103); Cfg.Add('G' + Format(Rec."Line No.")); end; }
            action(AM) { trigger OnAction() begin Cfg.MarkTwo(Rec); end; }
        }
    }

    trigger OnOpenPage() begin Cfg.Open(Rec); end;
    trigger OnAfterGetRecord() begin Cfg.Add('R' + Format(Rec."Line No.")); end;

    var
        Cfg: Codeunit "PGWM Cfg";
        Zone: Text[80];
        Other: Text[80];

    local procedure Post()
    begin
        if Cfg.Has('S') then
            CurrPage.SaveRecord();
        case Cfg.Update() of
            1:
                CurrPage.Update(false);
            2:
                CurrPage.Update(true);
        end;
        Cfg.Add('E');
    end;
}

page 93030"PGWM Tree None"
{
    PageType = Worksheet;
    SourceTable = "PGWM Row";
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Zone; Zone) { trigger OnValidate() begin Cfg.Refill(Rec); Post(); end; }
            repeater(Lines) { ShowAsTree = true; IndentationColumn = Rec.Indent; Editable = false; field(LineNo; Rec."Line No.") { } field(Qty; Rec.Qty) { } }
        }
    }
    actions
    {
        area(Processing)
        {
            action(AR) { trigger OnAction() begin Cfg.Add('M' + Format(Rec."Line No.")); end; }
            action(AM) { trigger OnAction() begin Cfg.MarkTwo(Rec); end; }
        }
    }

    trigger OnOpenPage() begin Cfg.Open(Rec); end;

    var
        Cfg: Codeunit "PGWM Cfg";
        Zone: Text[80];

    local procedure Post()
    begin
        if Cfg.Has('S') then
            CurrPage.SaveRecord();
        case Cfg.Update() of
            1:
                CurrPage.Update(false);
            2:
                CurrPage.Update(true);
        end;
        Cfg.Add('E');
    end;
}

page 93031"PGWM Tree Agr"
{
    PageType = Worksheet;
    SourceTable = "PGWM Row";
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Zone; Zone) { trigger OnValidate() begin Cfg.Refill(Rec); Post(); end; }
            field(Other; Other) { trigger OnValidate() begin Cfg.Add('Z'); end; }
            repeater(Lines) { ShowAsTree = true; IndentationColumn = Rec.Indent; Editable = false; field(LineNo; Rec."Line No.") { } field(Qty; Rec.Qty) { } }
        }
    }
    actions
    {
        area(Processing)
        {
            action(AR) { trigger OnAction() begin Cfg.Add('M' + Format(Rec."Line No.")); end; }
            action(AG) { trigger OnAction() begin Rec.SetRange("Line No.", 102, 103); Cfg.Add('G' + Format(Rec."Line No.")); end; }
            action(AD) { trigger OnAction() begin Rec.Ascending(false); Cfg.Add('D' + Format(Rec."Line No.")); end; }
        }
    }

    trigger OnOpenPage() begin Cfg.Open(Rec); end;
    trigger OnAfterGetRecord() begin Cfg.Add('R' + Format(Rec."Line No.")); end;

    var
        Cfg: Codeunit "PGWM Cfg";
        Zone: Text[80];
        Other: Text[80];

    local procedure Post()
    begin
        if Cfg.Has('S') then
            CurrPage.SaveRecord();
        case Cfg.Update() of
            1:
                CurrPage.Update(false);
            2:
                CurrPage.Update(true);
        end;
        Cfg.Add('E');
    end;
}

page 93032"PGWM Temp Tree"
{
    PageType = Worksheet;
    SourceTable = "PGWM Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Zone; Zone) { trigger OnValidate() begin Cfg.RefillTemp(Rec); Post(); end; }
            field(Other; Other) { trigger OnValidate() begin Cfg.Add('Z'); end; }
            repeater(Lines) { ShowAsTree = true; IndentationColumn = Rec.Indent; Editable = false; field(LineNo; Rec."Line No.") { } field(Qty; Rec.Qty) { } field(Tag; Tag) { } }
        }
    }

    var
        Cfg: Codeunit "PGWM Cfg";
        Zone: Text[80];
        Other: Text[80];
        Tag: Text;

    local procedure Post()
    begin
        case Cfg.Update() of
            1:
                CurrPage.Update(false);
            2:
                CurrPage.Update(true);
        end;
        Cfg.Add('E');
    end;
}

page 93033"PGWM Temp Var"
{
    PageType = Worksheet;
    SourceTable = "PGWM Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Zone; Zone) { trigger OnValidate() begin Cfg.RefillTemp(Rec); Post(); end; }
            field(Other; Other) { trigger OnValidate() begin Cfg.Add('Z'); end; }
            repeater(Lines) { Editable = false; field(LineNo; Rec."Line No.") { } field(Qty; Rec.Qty) { } field(Tag; Tag) { } }
        }
    }

    // Tag notes the line and the number of the read that filled it: it shows which read of a row the client keeps.
    trigger OnAfterGetRecord()
    begin
        Reads += 1;
        Tag := Format(Rec."Line No.") + '#' + Format(Reads);
        Cfg.Add('R' + Format(Rec."Line No."));
    end;

    var
        Cfg: Codeunit "PGWM Cfg";
        Zone: Text[80];
        Other: Text[80];
        Tag: Text;
        Reads: Integer;

    local procedure Post()
    begin
        case Cfg.Update() of
            1:
                CurrPage.Update(false);
            2:
                CurrPage.Update(true);
        end;
        Cfg.Add('E');
    end;
}
