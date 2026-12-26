// Scope: in-scope. Objects of codeunit 85190 "NPX NoAGCR Tests" (NewPartRowNoReadTests.Codeunit.al). Own tables and log: a SingleInstance
// fixture has one owning test codeunit.
// local object: the read triggers of the part, the host page type and the caller of CurrPage.Update are the thing under test.

table 85190 "NPX NR Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Total; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 85191 "NPX NR Line"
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
        Log: Codeunit "NPX NR Log";
    begin
        Log.Add('T.INS(' + Format("Line No.") + ' ' + Item + ' q=' + Format(Qty) + ')');
    end;

    trigger OnModify()
    var
        Log: Codeunit "NPX NR Log";
    begin
        Log.Add('T.MOD(' + Format("Line No.") + ' ' + Item + ' q=' + Format(Qty) + ')');
    end;
}


codeunit 85191 "NPX NR Log"
{
    SingleInstance = true;

    var
        Lines: List of [Text];
        SaveArg: Boolean;
        Caller: Text;

    procedure Setup(NewSaveArg: Boolean; NewCaller: Text)
    begin
        Clear(Lines);
        SaveArg := NewSaveArg;
        Caller := NewCaller;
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

    procedure Is(Name: Text): Boolean
    begin
        exit(Caller = Name);
    end;
}

page 85193 "NPX Lines NoAGCR"
{
    PageType = ListPart;
    SourceTable = "NPX NR Line";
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
                        if Log.Is('VAL') then
                            CurrPage.Update(Log.Save())
                        else begin
                            Armed := Log.Is('AGR');
                            ArmedInsert := Log.Is('INSR');
                            CurrPage.Update(true);
                        end;
                        Log.Add('L.V.end(' + Format(Rec."Line No.") + ' ' + Rec.Item + ')');
                    end;
                }
                field(QtyF; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "NPX NR Log";
        ArmedInsert: Boolean;
        Armed: Boolean;

    // Caller AGR: the first read of a row after the OnValidate of Item calls CurrPage.Update.
    trigger OnAfterGetRecord()
    begin
        Log.Add('L.AGR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ' x=' + Format(xRec."Line No.") + ')');
        if Armed then begin
            Armed := false;
            CurrPage.Update(Log.Save());
            Log.Add('L.AGR.upd.end');
        end;
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('L.INSR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ')');
        if ArmedInsert then begin
            ArmedInsert := false;
            CurrPage.Update(Log.Save());
            Log.Add('L.INSR.upd.end');
        end;
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('L.MODR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ')');
    end;
}

page 85194 "NPX Lines AGROnly"
{
    PageType = ListPart;
    SourceTable = "NPX NR Line";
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
                        if Log.Is('VAL') then
                            CurrPage.Update(Log.Save())
                        else begin
                            Armed := Log.Is('AGR');
                            CurrPage.Update(true);
                        end;
                        Log.Add('L.V.end(' + Format(Rec."Line No.") + ' ' + Rec.Item + ')');
                    end;
                }
                field(QtyF; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "NPX NR Log";
        Armed: Boolean;

    // Caller AGR: the first read of a row after the OnValidate of Item calls CurrPage.Update.
    trigger OnAfterGetRecord()
    begin
        Log.Add('L.AGR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ' x=' + Format(xRec."Line No.") + ')');
        if Armed then begin
            Armed := false;
            CurrPage.Update(Log.Save());
            Log.Add('L.AGR.upd.end');
        end;
    end;
}

page 85195 "NPX Lines NoRead"
{
    PageType = ListPart;
    SourceTable = "NPX NR Line";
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
                        CurrPage.Update(Log.Save());
                        Log.Add('L.V.end(' + Format(Rec."Line No.") + ' ' + Rec.Item + ')');
                    end;
                }
                field(QtyF; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "NPX NR Log";

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('L.INSR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ')');
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('L.MODR(' + Format(Rec."Line No.") + ' ' + Rec.Item + ' q=' + Format(Rec.Qty) + ')');
    end;
}

page 85196 "NPX NoAGCR Card"
{
    PageType = Card;
    SourceTable = "NPX NR Head";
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
            part(Lines; "NPX Lines NoAGCR")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPX NR Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 85197 "NPX NoAGCR Doc"
{
    PageType = Document;
    SourceTable = "NPX NR Head";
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
            part(Lines; "NPX Lines NoAGCR")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPX NR Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 85198 "NPX NoAGCR Plus"
{
    PageType = ListPlus;
    SourceTable = "NPX NR Head";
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
            part(Lines; "NPX Lines NoAGCR")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPX NR Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 85199 "NPX AGROnly Card"
{
    PageType = Card;
    SourceTable = "NPX NR Head";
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
            part(Lines; "NPX Lines AGROnly")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPX NR Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}

page 85200 "NPX NoRead Card"
{
    PageType = Card;
    SourceTable = "NPX NR Head";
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
            part(Lines; "NPX Lines NoRead")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }

    var
        Log: Codeunit "NPX NR Log";

    trigger OnAfterGetRecord()
    begin
        Log.Add('H.AGR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('H.AGCR(t=' + Format(Rec.Total) + ' x.t=' + Format(xRec.Total) + ')');
    end;
}
