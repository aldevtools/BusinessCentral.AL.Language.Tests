// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-setselectionfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), SH Trace (53001); own tables, data codeunit, parts and hosts LT R4N
// Probe (al-runner 12054, 12055): a ListPlus lookup page with a linked part, filtered by the test (F) unless said otherwise.
// Rule of this file:
//   Part with SubPageView = sorting(a secondary key). The order of page triggers of an unsorted part holds with one added
//   sentence: every time the part asks again (F= at Cancel, F=> after an action) it first reads its current row once more,
//   pending or not. Also seen: after LAST on 20 rows a part with find triggers has a pending read.
//   A cell is one string: every step[log of the triggers it ran], then the result, sel{Count~GetFilters}, get{Cust/Doc/Line}
//   and saved=link/host Note/line with Note 7. F:trigger names: F/N = OnFindRecord/OnNextRecord, R = OnAfterGetRecord, 2 = second part.
//   Kinds: P3 = OnFindRecord, OnNextRecord and OnAfterGetRecord, P2 = the first two, P1 = OnAfterGetRecord alone; R = read-only,
//   E = editable. The name of a test says the kind, the steps and the row count.
//   Measured on BC 28.5 in standalone apps, two equal runs; 27.5 and 29.0 compiled only.
// BC versions: 27-29

// local object: the host table; its Link No. drives the SubPageLink
table 76004 "LT R4N Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; "Link No."; Integer) { }
        field(3; Note; Integer) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

// local object: the rows of the part; the key BySrt is the sort key of the sorted parts
table 76005 "LT R4N Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Doc; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; Cust; Integer) { }
        field(4; Kind; Code[10]) { }
        field(5; Note; Integer) { }
        field(6; Srt; Integer) { }
    }

    keys
    {
        key(PK; Doc, "Line No.") { Clustered = true; }
        key(BySrt; Srt) { }
        key(ByCust; Cust) { }
    }
}

// local object: fills the two tables and reports what was saved
codeunit 76013 "LT R4N Data"
{
    procedure Fill(Rows: Integer)
    var
        Head: Record "LT R4N Head";
        Line: Record "LT R4N Line";
        i: Integer;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        for i := 1 to 2 do begin
            Head.Init();
            Head."Entry No." := i;
            Head."Link No." := i;
            Head.Insert();
        end;
        for i := 1 to Rows do
            AddLine(1, 'S1', i);
        AddLine(2, 'S1', 51);
        AddLine(2, 'S1', 52);
        AddLine(2, 'S9', 100);
        AddLine(0, 'S0', 101);
    end;

    procedure Saved(): Text
    var
        Head: Record "LT R4N Head";
        Line: Record "LT R4N Line";
    begin
        Head.Get(1);
        Line.SetRange(Note, 7);
        if Line.FindFirst() then;
        exit(Format(Head."Link No.") + '/' + Format(Head.Note) + '/' + Format(Line."Line No."));
    end;

    local procedure AddLine(Cust: Integer; DocNo: Code[20]; LineNo: Integer)
    var
        Line: Record "LT R4N Line";
    begin
        Line.Init();
        Line.Doc := DocNo;
        Line."Line No." := LineNo;
        Line.Cust := Cust;
        Line.Kind := 'S';
        Line.Srt := (LineNo * 13) mod 23;
        Line.Insert();
    end;
}

// local object: the linked part; its Editable and triggers are what is measured
page 76564 "LT R4N SAP3R P"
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
page 76565 "LT R4N SAP3R H"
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
            part(Lines; "LT R4N SAP3R P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
                SubPageView = sorting(Srt);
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
page 76566 "LT R4N SAP3E P"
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
page 76567 "LT R4N SAP3E H"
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
            part(Lines; "LT R4N SAP3E P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
                SubPageView = sorting(Srt);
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
page 76568 "LT R4N SAP1R P"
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
page 76569 "LT R4N SAP1R H"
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
            part(Lines; "LT R4N SAP1R P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
                SubPageView = sorting(Srt);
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
page 76570 "LT R4N SAP1E P"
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
page 76571 "LT R4N SAP1E H"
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
            part(Lines; "LT R4N SAP1E P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
                SubPageView = sorting(Srt);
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
codeunit 76014 "SFR4 Sorted Asc Part Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;
        RowCount: Integer;

    [ModalPageHandler]
    procedure ModalHandlerSAP3R(var Host: TestPage "LT R4N SAP3R H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlaySAP3R(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlaySAP3R(var Host: TestPage "LT R4N SAP3R H"; Step: Text; var Res: Text)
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
                if not TrySetSAP3R(Host) then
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
    local procedure TrySetSAP3R(var Host: TestPage "LT R4N SAP3R H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalSAP3R(var Host: Page "LT R4N SAP3R H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelSAP3R(var Host: Page "LT R4N SAP3R H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetSAP3R(var Host: Page "LT R4N SAP3R H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunSAP3R(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N SAP3R H";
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
            if TryRunModalSAP3R(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelSAP3R(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetSAP3R(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandlerSAP3E(var Host: TestPage "LT R4N SAP3E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlaySAP3E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlaySAP3E(var Host: TestPage "LT R4N SAP3E H"; Step: Text; var Res: Text)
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
    local procedure TrySetSAP3E(var Host: TestPage "LT R4N SAP3E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalSAP3E(var Host: Page "LT R4N SAP3E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelSAP3E(var Host: Page "LT R4N SAP3E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetSAP3E(var Host: Page "LT R4N SAP3E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunSAP3E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N SAP3E H";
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
            if TryRunModalSAP3E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelSAP3E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetSAP3E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandlerSAP1R(var Host: TestPage "LT R4N SAP1R H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlaySAP1R(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlaySAP1R(var Host: TestPage "LT R4N SAP1R H"; Step: Text; var Res: Text)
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
                if not TrySetSAP1R(Host) then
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
    local procedure TrySetSAP1R(var Host: TestPage "LT R4N SAP1R H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalSAP1R(var Host: Page "LT R4N SAP1R H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelSAP1R(var Host: Page "LT R4N SAP1R H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetSAP1R(var Host: Page "LT R4N SAP1R H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunSAP1R(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N SAP1R H";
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
            if TryRunModalSAP1R(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelSAP1R(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetSAP1R(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandlerSAP1E(var Host: TestPage "LT R4N SAP1E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlaySAP1E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlaySAP1E(var Host: TestPage "LT R4N SAP1E H"; Step: Text; var Res: Text)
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
    local procedure TrySetSAP1E(var Host: TestPage "LT R4N SAP1E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalSAP1E(var Host: Page "LT R4N SAP1E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelSAP1E(var Host: Page "LT R4N SAP1E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetSAP1E(var Host: Page "LT R4N SAP1E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunSAP1E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N SAP1E H";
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
            if TryRunModalSAP1E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelSAP1E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetSAP1E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP3R')]
    procedure R4_SAP3R_F_Z_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP3R(1, 'F,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1] F[F-:11 R1 N1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP3R')]
    procedure R4_SAP3R_F_Z_CA_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP3R(1, 'F,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1] F[F-:11 R1 N1=0:1] CA[R1 F=:11 R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP3R')]
    procedure R4_SAP3R_F_HACT_CA_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP3R(1, 'F,HACT,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1] F[F-:11 R1 N1=0:1] HACT[hAct R1 F=>:11 R1 N1=0:1 N-1=0:1] CA[R1 F=:11 R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP3R')]
    procedure R4_SAP3R_F_PACT_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP3R(1, 'F,PACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1] F[F-:11 R1 N1=0:1] PACT[R1 pAct R1 R1 F=>:11 R1 N1=0:1 N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP3R')]
    procedure R4_SAP3R_F_Z_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP3R(2, 'F,OK'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=1:1 R1 N1=0:1 R2 N-1=0:2] F[F-:12 R2 N1=1:1 R1 N1=0:1] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP3R')]
    procedure R4_SAP3R_F_Z_CA_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP3R(2, 'F,CA'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=1:1 R1 N1=0:1 R2 N-1=0:2] F[F-:12 R2 N1=1:1 R1 N1=0:1] CA[R2 R2 F=:12 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP3R')]
    procedure R4_SAP3R_F_HACT_CA_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP3R(2, 'F,HACT,CA'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=1:1 R1 N1=0:1 R2 N-1=0:2] F[F-:12 R2 N1=1:1 R1 N1=0:1] HACT[R2 hAct R2 F=>:12 R2 N1=1:1 R1 N1=0:1 R2 N-1=0:2] CA[R2 F=:12 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP3R')]
    procedure R4_SAP3R_F_PACT_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP3R(2, 'F,PACT,OK'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=1:1 R1 N1=0:1 R2 N-1=0:2] F[F-:12 R2 N1=1:1 R1 N1=0:1] PACT[R2 R2 pAct R2 R2 F=>:12 R2 N1=1:1 R1 N1=0:1 R2 N-1=0:2] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP3R')]
    procedure R4_SAP3R_F_Z_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP3R(3, 'F,OK'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=1:1 R1 N1=1:3 R3 N1=0:3 R2 N-1=0:2] F[F-:12 R2 N1=1:1 R1 N1=1:3 R3 N1=0:3] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP3R')]
    procedure R4_SAP3R_F_Z_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP3R(3, 'F,CA'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=1:1 R1 N1=1:3 R3 N1=0:3 R2 N-1=0:2] F[F-:12 R2 N1=1:1 R1 N1=1:3 R3 N1=0:3] CA[R2 R2 F=:12 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP3R')]
    procedure R4_SAP3R_F_HACT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP3R(3, 'F,HACT,CA'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=1:1 R1 N1=1:3 R3 N1=0:3 R2 N-1=0:2] F[F-:12 R2 N1=1:1 R1 N1=1:3 R3 N1=0:3] HACT[R2 hAct R2 F=>:12 R2 N1=1:1 R1 N1=1:3 R3 N1=0:3 R2 N-1=0:2] CA[R2 F=:12 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP3R')]
    procedure R4_SAP3R_F_PACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP3R(3, 'F,PACT,OK'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=1:1 R1 N1=1:3 R3 N1=0:3 R2 N-1=0:2] F[F-:12 R2 N1=1:1 R1 N1=1:3 R3 N1=0:3] PACT[R2 R2 pAct R2 R2 F=>:12 R2 N1=1:1 R1 N1=1:3 R3 N1=0:3 R2 N-1=0:2] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP3R')]
    procedure R4_SAP3R_F_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP3R(3, 'F,HACT,OK'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=1:1 R1 N1=1:3 R3 N1=0:3 R2 N-1=0:2] F[F-:12 R2 N1=1:1 R1 N1=1:3 R3 N1=0:3] HACT[R2 hAct R2 F=>:12 R2 N1=1:1 R1 N1=1:3 R3 N1=0:3 R2 N-1=0:2] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP3R')]
    procedure R4_SAP3R_F_PACT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP3R(3, 'F,PACT,CA'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=1:1 R1 N1=1:3 R3 N1=0:3 R2 N-1=0:2] F[F-:12 R2 N1=1:1 R1 N1=1:3 R3 N1=0:3] PACT[R2 R2 pAct R2 R2 F=>:12 R2 N1=1:1 R1 N1=1:3 R3 N1=0:3 R2 N-1=0:2] CA[R2 F=:12 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP3R')]
    procedure R4_SAP3R_F_Z_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP3R(20, 'F,OK'));
        Observer.Expect('cell', 'open[F=><:116 R16 N1=1:9 R9 N1=1:2 R2 N1=1:18 R18 N1=1:11 R11 N1=1:4 R4 N1=1:20 R20 N1=1:13 R13 N1=1:6 R6 N1=1:15 R15 N1=1:8 R8 N1=1:1 R1 N1=1:17 R17 N1=1:10 R10 N1=1:3 R3 N1=1:19 R19 N1=1:12 R12 N1=1:5 R5 N1=1:14 R14 N1=1:7 R7 R16 N-1=0:16] F[F-:116 R16 N1=1:9 R9 N1=1:2 R2 N1=1:18 R18 N1=1:11 R11 N1=1:4 R4 N1=1:20 R20 N1=1:13 R13 N1=1:6 R6 N1=1:15 R15 N1=1:8 R8 N1=1:1 R1 N1=1:17 R17 N1=1:10 R10 N1=1:3 R3 N1=1:19 R19 N1=1:12 R12 N1=1:5 R5 N1=1:14 R14 N1=1:7 R7] OK[R16] result=LookupOK after[] sel{1~Doc: S1, Line No.: 16} get{1/S1/16} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP3R')]
    procedure R4_SAP3R_F_Z_CA_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP3R(20, 'F,CA'));
        Observer.Expect('cell', 'open[F=><:116 R16 N1=1:9 R9 N1=1:2 R2 N1=1:18 R18 N1=1:11 R11 N1=1:4 R4 N1=1:20 R20 N1=1:13 R13 N1=1:6 R6 N1=1:15 R15 N1=1:8 R8 N1=1:1 R1 N1=1:17 R17 N1=1:10 R10 N1=1:3 R3 N1=1:19 R19 N1=1:12 R12 N1=1:5 R5 N1=1:14 R14 N1=1:7 R7 R16 N-1=0:16] F[F-:116 R16 N1=1:9 R9 N1=1:2 R2 N1=1:18 R18 N1=1:11 R11 N1=1:4 R4 N1=1:20 R20 N1=1:13 R13 N1=1:6 R6 N1=1:15 R15 N1=1:8 R8 N1=1:1 R1 N1=1:17 R17 N1=1:10 R10 N1=1:3 R3 N1=1:19 R19 N1=1:12 R12 N1=1:5 R5 N1=1:14 R14 N1=1:7 R7] CA[R16 R16 F=:116 R16] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 16} get{1/S1/16} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP3R')]
    procedure R4_SAP3R_F_HACT_CA_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP3R(20, 'F,HACT,CA'));
        Observer.Expect('cell', 'open[F=><:116 R16 N1=1:9 R9 N1=1:2 R2 N1=1:18 R18 N1=1:11 R11 N1=1:4 R4 N1=1:20 R20 N1=1:13 R13 N1=1:6 R6 N1=1:15 R15 N1=1:8 R8 N1=1:1 R1 N1=1:17 R17 N1=1:10 R10 N1=1:3 R3 N1=1:19 R19 N1=1:12 R12 N1=1:5 R5 N1=1:14 R14 N1=1:7 R7 R16 N-1=0:16] F[F-:116 R16 N1=1:9 R9 N1=1:2 R2 N1=1:18 R18 N1=1:11 R11 N1=1:4 R4 N1=1:20 R20 N1=1:13 R13 N1=1:6 R6 N1=1:15 R15 N1=1:8 R8 N1=1:1 R1 N1=1:17 R17 N1=1:10 R10 N1=1:3 R3 N1=1:19 R19 N1=1:12 R12 N1=1:5 R5 N1=1:14 R14 N1=1:7 R7] HACT[R16 hAct R16 F=>:116 R16 N1=1:9 R9 N1=1:2 R2 N1=1:18 R18 N1=1:11 R11 N1=1:4 R4 N1=1:20 R20 N1=1:13 R13 N1=1:6 R6 N1=1:15 R15 N1=1:8 R8 N1=1:1 R1 N1=1:17 R17 N1=1:10 R10 N1=1:3 R3 N1=1:19 R19 N1=1:12 R12 N1=1:5 R5 N1=1:14 R14 N1=1:7 R7 R16 N-1=0:16] CA[R16 F=:116 R16] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 16} get{1/S1/16} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP3R')]
    procedure R4_SAP3R_F_PACT_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP3R(20, 'F,PACT,OK'));
        Observer.Expect('cell', 'open[F=><:116 R16 N1=1:9 R9 N1=1:2 R2 N1=1:18 R18 N1=1:11 R11 N1=1:4 R4 N1=1:20 R20 N1=1:13 R13 N1=1:6 R6 N1=1:15 R15 N1=1:8 R8 N1=1:1 R1 N1=1:17 R17 N1=1:10 R10 N1=1:3 R3 N1=1:19 R19 N1=1:12 R12 N1=1:5 R5 N1=1:14 R14 N1=1:7 R7 R16 N-1=0:16] F[F-:116 R16 N1=1:9 R9 N1=1:2 R2 N1=1:18 R18 N1=1:11 R11 N1=1:4 R4 N1=1:20 R20 N1=1:13 R13 N1=1:6 R6 N1=1:15 R15 N1=1:8 R8 N1=1:1 R1 N1=1:17 R17 N1=1:10 R10 N1=1:3 R3 N1=1:19 R19 N1=1:12 R12 N1=1:5 R5 N1=1:14 R14 N1=1:7 R7] PACT[R16 R16 pAct R16 R16 F=>:116 R16 N1=1:9 R9 N1=1:2 R2 N1=1:18 R18 N1=1:11 R11 N1=1:4 R4 N1=1:20 R20 N1=1:13 R13 N1=1:6 R6 N1=1:15 R15 N1=1:8 R8 N1=1:1 R1 N1=1:17 R17 N1=1:10 R10 N1=1:3 R3 N1=1:19 R19 N1=1:12 R12 N1=1:5 R5 N1=1:14 R14 N1=1:7 R7 R16 N-1=0:16] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 16} get{1/S1/16} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP3R')]
    procedure R4_SAP3R_F_HACT_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP3R(20, 'F,HACT,OK'));
        Observer.Expect('cell', 'open[F=><:116 R16 N1=1:9 R9 N1=1:2 R2 N1=1:18 R18 N1=1:11 R11 N1=1:4 R4 N1=1:20 R20 N1=1:13 R13 N1=1:6 R6 N1=1:15 R15 N1=1:8 R8 N1=1:1 R1 N1=1:17 R17 N1=1:10 R10 N1=1:3 R3 N1=1:19 R19 N1=1:12 R12 N1=1:5 R5 N1=1:14 R14 N1=1:7 R7 R16 N-1=0:16] F[F-:116 R16 N1=1:9 R9 N1=1:2 R2 N1=1:18 R18 N1=1:11 R11 N1=1:4 R4 N1=1:20 R20 N1=1:13 R13 N1=1:6 R6 N1=1:15 R15 N1=1:8 R8 N1=1:1 R1 N1=1:17 R17 N1=1:10 R10 N1=1:3 R3 N1=1:19 R19 N1=1:12 R12 N1=1:5 R5 N1=1:14 R14 N1=1:7 R7] HACT[R16 hAct R16 F=>:116 R16 N1=1:9 R9 N1=1:2 R2 N1=1:18 R18 N1=1:11 R11 N1=1:4 R4 N1=1:20 R20 N1=1:13 R13 N1=1:6 R6 N1=1:15 R15 N1=1:8 R8 N1=1:1 R1 N1=1:17 R17 N1=1:10 R10 N1=1:3 R3 N1=1:19 R19 N1=1:12 R12 N1=1:5 R5 N1=1:14 R14 N1=1:7 R7 R16 N-1=0:16] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 16} get{1/S1/16} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP3R')]
    procedure R4_SAP3R_F_PACT_CA_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP3R(20, 'F,PACT,CA'));
        Observer.Expect('cell', 'open[F=><:116 R16 N1=1:9 R9 N1=1:2 R2 N1=1:18 R18 N1=1:11 R11 N1=1:4 R4 N1=1:20 R20 N1=1:13 R13 N1=1:6 R6 N1=1:15 R15 N1=1:8 R8 N1=1:1 R1 N1=1:17 R17 N1=1:10 R10 N1=1:3 R3 N1=1:19 R19 N1=1:12 R12 N1=1:5 R5 N1=1:14 R14 N1=1:7 R7 R16 N-1=0:16] F[F-:116 R16 N1=1:9 R9 N1=1:2 R2 N1=1:18 R18 N1=1:11 R11 N1=1:4 R4 N1=1:20 R20 N1=1:13 R13 N1=1:6 R6 N1=1:15 R15 N1=1:8 R8 N1=1:1 R1 N1=1:17 R17 N1=1:10 R10 N1=1:3 R3 N1=1:19 R19 N1=1:12 R12 N1=1:5 R5 N1=1:14 R14 N1=1:7 R7] PACT[R16 R16 pAct R16 R16 F=>:116 R16 N1=1:9 R9 N1=1:2 R2 N1=1:18 R18 N1=1:11 R11 N1=1:4 R4 N1=1:20 R20 N1=1:13 R13 N1=1:6 R6 N1=1:15 R15 N1=1:8 R8 N1=1:1 R1 N1=1:17 R17 N1=1:10 R10 N1=1:3 R3 N1=1:19 R19 N1=1:12 R12 N1=1:5 R5 N1=1:14 R14 N1=1:7 R7 R16 N-1=0:16] CA[R16 F=:116 R16] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 16} get{1/S1/16} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP3R')]
    procedure R4_SAP3R_F_FIRST_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP3R(3, 'F,FIRST,CA'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=1:1 R1 N1=1:3 R3 N1=0:3 R2 N-1=0:2] F[F-:12 R2 N1=1:1 R1 N1=1:3 R3 N1=0:3] FIRST=1[] CA[R2 R2 F=:12 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP3R')]
    procedure R4_SAP3R_F_NEXT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP3R(3, 'F,NEXT,CA'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=1:1 R1 N1=1:3 R3 N1=0:3 R2 N-1=0:2] F[F-:12 R2 N1=1:1 R1 N1=1:3 R3 N1=0:3] NEXT=1[] CA[R1 R1 F=:11 R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP3R')]
    procedure R4_SAP3R_F_PREV_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP3R(3, 'F,PREV,CA'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=1:1 R1 N1=1:3 R3 N1=0:3 R2 N-1=0:2] F[F-:12 R2 N1=1:1 R1 N1=1:3 R3 N1=0:3] PREV=0[] CA[R2 R2 F=:12 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP3R')]
    procedure R4_SAP3R_F_LAST_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP3R(3, 'F,LAST,CA'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=1:1 R1 N1=1:3 R3 N1=0:3 R2 N-1=0:2] F[F-:12 R2 N1=1:1 R1 N1=1:3 R3 N1=0:3] LAST=1[] CA[R3 F=:13 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP3R')]
    procedure R4_SAP3R_F_M_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP3R(3, 'F,M,CA'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=1:1 R1 N1=1:3 R3 N1=0:3 R2 N-1=0:2] F[F-:12 R2 N1=1:1 R1 N1=1:3 R3 N1=0:3] M[hVal] CA[R2 R2 F=:12 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP3R')]
    procedure R4_SAP3R_F_SFLD_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP3R(3, 'F,SFLD,CA'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=1:1 R1 N1=1:3 R3 N1=0:3 R2 N-1=0:2] F[F-:12 R2 N1=1:1 R1 N1=1:3 R3 N1=0:3] SFLD[] CA[R2 R2 F=:12 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/5/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP3R')]
    procedure R4_SAP3R_F_LAST_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP3R(20, 'F,LAST,OK'));
        Observer.Expect('cell', 'open[F=><:116 R16 N1=1:9 R9 N1=1:2 R2 N1=1:18 R18 N1=1:11 R11 N1=1:4 R4 N1=1:20 R20 N1=1:13 R13 N1=1:6 R6 N1=1:15 R15 N1=1:8 R8 N1=1:1 R1 N1=1:17 R17 N1=1:10 R10 N1=1:3 R3 N1=1:19 R19 N1=1:12 R12 N1=1:5 R5 N1=1:14 R14 N1=1:7 R7 R16 N-1=0:16] F[F-:116 R16 N1=1:9 R9 N1=1:2 R2 N1=1:18 R18 N1=1:11 R11 N1=1:4 R4 N1=1:20 R20 N1=1:13 R13 N1=1:6 R6 N1=1:15 R15 N1=1:8 R8 N1=1:1 R1 N1=1:17 R17 N1=1:10 R10 N1=1:3 R3 N1=1:19 R19 N1=1:12 R12 N1=1:5 R5 N1=1:14 R14 N1=1:7 R7] LAST=1[R16 R7 N1=0:7] OK[R7] result=LookupOK after[] sel{1~Doc: S1, Line No.: 7} get{1/S1/7} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP3E')]
    procedure R4_SAP3E_F_LAST_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP3E(3, 'F,LAST,CA'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=1:1 R1 N1=1:3 R3 N1=0:3 R2 N-1=0:2] F[F-:12 R2 N1=1:1 R1 N1=1:3 R3 N1=0:3] LAST=1[] CA[R3 R3 F=:13 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP3E')]
    procedure R4_SAP3E_F_PSET_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP3E(3, 'F,PSET,CA'));
        Observer.Expect('cell', 'open[F=><:12 R2 N1=1:1 R1 N1=1:3 R3 N1=0:3 R2 N-1=0:2] F[F-:12 R2 N1=1:1 R1 N1=1:3 R3 N1=0:3] PSET[] CA[R2 R2 F=:12 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP1R')]
    procedure R4_SAP1R_F_Z_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP1R(1, 'F,OK'));
        Observer.Expect('cell', 'open[R1] F[R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP1R')]
    procedure R4_SAP1R_F_Z_CA_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP1R(1, 'F,CA'));
        Observer.Expect('cell', 'open[R1] F[R1] CA[R1 R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP1R')]
    procedure R4_SAP1R_F_HACT_CA_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP1R(1, 'F,HACT,CA'));
        Observer.Expect('cell', 'open[R1] F[R1] HACT[hAct R1 R1] CA[R1 R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP1R')]
    procedure R4_SAP1R_F_PACT_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP1R(1, 'F,PACT,OK'));
        Observer.Expect('cell', 'open[R1] F[R1] PACT[R1 pAct R1 R1 R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP1R')]
    procedure R4_SAP1R_F_Z_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP1R(2, 'F,OK'));
        Observer.Expect('cell', 'open[R2 R1 R2] F[R2 R1] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP1R')]
    procedure R4_SAP1R_F_Z_CA_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP1R(2, 'F,CA'));
        Observer.Expect('cell', 'open[R2 R1 R2] F[R2 R1] CA[R2 R2 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP1R')]
    procedure R4_SAP1R_F_HACT_CA_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP1R(2, 'F,HACT,CA'));
        Observer.Expect('cell', 'open[R2 R1 R2] F[R2 R1] HACT[R2 hAct R2 R2 R1 R2] CA[R2 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP1R')]
    procedure R4_SAP1R_F_PACT_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP1R(2, 'F,PACT,OK'));
        Observer.Expect('cell', 'open[R2 R1 R2] F[R2 R1] PACT[R2 R2 pAct R2 R2 R2 R1 R2] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP1R')]
    procedure R4_SAP1R_F_Z_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP1R(3, 'F,OK'));
        Observer.Expect('cell', 'open[R2 R1 R3 R2] F[R2 R1 R3] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP1R')]
    procedure R4_SAP1R_F_Z_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP1R(3, 'F,CA'));
        Observer.Expect('cell', 'open[R2 R1 R3 R2] F[R2 R1 R3] CA[R2 R2 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP1R')]
    procedure R4_SAP1R_F_HACT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP1R(3, 'F,HACT,CA'));
        Observer.Expect('cell', 'open[R2 R1 R3 R2] F[R2 R1 R3] HACT[R2 hAct R2 R2 R1 R3 R2] CA[R2 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP1R')]
    procedure R4_SAP1R_F_PACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP1R(3, 'F,PACT,OK'));
        Observer.Expect('cell', 'open[R2 R1 R3 R2] F[R2 R1 R3] PACT[R2 R2 pAct R2 R2 R2 R1 R3 R2] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP1R')]
    procedure R4_SAP1R_F_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP1R(3, 'F,HACT,OK'));
        Observer.Expect('cell', 'open[R2 R1 R3 R2] F[R2 R1 R3] HACT[R2 hAct R2 R2 R1 R3 R2] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP1R')]
    procedure R4_SAP1R_F_PACT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP1R(3, 'F,PACT,CA'));
        Observer.Expect('cell', 'open[R2 R1 R3 R2] F[R2 R1 R3] PACT[R2 R2 pAct R2 R2 R2 R1 R3 R2] CA[R2 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP1R')]
    procedure R4_SAP1R_F_Z_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP1R(20, 'F,OK'));
        Observer.Expect('cell', 'open[R16 R9 R2 R18 R11 R4 R20 R13 R6 R15 R8 R1 R17 R10 R3 R19 R12 R5 R14 R7 R16] F[R16 R9 R2 R18 R11 R4 R20 R13 R6 R15 R8 R1 R17 R10 R3 R19 R12 R5 R14 R7] OK[R16] result=LookupOK after[] sel{1~Doc: S1, Line No.: 16} get{1/S1/16} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP1R')]
    procedure R4_SAP1R_F_Z_CA_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP1R(20, 'F,CA'));
        Observer.Expect('cell', 'open[R16 R9 R2 R18 R11 R4 R20 R13 R6 R15 R8 R1 R17 R10 R3 R19 R12 R5 R14 R7 R16] F[R16 R9 R2 R18 R11 R4 R20 R13 R6 R15 R8 R1 R17 R10 R3 R19 R12 R5 R14 R7] CA[R16 R16 R16] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 16} get{1/S1/16} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP1R')]
    procedure R4_SAP1R_F_HACT_CA_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP1R(20, 'F,HACT,CA'));
        Observer.Expect('cell', 'open[R16 R9 R2 R18 R11 R4 R20 R13 R6 R15 R8 R1 R17 R10 R3 R19 R12 R5 R14 R7 R16] F[R16 R9 R2 R18 R11 R4 R20 R13 R6 R15 R8 R1 R17 R10 R3 R19 R12 R5 R14 R7] HACT[R16 hAct R16 R16 R9 R2 R18 R11 R4 R20 R13 R6 R15 R8 R1 R17 R10 R3 R19 R12 R5 R14 R7 R16] CA[R16 R16] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 16} get{1/S1/16} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP1R')]
    procedure R4_SAP1R_F_PACT_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP1R(20, 'F,PACT,OK'));
        Observer.Expect('cell', 'open[R16 R9 R2 R18 R11 R4 R20 R13 R6 R15 R8 R1 R17 R10 R3 R19 R12 R5 R14 R7 R16] F[R16 R9 R2 R18 R11 R4 R20 R13 R6 R15 R8 R1 R17 R10 R3 R19 R12 R5 R14 R7] PACT[R16 R16 pAct R16 R16 R16 R9 R2 R18 R11 R4 R20 R13 R6 R15 R8 R1 R17 R10 R3 R19 R12 R5 R14 R7 R16] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 16} get{1/S1/16} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP1R')]
    procedure R4_SAP1R_F_HACT_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP1R(20, 'F,HACT,OK'));
        Observer.Expect('cell', 'open[R16 R9 R2 R18 R11 R4 R20 R13 R6 R15 R8 R1 R17 R10 R3 R19 R12 R5 R14 R7 R16] F[R16 R9 R2 R18 R11 R4 R20 R13 R6 R15 R8 R1 R17 R10 R3 R19 R12 R5 R14 R7] HACT[R16 hAct R16 R16 R9 R2 R18 R11 R4 R20 R13 R6 R15 R8 R1 R17 R10 R3 R19 R12 R5 R14 R7 R16] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 16} get{1/S1/16} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP1R')]
    procedure R4_SAP1R_F_PACT_CA_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP1R(20, 'F,PACT,CA'));
        Observer.Expect('cell', 'open[R16 R9 R2 R18 R11 R4 R20 R13 R6 R15 R8 R1 R17 R10 R3 R19 R12 R5 R14 R7 R16] F[R16 R9 R2 R18 R11 R4 R20 R13 R6 R15 R8 R1 R17 R10 R3 R19 R12 R5 R14 R7] PACT[R16 R16 pAct R16 R16 R16 R9 R2 R18 R11 R4 R20 R13 R6 R15 R8 R1 R17 R10 R3 R19 R12 R5 R14 R7 R16] CA[R16 R16] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 16} get{1/S1/16} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP1R')]
    procedure R4_SAP1R_F_FIRST_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP1R(3, 'F,FIRST,CA'));
        Observer.Expect('cell', 'open[R2 R1 R3 R2] F[R2 R1 R3] FIRST=1[] CA[R2 R2 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP1R')]
    procedure R4_SAP1R_F_NEXT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP1R(3, 'F,NEXT,CA'));
        Observer.Expect('cell', 'open[R2 R1 R3 R2] F[R2 R1 R3] NEXT=1[] CA[R1 R1 R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP1R')]
    procedure R4_SAP1R_F_PREV_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP1R(3, 'F,PREV,CA'));
        Observer.Expect('cell', 'open[R2 R1 R3 R2] F[R2 R1 R3] PREV=0[] CA[R2 R2 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP1R')]
    procedure R4_SAP1R_F_LAST_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP1R(3, 'F,LAST,CA'));
        Observer.Expect('cell', 'open[R2 R1 R3 R2] F[R2 R1 R3] LAST=1[] CA[R3 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP1R')]
    procedure R4_SAP1R_F_M_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP1R(3, 'F,M,CA'));
        Observer.Expect('cell', 'open[R2 R1 R3 R2] F[R2 R1 R3] M[hVal] CA[R2 R2 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP1R')]
    procedure R4_SAP1R_F_SFLD_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP1R(3, 'F,SFLD,CA'));
        Observer.Expect('cell', 'open[R2 R1 R3 R2] F[R2 R1 R3] SFLD[] CA[R2 R2 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/5/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP1R')]
    procedure R4_SAP1R_F_LAST_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP1R(20, 'F,LAST,OK'));
        Observer.Expect('cell', 'open[R16 R9 R2 R18 R11 R4 R20 R13 R6 R15 R8 R1 R17 R10 R3 R19 R12 R5 R14 R7 R16] F[R16 R9 R2 R18 R11 R4 R20 R13 R6 R15 R8 R1 R17 R10 R3 R19 R12 R5 R14 R7] LAST=1[] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 7} get{1/S1/7} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP1E')]
    procedure R4_SAP1E_F_LAST_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP1E(3, 'F,LAST,CA'));
        Observer.Expect('cell', 'open[R2 R1 R3 R2] F[R2 R1 R3] LAST=1[] CA[R3 R3 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP1E')]
    procedure R4_SAP1E_F_PSET_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP1E(3, 'F,PSET,CA'));
        Observer.Expect('cell', 'open[R2 R1 R3 R2] F[R2 R1 R3] PSET[] CA[R2 R2 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerSAP1E')]
    procedure R4_SAP1E_F_LAST_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunSAP1E(20, 'F,LAST,OK'));
        Observer.Expect('cell', 'open[R16 R9 R2 R18 R11 R4 R20 R13 R6 R15 R8 R1 R17 R10 R3 R19 R12 R5 R14 R7 R16] F[R16 R9 R2 R18 R11 R4 R20 R13 R6 R15 R8 R1 R17 R10 R3 R19 R12 R5 R14 R7] LAST=1[] OK[R7] result=LookupOK after[] sel{1~Doc: S1, Line No.: 7} get{1/S1/7} sellog[] saved=1/0/0');
        Observer.Verify();
    end;
}
