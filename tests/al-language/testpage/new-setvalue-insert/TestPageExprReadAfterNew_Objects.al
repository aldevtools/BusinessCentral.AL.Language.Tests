// Objects for TestPageExprReadAfterNew_Tests.al: what a control that is bound to an expression shows after TestPage.New.
// H: a page variable. R and N: fields of a record variable (N is not editable). F: a variable that a page procedure
// computes. E: a call of a page procedure. U: a row field whose OnValidate calls CurrPage.Update.
codeunit 51940 "SVR Log"
{
    SingleInstance = true;

    var
        Text_: TextBuilder;

    procedure Reset()
    begin
        Text_.Clear();
    end;

    procedure Add(Value: Text)
    begin
        Text_.Append(Value + '; ');
    end;

    procedure Get(): Text
    begin
        exit(Text_.ToText());
    end;
}

table 51942 "SVR Line"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Qty; Decimal) { }
        field(4; Other; Integer) { }
    }
    keys { key(PK; "No.") { } }

    trigger OnInsert()
    var
        Log: Codeunit "SVR Log";
    begin
        Log.Add('OI');
    end;
}

table 51943 "SVR Buf"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Dec; Decimal) { }
        field(3; Dec3; Decimal) { }
    }
    keys { key(PK; "No.") { } }
}

page 51944 "SVR Sheet"
{
    PageType = Worksheet;
    SourceTable = "SVR Line";
    DelayedInsert = true;
    layout
    {
        area(Content)
        {
            group(Head)
            {
                field(H; PV) { ApplicationArea = All; trigger OnValidate() begin Log.Add('vH'); end; }
                field(R; Buf.Dec) { ApplicationArea = All; trigger OnValidate() begin Log.Add('vR'); end; }
                field(N; Buf.Dec3) { ApplicationArea = All; Editable = false; trigger OnValidate() begin Log.Add('vN'); end; }
                field(F; Sum) { ApplicationArea = All; Editable = false; }
                field(E; Live()) { ApplicationArea = All; }
            }
            repeater(Rows)
            {
                field(Name; Rec.Name) { ApplicationArea = All; trigger OnValidate() begin Log.Add('vName'); end; }
                field(U; Rec.Qty) { ApplicationArea = All; trigger OnValidate() begin Log.Add('vU'); Calc(); CurrPage.Update(); end; }
                field(W; Rec.Other) { ApplicationArea = All; trigger OnValidate() begin Log.Add('vW'); PV := 31; Buf.Dec := 32; Buf.Dec3 := 33; Calc(); end; }
            }
        }
    }
    trigger OnOpenPage() begin PV := 1; Buf.Dec := 2; Buf.Dec3 := 3; end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('NR'); PV := 11; Buf.Dec := 12; Buf.Dec3 := 13; Calc(); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('IR'); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Add('MR'); exit(true); end;
    trigger OnAfterGetRecord() begin Log.Add('agr'); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('agcr'); PV := 21; Buf.Dec := 22; Buf.Dec3 := 23; Calc(); end;

    var
        Buf: Record "SVR Buf";
        Log: Codeunit "SVR Log";
        PV: Decimal;
        Sum: Decimal;
        Calls: Integer;

    local procedure Calc()
    begin
        Calls += 1;
        Sum := 100 * Calls + Rec.Qty;
    end;

    local procedure Live(): Decimal
    begin
        exit(500 + Rec."No." + Rec.Qty + StrLen(Rec.Name));
    end;
}

page 51945 "SVR Sheet Instant"
{
    PageType = Worksheet;
    SourceTable = "SVR Line";
    layout
    {
        area(Content)
        {
            group(Head)
            {
                field(H; PV) { ApplicationArea = All; trigger OnValidate() begin Log.Add('vH'); end; }
                field(R; Buf.Dec) { ApplicationArea = All; trigger OnValidate() begin Log.Add('vR'); end; }
                field(N; Buf.Dec3) { ApplicationArea = All; Editable = false; trigger OnValidate() begin Log.Add('vN'); end; }
                field(F; Sum) { ApplicationArea = All; Editable = false; }
                field(E; Live()) { ApplicationArea = All; }
            }
            repeater(Rows)
            {
                field(Name; Rec.Name) { ApplicationArea = All; trigger OnValidate() begin Log.Add('vName'); end; }
                field(U; Rec.Qty) { ApplicationArea = All; trigger OnValidate() begin Log.Add('vU'); Calc(); CurrPage.Update(); end; }
                field(W; Rec.Other) { ApplicationArea = All; trigger OnValidate() begin Log.Add('vW'); PV := 31; Buf.Dec := 32; Buf.Dec3 := 33; Calc(); end; }
            }
        }
    }
    trigger OnOpenPage() begin PV := 1; Buf.Dec := 2; Buf.Dec3 := 3; end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('NR'); PV := 11; Buf.Dec := 12; Buf.Dec3 := 13; Calc(); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('IR'); exit(true); end;
    trigger OnModifyRecord(): Boolean begin Log.Add('MR'); exit(true); end;
    trigger OnAfterGetRecord() begin Log.Add('agr'); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('agcr'); PV := 21; Buf.Dec := 22; Buf.Dec3 := 23; Calc(); end;

    var
        Buf: Record "SVR Buf";
        Log: Codeunit "SVR Log";
        PV: Decimal;
        Sum: Decimal;
        Calls: Integer;

    local procedure Calc()
    begin
        Calls += 1;
        Sum := 100 * Calls + Rec.Qty;
    end;

    local procedure Live(): Decimal
    begin
        exit(500 + Rec."No." + Rec.Qty + StrLen(Rec.Name));
    end;
}

// The shape of Item Tracking Lines: a temporary source, and OnInsertRecord stores the row itself and returns false.
page 51946 "SVR Sheet Tracking"
{
    PageType = Worksheet;
    SourceTable = "SVR Line";
    SourceTableTemporary = true;
    DelayedInsert = true;
    PopulateAllFields = true;
    layout
    {
        area(Content)
        {
            group(Head)
            {
                field(H; PV) { ApplicationArea = All; trigger OnValidate() begin Log.Add('vH'); end; }
                field(R; Buf.Dec) { ApplicationArea = All; trigger OnValidate() begin Log.Add('vR'); end; }
                field(N; Buf.Dec3) { ApplicationArea = All; Editable = false; trigger OnValidate() begin Log.Add('vN'); end; }
                field(F; Sum) { ApplicationArea = All; Editable = false; }
                field(E; Live()) { ApplicationArea = All; }
            }
            repeater(Rows)
            {
                field(Name; Rec.Name) { ApplicationArea = All; trigger OnValidate() begin Log.Add('vName'); end; }
                field(U; Rec.Qty) { ApplicationArea = All; trigger OnValidate() begin Log.Add('vU'); Calc(); CurrPage.Update(); end; }
                field(W; Rec.Other) { ApplicationArea = All; trigger OnValidate() begin Log.Add('vW'); PV := 31; Buf.Dec := 32; Buf.Dec3 := 33; Calc(); end; }
            }
        }
    }
    trigger OnOpenPage()
    begin
        Rec."No." := 1;
        Rec.Name := 'one';
        Rec.Insert();
        PV := 1;
        Buf.Dec := 2;
        Buf.Dec3 := 3;
    end;

    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('NR'); PV := 11; Buf.Dec := 12; Buf.Dec3 := 13; Calc(); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('IR'); Rec.Insert(); exit(false); end;
    trigger OnModifyRecord(): Boolean begin Log.Add('MR'); exit(false); end;
    trigger OnAfterGetRecord() begin Log.Add('agr'); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('agcr'); PV := 21; Buf.Dec := 22; Buf.Dec3 := 23; Calc(); end;

    var
        Buf: Record "SVR Buf";
        Log: Codeunit "SVR Log";
        PV: Decimal;
        Sum: Decimal;
        Calls: Integer;

    local procedure Calc()
    begin
        Calls += 1;
        Sum := 100 * Calls + Rec.Qty;
    end;

    local procedure Live(): Decimal
    begin
        exit(500 + Rec."No." + Rec.Qty + StrLen(Rec.Name));
    end;
}
