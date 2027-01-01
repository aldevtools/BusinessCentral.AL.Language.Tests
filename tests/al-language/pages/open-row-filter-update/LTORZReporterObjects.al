// Fixtures of "LT ORZ Tests" (79900): a List with an Integer key, a filter in filter group 2 on a field outside the key
// that is applied at open from a saved value, OnNewRecord that writes that field, and OnAfterGetRecord that only sets
// a style text from another table. `R` = OnAfterGetRecord of the entries, `N` = OnNewRecord.

table 79764 "LT ORZ Entry"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { DataClassification = SystemMetadata; }
        field(2; Batch; Integer) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

table 79765 "LT ORZ Style"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Batch; Integer) { DataClassification = SystemMetadata; }
        field(2; Style; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; Batch) { Clustered = true; }
    }
}

page 79910 "LT ORZ ListRep"
{
    PageType = List;
    SourceTable = "LT ORZ Entry";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;
    SaveValues = true;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(SelCtl; Sel)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V' + Format(Rec."Entry No.") + 'x' + Format(xRec."Entry No."));
                        Rec.FilterGroup(2);
                        Rec.SetRange(Batch, Sel);
                        Rec.FilterGroup(0);
                        ShowAct := Sel <> 9;
                        CurrPage.Update(false);
                        Log.Add('v' + Format(Rec."Entry No.") + 'x' + Format(xRec."Entry No."));
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."Entry No.")
                {
                    ApplicationArea = All;
                    StyleExpr = StyleTxt;
                }
                field(BatchCtl; Rec.Batch)
                {
                    ApplicationArea = All;
                    StyleExpr = StyleTxt;
                }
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
                Visible = ShowAct;

                trigger OnAction()
                begin
                    Log.Add('A' + Format(Rec."Entry No.") + 'x' + Format(xRec."Entry No."));
                end;
            }
        }
    }

    var
        Log: Codeunit "LT ORZ Log";
        Sel: Integer;
        ShowAct: Boolean;
        StyleTxt: Text;

    trigger OnOpenPage()
    var
        IsEditable: Boolean;
    begin
        Log.Add('O');
        IsEditable := true;
        CurrPage.Editable := IsEditable;
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, Sel);
        Rec.FilterGroup(0);
        ShowAct := Sel <> 9;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N');
        Rec.Batch := Sel;
    end;

    trigger OnAfterGetRecord()
    var
        Style: Record "LT ORZ Style";
    begin
        Log.Row(Rec."Entry No.");
        StyleTxt := '';
        if Style.Get(Rec.Batch) then
            StyleTxt := Style.Style;
    end;
}
