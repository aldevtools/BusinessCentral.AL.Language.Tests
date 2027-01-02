// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-setselectionfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), SH Trace (53001); the LT R4N tables and data codeunit of the SelectionFilterNoRowRound4*.al files
// Probe (al-runner 12054, 12055): a ListPlus lookup page with two linked parts. G = the test filters the second part first.
// Rule of this file:
//   The second linked part sorts by Srt, a secondary key that the SubPageLink does not bind. After a part action it reads its
//   current row twice, as the part sorted by the link field does (a primary-key part reads it once). 1, 2, 3 and 20 rows.
//   Kinds: P3 = OnFindRecord, OnNextRecord and OnAfterGetRecord, P2 = the first two, P1 = OnAfterGetRecord alone, P0 = no trigger;
//   R = read-only, E = editable. The name of a test says the kind, the steps and the row count.
//   Measured on BC 28.5, 27.5 and 29.0 in standalone apps.
// BC versions: 27-29

// local object: the linked part with the PartSel action; its view, Editable and triggers are what is measured
page 76792 "LT R4N 5UAP3E P"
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
page 76794 "LT R4N 5UAP3E P2"
{
    PageType = ListPart;
    SourceTable = "LT R4N Line";
    SourceTableView = sorting(Srt) where(Kind = const('S'));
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
page 76797 "LT R4N 5UAP3E H"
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
            part(Lines; "LT R4N 5UAP3E P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R4N 5UAP3E P2")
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
page 76799 "LT R4N 5UDP3E P"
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
page 76808 "LT R4N 5UDP3E P2"
{
    PageType = ListPart;
    SourceTable = "LT R4N Line";
    SourceTableView = sorting(Srt) order(descending) where(Kind = const('S'));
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
page 76824 "LT R4N 5UDP3E H"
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
            part(Lines; "LT R4N 5UDP3E P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R4N 5UDP3E P2")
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
codeunit 76025 "SFR5 Unbound Key Part Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;
        RowCount: Integer;

    [ModalPageHandler]
    procedure ModalHandler5UAP3E(var Host: TestPage "LT R4N 5UAP3E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            Play5UAP3E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure Play5UAP3E(var Host: TestPage "LT R4N 5UAP3E H"; Step: Text; var Res: Text)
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
                if not TrySet25UAP3E(Host) then
                    Res := '!' + GetLastErrorText();
        end;
    end;

    [TryFunction]
    local procedure TrySet25UAP3E(var Host: TestPage "LT R4N 5UAP3E H")
    begin
        Host.Lines2.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TrySet5UAP3E(var Host: TestPage "LT R4N 5UAP3E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModal5UAP3E(var Host: Page "LT R4N 5UAP3E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySel5UAP3E(var Host: Page "LT R4N 5UAP3E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet5UAP3E(var Host: Page "LT R4N 5UAP3E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run5UAP3E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N 5UAP3E H";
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
            if TryRunModal5UAP3E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySel5UAP3E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet5UAP3E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandler5UDP3E(var Host: TestPage "LT R4N 5UDP3E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            Play5UDP3E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure Play5UDP3E(var Host: TestPage "LT R4N 5UDP3E H"; Step: Text; var Res: Text)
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
                if not TrySet25UDP3E(Host) then
                    Res := '!' + GetLastErrorText();
        end;
    end;

    [TryFunction]
    local procedure TrySet25UDP3E(var Host: TestPage "LT R4N 5UDP3E H")
    begin
        Host.Lines2.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TrySet5UDP3E(var Host: TestPage "LT R4N 5UDP3E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModal5UDP3E(var Host: Page "LT R4N 5UDP3E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySel5UDP3E(var Host: Page "LT R4N 5UDP3E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGet5UDP3E(var Host: Page "LT R4N 5UDP3E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure Run5UDP3E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N 5UDP3E H";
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
            if TryRunModal5UDP3E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySel5UDP3E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGet5UDP3E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandler5UAP3E')]
    procedure R5_UAP3E_PACT2_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5UAP3E(1, 'PACT2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] PACT2[2R1 2pAct 2R1 2R1 2F=>:11 2R1 2N1=0:1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5UAP3E')]
    procedure R5_UAP3E_PACT2_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5UAP3E(2, 'PACT2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1 2F=><:12 2R2 2N1=1:1 2R1 2N1=0:1 2R2 2N-1=0:2] PACT2[2R2 2pAct 2R2 2R2 2F=>:12 2R2 2N1=1:1 2R1 2N1=0:1 2R2 2N-1=0:2] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5UAP3E')]
    procedure R5_UAP3E_PACT2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5UAP3E(3, 'PACT2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:12 2R2 2N1=1:1 2R1 2N1=1:3 2R3 2N1=0:3 2R2 2N-1=0:2] PACT2[2R2 2pAct 2R2 2R2 2F=>:12 2R2 2N1=1:1 2R1 2N1=1:3 2R3 2N1=0:3 2R2 2N-1=0:2] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5UAP3E')]
    procedure R5_UAP3E_PACT2_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5UAP3E(20, 'PACT2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1 2F=><:116 2R16 2N1=1:9 2R9 2N1=1:2 2R2 2N1=1:18 2R18 2N1=1:11 2R11 2N1=1:4 2R4 2N1=1:20 2R20 2N1=1:13 2R13 2N1=1:6 2R6 2N1=1:15 2R15 2N1=1:8 2R8 2N1=1:1 2R1 2N1=1:17 2R17 2N1=1:10 2R10 2N1=1:3 2R3 2N1=1:19 2R19 2N1=1:12 2R12 2N1=1:5 2R5 2N1=1:14 2R14 2N1=1:7 2R7 2R16 2N-1=0:16] PACT2[2R16 2pAct 2R16 2R16 2F=>:116 2R16 2N1=1:9 2R9 2N1=1:2 2R2 2N1=1:18 2R18 2N1=1:11 2R11 2N1=1:4 2R4 2N1=1:20 2R20 2N1=1:13 2R13 2N1=1:6 2R6 2N1=1:15 2R15 2N1=1:8 2R8 2N1=1:1 2R1 2N1=1:17 2R17 2N1=1:10 2R10 2N1=1:3 2R3 2N1=1:19 2R19 2N1=1:12 2R12 2N1=1:5 2R5 2N1=1:14 2R14 2N1=1:7 2R7 2R16 2N-1=0:16] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5UAP3E')]
    procedure R5_UAP3E_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5UAP3E(3, 'SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:12 2R2 2N1=1:1 2R1 2N1=1:3 2R3 2N1=0:3 2R2 2N-1=0:2] SEL2[2R2 2sel 2=1~Doc: S1, Line No.: 2 2R2 2R2 2F=>:12 2R2 2N1=1:1 2R1 2N1=1:3 2R3 2N1=0:3 2R2 2N-1=0:2] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5UAP3E')]
    procedure R5_UAP3E_G_PACT2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5UAP3E(3, 'G,PACT2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:12 2R2 2N1=1:1 2R1 2N1=1:3 2R3 2N1=0:3 2R2 2N-1=0:2] G[2F-:12 2R2 2N1=1:1 2R1 2N1=1:3 2R3 2N1=0:3] PACT2[2R2 2R2 2pAct 2R2 2R2 2F=>:12 2R2 2N1=1:1 2R1 2N1=1:3 2R3 2N1=0:3 2R2 2N-1=0:2] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5UAP3E')]
    procedure R5_UAP3E_NEXT2_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5UAP3E(3, 'NEXT2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:12 2R2 2N1=1:1 2R1 2N1=1:3 2R3 2N1=0:3 2R2 2N-1=0:2] NEXT2=1[] SEL2[2R1 2R1 2sel 2=1~Doc: S1, Line No.: 1 2R1 2R1 2F=>:11 2R1 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=-1:2 2R2 2N-1=0:2] OK[2R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5UAP3E')]
    procedure R5_UAP3E_SLNK_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5UAP3E(3, 'SLNK,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:12 2R2 2N1=1:1 2R1 2N1=1:3 2R3 2N1=0:3 2R2 2N-1=0:2] SLNK[F=><:151 R51 N1=1:52 R52 N1=1:100 R100 N1=0:100 R51 N-1=0:51 2F=><:152 2R52 2N1=1:100 2R100 2N1=1:51 2R51 2N1=0:51 2R52 2N-1=0:52] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5UAP3E')]
    procedure R5_UAP3E_G_SLNK_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5UAP3E(2, 'G,SLNK,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1 2F=><:12 2R2 2N1=1:1 2R1 2N1=0:1 2R2 2N-1=0:2] G[2F-:12 2R2 2N1=1:1 2R1 2N1=0:1] SLNK[F=><:151 R51 N1=1:52 R52 N1=1:100 R100 N1=0:100 R51 N-1=0:51 2F=><:151 2R51 2N1=0:51 2N-1=-1:52 2R52 2N-1=0:52] OK[2R51] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5UAP3E')]
    procedure R5_UAP3E_G_SLNK_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5UAP3E(20, 'G,SLNK,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1 2F=><:116 2R16 2N1=1:9 2R9 2N1=1:2 2R2 2N1=1:18 2R18 2N1=1:11 2R11 2N1=1:4 2R4 2N1=1:20 2R20 2N1=1:13 2R13 2N1=1:6 2R6 2N1=1:15 2R15 2N1=1:8 2R8 2N1=1:1 2R1 2N1=1:17 2R17 2N1=1:10 2R10 2N1=1:3 2R3 2N1=1:19 2R19 2N1=1:12 2R12 2N1=1:5 2R5 2N1=1:14 2R14 2N1=1:7 2R7 2R16 2N-1=0:16] G[2F-:116 2R16 2N1=1:9 2R9 2N1=1:2 2R2 2N1=1:18 2R18 2N1=1:11 2R11 2N1=1:4 2R4 2N1=1:20 2R20 2N1=1:13 2R13 2N1=1:6 2R6 2N1=1:15 2R15 2N1=1:8 2R8 2N1=1:1 2R1 2N1=1:17 2R17 2N1=1:10 2R10 2N1=1:3 2R3 2N1=1:19 2R19 2N1=1:12 2R12 2N1=1:5 2R5 2N1=1:14 2R14 2N1=1:7 2R7] SLNK[F=><:151 R51 N1=1:52 R52 N1=1:100 R100 N1=0:100 R51 N-1=0:51 2F=><:151 2R51 2N1=0:51 2N-1=-1:52 2R52 2N-1=0:52] OK[2R51] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5UAP3E')]
    procedure R5_UAP3E_PSET2_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5UAP3E(20, 'PSET2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1 2F=><:116 2R16 2N1=1:9 2R9 2N1=1:2 2R2 2N1=1:18 2R18 2N1=1:11 2R11 2N1=1:4 2R4 2N1=1:20 2R20 2N1=1:13 2R13 2N1=1:6 2R6 2N1=1:15 2R15 2N1=1:8 2R8 2N1=1:1 2R1 2N1=1:17 2R17 2N1=1:10 2R10 2N1=1:3 2R3 2N1=1:19 2R19 2N1=1:12 2R12 2N1=1:5 2R5 2N1=1:14 2R14 2N1=1:7 2R7 2R16 2N-1=0:16] PSET2[] OK[R16 F=:116 R16 R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/16');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5UAP3E')]
    procedure R5_UAP3E_G_PSET2_CA_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5UAP3E(20, 'G,PSET2,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1 2F=><:116 2R16 2N1=1:9 2R9 2N1=1:2 2R2 2N1=1:18 2R18 2N1=1:11 2R11 2N1=1:4 2R4 2N1=1:20 2R20 2N1=1:13 2R13 2N1=1:6 2R6 2N1=1:15 2R15 2N1=1:8 2R8 2N1=1:1 2R1 2N1=1:17 2R17 2N1=1:10 2R10 2N1=1:3 2R3 2N1=1:19 2R19 2N1=1:12 2R12 2N1=1:5 2R5 2N1=1:14 2R14 2N1=1:7 2R7 2R16 2N-1=0:16] G[2F-:116 2R16 2N1=1:9 2R9 2N1=1:2 2R2 2N1=1:18 2R18 2N1=1:11 2R11 2N1=1:4 2R4 2N1=1:20 2R20 2N1=1:13 2R13 2N1=1:6 2R6 2N1=1:15 2R15 2N1=1:8 2R8 2N1=1:1 2R1 2N1=1:17 2R17 2N1=1:10 2R10 2N1=1:3 2R3 2N1=1:19 2R19 2N1=1:12 2R12 2N1=1:5 2R5 2N1=1:14 2R14 2N1=1:7 2R7] PSET2[] CA[2R16 R16 F=:116 R16 R1 F=:11 R1 2R16 2F=:116 2R16] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/16');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5UDP3E')]
    procedure R5_UDP3E_PACT2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5UDP3E(3, 'PACT2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:12 2R2 2N1=0:2 2N-1=-1:1 2R1 2N-1=-1:3 2R3 2N-1=0:3] PACT2[2R2 2R2 2pAct 2R2 2R2 2F=<:12 2R2 2N1=0:2 2N-1=-1:1 2R1 2N-1=-1:3 2R3 2N-1=0:3] OK[2R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5UDP3E')]
    procedure R5_UDP3E_SEL2_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5UDP3E(3, 'SEL2,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:12 2R2 2N1=0:2 2N-1=-1:1 2R1 2N-1=-1:3 2R3 2N-1=0:3] SEL2[2R2 2R2 2sel 2=1~Doc: S1, Line No.: 2 2R2 2R2 2F=<:12 2R2 2N1=0:2 2N-1=-1:1 2R1 2N-1=-1:3 2R3 2N-1=0:3] CA[F=:11 R1 2R2 2R2 2F=:12 2R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5UDP3E')]
    procedure R5_UDP3E_LAST2_SEL2_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5UDP3E(2, 'LAST2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1 2F=><:12 2R2 2N1=0:2 2N-1=-1:1 2R1 2N-1=0:1] LAST2=1[] SEL2[2R2 2R2 2sel 2=1~Doc: S1, Line No.: 2 2R2 2R2 2F=<:12 2R2 2N1=0:2 2N-1=-1:1 2R1 2N-1=0:1] OK[2R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandler5UDP3E')]
    procedure R5_UDP3E_G_SLNK_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Run5UDP3E(3, 'G,SLNK,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:12 2R2 2N1=0:2 2N-1=-1:1 2R1 2N-1=-1:3 2R3 2N-1=0:3] G[2F-:13 2R3 2N1=1:1 2R1 2N1=1:2 2R2 2N1=0:2] SLNK[F=><:151 R51 N1=1:52 R52 N1=1:100 R100 N1=0:100 R51 N-1=0:51 2F=><:152 2R52 2N1=0:52 2N-1=-1:51 2R51 2N-1=0:51] OK[2R52] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;
}
