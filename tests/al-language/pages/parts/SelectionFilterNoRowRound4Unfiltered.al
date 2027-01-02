// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-setselectionfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), SH Trace (53001); the LT R4N tables, data codeunit and pages of the SelectionFilterNoRowRound4*.al files
// Probe (al-runner 12054, 12055): a ListPlus lookup page with a linked part, filtered by the test (F) unless said otherwise.
// Rule of this file:
//   No filter on either part. The pending read of the second part sorted descending does not come from the filter: OK and Cancel
//   run it (rows 1, 2, 3, 20). The ascending control (3 rows) logs nothing at OK.
//   A cell is one string: every step[log of the triggers it ran], then the result, sel{Count~GetFilters}, get{Cust/Doc/Line}
//   and saved=link/host Note/line with Note 7. F:trigger names: F/N = OnFindRecord/OnNextRecord, R = OnAfterGetRecord, 2 = second part.
//   Kinds: P3 = OnFindRecord, OnNextRecord and OnAfterGetRecord, P2 = the first two, P1 = OnAfterGetRecord alone; R = read-only,
//   E = editable. The name of a test says the kind, the steps and the row count.
//   Measured on BC 28.5 in standalone apps, two equal runs; 27.5 and 29.0 compiled only.
// BC versions: 27-29

// local object: the driver of the cells of this group
codeunit 76021 "SFR4 Unfiltered Part Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;
        RowCount: Integer;

    [ModalPageHandler]
    procedure ModalHandlerNDP3R(var Host: TestPage "LT R4N DDP3R H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlayNDP3R(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlayNDP3R(var Host: TestPage "LT R4N DDP3R H"; Step: Text; var Res: Text)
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
                if not TrySetNDP3R(Host) then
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
    local procedure TrySetNDP3R(var Host: TestPage "LT R4N DDP3R H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalNDP3R(var Host: Page "LT R4N DDP3R H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelNDP3R(var Host: Page "LT R4N DDP3R H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetNDP3R(var Host: Page "LT R4N DDP3R H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunNDP3R(Rows: Integer; Script: Text): Text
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
            if TryRunModalNDP3R(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelNDP3R(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetNDP3R(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandlerNDP1R(var Host: TestPage "LT R4N DDP1R H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlayNDP1R(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlayNDP1R(var Host: TestPage "LT R4N DDP1R H"; Step: Text; var Res: Text)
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
                if not TrySetNDP1R(Host) then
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
    local procedure TrySetNDP1R(var Host: TestPage "LT R4N DDP1R H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalNDP1R(var Host: Page "LT R4N DDP1R H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelNDP1R(var Host: Page "LT R4N DDP1R H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetNDP1R(var Host: Page "LT R4N DDP1R H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunNDP1R(Rows: Integer; Script: Text): Text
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
            if TryRunModalNDP1R(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelNDP1R(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetNDP1R(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandlerNAP3R(var Host: TestPage "LT R4N DAP3R H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlayNAP3R(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlayNAP3R(var Host: TestPage "LT R4N DAP3R H"; Step: Text; var Res: Text)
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
                if not TrySetNAP3R(Host) then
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
    local procedure TrySetNAP3R(var Host: TestPage "LT R4N DAP3R H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalNAP3R(var Host: Page "LT R4N DAP3R H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelNAP3R(var Host: Page "LT R4N DAP3R H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetNAP3R(var Host: Page "LT R4N DAP3R H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunNAP3R(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N DAP3R H";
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
            if TryRunModalNAP3R(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelNAP3R(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetNAP3R(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandlerNAP1R(var Host: TestPage "LT R4N DAP1R H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlayNAP1R(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlayNAP1R(var Host: TestPage "LT R4N DAP1R H"; Step: Text; var Res: Text)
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
                if not TrySetNAP1R(Host) then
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
    local procedure TrySetNAP1R(var Host: TestPage "LT R4N DAP1R H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalNAP1R(var Host: Page "LT R4N DAP1R H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelNAP1R(var Host: Page "LT R4N DAP1R H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetNAP1R(var Host: Page "LT R4N DAP1R H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunNAP1R(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N DAP1R H";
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
            if TryRunModalNAP1R(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelNAP1R(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetNAP1R(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDP3R')]
    procedure R4_NDP3R_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDP3R(1, 'OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDP3R')]
    procedure R4_NDP3R_CA_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDP3R(1, 'CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] CA[F=:11 R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDP3R')]
    procedure R4_NDP3R_HACT_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDP3R(1, 'HACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] HACT[hAct F=>:11 R1 N1=0:1 N-1=0:1 2F=<:11 2R1 2N1=0:1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDP3R')]
    procedure R4_NDP3R_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDP3R(2, 'OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=0:2] OK[2R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDP3R')]
    procedure R4_NDP3R_CA_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDP3R(2, 'CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=0:2] CA[F=:11 R1 2R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDP3R')]
    procedure R4_NDP3R_HACT_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDP3R(2, 'HACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=0:2] HACT[2R1 hAct F=>:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=0:2] OK[2R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDP3R')]
    procedure R4_NDP3R_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDP3R(3, 'OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] OK[2R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDP3R')]
    procedure R4_NDP3R_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDP3R(3, 'CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] CA[F=:11 R1 2R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDP3R')]
    procedure R4_NDP3R_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDP3R(3, 'HACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] HACT[2R1 hAct F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] OK[2R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDP3R')]
    procedure R4_NDP3R_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDP3R(20, 'OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=-1:4 2R4 2N-1=-1:5 2R5 2N-1=-1:6 2R6 2N-1=-1:7 2R7 2N-1=-1:8 2R8 2N-1=-1:9 2R9 2N-1=-1:10 2R10 2N-1=-1:11 2R11 2N-1=-1:12 2R12 2N-1=-1:13 2R13 2N-1=-1:14 2R14 2N-1=-1:15 2R15 2N-1=-1:16 2R16 2N-1=-1:17 2R17 2N-1=-1:18 2R18 2N-1=-1:19 2R19 2N-1=-1:20 2R20 2N-1=0:20] OK[2R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDP3R')]
    procedure R4_NDP3R_CA_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDP3R(20, 'CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=-1:4 2R4 2N-1=-1:5 2R5 2N-1=-1:6 2R6 2N-1=-1:7 2R7 2N-1=-1:8 2R8 2N-1=-1:9 2R9 2N-1=-1:10 2R10 2N-1=-1:11 2R11 2N-1=-1:12 2R12 2N-1=-1:13 2R13 2N-1=-1:14 2R14 2N-1=-1:15 2R15 2N-1=-1:16 2R16 2N-1=-1:17 2R17 2N-1=-1:18 2R18 2N-1=-1:19 2R19 2N-1=-1:20 2R20 2N-1=0:20] CA[F=:11 R1 2R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDP3R')]
    procedure R4_NDP3R_HACT_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDP3R(20, 'HACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=-1:4 2R4 2N-1=-1:5 2R5 2N-1=-1:6 2R6 2N-1=-1:7 2R7 2N-1=-1:8 2R8 2N-1=-1:9 2R9 2N-1=-1:10 2R10 2N-1=-1:11 2R11 2N-1=-1:12 2R12 2N-1=-1:13 2R13 2N-1=-1:14 2R14 2N-1=-1:15 2R15 2N-1=-1:16 2R16 2N-1=-1:17 2R17 2N-1=-1:18 2R18 2N-1=-1:19 2R19 2N-1=-1:20 2R20 2N-1=0:20] HACT[2R1 hAct F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=-1:4 2R4 2N-1=-1:5 2R5 2N-1=-1:6 2R6 2N-1=-1:7 2R7 2N-1=-1:8 2R8 2N-1=-1:9 2R9 2N-1=-1:10 2R10 2N-1=-1:11 2R11 2N-1=-1:12 2R12 2N-1=-1:13 2R13 2N-1=-1:14 2R14 2N-1=-1:15 2R15 2N-1=-1:16 2R16 2N-1=-1:17 2R17 2N-1=-1:18 2R18 2N-1=-1:19 2R19 2N-1=-1:20 2R20 2N-1=0:20] OK[2R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDP1R')]
    procedure R4_NDP1R_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDP1R(1, 'OK'));
        Observer.Expect('cell', 'open[R1 2R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDP1R')]
    procedure R4_NDP1R_CA_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDP1R(1, 'CA'));
        Observer.Expect('cell', 'open[R1 2R1] CA[R1 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDP1R')]
    procedure R4_NDP1R_HACT_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDP1R(1, 'HACT,OK'));
        Observer.Expect('cell', 'open[R1 2R1] HACT[hAct R1 2R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDP1R')]
    procedure R4_NDP1R_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDP1R(2, 'OK'));
        Observer.Expect('cell', 'open[R1 R2 R1 2R2 2R1 2R2] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDP1R')]
    procedure R4_NDP1R_CA_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDP1R(2, 'CA'));
        Observer.Expect('cell', 'open[R1 R2 R1 2R2 2R1 2R2] CA[R1 2R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDP1R')]
    procedure R4_NDP1R_HACT_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDP1R(2, 'HACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R1 2R2 2R1 2R2] HACT[hAct R1 R2 R1 2R2 2R1 2R2] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDP1R')]
    procedure R4_NDP1R_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDP1R(3, 'OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R3 2R2 2R1 2R3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDP1R')]
    procedure R4_NDP1R_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDP1R(3, 'CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R3 2R2 2R1 2R3] CA[R1 2R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDP1R')]
    procedure R4_NDP1R_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDP1R(3, 'HACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R3 2R2 2R1 2R3] HACT[hAct R1 R2 R3 R1 2R3 2R2 2R1 2R3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDP1R')]
    procedure R4_NDP1R_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDP1R(20, 'OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R1 2R20 2R19 2R18 2R17 2R16 2R15 2R14 2R13 2R12 2R11 2R10 2R9 2R8 2R7 2R6 2R5 2R4 2R3 2R2 2R1 2R20] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDP1R')]
    procedure R4_NDP1R_CA_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDP1R(20, 'CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R1 2R20 2R19 2R18 2R17 2R16 2R15 2R14 2R13 2R12 2R11 2R10 2R9 2R8 2R7 2R6 2R5 2R4 2R3 2R2 2R1 2R20] CA[R1 2R20] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDP1R')]
    procedure R4_NDP1R_HACT_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDP1R(20, 'HACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R1 2R20 2R19 2R18 2R17 2R16 2R15 2R14 2R13 2R12 2R11 2R10 2R9 2R8 2R7 2R6 2R5 2R4 2R3 2R2 2R1 2R20] HACT[hAct R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R1 2R20 2R19 2R18 2R17 2R16 2R15 2R14 2R13 2R12 2R11 2R10 2R9 2R8 2R7 2R6 2R5 2R4 2R3 2R2 2R1 2R20] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNAP3R')]
    procedure R4_NAP3R_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNAP3R(3, 'OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNAP3R')]
    procedure R4_NAP3R_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNAP3R(3, 'CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] CA[F=:11 R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNAP3R')]
    procedure R4_NAP3R_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNAP3R(3, 'HACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] HACT[hAct F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNAP1R')]
    procedure R4_NAP1R_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNAP1R(3, 'OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNAP1R')]
    procedure R4_NAP1R_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNAP1R(3, 'CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] CA[R1 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNAP1R')]
    procedure R4_NAP1R_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNAP1R(3, 'HACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R1 2R2 2R3 2R1] HACT[hAct R1 R2 R3 R1 2R1 2R2 2R3 2R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;
}

// Second codeunit of this file: the first call on the second part after the plain open (First, Previous, Next, Last, GoToKey,
// SetValue, value read, part action, SetValue on the linking field), then OK or Cancel. No call reads anything by itself; a part
// action, OK and Cancel run the pending read for the row the part then stands on. 2sel is SetSelectionFilter in a part action.

// local object: the linked part with the PartSel action; its Editable and triggers are what is measured
page 76663 "LT R4N NDPP3E P"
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

// local object: the linked part with the PartSel action; its Editable and triggers are what is measured
page 76664 "LT R4N NDPP3E P2"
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
page 76665 "LT R4N NDPP3E H"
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
            part(Lines; "LT R4N NDPP3E P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R4N NDPP3E P2")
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

// local object: the linked part with the PartSel action; its Editable and triggers are what is measured
page 76666 "LT R4N NDPP3R P"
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

// local object: the linked part with the PartSel action; its Editable and triggers are what is measured
page 76667 "LT R4N NDPP3R P2"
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
page 76668 "LT R4N NDPP3R H"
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
            part(Lines; "LT R4N NDPP3R P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R4N NDPP3R P2")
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

// local object: the linked part with the PartSel action; its Editable and triggers are what is measured
page 76669 "LT R4N NDPP2E P"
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

// local object: the linked part with the PartSel action; its Editable and triggers are what is measured
page 76738 "LT R4N NDPP2E P2"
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
page 76739 "LT R4N NDPP2E H"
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
            part(Lines; "LT R4N NDPP2E P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R4N NDPP2E P2")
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

// local object: the linked part with the PartSel action; its Editable and triggers are what is measured
page 76740 "LT R4N NDPP2R P"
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

// local object: the linked part with the PartSel action; its Editable and triggers are what is measured
page 76741 "LT R4N NDPP2R P2"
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
page 76742 "LT R4N NDPP2R H"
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
            part(Lines; "LT R4N NDPP2R P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R4N NDPP2R P2")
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

// local object: the linked part with the PartSel action; its Editable and triggers are what is measured
page 76743 "LT R4N NDPP1E P"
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

// local object: the linked part with the PartSel action; its Editable and triggers are what is measured
page 76744 "LT R4N NDPP1E P2"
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
page 76745 "LT R4N NDPP1E H"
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
            part(Lines; "LT R4N NDPP1E P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R4N NDPP1E P2")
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

// local object: the linked part with the PartSel action; its Editable and triggers are what is measured
page 76746 "LT R4N NAPP3E P"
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

// local object: the linked part with the PartSel action; its Editable and triggers are what is measured
page 76747 "LT R4N NAPP3E P2"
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
page 76748 "LT R4N NAPP3E H"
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
            part(Lines; "LT R4N NAPP3E P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
            part(Lines2; "LT R4N NAPP3E P2")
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

// local object: the first call on the second linked part after the plain open
codeunit 76023 "SFR4 First Call Part Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;
        RowCount: Integer;

    [ModalPageHandler]
    procedure ModalHandlerNDPP3E(var Host: TestPage "LT R4N NDPP3E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlayNDPP3E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlayNDPP3E(var Host: TestPage "LT R4N NDPP3E H"; Step: Text; var Res: Text)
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
            'PSET2':
                if not TrySet2NDPP3E(Host) then
                    Res := '!' + GetLastErrorText();
        end;
    end;

    [TryFunction]
    local procedure TrySet2NDPP3E(var Host: TestPage "LT R4N NDPP3E H")
    begin
        Host.Lines2.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TrySetNDPP3E(var Host: TestPage "LT R4N NDPP3E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalNDPP3E(var Host: Page "LT R4N NDPP3E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelNDPP3E(var Host: Page "LT R4N NDPP3E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetNDPP3E(var Host: Page "LT R4N NDPP3E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunNDPP3E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N NDPP3E H";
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
            if TryRunModalNDPP3E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelNDPP3E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetNDPP3E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandlerNDPP3R(var Host: TestPage "LT R4N NDPP3R H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlayNDPP3R(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlayNDPP3R(var Host: TestPage "LT R4N NDPP3R H"; Step: Text; var Res: Text)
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
            'PSET2':
                if not TrySet2NDPP3R(Host) then
                    Res := '!' + GetLastErrorText();
        end;
    end;

    [TryFunction]
    local procedure TrySet2NDPP3R(var Host: TestPage "LT R4N NDPP3R H")
    begin
        Host.Lines2.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TrySetNDPP3R(var Host: TestPage "LT R4N NDPP3R H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalNDPP3R(var Host: Page "LT R4N NDPP3R H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelNDPP3R(var Host: Page "LT R4N NDPP3R H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetNDPP3R(var Host: Page "LT R4N NDPP3R H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunNDPP3R(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N NDPP3R H";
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
            if TryRunModalNDPP3R(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelNDPP3R(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetNDPP3R(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandlerNDPP2E(var Host: TestPage "LT R4N NDPP2E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlayNDPP2E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlayNDPP2E(var Host: TestPage "LT R4N NDPP2E H"; Step: Text; var Res: Text)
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
            'PSET2':
                if not TrySet2NDPP2E(Host) then
                    Res := '!' + GetLastErrorText();
        end;
    end;

    [TryFunction]
    local procedure TrySet2NDPP2E(var Host: TestPage "LT R4N NDPP2E H")
    begin
        Host.Lines2.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TrySetNDPP2E(var Host: TestPage "LT R4N NDPP2E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalNDPP2E(var Host: Page "LT R4N NDPP2E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelNDPP2E(var Host: Page "LT R4N NDPP2E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetNDPP2E(var Host: Page "LT R4N NDPP2E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunNDPP2E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N NDPP2E H";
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
            if TryRunModalNDPP2E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelNDPP2E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetNDPP2E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandlerNDPP2R(var Host: TestPage "LT R4N NDPP2R H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlayNDPP2R(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlayNDPP2R(var Host: TestPage "LT R4N NDPP2R H"; Step: Text; var Res: Text)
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
            'PSET2':
                if not TrySet2NDPP2R(Host) then
                    Res := '!' + GetLastErrorText();
        end;
    end;

    [TryFunction]
    local procedure TrySet2NDPP2R(var Host: TestPage "LT R4N NDPP2R H")
    begin
        Host.Lines2.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TrySetNDPP2R(var Host: TestPage "LT R4N NDPP2R H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalNDPP2R(var Host: Page "LT R4N NDPP2R H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelNDPP2R(var Host: Page "LT R4N NDPP2R H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetNDPP2R(var Host: Page "LT R4N NDPP2R H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunNDPP2R(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N NDPP2R H";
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
            if TryRunModalNDPP2R(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelNDPP2R(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetNDPP2R(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandlerNDPP1E(var Host: TestPage "LT R4N NDPP1E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlayNDPP1E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlayNDPP1E(var Host: TestPage "LT R4N NDPP1E H"; Step: Text; var Res: Text)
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
            'PSET2':
                if not TrySet2NDPP1E(Host) then
                    Res := '!' + GetLastErrorText();
        end;
    end;

    [TryFunction]
    local procedure TrySet2NDPP1E(var Host: TestPage "LT R4N NDPP1E H")
    begin
        Host.Lines2.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TrySetNDPP1E(var Host: TestPage "LT R4N NDPP1E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalNDPP1E(var Host: Page "LT R4N NDPP1E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelNDPP1E(var Host: Page "LT R4N NDPP1E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetNDPP1E(var Host: Page "LT R4N NDPP1E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunNDPP1E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N NDPP1E H";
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
            if TryRunModalNDPP1E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelNDPP1E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetNDPP1E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandlerNAPP3E(var Host: TestPage "LT R4N NAPP3E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlayNAPP3E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlayNAPP3E(var Host: TestPage "LT R4N NAPP3E H"; Step: Text; var Res: Text)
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
            'PSET2':
                if not TrySet2NAPP3E(Host) then
                    Res := '!' + GetLastErrorText();
        end;
    end;

    [TryFunction]
    local procedure TrySet2NAPP3E(var Host: TestPage "LT R4N NAPP3E H")
    begin
        Host.Lines2.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TrySetNAPP3E(var Host: TestPage "LT R4N NAPP3E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalNAPP3E(var Host: Page "LT R4N NAPP3E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelNAPP3E(var Host: Page "LT R4N NAPP3E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetNAPP3E(var Host: Page "LT R4N NAPP3E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunNAPP3E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R4N Data";
        Row: Record "LT R4N Head";
        Host: Page "LT R4N NAPP3E H";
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
            if TryRunModalNAPP3E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelNAPP3E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetNAPP3E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP3E')]
    procedure R4_NDPP3E_FIRST2_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP3E(3, 'FIRST2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] FIRST2=1[] SEL2[2R3 2sel 2=1~Doc: S1, Line No.: 3 2R3 2F=<:13 2R3 2N1=1:2 2R2 2N1=1:1 2R1 2N1=0:1 2R3 2N-1=0:3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP3E')]
    procedure R4_NDPP3E_PREV2_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP3E(3, 'PREV2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] PREV2=1[] SEL2[2R2 2R2 2sel 2=1~Doc: S1, Line No.: 2 2R2 2F=<:12 2R2 2N1=1:1 2R1 2N1=0:1 2R2 2N-1=-1:3 2R3 2N-1=0:3] OK[2R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP3E')]
    procedure R4_NDPP3E_NEXT2_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP3E(3, 'NEXT2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] NEXT2=1[] SEL2[2R0 2sel 2=0~Doc: '''', Line No.: 0 2R1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP3E')]
    procedure R4_NDPP3E_LAST2_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP3E(3, 'LAST2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] LAST2=1[] SEL2[2R1 2R1 2sel 2=1~Doc: S1, Line No.: 1 2R1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] OK[2R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP3E')]
    procedure R4_NDPP3E_GTKF_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP3E(3, 'GTKF,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] GTKF=1[] SEL2[2R1 2R1 2sel 2=1~Doc: S1, Line No.: 1 2R1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] OK[2R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP3E')]
    procedure R4_NDPP3E_GTKM_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP3E(3, 'GTKM,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] GTKM=1[] SEL2[2R2 2R2 2sel 2=1~Doc: S1, Line No.: 2 2R2 2F=<:12 2R2 2N1=1:1 2R1 2N1=0:1 2R2 2N-1=-1:3 2R3 2N-1=0:3] OK[2R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP3E')]
    procedure R4_NDPP3E_GTKL_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP3E(3, 'GTKL,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] GTKL=1[] SEL2[2R3 2sel 2=1~Doc: S1, Line No.: 3 2R3 2F=<:13 2R3 2N1=1:2 2R2 2N1=1:1 2R1 2N1=0:1 2R3 2N-1=0:3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP3E')]
    procedure R4_NDPP3E_PSET2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP3E(3, 'PSET2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] PSET2[] OK[2R1 F=:11 R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP3E')]
    procedure R4_NDPP3E_V2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP3E(3, 'V2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] V2=1[] OK[2R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP3E')]
    procedure R4_NDPP3E_PACT2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP3E(3, 'PACT2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] PACT2[2R1 2R1 2pAct 2R1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] OK[2R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP3E')]
    procedure R4_NDPP3E_SLNK_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP3E(3, 'SLNK,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] SLNK[F=><:151 R51 N1=1:52 R52 N1=1:100 R100 N1=0:100 R51 N-1=0:51 2F=><:151 2R51 2N1=0:51 2N-1=-1:52 2R52 2N-1=-1:100 2R100 2N-1=0:100] OK[2R51] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP3R')]
    procedure R4_NDPP3R_FIRST2_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP3R(3, 'FIRST2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] FIRST2=1[] SEL2[2R3 2sel 2=1~Doc: S1, Line No.: 3 2R3 2F=<:13 2R3 2N1=1:2 2R2 2N1=1:1 2R1 2N1=0:1 2R3 2N-1=0:3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP3R')]
    procedure R4_NDPP3R_NEXT2_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP3R(3, 'NEXT2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] NEXT2=0[] SEL2[2R1 2R1 2sel 2=1~Doc: S1, Line No.: 1 2R1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] OK[2R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP3R')]
    procedure R4_NDPP3R_GTKL_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP3R(3, 'GTKL,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] GTKL=1[] SEL2[2R3 2sel 2=1~Doc: S1, Line No.: 3 2R3 2F=<:13 2R3 2N1=1:2 2R2 2N1=1:1 2R1 2N1=0:1 2R3 2N-1=0:3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP3R')]
    procedure R4_NDPP3R_PACT2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP3R(3, 'PACT2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] PACT2[2R1 2R1 2pAct 2R1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] OK[2R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP2E')]
    procedure R4_NDPP2E_FIRST2_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP2E(3, 'FIRST2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=0:3 N-1=0:1 2F=><:11 2N1=0:1 2N-1=-1:2 2N-1=-1:3 2N-1=0:3] FIRST2=1[] SEL2[2sel 2=1~Doc: S1, Line No.: 3 2F=<:13 2N1=1:2 2N1=1:1 2N1=0:1 2N-1=0:3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP2E')]
    procedure R4_NDPP2E_PREV2_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP2E(3, 'PREV2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=0:3 N-1=0:1 2F=><:11 2N1=0:1 2N-1=-1:2 2N-1=-1:3 2N-1=0:3] PREV2=1[] SEL2[2sel 2=1~Doc: S1, Line No.: 2 2F=<:12 2N1=1:1 2N1=0:1 2N-1=-1:3 2N-1=0:3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP2E')]
    procedure R4_NDPP2E_GTKL_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP2E(3, 'GTKL,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=0:3 N-1=0:1 2F=><:11 2N1=0:1 2N-1=-1:2 2N-1=-1:3 2N-1=0:3] GTKL=1[] SEL2[2sel 2=1~Doc: S1, Line No.: 3 2F=<:13 2N1=1:2 2N1=1:1 2N1=0:1 2N-1=0:3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP2E')]
    procedure R4_NDPP2E_V2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP2E(3, 'V2,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=0:3 N-1=0:1 2F=><:11 2N1=0:1 2N-1=-1:2 2N-1=-1:3 2N-1=0:3] V2=1[] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP2E')]
    procedure R4_NDPP2E_PACT2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP2E(3, 'PACT2,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=0:3 N-1=0:1 2F=><:11 2N1=0:1 2N-1=-1:2 2N-1=-1:3 2N-1=0:3] PACT2[2pAct 2F=<:11 2N1=0:1 2N-1=-1:2 2N-1=-1:3 2N-1=0:3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP2E')]
    procedure R4_NDPP2E_PSET2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP2E(3, 'PSET2,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=0:3 N-1=0:1 2F=><:11 2N1=0:1 2N-1=-1:2 2N-1=-1:3 2N-1=0:3] PSET2[] OK[F=:11] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP2E')]
    procedure R4_NDPP2E_SLNK_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP2E(3, 'SLNK,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=0:3 N-1=0:1 2F=><:11 2N1=0:1 2N-1=-1:2 2N-1=-1:3 2N-1=0:3] SLNK[F=><:151 N1=1:52 N1=1:100 N1=0:100 N-1=0:51 2F=><:151 2N1=0:51 2N-1=-1:52 2N-1=-1:100 2N-1=0:100] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP2R')]
    procedure R4_NDPP2R_NEXT2_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP2R(3, 'NEXT2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 N1=1:2 N1=1:3 N1=0:3 N-1=0:1 2F=><:11 2N1=0:1 2N-1=-1:2 2N-1=-1:3 2N-1=0:3] NEXT2=0[] SEL2[2sel 2=1~Doc: S1, Line No.: 1 2F=<:11 2N1=0:1 2N-1=-1:2 2N-1=-1:3 2N-1=0:3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP1E')]
    procedure R4_NDPP1E_GTKM_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP1E(3, 'GTKM,SEL2,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R3 2R2 2R1 2R3] GTKM=1[] SEL2[2R2 2R2 2sel 2=1~Doc: S1, Line No.: 2 2R2 2R2 2R1 2R2 2R3] OK[2R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP1E')]
    procedure R4_NDPP1E_PACT2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP1E(3, 'PACT2,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R3 2R2 2R1 2R3] PACT2[2R3 2pAct 2R3 2R3 2R2 2R1 2R3] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP1E')]
    procedure R4_NDPP1E_PSET2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP1E(3, 'PSET2,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R3 2R2 2R1 2R3] PSET2[] OK[R3 R3 R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP1E')]
    procedure R4_NDPP1E_SLNK_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP1E(3, 'SLNK,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R3 2R2 2R1 2R3] SLNK[R51 R52 R100 R51 2R51 2R52 2R100] OK[2R51] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP1E')]
    procedure R4_NDPP1E_V2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP1E(3, 'V2,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1 2R3 2R2 2R1 2R3] V2=3[] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNAPP3E')]
    procedure R4_NAPP3E_NEXT2_SEL2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNAPP3E(3, 'NEXT2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] NEXT2=1[] SEL2[2R2 2R2 2sel 2=1~Doc: S1, Line No.: 2 2R2 2F=>:12 2R2 2N1=1:3 2R3 2N1=0:3 2R2 2N-1=-1:1 2R1 2N-1=0:1] OK[2R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNAPP3E')]
    procedure R4_NAPP3E_V2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNAPP3E(3, 'V2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] V2=1[] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNAPP3E')]
    procedure R4_NAPP3E_PACT2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNAPP3E(3, 'PACT2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] PACT2[2R1 2pAct 2R1 2F=>:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNAPP3E')]
    procedure R4_NAPP3E_PSET2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNAPP3E(3, 'PSET2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=1:2 2R2 2N1=1:3 2R3 2N1=0:3 2R1 2N-1=0:1] PSET2[] OK[F=:11 R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP3E')]
    procedure R4_NDPP3E_NEXT2_SEL2_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP3E(1, 'NEXT2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] NEXT2=1[] SEL2[2R0 2sel 2=0~Doc: '''', Line No.: 0 2R1 2F=<:11 2R1 2N1=0:1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP3E')]
    procedure R4_NDPP3E_PACT2_OK_1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP3E(1, 'PACT2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=0:1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=0:1] PACT2[2R1 2pAct 2R1 2F=<:11 2R1 2N1=0:1 2N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP3E')]
    procedure R4_NDPP3E_FIRST2_SEL2_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP3E(2, 'FIRST2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=0:2] FIRST2=1[] SEL2[2R2 2sel 2=1~Doc: S1, Line No.: 2 2R2 2F=<:12 2R2 2N1=1:1 2R1 2N1=0:1 2R2 2N-1=0:2] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP3E')]
    procedure R4_NDPP3E_LAST2_SEL2_OK_2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP3E(2, 'LAST2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=0:2 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=0:2] LAST2=1[] SEL2[2R1 2R1 2sel 2=1~Doc: S1, Line No.: 1 2R1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=0:2] OK[2R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP3E')]
    procedure R4_NDPP3E_LAST2_SEL2_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP3E(20, 'LAST2,SEL2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=-1:4 2R4 2N-1=-1:5 2R5 2N-1=-1:6 2R6 2N-1=-1:7 2R7 2N-1=-1:8 2R8 2N-1=-1:9 2R9 2N-1=-1:10 2R10 2N-1=-1:11 2R11 2N-1=-1:12 2R12 2N-1=-1:13 2R13 2N-1=-1:14 2R14 2N-1=-1:15 2R15 2N-1=-1:16 2R16 2N-1=-1:17 2R17 2N-1=-1:18 2R18 2N-1=-1:19 2R19 2N-1=-1:20 2R20 2N-1=0:20] LAST2=1[] SEL2[2R1 2R1 2sel 2=1~Doc: S1, Line No.: 1 2R1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=-1:4 2R4 2N-1=-1:5 2R5 2N-1=-1:6 2R6 2N-1=-1:7 2R7 2N-1=-1:8 2R8 2N-1=-1:9 2R9 2N-1=-1:10 2R10 2N-1=-1:11 2R11 2N-1=-1:12 2R12 2N-1=-1:13 2R13 2N-1=-1:14 2R14 2N-1=-1:15 2R15 2N-1=-1:16 2R16 2N-1=-1:17 2R17 2N-1=-1:18 2R18 2N-1=-1:19 2R19 2N-1=-1:20 2R20 2N-1=0:20] OK[2R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP3E')]
    procedure R4_NDPP3E_V2_OK_20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP3E(20, 'V2,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=1:4 R4 N1=1:5 R5 N1=1:6 R6 N1=1:7 R7 N1=1:8 R8 N1=1:9 R9 N1=1:10 R10 N1=1:11 R11 N1=1:12 R12 N1=1:13 R13 N1=1:14 R14 N1=1:15 R15 N1=1:16 R16 N1=1:17 R17 N1=1:18 R18 N1=1:19 R19 N1=1:20 R20 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=-1:4 2R4 2N-1=-1:5 2R5 2N-1=-1:6 2R6 2N-1=-1:7 2R7 2N-1=-1:8 2R8 2N-1=-1:9 2R9 2N-1=-1:10 2R10 2N-1=-1:11 2R11 2N-1=-1:12 2R12 2N-1=-1:13 2R13 2N-1=-1:14 2R14 2N-1=-1:15 2R15 2N-1=-1:16 2R16 2N-1=-1:17 2R17 2N-1=-1:18 2R18 2N-1=-1:19 2R19 2N-1=-1:20 2R20 2N-1=0:20] V2=1[] OK[2R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP3E')]
    procedure R4_NDPP3E_GTKM_SEL2_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP3E(3, 'GTKM,SEL2,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] GTKM=1[] SEL2[2R2 2R2 2sel 2=1~Doc: S1, Line No.: 2 2R2 2F=<:12 2R2 2N1=1:1 2R1 2N1=0:1 2R2 2N-1=-1:3 2R3 2N-1=0:3] CA[F=:11 R1 2R2 2F=:12 2R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP3E')]
    procedure R4_NDPP3E_NEXT2_SEL2_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP3E(3, 'NEXT2,SEL2,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] NEXT2=1[] SEL2[2R0 2sel 2=0~Doc: '''', Line No.: 0 2R1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] CA[F=:11 R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP3E')]
    procedure R4_NDPP3E_V2_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP3E(3, 'V2,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] V2=1[] CA[F=:11 R1 2R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP3R')]
    procedure R4_NDPP3R_FIRST2_SEL2_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP3R(3, 'FIRST2,SEL2,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] FIRST2=1[] SEL2[2R3 2sel 2=1~Doc: S1, Line No.: 3 2R3 2F=<:13 2R3 2N1=1:2 2R2 2N1=1:1 2R1 2N1=0:1 2R3 2N-1=0:3] CA[F=:11 R1 2F=:13 2R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP3R')]
    procedure R4_NDPP3R_GTKL_SEL2_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP3R(3, 'GTKL,SEL2,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] GTKL=1[] SEL2[2R3 2sel 2=1~Doc: S1, Line No.: 3 2R3 2F=<:13 2R3 2N1=1:2 2R2 2N1=1:1 2R1 2N1=0:1 2R3 2N-1=0:3] CA[F=:11 R1 2F=:13 2R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP3R')]
    procedure R4_NDPP3R_LAST2_SEL2_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP3R(3, 'LAST2,SEL2,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] LAST2=1[] SEL2[2R1 2R1 2sel 2=1~Doc: S1, Line No.: 1 2R1 2F=<:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] CA[F=:11 R1 2R1 2F=:11 2R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerNDPP3R')]
    procedure R4_NDPP3R_SLNK_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunNDPP3R(3, 'SLNK,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1 2F=><:11 2R1 2N1=0:1 2N-1=-1:2 2R2 2N-1=-1:3 2R3 2N-1=0:3] SLNK[F=><:151 R51 N1=1:52 R52 N1=1:100 R100 N1=0:100 R51 N-1=0:51 2F=><:151 2R51 2N1=0:51 2N-1=-1:52 2R52 2N-1=-1:100 2R100 2N-1=0:100] CA[F=:151 R51 2R51 2F=:151 2R51] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;
}
