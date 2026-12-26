// Fixtures of the NPX R3 test codeunits (NewPartRowMatrix*Tests). Tables, log and the other list parts: NewPartRowReview2Objects.al.
// BC versions: 27, 28, 29

page 57000 "NPX R3 Lines Find"
{
    PageType = ListPart;
    SourceTable = "NPX R2 Line";
    ApplicationArea = All;
    AutoSplitKey = true;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNoF; Rec."Line No.") { ApplicationArea = All; }
                field(ItemF; Rec.Item)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Head: Record "NPX R2 Head";
                    begin
                        Log.Add('L.V(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' x=' + xRec.Item + ')');
                        if Log.Is('HOST') then begin
                            Head.Get('H1');
                            Head.Total += 1;
                            Head.Modify(false);
                        end;
                        if Log.Is('ITEM') then
                            CurrPage.Update(Log.Save());
                        Log.Add('L.V.end(' + Format(Rec."Line No.") + ' ' + Rec.Item + ')');
                    end;
                }
                field(QtyF; Rec.Qty)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('L.Q(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ')');
                    end;
                }
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('L.AGR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ' x=' + Format(xRec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('L.AGCR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ' x=' + Format(xRec."Line No.") + ')');
        if Log.Fire(Rec.Item) then begin
            Log.Add('L.ARM');
            CurrPage.Update(Log.Save());
            Log.Add('L.ARM.end(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ')');
        end;
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('L.INSR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ')');
        exit(not Log.Is('DENY'));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('L.MODR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ')');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('L.FIND(' + Which + ' ' + Format(Found, 0, 9) + ' ' + Format(Rec."Line No.") + ')');
        exit(Found);
    end;
}

page 57001 "NPX R3 Lines Next"
{
    PageType = ListPart;
    SourceTable = "NPX R2 Line";
    ApplicationArea = All;
    AutoSplitKey = true;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNoF; Rec."Line No.") { ApplicationArea = All; }
                field(ItemF; Rec.Item)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Head: Record "NPX R2 Head";
                    begin
                        Log.Add('L.V(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' x=' + xRec.Item + ')');
                        if Log.Is('HOST') then begin
                            Head.Get('H1');
                            Head.Total += 1;
                            Head.Modify(false);
                        end;
                        if Log.Is('ITEM') then
                            CurrPage.Update(Log.Save());
                        Log.Add('L.V.end(' + Format(Rec."Line No.") + ' ' + Rec.Item + ')');
                    end;
                }
                field(QtyF; Rec.Qty)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('L.Q(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ')');
                    end;
                }
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('L.AGR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ' x=' + Format(xRec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('L.AGCR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ' x=' + Format(xRec."Line No.") + ')');
        if Log.Fire(Rec.Item) then begin
            Log.Add('L.ARM');
            CurrPage.Update(Log.Save());
            Log.Add('L.ARM.end(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ')');
        end;
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('L.INSR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ')');
        exit(not Log.Is('DENY'));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('L.MODR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ')');
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('L.NEXT(' + Format(Steps) + ' ' + Format(Moved) + ' ' + Format(Rec."Line No.") + ')');
        exit(Moved);
    end;
}

page 57002 "NPX R3 Lines NoAGCR"
{
    PageType = ListPart;
    SourceTable = "NPX R2 Line";
    ApplicationArea = All;
    AutoSplitKey = true;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNoF; Rec."Line No.") { ApplicationArea = All; }
                field(ItemF; Rec.Item)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Head: Record "NPX R2 Head";
                    begin
                        Log.Add('L.V(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' x=' + xRec.Item + ')');
                        if Log.Is('HOST') then begin
                            Head.Get('H1');
                            Head.Total += 1;
                            Head.Modify(false);
                        end;
                        if Log.Is('ITEM') then
                            CurrPage.Update(Log.Save());
                        Log.Add('L.V.end(' + Format(Rec."Line No.") + ' ' + Rec.Item + ')');
                    end;
                }
                field(QtyF; Rec.Qty)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('L.Q(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ')');
                    end;
                }
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('L.AGR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ' x=' + Format(xRec."Line No.") + ')');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('L.INSR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ')');
        exit(not Log.Is('DENY'));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('L.MODR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ')');
    end;
}

page 57003 "NPX R3 A CardBoth"
{
    PageType = Card;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57004 "NPX R3 A CardDef"
{
    PageType = Card;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57005 "NPX R3 A DocumentBoth"
{
    PageType = Document;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57006 "NPX R3 A DocumentDef"
{
    PageType = Document;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57007 "NPX R3 A ListPlusBoth"
{
    PageType = ListPlus;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57008 "NPX R3 A ListPlusDef"
{
    PageType = ListPlus;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57009 "NPX R3 A ListBoth"
{
    PageType = List;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57010 "NPX R3 A ListDef"
{
    PageType = List;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57011 "NPX R3 A WorksheetBoth"
{
    PageType = Worksheet;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57012 "NPX R3 A WorksheetDef"
{
    PageType = Worksheet;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57013 "NPX R3 B OnNewCard"
{
    PageType = Card;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines Log")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57014 "NPX R3 B OnNewDocument"
{
    PageType = Document;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines Log")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57015 "NPX R3 B OnNewListPlus"
{
    PageType = ListPlus;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines Log")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57016 "NPX R3 B OnNewList"
{
    PageType = List;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines Log")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57017 "NPX R3 B OnNewWorksheet"
{
    PageType = Worksheet;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines Log")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57018 "NPX R3 B FindCard"
{
    PageType = Card;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R3 Lines Find")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57019 "NPX R3 B FindDocument"
{
    PageType = Document;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R3 Lines Find")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57020 "NPX R3 B FindListPlus"
{
    PageType = ListPlus;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R3 Lines Find")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57021 "NPX R3 B FindList"
{
    PageType = List;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R3 Lines Find")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57022 "NPX R3 B FindWorksheet"
{
    PageType = Worksheet;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R3 Lines Find")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57023 "NPX R3 B NextCard"
{
    PageType = Card;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R3 Lines Next")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57024 "NPX R3 B NextDocument"
{
    PageType = Document;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R3 Lines Next")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57025 "NPX R3 B NextListPlus"
{
    PageType = ListPlus;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R3 Lines Next")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57026 "NPX R3 B NextList"
{
    PageType = List;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R3 Lines Next")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57027 "NPX R3 B NextWorksheet"
{
    PageType = Worksheet;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R3 Lines Next")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57028 "NPX R3 B NoAGCRCard"
{
    PageType = Card;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R3 Lines NoAGCR")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57029 "NPX R3 B NoAGCRDocument"
{
    PageType = Document;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R3 Lines NoAGCR")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57030 "NPX R3 B NoAGCRListPlus"
{
    PageType = ListPlus;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R3 Lines NoAGCR")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57031 "NPX R3 B NoAGCRList"
{
    PageType = List;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R3 Lines NoAGCR")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57032 "NPX R3 B NoAGCRWorksheet"
{
    PageType = Worksheet;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R3 Lines NoAGCR")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57033 "NPX R3 Other NoAGCR Find"
{
    PageType = ListPart;
    SourceTable = "NPX R2 Line";
    ApplicationArea = All;
    AutoSplitKey = true;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNoF; Rec."Line No.") { ApplicationArea = All; }
                field(ItemF; Rec.Item) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('O.AGR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ' x=' + Format(xRec."Line No.") + ')');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('O.FIND(' + Which + ' ' + Format(Found, 0, 9) + ' ' + Format(Rec."Line No.") + ')');
        exit(Found);
    end;
}

page 57034 "NPX R3 Other NoAGCR Next"
{
    PageType = ListPart;
    SourceTable = "NPX R2 Line";
    ApplicationArea = All;
    AutoSplitKey = true;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNoF; Rec."Line No.") { ApplicationArea = All; }
                field(ItemF; Rec.Item) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('O.AGR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ' x=' + Format(xRec."Line No.") + ')');
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('O.NEXT(' + Format(Steps) + ' ' + Format(Moved) + ' ' + Format(Rec."Line No.") + ')');
        exit(Moved);
    end;
}

page 57035 "NPX R3 C AgcrCard"
{
    PageType = Card;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
            part(Other; "NPX R2 Other")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
        area(FactBoxes)
        {
            part(Box; "NPX R2 Box")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57036 "NPX R3 C NoAgcrCard"
{
    PageType = Card;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
            part(Other; "NPX R2 Other NoAGCR")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
        area(FactBoxes)
        {
            part(Box; "NPX R2 Box")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57037 "NPX R3 C NoAgcrFindCard"
{
    PageType = Card;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
            part(Other; "NPX R3 Other NoAGCR Find")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
        area(FactBoxes)
        {
            part(Box; "NPX R2 Box")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57038 "NPX R3 C NoAgcrNextCard"
{
    PageType = Card;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
            part(Other; "NPX R3 Other NoAGCR Next")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
        area(FactBoxes)
        {
            part(Box; "NPX R2 Box")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57039 "NPX R3 C AgcrDocument"
{
    PageType = Document;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
            part(Other; "NPX R2 Other")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
        area(FactBoxes)
        {
            part(Box; "NPX R2 Box")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57040 "NPX R3 C NoAgcrDocument"
{
    PageType = Document;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
            part(Other; "NPX R2 Other NoAGCR")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
        area(FactBoxes)
        {
            part(Box; "NPX R2 Box")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57041 "NPX R3 C NoAgcrFindDocument"
{
    PageType = Document;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
            part(Other; "NPX R3 Other NoAGCR Find")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
        area(FactBoxes)
        {
            part(Box; "NPX R2 Box")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57042 "NPX R3 C NoAgcrNextDocument"
{
    PageType = Document;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
            part(Other; "NPX R3 Other NoAGCR Next")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
        area(FactBoxes)
        {
            part(Box; "NPX R2 Box")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57043 "NPX R3 C AgcrListPlus"
{
    PageType = ListPlus;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
            part(Other; "NPX R2 Other")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
        area(FactBoxes)
        {
            part(Box; "NPX R2 Box")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57044 "NPX R3 C NoAgcrListPlus"
{
    PageType = ListPlus;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
            part(Other; "NPX R2 Other NoAGCR")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
        area(FactBoxes)
        {
            part(Box; "NPX R2 Box")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57045 "NPX R3 C NoAgcrFindListPlus"
{
    PageType = ListPlus;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
            part(Other; "NPX R3 Other NoAGCR Find")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
        area(FactBoxes)
        {
            part(Box; "NPX R2 Box")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57046 "NPX R3 C NoAgcrNextListPlus"
{
    PageType = ListPlus;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
            part(Other; "NPX R3 Other NoAGCR Next")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
        area(FactBoxes)
        {
            part(Box; "NPX R2 Box")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57047 "NPX R3 C AgcrList"
{
    PageType = List;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
            part(Other; "NPX R2 Other")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
        area(FactBoxes)
        {
            part(Box; "NPX R2 Box")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57048 "NPX R3 C NoAgcrList"
{
    PageType = List;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
            part(Other; "NPX R2 Other NoAGCR")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
        area(FactBoxes)
        {
            part(Box; "NPX R2 Box")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57049 "NPX R3 C NoAgcrFindList"
{
    PageType = List;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
            part(Other; "NPX R3 Other NoAGCR Find")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
        area(FactBoxes)
        {
            part(Box; "NPX R2 Box")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57050 "NPX R3 C NoAgcrNextList"
{
    PageType = List;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
            part(Other; "NPX R3 Other NoAGCR Next")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
        area(FactBoxes)
        {
            part(Box; "NPX R2 Box")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57051 "NPX R3 C AgcrWorksheet"
{
    PageType = Worksheet;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
            part(Other; "NPX R2 Other")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
        area(FactBoxes)
        {
            part(Box; "NPX R2 Box")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57052 "NPX R3 C NoAgcrWorksheet"
{
    PageType = Worksheet;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
            part(Other; "NPX R2 Other NoAGCR")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
        area(FactBoxes)
        {
            part(Box; "NPX R2 Box")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57053 "NPX R3 C NoAgcrFindWorksheet"
{
    PageType = Worksheet;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
            part(Other; "NPX R3 Other NoAGCR Find")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
        area(FactBoxes)
        {
            part(Box; "NPX R2 Box")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57054 "NPX R3 C NoAgcrNextWorksheet"
{
    PageType = Worksheet;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
            part(Other; "NPX R3 Other NoAGCR Next")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
        area(FactBoxes)
        {
            part(Box; "NPX R2 Box")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57055 "NPX R3 K Lines Find"
{
    PageType = ListPart;
    SourceTable = "NPX R2 Line";
    ApplicationArea = All;
    AutoSplitKey = true;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNoF; Rec."Line No.") { ApplicationArea = All; }
                field(ItemF; Rec.Item)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Head: Record "NPX R2 Head";
                    begin
                        Log.Add('L.V(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' x=' + xRec.Item + ')');
                        if Log.Is('HOST') then begin
                            Head.Get('H1');
                            Head.Total += 1;
                            Head.Modify(false);
                        end;
                        if Log.Is('ITEM') then
                            CurrPage.Update(Log.Save());
                        Log.Add('L.V.end(' + Format(Rec."Line No.") + ' ' + Rec.Item + ')');
                    end;
                }
                field(QtyF; Rec.Qty)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('L.Q(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ')');
                    end;
                }
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('L.AGR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ' x=' + Format(xRec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('L.AGCR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ' x=' + Format(xRec."Line No.") + ')');
        if Log.Fire(Rec.Item) then begin
            Log.Add('L.ARM');
            CurrPage.Update(Log.Save());
            Log.Add('L.ARM.end(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ')');
        end;
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('O.FIND(' + Which + ' ' + Format(Found, 0, 9) + ' ' + Format(Rec."Line No.") + ')');
        exit(Found);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('L.INSR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ')');
        exit(not Log.Is('DENY'));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('L.MODR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ')');
    end;
}

page 57056 "NPX R3 K Lines Next"
{
    PageType = ListPart;
    SourceTable = "NPX R2 Line";
    ApplicationArea = All;
    AutoSplitKey = true;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNoF; Rec."Line No.") { ApplicationArea = All; }
                field(ItemF; Rec.Item)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Head: Record "NPX R2 Head";
                    begin
                        Log.Add('L.V(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' x=' + xRec.Item + ')');
                        if Log.Is('HOST') then begin
                            Head.Get('H1');
                            Head.Total += 1;
                            Head.Modify(false);
                        end;
                        if Log.Is('ITEM') then
                            CurrPage.Update(Log.Save());
                        Log.Add('L.V.end(' + Format(Rec."Line No.") + ' ' + Rec.Item + ')');
                    end;
                }
                field(QtyF; Rec.Qty)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('L.Q(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ')');
                    end;
                }
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('L.AGR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ' x=' + Format(xRec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('L.AGCR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ' x=' + Format(xRec."Line No.") + ')');
        if Log.Fire(Rec.Item) then begin
            Log.Add('L.ARM');
            CurrPage.Update(Log.Save());
            Log.Add('L.ARM.end(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ')');
        end;
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('O.NEXT(' + Format(Steps) + ' ' + Format(Moved) + ' ' + Format(Rec."Line No.") + ')');
        exit(Moved);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('L.INSR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ')');
        exit(not Log.Is('DENY'));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('L.MODR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ')');
    end;
}

page 57057 "NPX R3 K OnFindRecord"
{
    PageType = Card;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R3 K Lines Find")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57058 "NPX R3 K OnNextRecord"
{
    PageType = Card;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R3 K Lines Next")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57059 "NPX R3 K TwoParts Card"
{
    PageType = Card;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
            part(Other; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 57060 "NPX R3 K TwoParts Worksheet"
{
    PageType = Worksheet;
    SourceTable = "NPX R2 Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoF; Rec."No.") { ApplicationArea = All; }
                field(TotalF; Rec.Total) { ApplicationArea = All; }
            }
            part(Lines; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
            part(Other; "NPX R2 Lines None")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPX R2 Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}
