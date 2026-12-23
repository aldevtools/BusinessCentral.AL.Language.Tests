// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-setselectionfilter-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Composite (60001), SH Trace (codeunit 53001)
// The pages of writer SSG; the cells and their header are at the end of codeunit 95661 "LT SFL Tests" (SelectionFilterLinkedPartNoRow.al).

// local object: a ListPlus host of writer SSG with two linked ListParts over ALT Composite (Key1 = the host row), a menu field whose
// OnValidate calls the chosen part's Initialize(true), an OnOpenPage that does the same for the invoice part when the cell asks
// (SH Trace answer 'ssg.openguard'), an OnOpenPage that only makes both parts visible without Initialize (answer 'ssg.showparts'),
// and the procedures a page variable calls after RunModal (the shape of Base Application page 5850).
page 95676 "PG SSG Host"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(MenuCtl; Menu)
                {
                    ApplicationArea = All;
                    Caption = 'Menu';

                    trigger OnValidate()
                    begin
                        Log.Add('HValidate ' + Format(Menu, 0, 9));
                        ChangeSubMenu(Menu);
                    end;
                }
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
            }
            part(ShptPart; "PG SSG Shpt Part")
            {
                ApplicationArea = All;
                SubPageLink = Key1 = field("Entry No.");
                Visible = ShptVisible;
            }
            part(InvPart; "PG SSG Inv Part")
            {
                ApplicationArea = All;
                SubPageLink = Key1 = field("Entry No.");
                Visible = InvVisible;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Capture)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('HCapture ' + SelText(Menu));
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('HOpen');
        if Log.Answer('ssg.showparts') then begin
            ShptVisible := true;
            InvVisible := true;
            Log.Add('HShow');
        end;
        if Log.Answer('ssg.openguard') then begin
            Menu := Menu::"Posted Invoices";
            ChangeSubMenu(Menu);
        end;
    end;

    local procedure ChangeSubMenu(NewMenu: Integer)
    begin
        ShptVisible := NewMenu = 0;
        InvVisible := NewMenu = 1;
        if NewMenu = 0 then
            CurrPage.ShptPart.Page.Initialize(true)
        else
            CurrPage.InvPart.Page.Initialize(true);
    end;

    procedure CurrentMenu(): Integer
    begin
        exit(Menu);
    end;

    procedure SelText(PartNo: Integer): Text
    var
        Sel: Record "ALT Composite";
        Result: Text;
    begin
        if PartNo = 0 then
            CurrPage.ShptPart.Page.GetSelected(Sel)
        else
            CurrPage.InvPart.Page.GetSelected(Sel);
        Result := Format(Sel.Count()) + '|' + Sel.GetFilters();
        if Sel.FindFirst() then
            Result += '|' + Format(Sel.Key1) + '/' + Sel.Key2 + '/' + Format(Sel.Key3);
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Option "Posted Shipments","Posted Invoices";
        ShptVisible: Boolean;
        InvVisible: Boolean;
}

// local object: a linked ListPart of writer SSG whose OnFindRecord is guarded by a page global that only the part procedure
// Initialize sets (the shape of Base Application page 5851); every row trigger is logged to SH Trace as S<trigger>.
page 95677 "PG SSG Shpt Part"
{
    PageType = ListPart;
    SourceTable = "ALT Composite";
    SourceTableView = where(Value1 = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Key1) { ApplicationArea = All; }
                field(DocNo; Rec.Key2) { ApplicationArea = All; }
                field(LineNo; Rec.Key3) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        if not Guard then begin
            Log.Add('SF' + Which + ' off');
            exit(false);
        end;
        Found := Rec.Find(Which);
        Log.Add('SF' + Which + ' ' + Format(Found) + ' ' + RowKey());
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('SN' + Format(Steps) + '=' + Format(Moved) + ' ' + RowKey());
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('SR ' + RowKey());
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('SC ' + RowKey());
    end;

    procedure Initialize(NewGuard: Boolean)
    begin
        Guard := NewGuard;
        Log.Add('SInit ' + Format(NewGuard));
    end;

    procedure GetSelected(var Sel: Record "ALT Composite")
    begin
        Sel.Copy(Rec);
        CurrPage.SetSelectionFilter(Sel);
    end;

    local procedure RowKey(): Text
    begin
        exit(Format(Rec.Key1) + '/' + Rec.Key2 + '/' + Format(Rec.Key3));
    end;

    var
        Log: Codeunit "SH Trace";
        Guard: Boolean;
}

// local object: a linked ListPart of writer SSG whose OnFindRecord is guarded by a page global that only the part procedure
// Initialize sets (the shape of Base Application page 5852); every row trigger is logged to SH Trace as I<trigger>.
page 95678 "PG SSG Inv Part"
{
    PageType = ListPart;
    SourceTable = "ALT Composite";
    SourceTableView = where(Value1 = const('I'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Key1) { ApplicationArea = All; }
                field(DocNo; Rec.Key2) { ApplicationArea = All; }
                field(LineNo; Rec.Key3) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        if not Guard then begin
            Log.Add('IF' + Which + ' off');
            exit(false);
        end;
        Found := Rec.Find(Which);
        Log.Add('IF' + Which + ' ' + Format(Found) + ' ' + RowKey());
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('IN' + Format(Steps) + '=' + Format(Moved) + ' ' + RowKey());
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('IR ' + RowKey());
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('IC ' + RowKey());
    end;

    procedure Initialize(NewGuard: Boolean)
    begin
        Guard := NewGuard;
        Log.Add('IInit ' + Format(NewGuard));
    end;

    procedure GetSelected(var Sel: Record "ALT Composite")
    begin
        Sel.Copy(Rec);
        CurrPage.SetSelectionFilter(Sel);
    end;

    local procedure RowKey(): Text
    begin
        exit(Format(Rec.Key1) + '/' + Rec.Key2 + '/' + Format(Rec.Key3));
    end;

    var
        Log: Codeunit "SH Trace";
        Guard: Boolean;
}
