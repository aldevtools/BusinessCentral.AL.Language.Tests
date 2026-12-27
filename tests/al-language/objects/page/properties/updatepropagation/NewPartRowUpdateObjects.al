// Scope: in-scope. Objects of codeunit 86930 "NPR Tests" (NewPartRowUpdateTests.Codeunit.al).
// local object: the page type of the host, UpdatePropagation and the triggers of the part are the thing under test.

table 86912 "NPR Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Total; Integer) { }
        field(3; Notes; Blob) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 86913 "NPR Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Doc No."; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; Item; Code[10]) { }
        field(4; Qty; Integer) { }
    }

    keys
    {
        key(PK; "Doc No.", "Line No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "NPR Log";
    begin
        Log.Add('T.INS(' + Format("Line No.") + ' ' + Item + ' q=' + Format(Qty) + ')');
    end;

    trigger OnModify()
    var
        Log: Codeunit "NPR Log";
    begin
        Log.Add('T.MOD(' + Format("Line No.") + ' ' + Item + ' q=' + Format(Qty) + ')');
    end;
}

codeunit 86914 "NPR Log"
{
    SingleInstance = true;

    var
        Lines: List of [Text];
        SaveArg: Boolean;
        ChangeHost: Boolean;

    procedure Setup(NewSaveArg: Boolean; NewChangeHost: Boolean)
    begin
        Clear(Lines);
        SaveArg := NewSaveArg;
        ChangeHost := NewChangeHost;
    end;

    procedure Add(Line: Text)
    begin
        Lines.Add(Line);
    end;

    procedure Take(): Text
    var
        Line: Text;
        Result: Text;
    begin
        foreach Line in Lines do begin
            if Result <> '' then
                Result += ' ';
            Result += Line;
        end;
        Clear(Lines);
        exit(Result);
    end;

    procedure Save(): Boolean
    begin
        exit(SaveArg);
    end;

    procedure TouchHost(DocNo: Code[20])
    var
        Head: Record "NPR Head";
    begin
        if not ChangeHost then
            exit;
        Head.Get(DocNo);
        Head.Total += 1;
        Head.Modify();
    end;
}

page 86915 "NPR Lines Plain"
{
    PageType = ListPart;
    SourceTable = "NPR Line";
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
                    begin
                        Log.Add('L.V(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' x=' + xRec.Item + ')');
                        Log.TouchHost(Rec."Doc No.");
                        CurrPage.Update(Log.Save());
                        Log.Add('L.V.end(' + Format(Rec."Line No.") + ' ' + Rec.Item + ')');
                    end;
                }
                field(QtyF; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "NPR Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('L.AGR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ' x=' + Format(xRec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('L.AGCR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ' x=' + Format(xRec."Line No.") + ')');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('L.INSR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ')');
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('L.MODR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ')');
    end;
}

page 86916 "NPR Lines New"
{
    PageType = ListPart;
    SourceTable = "NPR Line";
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
                    begin
                        Log.Add('L.V(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' x=' + xRec.Item + ')');
                        Log.TouchHost(Rec."Doc No.");
                        CurrPage.Update(Log.Save());
                        Log.Add('L.V.end(' + Format(Rec."Line No.") + ' ' + Rec.Item + ')');
                    end;
                }
                field(QtyF; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "NPR Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('L.AGR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ' x=' + Format(xRec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('L.AGCR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ' x=' + Format(xRec."Line No.") + ')');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('L.NEW(below=' + Format(BelowxRec, 0, 9) + ' x=' + Format(xRec."Line No.") + ')');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('L.INSR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ')');
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('L.MODR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ')');
    end;
}

// The controls show page variables. OnInsertRecord numbers the row itself and calls CurrPage.Update(false); the Qty control inserts the row by code
// when it is not stored yet. Both controls end with CurrPage.Update(true).
page 86917 "NPR Lines Var"
{
    PageType = ListPart;
    SourceTable = "NPR Line";
    ApplicationArea = All;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNoF; Rec."Line No.") { ApplicationArea = All; }
                field(ItemF; TypedItem)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('L.V(' + Format(Rec."Line No.") + ' ' + TypedItem + ')');
                        Rec.Validate(Item, TypedItem);
                        Log.TouchHost(Rec."Doc No.");
                        CurrPage.Update(true);
                        Log.Add('L.V.end(' + Format(Rec."Line No.") + ' ' + Rec.Item + ')');
                    end;
                }
                field(QtyF; TypedQty)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Line: Record "NPR Line";
                    begin
                        Log.Add('L.Q(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' ' + Format(TypedQty) + ')');
                        Rec.TestField(Item);
                        Rec.Validate(Qty, TypedQty);
                        if not Line.Get(Rec."Doc No.", Rec."Line No.") then
                            Rec.Insert();
                        CurrPage.Update(true);
                        Log.Add('L.Q.end(' + Format(Rec."Line No.") + ' ' + Rec.Item + ')');
                    end;
                }
            }
        }
    }

    var
        Log: Codeunit "NPR Log";
        TypedItem: Code[10];
        TypedQty: Integer;

    trigger OnAfterGetRecord()
    begin
        TypedItem := Rec.Item;
        TypedQty := Rec.Qty;
        Log.Add('L.AGR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ' x=' + Format(xRec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('L.AGCR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ' x=' + Format(xRec."Line No.") + ')');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        TypedItem := '';
        TypedQty := 0;
        Log.Add('L.NEW(below=' + Format(BelowxRec, 0, 9) + ' x=' + Format(xRec."Line No.") + ')');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Line: Record "NPR Line";
    begin
        Log.Add('L.INSR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ')');
        Line.SetRange("Doc No.", Rec."Doc No.");
        if Line.FindLast() then;
        Rec."Line No." := Line."Line No." + 10000;
        CurrPage.Update(false);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('L.MODR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ')');
    end;
}

page 86918 "NPR Card Plain"
{
    PageType = Card;
    SourceTable = "NPR Head";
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
            part(Lines; "NPR Lines Plain")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPR Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 86919 "NPR Card New"
{
    PageType = Card;
    SourceTable = "NPR Head";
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
            part(Lines; "NPR Lines New")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPR Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 86920 "NPR CardBoth Plain"
{
    PageType = Card;
    SourceTable = "NPR Head";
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
            part(Lines; "NPR Lines Plain")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
        }
    }

    var
        Log: Codeunit "NPR Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 86921 "NPR CardBoth New"
{
    PageType = Card;
    SourceTable = "NPR Head";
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
            part(Lines; "NPR Lines New")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
                UpdatePropagation = Both;
            }
        }
    }

    var
        Log: Codeunit "NPR Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 86922 "NPR Document Plain"
{
    PageType = Document;
    SourceTable = "NPR Head";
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
            part(Lines; "NPR Lines Plain")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPR Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 86923 "NPR Document New"
{
    PageType = Document;
    SourceTable = "NPR Head";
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
            part(Lines; "NPR Lines New")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPR Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 86924 "NPR ListPlus Plain"
{
    PageType = ListPlus;
    SourceTable = "NPR Head";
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
            part(Lines; "NPR Lines Plain")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPR Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 86925 "NPR ListPlus New"
{
    PageType = ListPlus;
    SourceTable = "NPR Head";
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
            part(Lines; "NPR Lines New")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPR Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 86926 "NPR Card Var"
{
    PageType = Card;
    SourceTable = "NPR Head";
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
            part(Lines; "NPR Lines Var")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPR Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 86927 "NPR Document Var"
{
    PageType = Document;
    SourceTable = "NPR Head";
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
            part(Lines; "NPR Lines Var")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPR Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}
