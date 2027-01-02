// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-setselectionfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), SH Trace (53001); the LT R4N tables, data codeunit and pages of the SelectionFilterNoRowRound4*.al files
// Probe (al-runner 12054, 12055): the second linked part sorts by Cust, the field its SubPageLink binds, ascending (KA) or
// descending (KD). G = the test filters the second part first. P1 = OnAfterGetRecord, P2 = find triggers, P3 = both.
// The last number of a test name is the row count: 1, 2, 3 or 20.

// local object: the linked part with the PartSel action; its Editable and triggers are what is measured
page 76749 "LT R4N KAPP3E P"
{
    PageType = ListPart;
    SourceTable = "LT R4N Line";
    SourceTableView = where(Kind = const('S'));
    Editable = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PartAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('pAct');
                end;
            }
            action(PartSel)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('sel');
                    Log.Add('=' + Selection());
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R4N Line";
    begin
        CurrPage.SetSelectionFilter(Sel);
        exit(Format(Sel.Count()) + '~' + Sel.GetFilters());
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the linked part with the PartSel action; its Editable and triggers are what is measured
page 76750 "LT R4N KAPP3E P2"
{
    PageType = ListPart;
    SourceTable = "LT R4N Line";
    SourceTableView = sorting(Cust) where(Kind = const('S'));
    Editable = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PartAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('2pAct');
                end;
            }
            action(PartSel)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('2sel');
                    Log.Add('2=' + Selection());
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('2R' + Format(Rec."Line No."));
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('2F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('2N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R4N Line";
    begin
        CurrPage.SetSelectionFilter(Sel);
        exit(Format(Sel.Count()) + '~' + Sel.GetFilters());
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of the two parts
page 76751 "LT R4N KAPP3E H"
{
    PageType = ListPlus;
    SourceTable = "LT R4N Head";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = true;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
                field(MenuCtl; Menu)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('hVal');
                    end;
                }
                field(Fld; Rec.Note) { ApplicationArea = All; }
                field(LinkFld; Rec."Link No.") { ApplicationArea = All; }
            }
            part(Lines; "LT R4N KAPP3E P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R4N KAPP3E P2")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('hAct');
                end;
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R4N Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
}

// local object: the linked part with the PartSel action; its Editable and triggers are what is measured
page 76752 "LT R4N KDPP3E P"
{
    PageType = ListPart;
    SourceTable = "LT R4N Line";
    SourceTableView = where(Kind = const('S'));
    Editable = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PartAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('pAct');
                end;
            }
            action(PartSel)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('sel');
                    Log.Add('=' + Selection());
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R4N Line";
    begin
        CurrPage.SetSelectionFilter(Sel);
        exit(Format(Sel.Count()) + '~' + Sel.GetFilters());
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the linked part with the PartSel action; its Editable and triggers are what is measured
page 76753 "LT R4N KDPP3E P2"
{
    PageType = ListPart;
    SourceTable = "LT R4N Line";
    SourceTableView = sorting(Cust) order(descending) where(Kind = const('S'));
    Editable = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PartAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('2pAct');
                end;
            }
            action(PartSel)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('2sel');
                    Log.Add('2=' + Selection());
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('2R' + Format(Rec."Line No."));
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('2F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('2N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R4N Line";
    begin
        CurrPage.SetSelectionFilter(Sel);
        exit(Format(Sel.Count()) + '~' + Sel.GetFilters());
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of the two parts
page 76754 "LT R4N KDPP3E H"
{
    PageType = ListPlus;
    SourceTable = "LT R4N Head";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = true;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
                field(MenuCtl; Menu)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('hVal');
                    end;
                }
                field(Fld; Rec.Note) { ApplicationArea = All; }
                field(LinkFld; Rec."Link No.") { ApplicationArea = All; }
            }
            part(Lines; "LT R4N KDPP3E P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R4N KDPP3E P2")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('hAct');
                end;
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R4N Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
}

// local object: the linked part with the PartSel action; its Editable and triggers are what is measured
page 76755 "LT R4N KDPP3R P"
{
    PageType = ListPart;
    SourceTable = "LT R4N Line";
    SourceTableView = where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PartAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('pAct');
                end;
            }
            action(PartSel)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('sel');
                    Log.Add('=' + Selection());
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R4N Line";
    begin
        CurrPage.SetSelectionFilter(Sel);
        exit(Format(Sel.Count()) + '~' + Sel.GetFilters());
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the linked part with the PartSel action; its Editable and triggers are what is measured
page 76756 "LT R4N KDPP3R P2"
{
    PageType = ListPart;
    SourceTable = "LT R4N Line";
    SourceTableView = sorting(Cust) order(descending) where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PartAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('2pAct');
                end;
            }
            action(PartSel)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('2sel');
                    Log.Add('2=' + Selection());
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('2R' + Format(Rec."Line No."));
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('2F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('2N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R4N Line";
    begin
        CurrPage.SetSelectionFilter(Sel);
        exit(Format(Sel.Count()) + '~' + Sel.GetFilters());
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of the two parts
page 76757 "LT R4N KDPP3R H"
{
    PageType = ListPlus;
    SourceTable = "LT R4N Head";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = true;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
                field(MenuCtl; Menu)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('hVal');
                    end;
                }
                field(Fld; Rec.Note) { ApplicationArea = All; }
                field(LinkFld; Rec."Link No.") { ApplicationArea = All; }
            }
            part(Lines; "LT R4N KDPP3R P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R4N KDPP3R P2")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('hAct');
                end;
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R4N Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
}

// local object: the linked part with the PartSel action; its Editable and triggers are what is measured
page 76758 "LT R4N KDPP2E P"
{
    PageType = ListPart;
    SourceTable = "LT R4N Line";
    SourceTableView = where(Kind = const('S'));
    Editable = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PartAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('pAct');
                end;
            }
            action(PartSel)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('sel');
                    Log.Add('=' + Selection());
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R4N Line";
    begin
        CurrPage.SetSelectionFilter(Sel);
        exit(Format(Sel.Count()) + '~' + Sel.GetFilters());
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the linked part with the PartSel action; its Editable and triggers are what is measured
page 76759 "LT R4N KDPP2E P2"
{
    PageType = ListPart;
    SourceTable = "LT R4N Line";
    SourceTableView = sorting(Cust) order(descending) where(Kind = const('S'));
    Editable = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PartAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('2pAct');
                end;
            }
            action(PartSel)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('2sel');
                    Log.Add('2=' + Selection());
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('2F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('2N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R4N Line";
    begin
        CurrPage.SetSelectionFilter(Sel);
        exit(Format(Sel.Count()) + '~' + Sel.GetFilters());
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of the two parts
page 76760 "LT R4N KDPP2E H"
{
    PageType = ListPlus;
    SourceTable = "LT R4N Head";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = true;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
                field(MenuCtl; Menu)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('hVal');
                    end;
                }
                field(Fld; Rec.Note) { ApplicationArea = All; }
                field(LinkFld; Rec."Link No.") { ApplicationArea = All; }
            }
            part(Lines; "LT R4N KDPP2E P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R4N KDPP2E P2")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('hAct');
                end;
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R4N Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
}

// local object: the linked part with the PartSel action; its Editable and triggers are what is measured
page 76761 "LT R4N KDPP1E P"
{
    PageType = ListPart;
    SourceTable = "LT R4N Line";
    SourceTableView = where(Kind = const('S'));
    Editable = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PartAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('pAct');
                end;
            }
            action(PartSel)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('sel');
                    Log.Add('=' + Selection());
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R4N Line";
    begin
        CurrPage.SetSelectionFilter(Sel);
        exit(Format(Sel.Count()) + '~' + Sel.GetFilters());
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the linked part with the PartSel action; its Editable and triggers are what is measured
page 76762 "LT R4N KDPP1E P2"
{
    PageType = ListPart;
    SourceTable = "LT R4N Line";
    SourceTableView = sorting(Cust) order(descending) where(Kind = const('S'));
    Editable = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PartAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('2pAct');
                end;
            }
            action(PartSel)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('2sel');
                    Log.Add('2=' + Selection());
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('2R' + Format(Rec."Line No."));
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R4N Line";
    begin
        CurrPage.SetSelectionFilter(Sel);
        exit(Format(Sel.Count()) + '~' + Sel.GetFilters());
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of the two parts
page 76763 "LT R4N KDPP1E H"
{
    PageType = ListPlus;
    SourceTable = "LT R4N Head";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = true;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
                field(MenuCtl; Menu)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('hVal');
                    end;
                }
                field(Fld; Rec.Note) { ApplicationArea = All; }
                field(LinkFld; Rec."Link No.") { ApplicationArea = All; }
            }
            part(Lines; "LT R4N KDPP1E P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R4N KDPP1E P2")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('hAct');
                end;
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R4N Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
}

// local object: the linked part with the PartSel action; its Editable and triggers are what is measured
page 76764 "LT R4N KAPP1E P"
{
    PageType = ListPart;
    SourceTable = "LT R4N Line";
    SourceTableView = where(Kind = const('S'));
    Editable = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PartAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('pAct');
                end;
            }
            action(PartSel)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('sel');
                    Log.Add('=' + Selection());
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R4N Line";
    begin
        CurrPage.SetSelectionFilter(Sel);
        exit(Format(Sel.Count()) + '~' + Sel.GetFilters());
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the linked part with the PartSel action; its Editable and triggers are what is measured
page 76786 "LT R4N KAPP1E P2"
{
    PageType = ListPart;
    SourceTable = "LT R4N Line";
    SourceTableView = sorting(Cust) where(Kind = const('S'));
    Editable = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PartAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('2pAct');
                end;
            }
            action(PartSel)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('2sel');
                    Log.Add('2=' + Selection());
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('2R' + Format(Rec."Line No."));
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R4N Line";
    begin
        CurrPage.SetSelectionFilter(Sel);
        exit(Format(Sel.Count()) + '~' + Sel.GetFilters());
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of the two parts
page 76787 "LT R4N KAPP1E H"
{
    PageType = ListPlus;
    SourceTable = "LT R4N Head";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = true;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
                field(MenuCtl; Menu)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('hVal');
                    end;
                }
                field(Fld; Rec.Note) { ApplicationArea = All; }
                field(LinkFld; Rec."Link No.") { ApplicationArea = All; }
            }
            part(Lines; "LT R4N KAPP1E P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R4N KAPP1E P2")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('hAct');
                end;
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R4N Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
}

// local object: the linked part with the PartSel action; its Editable and triggers are what is measured
page 76788 "LT R4N KAPP2E P"
{
    PageType = ListPart;
    SourceTable = "LT R4N Line";
    SourceTableView = where(Kind = const('S'));
    Editable = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PartAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('pAct');
                end;
            }
            action(PartSel)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('sel');
                    Log.Add('=' + Selection());
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R4N Line";
    begin
        CurrPage.SetSelectionFilter(Sel);
        exit(Format(Sel.Count()) + '~' + Sel.GetFilters());
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the linked part with the PartSel action; its Editable and triggers are what is measured
page 76789 "LT R4N KAPP2E P2"
{
    PageType = ListPart;
    SourceTable = "LT R4N Line";
    SourceTableView = sorting(Cust) where(Kind = const('S'));
    Editable = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PartAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('2pAct');
                end;
            }
            action(PartSel)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('2sel');
                    Log.Add('2=' + Selection());
                end;
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('2F' + Which + ':' + Format(Found, 0, 2) + Format(Rec."Line No."));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('2N' + Format(Steps) + '=' + Format(Moved) + ':' + Format(Rec."Line No."));
        exit(Moved);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R4N Line";
    begin
        CurrPage.SetSelectionFilter(Sel);
        exit(Format(Sel.Count()) + '~' + Sel.GetFilters());
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of the two parts
page 76790 "LT R4N KAPP2E H"
{
    PageType = ListPlus;
    SourceTable = "LT R4N Head";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = true;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
                field(MenuCtl; Menu)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('hVal');
                    end;
                }
                field(Fld; Rec.Note) { ApplicationArea = All; }
                field(LinkFld; Rec."Link No.") { ApplicationArea = All; }
            }
            part(Lines; "LT R4N KAPP2E P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R4N KAPP2E P2")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostAct)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('hAct');
                end;
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R4N Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
}

// local object: first call on a second linked part that sorts by the field its SubPageLink binds
codeunit 76024 "SFR4 Link Key Part Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;
        RowCount: Integer;

    [ModalPageHandler]
    procedure ModalHandlerKAPP3E(var Host: TestPage "LT R4N KAPP3E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlayKAPP3E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlayKAPP3E(var Host: TestPage "LT R4N KAPP3E H"; Step: Text; var Res: Text)
    begin
        case Step of
            'F':
                Host.Lines.Filter.SetFilter(Doc, 'S1');
            'F*':
                Host.Lines.Filter.SetFilter(Doc, 'S*');
            'V':
                Res := '=' + Host.Lines.LineNo.Value();
            'H':
                Res := '=' + Host.RowNo.Value();
            'FIRST':
                Res := '=' + Format(Host.Lines.First(), 0, 2);
            'NEXT':
                Res := '=' + Format(Host.Lines.Next(), 0, 2);
            'PREV':
                Res := '=' + Format(Host.Lines.Previous(), 0, 2);
            'LAST':
                Res := '=' + Format(Host.Lines.Last(), 0, 2);
            'GTK':
                Res := '=' + Format(Host.Lines.GoToKey('S1', RowCount), 0, 2);
            'PE':
                Res := '=' + Format(Host.Lines.LineNo.Editable(), 0, 2);
            'PC':
                Res := '=' + Host.Lines.LineNo.Caption();
            'HACT':
                Host.HostAct.Invoke();
            'PACT':
                Host.Lines.PartAct.Invoke();
            'M':
                Host.MenuCtl.SetValue(1);
            'M2':
                Host.MenuCtl.SetValue(2);
            'M3':
                Host.MenuCtl.SetValue(3);
            'SFLD':
                Host.Fld.SetValue(5);
            'SLNK':
                Host.LinkFld.SetValue(2);
            'PSET':
                Error('unused');
            'GTK1':
                Res := '=' + Format(Host.Lines.GoToKey('S1', 1), 0, 2);
            'ERR':
                Error('boom');
            'OK':
                Host.OK().Invoke();
            'CA':
                Host.Cancel().Invoke();
            'FIRST2':
                Res := '=' + Format(Host.Lines2.First(), 0, 2);
            'PREV2':
                Res := '=' + Format(Host.Lines2.Previous(), 0, 2);
            'NEXT2':
                Res := '=' + Format(Host.Lines2.Next(), 0, 2);
            'LAST2':
                Res := '=' + Format(Host.Lines2.Last(), 0, 2);
            'GTKF':
                Res := '=' + Format(Host.Lines2.GoToKey('S1', 1), 0, 2);
            'GTKM':
                Res := '=' + Format(Host.Lines2.GoToKey('S1', (RowCount + 1) div 2), 0, 2);
            'GTKL':
                Res := '=' + Format(Host.Lines2.GoToKey('S1', RowCount), 0, 2);
            'V2':
                Res := '=' + Host.Lines2.LineNo.Value();
            'PACT2':
                Host.Lines2.PartAct.Invoke();
            'SEL2':
                Host.Lines2.PartSel.Invoke();
            'G':
                Host.Lines2.Filter.SetFilter(Doc, 'S1');
            'PSET2':
                if not TrySet2KAPP3E(Host) then
                    Res := '!' + GetLastErrorText();
        end;
    end;

    [TryFunction]
    local procedure TrySet2KAPP3E(var Host: TestPage "LT R4N KAPP3E H")
    begin
        Host.Lines2.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TrySetKAPP3E(var Host: TestPage "LT R4N KAPP3E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalKAPP3E(var Host: Page "LT R4N KAPP3E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelKAPP3E(var Host: Page "LT R4N KAPP3E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetKAPP3E(var Host: Page "LT R4N KAPP3E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunKAPP3E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N KAPP3E H";
        Result: Action;
        Value: Text;
        Step: Text;
    begin
        RowCount := Rows;
        Data.Fill(Rows);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        if Script.Contains('ERR') then begin
            if TryRunModalKAPP3E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelKAPP3E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetKAPP3E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandlerKDPP3E(var Host: TestPage "LT R4N KDPP3E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlayKDPP3E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlayKDPP3E(var Host: TestPage "LT R4N KDPP3E H"; Step: Text; var Res: Text)
    begin
        case Step of
            'F':
                Host.Lines.Filter.SetFilter(Doc, 'S1');
            'F*':
                Host.Lines.Filter.SetFilter(Doc, 'S*');
            'V':
                Res := '=' + Host.Lines.LineNo.Value();
            'H':
                Res := '=' + Host.RowNo.Value();
            'FIRST':
                Res := '=' + Format(Host.Lines.First(), 0, 2);
            'NEXT':
                Res := '=' + Format(Host.Lines.Next(), 0, 2);
            'PREV':
                Res := '=' + Format(Host.Lines.Previous(), 0, 2);
            'LAST':
                Res := '=' + Format(Host.Lines.Last(), 0, 2);
            'GTK':
                Res := '=' + Format(Host.Lines.GoToKey('S1', RowCount), 0, 2);
            'PE':
                Res := '=' + Format(Host.Lines.LineNo.Editable(), 0, 2);
            'PC':
                Res := '=' + Host.Lines.LineNo.Caption();
            'HACT':
                Host.HostAct.Invoke();
            'PACT':
                Host.Lines.PartAct.Invoke();
            'M':
                Host.MenuCtl.SetValue(1);
            'M2':
                Host.MenuCtl.SetValue(2);
            'M3':
                Host.MenuCtl.SetValue(3);
            'SFLD':
                Host.Fld.SetValue(5);
            'SLNK':
                Host.LinkFld.SetValue(2);
            'PSET':
                Error('unused');
            'GTK1':
                Res := '=' + Format(Host.Lines.GoToKey('S1', 1), 0, 2);
            'ERR':
                Error('boom');
            'OK':
                Host.OK().Invoke();
            'CA':
                Host.Cancel().Invoke();
            'FIRST2':
                Res := '=' + Format(Host.Lines2.First(), 0, 2);
            'PREV2':
                Res := '=' + Format(Host.Lines2.Previous(), 0, 2);
            'NEXT2':
                Res := '=' + Format(Host.Lines2.Next(), 0, 2);
            'LAST2':
                Res := '=' + Format(Host.Lines2.Last(), 0, 2);
            'GTKF':
                Res := '=' + Format(Host.Lines2.GoToKey('S1', 1), 0, 2);
            'GTKM':
                Res := '=' + Format(Host.Lines2.GoToKey('S1', (RowCount + 1) div 2), 0, 2);
            'GTKL':
                Res := '=' + Format(Host.Lines2.GoToKey('S1', RowCount), 0, 2);
            'V2':
                Res := '=' + Host.Lines2.LineNo.Value();
            'PACT2':
                Host.Lines2.PartAct.Invoke();
            'SEL2':
                Host.Lines2.PartSel.Invoke();
            'G':
                Host.Lines2.Filter.SetFilter(Doc, 'S1');
            'PSET2':
                if not TrySet2KDPP3E(Host) then
                    Res := '!' + GetLastErrorText();
        end;
    end;

    [TryFunction]
    local procedure TrySet2KDPP3E(var Host: TestPage "LT R4N KDPP3E H")
    begin
        Host.Lines2.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TrySetKDPP3E(var Host: TestPage "LT R4N KDPP3E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalKDPP3E(var Host: Page "LT R4N KDPP3E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelKDPP3E(var Host: Page "LT R4N KDPP3E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetKDPP3E(var Host: Page "LT R4N KDPP3E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunKDPP3E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N KDPP3E H";
        Result: Action;
        Value: Text;
        Step: Text;
    begin
        RowCount := Rows;
        Data.Fill(Rows);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        if Script.Contains('ERR') then begin
            if TryRunModalKDPP3E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelKDPP3E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetKDPP3E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandlerKDPP3R(var Host: TestPage "LT R4N KDPP3R H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlayKDPP3R(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlayKDPP3R(var Host: TestPage "LT R4N KDPP3R H"; Step: Text; var Res: Text)
    begin
        case Step of
            'F':
                Host.Lines.Filter.SetFilter(Doc, 'S1');
            'F*':
                Host.Lines.Filter.SetFilter(Doc, 'S*');
            'V':
                Res := '=' + Host.Lines.LineNo.Value();
            'H':
                Res := '=' + Host.RowNo.Value();
            'FIRST':
                Res := '=' + Format(Host.Lines.First(), 0, 2);
            'NEXT':
                Res := '=' + Format(Host.Lines.Next(), 0, 2);
            'PREV':
                Res := '=' + Format(Host.Lines.Previous(), 0, 2);
            'LAST':
                Res := '=' + Format(Host.Lines.Last(), 0, 2);
            'GTK':
                Res := '=' + Format(Host.Lines.GoToKey('S1', RowCount), 0, 2);
            'PE':
                Res := '=' + Format(Host.Lines.LineNo.Editable(), 0, 2);
            'PC':
                Res := '=' + Host.Lines.LineNo.Caption();
            'HACT':
                Host.HostAct.Invoke();
            'PACT':
                Host.Lines.PartAct.Invoke();
            'M':
                Host.MenuCtl.SetValue(1);
            'M2':
                Host.MenuCtl.SetValue(2);
            'M3':
                Host.MenuCtl.SetValue(3);
            'SFLD':
                Host.Fld.SetValue(5);
            'SLNK':
                Host.LinkFld.SetValue(2);
            'PSET':
                Error('unused');
            'GTK1':
                Res := '=' + Format(Host.Lines.GoToKey('S1', 1), 0, 2);
            'ERR':
                Error('boom');
            'OK':
                Host.OK().Invoke();
            'CA':
                Host.Cancel().Invoke();
            'FIRST2':
                Res := '=' + Format(Host.Lines2.First(), 0, 2);
            'PREV2':
                Res := '=' + Format(Host.Lines2.Previous(), 0, 2);
            'NEXT2':
                Res := '=' + Format(Host.Lines2.Next(), 0, 2);
            'LAST2':
                Res := '=' + Format(Host.Lines2.Last(), 0, 2);
            'GTKF':
                Res := '=' + Format(Host.Lines2.GoToKey('S1', 1), 0, 2);
            'GTKM':
                Res := '=' + Format(Host.Lines2.GoToKey('S1', (RowCount + 1) div 2), 0, 2);
            'GTKL':
                Res := '=' + Format(Host.Lines2.GoToKey('S1', RowCount), 0, 2);
            'V2':
                Res := '=' + Host.Lines2.LineNo.Value();
            'PACT2':
                Host.Lines2.PartAct.Invoke();
            'SEL2':
                Host.Lines2.PartSel.Invoke();
            'G':
                Host.Lines2.Filter.SetFilter(Doc, 'S1');
            'PSET2':
                if not TrySet2KDPP3R(Host) then
                    Res := '!' + GetLastErrorText();
        end;
    end;

    [TryFunction]
    local procedure TrySet2KDPP3R(var Host: TestPage "LT R4N KDPP3R H")
    begin
        Host.Lines2.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TrySetKDPP3R(var Host: TestPage "LT R4N KDPP3R H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalKDPP3R(var Host: Page "LT R4N KDPP3R H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelKDPP3R(var Host: Page "LT R4N KDPP3R H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetKDPP3R(var Host: Page "LT R4N KDPP3R H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunKDPP3R(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N KDPP3R H";
        Result: Action;
        Value: Text;
        Step: Text;
    begin
        RowCount := Rows;
        Data.Fill(Rows);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        if Script.Contains('ERR') then begin
            if TryRunModalKDPP3R(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelKDPP3R(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetKDPP3R(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandlerKDPP2E(var Host: TestPage "LT R4N KDPP2E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlayKDPP2E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlayKDPP2E(var Host: TestPage "LT R4N KDPP2E H"; Step: Text; var Res: Text)
    begin
        case Step of
            'F':
                Host.Lines.Filter.SetFilter(Doc, 'S1');
            'F*':
                Host.Lines.Filter.SetFilter(Doc, 'S*');
            'V':
                Res := '=' + Host.Lines.LineNo.Value();
            'H':
                Res := '=' + Host.RowNo.Value();
            'FIRST':
                Res := '=' + Format(Host.Lines.First(), 0, 2);
            'NEXT':
                Res := '=' + Format(Host.Lines.Next(), 0, 2);
            'PREV':
                Res := '=' + Format(Host.Lines.Previous(), 0, 2);
            'LAST':
                Res := '=' + Format(Host.Lines.Last(), 0, 2);
            'GTK':
                Res := '=' + Format(Host.Lines.GoToKey('S1', RowCount), 0, 2);
            'PE':
                Res := '=' + Format(Host.Lines.LineNo.Editable(), 0, 2);
            'PC':
                Res := '=' + Host.Lines.LineNo.Caption();
            'HACT':
                Host.HostAct.Invoke();
            'PACT':
                Host.Lines.PartAct.Invoke();
            'M':
                Host.MenuCtl.SetValue(1);
            'M2':
                Host.MenuCtl.SetValue(2);
            'M3':
                Host.MenuCtl.SetValue(3);
            'SFLD':
                Host.Fld.SetValue(5);
            'SLNK':
                Host.LinkFld.SetValue(2);
            'PSET':
                Error('unused');
            'GTK1':
                Res := '=' + Format(Host.Lines.GoToKey('S1', 1), 0, 2);
            'ERR':
                Error('boom');
            'OK':
                Host.OK().Invoke();
            'CA':
                Host.Cancel().Invoke();
            'FIRST2':
                Res := '=' + Format(Host.Lines2.First(), 0, 2);
            'PREV2':
                Res := '=' + Format(Host.Lines2.Previous(), 0, 2);
            'NEXT2':
                Res := '=' + Format(Host.Lines2.Next(), 0, 2);
            'LAST2':
                Res := '=' + Format(Host.Lines2.Last(), 0, 2);
            'GTKF':
                Res := '=' + Format(Host.Lines2.GoToKey('S1', 1), 0, 2);
            'GTKM':
                Res := '=' + Format(Host.Lines2.GoToKey('S1', (RowCount + 1) div 2), 0, 2);
            'GTKL':
                Res := '=' + Format(Host.Lines2.GoToKey('S1', RowCount), 0, 2);
            'V2':
                Res := '=' + Host.Lines2.LineNo.Value();
            'PACT2':
                Host.Lines2.PartAct.Invoke();
            'SEL2':
                Host.Lines2.PartSel.Invoke();
            'G':
                Host.Lines2.Filter.SetFilter(Doc, 'S1');
            'PSET2':
                if not TrySet2KDPP2E(Host) then
                    Res := '!' + GetLastErrorText();
        end;
    end;

    [TryFunction]
    local procedure TrySet2KDPP2E(var Host: TestPage "LT R4N KDPP2E H")
    begin
        Host.Lines2.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TrySetKDPP2E(var Host: TestPage "LT R4N KDPP2E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalKDPP2E(var Host: Page "LT R4N KDPP2E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelKDPP2E(var Host: Page "LT R4N KDPP2E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetKDPP2E(var Host: Page "LT R4N KDPP2E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunKDPP2E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N KDPP2E H";
        Result: Action;
        Value: Text;
        Step: Text;
    begin
        RowCount := Rows;
        Data.Fill(Rows);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        if Script.Contains('ERR') then begin
            if TryRunModalKDPP2E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelKDPP2E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetKDPP2E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandlerKDPP1E(var Host: TestPage "LT R4N KDPP1E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlayKDPP1E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlayKDPP1E(var Host: TestPage "LT R4N KDPP1E H"; Step: Text; var Res: Text)
    begin
        case Step of
            'F':
                Host.Lines.Filter.SetFilter(Doc, 'S1');
            'F*':
                Host.Lines.Filter.SetFilter(Doc, 'S*');
            'V':
                Res := '=' + Host.Lines.LineNo.Value();
            'H':
                Res := '=' + Host.RowNo.Value();
            'FIRST':
                Res := '=' + Format(Host.Lines.First(), 0, 2);
            'NEXT':
                Res := '=' + Format(Host.Lines.Next(), 0, 2);
            'PREV':
                Res := '=' + Format(Host.Lines.Previous(), 0, 2);
            'LAST':
                Res := '=' + Format(Host.Lines.Last(), 0, 2);
            'GTK':
                Res := '=' + Format(Host.Lines.GoToKey('S1', RowCount), 0, 2);
            'PE':
                Res := '=' + Format(Host.Lines.LineNo.Editable(), 0, 2);
            'PC':
                Res := '=' + Host.Lines.LineNo.Caption();
            'HACT':
                Host.HostAct.Invoke();
            'PACT':
                Host.Lines.PartAct.Invoke();
            'M':
                Host.MenuCtl.SetValue(1);
            'M2':
                Host.MenuCtl.SetValue(2);
            'M3':
                Host.MenuCtl.SetValue(3);
            'SFLD':
                Host.Fld.SetValue(5);
            'SLNK':
                Host.LinkFld.SetValue(2);
            'PSET':
                Error('unused');
            'GTK1':
                Res := '=' + Format(Host.Lines.GoToKey('S1', 1), 0, 2);
            'ERR':
                Error('boom');
            'OK':
                Host.OK().Invoke();
            'CA':
                Host.Cancel().Invoke();
            'FIRST2':
                Res := '=' + Format(Host.Lines2.First(), 0, 2);
            'PREV2':
                Res := '=' + Format(Host.Lines2.Previous(), 0, 2);
            'NEXT2':
                Res := '=' + Format(Host.Lines2.Next(), 0, 2);
            'LAST2':
                Res := '=' + Format(Host.Lines2.Last(), 0, 2);
            'GTKF':
                Res := '=' + Format(Host.Lines2.GoToKey('S1', 1), 0, 2);
            'GTKM':
                Res := '=' + Format(Host.Lines2.GoToKey('S1', (RowCount + 1) div 2), 0, 2);
            'GTKL':
                Res := '=' + Format(Host.Lines2.GoToKey('S1', RowCount), 0, 2);
            'V2':
                Res := '=' + Host.Lines2.LineNo.Value();
            'PACT2':
                Host.Lines2.PartAct.Invoke();
            'SEL2':
                Host.Lines2.PartSel.Invoke();
            'G':
                Host.Lines2.Filter.SetFilter(Doc, 'S1');
            'PSET2':
                if not TrySet2KDPP1E(Host) then
                    Res := '!' + GetLastErrorText();
        end;
    end;

    [TryFunction]
    local procedure TrySet2KDPP1E(var Host: TestPage "LT R4N KDPP1E H")
    begin
        Host.Lines2.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TrySetKDPP1E(var Host: TestPage "LT R4N KDPP1E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalKDPP1E(var Host: Page "LT R4N KDPP1E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelKDPP1E(var Host: Page "LT R4N KDPP1E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetKDPP1E(var Host: Page "LT R4N KDPP1E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunKDPP1E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N KDPP1E H";
        Result: Action;
        Value: Text;
        Step: Text;
    begin
        RowCount := Rows;
        Data.Fill(Rows);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        if Script.Contains('ERR') then begin
            if TryRunModalKDPP1E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelKDPP1E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetKDPP1E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandlerKAPP1E(var Host: TestPage "LT R4N KAPP1E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlayKAPP1E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlayKAPP1E(var Host: TestPage "LT R4N KAPP1E H"; Step: Text; var Res: Text)
    begin
        case Step of
            'F':
                Host.Lines.Filter.SetFilter(Doc, 'S1');
            'F*':
                Host.Lines.Filter.SetFilter(Doc, 'S*');
            'V':
                Res := '=' + Host.Lines.LineNo.Value();
            'H':
                Res := '=' + Host.RowNo.Value();
            'FIRST':
                Res := '=' + Format(Host.Lines.First(), 0, 2);
            'NEXT':
                Res := '=' + Format(Host.Lines.Next(), 0, 2);
            'PREV':
                Res := '=' + Format(Host.Lines.Previous(), 0, 2);
            'LAST':
                Res := '=' + Format(Host.Lines.Last(), 0, 2);
            'GTK':
                Res := '=' + Format(Host.Lines.GoToKey('S1', RowCount), 0, 2);
            'PE':
                Res := '=' + Format(Host.Lines.LineNo.Editable(), 0, 2);
            'PC':
                Res := '=' + Host.Lines.LineNo.Caption();
            'HACT':
                Host.HostAct.Invoke();
            'PACT':
                Host.Lines.PartAct.Invoke();
            'M':
                Host.MenuCtl.SetValue(1);
            'M2':
                Host.MenuCtl.SetValue(2);
            'M3':
                Host.MenuCtl.SetValue(3);
            'SFLD':
                Host.Fld.SetValue(5);
            'SLNK':
                Host.LinkFld.SetValue(2);
            'PSET':
                Error('unused');
            'GTK1':
                Res := '=' + Format(Host.Lines.GoToKey('S1', 1), 0, 2);
            'ERR':
                Error('boom');
            'OK':
                Host.OK().Invoke();
            'CA':
                Host.Cancel().Invoke();
            'FIRST2':
                Res := '=' + Format(Host.Lines2.First(), 0, 2);
            'PREV2':
                Res := '=' + Format(Host.Lines2.Previous(), 0, 2);
            'NEXT2':
                Res := '=' + Format(Host.Lines2.Next(), 0, 2);
            'LAST2':
                Res := '=' + Format(Host.Lines2.Last(), 0, 2);
            'GTKF':
                Res := '=' + Format(Host.Lines2.GoToKey('S1', 1), 0, 2);
            'GTKM':
                Res := '=' + Format(Host.Lines2.GoToKey('S1', (RowCount + 1) div 2), 0, 2);
            'GTKL':
                Res := '=' + Format(Host.Lines2.GoToKey('S1', RowCount), 0, 2);
            'V2':
                Res := '=' + Host.Lines2.LineNo.Value();
            'PACT2':
                Host.Lines2.PartAct.Invoke();
            'SEL2':
                Host.Lines2.PartSel.Invoke();
            'G':
                Host.Lines2.Filter.SetFilter(Doc, 'S1');
            'PSET2':
                if not TrySet2KAPP1E(Host) then
                    Res := '!' + GetLastErrorText();
        end;
    end;

    [TryFunction]
    local procedure TrySet2KAPP1E(var Host: TestPage "LT R4N KAPP1E H")
    begin
        Host.Lines2.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TrySetKAPP1E(var Host: TestPage "LT R4N KAPP1E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalKAPP1E(var Host: Page "LT R4N KAPP1E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelKAPP1E(var Host: Page "LT R4N KAPP1E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetKAPP1E(var Host: Page "LT R4N KAPP1E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunKAPP1E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N KAPP1E H";
        Result: Action;
        Value: Text;
        Step: Text;
    begin
        RowCount := Rows;
        Data.Fill(Rows);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        if Script.Contains('ERR') then begin
            if TryRunModalKAPP1E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelKAPP1E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetKAPP1E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandlerKAPP2E(var Host: TestPage "LT R4N KAPP2E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlayKAPP2E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlayKAPP2E(var Host: TestPage "LT R4N KAPP2E H"; Step: Text; var Res: Text)
    begin
        case Step of
            'F':
                Host.Lines.Filter.SetFilter(Doc, 'S1');
            'F*':
                Host.Lines.Filter.SetFilter(Doc, 'S*');
            'V':
                Res := '=' + Host.Lines.LineNo.Value();
            'H':
                Res := '=' + Host.RowNo.Value();
            'FIRST':
                Res := '=' + Format(Host.Lines.First(), 0, 2);
            'NEXT':
                Res := '=' + Format(Host.Lines.Next(), 0, 2);
            'PREV':
                Res := '=' + Format(Host.Lines.Previous(), 0, 2);
            'LAST':
                Res := '=' + Format(Host.Lines.Last(), 0, 2);
            'GTK':
                Res := '=' + Format(Host.Lines.GoToKey('S1', RowCount), 0, 2);
            'PE':
                Res := '=' + Format(Host.Lines.LineNo.Editable(), 0, 2);
            'PC':
                Res := '=' + Host.Lines.LineNo.Caption();
            'HACT':
                Host.HostAct.Invoke();
            'PACT':
                Host.Lines.PartAct.Invoke();
            'M':
                Host.MenuCtl.SetValue(1);
            'M2':
                Host.MenuCtl.SetValue(2);
            'M3':
                Host.MenuCtl.SetValue(3);
            'SFLD':
                Host.Fld.SetValue(5);
            'SLNK':
                Host.LinkFld.SetValue(2);
            'PSET':
                Error('unused');
            'GTK1':
                Res := '=' + Format(Host.Lines.GoToKey('S1', 1), 0, 2);
            'ERR':
                Error('boom');
            'OK':
                Host.OK().Invoke();
            'CA':
                Host.Cancel().Invoke();
            'FIRST2':
                Res := '=' + Format(Host.Lines2.First(), 0, 2);
            'PREV2':
                Res := '=' + Format(Host.Lines2.Previous(), 0, 2);
            'NEXT2':
                Res := '=' + Format(Host.Lines2.Next(), 0, 2);
            'LAST2':
                Res := '=' + Format(Host.Lines2.Last(), 0, 2);
            'GTKF':
                Res := '=' + Format(Host.Lines2.GoToKey('S1', 1), 0, 2);
            'GTKM':
                Res := '=' + Format(Host.Lines2.GoToKey('S1', (RowCount + 1) div 2), 0, 2);
            'GTKL':
                Res := '=' + Format(Host.Lines2.GoToKey('S1', RowCount), 0, 2);
            'V2':
                Res := '=' + Host.Lines2.LineNo.Value();
            'PACT2':
                Host.Lines2.PartAct.Invoke();
            'SEL2':
                Host.Lines2.PartSel.Invoke();
            'G':
                Host.Lines2.Filter.SetFilter(Doc, 'S1');
            'PSET2':
                if not TrySet2KAPP2E(Host) then
                    Res := '!' + GetLastErrorText();
        end;
    end;

    [TryFunction]
    local procedure TrySet2KAPP2E(var Host: TestPage "LT R4N KAPP2E H")
    begin
        Host.Lines2.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TrySetKAPP2E(var Host: TestPage "LT R4N KAPP2E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalKAPP2E(var Host: Page "LT R4N KAPP2E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelKAPP2E(var Host: Page "LT R4N KAPP2E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetKAPP2E(var Host: Page "LT R4N KAPP2E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunKAPP2E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N KAPP2E H";
        Result: Action;
        Value: Text;
        Step: Text;
    begin
        RowCount := Rows;
        Data.Fill(Rows);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Clear(Steps);
        foreach Step in Script.Split(',') do
            Steps.Add(Step);
        Row.Get(1);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        if Script.Contains('ERR') then begin
            if TryRunModalKAPP2E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelKAPP2E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetKAPP2E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP3E')]
    procedure R4_KAPP3E_FIRST2_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP3E(3, 'FIRST2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] FIRST2=1[] SEL2[2R1 2sel 2=1~Doc: S1, Line No.: 1 2R1 2R1 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP3E')]
    procedure R4_KAPP3E_PREV2_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP3E(3, 'PREV2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] PREV2=0[] SEL2[2R1 2sel 2=1~Doc: S1, Line No.: 1 2R1 2R1 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP3E')]
    procedure R4_KAPP3E_NEXT2_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP3E(3, 'NEXT2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] NEXT2=1[] SEL2[2R2 2R2 2sel 2=1~Doc: S1, Line No.: 2 2R2 2R2 2F=>:12 2R2 2N1=1:3 2R3 2N1=0:3 2R2 2N-1=-1:1 2R1 2N-1=0:1] OK[2R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP3E')]
    procedure R4_KAPP3E_LAST2_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP3E(3, 'LAST2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] LAST2=1[] SEL2[2R3 2R3 2sel 2=1~Doc: S1, Line No.: 3 2R3 2R3 2F=>:13 2R3 2N1=0:3 2N-1=-1:2 2R2 2N-1=-1:1 2R1 2N-1=0:1] OK[2R3] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP3E')]
    procedure R4_KAPP3E_GTKM_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP3E(3, 'GTKM,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] GTKM=1[] SEL2[2R2 2R2 2sel 2=1~Doc: S1, Line No.: 2 2R2 2R2 2F=>:12 2R2 2N1=1:3 2R3 2N1=0:3 2R2 2N-1=-1:1 2R1 2N-1=0:1] OK[2R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP3E')]
    procedure R4_KAPP3E_PSET2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP3E(3, 'PSET2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] PSET2[] OK[F=:11 R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP3E')]
    procedure R4_KAPP3E_SLNK_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP3E(3, 'SLNK,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] SLNK[F=><:151 R51 N1=1:52 R52 N1=1:100 R100 N1=0:100 R51 N-1=0:51 2F=><:151 2R51 2N1=1:52 2R52 2N1=1:100 2R100 2N1=0:100 2R51 2N-1=0:51] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP3E')]
    procedure R4_KAPP3E_PACT2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP3E(3, 'PACT2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] PACT2[2R1 2pAct 2R1 2R1 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP3E')]
    procedure R4_KAPP3E_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP3E(3, 'SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] SEL2[2R1 2sel 2=1~Doc: S1, Line No.: 1 2R1 2R1 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP3E')]
    procedure R4_KAPP3E_PACT2_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP3E(3, 'PACT2,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] PACT2[2R1 2pAct 2R1 2R1 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] CA[F=:11 R1 2R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP3E')]
    procedure R4_KAPP3E_SEL2_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP3E(3, 'SEL2,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] SEL2[2R1 2sel 2=1~Doc: S1, Line No.: 1 2R1 2R1 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] CA[F=:11 R1 2R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP3E')]
    procedure R4_KAPP3E_G_NEXT2_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP3E(3, 'G,NEXT2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] G[2F-:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3] NEXT2=1[] SEL2[2R2 2R2 2sel 2=1~Doc: S1, Line No.: 2 2R2 2R2 2F=>:12 2R2 2N1=1:3 2R3 2N1=0:3 2R2 2N-1=-1:1 2R1 2N-1=0:1] OK[2R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP3E')]
    procedure R4_KAPP3E_G_PACT2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP3E(3, 'G,PACT2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] G[2F-:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3] PACT2[2R1 2R1 2pAct 2R1 2R1 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP3E')]
    procedure R4_KAPP3E_G_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP3E(3, 'G,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] G[2F-:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3] SEL2[2R1 2R1 2sel 2=1~Doc: S1, Line No.: 1 2R1 2R1 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP3E')]
    procedure R4_KAPP3E_G_SLNK_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP3E(3, 'G,SLNK,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] G[2F-:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3] SLNK[F=><:151 R51 N1=1:52 R52 N1=1:100 R100 N1=0:100 R51 N-1=0:51 2F=><:151 2R51 2N1=1:52 2R52 2N1=0:52 2R51 2N-1=0:51] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP3E')]
    procedure R4_KAPP3E_G_PSET2_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP3E(3, 'G,PSET2,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] G[2F-:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3] PSET2[] CA[2R1 F=:11 R1 F=:11 R1 2R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3E')]
    procedure R4_KDPP3E_FIRST2_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3E(3, 'FIRST2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] FIRST2=1[] SEL2[2R3 2sel 2=1~Doc: S1, Line No.: 3 2R3 2R3 2F=<:13 2R3 2N1=1:2 2R2 2N1=1:1 2R1 2N1=0:1 2R3 2N-1=0:3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3E')]
    procedure R4_KDPP3E_PREV2_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3E(3, 'PREV2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] PREV2=1[] SEL2[2R2 2R2 2sel 2=1~Doc: S1, Line No.: 2 2R2 2R2 2F=<:12 2R2 2N1=1:1 2R1 2N1=0:1 2R2 2N-1=-1:3 2R3 2N-1=0:3] OK[2R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3E')]
    procedure R4_KDPP3E_NEXT2_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3E(3, 'NEXT2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] NEXT2=1[] SEL2[2R0 2sel 2=0~Doc: '''', Line No.: 0 2R1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3E')]
    procedure R4_KDPP3E_LAST2_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3E(3, 'LAST2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] LAST2=1[] SEL2[2R1 2R1 2sel 2=1~Doc: S1, Line No.: 1 2R1 2R1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] OK[2R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3E')]
    procedure R4_KDPP3E_GTKM_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3E(3, 'GTKM,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] GTKM=1[] SEL2[2R2 2R2 2sel 2=1~Doc: S1, Line No.: 2 2R2 2R2 2F=<:12 2R2 2N1=1:1 2R1 2N1=0:1 2R2 2N-1=-1:3 2R3 2N-1=0:3] OK[2R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3E')]
    procedure R4_KDPP3E_PSET2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3E(3, 'PSET2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] PSET2[] OK[2R1 F=:11 R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3E')]
    procedure R4_KDPP3E_SLNK_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3E(3, 'SLNK,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] SLNK[F=><:151 R51 N1=1:52 R52 N1=1:100 R100 N1=0:100 R51 N-1=0:51 2F=><:151 2R51 2N1=0:51 2N-1=-1:52 2R52 2N-1=-1:100 2R100 2N-1=0:100] OK[2R51] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3E')]
    procedure R4_KDPP3E_PACT2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3E(3, 'PACT2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] PACT2[2R1 2R1 2pAct 2R1 2R1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] OK[2R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3E')]
    procedure R4_KDPP3E_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3E(3, 'SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] SEL2[2R1 2R1 2sel 2=1~Doc: S1, Line No.: 1 2R1 2R1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] OK[2R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3E')]
    procedure R4_KDPP3E_PACT2_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3E(3, 'PACT2,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] PACT2[2R1 2R1 2pAct 2R1 2R1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] CA[F=:11 R1 2R1 2R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3E')]
    procedure R4_KDPP3E_SEL2_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3E(3, 'SEL2,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] SEL2[2R1 2R1 2sel 2=1~Doc: S1, Line No.: 1 2R1 2R1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] CA[F=:11 R1 2R1 2R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3E')]
    procedure R4_KDPP3E_G_NEXT2_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3E(3, 'G,NEXT2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] G[2F-:13 2R3 2N1=1:2 2R2 2N1=1:1 2R1 2N1=0:1] NEXT2=1[] SEL2[2R2 2R2 2sel 2=1~Doc: S1, Line No.: 2 2R2 2R2 2F=<:12 2R2 2N1=1:1 2R1 2N1=0:1 2R2 2N-1=-1:3 2R3 2N-1=0:3] OK[2R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3E')]
    procedure R4_KDPP3E_G_PACT2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3E(3, 'G,PACT2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] G[2F-:13 2R3 2N1=1:2 2R2 2N1=1:1 2R1 2N1=0:1] PACT2[2R3 2R3 2pAct 2R3 2R3 2F=<:13 2R3 2N1=1:2 2R2 2N1=1:1 2R1 2N1=0:1 2R3 2N-1=0:3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3E')]
    procedure R4_KDPP3E_G_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3E(3, 'G,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] G[2F-:13 2R3 2N1=1:2 2R2 2N1=1:1 2R1 2N1=0:1] SEL2[2R3 2R3 2sel 2=1~Doc: S1, Line No.: 3 2R3 2R3 2F=<:13 2R3 2N1=1:2 2R2 2N1=1:1 2R1 2N1=0:1 2R3 2N-1=0:3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3E')]
    procedure R4_KDPP3E_G_SLNK_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3E(3, 'G,SLNK,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] G[2F-:13 2R3 2N1=1:2 2R2 2N1=1:1 2R1 2N1=0:1] SLNK[F=><:151 R51 N1=1:52 R52 N1=1:100 R100 N1=0:100 R51 N-1=0:51 2F=><:151 2R51 2N1=0:51 2N-1=-1:52 2R52 2N-1=0:52] OK[2R51] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3E')]
    procedure R4_KDPP3E_G_PSET2_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3E(3, 'G,PSET2,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] G[2F-:13 2R3 2N1=1:2 2R2 2N1=1:1 2R1 2N1=0:1] PSET2[] CA[2R3 R3 F=:13 R3 R1 F=:11 R1 2R3 2F=:13 2R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3E')]
    procedure R4_KDPP3E_G_PREV2_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3E(3, 'G,PREV2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] G[2F-:13 2R3 2N1=1:2 2R2 2N1=1:1 2R1 2N1=0:1] PREV2=0[] SEL2[2R3 2R3 2sel 2=1~Doc: S1, Line No.: 3 2R3 2R3 2F=<:13 2R3 2N1=1:2 2R2 2N1=1:1 2R1 2N1=0:1 2R3 2N-1=0:3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3E')]
    procedure R4_KDPP3E_G_FIRST2_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3E(3, 'G,FIRST2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] G[2F-:13 2R3 2N1=1:2 2R2 2N1=1:1 2R1 2N1=0:1] FIRST2=1[] SEL2[2R3 2R3 2sel 2=1~Doc: S1, Line No.: 3 2R3 2R3 2F=<:13 2R3 2N1=1:2 2R2 2N1=1:1 2R1 2N1=0:1 2R3 2N-1=0:3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3E')]
    procedure R4_KDPP3E_G_LAST2_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3E(3, 'G,LAST2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] G[2F-:13 2R3 2N1=1:2 2R2 2N1=1:1 2R1 2N1=0:1] LAST2=1[] SEL2[2R1 2R1 2sel 2=1~Doc: S1, Line No.: 1 2R1 2R1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] OK[2R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3E')]
    procedure R4_KDPP3E_G_GTKM_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3E(3, 'G,GTKM,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] G[2F-:13 2R3 2N1=1:2 2R2 2N1=1:1 2R1 2N1=0:1] GTKM=1[] SEL2[2R2 2R2 2sel 2=1~Doc: S1, Line No.: 2 2R2 2R2 2F=<:12 2R2 2N1=1:1 2R1 2N1=0:1 2R2 2N-1=-1:3 2R3 2N-1=0:3] OK[2R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3R')]
    procedure R4_KDPP3R_G_NEXT2_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3R(3, 'G,NEXT2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] G[2F-:13 2R3 2N1=1:2 2R2 2N1=1:1 2R1 2N1=0:1] NEXT2=1[] SEL2[2R2 2R2 2sel 2=1~Doc: S1, Line No.: 2 2R2 2R2 2F=<:12 2R2 2N1=1:1 2R1 2N1=0:1 2R2 2N-1=-1:3 2R3 2N-1=0:3] OK[2R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3R')]
    procedure R4_KDPP3R_PACT2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3R(3, 'PACT2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] PACT2[2R1 2R1 2pAct 2R1 2R1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] OK[2R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3R')]
    procedure R4_KDPP3R_G_LAST2_SEL2_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3R(20, 'G,LAST2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=-1:4 2R4 2N-1=-1:5 2R5 2N-1=-1:6 2R6 2N-1=-1:7 2R7 2N-1=-1:8 2R8 2N-1=-1:9 2R9 2N-1=-1:10 2R10 2N-1=-1:11 2R11 2N-1=-1:12 2R12 2N-1=-1:13 2R13 2N-1=-1:14 2R14 2N-1=-1:15 2R15 2N-1=-1:16 2R16 2N-1=-1:17 2R17 2N-1=-1:18 2R18 2N-1=-1:19 2R19 2N-1=-1:20 2R20 2N-1=0:20] G[2F-:120 2R20 2N1=1:19 2R19 2N1=1:18 2R18 2N1=1:17 2R17 2N1=1:16 2R16 2N1=1:15 2R15 2N1=1:14 2R14 2N1=1:13 2R13 2N1=1:12 2R12 2N1=1:11 2R11 2N1=1:10 2R10 2N1=1:9 2R9 2N1=1:8 2R8 2N1=1:7 2R7 2N1=1:6 2R6 2N1=1:5 2R5 2N1=1:4 2R4 2N1=1:3 2R3 2N1=1:2 2R2 2N1=1:1 2R1] LAST2=1[2R20 2R1 2N1=0:1] SEL2[2R1 2R1 2sel 2=1~Doc: S1, Line No.: 1 2R1 2R1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=-1:4 2R4 2N-1=-1:5 2R5 2N-1=-1:6 2R6 2N-1=-1:7 2R7 2N-1=-1:8 2R8 2N-1=-1:9 2R9 2N-1=-1:10 2R10 2N-1=-1:11 2R11 2N-1=-1:12 2R12 2N-1=-1:13 2R13 2N-1=-1:14 2R14 2N-1=-1:15 2R15 2N-1=-1:16 2R16 2N-1=-1:17 2R17 2N-1=-1:18 2R18 2N-1=-1:19 2R19 2N-1=-1:20 2R20 2N-1=0:20] OK[2R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP2E')]
    procedure R4_KDPP2E_NEXT2_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP2E(3, 'NEXT2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=0:3 N-1=0:1 2F=><:11 2N1=0:1 2N-1=-1:2 2N-1=-1:3 2N-1=0:3] NEXT2=1[] SEL2[2sel 2=0~Doc: '''', Line No.: 0 2F=<:11 2N1=0:1 2N-1=-1:2 2N-1=-1:3 2N-1=0:3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP2E')]
    procedure R4_KDPP2E_G_PREV2_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP2E(3, 'G,PREV2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=0:3 N-1=0:1 2F=><:11 2N1=0:1 2N-1=-1:2 2N-1=-1:3 2N-1=0:3] G[2F-:13 2N1=1:2 2N1=1:1 2N1=0:1] PREV2=0[] SEL2[2sel 2=1~Doc: S1, Line No.: 3 2F=<:13 2N1=1:2 2N1=1:1 2N1=0:1 2N-1=0:3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP2E')]
    procedure R4_KDPP2E_G_PACT2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP2E(3, 'G,PACT2,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=0:3 N-1=0:1 2F=><:11 2N1=0:1 2N-1=-1:2 2N-1=-1:3 2N-1=0:3] G[2F-:13 2N1=1:2 2N1=1:1 2N1=0:1] PACT2[2pAct 2F=<:13 2N1=1:2 2N1=1:1 2N1=0:1 2N-1=0:3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP2E')]
    procedure R4_KDPP2E_SLNK_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP2E(3, 'SLNK,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=0:3 N-1=0:1 2F=><:11 2N1=0:1 2N-1=-1:2 2N-1=-1:3 2N-1=0:3] SLNK[F=><:151 N1=1:52 N1=1:100 N1=0:100 N-1=0:51 2F=><:151 2N1=0:51 2N-1=-1:52 2N-1=-1:100 2N-1=0:100] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP1E')]
    procedure R4_KDPP1E_PACT2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP1E(3, 'PACT2,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R3 2R2 2R1 2R3] PACT2[2R3 2pAct 2R3 2R3 2R3 2R2 2R1 2R3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP1E')]
    procedure R4_KDPP1E_G_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP1E(3, 'G,SEL2,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R3 2R2 2R1 2R3] G[2R3 2R2 2R1] SEL2[2R3 2R3 2sel 2=1~Doc: S1, Line No.: 3 2R3 2R3 2R3 2R2 2R1 2R3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP1E')]
    procedure R4_KDPP1E_PSET2_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP1E(3, 'PSET2,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R3 2R2 2R1 2R3] PSET2[] CA[R3 R3 R1 R1 2R3 2R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP1E')]
    procedure R4_KDPP1E_G_SLNK_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP1E(3, 'G,SLNK,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R3 2R2 2R1 2R3] G[2R3 2R2 2R1] SLNK[R51 R52 R100 R51 2R51 2R52] OK[2R51] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP1E')]
    procedure R4_KAPP1E_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP1E(3, 'SEL2,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] SEL2[2R1 2sel 2=1~Doc: S1, Line No.: 1 2R1 2R1 2R1 2R2 2R3 2R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP1E')]
    procedure R4_KAPP1E_G_PACT2_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP1E(3, 'G,PACT2,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] G[2R1 2R2 2R3] PACT2[2R1 2R1 2pAct 2R1 2R1 2R1 2R2 2R3 2R1] CA[R1 2R1 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP1E')]
    procedure R4_KAPP1E_SLNK_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP1E(3, 'SLNK,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] SLNK[R51 R52 R100 R51 2R51 2R52 2R100 2R51] CA[R51 2R51 2R51] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP2E')]
    procedure R4_KAPP2E_G_SLNK_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP2E(3, 'G,SLNK,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=0:3 N-1=0:1 2F=><:11 2N1=1:2 2N1=1:3 2N1=0:3 2N-1=0:1] G[2F-:11 2N1=1:2 2N1=1:3 2N1=0:3] SLNK[F=><:151 N1=1:52 N1=1:100 N1=0:100 N-1=0:51 2F=><:151 2N1=1:52 2N1=0:52 2N-1=0:51] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP2E')]
    procedure R4_KAPP2E_GTKM_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP2E(3, 'GTKM,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=0:3 N-1=0:1 2F=><:11 2N1=1:2 2N1=1:3 2N1=0:3 2N-1=0:1] GTKM=1[] SEL2[2sel 2=1~Doc: S1, Line No.: 2 2F=>:12 2N1=1:3 2N1=0:3 2N-1=-1:1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP3E')]
    procedure R4_KAPP3E_G_LAST2_SEL2_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP3E(20, 'G,LAST2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=1:4 2R4 2N1=1:5 2R5 2N1=1:6 2R6 2N1=1:7 2R7 2N1=1:8 2R8 2N1=1:9 2R9 2N1=1:10 2R10 2N1=1:11 2R11 2N1=1:12 2R12 2N1=1:13 2R13 2N1=1:14 2R14 2N1=1:15 2R15 2N1=1:16 2R16 2N1=1:17 2R17 2N1=1:18 2R18 2N1=1:19 2R19 2N1=1:20 2R20 2R1 2N-1=0:1] G[2F-:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=1:4 2R4 2N1=1:5 2R5 2N1=1:6 2R6 2N1=1:7 2R7 2N1=1:8 2R8 2N1=1:9 2R9 2N1=1:10 2R10 2N1=1:11 2R11 2N1=1:12 2R12 2N1=1:13 2R13 2N1=1:14 2R14 2N1=1:15 2R15 2N1=1:16 2R16 2N1=1:17 2R17 2N1=1:18 2R18 2N1=1:19 2R19 2N1=1:20 2R20] LAST2=1[2R1 2R20 2N1=0:20] SEL2[2R20 2R20 2sel 2=1~Doc: S1, Line No.: 20 2R20 2R20 2F=>:120 2R20 2N1=0:20 2N-1=-1:19 2R19 2N-1=-1:18 2R18 2N-1=-1:17 2R17 2N-1=-1:16 2R16 2N-1=-1:15 2R15 2N-1=-1:14 2R14 2N-1=-1:13 2R13 2N-1=-1:12 2R12 2N-1=-1:11 2R11 2N-1=-1:10 2R10 2N-1=-1:9 2R9 2N-1=-1:8 2R8 2N-1=-1:7 2R7 2N-1=-1:6 2R6 2N-1=-1:5 2R5 2N-1=-1:4 2R4 2N-1=-1:3 2R3 2N-1=-1:2 2R2 2N-1=-1:1 2R1 2N-1=0:1] OK[2R20] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP3E')]
    procedure R4_KAPP3E_LAST2_SEL2_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP3E(20, 'LAST2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=1:4 2R4 2N1=1:5 2R5 2N1=1:6 2R6 2N1=1:7 2R7 2N1=1:8 2R8 2N1=1:9 2R9 2N1=1:10 2R10 2N1=1:11 2R11 2N1=1:12 2R12 2N1=1:13 2R13 2N1=1:14 2R14 2N1=1:15 2R15 2N1=1:16 2R16 2N1=1:17 2R17 2N1=1:18 2R18 2N1=1:19 2R19 2N1=1:20 2R20 2R1 2N-1=0:1] LAST2=1[2R20 2N1=0:20] SEL2[2R20 2R20 2sel 2=1~Doc: S1, Line No.: 20 2R20 2R20 2F=>:120 2R20 2N1=0:20 2N-1=-1:19 2R19 2N-1=-1:18 2R18 2N-1=-1:17 2R17 2N-1=-1:16 2R16 2N-1=-1:15 2R15 2N-1=-1:14 2R14 2N-1=-1:13 2R13 2N-1=-1:12 2R12 2N-1=-1:11 2R11 2N-1=-1:10 2R10 2N-1=-1:9 2R9 2N-1=-1:8 2R8 2N-1=-1:7 2R7 2N-1=-1:6 2R6 2N-1=-1:5 2R5 2N-1=-1:4 2R4 2N-1=-1:3 2R3 2N-1=-1:2 2R2 2N-1=-1:1 2R1 2N-1=0:1] OK[2R20] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP1E')]
    procedure R4_KAPP1E_NEXT2_SEL2_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP1E(1, 'NEXT2,SEL2,OK'));
        Observer.Expect('cell', 'open[R1 2R1] NEXT2=1[] SEL2[2R0 2sel 2=0~Doc: '''', Line No.: 0 2R1 2R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP1E')]
    procedure R4_KAPP1E_G_NEXT2_SEL2_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP1E(1, 'G,NEXT2,SEL2,OK'));
        Observer.Expect('cell', 'open[R1 2R1] G[2R1] NEXT2=1[] SEL2[2R0 2sel 2=0~Doc: S1, Line No.: 0 2R1 2R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP1E')]
    procedure R4_KDPP1E_NEXT2_SEL2_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP1E(1, 'NEXT2,SEL2,OK'));
        Observer.Expect('cell', 'open[R1 2R1] NEXT2=1[] SEL2[2R0 2sel 2=0~Doc: '''', Line No.: 0 2R1 2R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP1E')]
    procedure R4_KDPP1E_G_NEXT2_SEL2_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP1E(1, 'G,NEXT2,SEL2,OK'));
        Observer.Expect('cell', 'open[R1 2R1] G[2R1] NEXT2=1[] SEL2[2R0 2sel 2=0~Doc: S1, Line No.: 0 2R1 2R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP3E')]
    procedure R4_KAPP3E_PSET2_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP3E(20, 'PSET2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=1:4 2R4 2N1=1:5 2R5 2N1=1:6 2R6 2N1=1:7 2R7 2N1=1:8 2R8 2N1=1:9 2R9 2N1=1:10 2R10 2N1=1:11 2R11 2N1=1:12 2R12 2N1=1:13 2R13 2N1=1:14 2R14 2N1=1:15 2R15 2N1=1:16 2R16 2N1=1:17 2R17 2N1=1:18 2R18 2N1=1:19 2R19 2N1=1:20 2R20 2R1 2N-1=0:1] PSET2[] OK[F=:11 R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP3E')]
    procedure R4_KAPP3E_PSET2_CA_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP3E(20, 'PSET2,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=1:4 2R4 2N1=1:5 2R5 2N1=1:6 2R6 2N1=1:7 2R7 2N1=1:8 2R8 2N1=1:9 2R9 2N1=1:10 2R10 2N1=1:11 2R11 2N1=1:12 2R12 2N1=1:13 2R13 2N1=1:14 2R14 2N1=1:15 2R15 2N1=1:16 2R16 2N1=1:17 2R17 2N1=1:18 2R18 2N1=1:19 2R19 2N1=1:20 2R20 2R1 2N-1=0:1] PSET2[] CA[F=:11 R1 F=:11 R1 2R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP3E')]
    procedure R4_KAPP3E_G_PSET2_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP3E(20, 'G,PSET2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=1:4 2R4 2N1=1:5 2R5 2N1=1:6 2R6 2N1=1:7 2R7 2N1=1:8 2R8 2N1=1:9 2R9 2N1=1:10 2R10 2N1=1:11 2R11 2N1=1:12 2R12 2N1=1:13 2R13 2N1=1:14 2R14 2N1=1:15 2R15 2N1=1:16 2R16 2N1=1:17 2R17 2N1=1:18 2R18 2N1=1:19 2R19 2N1=1:20 2R20 2R1 2N-1=0:1] G[2F-:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=1:4 2R4 2N1=1:5 2R5 2N1=1:6 2R6 2N1=1:7 2R7 2N1=1:8 2R8 2N1=1:9 2R9 2N1=1:10 2R10 2N1=1:11 2R11 2N1=1:12 2R12 2N1=1:13 2R13 2N1=1:14 2R14 2N1=1:15 2R15 2N1=1:16 2R16 2N1=1:17 2R17 2N1=1:18 2R18 2N1=1:19 2R19 2N1=1:20 2R20] PSET2[] OK[2R1 F=:11 R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP3E')]
    procedure R4_KAPP3E_G_PSET2_CA_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP3E(20, 'G,PSET2,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=1:4 2R4 2N1=1:5 2R5 2N1=1:6 2R6 2N1=1:7 2R7 2N1=1:8 2R8 2N1=1:9 2R9 2N1=1:10 2R10 2N1=1:11 2R11 2N1=1:12 2R12 2N1=1:13 2R13 2N1=1:14 2R14 2N1=1:15 2R15 2N1=1:16 2R16 2N1=1:17 2R17 2N1=1:18 2R18 2N1=1:19 2R19 2N1=1:20 2R20 2R1 2N-1=0:1] G[2F-:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=1:4 2R4 2N1=1:5 2R5 2N1=1:6 2R6 2N1=1:7 2R7 2N1=1:8 2R8 2N1=1:9 2R9 2N1=1:10 2R10 2N1=1:11 2R11 2N1=1:12 2R12 2N1=1:13 2R13 2N1=1:14 2R14 2N1=1:15 2R15 2N1=1:16 2R16 2N1=1:17 2R17 2N1=1:18 2R18 2N1=1:19 2R19 2N1=1:20 2R20] PSET2[] CA[2R1 F=:11 R1 F=:11 R1 2R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP2E')]
    procedure R4_KDPP2E_G_PACT2_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP2E(20, 'G,PACT2,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=1:4 N1=1:5 N1=1:6 N1=1:7 N1=1:8 N1=1:9 N1=1:10 N1=1:11 N1=1:12 N1=1:13 N1=1:14 N1=1:15 N1=1:16 N1=1:17 N1=1:18 N1=1:19 N1=1:20 N-1=0:1 2F=><:11 2N1=0:1 2N-1=-1:2 2N-1=-1:3 2N-1=-1:4 2N-1=-1:5 2N-1=-1:6 2N-1=-1:7 2N-1=-1:8 2N-1=-1:9 2N-1=-1:10 2N-1=-1:11 2N-1=-1:12 2N-1=-1:13 2N-1=-1:14 2N-1=-1:15 2N-1=-1:16 2N-1=-1:17 2N-1=-1:18 2N-1=-1:19 2N-1=-1:20 2N-1=0:20] G[2F-:120 2N1=1:19 2N1=1:18 2N1=1:17 2N1=1:16 2N1=1:15 2N1=1:14 2N1=1:13 2N1=1:12 2N1=1:11 2N1=1:10 2N1=1:9 2N1=1:8 2N1=1:7 2N1=1:6 2N1=1:5 2N1=1:4 2N1=1:3 2N1=1:2 2N1=1:1 2N1=0:1] PACT2[2pAct 2F=<:120 2N1=1:19 2N1=1:18 2N1=1:17 2N1=1:16 2N1=1:15 2N1=1:14 2N1=1:13 2N1=1:12 2N1=1:11 2N1=1:10 2N1=1:9 2N1=1:8 2N1=1:7 2N1=1:6 2N1=1:5 2N1=1:4 2N1=1:3 2N1=1:2 2N1=1:1 2N-1=0:20 2N1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP2E')]
    procedure R4_KDPP2E_G_SEL2_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP2E(20, 'G,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=1:4 N1=1:5 N1=1:6 N1=1:7 N1=1:8 N1=1:9 N1=1:10 N1=1:11 N1=1:12 N1=1:13 N1=1:14 N1=1:15 N1=1:16 N1=1:17 N1=1:18 N1=1:19 N1=1:20 N-1=0:1 2F=><:11 2N1=0:1 2N-1=-1:2 2N-1=-1:3 2N-1=-1:4 2N-1=-1:5 2N-1=-1:6 2N-1=-1:7 2N-1=-1:8 2N-1=-1:9 2N-1=-1:10 2N-1=-1:11 2N-1=-1:12 2N-1=-1:13 2N-1=-1:14 2N-1=-1:15 2N-1=-1:16 2N-1=-1:17 2N-1=-1:18 2N-1=-1:19 2N-1=-1:20 2N-1=0:20] G[2F-:120 2N1=1:19 2N1=1:18 2N1=1:17 2N1=1:16 2N1=1:15 2N1=1:14 2N1=1:13 2N1=1:12 2N1=1:11 2N1=1:10 2N1=1:9 2N1=1:8 2N1=1:7 2N1=1:6 2N1=1:5 2N1=1:4 2N1=1:3 2N1=1:2 2N1=1:1 2N1=0:1] SEL2[2sel 2=1~Doc: S1, Line No.: 20 2F=<:120 2N1=1:19 2N1=1:18 2N1=1:17 2N1=1:16 2N1=1:15 2N1=1:14 2N1=1:13 2N1=1:12 2N1=1:11 2N1=1:10 2N1=1:9 2N1=1:8 2N1=1:7 2N1=1:6 2N1=1:5 2N1=1:4 2N1=1:3 2N1=1:2 2N1=1:1 2N-1=0:20 2N1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP3E')]
    procedure R4_KAPP3E_PACT2_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP3E(1, 'PACT2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] PACT2[2R1 2pAct 2R1 2R1 2F=>:11 2R1 2N1=0:1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP3E')]
    procedure R4_KAPP3E_FIRST2_SEL2_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP3E(1, 'FIRST2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] FIRST2=1[] SEL2[2R1 2sel 2=1~Doc: S1, Line No.: 1 2R1 2R1 2F=>:11 2R1 2N1=0:1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP3E')]
    procedure R4_KAPP3E_PSET2_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP3E(1, 'PSET2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] PSET2[] OK[F=:11 R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3E')]
    procedure R4_KDPP3E_SEL2_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3E(1, 'SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] SEL2[2R1 2sel 2=1~Doc: S1, Line No.: 1 2R1 2R1 2F=<:11 2R1 2N1=0:1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3E')]
    procedure R4_KDPP3E_NEXT2_SEL2_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3E(1, 'NEXT2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] NEXT2=1[] SEL2[2R0 2sel 2=0~Doc: '''', Line No.: 0 2R1 2F=<:11 2R1 2N1=0:1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3E')]
    procedure R4_KDPP3E_SLNK_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3E(1, 'SLNK,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] SLNK[F=><:151 R51 N1=1:52 R52 N1=1:100 R100 N1=0:100 R51 N-1=0:51 2F=><:151 2R51 2N1=0:51 2N-1=-1:52 2R52 2N-1=-1:100 2R100 2N-1=0:100] OK[2R51] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP3E')]
    procedure R4_KAPP3E_SEL2_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP3E(2, 'SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=0:2 2R1 2N-1=0:1] SEL2[2R1 2sel 2=1~Doc: S1, Line No.: 1 2R1 2R1 2F=>:11 2R1 2N1=1:2 2R2 2N1=0:2 2R1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP3E')]
    procedure R4_KAPP3E_NEXT2_SEL2_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP3E(2, 'NEXT2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=0:2 2R1 2N-1=0:1] NEXT2=1[] SEL2[2R2 2R2 2sel 2=1~Doc: S1, Line No.: 2 2R2 2R2 2F=>:12 2R2 2N1=0:2 2N-1=-1:1 2R1 2N-1=0:1] OK[2R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3E')]
    procedure R4_KDPP3E_SEL2_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3E(2, 'SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=0:2] SEL2[2R1 2R1 2sel 2=1~Doc: S1, Line No.: 1 2R1 2R1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=0:2] OK[2R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3E')]
    procedure R4_KDPP3E_NEXT2_SEL2_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3E(2, 'NEXT2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=0:2] NEXT2=1[] SEL2[2R0 2sel 2=0~Doc: '''', Line No.: 0 2R1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=0:2] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP2E')]
    procedure R4_KDPP2E_PACT2_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP2E(2, 'PACT2,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=0:2 N-1=0:1 2F=><:11 2N1=0:1 2N-1=-1:2 2N-1=0:2] PACT2[2pAct 2F=<:11 2N1=0:1 2N-1=-1:2 2N-1=0:2] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP1E')]
    procedure R4_KDPP1E_PACT2_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP1E(2, 'PACT2,OK'));
        Observer.Expect('cell', 'open[R1 R2 R1 2R2 2R1 2R2] PACT2[2R2 2pAct 2R2 2R2 2R2 2R1 2R2] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP3E')]
    procedure R4_KAPP3E_PACT2_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP3E(20, 'PACT2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=1:4 2R4 2N1=1:5 2R5 2N1=1:6 2R6 2N1=1:7 2R7 2N1=1:8 2R8 2N1=1:9 2R9 2N1=1:10 2R10 2N1=1:11 2R11 2N1=1:12 2R12 2N1=1:13 2R13 2N1=1:14 2R14 2N1=1:15 2R15 2N1=1:16 2R16 2N1=1:17 2R17 2N1=1:18 2R18 2N1=1:19 2R19 2N1=1:20 2R20 2R1 2N-1=0:1] PACT2[2R1 2pAct 2R1 2R1 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=1:4 2R4 2N1=1:5 2R5 2N1=1:6 2R6 2N1=1:7 2R7 2N1=1:8 2R8 2N1=1:9 2R9 2N1=1:10 2R10 2N1=1:11 2R11 2N1=1:12 2R12 2N1=1:13 2R13 2N1=1:14 2R14 2N1=1:15 2R15 2N1=1:16 2R16 2N1=1:17 2R17 2N1=1:18 2R18 2N1=1:19 2R19 2N1=1:20 2R20 2R1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP3E')]
    procedure R4_KAPP3E_SEL2_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP3E(20, 'SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=1:4 2R4 2N1=1:5 2R5 2N1=1:6 2R6 2N1=1:7 2R7 2N1=1:8 2R8 2N1=1:9 2R9 2N1=1:10 2R10 2N1=1:11 2R11 2N1=1:12 2R12 2N1=1:13 2R13 2N1=1:14 2R14 2N1=1:15 2R15 2N1=1:16 2R16 2N1=1:17 2R17 2N1=1:18 2R18 2N1=1:19 2R19 2N1=1:20 2R20 2R1 2N-1=0:1] SEL2[2R1 2sel 2=1~Doc: S1, Line No.: 1 2R1 2R1 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=1:4 2R4 2N1=1:5 2R5 2N1=1:6 2R6 2N1=1:7 2R7 2N1=1:8 2R8 2N1=1:9 2R9 2N1=1:10 2R10 2N1=1:11 2R11 2N1=1:12 2R12 2N1=1:13 2R13 2N1=1:14 2R14 2N1=1:15 2R15 2N1=1:16 2R16 2N1=1:17 2R17 2N1=1:18 2R18 2N1=1:19 2R19 2N1=1:20 2R20 2R1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP3E')]
    procedure R4_KAPP3E_FIRST2_SEL2_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP3E(20, 'FIRST2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=1:4 2R4 2N1=1:5 2R5 2N1=1:6 2R6 2N1=1:7 2R7 2N1=1:8 2R8 2N1=1:9 2R9 2N1=1:10 2R10 2N1=1:11 2R11 2N1=1:12 2R12 2N1=1:13 2R13 2N1=1:14 2R14 2N1=1:15 2R15 2N1=1:16 2R16 2N1=1:17 2R17 2N1=1:18 2R18 2N1=1:19 2R19 2N1=1:20 2R20 2R1 2N-1=0:1] FIRST2=1[] SEL2[2R1 2sel 2=1~Doc: S1, Line No.: 1 2R1 2R1 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=1:4 2R4 2N1=1:5 2R5 2N1=1:6 2R6 2N1=1:7 2R7 2N1=1:8 2R8 2N1=1:9 2R9 2N1=1:10 2R10 2N1=1:11 2R11 2N1=1:12 2R12 2N1=1:13 2R13 2N1=1:14 2R14 2N1=1:15 2R15 2N1=1:16 2R16 2N1=1:17 2R17 2N1=1:18 2R18 2N1=1:19 2R19 2N1=1:20 2R20 2R1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKAPP3E')]
    procedure R4_KAPP3E_PREV2_SEL2_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKAPP3E(20, 'PREV2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=1:4 2R4 2N1=1:5 2R5 2N1=1:6 2R6 2N1=1:7 2R7 2N1=1:8 2R8 2N1=1:9 2R9 2N1=1:10 2R10 2N1=1:11 2R11 2N1=1:12 2R12 2N1=1:13 2R13 2N1=1:14 2R14 2N1=1:15 2R15 2N1=1:16 2R16 2N1=1:17 2R17 2N1=1:18 2R18 2N1=1:19 2R19 2N1=1:20 2R20 2R1 2N-1=0:1] PREV2=0[] SEL2[2R1 2sel 2=1~Doc: S1, Line No.: 1 2R1 2R1 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=1:4 2R4 2N1=1:5 2R5 2N1=1:6 2R6 2N1=1:7 2R7 2N1=1:8 2R8 2N1=1:9 2R9 2N1=1:10 2R10 2N1=1:11 2R11 2N1=1:12 2R12 2N1=1:13 2R13 2N1=1:14 2R14 2N1=1:15 2R15 2N1=1:16 2R16 2N1=1:17 2R17 2N1=1:18 2R18 2N1=1:19 2R19 2N1=1:20 2R20 2R1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3E')]
    procedure R4_KDPP3E_SEL2_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3E(20, 'SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=-1:4 2R4 2N-1=-1:5 2R5 2N-1=-1:6 2R6 2N-1=-1:7 2R7 2N-1=-1:8 2R8 2N-1=-1:9 2R9 2N-1=-1:10 2R10 2N-1=-1:11 2R11 2N-1=-1:12 2R12 2N-1=-1:13 2R13 2N-1=-1:14 2R14 2N-1=-1:15 2R15 2N-1=-1:16 2R16 2N-1=-1:17 2R17 2N-1=-1:18 2R18 2N-1=-1:19 2R19 2N-1=-1:20 2R20 2N-1=0:20] SEL2[2R1 2R1 2sel 2=1~Doc: S1, Line No.: 1 2R1 2R1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=-1:4 2R4 2N-1=-1:5 2R5 2N-1=-1:6 2R6 2N-1=-1:7 2R7 2N-1=-1:8 2R8 2N-1=-1:9 2R9 2N-1=-1:10 2R10 2N-1=-1:11 2R11 2N-1=-1:12 2R12 2N-1=-1:13 2R13 2N-1=-1:14 2R14 2N-1=-1:15 2R15 2N-1=-1:16 2R16 2N-1=-1:17 2R17 2N-1=-1:18 2R18 2N-1=-1:19 2R19 2N-1=-1:20 2R20 2N-1=0:20] OK[2R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3E')]
    procedure R4_KDPP3E_FIRST2_SEL2_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3E(20, 'FIRST2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=-1:4 2R4 2N-1=-1:5 2R5 2N-1=-1:6 2R6 2N-1=-1:7 2R7 2N-1=-1:8 2R8 2N-1=-1:9 2R9 2N-1=-1:10 2R10 2N-1=-1:11 2R11 2N-1=-1:12 2R12 2N-1=-1:13 2R13 2N-1=-1:14 2R14 2N-1=-1:15 2R15 2N-1=-1:16 2R16 2N-1=-1:17 2R17 2N-1=-1:18 2R18 2N-1=-1:19 2R19 2N-1=-1:20 2R20 2N-1=0:20] FIRST2=1[] SEL2[2R20 2sel 2=1~Doc: S1, Line No.: 20 2R20 2R20 2F=<:120 2R20 2N1=1:19 2R19 2N1=1:18 2R18 2N1=1:17 2R17 2N1=1:16 2R16 2N1=1:15 2R15 2N1=1:14 2R14 2N1=1:13 2R13 2N1=1:12 2R12 2N1=1:11 2R11 2N1=1:10 2R10 2N1=1:9 2R9 2N1=1:8 2R8 2N1=1:7 2R7 2N1=1:6 2R6 2N1=1:5 2R5 2N1=1:4 2R4 2N1=1:3 2R3 2N1=1:2 2R2 2N1=1:1 2R1 2R20 2N-1=0:20 2R1 2N1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3E')]
    procedure R4_KDPP3E_PSET2_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3E(20, 'PSET2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=-1:4 2R4 2N-1=-1:5 2R5 2N-1=-1:6 2R6 2N-1=-1:7 2R7 2N-1=-1:8 2R8 2N-1=-1:9 2R9 2N-1=-1:10 2R10 2N-1=-1:11 2R11 2N-1=-1:12 2R12 2N-1=-1:13 2R13 2N-1=-1:14 2R14 2N-1=-1:15 2R15 2N-1=-1:16 2R16 2N-1=-1:17 2R17 2N-1=-1:18 2R18 2N-1=-1:19 2R19 2N-1=-1:20 2R20 2N-1=0:20] PSET2[] OK[2R1 F=:11 R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3E')]
    procedure R4_KDPP3E_SLNK_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3E(20, 'SLNK,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=-1:4 2R4 2N-1=-1:5 2R5 2N-1=-1:6 2R6 2N-1=-1:7 2R7 2N-1=-1:8 2R8 2N-1=-1:9 2R9 2N-1=-1:10 2R10 2N-1=-1:11 2R11 2N-1=-1:12 2R12 2N-1=-1:13 2R13 2N-1=-1:14 2R14 2N-1=-1:15 2R15 2N-1=-1:16 2R16 2N-1=-1:17 2R17 2N-1=-1:18 2R18 2N-1=-1:19 2R19 2N-1=-1:20 2R20 2N-1=0:20] SLNK[F=><:151 R51 N1=1:52 R52 N1=1:100 R100 N1=0:100 R51 N-1=0:51 2F=><:151 2R51 2N1=0:51 2N-1=-1:52 2R52 2N-1=-1:100 2R100 2N-1=0:100] OK[2R51] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP3E')]
    procedure R4_KDPP3E_GTKM_SEL2_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP3E(20, 'GTKM,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=-1:4 2R4 2N-1=-1:5 2R5 2N-1=-1:6 2R6 2N-1=-1:7 2R7 2N-1=-1:8 2R8 2N-1=-1:9 2R9 2N-1=-1:10 2R10 2N-1=-1:11 2R11 2N-1=-1:12 2R12 2N-1=-1:13 2R13 2N-1=-1:14 2R14 2N-1=-1:15 2R15 2N-1=-1:16 2R16 2N-1=-1:17 2R17 2N-1=-1:18 2R18 2N-1=-1:19 2R19 2N-1=-1:20 2R20 2N-1=0:20] GTKM=1[] SEL2[2R10 2R10 2sel 2=1~Doc: S1, Line No.: 10 2R10 2R10 2F=<:110 2R10 2N1=1:9 2R9 2N1=1:8 2R8 2N1=1:7 2R7 2N1=1:6 2R6 2N1=1:5 2R5 2N1=1:4 2R4 2N1=1:3 2R3 2N1=1:2 2R2 2N1=1:1 2R1 2N1=0:1 2R10 2N-1=-1:11 2R11 2N-1=-1:12 2R12 2N-1=-1:13 2R13 2N-1=-1:14 2R14 2N-1=-1:15 2R15 2N-1=-1:16 2R16 2N-1=-1:17 2R17 2N-1=-1:18 2R18 2N-1=-1:19 2R19 2N-1=-1:20 2R20 2N-1=0:20] OK[2R10] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP2E')]
    procedure R4_KDPP2E_FIRST2_SEL2_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP2E(20, 'FIRST2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=1:4 N1=1:5 N1=1:6 N1=1:7 N1=1:8 N1=1:9 N1=1:10 N1=1:11 N1=1:12 N1=1:13 N1=1:14 N1=1:15 N1=1:16 N1=1:17 N1=1:18 N1=1:19 N1=1:20 N-1=0:1 2F=><:11 2N1=0:1 2N-1=-1:2 2N-1=-1:3 2N-1=-1:4 2N-1=-1:5 2N-1=-1:6 2N-1=-1:7 2N-1=-1:8 2N-1=-1:9 2N-1=-1:10 2N-1=-1:11 2N-1=-1:12 2N-1=-1:13 2N-1=-1:14 2N-1=-1:15 2N-1=-1:16 2N-1=-1:17 2N-1=-1:18 2N-1=-1:19 2N-1=-1:20 2N-1=0:20] FIRST2=1[] SEL2[2sel 2=1~Doc: S1, Line No.: 20 2F=<:120 2N1=1:19 2N1=1:18 2N1=1:17 2N1=1:16 2N1=1:15 2N1=1:14 2N1=1:13 2N1=1:12 2N1=1:11 2N1=1:10 2N1=1:9 2N1=1:8 2N1=1:7 2N1=1:6 2N1=1:5 2N1=1:4 2N1=1:3 2N1=1:2 2N1=1:1 2N-1=0:20 2N1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP2E')]
    procedure R4_KDPP2E_SEL2_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP2E(20, 'SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=1:4 N1=1:5 N1=1:6 N1=1:7 N1=1:8 N1=1:9 N1=1:10 N1=1:11 N1=1:12 N1=1:13 N1=1:14 N1=1:15 N1=1:16 N1=1:17 N1=1:18 N1=1:19 N1=1:20 N-1=0:1 2F=><:11 2N1=0:1 2N-1=-1:2 2N-1=-1:3 2N-1=-1:4 2N-1=-1:5 2N-1=-1:6 2N-1=-1:7 2N-1=-1:8 2N-1=-1:9 2N-1=-1:10 2N-1=-1:11 2N-1=-1:12 2N-1=-1:13 2N-1=-1:14 2N-1=-1:15 2N-1=-1:16 2N-1=-1:17 2N-1=-1:18 2N-1=-1:19 2N-1=-1:20 2N-1=0:20] SEL2[2sel 2=1~Doc: S1, Line No.: 1 2F=<:11 2N1=0:1 2N-1=-1:2 2N-1=-1:3 2N-1=-1:4 2N-1=-1:5 2N-1=-1:6 2N-1=-1:7 2N-1=-1:8 2N-1=-1:9 2N-1=-1:10 2N-1=-1:11 2N-1=-1:12 2N-1=-1:13 2N-1=-1:14 2N-1=-1:15 2N-1=-1:16 2N-1=-1:17 2N-1=-1:18 2N-1=-1:19 2N-1=-1:20 2N-1=0:20] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP1E')]
    procedure R4_KDPP1E_LAST2_SEL2_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP1E(20, 'LAST2,SEL2,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R1 2R20 2R19 2R18 2R17 2R16 2R15 2R14 2R13 2R12 2R11 2R10 2R9 2R8 2R7 2R6 2R5 2R4 2R3 2R2 2R1 2R20] LAST2=1[] SEL2[2R1 2R1 2sel 2=1~Doc: S1, Line No.: 1 2R1 2R1 2R1 2R2 2R3 2R4 2R5 2R6 2R7 2R8 2R9 2R10 2R11 2R12 2R13 2R14 2R15 2R16 2R17 2R18 2R19 2R20] OK[2R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerKDPP1E')]
    procedure R4_KDPP1E_PACT2_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunKDPP1E(20, 'PACT2,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R1 2R20 2R19 2R18 2R17 2R16 2R15 2R14 2R13 2R12 2R11 2R10 2R9 2R8 2R7 2R6 2R5 2R4 2R3 2R2 2R1 2R20] PACT2[2R20 2pAct 2R20 2R20 2R20 2R19 2R18 2R17 2R16 2R15 2R14 2R13 2R12 2R11 2R10 2R9 2R8 2R7 2R6 2R5 2R4 2R3 2R2 2R1 2R20] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;
}
