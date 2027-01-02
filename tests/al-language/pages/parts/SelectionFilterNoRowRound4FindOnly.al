// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-setselectionfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), SH Trace (53001); the LT R4N tables, data codeunit and pages of the SelectionFilterNoRowRound4*.al files
// Probe (al-runner 12054, 12055): a ListPlus lookup page with a linked part, filtered by the test (F) unless said otherwise.
// Rule of this file:
//   Part with OnFindRecord and OnNextRecord and no OnAfterGetRecord: nothing is ever pending. OK reads nothing, Cancel asks F=,
//   an action asks again with F=>, a SetValue on a row reads nothing.
//   A cell is one string: every step[log of the triggers it ran], then the result, sel{Count~GetFilters}, get{Cust/Doc/Line}
//   and saved=link/host Note/line with Note 7. F:trigger names: F/N = OnFindRecord/OnNextRecord, R = OnAfterGetRecord, 2 = second part.
//   Kinds: P3 = OnFindRecord, OnNextRecord and OnAfterGetRecord, P2 = the first two, P1 = OnAfterGetRecord alone; R = read-only,
//   E = editable. The name of a test says the kind, the steps and the row count.
//   Measured on BC 28.5 in standalone apps, two equal runs; 27.5 and 29.0 compiled only.
// BC versions: 27-29

// local object: the linked part; its Editable and triggers are what is measured
page 76595 "LT R4N EP2R P"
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
page 76596 "LT R4N EP2R H"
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
            part(Lines; "LT R4N EP2R P")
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

// local object: the linked part; its Editable and triggers are what is measured
page 76597 "LT R4N EP2E P"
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
page 76598 "LT R4N EP2E H"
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
            part(Lines; "LT R4N EP2E P")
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
codeunit 76017 "SFR4 Find Only Part Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;
        RowCount: Integer;

    [ModalPageHandler]
    procedure ModalHandlerEP2R(var Host: TestPage "LT R4N EP2R H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlayEP2R(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlayEP2R(var Host: TestPage "LT R4N EP2R H"; Step: Text; var Res: Text)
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
                if not TrySetEP2R(Host) then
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
    local procedure TrySetEP2R(var Host: TestPage "LT R4N EP2R H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalEP2R(var Host: Page "LT R4N EP2R H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelEP2R(var Host: Page "LT R4N EP2R H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetEP2R(var Host: Page "LT R4N EP2R H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunEP2R(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N EP2R H";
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
            if TryRunModalEP2R(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelEP2R(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetEP2R(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandlerEP2E(var Host: TestPage "LT R4N EP2E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlayEP2E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlayEP2E(var Host: TestPage "LT R4N EP2E H"; Step: Text; var Res: Text)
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
    local procedure TrySetEP2E(var Host: TestPage "LT R4N EP2E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalEP2E(var Host: Page "LT R4N EP2E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelEP2E(var Host: Page "LT R4N EP2E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetEP2E(var Host: Page "LT R4N EP2E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunEP2E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N EP2E H";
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
            if TryRunModalEP2E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelEP2E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetEP2E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandlerEP2R')]
    procedure R4_EP2R_F_Z_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunEP2R(2, 'F,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=0:2 N-1=0:1] F[F-:11 N1=1:2 N1=0:2] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerEP2R')]
    procedure R4_EP2R_F_Z_CA_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunEP2R(2, 'F,CA'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=0:2 N-1=0:1] F[F-:11 N1=1:2 N1=0:2] CA[F=:11] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerEP2R')]
    procedure R4_EP2R_F_HACT_CA_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunEP2R(2, 'F,HACT,CA'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=0:2 N-1=0:1] F[F-:11 N1=1:2 N1=0:2] HACT[hAct F=>:11 N1=1:2 N1=0:2 N-1=0:1] CA[F=:11] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerEP2R')]
    procedure R4_EP2R_F_PACT_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunEP2R(2, 'F,PACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=0:2 N-1=0:1] F[F-:11 N1=1:2 N1=0:2] PACT[pAct F=>:11 N1=1:2 N1=0:2 N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerEP2R')]
    procedure R4_EP2R_F_PSET_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunEP2R(2, 'F,PSET,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=0:2 N-1=0:1] F[F-:11 N1=1:2 N1=0:2] PSET[] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerEP2R')]
    procedure R4_EP2R_F_Z_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunEP2R(20, 'F,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=1:4 N1=1:5 N1=1:6 N1=1:7 N1=1:8 N1=1:9 N1=1:10 N1=1:11 N1=1:12 N1=1:13 N1=1:14 N1=1:15 N1=1:16 N1=1:17 N1=1:18 N1=1:19 N1=1:20 N-1=0:1] F[F-:11 N1=1:2 N1=1:3 N1=1:4 N1=1:5 N1=1:6 N1=1:7 N1=1:8 N1=1:9 N1=1:10 N1=1:11 N1=1:12 N1=1:13 N1=1:14 N1=1:15 N1=1:16 N1=1:17 N1=1:18 N1=1:19 N1=1:20] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerEP2R')]
    procedure R4_EP2R_F_Z_CA_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunEP2R(20, 'F,CA'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=1:4 N1=1:5 N1=1:6 N1=1:7 N1=1:8 N1=1:9 N1=1:10 N1=1:11 N1=1:12 N1=1:13 N1=1:14 N1=1:15 N1=1:16 N1=1:17 N1=1:18 N1=1:19 N1=1:20 N-1=0:1] F[F-:11 N1=1:2 N1=1:3 N1=1:4 N1=1:5 N1=1:6 N1=1:7 N1=1:8 N1=1:9 N1=1:10 N1=1:11 N1=1:12 N1=1:13 N1=1:14 N1=1:15 N1=1:16 N1=1:17 N1=1:18 N1=1:19 N1=1:20] CA[F=:11] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerEP2R')]
    procedure R4_EP2R_F_HACT_CA_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunEP2R(20, 'F,HACT,CA'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=1:4 N1=1:5 N1=1:6 N1=1:7 N1=1:8 N1=1:9 N1=1:10 N1=1:11 N1=1:12 N1=1:13 N1=1:14 N1=1:15 N1=1:16 N1=1:17 N1=1:18 N1=1:19 N1=1:20 N-1=0:1] F[F-:11 N1=1:2 N1=1:3 N1=1:4 N1=1:5 N1=1:6 N1=1:7 N1=1:8 N1=1:9 N1=1:10 N1=1:11 N1=1:12 N1=1:13 N1=1:14 N1=1:15 N1=1:16 N1=1:17 N1=1:18 N1=1:19 N1=1:20] HACT[hAct F=>:11 N1=1:2 N1=1:3 N1=1:4 N1=1:5 N1=1:6 N1=1:7 N1=1:8 N1=1:9 N1=1:10 N1=1:11 N1=1:12 N1=1:13 N1=1:14 N1=1:15 N1=1:16 N1=1:17 N1=1:18 N1=1:19 N1=1:20 N-1=0:1] CA[F=:11] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerEP2R')]
    procedure R4_EP2R_F_PACT_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunEP2R(20, 'F,PACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=1:4 N1=1:5 N1=1:6 N1=1:7 N1=1:8 N1=1:9 N1=1:10 N1=1:11 N1=1:12 N1=1:13 N1=1:14 N1=1:15 N1=1:16 N1=1:17 N1=1:18 N1=1:19 N1=1:20 N-1=0:1] F[F-:11 N1=1:2 N1=1:3 N1=1:4 N1=1:5 N1=1:6 N1=1:7 N1=1:8 N1=1:9 N1=1:10 N1=1:11 N1=1:12 N1=1:13 N1=1:14 N1=1:15 N1=1:16 N1=1:17 N1=1:18 N1=1:19 N1=1:20] PACT[pAct F=>:11 N1=1:2 N1=1:3 N1=1:4 N1=1:5 N1=1:6 N1=1:7 N1=1:8 N1=1:9 N1=1:10 N1=1:11 N1=1:12 N1=1:13 N1=1:14 N1=1:15 N1=1:16 N1=1:17 N1=1:18 N1=1:19 N1=1:20 N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerEP2R')]
    procedure R4_EP2R_F_PSET_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunEP2R(20, 'F,PSET,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=1:4 N1=1:5 N1=1:6 N1=1:7 N1=1:8 N1=1:9 N1=1:10 N1=1:11 N1=1:12 N1=1:13 N1=1:14 N1=1:15 N1=1:16 N1=1:17 N1=1:18 N1=1:19 N1=1:20 N-1=0:1] F[F-:11 N1=1:2 N1=1:3 N1=1:4 N1=1:5 N1=1:6 N1=1:7 N1=1:8 N1=1:9 N1=1:10 N1=1:11 N1=1:12 N1=1:13 N1=1:14 N1=1:15 N1=1:16 N1=1:17 N1=1:18 N1=1:19 N1=1:20] PSET[] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerEP2R')]
    procedure R4_EP2R_F_FIRST_CA_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunEP2R(2, 'F,FIRST,CA'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=0:2 N-1=0:1] F[F-:11 N1=1:2 N1=0:2] FIRST=1[] CA[F=:11] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerEP2R')]
    procedure R4_EP2R_F_NEXT_CA_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunEP2R(2, 'F,NEXT,CA'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=0:2 N-1=0:1] F[F-:11 N1=1:2 N1=0:2] NEXT=1[] CA[F=:12] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerEP2R')]
    procedure R4_EP2R_F_PREV_CA_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunEP2R(2, 'F,PREV,CA'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=0:2 N-1=0:1] F[F-:11 N1=1:2 N1=0:2] PREV=0[] CA[F=:11] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerEP2R')]
    procedure R4_EP2R_F_LAST_CA_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunEP2R(2, 'F,LAST,CA'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=0:2 N-1=0:1] F[F-:11 N1=1:2 N1=0:2] LAST=1[] CA[F=:12] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerEP2R')]
    procedure R4_EP2R_F_V_CA_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunEP2R(2, 'F,V,CA'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=0:2 N-1=0:1] F[F-:11 N1=1:2 N1=0:2] V=1[] CA[F=:11] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerEP2R')]
    procedure R4_EP2R_F_PSET_CA_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunEP2R(2, 'F,PSET,CA'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=0:2 N-1=0:1] F[F-:11 N1=1:2 N1=0:2] PSET[] CA[F=:11] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerEP2E')]
    procedure R4_EP2E_F_Z_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunEP2E(1, 'F,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=0:1 N-1=0:1] F[F-:11 N1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerEP2E')]
    procedure R4_EP2E_F_Z_CA_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunEP2E(1, 'F,CA'));
        Observer.Expect('cell', 'open[F=><:11 N1=0:1 N-1=0:1] F[F-:11 N1=0:1] CA[F=:11] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerEP2E')]
    procedure R4_EP2E_F_HACT_CA_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunEP2E(1, 'F,HACT,CA'));
        Observer.Expect('cell', 'open[F=><:11 N1=0:1 N-1=0:1] F[F-:11 N1=0:1] HACT[hAct F=>:11 N1=0:1 N-1=0:1] CA[F=:11] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerEP2E')]
    procedure R4_EP2E_F_PACT_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunEP2E(1, 'F,PACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=0:1 N-1=0:1] F[F-:11 N1=0:1] PACT[pAct F=>:11 N1=0:1 N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerEP2E')]
    procedure R4_EP2E_F_PSET_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunEP2E(1, 'F,PSET,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=0:1 N-1=0:1] F[F-:11 N1=0:1] PSET[] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerEP2E')]
    procedure R4_EP2E_F_Z_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunEP2E(3, 'F,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=0:3 N-1=0:1] F[F-:11 N1=1:2 N1=1:3 N1=0:3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerEP2E')]
    procedure R4_EP2E_F_Z_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunEP2E(3, 'F,CA'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=0:3 N-1=0:1] F[F-:11 N1=1:2 N1=1:3 N1=0:3] CA[F=:11] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerEP2E')]
    procedure R4_EP2E_F_HACT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunEP2E(3, 'F,HACT,CA'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=0:3 N-1=0:1] F[F-:11 N1=1:2 N1=1:3 N1=0:3] HACT[hAct F=>:11 N1=1:2 N1=1:3 N1=0:3 N-1=0:1] CA[F=:11] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerEP2E')]
    procedure R4_EP2E_F_PACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunEP2E(3, 'F,PACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=0:3 N-1=0:1] F[F-:11 N1=1:2 N1=1:3 N1=0:3] PACT[pAct F=>:11 N1=1:2 N1=1:3 N1=0:3 N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerEP2E')]
    procedure R4_EP2E_F_PSET_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunEP2E(3, 'F,PSET,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=0:3 N-1=0:1] F[F-:11 N1=1:2 N1=1:3 N1=0:3] PSET[] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerEP2E')]
    procedure R4_EP2E_F_FIRST_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunEP2E(3, 'F,FIRST,CA'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=0:3 N-1=0:1] F[F-:11 N1=1:2 N1=1:3 N1=0:3] FIRST=1[] CA[F=:11] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerEP2E')]
    procedure R4_EP2E_F_NEXT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunEP2E(3, 'F,NEXT,CA'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=0:3 N-1=0:1] F[F-:11 N1=1:2 N1=1:3 N1=0:3] NEXT=1[] CA[F=:12] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerEP2E')]
    procedure R4_EP2E_F_PREV_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunEP2E(3, 'F,PREV,CA'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=0:3 N-1=0:1] F[F-:11 N1=1:2 N1=1:3 N1=0:3] PREV=0[] CA[F=:11] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerEP2E')]
    procedure R4_EP2E_F_LAST_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunEP2E(3, 'F,LAST,CA'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=0:3 N-1=0:1] F[F-:11 N1=1:2 N1=1:3 N1=0:3] LAST=1[] CA[F=:13] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerEP2E')]
    procedure R4_EP2E_F_V_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunEP2E(3, 'F,V,CA'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=0:3 N-1=0:1] F[F-:11 N1=1:2 N1=1:3 N1=0:3] V=1[] CA[F=:11] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerEP2E')]
    procedure R4_EP2E_F_PSET_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunEP2E(3, 'F,PSET,CA'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=0:3 N-1=0:1] F[F-:11 N1=1:2 N1=1:3 N1=0:3] PSET[] CA[F=:11] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/1');
        Observer.Verify();
    end;
}
