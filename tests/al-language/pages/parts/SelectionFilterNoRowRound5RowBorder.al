// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-setselectionfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), SH Trace (53001); the LT R4N tables and data codeunit of the SelectionFilterNoRowRound4*.al files
// Probe (al-runner 12054, 12055): a ListPlus lookup page with two linked parts. G = the test filters the second part first.
// Rule of this file:
//   The second part sorts by the link field. Cells on both sides of a full load (19 and 21 rows, also 2 and 45), and NEXT
//   on a part with 1 row.
//   Kinds: P3 = OnFindRecord, OnNextRecord and OnAfterGetRecord, P2 = the first two, P1 = OnAfterGetRecord alone, P0 = no trigger;
//   R = read-only, E = editable. The name of a test says the kind, the steps and the row count.
//   Measured on BC 28.5, 27.5 and 29.0 in standalone apps.
// BC versions: 27-29

// local object: the linked part with the PartSel action; its view, Editable and triggers are what is measured
page 76924 "LT R4N 5BAP1E P"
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
page 76925 "LT R4N 5BAP1E P2"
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
page 76926 "LT R4N 5BAP1E H"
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
            part(Lines; "LT R4N 5BAP1E P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R4N 5BAP1E P2")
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
page 76927 "LT R4N 5SAP3E P"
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
page 76928 "LT R4N 5SAP3E P2"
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
page 76929 "LT R4N 5SAP3E H"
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
            part(Lines; "LT R4N 5SAP3E P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R4N 5SAP3E P2")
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
page 76930 "LT R4N 5SAP1E P"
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
page 76931 "LT R4N 5SAP1E P2"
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
page 76932 "LT R4N 5SAP1E H"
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
            part(Lines; "LT R4N 5SAP1E P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R4N 5SAP1E P2")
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
page 76933 "LT R4N 5FDP2E P"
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
page 76934 "LT R4N 5FDP2E P2"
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
page 76935 "LT R4N 5FDP2E H"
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
            part(Lines; "LT R4N 5FDP2E P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R4N 5FDP2E P2")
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
codeunit 76028 "SFR5 Row Border Part Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;
        RowCount: Integer;

    [ModalPageHandler]
    procedure ModalHandler5BAP1E(var Host: TestPage "LT R4N 5BAP1E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            Play5BAP1E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure Play5BAP1E(var Host: TestPage "LT R4N 5BAP1E H"; Step: Text; var Res: Text)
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
                if not TrySet25BAP1E(Host) then
                    Res := '!' + GetLastErrorText();
        end;
    end;

    [TryFunction]
    local procedure TrySet25BAP1E(var Host: TestPage "LT R4N 5BAP1E H")
    begin
        Host.Lines2.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TrySet5BAP1E(var Host: TestPage "LT R4N 5BAP1E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModal5BAP1E(var Host: Page "LT R4N 5BAP1E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySel5BAP1E(var Host: Page "LT R4N 5BAP1E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet5BAP1E(var Host: Page "LT R4N 5BAP1E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run5BAP1E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N 5BAP1E H";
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
            if TryRunModal5BAP1E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySel5BAP1E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet5BAP1E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandler5SAP3E(var Host: TestPage "LT R4N 5SAP3E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            Play5SAP3E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure Play5SAP3E(var Host: TestPage "LT R4N 5SAP3E H"; Step: Text; var Res: Text)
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
                if not TrySet25SAP3E(Host) then
                    Res := '!' + GetLastErrorText();
        end;
    end;

    [TryFunction]
    local procedure TrySet25SAP3E(var Host: TestPage "LT R4N 5SAP3E H")
    begin
        Host.Lines2.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TrySet5SAP3E(var Host: TestPage "LT R4N 5SAP3E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModal5SAP3E(var Host: Page "LT R4N 5SAP3E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySel5SAP3E(var Host: Page "LT R4N 5SAP3E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet5SAP3E(var Host: Page "LT R4N 5SAP3E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run5SAP3E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N 5SAP3E H";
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
            if TryRunModal5SAP3E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySel5SAP3E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet5SAP3E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandler5SAP1E(var Host: TestPage "LT R4N 5SAP1E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            Play5SAP1E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure Play5SAP1E(var Host: TestPage "LT R4N 5SAP1E H"; Step: Text; var Res: Text)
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
                if not TrySet25SAP1E(Host) then
                    Res := '!' + GetLastErrorText();
        end;
    end;

    [TryFunction]
    local procedure TrySet25SAP1E(var Host: TestPage "LT R4N 5SAP1E H")
    begin
        Host.Lines2.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TrySet5SAP1E(var Host: TestPage "LT R4N 5SAP1E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModal5SAP1E(var Host: Page "LT R4N 5SAP1E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySel5SAP1E(var Host: Page "LT R4N 5SAP1E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet5SAP1E(var Host: Page "LT R4N 5SAP1E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run5SAP1E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N 5SAP1E H";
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
            if TryRunModal5SAP1E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySel5SAP1E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet5SAP1E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandler5FDP2E(var Host: TestPage "LT R4N 5FDP2E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            Play5FDP2E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure Play5FDP2E(var Host: TestPage "LT R4N 5FDP2E H"; Step: Text; var Res: Text)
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
                if not TrySet25FDP2E(Host) then
                    Res := '!' + GetLastErrorText();
        end;
    end;

    [TryFunction]
    local procedure TrySet25FDP2E(var Host: TestPage "LT R4N 5FDP2E H")
    begin
        Host.Lines2.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TrySet5FDP2E(var Host: TestPage "LT R4N 5FDP2E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModal5FDP2E(var Host: Page "LT R4N 5FDP2E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySel5FDP2E(var Host: Page "LT R4N 5FDP2E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet5FDP2E(var Host: Page "LT R4N 5FDP2E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run5FDP2E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N 5FDP2E H";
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
            if TryRunModal5FDP2E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySel5FDP2E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet5FDP2E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler5BAP1E')]
    procedure R5_BAP1E_NEXT2_PACT2_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5BAP1E(1, 'NEXT2,PACT2,OK'));
        Observer.Expect('cell', 'open[R1 2R1] NEXT2=1[] PACT2[2R0 2pAct 2R1 2R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5BAP1E')]
    procedure R5_BAP1E_NEXT2_SEL2_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5BAP1E(2, 'NEXT2,SEL2,OK'));
        Observer.Expect('cell', 'open[R1 R2 R1 2R1 2R2 2R1] NEXT2=1[] SEL2[2R2 2R2 2sel 2=1~Doc: S1, Line No.: 2 2R2 2R2 2R2 2R1] OK[2R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5BAP1E')]
    procedure R5_BAP1E_LAST2_PACT2_OK_19()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5BAP1E(19, 'LAST2,PACT2,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R1 2R1 2R2 2R3 2R4 2R5 2R6 2R7 2R8 2R9 2R10 2R11 2R12 2R13 2R14 2R15 2R16 2R17 2R18 2R19 2R1] LAST2=1[] PACT2[2R19 2R19 2pAct 2R19 2R19 2R19 2R18 2R17 2R16 2R15 2R14 2R13 2R12 2R11 2R10 2R9 2R8 2R7 2R6 2R5 2R4 2R3 2R2 2R1] OK[2R19] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5BAP1E')]
    procedure R5_BAP1E_LAST2_PACT2_OK_21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5BAP1E(21, 'LAST2,PACT2,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R1 2R1 2R2 2R3 2R4 2R5 2R6 2R7 2R8 2R9 2R10 2R11 2R12 2R13 2R14 2R15 2R16 2R17 2R18 2R19 2R20 2R1] LAST2=1[2R20 2R21] PACT2[2R21 2R21 2pAct 2R21 2R21 2R21 2R20 2R19 2R18 2R17 2R16 2R15 2R14 2R13 2R12 2R11 2R10 2R9 2R8 2R7 2R6 2R5 2R4 2R3 2R2 2R1] OK[2R21] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5BAP1E')]
    procedure R5_BAP1E_G_LAST2_SEL2_OK_45()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5BAP1E(45, 'G,LAST2,SEL2,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R1 2R1 2R2 2R3 2R4 2R5 2R6 2R7 2R8 2R9 2R10 2R11 2R12 2R13 2R14 2R15 2R16 2R17 2R18 2R19 2R20 2R1] G[2R1 2R2 2R3 2R4 2R5 2R6 2R7 2R8 2R9 2R10 2R11 2R12 2R13 2R14 2R15 2R16 2R17 2R18 2R19 2R20] LAST2=1[2R1 2R20 2R21 2R22 2R23 2R24 2R25 2R26 2R27 2R28 2R29 2R30 2R31 2R32 2R33 2R34 2R35 2R36 2R37 2R38 2R39 2R40 2R41 2R42 2R43 2R44 2R45] SEL2[2R45 2R45 2sel 2=1~Doc: S1, Line No.: 45 2R45 2R45 2R45 2R44 2R43 2R42 2R41 2R40 2R39 2R38 2R37 2R36 2R35 2R34 2R33 2R32 2R31 2R30 2R29 2R28 2R27 2R26 2R25 2R45 2R25 2R24 2R23 2R22 2R21 2R20 2R19 2R18 2R17 2R16 2R15 2R14 2R13 2R12 2R11 2R10 2R9 2R8 2R7 2R6 2R5 2R45 2R5 2R4 2R3 2R2 2R1] OK[2R45] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5SAP3E')]
    procedure R5_SAP3E_PSET2_OK_19()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5SAP3E(19, 'PSET2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=0:19 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=1:4 2R4 2N1=1:5 2R5 2N1=1:6 2R6 2N1=1:7 2R7 2N1=1:8 2R8 2N1=1:9 2R9 2N1=1:10 2R10 2N1=1:11 2R11 2N1=1:12 2R12 2N1=1:13 2R13 2N1=1:14 2R14 2N1=1:15 2R15 2N1=1:16 2R16 2N1=1:17 2R17 2N1=1:18 2R18 2N1=1:19 2R19 2N1=0:19 2R1 2N-1=0:1] PSET2[] OK[F=:11 R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5SAP3E')]
    procedure R5_SAP3E_PSET2_OK_21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5SAP3E(21, 'PSET2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=1:4 2R4 2N1=1:5 2R5 2N1=1:6 2R6 2N1=1:7 2R7 2N1=1:8 2R8 2N1=1:9 2R9 2N1=1:10 2R10 2N1=1:11 2R11 2N1=1:12 2R12 2N1=1:13 2R13 2N1=1:14 2R14 2N1=1:15 2R15 2N1=1:16 2R16 2N1=1:17 2R17 2N1=1:18 2R18 2N1=1:19 2R19 2N1=1:20 2R20 2R1 2N-1=0:1] PSET2[] OK[F=:11 R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5SAP3E')]
    procedure R5_SAP3E_PSET2_CA_45()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5SAP3E(45, 'PSET2,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=1:4 2R4 2N1=1:5 2R5 2N1=1:6 2R6 2N1=1:7 2R7 2N1=1:8 2R8 2N1=1:9 2R9 2N1=1:10 2R10 2N1=1:11 2R11 2N1=1:12 2R12 2N1=1:13 2R13 2N1=1:14 2R14 2N1=1:15 2R15 2N1=1:16 2R16 2N1=1:17 2R17 2N1=1:18 2R18 2N1=1:19 2R19 2N1=1:20 2R20 2R1 2N-1=0:1] PSET2[] CA[F=:11 R1 F=:11 R1 2R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5SAP1E')]
    procedure R5_SAP1E_PSET2_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5SAP1E(2, 'PSET2,OK'));
        Observer.Expect('cell', 'open[R1 R2 R1 2R1 2R2 2R1] PSET2[] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5SAP1E')]
    procedure R5_SAP1E_PSET2_OK_21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5SAP1E(21, 'PSET2,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R1 2R1 2R2 2R3 2R4 2R5 2R6 2R7 2R8 2R9 2R10 2R11 2R12 2R13 2R14 2R15 2R16 2R17 2R18 2R19 2R20 2R1] PSET2[] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5SAP1E')]
    procedure R5_SAP1E_G_PSET2_CA_21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5SAP1E(21, 'G,PSET2,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R1 2R1 2R2 2R3 2R4 2R5 2R6 2R7 2R8 2R9 2R10 2R11 2R12 2R13 2R14 2R15 2R16 2R17 2R18 2R19 2R20 2R1] G[2R1 2R2 2R3 2R4 2R5 2R6 2R7 2R8 2R9 2R10 2R11 2R12 2R13 2R14 2R15 2R16 2R17 2R18 2R19 2R20] PSET2[] CA[2R1 R1 R1 2R1 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5FDP2E')]
    procedure R5_FDP2E_PACT2_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5FDP2E(2, 'PACT2,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=0:2 N-1=0:1 2F=><:11 2N1=0:1 2N-1=-1:2 2N-1=0:2] PACT2[2pAct 2F=<:11 2N1=0:1 2N-1=-1:2 2N-1=0:2] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5FDP2E')]
    procedure R5_FDP2E_G_PACT2_OK_19()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5FDP2E(19, 'G,PACT2,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=1:4 N1=1:5 N1=1:6 N1=1:7 N1=1:8 N1=1:9 N1=1:10 N1=1:11 N1=1:12 N1=1:13 N1=1:14 N1=1:15 N1=1:16 N1=1:17 N1=1:18 N1=1:19 N1=0:19 N-1=0:1 2F=><:11 2N1=0:1 2N-1=-1:2 2N-1=-1:3 2N-1=-1:4 2N-1=-1:5 2N-1=-1:6 2N-1=-1:7 2N-1=-1:8 2N-1=-1:9 2N-1=-1:10 2N-1=-1:11 2N-1=-1:12 2N-1=-1:13 2N-1=-1:14 2N-1=-1:15 2N-1=-1:16 2N-1=-1:17 2N-1=-1:18 2N-1=-1:19 2N-1=0:19] G[2F-:119 2N1=1:18 2N1=1:17 2N1=1:16 2N1=1:15 2N1=1:14 2N1=1:13 2N1=1:12 2N1=1:11 2N1=1:10 2N1=1:9 2N1=1:8 2N1=1:7 2N1=1:6 2N1=1:5 2N1=1:4 2N1=1:3 2N1=1:2 2N1=1:1 2N1=0:1] PACT2[2pAct 2F=<:119 2N1=1:18 2N1=1:17 2N1=1:16 2N1=1:15 2N1=1:14 2N1=1:13 2N1=1:12 2N1=1:11 2N1=1:10 2N1=1:9 2N1=1:8 2N1=1:7 2N1=1:6 2N1=1:5 2N1=1:4 2N1=1:3 2N1=1:2 2N1=1:1 2N1=0:1 2N-1=0:19] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5FDP2E')]
    procedure R5_FDP2E_G_PACT2_OK_21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5FDP2E(21, 'G,PACT2,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=1:4 N1=1:5 N1=1:6 N1=1:7 N1=1:8 N1=1:9 N1=1:10 N1=1:11 N1=1:12 N1=1:13 N1=1:14 N1=1:15 N1=1:16 N1=1:17 N1=1:18 N1=1:19 N1=1:20 N-1=0:1 2F=><:11 2N1=0:1 2N-1=-1:2 2N-1=-1:3 2N-1=-1:4 2N-1=-1:5 2N-1=-1:6 2N-1=-1:7 2N-1=-1:8 2N-1=-1:9 2N-1=-1:10 2N-1=-1:11 2N-1=-1:12 2N-1=-1:13 2N-1=-1:14 2N-1=-1:15 2N-1=-1:16 2N-1=-1:17 2N-1=-1:18 2N-1=-1:19 2N-1=-1:20 2N-1=-1:21] G[2F-:121 2N1=1:20 2N1=1:19 2N1=1:18 2N1=1:17 2N1=1:16 2N1=1:15 2N1=1:14 2N1=1:13 2N1=1:12 2N1=1:11 2N1=1:10 2N1=1:9 2N1=1:8 2N1=1:7 2N1=1:6 2N1=1:5 2N1=1:4 2N1=1:3 2N1=1:2 2N1=1:1 2N1=0:1] PACT2[2pAct 2F=<:121 2N1=1:20 2N1=1:19 2N1=1:18 2N1=1:17 2N1=1:16 2N1=1:15 2N1=1:14 2N1=1:13 2N1=1:12 2N1=1:11 2N1=1:10 2N1=1:9 2N1=1:8 2N1=1:7 2N1=1:6 2N1=1:5 2N1=1:4 2N1=1:3 2N1=1:2 2N-1=0:21 2N1=1:1 2N1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5FDP2E')]
    procedure R5_FDP2E_G_SEL2_OK_45()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5FDP2E(45, 'G,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=1:4 N1=1:5 N1=1:6 N1=1:7 N1=1:8 N1=1:9 N1=1:10 N1=1:11 N1=1:12 N1=1:13 N1=1:14 N1=1:15 N1=1:16 N1=1:17 N1=1:18 N1=1:19 N1=1:20 N-1=0:1 2F=><:11 2N1=0:1 2N-1=-1:2 2N-1=-1:3 2N-1=-1:4 2N-1=-1:5 2N-1=-1:6 2N-1=-1:7 2N-1=-1:8 2N-1=-1:9 2N-1=-1:10 2N-1=-1:11 2N-1=-1:12 2N-1=-1:13 2N-1=-1:14 2N-1=-1:15 2N-1=-1:16 2N-1=-1:17 2N-1=-1:18 2N-1=-1:19 2N-1=-1:20 2N-1=-1:21] G[2F-:145 2N1=1:44 2N1=1:43 2N1=1:42 2N1=1:41 2N1=1:40 2N1=1:39 2N1=1:38 2N1=1:37 2N1=1:36 2N1=1:35 2N1=1:34 2N1=1:33 2N1=1:32 2N1=1:31 2N1=1:30 2N1=1:29 2N1=1:28 2N1=1:27 2N1=1:26 2N1=1:25 2N1=1:24 2N1=1:23 2N1=1:22 2N1=1:21 2N1=1:20 2N1=1:19 2N1=1:18 2N1=1:17 2N1=1:16 2N1=1:15 2N1=1:14 2N1=1:13 2N1=1:12 2N1=1:11 2N1=1:10 2N1=1:9 2N1=1:8 2N1=1:7 2N1=1:6] SEL2[2sel 2=1~Doc: S1, Line No.: 45 2F=<:145 2N1=1:44 2N1=1:43 2N1=1:42 2N1=1:41 2N1=1:40 2N1=1:39 2N1=1:38 2N1=1:37 2N1=1:36 2N1=1:35 2N1=1:34 2N1=1:33 2N1=1:32 2N1=1:31 2N1=1:30 2N1=1:29 2N1=1:28 2N1=1:27 2N1=1:26 2N-1=0:45 2N1=1:25 2N1=1:24 2N1=1:23 2N1=1:22 2N1=1:21 2N1=1:20 2N1=1:19 2N1=1:18 2N1=1:17 2N1=1:16 2N1=1:15 2N1=1:14 2N1=1:13 2N1=1:12 2N1=1:11 2N1=1:10 2N1=1:9 2N1=1:8 2N1=1:7 2N1=1:6] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5FDP2E')]
    procedure R5_FDP2E_PACT2_OK_21()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5FDP2E(21, 'PACT2,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=1:4 N1=1:5 N1=1:6 N1=1:7 N1=1:8 N1=1:9 N1=1:10 N1=1:11 N1=1:12 N1=1:13 N1=1:14 N1=1:15 N1=1:16 N1=1:17 N1=1:18 N1=1:19 N1=1:20 N-1=0:1 2F=><:11 2N1=0:1 2N-1=-1:2 2N-1=-1:3 2N-1=-1:4 2N-1=-1:5 2N-1=-1:6 2N-1=-1:7 2N-1=-1:8 2N-1=-1:9 2N-1=-1:10 2N-1=-1:11 2N-1=-1:12 2N-1=-1:13 2N-1=-1:14 2N-1=-1:15 2N-1=-1:16 2N-1=-1:17 2N-1=-1:18 2N-1=-1:19 2N-1=-1:20 2N-1=-1:21] PACT2[2pAct 2F=<:11 2N1=0:1 2N-1=-1:2 2N-1=-1:3 2N-1=-1:4 2N-1=-1:5 2N-1=-1:6 2N-1=-1:7 2N-1=-1:8 2N-1=-1:9 2N-1=-1:10 2N-1=-1:11 2N-1=-1:12 2N-1=-1:13 2N-1=-1:14 2N-1=-1:15 2N-1=-1:16 2N-1=-1:17 2N-1=-1:18 2N-1=-1:19 2N-1=-1:20 2N-1=-1:21 2N-1=0:21] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;
}
