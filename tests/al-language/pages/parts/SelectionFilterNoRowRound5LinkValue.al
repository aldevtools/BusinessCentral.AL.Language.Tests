// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-setselectionfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), SH Trace (53001); the LT R4N tables and data codeunit of the SelectionFilterNoRowRound4*.al files
// Probe (al-runner 12054, 12055): a ListPlus lookup page with two linked parts. G = the test filters the second part first.
// Rule of this file:
//   SetValue on the host field that the SubPageLink reads. The new view has 1 to 45 rows (lines 51 and up). The part then
//   stands on line 51, the lowest one, ascending or descending, with the primary key or the link field as sort key, also
//   without any trigger. From 20 rows the reads differ.
//   Kinds: P3 = OnFindRecord, OnNextRecord and OnAfterGetRecord, P2 = the first two, P1 = OnAfterGetRecord alone, P0 = no trigger;
//   R = read-only, E = editable. The name of a test says the kind, the steps and the row count.
//   Measured on BC 28.5, 27.5 and 29.0 in standalone apps.
// BC versions: 27-29

// local object: the linked part with the PartSel action; its view, Editable and triggers are what is measured
page 76825 "LT R4N 5QDP0E P"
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

// local object: the linked part with the PartSel action; its view, Editable and triggers are what is measured
page 76828 "LT R4N 5QDP0E P2"
{
    PageType = ListPart;
    SourceTable = "LT R4N Line";
    SourceTableView = sorting(Doc, "Line No.") order(descending) where(Kind = const('S'));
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
page 76834 "LT R4N 5QDP0E H"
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
            part(Lines; "LT R4N 5QDP0E P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R4N 5QDP0E P2")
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

// local object: the linked part with the PartSel action; its view, Editable and triggers are what is measured
page 76840 "LT R4N 5KAP0E P"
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

// local object: the linked part with the PartSel action; its view, Editable and triggers are what is measured
page 76841 "LT R4N 5KAP0E P2"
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
page 76849 "LT R4N 5KAP0E H"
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
            part(Lines; "LT R4N 5KAP0E P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R4N 5KAP0E P2")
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

// local object: the linked part with the PartSel action; its view, Editable and triggers are what is measured
page 76850 "LT R4N 5QDP1E P"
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

// local object: the linked part with the PartSel action; its view, Editable and triggers are what is measured
page 76860 "LT R4N 5QDP1E P2"
{
    PageType = ListPart;
    SourceTable = "LT R4N Line";
    SourceTableView = sorting(Doc, "Line No.") order(descending) where(Kind = const('S'));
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
page 76861 "LT R4N 5QDP1E H"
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
            part(Lines; "LT R4N 5QDP1E P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R4N 5QDP1E P2")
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

// local object: the linked part with the PartSel action; its view, Editable and triggers are what is measured
page 76862 "LT R4N 5KAP1E P"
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

// local object: the linked part with the PartSel action; its view, Editable and triggers are what is measured
page 76871 "LT R4N 5KAP1E P2"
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
page 76872 "LT R4N 5KAP1E H"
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
            part(Lines; "LT R4N 5KAP1E P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R4N 5KAP1E P2")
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

// local object: the linked part with the PartSel action; its view, Editable and triggers are what is measured
page 76877 "LT R4N 5QDP2E P"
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

// local object: the linked part with the PartSel action; its view, Editable and triggers are what is measured
page 76878 "LT R4N 5QDP2E P2"
{
    PageType = ListPart;
    SourceTable = "LT R4N Line";
    SourceTableView = sorting(Doc, "Line No.") order(descending) where(Kind = const('S'));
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
page 76879 "LT R4N 5QDP2E H"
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
            part(Lines; "LT R4N 5QDP2E P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R4N 5QDP2E P2")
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

// local object: the linked part with the PartSel action; its view, Editable and triggers are what is measured
page 76900 "LT R4N 5QAP3E P"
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

// local object: the linked part with the PartSel action; its view, Editable and triggers are what is measured
page 76901 "LT R4N 5QAP3E P2"
{
    PageType = ListPart;
    SourceTable = "LT R4N Line";
    SourceTableView = sorting(Doc, "Line No.") where(Kind = const('S'));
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
page 76912 "LT R4N 5QAP3E H"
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
            part(Lines; "LT R4N 5QAP3E P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R4N 5QAP3E P2")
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

// local object: the driver of the cells of this group
codeunit 76026 "SFR5 Link Value Part Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;
        RowCount: Integer;

    local procedure FillLinked(Rows: Integer)
    var
        Line: Record "LT R4N Line";
        i: Integer;
    begin
        Line.SetRange(Cust, 2);
        Line.DeleteAll();
        for i := 1 to Rows do begin
            Line.Init();
            Line.Doc := 'S1';
            Line."Line No." := 50 + i;
            Line.Cust := 2;
            Line.Kind := 'S';
            Line.Srt := ((50 + i) * 13) mod 23;
            Line.Insert();
        end;
    end;

    [ModalPageHandler]
    procedure ModalHandler5QDP0E(var Host: TestPage "LT R4N 5QDP0E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            Play5QDP0E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure Play5QDP0E(var Host: TestPage "LT R4N 5QDP0E H"; Step: Text; var Res: Text)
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
                if not TrySet25QDP0E(Host) then
                    Res := '!' + GetLastErrorText();
        end;
    end;

    [TryFunction]
    local procedure TrySet25QDP0E(var Host: TestPage "LT R4N 5QDP0E H")
    begin
        Host.Lines2.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TrySet5QDP0E(var Host: TestPage "LT R4N 5QDP0E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModal5QDP0E(var Host: Page "LT R4N 5QDP0E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySel5QDP0E(var Host: Page "LT R4N 5QDP0E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet5QDP0E(var Host: Page "LT R4N 5QDP0E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run5QDP0E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N 5QDP0E H";
        Result: Action;
        Value: Text;
        Step: Text;
    begin
        RowCount := Rows;
        Data.Fill(3);
        FillLinked(Rows);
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
            if TryRunModal5QDP0E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySel5QDP0E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet5QDP0E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandler5KAP0E(var Host: TestPage "LT R4N 5KAP0E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            Play5KAP0E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure Play5KAP0E(var Host: TestPage "LT R4N 5KAP0E H"; Step: Text; var Res: Text)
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
                if not TrySet25KAP0E(Host) then
                    Res := '!' + GetLastErrorText();
        end;
    end;

    [TryFunction]
    local procedure TrySet25KAP0E(var Host: TestPage "LT R4N 5KAP0E H")
    begin
        Host.Lines2.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TrySet5KAP0E(var Host: TestPage "LT R4N 5KAP0E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModal5KAP0E(var Host: Page "LT R4N 5KAP0E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySel5KAP0E(var Host: Page "LT R4N 5KAP0E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet5KAP0E(var Host: Page "LT R4N 5KAP0E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run5KAP0E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N 5KAP0E H";
        Result: Action;
        Value: Text;
        Step: Text;
    begin
        RowCount := Rows;
        Data.Fill(3);
        FillLinked(Rows);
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
            if TryRunModal5KAP0E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySel5KAP0E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet5KAP0E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandler5QDP1E(var Host: TestPage "LT R4N 5QDP1E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            Play5QDP1E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure Play5QDP1E(var Host: TestPage "LT R4N 5QDP1E H"; Step: Text; var Res: Text)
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
                if not TrySet25QDP1E(Host) then
                    Res := '!' + GetLastErrorText();
        end;
    end;

    [TryFunction]
    local procedure TrySet25QDP1E(var Host: TestPage "LT R4N 5QDP1E H")
    begin
        Host.Lines2.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TrySet5QDP1E(var Host: TestPage "LT R4N 5QDP1E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModal5QDP1E(var Host: Page "LT R4N 5QDP1E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySel5QDP1E(var Host: Page "LT R4N 5QDP1E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet5QDP1E(var Host: Page "LT R4N 5QDP1E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run5QDP1E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N 5QDP1E H";
        Result: Action;
        Value: Text;
        Step: Text;
    begin
        RowCount := Rows;
        Data.Fill(3);
        FillLinked(Rows);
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
            if TryRunModal5QDP1E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySel5QDP1E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet5QDP1E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandler5KAP1E(var Host: TestPage "LT R4N 5KAP1E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            Play5KAP1E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure Play5KAP1E(var Host: TestPage "LT R4N 5KAP1E H"; Step: Text; var Res: Text)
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
                if not TrySet25KAP1E(Host) then
                    Res := '!' + GetLastErrorText();
        end;
    end;

    [TryFunction]
    local procedure TrySet25KAP1E(var Host: TestPage "LT R4N 5KAP1E H")
    begin
        Host.Lines2.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TrySet5KAP1E(var Host: TestPage "LT R4N 5KAP1E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModal5KAP1E(var Host: Page "LT R4N 5KAP1E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySel5KAP1E(var Host: Page "LT R4N 5KAP1E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet5KAP1E(var Host: Page "LT R4N 5KAP1E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run5KAP1E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N 5KAP1E H";
        Result: Action;
        Value: Text;
        Step: Text;
    begin
        RowCount := Rows;
        Data.Fill(3);
        FillLinked(Rows);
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
            if TryRunModal5KAP1E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySel5KAP1E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet5KAP1E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandler5QDP2E(var Host: TestPage "LT R4N 5QDP2E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            Play5QDP2E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure Play5QDP2E(var Host: TestPage "LT R4N 5QDP2E H"; Step: Text; var Res: Text)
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
                if not TrySet25QDP2E(Host) then
                    Res := '!' + GetLastErrorText();
        end;
    end;

    [TryFunction]
    local procedure TrySet25QDP2E(var Host: TestPage "LT R4N 5QDP2E H")
    begin
        Host.Lines2.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TrySet5QDP2E(var Host: TestPage "LT R4N 5QDP2E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModal5QDP2E(var Host: Page "LT R4N 5QDP2E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySel5QDP2E(var Host: Page "LT R4N 5QDP2E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet5QDP2E(var Host: Page "LT R4N 5QDP2E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run5QDP2E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N 5QDP2E H";
        Result: Action;
        Value: Text;
        Step: Text;
    begin
        RowCount := Rows;
        Data.Fill(3);
        FillLinked(Rows);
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
            if TryRunModal5QDP2E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySel5QDP2E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet5QDP2E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandler5QAP3E(var Host: TestPage "LT R4N 5QAP3E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            Play5QAP3E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure Play5QAP3E(var Host: TestPage "LT R4N 5QAP3E H"; Step: Text; var Res: Text)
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
                if not TrySet25QAP3E(Host) then
                    Res := '!' + GetLastErrorText();
        end;
    end;

    [TryFunction]
    local procedure TrySet25QAP3E(var Host: TestPage "LT R4N 5QAP3E H")
    begin
        Host.Lines2.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TrySet5QAP3E(var Host: TestPage "LT R4N 5QAP3E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModal5QAP3E(var Host: Page "LT R4N 5QAP3E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySel5QAP3E(var Host: Page "LT R4N 5QAP3E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet5QAP3E(var Host: Page "LT R4N 5QAP3E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run5QAP3E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N 5QAP3E H";
        Result: Action;
        Value: Text;
        Step: Text;
    begin
        RowCount := Rows;
        Data.Fill(3);
        FillLinked(Rows);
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
            if TryRunModal5QAP3E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySel5QAP3E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet5QAP3E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler5QDP0E')]
    procedure R5_QDP0E_SLNK_SEL2_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5QDP0E(2, 'SLNK,SEL2,OK'));
        Observer.Expect('cell', 'open[] SLNK[] SEL2[2sel 2=1~Doc: S1, Line No.: 51] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5QDP0E')]
    procedure R5_QDP0E_SLNK_SEL2_OK_10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5QDP0E(10, 'SLNK,SEL2,OK'));
        Observer.Expect('cell', 'open[] SLNK[] SEL2[2sel 2=1~Doc: S1, Line No.: 51] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5QDP0E')]
    procedure R5_QDP0E_G_SLNK_SEL2_OK_45()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5QDP0E(45, 'G,SLNK,SEL2,OK'));
        Observer.Expect('cell', 'open[] G[] SLNK[] SEL2[2sel 2=1~Doc: S1, Line No.: 51] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5KAP0E')]
    procedure R5_KAP0E_SLNK_SEL2_OK_45()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5KAP0E(45, 'SLNK,SEL2,OK'));
        Observer.Expect('cell', 'open[] SLNK[] SEL2[2sel 2=1~Doc: S1, Line No.: 51] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5QDP1E')]
    procedure R5_QDP1E_G_SLNK_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5QDP1E(2, 'G,SLNK,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R3 2R2 2R1 2R3] G[2R3 2R2 2R1] SLNK[R51 R52 R51 2R51 2R52] OK[2R51] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5QDP1E')]
    procedure R5_QDP1E_G_SLNK_OK_10()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5QDP1E(10, 'G,SLNK,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R3 2R2 2R1 2R3] G[2R3 2R2 2R1] SLNK[R51 R52 R53 R54 R55 R56 R57 R58 R59 R60 R51 2R51 2R52 2R53 2R54 2R55 2R56 2R57 2R58 2R59 2R60] OK[2R51] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5QDP1E')]
    procedure R5_QDP1E_G_SLNK_OK_19()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5QDP1E(19, 'G,SLNK,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R3 2R2 2R1 2R3] G[2R3 2R2 2R1] SLNK[R51 R52 R53 R54 R55 R56 R57 R58 R59 R60 R61 R62 R63 R64 R65 R66 R67 R68 R69 R51 2R51 2R52 2R53 2R54 2R55 2R56 2R57 2R58 2R59 2R60 2R61 2R62 2R63 2R64 2R65 2R66 2R67 2R68 2R69] OK[2R51] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5QDP1E')]
    procedure R5_QDP1E_SLNK_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5QDP1E(2, 'SLNK,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R3 2R2 2R1 2R3] SLNK[R51 R52 R51 2R51 2R52] OK[2R51] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5QDP1E')]
    procedure R5_QDP1E_SLNK_OK_45()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5QDP1E(45, 'SLNK,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R3 2R2 2R1 2R3] SLNK[R51 R52 R53 R54 R55 R56 R57 R58 R59 R60 R61 R62 R63 R64 R65 R66 R67 R68 R69 R70 R51 R70 R71 R72 R73 R74 R75 R76 R77 R78 R79 R80 R81 R82 R83 R84 R85 R86 R87 R88 R89 R90 2R51 2R52 2R53 2R54 2R55 2R56 2R57 2R58 2R59 2R60 2R61 2R62 2R63 2R64 2R65 2R66 2R67 2R68 2R69 2R70 2R71 2R51 2R71 2R72 2R73 2R74 2R75 2R76 2R77 2R78 2R79 2R80 2R81 2R82 2R83 2R84 2R85 2R86 2R87 2R88 2R89 2R90 2R91] OK[2R51 R51] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5KAP1E')]
    procedure R5_KAP1E_SLNK_OK_19()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5KAP1E(19, 'SLNK,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] SLNK[R51 R52 R53 R54 R55 R56 R57 R58 R59 R60 R61 R62 R63 R64 R65 R66 R67 R68 R69 R51 2R51 2R52 2R53 2R54 2R55 2R56 2R57 2R58 2R59 2R60 2R61 2R62 2R63 2R64 2R65 2R66 2R67 2R68 2R69 2R51] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5KAP1E')]
    procedure R5_KAP1E_SLNK_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5KAP1E(20, 'SLNK,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] SLNK[R51 R52 R53 R54 R55 R56 R57 R58 R59 R60 R61 R62 R63 R64 R65 R66 R67 R68 R69 R70 R51 2R51 2R52 2R53 2R54 2R55 2R56 2R57 2R58 2R59 2R60 2R61 2R62 2R63 2R64 2R65 2R66 2R67 2R68 2R69 2R70 2R51] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5KAP1E')]
    procedure R5_KAP1E_SLNK_OK_45()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5KAP1E(45, 'SLNK,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] SLNK[R51 R52 R53 R54 R55 R56 R57 R58 R59 R60 R61 R62 R63 R64 R65 R66 R67 R68 R69 R70 R51 R70 R71 R72 R73 R74 R75 R76 R77 R78 R79 R80 R81 R82 R83 R84 R85 R86 R87 R88 R89 R90 2R51 2R52 2R53 2R54 2R55 2R56 2R57 2R58 2R59 2R60 2R61 2R62 2R63 2R64 2R65 2R66 2R67 2R68 2R69 2R70 2R51 2R70 2R71 2R72 2R73 2R74 2R75 2R76 2R77 2R78 2R79 2R80 2R81 2R82 2R83 2R84 2R85 2R86 2R87 2R88 2R89 2R90] OK[2R51 R51] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5QDP2E')]
    procedure R5_QDP2E_SLNK_SEL2_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5QDP2E(1, 'SLNK,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=0:3 N-1=0:1 2F=><:11 2N1=0:1 2N-1=-1:2 2N-1=-1:3 2N-1=0:3] SLNK[F=><:151 N1=0:51 N-1=0:51 2F=><:151 2N1=0:51 2N-1=0:51] SEL2[2sel 2=1~Doc: S1, Line No.: 51 2F=<:151 2N1=0:51 2N-1=0:51] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5QDP2E')]
    procedure R5_QDP2E_SLNK_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5QDP2E(20, 'SLNK,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=0:3 N-1=0:1 2F=><:11 2N1=0:1 2N-1=-1:2 2N-1=-1:3 2N-1=0:3] SLNK[F=><:151 N1=1:52 N1=1:53 N1=1:54 N1=1:55 N1=1:56 N1=1:57 N1=1:58 N1=1:59 N1=1:60 N1=1:61 N1=1:62 N1=1:63 N1=1:64 N1=1:65 N1=1:66 N1=1:67 N1=1:68 N1=1:69 N1=1:70 N-1=0:51 N1=0:70 2F=><:151 2N1=0:51 2N-1=-1:52 2N-1=-1:53 2N-1=-1:54 2N-1=-1:55 2N-1=-1:56 2N-1=-1:57 2N-1=-1:58 2N-1=-1:59 2N-1=-1:60 2N-1=-1:61 2N-1=-1:62 2N-1=-1:63 2N-1=-1:64 2N-1=-1:65 2N-1=-1:66 2N-1=-1:67 2N-1=-1:68 2N-1=-1:69 2N-1=-1:70 2N-1=0:70] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5QAP3E')]
    procedure R5_QAP3E_SLNK_OK_19()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5QAP3E(19, 'SLNK,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] SLNK[F=><:151 R51 N1=1:52 R52 N1=1:53 R53 N1=1:54 R54 N1=1:55 R55 N1=1:56 R56 N1=1:57 R57 N1=1:58 R58 N1=1:59 R59 N1=1:60 R60 N1=1:61 R61 N1=1:62 R62 N1=1:63 R63 N1=1:64 R64 N1=1:65 R65 N1=1:66 R66 N1=1:67 R67 N1=1:68 R68 N1=1:69 R69 N1=0:69 R51 N-1=0:51 2F=><:151 2R51 2N1=1:52 2R52 2N1=1:53 2R53 2N1=1:54 2R54 2N1=1:55 2R55 2N1=1:56 2R56 2N1=1:57 2R57 2N1=1:58 2R58 2N1=1:59 2R59 2N1=1:60 2R60 2N1=1:61 2R61 2N1=1:62 2R62 2N1=1:63 2R63 2N1=1:64 2R64 2N1=1:65 2R65 2N1=1:66 2R66 2N1=1:67 2R67 2N1=1:68 2R68 2N1=1:69 2R69 2N1=0:69 2R51 2N-1=0:51] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5QAP3E')]
    procedure R5_QAP3E_SLNK_OK_45()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5QAP3E(45, 'SLNK,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] SLNK[F=><:151 R51 N1=1:52 R52 N1=1:53 R53 N1=1:54 R54 N1=1:55 R55 N1=1:56 R56 N1=1:57 R57 N1=1:58 R58 N1=1:59 R59 N1=1:60 R60 N1=1:61 R61 N1=1:62 R62 N1=1:63 R63 N1=1:64 R64 N1=1:65 R65 N1=1:66 R66 N1=1:67 R67 N1=1:68 R68 N1=1:69 R69 N1=1:70 R70 R51 N-1=0:51 R70 N1=1:71 R71 N1=1:72 R72 N1=1:73 R73 N1=1:74 R74 N1=1:75 R75 N1=1:76 R76 N1=1:77 R77 N1=1:78 R78 N1=1:79 R79 N1=1:80 R80 N1=1:81 R81 N1=1:82 R82 N1=1:83 R83 N1=1:84 R84 N1=1:85 R85 N1=1:86 R86 N1=1:87 R87 N1=1:88 R88 N1=1:89 R89 N1=1:90 R90 2F=><:151 2R51 2N1=1:52 2R52 2N1=1:53 2R53 2N1=1:54 2R54 2N1=1:55 2R55 2N1=1:56 2R56 2N1=1:57 2R57 2N1=1:58 2R58 2N1=1:59 2R59 2N1=1:60 2R60 2N1=1:61 2R61 2N1=1:62 2R62 2N1=1:63 2R63 2N1=1:64 2R64 2N1=1:65 2R65 2N1=1:66 2R66 2N1=1:67 2R67 2N1=1:68 2R68 2N1=1:69 2R69 2N1=1:70 2R70 2R51 2N-1=0:51 2R70 2N1=1:71 2R71 2N1=1:72 2R72 2N1=1:73 2R73 2N1=1:74 2R74 2N1=1:75 2R75 2N1=1:76 2R76 2N1=1:77 2R77 2N1=1:78 2R78 2N1=1:79 2R79 2N1=1:80 2R80 2N1=1:81 2R81 2N1=1:82 2R82 2N1=1:83 2R83 2N1=1:84 2R84 2N1=1:85 2R85 2N1=1:86 2R86 2N1=1:87 2R87 2N1=1:88 2R88 2N1=1:89 2R89 2N1=1:90 2R90] OK[2R51 R51] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;
}
