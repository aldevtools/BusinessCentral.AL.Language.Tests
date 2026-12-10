// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: ALT Shape 26, LT AI Log Mgt (AiFixtures.al); pages 76873 - 76876 here; tests QV_* at the end of codeunit 78862 in AiListOrderTests.al
// local object: the page shapes (which row triggers a List declares, DelayedInsert, a header field outside the repeater) are what the cells measure
// Probe: writer QV. The QP cells (QpUpdateEmptyList.al) pin a list opened on an empty view whose ACTION changes the filter and calls
//   CurrPage.Update(false). Here the same move comes from SetValue on a HEADER field (a page global outside the repeater): its
//   OnValidate sets the filter on Qty (filter group 0 or 2, the group OnOpenPage used) and calls CurrPage.Update(false), after
//   CurrPage.SaveRecord() (QtyFilterSave) or as Update(true) (QtyFilterTrue). Matrix: TestPage OpenView (no row) and OpenEdit (the
//   new line of an editable list); triggers OnAfterGetCurrRecord only (Curr), OnAfterGetRecord only (Rec), OnAfterGetRecord with
//   OnNewRecord (RecNew), both with OnNewRecord (Both); new views of 1, 2 and 4 rows. Every page has DelayedInsert = true.
//   SaveValues is left out: it carries the header globals between test runs.
// Log format as AiFixtures.al: O = OnOpenPage, W:<qty> = OnNewRecord, R:<no> = OnAfterGetRecord, C:<no> = OnAfterGetCurrRecord,
//   A:filter / A:done = the header field's OnValidate before / after CurrPage.Update. Filter group 2 is chosen by the start key row
//   'GROUP2' of LT AI Log Mgt (a TestPage cannot call a page procedure before it opens).
// Values: measured on BC 27.5, 28.5 and 29.0 (the same on all three). OpenView: OnAfterGetRecord runs for the rows of the window, then
//   for the first row once on a page with only OnAfterGetRecord (Rec) and twice on a page with both row triggers (Both); the page then
//   shows the first row of the new view. OpenEdit: the new line triggers run twice at open (O;W:0;W:0, O;C:;C:, O;W:0;C:;W:0;C:); with
//   a plain header field (Update(false), filter group 0 or 2) the page reads the new view and then stands on a new line again (W:<qty>
//   and C: with no row where the page has those triggers; no current row, Next answers No, First goes to the first row); after
//   CurrPage.SaveRecord() or with Update(true) it shows the first row of the new view, as OpenView does.
// Not measured: SaveValues = true (it carries the header globals between test runs); pages with OnFindRecord/OnNextRecord (the QP Nav
//   cells pin those); and the combinations not in the 17 cells: under OpenView the RecNew page, filter group 2 other than Curr_Two, Rec
//   and Both with new views of 1 and 2 rows, SaveRecord on Rec and Both, Update(true) on Curr and Rec; under OpenEdit filter group 0
//   other than RecNew_Four, Curr, Rec and Both with new views of 1 and 2 rows, SaveRecord and Update(true) on Curr, Rec and Both.
// BC versions: 27.0+

page 76873 "LT QV Empty Curr"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "ALT Shape 26";
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(QtyFilter; QtyFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyQty(QtyFilter, false, false);
                    end;
                }
                field(QtyFilterSave; QtyFilterSave)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyQty(QtyFilterSave, true, false);
                    end;
                }
                field(QtyFilterTrue; QtyFilterTrue)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyQty(QtyFilterTrue, false, true);
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT AI Log Mgt";
    begin
        Log.Add('O');
        if Log.GetStartKey() = 'GROUP2' then
            FilterGrp := 2;
        Rec.FilterGroup(FilterGrp);
        Rec.SetRange(Qty, CurrentQty);
        Rec.FilterGroup(0);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT AI Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;

    var
        QtyFilter: Integer;
        QtyFilterSave: Integer;
        QtyFilterTrue: Integer;
        CurrentQty: Integer;
        FilterGrp: Integer;

    local procedure ApplyQty(NewQty: Integer; SaveFirst: Boolean; UpdateTrue: Boolean)
    var
        Log: Codeunit "LT AI Log Mgt";
    begin
        Log.Add('A:filter');
        if SaveFirst then
            CurrPage.SaveRecord();
        CurrentQty := NewQty;
        Rec.FilterGroup(FilterGrp);
        Rec.SetRange(Qty, NewQty);
        Rec.FilterGroup(0);
        CurrPage.Update(UpdateTrue);
        Log.Add('A:done');
    end;
}

page 76874 "LT QV Empty Rec"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "ALT Shape 26";
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(QtyFilter; QtyFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyQty(QtyFilter, false, false);
                    end;
                }
                field(QtyFilterSave; QtyFilterSave)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyQty(QtyFilterSave, true, false);
                    end;
                }
                field(QtyFilterTrue; QtyFilterTrue)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyQty(QtyFilterTrue, false, true);
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT AI Log Mgt";
    begin
        Log.Add('O');
        if Log.GetStartKey() = 'GROUP2' then
            FilterGrp := 2;
        Rec.FilterGroup(FilterGrp);
        Rec.SetRange(Qty, CurrentQty);
        Rec.FilterGroup(0);
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT AI Log Mgt";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    var
        QtyFilter: Integer;
        QtyFilterSave: Integer;
        QtyFilterTrue: Integer;
        CurrentQty: Integer;
        FilterGrp: Integer;

    local procedure ApplyQty(NewQty: Integer; SaveFirst: Boolean; UpdateTrue: Boolean)
    var
        Log: Codeunit "LT AI Log Mgt";
    begin
        Log.Add('A:filter');
        if SaveFirst then
            CurrPage.SaveRecord();
        CurrentQty := NewQty;
        Rec.FilterGroup(FilterGrp);
        Rec.SetRange(Qty, NewQty);
        Rec.FilterGroup(0);
        CurrPage.Update(UpdateTrue);
        Log.Add('A:done');
    end;
}

page 76875 "LT QV Empty RecNew"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "ALT Shape 26";
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(QtyFilter; QtyFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyQty(QtyFilter, false, false);
                    end;
                }
                field(QtyFilterSave; QtyFilterSave)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyQty(QtyFilterSave, true, false);
                    end;
                }
                field(QtyFilterTrue; QtyFilterTrue)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyQty(QtyFilterTrue, false, true);
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT AI Log Mgt";
    begin
        Log.Add('O');
        if Log.GetStartKey() = 'GROUP2' then
            FilterGrp := 2;
        Rec.FilterGroup(FilterGrp);
        Rec.SetRange(Qty, CurrentQty);
        Rec.FilterGroup(0);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT AI Log Mgt";
    begin
        Rec.Qty := CurrentQty;
        Log.Add('W:' + Format(CurrentQty));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT AI Log Mgt";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    var
        QtyFilter: Integer;
        QtyFilterSave: Integer;
        QtyFilterTrue: Integer;
        CurrentQty: Integer;
        FilterGrp: Integer;

    local procedure ApplyQty(NewQty: Integer; SaveFirst: Boolean; UpdateTrue: Boolean)
    var
        Log: Codeunit "LT AI Log Mgt";
    begin
        Log.Add('A:filter');
        if SaveFirst then
            CurrPage.SaveRecord();
        CurrentQty := NewQty;
        Rec.FilterGroup(FilterGrp);
        Rec.SetRange(Qty, NewQty);
        Rec.FilterGroup(0);
        CurrPage.Update(UpdateTrue);
        Log.Add('A:done');
    end;
}

page 76876 "LT QV Empty Both"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "ALT Shape 26";
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(QtyFilter; QtyFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyQty(QtyFilter, false, false);
                    end;
                }
                field(QtyFilterSave; QtyFilterSave)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyQty(QtyFilterSave, true, false);
                    end;
                }
                field(QtyFilterTrue; QtyFilterTrue)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyQty(QtyFilterTrue, false, true);
                    end;
                }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(QtyCtl; Rec.Qty) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "LT AI Log Mgt";
    begin
        Log.Add('O');
        if Log.GetStartKey() = 'GROUP2' then
            FilterGrp := 2;
        Rec.FilterGroup(FilterGrp);
        Rec.SetRange(Qty, CurrentQty);
        Rec.FilterGroup(0);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "LT AI Log Mgt";
    begin
        Rec.Qty := CurrentQty;
        Log.Add('W:' + Format(CurrentQty));
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT AI Log Mgt";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT AI Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;

    var
        QtyFilter: Integer;
        QtyFilterSave: Integer;
        QtyFilterTrue: Integer;
        CurrentQty: Integer;
        FilterGrp: Integer;

    local procedure ApplyQty(NewQty: Integer; SaveFirst: Boolean; UpdateTrue: Boolean)
    var
        Log: Codeunit "LT AI Log Mgt";
    begin
        Log.Add('A:filter');
        if SaveFirst then
            CurrPage.SaveRecord();
        CurrentQty := NewQty;
        Rec.FilterGroup(FilterGrp);
        Rec.SetRange(Qty, NewQty);
        Rec.FilterGroup(0);
        CurrPage.Update(UpdateTrue);
        Log.Add('A:done');
    end;
}
