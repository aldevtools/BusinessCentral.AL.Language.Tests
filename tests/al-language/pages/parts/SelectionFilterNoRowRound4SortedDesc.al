// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-setselectionfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), SH Trace (53001); the LT R4N tables, data codeunit and pages of the SelectionFilterNoRowRound4*.al files
// Probe (al-runner 12054, 12055): a ListPlus lookup page with a linked part, filtered by the test (F) unless said otherwise.
// Rule of this file:
//   Part with SubPageView = sorting(a secondary key) order(descending). As the ascending sorted part (it reads its current row
//   once more every time it asks again), but it asks =< instead of =>. Also seen: after LAST on 20 rows a part with find triggers
//   has a pending read; an editable one with find triggers and 20 rows reads first and last row once more after the filter.
//   A cell is one string: every step[log of the triggers it ran], then the result, sel{Count~GetFilters}, get{Cust/Doc/Line}
//   and saved=link/host Note/line with Note 7. F:trigger names: F/N = OnFindRecord/OnNextRecord, R = OnAfterGetRecord, 2 = second part.
//   Kinds: P3 = OnFindRecord, OnNextRecord and OnAfterGetRecord, P2 = the first two, P1 = OnAfterGetRecord alone; R = read-only,
//   E = editable. The name of a test says the kind, the steps and the row count.
//   Measured on BC 28.5 in standalone apps, two equal runs; 27.5 and 29.0 compiled only.
// BC versions: 27-29

// local object: the linked part; its Editable and triggers are what is measured
page 76572 "LT R4N SDP3R P"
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

// local object: the lookup host of the part
page 76573 "LT R4N SDP3R H"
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
            part(Lines; "LT R4N SDP3R P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
                SubPageView = sorting(Srt) order(descending);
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
page 76574 "LT R4N SDP3E P"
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

// local object: the lookup host of the part
page 76575 "LT R4N SDP3E H"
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
            part(Lines; "LT R4N SDP3E P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
                SubPageView = sorting(Srt) order(descending);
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
page 76576 "LT R4N SDP1R P"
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

// local object: the lookup host of the part
page 76577 "LT R4N SDP1R H"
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
            part(Lines; "LT R4N SDP1R P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
                SubPageView = sorting(Srt) order(descending);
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
page 76578 "LT R4N SDP1E P"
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

// local object: the lookup host of the part
page 76579 "LT R4N SDP1E H"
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
            part(Lines; "LT R4N SDP1E P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
                SubPageView = sorting(Srt) order(descending);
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
codeunit 76015 "SFR4 Sorted Desc Part Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;
        RowCount: Integer;

    [ModalPageHandler]
    procedure ModalHandlerSDP3R(var Host: TestPage "LT R4N SDP3R H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlaySDP3R(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlaySDP3R(var Host: TestPage "LT R4N SDP3R H"; Step: Text; var Res: Text)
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
                if not TrySetSDP3R(Host) then
                    Res := '!' + GetLastErrorText();
            'GTK1':
                Res := '=' + Format(Host.Lines.GoToKey('S1', 1), 0, 2);
            'ERR':
                Error('boom');
            'OK':
                Host.OK().Invoke();
            'CA':
                Host.Cancel().Invoke();
        end;
    end;

    [TryFunction]
    local procedure TrySetSDP3R(var Host: TestPage "LT R4N SDP3R H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalSDP3R(var Host: Page "LT R4N SDP3R H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelSDP3R(var Host: Page "LT R4N SDP3R H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetSDP3R(var Host: Page "LT R4N SDP3R H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunSDP3R(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N SDP3R H";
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
            if TryRunModalSDP3R(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelSDP3R(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetSDP3R(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandlerSDP3E(var Host: TestPage "LT R4N SDP3E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlaySDP3E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlaySDP3E(var Host: TestPage "LT R4N SDP3E H"; Step: Text; var Res: Text)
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
        end;
    end;

    [TryFunction]
    local procedure TrySetSDP3E(var Host: TestPage "LT R4N SDP3E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalSDP3E(var Host: Page "LT R4N SDP3E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelSDP3E(var Host: Page "LT R4N SDP3E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetSDP3E(var Host: Page "LT R4N SDP3E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunSDP3E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N SDP3E H";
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
            if TryRunModalSDP3E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelSDP3E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetSDP3E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandlerSDP1R(var Host: TestPage "LT R4N SDP1R H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlaySDP1R(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlaySDP1R(var Host: TestPage "LT R4N SDP1R H"; Step: Text; var Res: Text)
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
                if not TrySetSDP1R(Host) then
                    Res := '!' + GetLastErrorText();
            'GTK1':
                Res := '=' + Format(Host.Lines.GoToKey('S1', 1), 0, 2);
            'ERR':
                Error('boom');
            'OK':
                Host.OK().Invoke();
            'CA':
                Host.Cancel().Invoke();
        end;
    end;

    [TryFunction]
    local procedure TrySetSDP1R(var Host: TestPage "LT R4N SDP1R H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalSDP1R(var Host: Page "LT R4N SDP1R H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelSDP1R(var Host: Page "LT R4N SDP1R H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetSDP1R(var Host: Page "LT R4N SDP1R H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunSDP1R(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N SDP1R H";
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
            if TryRunModalSDP1R(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelSDP1R(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetSDP1R(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandlerSDP1E(var Host: TestPage "LT R4N SDP1E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlaySDP1E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlaySDP1E(var Host: TestPage "LT R4N SDP1E H"; Step: Text; var Res: Text)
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
        end;
    end;

    [TryFunction]
    local procedure TrySetSDP1E(var Host: TestPage "LT R4N SDP1E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalSDP1E(var Host: Page "LT R4N SDP1E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelSDP1E(var Host: Page "LT R4N SDP1E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetSDP1E(var Host: Page "LT R4N SDP1E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunSDP1E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N SDP1E H";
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
            if TryRunModalSDP1E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelSDP1E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetSDP1E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3R')]
    procedure R4_SDP3R_F_Z_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3R(1, 'F,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1] F[F-:11 R1 N1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3R')]
    procedure R4_SDP3R_F_Z_CA_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3R(1, 'F,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1] F[F-:11 R1 N1=0:1] CA[R1 F=:11 R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3R')]
    procedure R4_SDP3R_F_HACT_CA_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3R(1, 'F,HACT,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1] F[F-:11 R1 N1=0:1] HACT[hAct R1 F=<:11 R1 N1=0:1 N-1=0:1] CA[R1 F=:11 R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3R')]
    procedure R4_SDP3R_F_PACT_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3R(1, 'F,PACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1] F[F-:11 R1 N1=0:1] PACT[R1 pAct R1 R1 F=<:11 R1 N1=0:1 N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3R')]
    procedure R4_SDP3R_F_Z_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3R(2, 'F,OK'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=0:2 N-1=-1:1 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=0:2] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3R')]
    procedure R4_SDP3R_F_Z_CA_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3R(2, 'F,CA'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=0:2 N-1=-1:1 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=0:2] CA[R1 R1 F=:11 R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3R')]
    procedure R4_SDP3R_F_HACT_CA_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3R(2, 'F,HACT,CA'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=0:2 N-1=-1:1 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=0:2] HACT[R1 hAct R1 F=<:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1] CA[R1 F=:11 R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3R')]
    procedure R4_SDP3R_F_PACT_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3R(2, 'F,PACT,OK'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=0:2 N-1=-1:1 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=0:2] PACT[R1 R1 pAct R1 R1 F=<:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3R')]
    procedure R4_SDP3R_F_Z_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3R(3, 'F,OK'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=0:2 N-1=-1:1 R1 N-1=-1:3 R3 N-1=0:3] F[F-:13 R3 N1=1:1 R1 N1=1:2 R2 N1=0:2] OK[R3] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3R')]
    procedure R4_SDP3R_F_Z_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3R(3, 'F,CA'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=0:2 N-1=-1:1 R1 N-1=-1:3 R3 N-1=0:3] F[F-:13 R3 N1=1:1 R1 N1=1:2 R2 N1=0:2] CA[R3 R3 F=:13 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3R')]
    procedure R4_SDP3R_F_HACT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3R(3, 'F,HACT,CA'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=0:2 N-1=-1:1 R1 N-1=-1:3 R3 N-1=0:3] F[F-:13 R3 N1=1:1 R1 N1=1:2 R2 N1=0:2] HACT[R3 hAct R3 F=<:13 R3 N1=1:1 R1 N1=1:2 R2 N1=0:2 R3 N-1=0:3] CA[R3 F=:13 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3R')]
    procedure R4_SDP3R_F_PACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3R(3, 'F,PACT,OK'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=0:2 N-1=-1:1 R1 N-1=-1:3 R3 N-1=0:3] F[F-:13 R3 N1=1:1 R1 N1=1:2 R2 N1=0:2] PACT[R3 R3 pAct R3 R3 F=<:13 R3 N1=1:1 R1 N1=1:2 R2 N1=0:2 R3 N-1=0:3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3R')]
    procedure R4_SDP3R_F_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3R(3, 'F,HACT,OK'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=0:2 N-1=-1:1 R1 N-1=-1:3 R3 N-1=0:3] F[F-:13 R3 N1=1:1 R1 N1=1:2 R2 N1=0:2] HACT[R3 hAct R3 F=<:13 R3 N1=1:1 R1 N1=1:2 R2 N1=0:2 R3 N-1=0:3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3R')]
    procedure R4_SDP3R_F_PACT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3R(3, 'F,PACT,CA'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=0:2 N-1=-1:1 R1 N-1=-1:3 R3 N-1=0:3] F[F-:13 R3 N1=1:1 R1 N1=1:2 R2 N1=0:2] PACT[R3 R3 pAct R3 R3 F=<:13 R3 N1=1:1 R1 N1=1:2 R2 N1=0:2 R3 N-1=0:3] CA[R3 F=:13 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3R')]
    procedure R4_SDP3R_F_Z_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3R(20, 'F,OK'));
        Observer.Expect('cell', 'open[F=><:116 R16 N1=0:16 N-1=-1:9 R9 N-1=-1:2 R2 N-1=-1:18 R18 N-1=-1:11 R11 N-1=-1:4 R4 N-1=-1:20 R20 N-1=-1:13 R13 N-1=-1:6 R6 N-1=-1:15 R15 N-1=-1:8 R8 N-1=-1:1 R1 N-1=-1:17 R17 N-1=-1:10 R10 N-1=-1:3 R3 N-1=-1:19 R19 N-1=-1:12 R12 N-1=-1:5 R5 N-1=-1:14 R14 N-1=-1:7 R7 N-1=0:7] F[F-:17 R7 N1=1:14 R14 N1=1:5 R5 N1=1:12 R12 N1=1:19 R19 N1=1:3 R3 N1=1:10 R10 N1=1:17 R17 N1=1:1 R1 N1=1:8 R8 N1=1:15 R15 N1=1:6 R6 N1=1:13 R13 N1=1:20 R20 N1=1:4 R4 N1=1:11 R11 N1=1:18 R18 N1=1:2 R2 N1=1:9 R9 N1=1:16 R16] OK[R7] result=LookupOK after[] sel{1~Doc: S1, Line No.: 7} get{1/S1/7} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3R')]
    procedure R4_SDP3R_F_Z_CA_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3R(20, 'F,CA'));
        Observer.Expect('cell', 'open[F=><:116 R16 N1=0:16 N-1=-1:9 R9 N-1=-1:2 R2 N-1=-1:18 R18 N-1=-1:11 R11 N-1=-1:4 R4 N-1=-1:20 R20 N-1=-1:13 R13 N-1=-1:6 R6 N-1=-1:15 R15 N-1=-1:8 R8 N-1=-1:1 R1 N-1=-1:17 R17 N-1=-1:10 R10 N-1=-1:3 R3 N-1=-1:19 R19 N-1=-1:12 R12 N-1=-1:5 R5 N-1=-1:14 R14 N-1=-1:7 R7 N-1=0:7] F[F-:17 R7 N1=1:14 R14 N1=1:5 R5 N1=1:12 R12 N1=1:19 R19 N1=1:3 R3 N1=1:10 R10 N1=1:17 R17 N1=1:1 R1 N1=1:8 R8 N1=1:15 R15 N1=1:6 R6 N1=1:13 R13 N1=1:20 R20 N1=1:4 R4 N1=1:11 R11 N1=1:18 R18 N1=1:2 R2 N1=1:9 R9 N1=1:16 R16] CA[R7 R7 F=:17 R7] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 7} get{1/S1/7} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3R')]
    procedure R4_SDP3R_F_HACT_CA_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3R(20, 'F,HACT,CA'));
        Observer.Expect('cell', 'open[F=><:116 R16 N1=0:16 N-1=-1:9 R9 N-1=-1:2 R2 N-1=-1:18 R18 N-1=-1:11 R11 N-1=-1:4 R4 N-1=-1:20 R20 N-1=-1:13 R13 N-1=-1:6 R6 N-1=-1:15 R15 N-1=-1:8 R8 N-1=-1:1 R1 N-1=-1:17 R17 N-1=-1:10 R10 N-1=-1:3 R3 N-1=-1:19 R19 N-1=-1:12 R12 N-1=-1:5 R5 N-1=-1:14 R14 N-1=-1:7 R7 N-1=0:7] F[F-:17 R7 N1=1:14 R14 N1=1:5 R5 N1=1:12 R12 N1=1:19 R19 N1=1:3 R3 N1=1:10 R10 N1=1:17 R17 N1=1:1 R1 N1=1:8 R8 N1=1:15 R15 N1=1:6 R6 N1=1:13 R13 N1=1:20 R20 N1=1:4 R4 N1=1:11 R11 N1=1:18 R18 N1=1:2 R2 N1=1:9 R9 N1=1:16 R16] HACT[R7 hAct R7 F=<:17 R7 N1=1:14 R14 N1=1:5 R5 N1=1:12 R12 N1=1:19 R19 N1=1:3 R3 N1=1:10 R10 N1=1:17 R17 N1=1:1 R1 N1=1:8 R8 N1=1:15 R15 N1=1:6 R6 N1=1:13 R13 N1=1:20 R20 N1=1:4 R4 N1=1:11 R11 N1=1:18 R18 N1=1:2 R2 N1=1:9 R9 N1=1:16 R16 R7 N-1=0:7] CA[R7 F=:17 R7] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 7} get{1/S1/7} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3R')]
    procedure R4_SDP3R_F_PACT_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3R(20, 'F,PACT,OK'));
        Observer.Expect('cell', 'open[F=><:116 R16 N1=0:16 N-1=-1:9 R9 N-1=-1:2 R2 N-1=-1:18 R18 N-1=-1:11 R11 N-1=-1:4 R4 N-1=-1:20 R20 N-1=-1:13 R13 N-1=-1:6 R6 N-1=-1:15 R15 N-1=-1:8 R8 N-1=-1:1 R1 N-1=-1:17 R17 N-1=-1:10 R10 N-1=-1:3 R3 N-1=-1:19 R19 N-1=-1:12 R12 N-1=-1:5 R5 N-1=-1:14 R14 N-1=-1:7 R7 N-1=0:7] F[F-:17 R7 N1=1:14 R14 N1=1:5 R5 N1=1:12 R12 N1=1:19 R19 N1=1:3 R3 N1=1:10 R10 N1=1:17 R17 N1=1:1 R1 N1=1:8 R8 N1=1:15 R15 N1=1:6 R6 N1=1:13 R13 N1=1:20 R20 N1=1:4 R4 N1=1:11 R11 N1=1:18 R18 N1=1:2 R2 N1=1:9 R9 N1=1:16 R16] PACT[R7 R7 pAct R7 R7 F=<:17 R7 N1=1:14 R14 N1=1:5 R5 N1=1:12 R12 N1=1:19 R19 N1=1:3 R3 N1=1:10 R10 N1=1:17 R17 N1=1:1 R1 N1=1:8 R8 N1=1:15 R15 N1=1:6 R6 N1=1:13 R13 N1=1:20 R20 N1=1:4 R4 N1=1:11 R11 N1=1:18 R18 N1=1:2 R2 N1=1:9 R9 N1=1:16 R16 R7 N-1=0:7] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 7} get{1/S1/7} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3R')]
    procedure R4_SDP3R_F_HACT_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3R(20, 'F,HACT,OK'));
        Observer.Expect('cell', 'open[F=><:116 R16 N1=0:16 N-1=-1:9 R9 N-1=-1:2 R2 N-1=-1:18 R18 N-1=-1:11 R11 N-1=-1:4 R4 N-1=-1:20 R20 N-1=-1:13 R13 N-1=-1:6 R6 N-1=-1:15 R15 N-1=-1:8 R8 N-1=-1:1 R1 N-1=-1:17 R17 N-1=-1:10 R10 N-1=-1:3 R3 N-1=-1:19 R19 N-1=-1:12 R12 N-1=-1:5 R5 N-1=-1:14 R14 N-1=-1:7 R7 N-1=0:7] F[F-:17 R7 N1=1:14 R14 N1=1:5 R5 N1=1:12 R12 N1=1:19 R19 N1=1:3 R3 N1=1:10 R10 N1=1:17 R17 N1=1:1 R1 N1=1:8 R8 N1=1:15 R15 N1=1:6 R6 N1=1:13 R13 N1=1:20 R20 N1=1:4 R4 N1=1:11 R11 N1=1:18 R18 N1=1:2 R2 N1=1:9 R9 N1=1:16 R16] HACT[R7 hAct R7 F=<:17 R7 N1=1:14 R14 N1=1:5 R5 N1=1:12 R12 N1=1:19 R19 N1=1:3 R3 N1=1:10 R10 N1=1:17 R17 N1=1:1 R1 N1=1:8 R8 N1=1:15 R15 N1=1:6 R6 N1=1:13 R13 N1=1:20 R20 N1=1:4 R4 N1=1:11 R11 N1=1:18 R18 N1=1:2 R2 N1=1:9 R9 N1=1:16 R16 R7 N-1=0:7] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 7} get{1/S1/7} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3R')]
    procedure R4_SDP3R_F_PACT_CA_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3R(20, 'F,PACT,CA'));
        Observer.Expect('cell', 'open[F=><:116 R16 N1=0:16 N-1=-1:9 R9 N-1=-1:2 R2 N-1=-1:18 R18 N-1=-1:11 R11 N-1=-1:4 R4 N-1=-1:20 R20 N-1=-1:13 R13 N-1=-1:6 R6 N-1=-1:15 R15 N-1=-1:8 R8 N-1=-1:1 R1 N-1=-1:17 R17 N-1=-1:10 R10 N-1=-1:3 R3 N-1=-1:19 R19 N-1=-1:12 R12 N-1=-1:5 R5 N-1=-1:14 R14 N-1=-1:7 R7 N-1=0:7] F[F-:17 R7 N1=1:14 R14 N1=1:5 R5 N1=1:12 R12 N1=1:19 R19 N1=1:3 R3 N1=1:10 R10 N1=1:17 R17 N1=1:1 R1 N1=1:8 R8 N1=1:15 R15 N1=1:6 R6 N1=1:13 R13 N1=1:20 R20 N1=1:4 R4 N1=1:11 R11 N1=1:18 R18 N1=1:2 R2 N1=1:9 R9 N1=1:16 R16] PACT[R7 R7 pAct R7 R7 F=<:17 R7 N1=1:14 R14 N1=1:5 R5 N1=1:12 R12 N1=1:19 R19 N1=1:3 R3 N1=1:10 R10 N1=1:17 R17 N1=1:1 R1 N1=1:8 R8 N1=1:15 R15 N1=1:6 R6 N1=1:13 R13 N1=1:20 R20 N1=1:4 R4 N1=1:11 R11 N1=1:18 R18 N1=1:2 R2 N1=1:9 R9 N1=1:16 R16 R7 N-1=0:7] CA[R7 F=:17 R7] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 7} get{1/S1/7} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3R')]
    procedure R4_SDP3R_F_FIRST_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3R(3, 'F,FIRST,CA'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=0:2 N-1=-1:1 R1 N-1=-1:3 R3 N-1=0:3] F[F-:13 R3 N1=1:1 R1 N1=1:2 R2 N1=0:2] FIRST=1[] CA[R3 R3 F=:13 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3R')]
    procedure R4_SDP3R_F_NEXT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3R(3, 'F,NEXT,CA'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=0:2 N-1=-1:1 R1 N-1=-1:3 R3 N-1=0:3] F[F-:13 R3 N1=1:1 R1 N1=1:2 R2 N1=0:2] NEXT=1[] CA[R1 R1 F=:11 R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3R')]
    procedure R4_SDP3R_F_PREV_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3R(3, 'F,PREV,CA'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=0:2 N-1=-1:1 R1 N-1=-1:3 R3 N-1=0:3] F[F-:13 R3 N1=1:1 R1 N1=1:2 R2 N1=0:2] PREV=0[] CA[R3 R3 F=:13 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3R')]
    procedure R4_SDP3R_F_LAST_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3R(3, 'F,LAST,CA'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=0:2 N-1=-1:1 R1 N-1=-1:3 R3 N-1=0:3] F[F-:13 R3 N1=1:1 R1 N1=1:2 R2 N1=0:2] LAST=1[] CA[R2 F=:12 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3R')]
    procedure R4_SDP3R_F_M_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3R(3, 'F,M,CA'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=0:2 N-1=-1:1 R1 N-1=-1:3 R3 N-1=0:3] F[F-:13 R3 N1=1:1 R1 N1=1:2 R2 N1=0:2] M[hVal] CA[R3 R3 F=:13 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3R')]
    procedure R4_SDP3R_F_SFLD_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3R(3, 'F,SFLD,CA'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=0:2 N-1=-1:1 R1 N-1=-1:3 R3 N-1=0:3] F[F-:13 R3 N1=1:1 R1 N1=1:2 R2 N1=0:2] SFLD[] CA[R3 R3 F=:13 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/5/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3R')]
    procedure R4_SDP3R_F_LAST_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3R(20, 'F,LAST,OK'));
        Observer.Expect('cell', 'open[F=><:116 R16 N1=0:16 N-1=-1:9 R9 N-1=-1:2 R2 N-1=-1:18 R18 N-1=-1:11 R11 N-1=-1:4 R4 N-1=-1:20 R20 N-1=-1:13 R13 N-1=-1:6 R6 N-1=-1:15 R15 N-1=-1:8 R8 N-1=-1:1 R1 N-1=-1:17 R17 N-1=-1:10 R10 N-1=-1:3 R3 N-1=-1:19 R19 N-1=-1:12 R12 N-1=-1:5 R5 N-1=-1:14 R14 N-1=-1:7 R7 N-1=0:7] F[F-:17 R7 N1=1:14 R14 N1=1:5 R5 N1=1:12 R12 N1=1:19 R19 N1=1:3 R3 N1=1:10 R10 N1=1:17 R17 N1=1:1 R1 N1=1:8 R8 N1=1:15 R15 N1=1:6 R6 N1=1:13 R13 N1=1:20 R20 N1=1:4 R4 N1=1:11 R11 N1=1:18 R18 N1=1:2 R2 N1=1:9 R9 N1=1:16 R16] LAST=1[R7 R16 N1=0:16] OK[R16] result=LookupOK after[] sel{1~Doc: S1, Line No.: 16} get{1/S1/16} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3E')]
    procedure R4_SDP3E_F_Z_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3E(20, 'F,OK'));
        Observer.Expect('cell', 'open[F=><:116 R16 N1=0:16 N-1=-1:9 R9 N-1=-1:2 R2 N-1=-1:18 R18 N-1=-1:11 R11 N-1=-1:4 R4 N-1=-1:20 R20 N-1=-1:13 R13 N-1=-1:6 R6 N-1=-1:15 R15 N-1=-1:8 R8 N-1=-1:1 R1 N-1=-1:17 R17 N-1=-1:10 R10 N-1=-1:3 R3 N-1=-1:19 R19 N-1=-1:12 R12 N-1=-1:5 R5 N-1=-1:14 R14 N-1=-1:7 R7 N-1=0:7] F[F-:17 R7 N1=1:14 R14 N1=1:5 R5 N1=1:12 R12 N1=1:19 R19 N1=1:3 R3 N1=1:10 R10 N1=1:17 R17 N1=1:1 R1 N1=1:8 R8 N1=1:15 R15 N1=1:6 R6 N1=1:13 R13 N1=1:20 R20 N1=1:4 R4 N1=1:11 R11 N1=1:18 R18 N1=1:2 R2 N1=1:9 R9 N1=1:16 R16 R7 R16 N1=0:16] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 7} get{1/S1/7} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3E')]
    procedure R4_SDP3E_F_Z_CA_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3E(20, 'F,CA'));
        Observer.Expect('cell', 'open[F=><:116 R16 N1=0:16 N-1=-1:9 R9 N-1=-1:2 R2 N-1=-1:18 R18 N-1=-1:11 R11 N-1=-1:4 R4 N-1=-1:20 R20 N-1=-1:13 R13 N-1=-1:6 R6 N-1=-1:15 R15 N-1=-1:8 R8 N-1=-1:1 R1 N-1=-1:17 R17 N-1=-1:10 R10 N-1=-1:3 R3 N-1=-1:19 R19 N-1=-1:12 R12 N-1=-1:5 R5 N-1=-1:14 R14 N-1=-1:7 R7 N-1=0:7] F[F-:17 R7 N1=1:14 R14 N1=1:5 R5 N1=1:12 R12 N1=1:19 R19 N1=1:3 R3 N1=1:10 R10 N1=1:17 R17 N1=1:1 R1 N1=1:8 R8 N1=1:15 R15 N1=1:6 R6 N1=1:13 R13 N1=1:20 R20 N1=1:4 R4 N1=1:11 R11 N1=1:18 R18 N1=1:2 R2 N1=1:9 R9 N1=1:16 R16 R7 R16 N1=0:16] CA[R7 F=:17 R7] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 7} get{1/S1/7} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3E')]
    procedure R4_SDP3E_F_HACT_CA_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3E(20, 'F,HACT,CA'));
        Observer.Expect('cell', 'open[F=><:116 R16 N1=0:16 N-1=-1:9 R9 N-1=-1:2 R2 N-1=-1:18 R18 N-1=-1:11 R11 N-1=-1:4 R4 N-1=-1:20 R20 N-1=-1:13 R13 N-1=-1:6 R6 N-1=-1:15 R15 N-1=-1:8 R8 N-1=-1:1 R1 N-1=-1:17 R17 N-1=-1:10 R10 N-1=-1:3 R3 N-1=-1:19 R19 N-1=-1:12 R12 N-1=-1:5 R5 N-1=-1:14 R14 N-1=-1:7 R7 N-1=0:7] F[F-:17 R7 N1=1:14 R14 N1=1:5 R5 N1=1:12 R12 N1=1:19 R19 N1=1:3 R3 N1=1:10 R10 N1=1:17 R17 N1=1:1 R1 N1=1:8 R8 N1=1:15 R15 N1=1:6 R6 N1=1:13 R13 N1=1:20 R20 N1=1:4 R4 N1=1:11 R11 N1=1:18 R18 N1=1:2 R2 N1=1:9 R9 N1=1:16 R16 R7 R16 N1=0:16] HACT[hAct R7 F=<:17 R7 N1=1:14 R14 N1=1:5 R5 N1=1:12 R12 N1=1:19 R19 N1=1:3 R3 N1=1:10 R10 N1=1:17 R17 N1=1:1 R1 N1=1:8 R8 N1=1:15 R15 N1=1:6 R6 N1=1:13 R13 N1=1:20 R20 N1=1:4 R4 N1=1:11 R11 N1=1:18 R18 N1=1:2 R2 N1=1:9 R9 N1=1:16 R16 R7 N-1=0:7 R16 N1=0:16] CA[R7 F=:17 R7] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 7} get{1/S1/7} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3E')]
    procedure R4_SDP3E_F_PACT_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3E(20, 'F,PACT,OK'));
        Observer.Expect('cell', 'open[F=><:116 R16 N1=0:16 N-1=-1:9 R9 N-1=-1:2 R2 N-1=-1:18 R18 N-1=-1:11 R11 N-1=-1:4 R4 N-1=-1:20 R20 N-1=-1:13 R13 N-1=-1:6 R6 N-1=-1:15 R15 N-1=-1:8 R8 N-1=-1:1 R1 N-1=-1:17 R17 N-1=-1:10 R10 N-1=-1:3 R3 N-1=-1:19 R19 N-1=-1:12 R12 N-1=-1:5 R5 N-1=-1:14 R14 N-1=-1:7 R7 N-1=0:7] F[F-:17 R7 N1=1:14 R14 N1=1:5 R5 N1=1:12 R12 N1=1:19 R19 N1=1:3 R3 N1=1:10 R10 N1=1:17 R17 N1=1:1 R1 N1=1:8 R8 N1=1:15 R15 N1=1:6 R6 N1=1:13 R13 N1=1:20 R20 N1=1:4 R4 N1=1:11 R11 N1=1:18 R18 N1=1:2 R2 N1=1:9 R9 N1=1:16 R16 R7 R16 N1=0:16] PACT[R7 pAct R7 R7 F=<:17 R7 N1=1:14 R14 N1=1:5 R5 N1=1:12 R12 N1=1:19 R19 N1=1:3 R3 N1=1:10 R10 N1=1:17 R17 N1=1:1 R1 N1=1:8 R8 N1=1:15 R15 N1=1:6 R6 N1=1:13 R13 N1=1:20 R20 N1=1:4 R4 N1=1:11 R11 N1=1:18 R18 N1=1:2 R2 N1=1:9 R9 N1=1:16 R16 R7 N-1=0:7 R16 N1=0:16] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 7} get{1/S1/7} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3E')]
    procedure R4_SDP3E_F_HACT_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3E(20, 'F,HACT,OK'));
        Observer.Expect('cell', 'open[F=><:116 R16 N1=0:16 N-1=-1:9 R9 N-1=-1:2 R2 N-1=-1:18 R18 N-1=-1:11 R11 N-1=-1:4 R4 N-1=-1:20 R20 N-1=-1:13 R13 N-1=-1:6 R6 N-1=-1:15 R15 N-1=-1:8 R8 N-1=-1:1 R1 N-1=-1:17 R17 N-1=-1:10 R10 N-1=-1:3 R3 N-1=-1:19 R19 N-1=-1:12 R12 N-1=-1:5 R5 N-1=-1:14 R14 N-1=-1:7 R7 N-1=0:7] F[F-:17 R7 N1=1:14 R14 N1=1:5 R5 N1=1:12 R12 N1=1:19 R19 N1=1:3 R3 N1=1:10 R10 N1=1:17 R17 N1=1:1 R1 N1=1:8 R8 N1=1:15 R15 N1=1:6 R6 N1=1:13 R13 N1=1:20 R20 N1=1:4 R4 N1=1:11 R11 N1=1:18 R18 N1=1:2 R2 N1=1:9 R9 N1=1:16 R16 R7 R16 N1=0:16] HACT[hAct R7 F=<:17 R7 N1=1:14 R14 N1=1:5 R5 N1=1:12 R12 N1=1:19 R19 N1=1:3 R3 N1=1:10 R10 N1=1:17 R17 N1=1:1 R1 N1=1:8 R8 N1=1:15 R15 N1=1:6 R6 N1=1:13 R13 N1=1:20 R20 N1=1:4 R4 N1=1:11 R11 N1=1:18 R18 N1=1:2 R2 N1=1:9 R9 N1=1:16 R16 R7 N-1=0:7 R16 N1=0:16] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 7} get{1/S1/7} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3E')]
    procedure R4_SDP3E_F_PACT_CA_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3E(20, 'F,PACT,CA'));
        Observer.Expect('cell', 'open[F=><:116 R16 N1=0:16 N-1=-1:9 R9 N-1=-1:2 R2 N-1=-1:18 R18 N-1=-1:11 R11 N-1=-1:4 R4 N-1=-1:20 R20 N-1=-1:13 R13 N-1=-1:6 R6 N-1=-1:15 R15 N-1=-1:8 R8 N-1=-1:1 R1 N-1=-1:17 R17 N-1=-1:10 R10 N-1=-1:3 R3 N-1=-1:19 R19 N-1=-1:12 R12 N-1=-1:5 R5 N-1=-1:14 R14 N-1=-1:7 R7 N-1=0:7] F[F-:17 R7 N1=1:14 R14 N1=1:5 R5 N1=1:12 R12 N1=1:19 R19 N1=1:3 R3 N1=1:10 R10 N1=1:17 R17 N1=1:1 R1 N1=1:8 R8 N1=1:15 R15 N1=1:6 R6 N1=1:13 R13 N1=1:20 R20 N1=1:4 R4 N1=1:11 R11 N1=1:18 R18 N1=1:2 R2 N1=1:9 R9 N1=1:16 R16 R7 R16 N1=0:16] PACT[R7 pAct R7 R7 F=<:17 R7 N1=1:14 R14 N1=1:5 R5 N1=1:12 R12 N1=1:19 R19 N1=1:3 R3 N1=1:10 R10 N1=1:17 R17 N1=1:1 R1 N1=1:8 R8 N1=1:15 R15 N1=1:6 R6 N1=1:13 R13 N1=1:20 R20 N1=1:4 R4 N1=1:11 R11 N1=1:18 R18 N1=1:2 R2 N1=1:9 R9 N1=1:16 R16 R7 N-1=0:7 R16 N1=0:16] CA[R7 F=:17 R7] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 7} get{1/S1/7} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3E')]
    procedure R4_SDP3E_F_LAST_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3E(3, 'F,LAST,CA'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=0:2 N-1=-1:1 R1 N-1=-1:3 R3 N-1=0:3] F[F-:13 R3 N1=1:1 R1 N1=1:2 R2 N1=0:2] LAST=1[] CA[R2 R2 F=:12 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3E')]
    procedure R4_SDP3E_F_PSET_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3E(3, 'F,PSET,CA'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=0:2 N-1=-1:1 R1 N-1=-1:3 R3 N-1=0:3] F[F-:13 R3 N1=1:1 R1 N1=1:2 R2 N1=0:2] PSET[] CA[R3 R3 F=:13 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP3E')]
    procedure R4_SDP3E_F_LAST_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP3E(20, 'F,LAST,OK'));
        Observer.Expect('cell', 'open[F=><:116 R16 N1=0:16 N-1=-1:9 R9 N-1=-1:2 R2 N-1=-1:18 R18 N-1=-1:11 R11 N-1=-1:4 R4 N-1=-1:20 R20 N-1=-1:13 R13 N-1=-1:6 R6 N-1=-1:15 R15 N-1=-1:8 R8 N-1=-1:1 R1 N-1=-1:17 R17 N-1=-1:10 R10 N-1=-1:3 R3 N-1=-1:19 R19 N-1=-1:12 R12 N-1=-1:5 R5 N-1=-1:14 R14 N-1=-1:7 R7 N-1=0:7] F[F-:17 R7 N1=1:14 R14 N1=1:5 R5 N1=1:12 R12 N1=1:19 R19 N1=1:3 R3 N1=1:10 R10 N1=1:17 R17 N1=1:1 R1 N1=1:8 R8 N1=1:15 R15 N1=1:6 R6 N1=1:13 R13 N1=1:20 R20 N1=1:4 R4 N1=1:11 R11 N1=1:18 R18 N1=1:2 R2 N1=1:9 R9 N1=1:16 R16 R7 R16 N1=0:16] LAST=1[] OK[R16] result=LookupOK after[] sel{1~Doc: S1, Line No.: 16} get{1/S1/16} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP1R')]
    procedure R4_SDP1R_F_Z_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP1R(1, 'F,OK'));
        Observer.Expect('cell', 'open[R1] F[R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP1R')]
    procedure R4_SDP1R_F_Z_CA_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP1R(1, 'F,CA'));
        Observer.Expect('cell', 'open[R1] F[R1] CA[R1 R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP1R')]
    procedure R4_SDP1R_F_HACT_CA_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP1R(1, 'F,HACT,CA'));
        Observer.Expect('cell', 'open[R1] F[R1] HACT[hAct R1 R1] CA[R1 R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP1R')]
    procedure R4_SDP1R_F_PACT_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP1R(1, 'F,PACT,OK'));
        Observer.Expect('cell', 'open[R1] F[R1] PACT[R1 pAct R1 R1 R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP1R')]
    procedure R4_SDP1R_F_Z_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP1R(2, 'F,OK'));
        Observer.Expect('cell', 'open[R1 R2 R1] F[R1 R2] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP1R')]
    procedure R4_SDP1R_F_Z_CA_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP1R(2, 'F,CA'));
        Observer.Expect('cell', 'open[R1 R2 R1] F[R1 R2] CA[R1 R1 R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP1R')]
    procedure R4_SDP1R_F_HACT_CA_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP1R(2, 'F,HACT,CA'));
        Observer.Expect('cell', 'open[R1 R2 R1] F[R1 R2] HACT[R1 hAct R1 R1 R2 R1] CA[R1 R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP1R')]
    procedure R4_SDP1R_F_PACT_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP1R(2, 'F,PACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R1] F[R1 R2] PACT[R1 R1 pAct R1 R1 R1 R2 R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP1R')]
    procedure R4_SDP1R_F_Z_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP1R(3, 'F,OK'));
        Observer.Expect('cell', 'open[R3 R1 R2 R3] F[R3 R1 R2] OK[R3] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP1R')]
    procedure R4_SDP1R_F_Z_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP1R(3, 'F,CA'));
        Observer.Expect('cell', 'open[R3 R1 R2 R3] F[R3 R1 R2] CA[R3 R3 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP1R')]
    procedure R4_SDP1R_F_HACT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP1R(3, 'F,HACT,CA'));
        Observer.Expect('cell', 'open[R3 R1 R2 R3] F[R3 R1 R2] HACT[R3 hAct R3 R3 R1 R2 R3] CA[R3 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP1R')]
    procedure R4_SDP1R_F_PACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP1R(3, 'F,PACT,OK'));
        Observer.Expect('cell', 'open[R3 R1 R2 R3] F[R3 R1 R2] PACT[R3 R3 pAct R3 R3 R3 R1 R2 R3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP1R')]
    procedure R4_SDP1R_F_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP1R(3, 'F,HACT,OK'));
        Observer.Expect('cell', 'open[R3 R1 R2 R3] F[R3 R1 R2] HACT[R3 hAct R3 R3 R1 R2 R3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP1R')]
    procedure R4_SDP1R_F_PACT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP1R(3, 'F,PACT,CA'));
        Observer.Expect('cell', 'open[R3 R1 R2 R3] F[R3 R1 R2] PACT[R3 R3 pAct R3 R3 R3 R1 R2 R3] CA[R3 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP1R')]
    procedure R4_SDP1R_F_Z_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP1R(20, 'F,OK'));
        Observer.Expect('cell', 'open[R7 R14 R5 R12 R19 R3 R10 R17 R1 R8 R15 R6 R13 R20 R4 R11 R18 R2 R9 R16 R7] F[R7 R14 R5 R12 R19 R3 R10 R17 R1 R8 R15 R6 R13 R20 R4 R11 R18 R2 R9 R16] OK[R7] result=LookupOK after[] sel{1~Doc: S1, Line No.: 7} get{1/S1/7} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP1R')]
    procedure R4_SDP1R_F_Z_CA_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP1R(20, 'F,CA'));
        Observer.Expect('cell', 'open[R7 R14 R5 R12 R19 R3 R10 R17 R1 R8 R15 R6 R13 R20 R4 R11 R18 R2 R9 R16 R7] F[R7 R14 R5 R12 R19 R3 R10 R17 R1 R8 R15 R6 R13 R20 R4 R11 R18 R2 R9 R16] CA[R7 R7 R7] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 7} get{1/S1/7} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP1R')]
    procedure R4_SDP1R_F_HACT_CA_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP1R(20, 'F,HACT,CA'));
        Observer.Expect('cell', 'open[R7 R14 R5 R12 R19 R3 R10 R17 R1 R8 R15 R6 R13 R20 R4 R11 R18 R2 R9 R16 R7] F[R7 R14 R5 R12 R19 R3 R10 R17 R1 R8 R15 R6 R13 R20 R4 R11 R18 R2 R9 R16] HACT[R7 hAct R7 R7 R14 R5 R12 R19 R3 R10 R17 R1 R8 R15 R6 R13 R20 R4 R11 R18 R2 R9 R16 R7] CA[R7 R7] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 7} get{1/S1/7} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP1R')]
    procedure R4_SDP1R_F_PACT_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP1R(20, 'F,PACT,OK'));
        Observer.Expect('cell', 'open[R7 R14 R5 R12 R19 R3 R10 R17 R1 R8 R15 R6 R13 R20 R4 R11 R18 R2 R9 R16 R7] F[R7 R14 R5 R12 R19 R3 R10 R17 R1 R8 R15 R6 R13 R20 R4 R11 R18 R2 R9 R16] PACT[R7 R7 pAct R7 R7 R7 R14 R5 R12 R19 R3 R10 R17 R1 R8 R15 R6 R13 R20 R4 R11 R18 R2 R9 R16 R7] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 7} get{1/S1/7} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP1R')]
    procedure R4_SDP1R_F_HACT_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP1R(20, 'F,HACT,OK'));
        Observer.Expect('cell', 'open[R7 R14 R5 R12 R19 R3 R10 R17 R1 R8 R15 R6 R13 R20 R4 R11 R18 R2 R9 R16 R7] F[R7 R14 R5 R12 R19 R3 R10 R17 R1 R8 R15 R6 R13 R20 R4 R11 R18 R2 R9 R16] HACT[R7 hAct R7 R7 R14 R5 R12 R19 R3 R10 R17 R1 R8 R15 R6 R13 R20 R4 R11 R18 R2 R9 R16 R7] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 7} get{1/S1/7} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP1R')]
    procedure R4_SDP1R_F_PACT_CA_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP1R(20, 'F,PACT,CA'));
        Observer.Expect('cell', 'open[R7 R14 R5 R12 R19 R3 R10 R17 R1 R8 R15 R6 R13 R20 R4 R11 R18 R2 R9 R16 R7] F[R7 R14 R5 R12 R19 R3 R10 R17 R1 R8 R15 R6 R13 R20 R4 R11 R18 R2 R9 R16] PACT[R7 R7 pAct R7 R7 R7 R14 R5 R12 R19 R3 R10 R17 R1 R8 R15 R6 R13 R20 R4 R11 R18 R2 R9 R16 R7] CA[R7 R7] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 7} get{1/S1/7} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP1R')]
    procedure R4_SDP1R_F_FIRST_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP1R(3, 'F,FIRST,CA'));
        Observer.Expect('cell', 'open[R3 R1 R2 R3] F[R3 R1 R2] FIRST=1[] CA[R3 R3 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP1R')]
    procedure R4_SDP1R_F_NEXT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP1R(3, 'F,NEXT,CA'));
        Observer.Expect('cell', 'open[R3 R1 R2 R3] F[R3 R1 R2] NEXT=1[] CA[R1 R1 R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP1R')]
    procedure R4_SDP1R_F_PREV_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP1R(3, 'F,PREV,CA'));
        Observer.Expect('cell', 'open[R3 R1 R2 R3] F[R3 R1 R2] PREV=0[] CA[R3 R3 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP1R')]
    procedure R4_SDP1R_F_LAST_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP1R(3, 'F,LAST,CA'));
        Observer.Expect('cell', 'open[R3 R1 R2 R3] F[R3 R1 R2] LAST=1[] CA[R2 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP1R')]
    procedure R4_SDP1R_F_M_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP1R(3, 'F,M,CA'));
        Observer.Expect('cell', 'open[R3 R1 R2 R3] F[R3 R1 R2] M[hVal] CA[R3 R3 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP1R')]
    procedure R4_SDP1R_F_SFLD_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP1R(3, 'F,SFLD,CA'));
        Observer.Expect('cell', 'open[R3 R1 R2 R3] F[R3 R1 R2] SFLD[] CA[R3 R3 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/5/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP1R')]
    procedure R4_SDP1R_F_LAST_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP1R(20, 'F,LAST,OK'));
        Observer.Expect('cell', 'open[R7 R14 R5 R12 R19 R3 R10 R17 R1 R8 R15 R6 R13 R20 R4 R11 R18 R2 R9 R16 R7] F[R7 R14 R5 R12 R19 R3 R10 R17 R1 R8 R15 R6 R13 R20 R4 R11 R18 R2 R9 R16] LAST=1[] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 16} get{1/S1/16} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP1E')]
    procedure R4_SDP1E_F_LAST_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP1E(3, 'F,LAST,CA'));
        Observer.Expect('cell', 'open[R3 R1 R2 R3] F[R3 R1 R2] LAST=1[] CA[R2 R2 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP1E')]
    procedure R4_SDP1E_F_PSET_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP1E(3, 'F,PSET,CA'));
        Observer.Expect('cell', 'open[R3 R1 R2 R3] F[R3 R1 R2] PSET[] CA[R3 R3 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSDP1E')]
    procedure R4_SDP1E_F_LAST_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSDP1E(20, 'F,LAST,OK'));
        Observer.Expect('cell', 'open[R7 R14 R5 R12 R19 R3 R10 R17 R1 R8 R15 R6 R13 R20 R4 R11 R18 R2 R9 R16 R7] F[R7 R14 R5 R12 R19 R3 R10 R17 R1 R8 R15 R6 R13 R20 R4 R11 R18 R2 R9 R16] LAST=1[] OK[R16] result=LookupOK after[] sel{1~Doc: S1, Line No.: 16} get{1/S1/16} sellog[] saved=1/0/0');
        Observer.Verify();
    end;
}
