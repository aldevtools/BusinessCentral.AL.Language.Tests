// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-setselectionfilter-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT Composite (60001), SH Trace (codeunit 53001)
// The pages of writer NCR; the cells and their header are in codeunit 95661 "LT SFL Tests" (SelectionFilterLinkedPartNoRow.al).

// local object: the lines of the variants whose part is sorted by a secondary key; ALT Composite has none
table 84939 "PAG NoCurr Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Doc; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; Cust; Integer) { }
        field(4; Kind; Text[10]) { }
    }

    keys
    {
        key(PK; Doc, "Line No.") { Clustered = true; }
        key(CustKey; Cust) { }
    }
}

// local object: the host of variant NoCurr: pages 95676-95678 with only OnAfterGetCurrRecord left out of the parts
page 84927 "PAG NoCurr Host"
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
            part(ShptPart; "PAG NoCurr Shpt")
            {
                ApplicationArea = All;
                SubPageLink = Key1 = field("Entry No.");
                Visible = ShptVisible;
            }
            part(InvPart; "PAG NoCurr Inv")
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

// local object: the shipment part of variant NoCurr; its set of triggers is what is measured
page 84928 "PAG NoCurr Shpt"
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

// local object: the invoice part of variant NoCurr; its set of triggers is what is measured
page 84929 "PAG NoCurr Inv"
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

// local object: the host of variant SortKey: OnAfterGetCurrRecord kept, but the part is linked by a field outside the primary key and sorted by the secondary key on it
page 84930 "PAG SortKey Host"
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
            part(ShptPart; "PAG SortKey Shpt")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                SubPageView = sorting(Cust);
                Visible = ShptVisible;
            }
            part(InvPart; "PAG SortKey Inv")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                SubPageView = sorting(Cust);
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
        Sel: Record "PAG NoCurr Line";
        Result: Text;
    begin
        if PartNo = 0 then
            CurrPage.ShptPart.Page.GetSelected(Sel)
        else
            CurrPage.InvPart.Page.GetSelected(Sel);
        Result := Format(Sel.Count()) + '|' + Sel.GetFilters();
        if Sel.FindFirst() then
            Result += '|' + Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.");
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Option "Posted Shipments","Posted Invoices";
        ShptVisible: Boolean;
        InvVisible: Boolean;
}

// local object: the shipment part of variant SortKey; its set of triggers is what is measured
page 84931 "PAG SortKey Shpt"
{
    PageType = ListPart;
    SourceTable = "PAG NoCurr Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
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

    procedure GetSelected(var Sel: Record "PAG NoCurr Line")
    begin
        Sel.Copy(Rec);
        CurrPage.SetSelectionFilter(Sel);
    end;

    local procedure RowKey(): Text
    begin
        exit(Format(Rec.Cust) + '/' + Rec.Doc + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Guard: Boolean;
}

// local object: the invoice part of variant SortKey; its set of triggers is what is measured
page 84932 "PAG SortKey Inv"
{
    PageType = ListPart;
    SourceTable = "PAG NoCurr Line";
    SourceTableView = where(Kind = const('I'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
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

    procedure GetSelected(var Sel: Record "PAG NoCurr Line")
    begin
        Sel.Copy(Rec);
        CurrPage.SetSelectionFilter(Sel);
    end;

    local procedure RowKey(): Text
    begin
        exit(Format(Rec.Cust) + '/' + Rec.Doc + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Guard: Boolean;
}

// local object: the host of variant BaseShape: the facts of page 5850 together: no OnAfterGetCurrRecord, the secondary key, the guard of the part of the old menu switched off, a host that cannot insert, modify or delete and that filters its Rec in OnOpenPage
page 84933 "PAG BaseShape Host"
{
    PageType = ListPlus;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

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
            part(ShptPart; "PAG BaseShape Shpt")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                SubPageView = sorting(Cust);
                Visible = ShptVisible;
            }
            part(InvPart; "PAG BaseShape Inv")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Entry No.");
                SubPageView = sorting(Cust);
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
        if Log.Answer('ssg.openguard') then begin
            Menu := Menu::"Posted Invoices";
            ChangeSubMenu(Menu);
        end;
        Rec.SetRange("Entry No.", Rec."Entry No.");
    end;

    local procedure ChangeSubMenu(NewMenu: Integer)
    begin
        if OldMenu <> NewMenu then
            SetSubMenu(OldMenu, false);
        SetSubMenu(NewMenu, true);
        OldMenu := NewMenu;
    end;

    local procedure SetSubMenu(MenuNo: Integer; Show: Boolean)
    begin
        if MenuNo = 0 then begin
            ShptVisible := Show;
            CurrPage.ShptPart.Page.Initialize(Show);
        end else begin
            InvVisible := Show;
            CurrPage.InvPart.Page.Initialize(Show);
        end;
    end;

    procedure CurrentMenu(): Integer
    begin
        exit(Menu);
    end;

    procedure SelText(PartNo: Integer): Text
    var
        Sel: Record "PAG NoCurr Line";
        Result: Text;
    begin
        if PartNo = 0 then
            CurrPage.ShptPart.Page.GetSelected(Sel)
        else
            CurrPage.InvPart.Page.GetSelected(Sel);
        Result := Format(Sel.Count()) + '|' + Sel.GetFilters();
        if Sel.FindFirst() then
            Result += '|' + Format(Sel.Cust) + '/' + Sel.Doc + '/' + Format(Sel."Line No.");
        exit(Result);
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Option "Posted Shipments","Posted Invoices";
        ShptVisible: Boolean;
        InvVisible: Boolean;
        OldMenu: Integer;
}

// local object: the shipment part of variant BaseShape; its set of triggers is what is measured
page 84934 "PAG BaseShape Shpt"
{
    PageType = ListPart;
    SourceTable = "PAG NoCurr Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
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

    procedure Initialize(NewGuard: Boolean)
    begin
        Guard := NewGuard;
        Log.Add('SInit ' + Format(NewGuard));
    end;

    procedure GetSelected(var Sel: Record "PAG NoCurr Line")
    begin
        Sel.Copy(Rec);
        CurrPage.SetSelectionFilter(Sel);
    end;

    local procedure RowKey(): Text
    begin
        exit(Format(Rec.Cust) + '/' + Rec.Doc + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Guard: Boolean;
}

// local object: the invoice part of variant BaseShape; its set of triggers is what is measured
page 84935 "PAG BaseShape Inv"
{
    PageType = ListPart;
    SourceTable = "PAG NoCurr Line";
    SourceTableView = where(Kind = const('I'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(CustNo; Rec.Cust) { ApplicationArea = All; }
                field(DocNo; Rec.Doc) { ApplicationArea = All; }
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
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

    procedure Initialize(NewGuard: Boolean)
    begin
        Guard := NewGuard;
        Log.Add('IInit ' + Format(NewGuard));
    end;

    procedure GetSelected(var Sel: Record "PAG NoCurr Line")
    begin
        Sel.Copy(Rec);
        CurrPage.SetSelectionFilter(Sel);
    end;

    local procedure RowKey(): Text
    begin
        exit(Format(Rec.Cust) + '/' + Rec.Doc + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Guard: Boolean;
}

// local object: the host of variant PlainNoCurr: parts with OnAfterGetRecord only, so without a guard
page 84936 "PAG PlainNoCurr Host"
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
            part(ShptPart; "PAG PlainNoCurr Shpt")
            {
                ApplicationArea = All;
                SubPageLink = Key1 = field("Entry No.");
                Visible = ShptVisible;
            }
            part(InvPart; "PAG PlainNoCurr Inv")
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

// local object: the shipment part of variant PlainNoCurr; its set of triggers is what is measured
page 84937 "PAG PlainNoCurr Shpt"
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

    trigger OnAfterGetRecord()
    begin
        Log.Add('SR ' + RowKey());
    end;

    procedure Initialize(NewGuard: Boolean)
    begin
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
}

// local object: the invoice part of variant PlainNoCurr; its set of triggers is what is measured
page 84938 "PAG PlainNoCurr Inv"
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

    trigger OnAfterGetRecord()
    begin
        Log.Add('IR ' + RowKey());
    end;

    procedure Initialize(NewGuard: Boolean)
    begin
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
}
