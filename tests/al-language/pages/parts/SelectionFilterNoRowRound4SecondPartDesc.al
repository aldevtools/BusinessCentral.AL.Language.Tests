// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-setselectionfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), SH Trace (53001); the LT R4N tables, data codeunit and pages of the SelectionFilterNoRowRound4*.al files
// Probe (al-runner 12054, 12055): a ListPlus lookup page with a linked part, filtered by the test (F) unless said otherwise.
// Rule of this file:
//   Two linked parts, the second one sorted descending on the primary key. A part with find triggers opens standing on row 1,
//   the last row of its view, so it has a pending read from the open on: OK, Cancel, actions and CurrPage.Update run it, and it
//   asks =<. A part with OnAfterGetRecord alone has no pending read: OK reads nothing of it, Cancel reads its first row.
//   The rule is read from the 1 and 3 row cells; the 2 and 20 row cells are recorded as measured.
//   A cell is one string: every step[log of the triggers it ran], then the result, sel{Count~GetFilters}, get{Cust/Doc/Line}
//   and saved=link/host Note/line with Note 7. F:trigger names: F/N = OnFindRecord/OnNextRecord, R = OnAfterGetRecord, 2 = second part.
//   Kinds: P3 = OnFindRecord, OnNextRecord and OnAfterGetRecord, P2 = the first two, P1 = OnAfterGetRecord alone; R = read-only,
//   E = editable. The name of a test says the kind, the steps and the row count.
//   Measured on BC 28.5 in standalone apps, two equal runs; 27.5 and 29.0 compiled only.
// BC versions: 27-29

// local object: the linked part; its Editable and triggers are what is measured
page 76599 "LT R4N DDP3R P"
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

// local object: the linked part; its Editable and triggers are what is measured
page 76646 "LT R4N DDP3R P2"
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
                    Log.Add('2pAct');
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

// local object: the lookup host of the part
page 76647 "LT R4N DDP3R H"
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
                        if Menu = 2 then
                            CurrPage.Update(false);
                        if Menu = 3 then
                            CurrPage.Update(true);
                    end;
                }
                field(Fld; Rec.Note) { ApplicationArea = All; }
                field(LinkFld; Rec."Link No.") { ApplicationArea = All; }
            }
            part(Lines; "LT R4N DDP3R P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R4N DDP3R P2")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
                SubPageView = sorting(Doc, "Line No.") order(descending);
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

// local object: the linked part; its Editable and triggers are what is measured
page 76648 "LT R4N DDP3E P"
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

// local object: the linked part; its Editable and triggers are what is measured
page 76649 "LT R4N DDP3E P2"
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
                    Log.Add('2pAct');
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

// local object: the lookup host of the part
page 76650 "LT R4N DDP3E H"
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
                        if Menu = 2 then
                            CurrPage.Update(false);
                        if Menu = 3 then
                            CurrPage.Update(true);
                    end;
                }
                field(Fld; Rec.Note) { ApplicationArea = All; }
                field(LinkFld; Rec."Link No.") { ApplicationArea = All; }
            }
            part(Lines; "LT R4N DDP3E P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R4N DDP3E P2")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
                SubPageView = sorting(Doc, "Line No.") order(descending);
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

// local object: the linked part; its Editable and triggers are what is measured
page 76651 "LT R4N DDP1R P"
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

// local object: the linked part; its Editable and triggers are what is measured
page 76652 "LT R4N DDP1R P2"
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
                    Log.Add('2pAct');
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

// local object: the lookup host of the part
page 76653 "LT R4N DDP1R H"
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
                        if Menu = 2 then
                            CurrPage.Update(false);
                        if Menu = 3 then
                            CurrPage.Update(true);
                    end;
                }
                field(Fld; Rec.Note) { ApplicationArea = All; }
                field(LinkFld; Rec."Link No.") { ApplicationArea = All; }
            }
            part(Lines; "LT R4N DDP1R P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R4N DDP1R P2")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
                SubPageView = sorting(Doc, "Line No.") order(descending);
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

// local object: the linked part; its Editable and triggers are what is measured
page 76654 "LT R4N DDP1E P"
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

// local object: the linked part; its Editable and triggers are what is measured
page 76655 "LT R4N DDP1E P2"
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
                    Log.Add('2pAct');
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

// local object: the lookup host of the part
page 76656 "LT R4N DDP1E H"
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
                        if Menu = 2 then
                            CurrPage.Update(false);
                        if Menu = 3 then
                            CurrPage.Update(true);
                    end;
                }
                field(Fld; Rec.Note) { ApplicationArea = All; }
                field(LinkFld; Rec."Link No.") { ApplicationArea = All; }
            }
            part(Lines; "LT R4N DDP1E P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R4N DDP1E P2")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
                SubPageView = sorting(Doc, "Line No.") order(descending);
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
codeunit 76018 "SFR4 Desc Second Part Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;
        RowCount: Integer;

    [ModalPageHandler]
    procedure ModalHandlerDDP3R(var Host: TestPage "LT R4N DDP3R H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlayDDP3R(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlayDDP3R(var Host: TestPage "LT R4N DDP3R H"; Step: Text; var Res: Text)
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
                if not TrySetDDP3R(Host) then
                    Res := '!' + GetLastErrorText();
            'GTK1':
                Res := '=' + Format(Host.Lines.GoToKey('S1', 1), 0, 2);
            'ERR':
                Error('boom');
            'OK':
                Host.OK().Invoke();
            'CA':
                Host.Cancel().Invoke();
            'V2':
                Res := '=' + Host.Lines2.LineNo.Value();
            'NEXT2':
                Res := '=' + Format(Host.Lines2.Next(), 0, 2);
            'PACT2':
                Host.Lines2.PartAct.Invoke();
        end;
    end;

    [TryFunction]
    local procedure TrySetDDP3R(var Host: TestPage "LT R4N DDP3R H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalDDP3R(var Host: Page "LT R4N DDP3R H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelDDP3R(var Host: Page "LT R4N DDP3R H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetDDP3R(var Host: Page "LT R4N DDP3R H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunDDP3R(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N DDP3R H";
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
            if TryRunModalDDP3R(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelDDP3R(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetDDP3R(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandlerDDP3E(var Host: TestPage "LT R4N DDP3E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlayDDP3E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlayDDP3E(var Host: TestPage "LT R4N DDP3E H"; Step: Text; var Res: Text)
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
                Host.Lines.Note.SetValue(7);
            'GTK1':
                Res := '=' + Format(Host.Lines.GoToKey('S1', 1), 0, 2);
            'ERR':
                Error('boom');
            'OK':
                Host.OK().Invoke();
            'CA':
                Host.Cancel().Invoke();
            'V2':
                Res := '=' + Host.Lines2.LineNo.Value();
            'NEXT2':
                Res := '=' + Format(Host.Lines2.Next(), 0, 2);
            'PACT2':
                Host.Lines2.PartAct.Invoke();
        end;
    end;

    [TryFunction]
    local procedure TrySetDDP3E(var Host: TestPage "LT R4N DDP3E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalDDP3E(var Host: Page "LT R4N DDP3E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelDDP3E(var Host: Page "LT R4N DDP3E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetDDP3E(var Host: Page "LT R4N DDP3E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunDDP3E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N DDP3E H";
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
            if TryRunModalDDP3E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelDDP3E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetDDP3E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandlerDDP1R(var Host: TestPage "LT R4N DDP1R H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlayDDP1R(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlayDDP1R(var Host: TestPage "LT R4N DDP1R H"; Step: Text; var Res: Text)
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
                if not TrySetDDP1R(Host) then
                    Res := '!' + GetLastErrorText();
            'GTK1':
                Res := '=' + Format(Host.Lines.GoToKey('S1', 1), 0, 2);
            'ERR':
                Error('boom');
            'OK':
                Host.OK().Invoke();
            'CA':
                Host.Cancel().Invoke();
            'V2':
                Res := '=' + Host.Lines2.LineNo.Value();
            'NEXT2':
                Res := '=' + Format(Host.Lines2.Next(), 0, 2);
            'PACT2':
                Host.Lines2.PartAct.Invoke();
        end;
    end;

    [TryFunction]
    local procedure TrySetDDP1R(var Host: TestPage "LT R4N DDP1R H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalDDP1R(var Host: Page "LT R4N DDP1R H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelDDP1R(var Host: Page "LT R4N DDP1R H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetDDP1R(var Host: Page "LT R4N DDP1R H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunDDP1R(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N DDP1R H";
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
            if TryRunModalDDP1R(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelDDP1R(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetDDP1R(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandlerDDP1E(var Host: TestPage "LT R4N DDP1E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlayDDP1E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlayDDP1E(var Host: TestPage "LT R4N DDP1E H"; Step: Text; var Res: Text)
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
                Host.Lines.Note.SetValue(7);
            'GTK1':
                Res := '=' + Format(Host.Lines.GoToKey('S1', 1), 0, 2);
            'ERR':
                Error('boom');
            'OK':
                Host.OK().Invoke();
            'CA':
                Host.Cancel().Invoke();
            'V2':
                Res := '=' + Host.Lines2.LineNo.Value();
            'NEXT2':
                Res := '=' + Format(Host.Lines2.Next(), 0, 2);
            'PACT2':
                Host.Lines2.PartAct.Invoke();
        end;
    end;

    [TryFunction]
    local procedure TrySetDDP1E(var Host: TestPage "LT R4N DDP1E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalDDP1E(var Host: Page "LT R4N DDP1E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelDDP1E(var Host: Page "LT R4N DDP1E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetDDP1E(var Host: Page "LT R4N DDP1E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunDDP1E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N DDP1E H";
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
            if TryRunModalDDP1E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelDDP1E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetDDP1E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP3R')]
    procedure R4_DDP3R_F_Z_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP3R(1, 'F,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] F[F-:11 R1 N1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP3R')]
    procedure R4_DDP3R_F_Z_CA_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP3R(1, 'F,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] F[F-:11 R1 N1=0:1] CA[F=:11 R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP3R')]
    procedure R4_DDP3R_F_HACT_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP3R(1, 'F,HACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] F[F-:11 R1 N1=0:1] HACT[hAct F=>:11 R1 N1=0:1 N-1=0:1 2F=<:11 2R1 2N1=0:1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP3R')]
    procedure R4_DDP3R_F_PACT_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP3R(1, 'F,PACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] F[F-:11 R1 N1=0:1] PACT[R1 pAct R1 F=>:11 R1 N1=0:1 N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP3R')]
    procedure R4_DDP3R_F_PACT2_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP3R(1, 'F,PACT2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] F[F-:11 R1 N1=0:1] PACT2[2R1 2pAct 2R1 2F=<:11 2R1 2N1=0:1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP3R')]
    procedure R4_DDP3R_M2_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP3R(1, 'M2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] M2[hVal F=>:11 R1 N1=0:1 N-1=0:1 2F=<:11 2R1 2N1=0:1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP3R')]
    procedure R4_DDP3R_M3_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP3R(1, 'M3,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] M3[hVal F=>:11 R1 N1=0:1 N-1=0:1 2F=<:11 2R1 2N1=0:1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP3R')]
    procedure R4_DDP3R_NEXT2_M2_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP3R(1, 'NEXT2,M2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] NEXT2=0[] M2[hVal F=>:11 R1 N1=0:1 N-1=0:1 2F=<:11 2R1 2N1=0:1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP3R')]
    procedure R4_DDP3R_F_Z_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP3R(3, 'F,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] OK[2R1 R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP3R')]
    procedure R4_DDP3R_F_Z_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP3R(3, 'F,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] CA[R1 F=:11 R1 2R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP3R')]
    procedure R4_DDP3R_F_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP3R(3, 'F,HACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] HACT[R1 2R1 hAct F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] OK[2R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP3R')]
    procedure R4_DDP3R_F_PACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP3R(3, 'F,PACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] PACT[R1 R1 pAct R1 F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] OK[2R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP3R')]
    procedure R4_DDP3R_F_PACT2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP3R(3, 'F,PACT2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] PACT2[2R1 2R1 2pAct 2R1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] OK[2R1 R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP3R')]
    procedure R4_DDP3R_M2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP3R(3, 'M2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] M2[hVal F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2R1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] OK[2R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP3R')]
    procedure R4_DDP3R_M3_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP3R(3, 'M3,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] M3[hVal F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2R1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] OK[2R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP3R')]
    procedure R4_DDP3R_NEXT2_M2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP3R(3, 'NEXT2,M2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] NEXT2=0[] M2[hVal F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2R1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] OK[2R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP3R')]
    procedure R4_DDP3R_F_V2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP3R(3, 'F,V2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] V2=1[] OK[2R1 R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP3R')]
    procedure R4_DDP3R_F_Z_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP3R(2, 'F,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=0:2] F[F-:11 R1 N1=1:2 R2 N1=0:2] OK[2R1 R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP3R')]
    procedure R4_DDP3R_F_Z_CA_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP3R(2, 'F,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=0:2] F[F-:11 R1 N1=1:2 R2 N1=0:2] CA[R1 F=:11 R1 2R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP3R')]
    procedure R4_DDP3R_F_PACT2_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP3R(2, 'F,PACT2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=0:2] F[F-:11 R1 N1=1:2 R2 N1=0:2] PACT2[2R1 2R1 2pAct 2R1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=0:2] OK[2R1 R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP3R')]
    procedure R4_DDP3R_F_Z_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP3R(20, 'F,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=-1:4 2R4 2N-1=-1:5 2R5 2N-1=-1:6 2R6 2N-1=-1:7 2R7 2N-1=-1:8 2R8 2N-1=-1:9 2R9 2N-1=-1:10 2R10 2N-1=-1:11 2R11 2N-1=-1:12 2R12 2N-1=-1:13 2R13 2N-1=-1:14 2R14 2N-1=-1:15 2R15 2N-1=-1:16 2R16 2N-1=-1:17 2R17 2N-1=-1:18 2R18 2N-1=-1:19 2R19 2N-1=-1:20 2R20 2N-1=0:20] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20] OK[2R1 R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP3R')]
    procedure R4_DDP3R_F_Z_CA_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP3R(20, 'F,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=-1:4 2R4 2N-1=-1:5 2R5 2N-1=-1:6 2R6 2N-1=-1:7 2R7 2N-1=-1:8 2R8 2N-1=-1:9 2R9 2N-1=-1:10 2R10 2N-1=-1:11 2R11 2N-1=-1:12 2R12 2N-1=-1:13 2R13 2N-1=-1:14 2R14 2N-1=-1:15 2R15 2N-1=-1:16 2R16 2N-1=-1:17 2R17 2N-1=-1:18 2R18 2N-1=-1:19 2R19 2N-1=-1:20 2R20 2N-1=0:20] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20] CA[R1 F=:11 R1 2R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP3R')]
    procedure R4_DDP3R_F_PACT2_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP3R(20, 'F,PACT2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=-1:4 2R4 2N-1=-1:5 2R5 2N-1=-1:6 2R6 2N-1=-1:7 2R7 2N-1=-1:8 2R8 2N-1=-1:9 2R9 2N-1=-1:10 2R10 2N-1=-1:11 2R11 2N-1=-1:12 2R12 2N-1=-1:13 2R13 2N-1=-1:14 2R14 2N-1=-1:15 2R15 2N-1=-1:16 2R16 2N-1=-1:17 2R17 2N-1=-1:18 2R18 2N-1=-1:19 2R19 2N-1=-1:20 2R20 2N-1=0:20] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20] PACT2[2R1 2R1 2pAct 2R1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=-1:4 2R4 2N-1=-1:5 2R5 2N-1=-1:6 2R6 2N-1=-1:7 2R7 2N-1=-1:8 2R8 2N-1=-1:9 2R9 2N-1=-1:10 2R10 2N-1=-1:11 2R11 2N-1=-1:12 2R12 2N-1=-1:13 2R13 2N-1=-1:14 2R14 2N-1=-1:15 2R15 2N-1=-1:16 2R16 2N-1=-1:17 2R17 2N-1=-1:18 2R18 2N-1=-1:19 2R19 2N-1=-1:20 2R20 2N-1=0:20] OK[2R1 R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP3E')]
    procedure R4_DDP3E_NEXT2_M2_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP3E(1, 'NEXT2,M2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] NEXT2=1[] M2[hVal F=>:11 R1 N1=0:1 N-1=0:1 2R1 2F=<:11 2R1 2N1=0:1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP3E')]
    procedure R4_DDP3E_NEXT2_M2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP3E(3, 'NEXT2,M2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] NEXT2=1[] M2[hVal F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2R1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP1R')]
    procedure R4_DDP1R_F_Z_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP1R(1, 'F,OK'));
        Observer.Expect('cell', 'open[R1 2R1] F[R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP1R')]
    procedure R4_DDP1R_F_Z_CA_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP1R(1, 'F,CA'));
        Observer.Expect('cell', 'open[R1 2R1] F[R1] CA[R1 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP1R')]
    procedure R4_DDP1R_F_HACT_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP1R(1, 'F,HACT,OK'));
        Observer.Expect('cell', 'open[R1 2R1] F[R1] HACT[hAct R1 2R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP1R')]
    procedure R4_DDP1R_F_PACT_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP1R(1, 'F,PACT,OK'));
        Observer.Expect('cell', 'open[R1 2R1] F[R1] PACT[R1 pAct R1 R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP1R')]
    procedure R4_DDP1R_F_PACT2_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP1R(1, 'F,PACT2,OK'));
        Observer.Expect('cell', 'open[R1 2R1] F[R1] PACT2[2R1 2pAct 2R1 2R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP1R')]
    procedure R4_DDP1R_M2_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP1R(1, 'M2,OK'));
        Observer.Expect('cell', 'open[R1 2R1] M2[hVal R1 2R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP1R')]
    procedure R4_DDP1R_M3_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP1R(1, 'M3,OK'));
        Observer.Expect('cell', 'open[R1 2R1] M3[hVal R1 2R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP1R')]
    procedure R4_DDP1R_NEXT2_M2_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP1R(1, 'NEXT2,M2,OK'));
        Observer.Expect('cell', 'open[R1 2R1] NEXT2=0[] M2[hVal R1 2R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP1R')]
    procedure R4_DDP1R_F_Z_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP1R(3, 'F,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R3 2R2 2R1 2R3] F[R1 R2 R3] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP1R')]
    procedure R4_DDP1R_F_Z_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP1R(3, 'F,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R3 2R2 2R1 2R3] F[R1 R2 R3] CA[R1 R1 2R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP1R')]
    procedure R4_DDP1R_F_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP1R(3, 'F,HACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R3 2R2 2R1 2R3] F[R1 R2 R3] HACT[R1 hAct R1 R2 R3 R1 2R3 2R2 2R1 2R3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP1R')]
    procedure R4_DDP1R_F_PACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP1R(3, 'F,PACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R3 2R2 2R1 2R3] F[R1 R2 R3] PACT[R1 R1 pAct R1 R1 R2 R3 R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP1R')]
    procedure R4_DDP1R_F_PACT2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP1R(3, 'F,PACT2,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R3 2R2 2R1 2R3] F[R1 R2 R3] PACT2[2R3 2pAct 2R3 2R3 2R2 2R1 2R3] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP1R')]
    procedure R4_DDP1R_M2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP1R(3, 'M2,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R3 2R2 2R1 2R3] M2[hVal R1 R2 R3 R1 2R3 2R2 2R1 2R3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP1R')]
    procedure R4_DDP1R_M3_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP1R(3, 'M3,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R3 2R2 2R1 2R3] M3[hVal R1 R2 R3 R1 2R3 2R2 2R1 2R3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP1R')]
    procedure R4_DDP1R_NEXT2_M2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP1R(3, 'NEXT2,M2,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R3 2R2 2R1 2R3] NEXT2=1[] M2[hVal R1 R2 R3 R1 2R2 2R2 2R1 2R2 2R3] OK[2R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP1R')]
    procedure R4_DDP1R_F_V2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP1R(3, 'F,V2,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R3 2R2 2R1 2R3] F[R1 R2 R3] V2=3[] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP1R')]
    procedure R4_DDP1R_F_Z_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP1R(2, 'F,OK'));
        Observer.Expect('cell', 'open[R1 R2 R1 2R2 2R1 2R2] F[R1 R2] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP1R')]
    procedure R4_DDP1R_F_Z_CA_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP1R(2, 'F,CA'));
        Observer.Expect('cell', 'open[R1 R2 R1 2R2 2R1 2R2] F[R1 R2] CA[R1 R1 2R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP1R')]
    procedure R4_DDP1R_F_PACT2_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP1R(2, 'F,PACT2,OK'));
        Observer.Expect('cell', 'open[R1 R2 R1 2R2 2R1 2R2] F[R1 R2] PACT2[2R2 2pAct 2R2 2R2 2R1 2R2] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP1R')]
    procedure R4_DDP1R_F_Z_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP1R(20, 'F,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R1 2R20 2R19 2R18 2R17 2R16 2R15 2R14 2R13 2R12 2R11 2R10 2R9 2R8 2R7 2R6 2R5 2R4 2R3 2R2 2R1 2R20] F[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP1R')]
    procedure R4_DDP1R_F_Z_CA_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP1R(20, 'F,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R1 2R20 2R19 2R18 2R17 2R16 2R15 2R14 2R13 2R12 2R11 2R10 2R9 2R8 2R7 2R6 2R5 2R4 2R3 2R2 2R1 2R20] F[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20] CA[R1 R1 2R20] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP1R')]
    procedure R4_DDP1R_F_PACT2_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP1R(20, 'F,PACT2,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R1 2R20 2R19 2R18 2R17 2R16 2R15 2R14 2R13 2R12 2R11 2R10 2R9 2R8 2R7 2R6 2R5 2R4 2R3 2R2 2R1 2R20] F[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20] PACT2[2R20 2pAct 2R20 2R20 2R19 2R18 2R17 2R16 2R15 2R14 2R13 2R12 2R11 2R10 2R9 2R8 2R7 2R6 2R5 2R4 2R3 2R2 2R1 2R20] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerDDP1E')]
    procedure R4_DDP1E_NEXT2_M2_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunDDP1E(1, 'NEXT2,M2,OK'));
        Observer.Expect('cell', 'open[R1 2R1] NEXT2=1[] M2[hVal R1 2R1 2R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;
}
