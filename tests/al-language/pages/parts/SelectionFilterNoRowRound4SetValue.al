// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-setselectionfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), SH Trace (53001); the LT R4N tables, data codeunit and pages of the SelectionFilterNoRowRound4*.al files
// Probe (al-runner 12054, 12055): a ListPlus lookup page with a linked part, filtered by the test (F) unless said otherwise.
// Rule of this file:
//   SetValue on a later row (reached by Next, Last or GoToKey) reads nothing; the next call that goes to a row (First, Previous,
//   Next, Last, GoToKey) or sets a host value first runs the pending read of the typed row. No read when nothing is pending.
//   A value read does not run it. Previous on the first row (and First when already on row 1) runs nothing.
//   A cell is one string: every step[log of the triggers it ran], then the result, sel{Count~GetFilters}, get{Cust/Doc/Line}
//   and saved=link/host Note/line with Note 7. F:trigger names: F/N = OnFindRecord/OnNextRecord, R = OnAfterGetRecord, 2 = second part.
//   Kinds: P3 = OnFindRecord, OnNextRecord and OnAfterGetRecord, P2 = the first two, P1 = OnAfterGetRecord alone; R = read-only,
//   E = editable. The name of a test says the kind, the steps and the row count.
//   Measured on BC 28.5 in standalone apps, two equal runs; 27.5 and 29.0 compiled only.
// BC versions: 27-29

// local object: the linked part; its Editable and triggers are what is measured
page 76588 "LT R4N BP3E P"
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
page 76589 "LT R4N BP3E H"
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
            part(Lines; "LT R4N BP3E P")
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
page 76593 "LT R4N BP1E P"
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
page 76594 "LT R4N BP1E H"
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
            part(Lines; "LT R4N BP1E P")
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
codeunit 76016 "SFR4 Set Later Row Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;
        RowCount: Integer;

    [ModalPageHandler]
    procedure ModalHandlerBP3E(var Host: TestPage "LT R4N BP3E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlayBP3E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlayBP3E(var Host: TestPage "LT R4N BP3E H"; Step: Text; var Res: Text)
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
    local procedure TrySetBP3E(var Host: TestPage "LT R4N BP3E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalBP3E(var Host: Page "LT R4N BP3E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelBP3E(var Host: Page "LT R4N BP3E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetBP3E(var Host: Page "LT R4N BP3E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunBP3E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N BP3E H";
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
            if TryRunModalBP3E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelBP3E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetBP3E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandlerBP1E(var Host: TestPage "LT R4N BP1E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlayBP1E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlayBP1E(var Host: TestPage "LT R4N BP1E H"; Step: Text; var Res: Text)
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
    local procedure TrySetBP1E(var Host: TestPage "LT R4N BP1E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalBP1E(var Host: Page "LT R4N BP1E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelBP1E(var Host: Page "LT R4N BP1E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetBP1E(var Host: Page "LT R4N BP1E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunBP1E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N BP1E H";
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
            if TryRunModalBP1E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelBP1E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetBP1E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_NEXT_PSET_FIRST_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(3, 'F,NEXT,PSET,FIRST,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] NEXT=1[] PSET[] FIRST=1[R2] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_NEXT_PSET_PREV_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(3, 'F,NEXT,PSET,PREV,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] NEXT=1[] PSET[] PREV=1[R2] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_NEXT_PSET_NEXT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(3, 'F,NEXT,PSET,NEXT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] NEXT=1[] PSET[] NEXT=1[R2] OK[R3] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_NEXT_PSET_GTK_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(3, 'F,NEXT,PSET,GTK,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] NEXT=1[] PSET[] GTK=1[R2] OK[R3] result=LookupOK after[] sel{2~Marked: Yes, Doc: S1} get{1/S1/3} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_NEXT_PSET_GTK1_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(3, 'F,NEXT,PSET,GTK1,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] NEXT=1[] PSET[] GTK1=1[R2] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_NEXT_PSET_V_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(3, 'F,NEXT,PSET,V,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] NEXT=1[] PSET[] V=2[] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_NEXT_PSET_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(3, 'F,NEXT,PSET,HACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] NEXT=1[] PSET[] HACT[R2 hAct F=>:12 R2 N1=1:3 R3 N1=0:3 R2 N-1=-1:1 R1 N-1=0:1] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_NEXT_PSET_V_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(3, 'F,NEXT,PSET,V,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] NEXT=1[] PSET[] V=2[] CA[R2 F=:12 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_NEXT_PSET_FIRST_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(2, 'F,NEXT,PSET,FIRST,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=0:2] NEXT=1[] PSET[] FIRST=1[] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_NEXT_PSET_PREV_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(2, 'F,NEXT,PSET,PREV,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=0:2] NEXT=1[] PSET[] PREV=1[] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_NEXT_PSET_NEXT_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(2, 'F,NEXT,PSET,NEXT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=0:2] NEXT=1[] PSET[] NEXT=1[] OK[] result=LookupOK after[] sel{0~Doc: S1, Line No.: 0} get{0/S1/0} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_NEXT_PSET_FIRST_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(20, 'F,NEXT,PSET,FIRST,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20] NEXT=1[] PSET[] FIRST=1[R2] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_NEXT_PSET_PREV_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(20, 'F,NEXT,PSET,PREV,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20] NEXT=1[] PSET[] PREV=1[R2] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_NEXT_PSET_NEXT_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(20, 'F,NEXT,PSET,NEXT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20] NEXT=1[] PSET[] NEXT=1[R2] OK[R3] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_LAST_PSET_FIRST_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(3, 'F,LAST,PSET,FIRST,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] LAST=1[] PSET[] FIRST=1[R3] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_LAST_PSET_PREV_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(3, 'F,LAST,PSET,PREV,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] LAST=1[] PSET[] PREV=1[R3] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_LAST_PSET_NEXT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(3, 'F,LAST,PSET,NEXT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] LAST=1[] PSET[] NEXT=1[R3] OK[] result=LookupOK after[] sel{0~Doc: S1, Line No.: 0} get{0/S1/0} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_LAST_PSET_GTK_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(3, 'F,LAST,PSET,GTK,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] LAST=1[] PSET[] GTK=1[R3] OK[] result=LookupOK after[] sel{2~Marked: Yes, Doc: S1} get{1/S1/3} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_LAST_PSET_GTK1_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(3, 'F,LAST,PSET,GTK1,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] LAST=1[] PSET[] GTK1=1[R3] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_LAST_PSET_V_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(3, 'F,LAST,PSET,V,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] LAST=1[] PSET[] V=3[] OK[R3] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_LAST_PSET_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(3, 'F,LAST,PSET,HACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] LAST=1[] PSET[] HACT[R3 hAct F=>:13 R3 N1=0:3 N-1=-1:2 R2 N-1=-1:1 R1 N-1=0:1] OK[R3] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_LAST_PSET_V_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(3, 'F,LAST,PSET,V,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] LAST=1[] PSET[] V=3[] CA[R3 F=:13 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_LAST_PSET_FIRST_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(2, 'F,LAST,PSET,FIRST,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=0:2] LAST=1[] PSET[] FIRST=1[R2] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_LAST_PSET_PREV_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(2, 'F,LAST,PSET,PREV,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=0:2] LAST=1[] PSET[] PREV=1[R2] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_LAST_PSET_NEXT_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(2, 'F,LAST,PSET,NEXT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=0:2] LAST=1[] PSET[] NEXT=1[R2] OK[] result=LookupOK after[] sel{0~Doc: S1, Line No.: 0} get{0/S1/0} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_LAST_PSET_FIRST_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(20, 'F,LAST,PSET,FIRST,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20] LAST=1[R1 R20 N1=0:20] PSET[] FIRST=1[R20] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/20');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_LAST_PSET_PREV_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(20, 'F,LAST,PSET,PREV,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20] LAST=1[R1 R20 N1=0:20] PSET[] PREV=1[R20] OK[R19] result=LookupOK after[] sel{1~Doc: S1, Line No.: 19} get{1/S1/19} sellog[] saved=1/0/20');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_LAST_PSET_NEXT_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(20, 'F,LAST,PSET,NEXT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20] LAST=1[R1 R20 N1=0:20] PSET[] NEXT=1[R20] OK[] result=LookupOK after[] sel{0~Doc: S1, Line No.: 0} get{0/S1/0} sellog[] saved=1/0/20');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_GTK_PSET_FIRST_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(3, 'F,GTK,PSET,FIRST,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] GTK=1[] PSET[] FIRST=1[] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_GTK_PSET_PREV_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(3, 'F,GTK,PSET,PREV,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] GTK=1[] PSET[] PREV=1[] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_GTK_PSET_NEXT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(3, 'F,GTK,PSET,NEXT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] GTK=1[] PSET[] NEXT=1[] OK[] result=LookupOK after[] sel{0~Doc: S1, Line No.: 0} get{0/S1/0} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_GTK_PSET_GTK_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(3, 'F,GTK,PSET,GTK,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] GTK=1[] PSET[] GTK=1[] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_GTK_PSET_GTK1_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(3, 'F,GTK,PSET,GTK1,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] GTK=1[] PSET[] GTK1=1[] OK[R1] result=LookupOK after[] sel{2~Marked: Yes, Doc: S1} get{1/S1/1} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_GTK_PSET_V_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(3, 'F,GTK,PSET,V,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] GTK=1[] PSET[] V=3[] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_GTK_PSET_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(3, 'F,GTK,PSET,HACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] GTK=1[] PSET[] HACT[hAct F=>:13 R3 N1=0:3 N-1=-1:2 R2 N-1=-1:1 R1 N-1=0:1] OK[R3] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_GTK_PSET_V_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(3, 'F,GTK,PSET,V,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] GTK=1[] PSET[] V=3[] CA[F=:13 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_GTK_PSET_FIRST_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(2, 'F,GTK,PSET,FIRST,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=0:2] GTK=1[] PSET[] FIRST=1[] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_GTK_PSET_PREV_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(2, 'F,GTK,PSET,PREV,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=0:2] GTK=1[] PSET[] PREV=1[] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_GTK_PSET_NEXT_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(2, 'F,GTK,PSET,NEXT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=0:2] GTK=1[] PSET[] NEXT=1[] OK[] result=LookupOK after[] sel{0~Doc: S1, Line No.: 0} get{0/S1/0} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_GTK_PSET_FIRST_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(20, 'F,GTK,PSET,FIRST,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20] GTK=1[R19 R20 N1=0:20] PSET[] FIRST=1[R20] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/20');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_GTK_PSET_PREV_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(20, 'F,GTK,PSET,PREV,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20] GTK=1[R19 R20 N1=0:20] PSET[] PREV=1[R20] OK[R19] result=LookupOK after[] sel{1~Doc: S1, Line No.: 19} get{1/S1/19} sellog[] saved=1/0/20');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP3E')]
    procedure R4_BP3E_F_GTK_PSET_NEXT_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP3E(20, 'F,GTK,PSET,NEXT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20] GTK=1[R19 R20 N1=0:20] PSET[] NEXT=1[R20] OK[] result=LookupOK after[] sel{0~Doc: S1, Line No.: 0} get{0/S1/0} sellog[] saved=1/0/20');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP1E')]
    procedure R4_BP1E_F_NEXT_PSET_FIRST_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP1E(3, 'F,NEXT,PSET,FIRST,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] NEXT=1[] PSET[] FIRST=1[R2] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP1E')]
    procedure R4_BP1E_F_NEXT_PSET_PREV_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP1E(3, 'F,NEXT,PSET,PREV,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] NEXT=1[] PSET[] PREV=1[R2] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP1E')]
    procedure R4_BP1E_F_NEXT_PSET_NEXT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP1E(3, 'F,NEXT,PSET,NEXT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] NEXT=1[] PSET[] NEXT=1[R2] OK[R3] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP1E')]
    procedure R4_BP1E_F_NEXT_PSET_GTK_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP1E(3, 'F,NEXT,PSET,GTK,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] NEXT=1[] PSET[] GTK=1[R2] OK[R3] result=LookupOK after[] sel{2~Marked: Yes, Doc: S1} get{1/S1/3} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP1E')]
    procedure R4_BP1E_F_NEXT_PSET_GTK1_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP1E(3, 'F,NEXT,PSET,GTK1,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] NEXT=1[] PSET[] GTK1=1[R2] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP1E')]
    procedure R4_BP1E_F_NEXT_PSET_V_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP1E(3, 'F,NEXT,PSET,V,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] NEXT=1[] PSET[] V=2[] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP1E')]
    procedure R4_BP1E_F_NEXT_PSET_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP1E(3, 'F,NEXT,PSET,HACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] NEXT=1[] PSET[] HACT[R2 hAct R2 R3 R2 R1] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP1E')]
    procedure R4_BP1E_F_NEXT_PSET_V_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP1E(3, 'F,NEXT,PSET,V,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] NEXT=1[] PSET[] V=2[] CA[R2 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP1E')]
    procedure R4_BP1E_F_NEXT_PSET_FIRST_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP1E(2, 'F,NEXT,PSET,FIRST,OK'));
        Observer.Expect('cell', 'open[R1 R2 R1] F[R1 R2] NEXT=1[] PSET[] FIRST=1[] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP1E')]
    procedure R4_BP1E_F_NEXT_PSET_FIRST_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP1E(20, 'F,NEXT,PSET,FIRST,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R1] F[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20] NEXT=1[] PSET[] FIRST=1[R2] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP1E')]
    procedure R4_BP1E_F_LAST_PSET_FIRST_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP1E(3, 'F,LAST,PSET,FIRST,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] LAST=1[] PSET[] FIRST=1[R3] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP1E')]
    procedure R4_BP1E_F_LAST_PSET_PREV_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP1E(3, 'F,LAST,PSET,PREV,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] LAST=1[] PSET[] PREV=1[R3] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP1E')]
    procedure R4_BP1E_F_LAST_PSET_NEXT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP1E(3, 'F,LAST,PSET,NEXT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] LAST=1[] PSET[] NEXT=1[R3] OK[] result=LookupOK after[] sel{0~Doc: S1, Line No.: 0} get{0/S1/0} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP1E')]
    procedure R4_BP1E_F_LAST_PSET_GTK_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP1E(3, 'F,LAST,PSET,GTK,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] LAST=1[] PSET[] GTK=1[R3] OK[] result=LookupOK after[] sel{2~Marked: Yes, Doc: S1} get{1/S1/3} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP1E')]
    procedure R4_BP1E_F_LAST_PSET_GTK1_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP1E(3, 'F,LAST,PSET,GTK1,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] LAST=1[] PSET[] GTK1=1[R3] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP1E')]
    procedure R4_BP1E_F_LAST_PSET_V_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP1E(3, 'F,LAST,PSET,V,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] LAST=1[] PSET[] V=3[] OK[R3] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP1E')]
    procedure R4_BP1E_F_LAST_PSET_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP1E(3, 'F,LAST,PSET,HACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] LAST=1[] PSET[] HACT[R3 hAct R3 R2 R1] OK[R3] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP1E')]
    procedure R4_BP1E_F_LAST_PSET_V_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP1E(3, 'F,LAST,PSET,V,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] LAST=1[] PSET[] V=3[] CA[R3 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP1E')]
    procedure R4_BP1E_F_LAST_PSET_FIRST_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP1E(2, 'F,LAST,PSET,FIRST,OK'));
        Observer.Expect('cell', 'open[R1 R2 R1] F[R1 R2] LAST=1[] PSET[] FIRST=1[R2] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP1E')]
    procedure R4_BP1E_F_LAST_PSET_FIRST_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP1E(20, 'F,LAST,PSET,FIRST,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R1] F[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20] LAST=1[] PSET[] FIRST=1[R20] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/20');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP1E')]
    procedure R4_BP1E_F_GTK_PSET_FIRST_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP1E(3, 'F,GTK,PSET,FIRST,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] GTK=1[] PSET[] FIRST=1[] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP1E')]
    procedure R4_BP1E_F_GTK_PSET_PREV_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP1E(3, 'F,GTK,PSET,PREV,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] GTK=1[] PSET[] PREV=1[] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP1E')]
    procedure R4_BP1E_F_GTK_PSET_NEXT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP1E(3, 'F,GTK,PSET,NEXT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] GTK=1[] PSET[] NEXT=1[] OK[] result=LookupOK after[] sel{0~Doc: S1, Line No.: 0} get{0/S1/0} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP1E')]
    procedure R4_BP1E_F_GTK_PSET_GTK_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP1E(3, 'F,GTK,PSET,GTK,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] GTK=1[] PSET[] GTK=1[] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP1E')]
    procedure R4_BP1E_F_GTK_PSET_GTK1_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP1E(3, 'F,GTK,PSET,GTK1,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] GTK=1[] PSET[] GTK1=1[] OK[R1] result=LookupOK after[] sel{2~Marked: Yes, Doc: S1} get{1/S1/1} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP1E')]
    procedure R4_BP1E_F_GTK_PSET_V_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP1E(3, 'F,GTK,PSET,V,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] GTK=1[] PSET[] V=3[] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP1E')]
    procedure R4_BP1E_F_GTK_PSET_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP1E(3, 'F,GTK,PSET,HACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] GTK=1[] PSET[] HACT[hAct R3 R2 R1] OK[R3] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP1E')]
    procedure R4_BP1E_F_GTK_PSET_V_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP1E(3, 'F,GTK,PSET,V,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] GTK=1[] PSET[] V=3[] CA[R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP1E')]
    procedure R4_BP1E_F_GTK_PSET_FIRST_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP1E(2, 'F,GTK,PSET,FIRST,OK'));
        Observer.Expect('cell', 'open[R1 R2 R1] F[R1 R2] GTK=1[] PSET[] FIRST=1[] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerBP1E')]
    procedure R4_BP1E_F_GTK_PSET_FIRST_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunBP1E(20, 'F,GTK,PSET,FIRST,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R1] F[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20] GTK=1[] PSET[] FIRST=1[] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/20');
        Observer.Verify();
    end;
}
