// Fixtures of "LT ORZ Tests" (79900): Lists on a source without a Blob field, one trigger set each.
// ListPlain has no record trigger, ListN has OnNewRecord, ListNG has OnNewRecord and OnAfterGetRecord; OnAfterGetRecord
// alone is "LT ORZ List". The 'EDIT' switch adds `CurrPage.Editable := true` in OnOpenPage.
// ListLic filters in filter group 2 on a saved value when it opens, assigns CurrPage.Editable and inserts delayed.

page 79906 "LT ORZ ListPlain"
{
    PageType = List;
    SourceTable = "LT ORZ Line";
    ApplicationArea = All;
    UsageCategory = None;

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
                        Log.Add('V' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                        case Log.Kind(Sel) of
                            1:
                                Rec.SetFilter(Tag, Log.FilterExpr());
                            4:
                                Rec.SetFilter(Tag, Log.FilterExpr2());
                        end;
                        CurrPage.Update(false);
                        Log.Add('v' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                    end;
                }
            }
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(DocCtl; Rec."Document No.") { ApplicationArea = All; }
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

                trigger OnAction()
                begin
                    Log.Add('A' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                    Log.SetFilters(Rec.GetFilters());
                end;
            }
        }
    }

    var
        Log: Codeunit "LT ORZ Log";
        Sel: Integer;

    trigger OnOpenPage()
    begin
        Log.Add('O');
        if Log.IsOn('EDIT') then
            CurrPage.Editable := true;
    end;
}

page 79907 "LT ORZ ListN"
{
    PageType = List;
    SourceTable = "LT ORZ Line";
    ApplicationArea = All;
    UsageCategory = None;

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
                        Log.Add('V' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                        case Log.Kind(Sel) of
                            1:
                                Rec.SetFilter(Tag, Log.FilterExpr());
                            4:
                                Rec.SetFilter(Tag, Log.FilterExpr2());
                        end;
                        CurrPage.Update(false);
                        Log.Add('v' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                    end;
                }
            }
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(DocCtl; Rec."Document No.") { ApplicationArea = All; }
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

                trigger OnAction()
                begin
                    Log.Add('A' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                    Log.SetFilters(Rec.GetFilters());
                end;
            }
        }
    }

    var
        Log: Codeunit "LT ORZ Log";
        Sel: Integer;

    trigger OnOpenPage()
    begin
        Log.Add('O');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N');
    end;
}

page 79908 "LT ORZ ListNG"
{
    PageType = List;
    SourceTable = "LT ORZ Line";
    ApplicationArea = All;
    UsageCategory = None;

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
                        Log.Add('V' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                        case Log.Kind(Sel) of
                            1:
                                Rec.SetFilter(Tag, Log.FilterExpr());
                            4:
                                Rec.SetFilter(Tag, Log.FilterExpr2());
                        end;
                        CurrPage.Update(false);
                        Log.Add('v' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                    end;
                }
            }
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(DocCtl; Rec."Document No.") { ApplicationArea = All; }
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

                trigger OnAction()
                begin
                    Log.Add('A' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                    Log.SetFilters(Rec.GetFilters());
                end;
            }
        }
    }

    var
        Log: Codeunit "LT ORZ Log";
        Sel: Integer;

    trigger OnOpenPage()
    begin
        Log.Add('O');
        if Log.IsOn('EDIT') then
            CurrPage.Editable := true;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row(Rec."Line No.");
    end;
}

page 79909 "LT ORZ ListLic"
{
    PageType = List;
    SourceTable = "LT ORZ Line";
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
                        Log.Add('V' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                        ApplyFilter();
                        CurrPage.Update(false);
                        Log.Add('v' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                    end;
                }
            }
            repeater(Rows)
            {
                field(LineCtl; Rec."Line No.") { ApplicationArea = All; }
                field(DocCtl; Rec."Document No.") { ApplicationArea = All; }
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
                Visible = Sel <> 9;

                trigger OnAction()
                begin
                    Log.Add('A' + Format(Rec."Line No.") + 'x' + Format(xRec."Line No."));
                    Log.SetFilters(Rec.GetFilters());
                end;
            }
        }
    }

    var
        Log: Codeunit "LT ORZ Log";
        Sel: Integer;
        IsInLicense: Boolean;

    trigger OnOpenPage()
    begin
        Log.Add('O');
        IsInLicense := true;
        CurrPage.Editable := IsInLicense;
        if Sel = 0 then
            Sel := 1;
        ApplyFilter();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row(Rec."Line No.");
    end;

    // 1 the rows tagged M, 9 no row
    local procedure ApplyFilter()
    begin
        Rec.FilterGroup(2);
        if Sel = 9 then
            Rec.SetRange(Tag, 'Q')
        else
            Rec.SetRange(Tag, 'M');
        Rec.FilterGroup(0);
    end;
}
