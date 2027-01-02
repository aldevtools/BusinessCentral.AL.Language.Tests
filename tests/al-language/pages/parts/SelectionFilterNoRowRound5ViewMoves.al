// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-setselectionfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), SH Trace (53001); the LT R4N tables and data codeunit of the SelectionFilterNoRowRound4*.al files
// Probe (al-runner 12054, 12055): a ListPlus lookup page with two linked parts. G = the test filters the second part first.
// Rule of this file:
//   The second part has SourceTableView order(descending) with a where part, OnFindRecord and OnNextRecord. After the plain
//   open it stands on line 1, the last row of its view; after a filter on the first one. The moves go on from that row.
//   Kinds: P3 = OnFindRecord, OnNextRecord and OnAfterGetRecord, P2 = the first two, P1 = OnAfterGetRecord alone, P0 = no trigger;
//   R = read-only, E = editable. The name of a test says the kind, the steps and the row count.
//   Measured on BC 28.5, 27.5 and 29.0 in standalone apps.
// BC versions: 27-29

// local object: the linked part with the PartSel action; its view, Editable and triggers are what is measured
page 76913 "LT R4N 5MQDP2E P"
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
page 76914 "LT R4N 5MQDP2E P2"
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
page 76915 "LT R4N 5MQDP2E H"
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
            part(Lines; "LT R4N 5MQDP2E P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R4N 5MQDP2E P2")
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
page 76916 "LT R4N 5MQDP2R P"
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
page 76917 "LT R4N 5MQDP2R P2"
{
    PageType = ListPart;
    SourceTable = "LT R4N Line";
    SourceTableView = sorting(Doc, "Line No.") order(descending) where(Kind = const('S'));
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
page 76918 "LT R4N 5MQDP2R H"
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
            part(Lines; "LT R4N 5MQDP2R P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R4N 5MQDP2R P2")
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
page 76920 "LT R4N 5MKDP3R P"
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

// local object: the linked part with the PartSel action; its view, Editable and triggers are what is measured
page 76921 "LT R4N 5MKDP3R P2"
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
page 76922 "LT R4N 5MKDP3R H"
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
            part(Lines; "LT R4N 5MKDP3R P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R4N 5MKDP3R P2")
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
codeunit 76027 "SFR5 Desc View Move Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;
        RowCount: Integer;

    [ModalPageHandler]
    procedure ModalHandler5MQDP2E(var Host: TestPage "LT R4N 5MQDP2E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            Play5MQDP2E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure Play5MQDP2E(var Host: TestPage "LT R4N 5MQDP2E H"; Step: Text; var Res: Text)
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
                if not TrySet25MQDP2E(Host) then
                    Res := '!' + GetLastErrorText();
        end;
    end;

    [TryFunction]
    local procedure TrySet25MQDP2E(var Host: TestPage "LT R4N 5MQDP2E H")
    begin
        Host.Lines2.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TrySet5MQDP2E(var Host: TestPage "LT R4N 5MQDP2E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModal5MQDP2E(var Host: Page "LT R4N 5MQDP2E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySel5MQDP2E(var Host: Page "LT R4N 5MQDP2E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet5MQDP2E(var Host: Page "LT R4N 5MQDP2E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run5MQDP2E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N 5MQDP2E H";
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
            if TryRunModal5MQDP2E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySel5MQDP2E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet5MQDP2E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandler5MQDP2R(var Host: TestPage "LT R4N 5MQDP2R H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            Play5MQDP2R(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure Play5MQDP2R(var Host: TestPage "LT R4N 5MQDP2R H"; Step: Text; var Res: Text)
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
                if not TrySet25MQDP2R(Host) then
                    Res := '!' + GetLastErrorText();
        end;
    end;

    [TryFunction]
    local procedure TrySet25MQDP2R(var Host: TestPage "LT R4N 5MQDP2R H")
    begin
        Host.Lines2.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TrySet5MQDP2R(var Host: TestPage "LT R4N 5MQDP2R H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModal5MQDP2R(var Host: Page "LT R4N 5MQDP2R H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySel5MQDP2R(var Host: Page "LT R4N 5MQDP2R H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet5MQDP2R(var Host: Page "LT R4N 5MQDP2R H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run5MQDP2R(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N 5MQDP2R H";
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
            if TryRunModal5MQDP2R(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySel5MQDP2R(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet5MQDP2R(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandler5MKDP3R(var Host: TestPage "LT R4N 5MKDP3R H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            Play5MKDP3R(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure Play5MKDP3R(var Host: TestPage "LT R4N 5MKDP3R H"; Step: Text; var Res: Text)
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
                if not TrySet25MKDP3R(Host) then
                    Res := '!' + GetLastErrorText();
        end;
    end;

    [TryFunction]
    local procedure TrySet25MKDP3R(var Host: TestPage "LT R4N 5MKDP3R H")
    begin
        Host.Lines2.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TrySet5MKDP3R(var Host: TestPage "LT R4N 5MKDP3R H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModal5MKDP3R(var Host: Page "LT R4N 5MKDP3R H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySel5MKDP3R(var Host: Page "LT R4N 5MKDP3R H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet5MKDP3R(var Host: Page "LT R4N 5MKDP3R H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run5MKDP3R(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N 5MKDP3R H";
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
            if TryRunModal5MKDP3R(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySel5MKDP3R(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet5MKDP3R(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler5MQDP2E')]
    procedure R5_MQDP2E_G_PREV2_SEL2_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5MQDP2E(20, 'G,PREV2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=1:4 N1=1:5 N1=1:6 N1=1:7 N1=1:8 N1=1:9 N1=1:10 N1=1:11 N1=1:12 N1=1:13 N1=1:14 N1=1:15 N1=1:16 N1=1:17 N1=1:18 N1=1:19 N1=1:20 N-1=0:1 2F=><:11 2N1=0:1 2N-1=-1:2 2N-1=-1:3 2N-1=-1:4 2N-1=-1:5 2N-1=-1:6 2N-1=-1:7 2N-1=-1:8 2N-1=-1:9 2N-1=-1:10 2N-1=-1:11 2N-1=-1:12 2N-1=-1:13 2N-1=-1:14 2N-1=-1:15 2N-1=-1:16 2N-1=-1:17 2N-1=-1:18 2N-1=-1:19 2N-1=-1:20 2N-1=0:20] G[2F-:120 2N1=1:19 2N1=1:18 2N1=1:17 2N1=1:16 2N1=1:15 2N1=1:14 2N1=1:13 2N1=1:12 2N1=1:11 2N1=1:10 2N1=1:9 2N1=1:8 2N1=1:7 2N1=1:6 2N1=1:5 2N1=1:4 2N1=1:3 2N1=1:2 2N1=1:1 2N1=0:1] PREV2=0[] SEL2[2sel 2=1~Doc: S1, Line No.: 20 2F=<:120 2N1=1:19 2N1=1:18 2N1=1:17 2N1=1:16 2N1=1:15 2N1=1:14 2N1=1:13 2N1=1:12 2N1=1:11 2N1=1:10 2N1=1:9 2N1=1:8 2N1=1:7 2N1=1:6 2N1=1:5 2N1=1:4 2N1=1:3 2N1=1:2 2N1=1:1 2N-1=0:20 2N1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5MQDP2E')]
    procedure R5_MQDP2E_NEXT2_SEL2_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5MQDP2E(2, 'NEXT2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=0:2 N-1=0:1 2F=><:11 2N1=0:1 2N-1=-1:2 2N-1=0:2] NEXT2=1[] SEL2[2sel 2=0~Doc: '''', Line No.: 0 2F=<:11 2N1=0:1 2N-1=-1:2 2N-1=0:2] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5MQDP2E')]
    procedure R5_MQDP2E_LAST2_SEL2_OK_19()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5MQDP2E(19, 'LAST2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=1:4 N1=1:5 N1=1:6 N1=1:7 N1=1:8 N1=1:9 N1=1:10 N1=1:11 N1=1:12 N1=1:13 N1=1:14 N1=1:15 N1=1:16 N1=1:17 N1=1:18 N1=1:19 N1=0:19 N-1=0:1 2F=><:11 2N1=0:1 2N-1=-1:2 2N-1=-1:3 2N-1=-1:4 2N-1=-1:5 2N-1=-1:6 2N-1=-1:7 2N-1=-1:8 2N-1=-1:9 2N-1=-1:10 2N-1=-1:11 2N-1=-1:12 2N-1=-1:13 2N-1=-1:14 2N-1=-1:15 2N-1=-1:16 2N-1=-1:17 2N-1=-1:18 2N-1=-1:19 2N-1=0:19] LAST2=1[] SEL2[2sel 2=1~Doc: S1, Line No.: 1 2F=<:11 2N1=0:1 2N-1=-1:2 2N-1=-1:3 2N-1=-1:4 2N-1=-1:5 2N-1=-1:6 2N-1=-1:7 2N-1=-1:8 2N-1=-1:9 2N-1=-1:10 2N-1=-1:11 2N-1=-1:12 2N-1=-1:13 2N-1=-1:14 2N-1=-1:15 2N-1=-1:16 2N-1=-1:17 2N-1=-1:18 2N-1=-1:19 2N-1=0:19] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5MQDP2E')]
    procedure R5_MQDP2E_GTKL_SEL2_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5MQDP2E(2, 'GTKL,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=0:2 N-1=0:1 2F=><:11 2N1=0:1 2N-1=-1:2 2N-1=0:2] GTKL=1[] SEL2[2sel 2=1~Doc: S1, Line No.: 2 2F=<:12 2N1=1:1 2N1=0:1 2N-1=0:2] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5MQDP2E')]
    procedure R5_MQDP2E_FIRST2_SEL2_OK_19()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5MQDP2E(19, 'FIRST2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=1:4 N1=1:5 N1=1:6 N1=1:7 N1=1:8 N1=1:9 N1=1:10 N1=1:11 N1=1:12 N1=1:13 N1=1:14 N1=1:15 N1=1:16 N1=1:17 N1=1:18 N1=1:19 N1=0:19 N-1=0:1 2F=><:11 2N1=0:1 2N-1=-1:2 2N-1=-1:3 2N-1=-1:4 2N-1=-1:5 2N-1=-1:6 2N-1=-1:7 2N-1=-1:8 2N-1=-1:9 2N-1=-1:10 2N-1=-1:11 2N-1=-1:12 2N-1=-1:13 2N-1=-1:14 2N-1=-1:15 2N-1=-1:16 2N-1=-1:17 2N-1=-1:18 2N-1=-1:19 2N-1=0:19] FIRST2=1[] SEL2[2sel 2=1~Doc: S1, Line No.: 19 2F=<:119 2N1=1:18 2N1=1:17 2N1=1:16 2N1=1:15 2N1=1:14 2N1=1:13 2N1=1:12 2N1=1:11 2N1=1:10 2N1=1:9 2N1=1:8 2N1=1:7 2N1=1:6 2N1=1:5 2N1=1:4 2N1=1:3 2N1=1:2 2N1=1:1 2N1=0:1 2N-1=0:19] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5MQDP2R')]
    procedure R5_MQDP2R_NEXT2_SEL2_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5MQDP2R(2, 'NEXT2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=0:2 N-1=0:1 2F=><:11 2N1=0:1 2N-1=-1:2 2N-1=0:2] NEXT2=0[] SEL2[2sel 2=1~Doc: S1, Line No.: 1 2F=<:11 2N1=0:1 2N-1=-1:2 2N-1=0:2] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5MQDP2R')]
    procedure R5_MQDP2R_G_NEXT2_SEL2_OK_19()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5MQDP2R(19, 'G,NEXT2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=1:4 N1=1:5 N1=1:6 N1=1:7 N1=1:8 N1=1:9 N1=1:10 N1=1:11 N1=1:12 N1=1:13 N1=1:14 N1=1:15 N1=1:16 N1=1:17 N1=1:18 N1=1:19 N1=0:19 N-1=0:1 2F=><:11 2N1=0:1 2N-1=-1:2 2N-1=-1:3 2N-1=-1:4 2N-1=-1:5 2N-1=-1:6 2N-1=-1:7 2N-1=-1:8 2N-1=-1:9 2N-1=-1:10 2N-1=-1:11 2N-1=-1:12 2N-1=-1:13 2N-1=-1:14 2N-1=-1:15 2N-1=-1:16 2N-1=-1:17 2N-1=-1:18 2N-1=-1:19 2N-1=0:19] G[2F-:119 2N1=1:18 2N1=1:17 2N1=1:16 2N1=1:15 2N1=1:14 2N1=1:13 2N1=1:12 2N1=1:11 2N1=1:10 2N1=1:9 2N1=1:8 2N1=1:7 2N1=1:6 2N1=1:5 2N1=1:4 2N1=1:3 2N1=1:2 2N1=1:1 2N1=0:1] NEXT2=1[] SEL2[2sel 2=1~Doc: S1, Line No.: 18 2F=<:118 2N1=1:17 2N1=1:16 2N1=1:15 2N1=1:14 2N1=1:13 2N1=1:12 2N1=1:11 2N1=1:10 2N1=1:9 2N1=1:8 2N1=1:7 2N1=1:6 2N1=1:5 2N1=1:4 2N1=1:3 2N1=1:2 2N1=1:1 2N1=0:1 2N-1=-1:19 2N-1=0:19] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5MQDP2R')]
    procedure R5_MQDP2R_PREV2_SEL2_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5MQDP2R(2, 'PREV2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=0:2 N-1=0:1 2F=><:11 2N1=0:1 2N-1=-1:2 2N-1=0:2] PREV2=1[] SEL2[2sel 2=1~Doc: S1, Line No.: 2 2F=<:12 2N1=1:1 2N1=0:1 2N-1=0:2] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5MKDP3R')]
    procedure R5_MKDP3R_GTKM_SEL2_OK_19()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5MKDP3R(19, 'GTKM,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=0:19 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=-1:4 2R4 2N-1=-1:5 2R5 2N-1=-1:6 2R6 2N-1=-1:7 2R7 2N-1=-1:8 2R8 2N-1=-1:9 2R9 2N-1=-1:10 2R10 2N-1=-1:11 2R11 2N-1=-1:12 2R12 2N-1=-1:13 2R13 2N-1=-1:14 2R14 2N-1=-1:15 2R15 2N-1=-1:16 2R16 2N-1=-1:17 2R17 2N-1=-1:18 2R18 2N-1=-1:19 2R19 2N-1=0:19] GTKM=1[] SEL2[2R10 2R10 2sel 2=1~Doc: S1, Line No.: 10 2R10 2R10 2F=<:110 2R10 2N1=1:9 2R9 2N1=1:8 2R8 2N1=1:7 2R7 2N1=1:6 2R6 2N1=1:5 2R5 2N1=1:4 2R4 2N1=1:3 2R3 2N1=1:2 2R2 2N1=1:1 2R1 2N1=0:1 2R10 2N-1=-1:11 2R11 2N-1=-1:12 2R12 2N-1=-1:13 2R13 2N-1=-1:14 2R14 2N-1=-1:15 2R15 2N-1=-1:16 2R16 2N-1=-1:17 2R17 2N-1=-1:18 2R18 2N-1=-1:19 2R19 2N-1=0:19] OK[2R10] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5MKDP3R')]
    procedure R5_MKDP3R_G_PREV2_SEL2_OK_19()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5MKDP3R(19, 'G,PREV2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=0:19 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=-1:4 2R4 2N-1=-1:5 2R5 2N-1=-1:6 2R6 2N-1=-1:7 2R7 2N-1=-1:8 2R8 2N-1=-1:9 2R9 2N-1=-1:10 2R10 2N-1=-1:11 2R11 2N-1=-1:12 2R12 2N-1=-1:13 2R13 2N-1=-1:14 2R14 2N-1=-1:15 2R15 2N-1=-1:16 2R16 2N-1=-1:17 2R17 2N-1=-1:18 2R18 2N-1=-1:19 2R19 2N-1=0:19] G[2F-:119 2R19 2N1=1:18 2R18 2N1=1:17 2R17 2N1=1:16 2R16 2N1=1:15 2R15 2N1=1:14 2R14 2N1=1:13 2R13 2N1=1:12 2R12 2N1=1:11 2R11 2N1=1:10 2R10 2N1=1:9 2R9 2N1=1:8 2R8 2N1=1:7 2R7 2N1=1:6 2R6 2N1=1:5 2R5 2N1=1:4 2R4 2N1=1:3 2R3 2N1=1:2 2R2 2N1=1:1 2R1 2N1=0:1] PREV2=0[] SEL2[2R19 2R19 2sel 2=1~Doc: S1, Line No.: 19 2R19 2R19 2F=<:119 2R19 2N1=1:18 2R18 2N1=1:17 2R17 2N1=1:16 2R16 2N1=1:15 2R15 2N1=1:14 2R14 2N1=1:13 2R13 2N1=1:12 2R12 2N1=1:11 2R11 2N1=1:10 2R10 2N1=1:9 2R9 2N1=1:8 2R8 2N1=1:7 2R7 2N1=1:6 2R6 2N1=1:5 2R5 2N1=1:4 2R4 2N1=1:3 2R3 2N1=1:2 2R2 2N1=1:1 2R1 2N1=0:1 2R19 2N-1=0:19] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5MKDP3R')]
    procedure R5_MKDP3R_G_PREV2_SEL2_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5MKDP3R(2, 'G,PREV2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=0:2] G[2F-:12 2R2 2N1=1:1 2R1 2N1=0:1] PREV2=0[] SEL2[2R2 2R2 2sel 2=1~Doc: S1, Line No.: 2 2R2 2R2 2F=<:12 2R2 2N1=1:1 2R1 2N1=0:1 2R2 2N-1=0:2] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5MKDP3R')]
    procedure R5_MKDP3R_NEXT2_SEL2_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5MKDP3R(20, 'NEXT2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=-1:4 2R4 2N-1=-1:5 2R5 2N-1=-1:6 2R6 2N-1=-1:7 2R7 2N-1=-1:8 2R8 2N-1=-1:9 2R9 2N-1=-1:10 2R10 2N-1=-1:11 2R11 2N-1=-1:12 2R12 2N-1=-1:13 2R13 2N-1=-1:14 2R14 2N-1=-1:15 2R15 2N-1=-1:16 2R16 2N-1=-1:17 2R17 2N-1=-1:18 2R18 2N-1=-1:19 2R19 2N-1=-1:20 2R20 2N-1=0:20] NEXT2=0[] SEL2[2R1 2R1 2sel 2=1~Doc: S1, Line No.: 1 2R1 2R1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=-1:4 2R4 2N-1=-1:5 2R5 2N-1=-1:6 2R6 2N-1=-1:7 2R7 2N-1=-1:8 2R8 2N-1=-1:9 2R9 2N-1=-1:10 2R10 2N-1=-1:11 2R11 2N-1=-1:12 2R12 2N-1=-1:13 2R13 2N-1=-1:14 2R14 2N-1=-1:15 2R15 2N-1=-1:16 2R16 2N-1=-1:17 2R17 2N-1=-1:18 2R18 2N-1=-1:19 2R19 2N-1=-1:20 2R20 2N-1=0:20] OK[2R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;
}
