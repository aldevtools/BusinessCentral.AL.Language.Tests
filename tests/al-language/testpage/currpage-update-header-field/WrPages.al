// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe: CurrPage.Update(false) from a header field's OnValidate that filters away the row the page stands on, on a temporary Worksheet opened with RunModal (al-runner issue 6924, an outside suite).
// Object ids 64340 to 64369 (table 64340, tableextension 64341, codeunits 64342 and 64369, pages 64350 to 64354, pageextensions 64360 and 64361).
// local object: the page shape is what the cells measure (see below), so the objects are not shared fixtures.
// BC versions: 27, 28, 29
// Shape: a page with SourceTableTemporary, InsertAllowed and DeleteAllowed false, an OnOpenPage that sets CurrPage.Editable, only OnAfterGetRecord, four header
//   fields on page variables, a repeater with an editable Boolean on a page variable and read-only record fields. The caller fills a temporary record, calls
//   FindSet, LookupMode(true), a page procedure that does Rec.Copy(Temp, true), Editable(true) and RunModal. The OnValidate of every header field clears the filters on
//   "Document No.", "No." and "Planned Receipt Date" with SetRange, sets the ones whose page variable has a value (one value on "Document No.", a primary key
//   field; one value on "No."; the range 0D..d on "Planned Receipt Date", in no key), raises an integration event without subscribers and calls
//   CurrPage.Update(false). All in filter group 0.
// Variants: W Worksheet; X Worksheet with a page extension (one more header field whose OnValidate filters a tableextension field and calls CurrPage.Update(false),
//   and a modify of a base header field with Visible = false and Enabled = false); C Worksheet that also declares OnAfterGetCurrRecord; L List; LX List with
//   the extension. Lookup or NoLookup: with or without LookupMode(true). The extension is in this app; an extension of another app is measured for the List
//   by SpCrossAppTests.al in this folder.
// Each test runs the same steps three times in a ModalPageHandler and asserts one cell: run 1 the steps (row shown and log after each), an action that reads
//   the view with Copy(Rec, true), OK, the action RunModal returns and the rows the caller gets; run 2 First() and the rows; run 3 Next() twice, the Boolean
//   set on the row, an action that reads the view and calls CurrPage.Update(false), OK.
// Log tokens: O OnOpenPage; a bare tag OnAfterGetRecord of that row; c:<tag> OnAfterGetCurrRecord; [<tag> and ]<tag> start and end of the header OnValidate;
//   {<tag> and }<tag> the same of the extension's field; S(<rows>) the action; v:<tag> the Boolean's OnValidate. Steps: ord, item, date, vend, cont = the header
//   fields; fsno, fsdoc = Filter.SetFilter of the test page; goto = GoToKey.
// Rows: A1..A5 order P1, B1..B5 order P2; item I<n>; date 2026-01-20 but A3 2026-01-15 and B4 2026-01-17; container C1 on A2, B2, B3.
// Measured on 27.5, 28.5 and 29.0 (first in a standalone app on BC 28.5, then by the CI run of this file's pull request):
//   - W, X, L and LX give the same cell for the same steps (the disabled field of X is not found: TestFieldNotFound). C shows the same rows, action rows, OK and RunModal results and caller rows as W. Its trigger logs differ by more than the c:<tag> tokens: declaring OnAfterGetCurrRecord also changes which rows OnAfterGetRecord runs for and when (extra runs at open, after a step, on GoToKey, First() and Next(); none where W reads a row again after the Boolean is set or after RunModal).
//   - A filter that leaves the row: the page stands on the next row of the new view after the old key, else on the one before it; the client reads the
//     rows from there to the end of the view, or upwards when it settled on the row before. The kind of filter (one value on a key field, a range on a
//     field in no key, the extension's filter, a second filter after a first) does not change this. A row that stays is read again with the whole view after it.
//   - The action and the caller get the rows of the new view. OK returns LookupOK, or OK without LookupMode.
//   - No row left: the page shows no row; with LookupMode the OK action is not found (TestActionNotFound) and RunModal returns LookupCancel; without it OK works.
//   - Filter.SetFilter of the test page before a header field: the page's SetRange clears it (same filter group); alone it settles like a page filter, with fewer reads.
// Not measured: Update(true); OnFindRecord/OnNextRecord; filter group 2; a subscriber to the integration event; more rows than one window; an extension of
//   another app on the Worksheet; BC versions before 27.

page 64350 "LT WR Lines W"
{
    PageType = Worksheet;
    SourceTable = "LT WR Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(VendorNoFld; VendorNo)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        SetFilters();
                    end;
                }
                field(OrderNoFld; OrderNo)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        SetFilters();
                    end;
                }
            }
            group(More)
            {
                field(ItemNoFld; ItemNo)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        SetFilters();
                    end;
                }
                field(PlannedDateFld; PlannedDate)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        SetFilters();
                    end;
                }
            }
            repeater(Lines)
            {
                field(Selected; LineSelected)
                {
                    ApplicationArea = All;
                    Editable = true;

                    trigger OnValidate()
                    begin
                        Log.Add('v:' + Rec.Tag);
                        if LineSelected then begin
                            TempSelected := Rec;
                            if TempSelected.Insert() then;
                        end else
                            if TempSelected.Get(Rec."Document No.", Rec."Line No.") then
                                TempSelected.Delete();
                    end;
                }
                field(Tag; Rec.Tag) { ApplicationArea = All; Editable = false; }
                field("Document No."; Rec."Document No.") { ApplicationArea = All; Editable = false; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; Editable = false; }
                field("No."; Rec."No.") { ApplicationArea = All; Editable = false; }
                field("Planned Receipt Date"; Rec."Planned Receipt Date") { ApplicationArea = All; Editable = false; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(SelectAllAction)
            {
                ApplicationArea = All;
                Caption = 'Select All';

                trigger OnAction()
                begin
                    SelectAll();
                end;
            }
            action(SelectAllUpdAction)
            {
                ApplicationArea = All;
                Caption = 'Select All And Update';

                trigger OnAction()
                begin
                    SelectAll();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        CurrPage.Editable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add(Rec.Tag);
        LineSelected := TempSelected.Get(Rec."Document No.", Rec."Line No.");
    end;

    var
        TempSelected: Record "LT WR Line" temporary;
        Log: Codeunit "LT WR Log";
        VendorNo: Code[20];
        OrderNo: Code[20];
        ItemNo: Code[20];
        PlannedDate: Date;
        LineSelected: Boolean;
        VendorIsSet: Boolean;

    procedure SetVendorNo(NewVendorNo: Code[20])
    begin
        VendorNo := NewVendorNo;
        VendorIsSet := NewVendorNo <> '';
    end;

    procedure SetLinesToDisplay(var TempLine: Record "LT WR Line" temporary)
    begin
        Rec.Copy(TempLine, true);
    end;

    procedure GetSelectedLines(var TempLine: Record "LT WR Line" temporary)
    begin
        TempLine.Copy(TempSelected, true);
    end;

    local procedure SelectAll()
    var
        TempLine: Record "LT WR Line" temporary;
        Seen: Text;
    begin
        TempLine.Copy(Rec, true);
        if TempLine.FindSet() then
            repeat
                Seen += TempLine.Tag + ',';
                if not TempSelected.Get(TempLine."Document No.", TempLine."Line No.") then begin
                    TempSelected := TempLine;
                    TempSelected.Insert();
                end;
            until TempLine.Next() = 0;
        Log.Add('S(' + Seen + ')');
    end;

    local procedure SetFilters()
    begin
        Log.Add('[' + Rec.Tag);
        Rec.SetRange(Rec."Document No.");
        Rec.SetRange(Rec."No.");
        Rec.SetRange(Rec."Planned Receipt Date");
        if not VendorIsSet then begin
            Rec.SetRange(Rec."Buy-from Vendor No.");
            if VendorNo <> '' then
                Rec.SetRange(Rec."Buy-from Vendor No.", VendorNo);
        end;
        if OrderNo <> '' then
            Rec.SetRange(Rec."Document No.", OrderNo);
        if ItemNo <> '' then
            Rec.SetRange(Rec."No.", ItemNo);
        if PlannedDate <> 0D then
            Rec.SetRange(Rec."Planned Receipt Date", 0D, PlannedDate);
        OnAfterSetFilter(Rec);
        CurrPage.Update(false);
        Log.Add(']' + Rec.Tag);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAfterSetFilter(var Line: Record "LT WR Line")
    begin
    end;
}

page 64351 "LT WR Lines X"
{
    PageType = Worksheet;
    SourceTable = "LT WR Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(VendorNoFld; VendorNo)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        SetFilters();
                    end;
                }
                field(OrderNoFld; OrderNo)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        SetFilters();
                    end;
                }
            }
            group(More)
            {
                field(ItemNoFld; ItemNo)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        SetFilters();
                    end;
                }
                field(PlannedDateFld; PlannedDate)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        SetFilters();
                    end;
                }
            }
            repeater(Lines)
            {
                field(Selected; LineSelected)
                {
                    ApplicationArea = All;
                    Editable = true;

                    trigger OnValidate()
                    begin
                        Log.Add('v:' + Rec.Tag);
                        if LineSelected then begin
                            TempSelected := Rec;
                            if TempSelected.Insert() then;
                        end else
                            if TempSelected.Get(Rec."Document No.", Rec."Line No.") then
                                TempSelected.Delete();
                    end;
                }
                field(Tag; Rec.Tag) { ApplicationArea = All; Editable = false; }
                field("Document No."; Rec."Document No.") { ApplicationArea = All; Editable = false; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; Editable = false; }
                field("No."; Rec."No.") { ApplicationArea = All; Editable = false; }
                field("Planned Receipt Date"; Rec."Planned Receipt Date") { ApplicationArea = All; Editable = false; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(SelectAllAction)
            {
                ApplicationArea = All;
                Caption = 'Select All';

                trigger OnAction()
                begin
                    SelectAll();
                end;
            }
            action(SelectAllUpdAction)
            {
                ApplicationArea = All;
                Caption = 'Select All And Update';

                trigger OnAction()
                begin
                    SelectAll();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        CurrPage.Editable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add(Rec.Tag);
        LineSelected := TempSelected.Get(Rec."Document No.", Rec."Line No.");
    end;

    var
        TempSelected: Record "LT WR Line" temporary;
        Log: Codeunit "LT WR Log";
        VendorNo: Code[20];
        OrderNo: Code[20];
        ItemNo: Code[20];
        PlannedDate: Date;
        LineSelected: Boolean;
        VendorIsSet: Boolean;

    procedure SetVendorNo(NewVendorNo: Code[20])
    begin
        VendorNo := NewVendorNo;
        VendorIsSet := NewVendorNo <> '';
    end;

    procedure SetLinesToDisplay(var TempLine: Record "LT WR Line" temporary)
    begin
        Rec.Copy(TempLine, true);
    end;

    procedure GetSelectedLines(var TempLine: Record "LT WR Line" temporary)
    begin
        TempLine.Copy(TempSelected, true);
    end;

    local procedure SelectAll()
    var
        TempLine: Record "LT WR Line" temporary;
        Seen: Text;
    begin
        TempLine.Copy(Rec, true);
        if TempLine.FindSet() then
            repeat
                Seen += TempLine.Tag + ',';
                if not TempSelected.Get(TempLine."Document No.", TempLine."Line No.") then begin
                    TempSelected := TempLine;
                    TempSelected.Insert();
                end;
            until TempLine.Next() = 0;
        Log.Add('S(' + Seen + ')');
    end;

    local procedure SetFilters()
    begin
        Log.Add('[' + Rec.Tag);
        Rec.SetRange(Rec."Document No.");
        Rec.SetRange(Rec."No.");
        Rec.SetRange(Rec."Planned Receipt Date");
        if not VendorIsSet then begin
            Rec.SetRange(Rec."Buy-from Vendor No.");
            if VendorNo <> '' then
                Rec.SetRange(Rec."Buy-from Vendor No.", VendorNo);
        end;
        if OrderNo <> '' then
            Rec.SetRange(Rec."Document No.", OrderNo);
        if ItemNo <> '' then
            Rec.SetRange(Rec."No.", ItemNo);
        if PlannedDate <> 0D then
            Rec.SetRange(Rec."Planned Receipt Date", 0D, PlannedDate);
        OnAfterSetFilter(Rec);
        CurrPage.Update(false);
        Log.Add(']' + Rec.Tag);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAfterSetFilter(var Line: Record "LT WR Line")
    begin
    end;
}

pageextension 64360 "LT WR Lines X Ext" extends "LT WR Lines X"
{
    layout
    {
        addlast(More)
        {
            field(ContainerNoFld; ContainerNo)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    ExtLog.Add('{' + Rec.Tag);
                    if ContainerNo = '' then
                        Rec.SetRange("LT WR Container No.")
                    else
                        Rec.SetRange("LT WR Container No.", ContainerNo);
                    CurrPage.Update(false);
                    ExtLog.Add('}' + Rec.Tag);
                end;
            }
        }
        modify(ItemNoFld)
        {
            Visible = false;
            Enabled = false;
        }
    }

    var
        ExtLog: Codeunit "LT WR Log";
        ContainerNo: Code[20];
}

page 64352 "LT WR Lines C"
{
    PageType = Worksheet;
    SourceTable = "LT WR Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(VendorNoFld; VendorNo)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        SetFilters();
                    end;
                }
                field(OrderNoFld; OrderNo)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        SetFilters();
                    end;
                }
            }
            group(More)
            {
                field(ItemNoFld; ItemNo)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        SetFilters();
                    end;
                }
                field(PlannedDateFld; PlannedDate)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        SetFilters();
                    end;
                }
            }
            repeater(Lines)
            {
                field(Selected; LineSelected)
                {
                    ApplicationArea = All;
                    Editable = true;

                    trigger OnValidate()
                    begin
                        Log.Add('v:' + Rec.Tag);
                        if LineSelected then begin
                            TempSelected := Rec;
                            if TempSelected.Insert() then;
                        end else
                            if TempSelected.Get(Rec."Document No.", Rec."Line No.") then
                                TempSelected.Delete();
                    end;
                }
                field(Tag; Rec.Tag) { ApplicationArea = All; Editable = false; }
                field("Document No."; Rec."Document No.") { ApplicationArea = All; Editable = false; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; Editable = false; }
                field("No."; Rec."No.") { ApplicationArea = All; Editable = false; }
                field("Planned Receipt Date"; Rec."Planned Receipt Date") { ApplicationArea = All; Editable = false; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(SelectAllAction)
            {
                ApplicationArea = All;
                Caption = 'Select All';

                trigger OnAction()
                begin
                    SelectAll();
                end;
            }
            action(SelectAllUpdAction)
            {
                ApplicationArea = All;
                Caption = 'Select All And Update';

                trigger OnAction()
                begin
                    SelectAll();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        CurrPage.Editable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add(Rec.Tag);
        LineSelected := TempSelected.Get(Rec."Document No.", Rec."Line No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('c:' + Rec.Tag);
    end;

    var
        TempSelected: Record "LT WR Line" temporary;
        Log: Codeunit "LT WR Log";
        VendorNo: Code[20];
        OrderNo: Code[20];
        ItemNo: Code[20];
        PlannedDate: Date;
        LineSelected: Boolean;
        VendorIsSet: Boolean;

    procedure SetVendorNo(NewVendorNo: Code[20])
    begin
        VendorNo := NewVendorNo;
        VendorIsSet := NewVendorNo <> '';
    end;

    procedure SetLinesToDisplay(var TempLine: Record "LT WR Line" temporary)
    begin
        Rec.Copy(TempLine, true);
    end;

    procedure GetSelectedLines(var TempLine: Record "LT WR Line" temporary)
    begin
        TempLine.Copy(TempSelected, true);
    end;

    local procedure SelectAll()
    var
        TempLine: Record "LT WR Line" temporary;
        Seen: Text;
    begin
        TempLine.Copy(Rec, true);
        if TempLine.FindSet() then
            repeat
                Seen += TempLine.Tag + ',';
                if not TempSelected.Get(TempLine."Document No.", TempLine."Line No.") then begin
                    TempSelected := TempLine;
                    TempSelected.Insert();
                end;
            until TempLine.Next() = 0;
        Log.Add('S(' + Seen + ')');
    end;

    local procedure SetFilters()
    begin
        Log.Add('[' + Rec.Tag);
        Rec.SetRange(Rec."Document No.");
        Rec.SetRange(Rec."No.");
        Rec.SetRange(Rec."Planned Receipt Date");
        if not VendorIsSet then begin
            Rec.SetRange(Rec."Buy-from Vendor No.");
            if VendorNo <> '' then
                Rec.SetRange(Rec."Buy-from Vendor No.", VendorNo);
        end;
        if OrderNo <> '' then
            Rec.SetRange(Rec."Document No.", OrderNo);
        if ItemNo <> '' then
            Rec.SetRange(Rec."No.", ItemNo);
        if PlannedDate <> 0D then
            Rec.SetRange(Rec."Planned Receipt Date", 0D, PlannedDate);
        OnAfterSetFilter(Rec);
        CurrPage.Update(false);
        Log.Add(']' + Rec.Tag);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAfterSetFilter(var Line: Record "LT WR Line")
    begin
    end;
}

page 64353 "LT WR Lines L"
{
    PageType = List;
    SourceTable = "LT WR Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(VendorNoFld; VendorNo)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        SetFilters();
                    end;
                }
                field(OrderNoFld; OrderNo)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        SetFilters();
                    end;
                }
            }
            group(More)
            {
                field(ItemNoFld; ItemNo)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        SetFilters();
                    end;
                }
                field(PlannedDateFld; PlannedDate)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        SetFilters();
                    end;
                }
            }
            repeater(Lines)
            {
                field(Selected; LineSelected)
                {
                    ApplicationArea = All;
                    Editable = true;

                    trigger OnValidate()
                    begin
                        Log.Add('v:' + Rec.Tag);
                        if LineSelected then begin
                            TempSelected := Rec;
                            if TempSelected.Insert() then;
                        end else
                            if TempSelected.Get(Rec."Document No.", Rec."Line No.") then
                                TempSelected.Delete();
                    end;
                }
                field(Tag; Rec.Tag) { ApplicationArea = All; Editable = false; }
                field("Document No."; Rec."Document No.") { ApplicationArea = All; Editable = false; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; Editable = false; }
                field("No."; Rec."No.") { ApplicationArea = All; Editable = false; }
                field("Planned Receipt Date"; Rec."Planned Receipt Date") { ApplicationArea = All; Editable = false; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(SelectAllAction)
            {
                ApplicationArea = All;
                Caption = 'Select All';

                trigger OnAction()
                begin
                    SelectAll();
                end;
            }
            action(SelectAllUpdAction)
            {
                ApplicationArea = All;
                Caption = 'Select All And Update';

                trigger OnAction()
                begin
                    SelectAll();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        CurrPage.Editable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add(Rec.Tag);
        LineSelected := TempSelected.Get(Rec."Document No.", Rec."Line No.");
    end;

    var
        TempSelected: Record "LT WR Line" temporary;
        Log: Codeunit "LT WR Log";
        VendorNo: Code[20];
        OrderNo: Code[20];
        ItemNo: Code[20];
        PlannedDate: Date;
        LineSelected: Boolean;
        VendorIsSet: Boolean;

    procedure SetVendorNo(NewVendorNo: Code[20])
    begin
        VendorNo := NewVendorNo;
        VendorIsSet := NewVendorNo <> '';
    end;

    procedure SetLinesToDisplay(var TempLine: Record "LT WR Line" temporary)
    begin
        Rec.Copy(TempLine, true);
    end;

    procedure GetSelectedLines(var TempLine: Record "LT WR Line" temporary)
    begin
        TempLine.Copy(TempSelected, true);
    end;

    local procedure SelectAll()
    var
        TempLine: Record "LT WR Line" temporary;
        Seen: Text;
    begin
        TempLine.Copy(Rec, true);
        if TempLine.FindSet() then
            repeat
                Seen += TempLine.Tag + ',';
                if not TempSelected.Get(TempLine."Document No.", TempLine."Line No.") then begin
                    TempSelected := TempLine;
                    TempSelected.Insert();
                end;
            until TempLine.Next() = 0;
        Log.Add('S(' + Seen + ')');
    end;

    local procedure SetFilters()
    begin
        Log.Add('[' + Rec.Tag);
        Rec.SetRange(Rec."Document No.");
        Rec.SetRange(Rec."No.");
        Rec.SetRange(Rec."Planned Receipt Date");
        if not VendorIsSet then begin
            Rec.SetRange(Rec."Buy-from Vendor No.");
            if VendorNo <> '' then
                Rec.SetRange(Rec."Buy-from Vendor No.", VendorNo);
        end;
        if OrderNo <> '' then
            Rec.SetRange(Rec."Document No.", OrderNo);
        if ItemNo <> '' then
            Rec.SetRange(Rec."No.", ItemNo);
        if PlannedDate <> 0D then
            Rec.SetRange(Rec."Planned Receipt Date", 0D, PlannedDate);
        OnAfterSetFilter(Rec);
        CurrPage.Update(false);
        Log.Add(']' + Rec.Tag);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAfterSetFilter(var Line: Record "LT WR Line")
    begin
    end;
}

page 64354 "LT WR Lines LX"
{
    PageType = List;
    SourceTable = "LT WR Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(VendorNoFld; VendorNo)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        SetFilters();
                    end;
                }
                field(OrderNoFld; OrderNo)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        SetFilters();
                    end;
                }
            }
            group(More)
            {
                field(ItemNoFld; ItemNo)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        SetFilters();
                    end;
                }
                field(PlannedDateFld; PlannedDate)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        SetFilters();
                    end;
                }
            }
            repeater(Lines)
            {
                field(Selected; LineSelected)
                {
                    ApplicationArea = All;
                    Editable = true;

                    trigger OnValidate()
                    begin
                        Log.Add('v:' + Rec.Tag);
                        if LineSelected then begin
                            TempSelected := Rec;
                            if TempSelected.Insert() then;
                        end else
                            if TempSelected.Get(Rec."Document No.", Rec."Line No.") then
                                TempSelected.Delete();
                    end;
                }
                field(Tag; Rec.Tag) { ApplicationArea = All; Editable = false; }
                field("Document No."; Rec."Document No.") { ApplicationArea = All; Editable = false; }
                field("Line No."; Rec."Line No.") { ApplicationArea = All; Editable = false; }
                field("No."; Rec."No.") { ApplicationArea = All; Editable = false; }
                field("Planned Receipt Date"; Rec."Planned Receipt Date") { ApplicationArea = All; Editable = false; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(SelectAllAction)
            {
                ApplicationArea = All;
                Caption = 'Select All';

                trigger OnAction()
                begin
                    SelectAll();
                end;
            }
            action(SelectAllUpdAction)
            {
                ApplicationArea = All;
                Caption = 'Select All And Update';

                trigger OnAction()
                begin
                    SelectAll();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        CurrPage.Editable := true;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add(Rec.Tag);
        LineSelected := TempSelected.Get(Rec."Document No.", Rec."Line No.");
    end;

    var
        TempSelected: Record "LT WR Line" temporary;
        Log: Codeunit "LT WR Log";
        VendorNo: Code[20];
        OrderNo: Code[20];
        ItemNo: Code[20];
        PlannedDate: Date;
        LineSelected: Boolean;
        VendorIsSet: Boolean;

    procedure SetVendorNo(NewVendorNo: Code[20])
    begin
        VendorNo := NewVendorNo;
        VendorIsSet := NewVendorNo <> '';
    end;

    procedure SetLinesToDisplay(var TempLine: Record "LT WR Line" temporary)
    begin
        Rec.Copy(TempLine, true);
    end;

    procedure GetSelectedLines(var TempLine: Record "LT WR Line" temporary)
    begin
        TempLine.Copy(TempSelected, true);
    end;

    local procedure SelectAll()
    var
        TempLine: Record "LT WR Line" temporary;
        Seen: Text;
    begin
        TempLine.Copy(Rec, true);
        if TempLine.FindSet() then
            repeat
                Seen += TempLine.Tag + ',';
                if not TempSelected.Get(TempLine."Document No.", TempLine."Line No.") then begin
                    TempSelected := TempLine;
                    TempSelected.Insert();
                end;
            until TempLine.Next() = 0;
        Log.Add('S(' + Seen + ')');
    end;

    local procedure SetFilters()
    begin
        Log.Add('[' + Rec.Tag);
        Rec.SetRange(Rec."Document No.");
        Rec.SetRange(Rec."No.");
        Rec.SetRange(Rec."Planned Receipt Date");
        if not VendorIsSet then begin
            Rec.SetRange(Rec."Buy-from Vendor No.");
            if VendorNo <> '' then
                Rec.SetRange(Rec."Buy-from Vendor No.", VendorNo);
        end;
        if OrderNo <> '' then
            Rec.SetRange(Rec."Document No.", OrderNo);
        if ItemNo <> '' then
            Rec.SetRange(Rec."No.", ItemNo);
        if PlannedDate <> 0D then
            Rec.SetRange(Rec."Planned Receipt Date", 0D, PlannedDate);
        OnAfterSetFilter(Rec);
        CurrPage.Update(false);
        Log.Add(']' + Rec.Tag);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnAfterSetFilter(var Line: Record "LT WR Line")
    begin
    end;
}

pageextension 64361 "LT WR Lines LX Ext" extends "LT WR Lines LX"
{
    layout
    {
        addlast(More)
        {
            field(ContainerNoFld; ContainerNo)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    ExtLog.Add('{' + Rec.Tag);
                    if ContainerNo = '' then
                        Rec.SetRange("LT WR Container No.")
                    else
                        Rec.SetRange("LT WR Container No.", ContainerNo);
                    CurrPage.Update(false);
                    ExtLog.Add('}' + Rec.Tag);
                end;
            }
        }
        modify(ItemNoFld)
        {
            Visible = false;
            Enabled = false;
        }
    }

    var
        ExtLog: Codeunit "LT WR Log";
        ContainerNo: Code[20];
}
