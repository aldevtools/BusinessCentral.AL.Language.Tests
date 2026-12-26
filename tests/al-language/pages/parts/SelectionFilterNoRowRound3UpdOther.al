// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-setselectionfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), SH Trace (53001); tables of SelectionFilterNoRowRound3Steps.al and the LT R3N pages; the parts U of SelectionFilterNoRowRound3UpdHost.al
// Probe (al-runner 12054, 12055): a ListPlus lookup page with a linked part, filtered by the test (F). CurrPage.Update called by a second part that no filter touched (M2, M3, HUPD, PUPD).
//   A cell is one string: every step[log of the triggers it ran], then the result, sel{Count~GetFilters}, get{Cust/Doc/Line}
//   and saved=link/host Note/line with Note 7. F:trigger names: F/N = OnFindRecord/OnNextRecord, R = OnAfterGetRecord, 2 = second part.
//   Kinds: P3 = OnFindRecord, OnNextRecord and OnAfterGetRecord, P1 = OnAfterGetRecord alone; R = read-only, E = editable.
//   The name of a test says the kind, the steps and the row count. Measured twice on BC 28.5 with equal results.
// BC versions: 27-29

// local object: the linked part; its Editable and triggers are what is measured
page 76045 "LT R3N P3R U2"
{
    PageType = ListPart;
    SourceTable = "LT R3N Line";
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
            action(PartUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('2pUpd');
                    CurrPage.Update(false);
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

    procedure Upd(Save: Boolean)
    begin
        CurrPage.Update(Save);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R3N Line";
    begin
        CurrPage.SetSelectionFilter(Sel);
        exit(Format(Sel.Count()) + '~' + Sel.GetFilters());
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the linked part; its Editable and triggers are what is measured
page 76046 "LT R3N P3E U2"
{
    PageType = ListPart;
    SourceTable = "LT R3N Line";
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
            action(PartUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('2pUpd');
                    CurrPage.Update(false);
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

    procedure Upd(Save: Boolean)
    begin
        CurrPage.Update(Save);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R3N Line";
    begin
        CurrPage.SetSelectionFilter(Sel);
        exit(Format(Sel.Count()) + '~' + Sel.GetFilters());
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the linked part; its Editable and triggers are what is measured
page 76047 "LT R3N P1R U2"
{
    PageType = ListPart;
    SourceTable = "LT R3N Line";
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
            action(PartUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('2pUpd');
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('2R' + Format(Rec."Line No."));
    end;

    procedure Upd(Save: Boolean)
    begin
        CurrPage.Update(Save);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R3N Line";
    begin
        CurrPage.SetSelectionFilter(Sel);
        exit(Format(Sel.Count()) + '~' + Sel.GetFilters());
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the linked part; its Editable and triggers are what is measured
page 76048 "LT R3N P1E U2"
{
    PageType = ListPart;
    SourceTable = "LT R3N Line";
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
            action(PartUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('2pUpd');
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('2R' + Format(Rec."Line No."));
    end;

    procedure Upd(Save: Boolean)
    begin
        CurrPage.Update(Save);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R3N Line";
    begin
        CurrPage.SetSelectionFilter(Sel);
        exit(Format(Sel.Count()) + '~' + Sel.GetFilters());
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host; its part and its calls of CurrPage.Update are what is measured
page 76049 "LT R3N UOP3R H"
{
    PageType = ListPlus;
    SourceTable = "LT R3N Head";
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
                            CurrPage.Lines2.Page.Upd(false);
                        if Menu = 3 then
                            CurrPage.Lines2.Page.Upd(true);
                    end;
                }
                field(Fld; Rec.Note) { ApplicationArea = All; }
                field(LinkFld; Rec."Link No.") { ApplicationArea = All; }
            }
            part(Lines; "LT R3N P3R U")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R3N P3R U2")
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
            action(HostUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('hUpd');
                    CurrPage.Lines2.Page.Upd(false);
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
        Line: Record "LT R3N Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
}

// local object: the lookup host; its part and its calls of CurrPage.Update are what is measured
page 76181 "LT R3N UOP3E H"
{
    PageType = ListPlus;
    SourceTable = "LT R3N Head";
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
                            CurrPage.Lines2.Page.Upd(false);
                        if Menu = 3 then
                            CurrPage.Lines2.Page.Upd(true);
                    end;
                }
                field(Fld; Rec.Note) { ApplicationArea = All; }
                field(LinkFld; Rec."Link No.") { ApplicationArea = All; }
            }
            part(Lines; "LT R3N P3E U")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R3N P3E U2")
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
            action(HostUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('hUpd');
                    CurrPage.Lines2.Page.Upd(false);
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
        Line: Record "LT R3N Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
}

// local object: the lookup host; its part and its calls of CurrPage.Update are what is measured
page 76194 "LT R3N UOP1R H"
{
    PageType = ListPlus;
    SourceTable = "LT R3N Head";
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
                            CurrPage.Lines2.Page.Upd(false);
                        if Menu = 3 then
                            CurrPage.Lines2.Page.Upd(true);
                    end;
                }
                field(Fld; Rec.Note) { ApplicationArea = All; }
                field(LinkFld; Rec."Link No.") { ApplicationArea = All; }
            }
            part(Lines; "LT R3N P1R U")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R3N P1R U2")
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
            action(HostUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('hUpd');
                    CurrPage.Lines2.Page.Upd(false);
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
        Line: Record "LT R3N Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
}

// local object: the lookup host; its part and its calls of CurrPage.Update are what is measured
page 76557 "LT R3N UOP1E H"
{
    PageType = ListPlus;
    SourceTable = "LT R3N Head";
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
                            CurrPage.Lines2.Page.Upd(false);
                        if Menu = 3 then
                            CurrPage.Lines2.Page.Upd(true);
                    end;
                }
                field(Fld; Rec.Note) { ApplicationArea = All; }
                field(LinkFld; Rec."Link No.") { ApplicationArea = All; }
            }
            part(Lines; "LT R3N P1E U")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R3N P1E U2")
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
            action(HostUpd)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Add('hUpd');
                    CurrPage.Lines2.Page.Upd(false);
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
        Line: Record "LT R3N Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
}

// local object: the driver of the cells of this topic
codeunit 76011 "LT R3N UpdOther Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;
        RowCount: Integer;

    [ModalPageHandler]
    procedure ModalHandlerP3R(var Host: TestPage "LT R3N UOP3R H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlayP3R(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlayP3R(var Host: TestPage "LT R3N UOP3R H"; Step: Text; var Res: Text)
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
                if not TrySetP3R(Host) then
                    Res := '!' + GetLastErrorText();
            'ERR':
                Error('boom');
            'OK':
                Host.OK().Invoke();
            'CA':
                Host.Cancel().Invoke();
            'HUPD':
                Host.HostUpd.Invoke();
            'PUPD':
                Host.Lines.PartUpd.Invoke();
        end;
    end;

    [TryFunction]
    local procedure TrySetP3R(var Host: TestPage "LT R3N UOP3R H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalP3R(var Host: Page "LT R3N UOP3R H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelP3R(var Host: Page "LT R3N UOP3R H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetP3R(var Host: Page "LT R3N UOP3R H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunP3R(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R3N Data";
        Row: Record "LT R3N Head";
        Host: Page "LT R3N UOP3R H";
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
            if TryRunModalP3R(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelP3R(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetP3R(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandlerP3E(var Host: TestPage "LT R3N UOP3E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlayP3E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlayP3E(var Host: TestPage "LT R3N UOP3E H"; Step: Text; var Res: Text)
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
            'ERR':
                Error('boom');
            'OK':
                Host.OK().Invoke();
            'CA':
                Host.Cancel().Invoke();
            'HUPD':
                Host.HostUpd.Invoke();
            'PUPD':
                Host.Lines.PartUpd.Invoke();
        end;
    end;

    [TryFunction]
    local procedure TrySetP3E(var Host: TestPage "LT R3N UOP3E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalP3E(var Host: Page "LT R3N UOP3E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelP3E(var Host: Page "LT R3N UOP3E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetP3E(var Host: Page "LT R3N UOP3E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunP3E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R3N Data";
        Row: Record "LT R3N Head";
        Host: Page "LT R3N UOP3E H";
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
            if TryRunModalP3E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelP3E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetP3E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandlerP1R(var Host: TestPage "LT R3N UOP1R H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlayP1R(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlayP1R(var Host: TestPage "LT R3N UOP1R H"; Step: Text; var Res: Text)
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
                if not TrySetP1R(Host) then
                    Res := '!' + GetLastErrorText();
            'ERR':
                Error('boom');
            'OK':
                Host.OK().Invoke();
            'CA':
                Host.Cancel().Invoke();
            'HUPD':
                Host.HostUpd.Invoke();
            'PUPD':
                Host.Lines.PartUpd.Invoke();
        end;
    end;

    [TryFunction]
    local procedure TrySetP1R(var Host: TestPage "LT R3N UOP1R H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalP1R(var Host: Page "LT R3N UOP1R H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelP1R(var Host: Page "LT R3N UOP1R H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetP1R(var Host: Page "LT R3N UOP1R H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunP1R(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R3N Data";
        Row: Record "LT R3N Head";
        Host: Page "LT R3N UOP1R H";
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
            if TryRunModalP1R(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelP1R(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetP1R(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandlerP1E(var Host: TestPage "LT R3N UOP1E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlayP1E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlayP1E(var Host: TestPage "LT R3N UOP1E H"; Step: Text; var Res: Text)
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
            'ERR':
                Error('boom');
            'OK':
                Host.OK().Invoke();
            'CA':
                Host.Cancel().Invoke();
            'HUPD':
                Host.HostUpd.Invoke();
            'PUPD':
                Host.Lines.PartUpd.Invoke();
        end;
    end;

    [TryFunction]
    local procedure TrySetP1E(var Host: TestPage "LT R3N UOP1E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalP1E(var Host: Page "LT R3N UOP1E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelP1E(var Host: Page "LT R3N UOP1E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetP1E(var Host: Page "LT R3N UOP1E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunP1E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R3N Data";
        Row: Record "LT R3N Head";
        Host: Page "LT R3N UOP1E H";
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
            if TryRunModalP1E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelP1E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetP1E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_M2_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(1, 'F,M2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] F[F-:11 R1 N1=0:1] M2[hVal 2F=>:11 2R1 2N1=0:1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_M2_CA_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(1, 'F,M2,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] F[F-:11 R1 N1=0:1] M2[hVal 2F=>:11 2R1 2N1=0:1 2N-1=0:1] CA[F=:11 R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_M2_FIRST_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(1, 'F,M2,FIRST,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] F[F-:11 R1 N1=0:1] M2[hVal 2F=>:11 2R1 2N1=0:1 2N-1=0:1] FIRST=1[] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_M2_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(2, 'F,M2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=0:2 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=0:2] M2[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=0:2 2R1 2N-1=0:1] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_M2_CA_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(2, 'F,M2,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=0:2 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=0:2] M2[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=0:2 2R1 2N-1=0:1] CA[R1 F=:11 R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_M2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,M2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] M2[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_M2_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,M2,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] M2[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] CA[R1 F=:11 R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_M2_V_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,M2,V,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] M2[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] V=1[] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_M2_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,M2,HACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] M2[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] HACT[R1 hAct F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_M2_FIRST_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,M2,FIRST,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] M2[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] FIRST=1[] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_M2_NEXT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,M2,NEXT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] M2[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] NEXT=1[] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_M2_NEXT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,M2,NEXT,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] M2[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] NEXT=1[] CA[R2 F=:12 R2 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_M2_F_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'M2,F,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] M2[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_NEXT_M2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,NEXT,M2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] NEXT=1[] M2[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_M3_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(1, 'F,M3,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] F[F-:11 R1 N1=0:1] M3[hVal 2F=>:11 2R1 2N1=0:1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_M3_CA_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(1, 'F,M3,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] F[F-:11 R1 N1=0:1] M3[hVal 2F=>:11 2R1 2N1=0:1 2N-1=0:1] CA[F=:11 R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_M3_FIRST_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(1, 'F,M3,FIRST,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] F[F-:11 R1 N1=0:1] M3[hVal 2F=>:11 2R1 2N1=0:1 2N-1=0:1] FIRST=1[] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_M3_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(2, 'F,M3,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=0:2 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=0:2] M3[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=0:2 2R1 2N-1=0:1] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_M3_CA_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(2, 'F,M3,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=0:2 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=0:2] M3[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=0:2 2R1 2N-1=0:1] CA[R1 F=:11 R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_M3_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,M3,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] M3[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_M3_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,M3,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] M3[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] CA[R1 F=:11 R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_M3_V_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,M3,V,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] M3[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] V=1[] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_M3_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,M3,HACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] M3[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] HACT[R1 hAct F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_M3_FIRST_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,M3,FIRST,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] M3[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] FIRST=1[] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_M3_NEXT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,M3,NEXT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] M3[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] NEXT=1[] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_M3_NEXT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,M3,NEXT,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] M3[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] NEXT=1[] CA[R2 F=:12 R2 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_M3_F_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'M3,F,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] M3[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_NEXT_M3_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,NEXT,M3,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] NEXT=1[] M3[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_HUPD_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,HUPD,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] HUPD[R1 hUpd 2F=:11 2R1 F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_HUPD_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,HUPD,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] HUPD[R1 hUpd 2F=:11 2R1 F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] CA[F=:11 R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_HUPD_NEXT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,HUPD,NEXT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] HUPD[R1 hUpd 2F=:11 2R1 F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] NEXT=1[] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_PUPD_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,PUPD,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] PUPD[R1 R1 pUpd R1 F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_PUPD_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,PUPD,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] PUPD[R1 R1 pUpd R1 F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] CA[F=:11 R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_PUPD_NEXT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,PUPD,NEXT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] PUPD[R1 R1 pUpd R1 F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] NEXT=1[] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_M2_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(1, 'F,M2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] F[F-:11 R1 N1=0:1] M2[hVal 2F=>:11 2R1 2N1=0:1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_M2_CA_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(1, 'F,M2,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] F[F-:11 R1 N1=0:1] M2[hVal 2F=>:11 2R1 2N1=0:1 2N-1=0:1] CA[F=:11 R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_M2_FIRST_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(1, 'F,M2,FIRST,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] F[F-:11 R1 N1=0:1] M2[hVal 2F=>:11 2R1 2N1=0:1 2N-1=0:1] FIRST=1[] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_M2_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(2, 'F,M2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=0:2 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=0:2] M2[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=0:2 2R1 2N-1=0:1] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_M2_CA_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(2, 'F,M2,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=0:2 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=0:2] M2[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=0:2 2R1 2N-1=0:1] CA[R1 F=:11 R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_M2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,M2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] M2[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_M2_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,M2,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] M2[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] CA[R1 F=:11 R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_M2_V_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,M2,V,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] M2[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] V=1[] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_M2_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,M2,HACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] M2[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] HACT[R1 hAct F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_M2_FIRST_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,M2,FIRST,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] M2[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] FIRST=1[] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_M2_NEXT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,M2,NEXT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] M2[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] NEXT=1[] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_M2_NEXT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,M2,NEXT,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] M2[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] NEXT=1[] CA[R2 F=:12 R2 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_M2_F_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'M2,F,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] M2[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_NEXT_M2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,NEXT,M2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] NEXT=1[] M2[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_M3_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(1, 'F,M3,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] F[F-:11 R1 N1=0:1] M3[hVal 2F=>:11 2R1 2N1=0:1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_M3_CA_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(1, 'F,M3,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] F[F-:11 R1 N1=0:1] M3[hVal 2F=>:11 2R1 2N1=0:1 2N-1=0:1] CA[F=:11 R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_M3_FIRST_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(1, 'F,M3,FIRST,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] F[F-:11 R1 N1=0:1] M3[hVal 2F=>:11 2R1 2N1=0:1 2N-1=0:1] FIRST=1[] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_M3_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(2, 'F,M3,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=0:2 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=0:2] M3[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=0:2 2R1 2N-1=0:1] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_M3_CA_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(2, 'F,M3,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=0:2 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=0:2] M3[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=0:2 2R1 2N-1=0:1] CA[R1 F=:11 R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_M3_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,M3,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] M3[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_M3_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,M3,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] M3[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] CA[R1 F=:11 R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_M3_V_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,M3,V,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] M3[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] V=1[] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_M3_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,M3,HACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] M3[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] HACT[R1 hAct F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_M3_FIRST_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,M3,FIRST,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] M3[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] FIRST=1[] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_M3_NEXT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,M3,NEXT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] M3[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] NEXT=1[] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_M3_NEXT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,M3,NEXT,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] M3[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] NEXT=1[] CA[R2 F=:12 R2 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_M3_F_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'M3,F,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] M3[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_NEXT_M3_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,NEXT,M3,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] NEXT=1[] M3[hVal 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_HUPD_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,HUPD,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] HUPD[R1 hUpd 2F=:11 2R1 F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_HUPD_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,HUPD,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] HUPD[R1 hUpd 2F=:11 2R1 F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] CA[F=:11 R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_HUPD_NEXT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,HUPD,NEXT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] HUPD[R1 hUpd 2F=:11 2R1 F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] NEXT=1[] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_PUPD_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,PUPD,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] PUPD[R1 R1 pUpd R1 F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_PUPD_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,PUPD,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] PUPD[R1 R1 pUpd R1 F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] CA[F=:11 R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_PUPD_NEXT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,PUPD,NEXT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] PUPD[R1 R1 pUpd R1 F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] NEXT=1[] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_M2_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(1, 'F,M2,OK'));
        Observer.Expect('cell', 'open[R1 2R1] F[R1] M2[hVal 2R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_M2_CA_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(1, 'F,M2,CA'));
        Observer.Expect('cell', 'open[R1 2R1] F[R1] M2[hVal 2R1] CA[R1 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_M2_FIRST_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(1, 'F,M2,FIRST,OK'));
        Observer.Expect('cell', 'open[R1 2R1] F[R1] M2[hVal 2R1] FIRST=1[] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_M2_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(2, 'F,M2,OK'));
        Observer.Expect('cell', 'open[R1 R2 R1 2R1 2R2 2R1] F[R1 R2] M2[hVal 2R1 2R2 2R1] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_M2_CA_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(2, 'F,M2,CA'));
        Observer.Expect('cell', 'open[R1 R2 R1 2R1 2R2 2R1] F[R1 R2] M2[hVal 2R1 2R2 2R1] CA[R1 R1 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_M2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,M2,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] M2[hVal 2R1 2R2 2R3 2R1] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_M2_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,M2,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] M2[hVal 2R1 2R2 2R3 2R1] CA[R1 R1 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_M2_V_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,M2,V,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] M2[hVal 2R1 2R2 2R3 2R1] V=1[] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_M2_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,M2,HACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] M2[hVal 2R1 2R2 2R3 2R1] HACT[R1 hAct R1 R2 R3 R1 2R1 2R2 2R3 2R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_M2_FIRST_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,M2,FIRST,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] M2[hVal 2R1 2R2 2R3 2R1] FIRST=1[] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_M2_NEXT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,M2,NEXT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] M2[hVal 2R1 2R2 2R3 2R1] NEXT=1[] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_M2_NEXT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,M2,NEXT,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] M2[hVal 2R1 2R2 2R3 2R1] NEXT=1[] CA[R2 R2 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_M2_F_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'M2,F,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] M2[hVal 2R1 2R2 2R3 2R1] F[R1 R2 R3] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_NEXT_M2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,NEXT,M2,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] NEXT=1[] M2[hVal 2R1 2R2 2R3 2R1] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_M3_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(1, 'F,M3,OK'));
        Observer.Expect('cell', 'open[R1 2R1] F[R1] M3[hVal 2R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_M3_CA_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(1, 'F,M3,CA'));
        Observer.Expect('cell', 'open[R1 2R1] F[R1] M3[hVal 2R1] CA[R1 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_M3_FIRST_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(1, 'F,M3,FIRST,OK'));
        Observer.Expect('cell', 'open[R1 2R1] F[R1] M3[hVal 2R1] FIRST=1[] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_M3_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(2, 'F,M3,OK'));
        Observer.Expect('cell', 'open[R1 R2 R1 2R1 2R2 2R1] F[R1 R2] M3[hVal 2R1 2R2 2R1] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_M3_CA_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(2, 'F,M3,CA'));
        Observer.Expect('cell', 'open[R1 R2 R1 2R1 2R2 2R1] F[R1 R2] M3[hVal 2R1 2R2 2R1] CA[R1 R1 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_M3_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,M3,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] M3[hVal 2R1 2R2 2R3 2R1] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_M3_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,M3,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] M3[hVal 2R1 2R2 2R3 2R1] CA[R1 R1 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_M3_V_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,M3,V,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] M3[hVal 2R1 2R2 2R3 2R1] V=1[] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_M3_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,M3,HACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] M3[hVal 2R1 2R2 2R3 2R1] HACT[R1 hAct R1 R2 R3 R1 2R1 2R2 2R3 2R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_M3_FIRST_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,M3,FIRST,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] M3[hVal 2R1 2R2 2R3 2R1] FIRST=1[] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_M3_NEXT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,M3,NEXT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] M3[hVal 2R1 2R2 2R3 2R1] NEXT=1[] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_M3_NEXT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,M3,NEXT,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] M3[hVal 2R1 2R2 2R3 2R1] NEXT=1[] CA[R2 R2 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_M3_F_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'M3,F,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] M3[hVal 2R1 2R2 2R3 2R1] F[R1 R2 R3] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_NEXT_M3_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,NEXT,M3,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] NEXT=1[] M3[hVal 2R1 2R2 2R3 2R1] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_HUPD_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,HUPD,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] HUPD[R1 hUpd 2R1 R1 R2 R3 R1 2R1 2R2 2R3 2R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_HUPD_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,HUPD,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] HUPD[R1 hUpd 2R1 R1 R2 R3 R1 2R1 2R2 2R3 2R1] CA[R1 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_HUPD_NEXT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,HUPD,NEXT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] HUPD[R1 hUpd 2R1 R1 R2 R3 R1 2R1 2R2 2R3 2R1] NEXT=1[] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_PUPD_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,PUPD,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] PUPD[R1 R1 pUpd R1 R1 R2 R3 R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_PUPD_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,PUPD,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] PUPD[R1 R1 pUpd R1 R1 R2 R3 R1] CA[R1 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_PUPD_NEXT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,PUPD,NEXT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] PUPD[R1 R1 pUpd R1 R1 R2 R3 R1] NEXT=1[] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_M2_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(1, 'F,M2,OK'));
        Observer.Expect('cell', 'open[R1 2R1] F[R1] M2[hVal 2R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_M2_CA_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(1, 'F,M2,CA'));
        Observer.Expect('cell', 'open[R1 2R1] F[R1] M2[hVal 2R1] CA[R1 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_M2_FIRST_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(1, 'F,M2,FIRST,OK'));
        Observer.Expect('cell', 'open[R1 2R1] F[R1] M2[hVal 2R1] FIRST=1[] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_M2_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(2, 'F,M2,OK'));
        Observer.Expect('cell', 'open[R1 R2 R1 2R1 2R2 2R1] F[R1 R2] M2[hVal 2R1 2R2 2R1] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_M2_CA_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(2, 'F,M2,CA'));
        Observer.Expect('cell', 'open[R1 R2 R1 2R1 2R2 2R1] F[R1 R2] M2[hVal 2R1 2R2 2R1] CA[R1 R1 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_M2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,M2,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] M2[hVal 2R1 2R2 2R3 2R1] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_M2_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,M2,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] M2[hVal 2R1 2R2 2R3 2R1] CA[R1 R1 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_M2_V_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,M2,V,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] M2[hVal 2R1 2R2 2R3 2R1] V=1[] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_M2_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,M2,HACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] M2[hVal 2R1 2R2 2R3 2R1] HACT[R1 hAct R1 R2 R3 R1 2R1 2R2 2R3 2R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_M2_FIRST_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,M2,FIRST,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] M2[hVal 2R1 2R2 2R3 2R1] FIRST=1[] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_M2_NEXT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,M2,NEXT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] M2[hVal 2R1 2R2 2R3 2R1] NEXT=1[] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_M2_NEXT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,M2,NEXT,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] M2[hVal 2R1 2R2 2R3 2R1] NEXT=1[] CA[R2 R2 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_M2_F_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'M2,F,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] M2[hVal 2R1 2R2 2R3 2R1] F[R1 R2 R3] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_NEXT_M2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,NEXT,M2,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] NEXT=1[] M2[hVal 2R1 2R2 2R3 2R1] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_M3_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(1, 'F,M3,OK'));
        Observer.Expect('cell', 'open[R1 2R1] F[R1] M3[hVal 2R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_M3_CA_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(1, 'F,M3,CA'));
        Observer.Expect('cell', 'open[R1 2R1] F[R1] M3[hVal 2R1] CA[R1 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_M3_FIRST_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(1, 'F,M3,FIRST,OK'));
        Observer.Expect('cell', 'open[R1 2R1] F[R1] M3[hVal 2R1] FIRST=1[] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_M3_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(2, 'F,M3,OK'));
        Observer.Expect('cell', 'open[R1 R2 R1 2R1 2R2 2R1] F[R1 R2] M3[hVal 2R1 2R2 2R1] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_M3_CA_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(2, 'F,M3,CA'));
        Observer.Expect('cell', 'open[R1 R2 R1 2R1 2R2 2R1] F[R1 R2] M3[hVal 2R1 2R2 2R1] CA[R1 R1 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_M3_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,M3,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] M3[hVal 2R1 2R2 2R3 2R1] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_M3_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,M3,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] M3[hVal 2R1 2R2 2R3 2R1] CA[R1 R1 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_M3_V_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,M3,V,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] M3[hVal 2R1 2R2 2R3 2R1] V=1[] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_M3_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,M3,HACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] M3[hVal 2R1 2R2 2R3 2R1] HACT[R1 hAct R1 R2 R3 R1 2R1 2R2 2R3 2R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_M3_FIRST_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,M3,FIRST,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] M3[hVal 2R1 2R2 2R3 2R1] FIRST=1[] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_M3_NEXT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,M3,NEXT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] M3[hVal 2R1 2R2 2R3 2R1] NEXT=1[] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_M3_NEXT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,M3,NEXT,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] M3[hVal 2R1 2R2 2R3 2R1] NEXT=1[] CA[R2 R2 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_M3_F_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'M3,F,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] M3[hVal 2R1 2R2 2R3 2R1] F[R1 R2 R3] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_NEXT_M3_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,NEXT,M3,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] NEXT=1[] M3[hVal 2R1 2R2 2R3 2R1] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_HUPD_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,HUPD,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] HUPD[R1 hUpd 2R1 R1 R2 R3 R1 2R1 2R2 2R3 2R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_HUPD_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,HUPD,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] HUPD[R1 hUpd 2R1 R1 R2 R3 R1 2R1 2R2 2R3 2R1] CA[R1 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_HUPD_NEXT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,HUPD,NEXT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] HUPD[R1 hUpd 2R1 R1 R2 R3 R1 2R1 2R2 2R3 2R1] NEXT=1[] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_PUPD_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,PUPD,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] PUPD[R1 R1 pUpd R1 R1 R2 R3 R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_PUPD_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,PUPD,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] PUPD[R1 R1 pUpd R1 R1 R2 R3 R1] CA[R1 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_PUPD_NEXT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,PUPD,NEXT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] F[R1 R2 R3] PUPD[R1 R1 pUpd R1 R1 R2 R3 R1] NEXT=1[] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;
}
