// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-setselectionfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), SH Trace (53001); tables, parts and hosts LT R3N of SelectionFilterNoRowRound3Steps.al
// Probe (al-runner 12054, 12055): a ListPlus lookup page with a linked part, filtered by the test (F). Two steps after the filter, where the pair is not the sum of its steps; 3 rows.
//   A cell is one string: every step[log of the triggers it ran], then the result, sel{Count~GetFilters}, get{Cust/Doc/Line}
//   and saved=link/host Note/line with Note 7. F:trigger names: F/N = OnFindRecord/OnNextRecord, R = OnAfterGetRecord, 2 = second part.
//   Kinds: P3 = OnFindRecord, OnNextRecord and OnAfterGetRecord, P1 = OnAfterGetRecord alone; R = read-only, E = editable.
//   The name of a test says the kind, the steps and the row count. Measured twice on BC 28.5 with equal results.
// BC versions: 27-29

// local object: the driver of the cells of this topic
codeunit 76004 "LT R3N Pairs Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;
        RowCount: Integer;

    [ModalPageHandler]
    procedure ModalHandlerP3R(var Host: TestPage "LT R3N P3R H")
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

    local procedure PlayP3R(var Host: TestPage "LT R3N P3R H"; Step: Text; var Res: Text)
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
        end;
    end;

    [TryFunction]
    local procedure TrySetP3R(var Host: TestPage "LT R3N P3R H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalP3R(var Host: Page "LT R3N P3R H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelP3R(var Host: Page "LT R3N P3R H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetP3R(var Host: Page "LT R3N P3R H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunP3R(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R3N Data";
        Row: Record "LT R3N Head";
        Host: Page "LT R3N P3R H";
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
    procedure ModalHandlerP3E(var Host: TestPage "LT R3N P3E H")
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

    local procedure PlayP3E(var Host: TestPage "LT R3N P3E H"; Step: Text; var Res: Text)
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
        end;
    end;

    [TryFunction]
    local procedure TrySetP3E(var Host: TestPage "LT R3N P3E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalP3E(var Host: Page "LT R3N P3E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelP3E(var Host: Page "LT R3N P3E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetP3E(var Host: Page "LT R3N P3E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunP3E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R3N Data";
        Row: Record "LT R3N Head";
        Host: Page "LT R3N P3E H";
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
    procedure ModalHandlerP1R(var Host: TestPage "LT R3N P1R H")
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

    local procedure PlayP1R(var Host: TestPage "LT R3N P1R H"; Step: Text; var Res: Text)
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
        end;
    end;

    [TryFunction]
    local procedure TrySetP1R(var Host: TestPage "LT R3N P1R H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalP1R(var Host: Page "LT R3N P1R H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelP1R(var Host: Page "LT R3N P1R H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetP1R(var Host: Page "LT R3N P1R H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunP1R(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R3N Data";
        Row: Record "LT R3N Head";
        Host: Page "LT R3N P1R H";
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
    procedure ModalHandlerP1E(var Host: TestPage "LT R3N P1E H")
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

    local procedure PlayP1E(var Host: TestPage "LT R3N P1E H"; Step: Text; var Res: Text)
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
        end;
    end;

    [TryFunction]
    local procedure TrySetP1E(var Host: TestPage "LT R3N P1E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalP1E(var Host: Page "LT R3N P1E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelP1E(var Host: Page "LT R3N P1E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetP1E(var Host: Page "LT R3N P1E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunP1E(Rows: Integer; Script: Text): Text
    var
        Data: Codeunit "LT R3N Data";
        Row: Record "LT R3N Head";
        Host: Page "LT R3N P1E H";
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
    procedure R3_P3R_F_F2_SLNK_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,F*,SLNK,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] F*[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] SLNK[F=><:151 R51 N1=1:52 R52 N1=1:100 R100 N1=0:100 R51 N-1=0:51] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_NEXT_NEXT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,NEXT,NEXT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] NEXT=1[] NEXT=1[] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_NEXT_NEXT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,NEXT,NEXT,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] NEXT=1[] NEXT=1[] CA[F=:13 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_NEXT_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,NEXT,HACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] NEXT=1[] HACT[R2 hAct F=>:12 R2 N1=1:3 R3 N1=0:3 R2 N-1=-1:1 R1 N-1=0:1] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_NEXT_HACT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,NEXT,HACT,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] NEXT=1[] HACT[R2 hAct F=>:12 R2 N1=1:3 R3 N1=0:3 R2 N-1=-1:1 R1 N-1=0:1] CA[R2 F=:12 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_NEXT_PACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,NEXT,PACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] NEXT=1[] PACT[R2 R2 pAct R2 F=>:12 R2 N1=1:3 R3 N1=0:3 R2 N-1=-1:1 R1 N-1=0:1] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_NEXT_PACT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,NEXT,PACT,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] NEXT=1[] PACT[R2 R2 pAct R2 F=>:12 R2 N1=1:3 R3 N1=0:3 R2 N-1=-1:1 R1 N-1=0:1] CA[R2 F=:12 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_LAST_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,LAST,HACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] LAST=1[] HACT[hAct F=>:13 R3 N1=0:3 N-1=-1:2 R2 N-1=-1:1 R1 N-1=0:1] OK[R3] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_LAST_HACT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,LAST,HACT,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] LAST=1[] HACT[hAct F=>:13 R3 N1=0:3 N-1=-1:2 R2 N-1=-1:1 R1 N-1=0:1] CA[R3 F=:13 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_LAST_PACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,LAST,PACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] LAST=1[] PACT[R3 pAct R3 F=>:13 R3 N1=0:3 N-1=-1:2 R2 N-1=-1:1 R1 N-1=0:1] OK[R3] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_LAST_PACT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,LAST,PACT,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] LAST=1[] PACT[R3 pAct R3 F=>:13 R3 N1=0:3 N-1=-1:2 R2 N-1=-1:1 R1 N-1=0:1] CA[R3 F=:13 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_LAST_M_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,LAST,M,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] LAST=1[] M[hVal] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_LAST_M_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,LAST,M,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] LAST=1[] M[hVal] CA[F=:13 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_HACT_LAST_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,HACT,LAST,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] HACT[R1 hAct F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] LAST=1[] OK[R3] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_HACT_LAST_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,HACT,LAST,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] HACT[R1 hAct F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] LAST=1[] CA[R3 F=:13 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_HACT_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,HACT,HACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] HACT[R1 hAct F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] HACT[hAct F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_HACT_PACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,HACT,PACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] HACT[R1 hAct F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] PACT[R1 pAct R1 F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_HACT_M_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,HACT,M,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] HACT[R1 hAct F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] M[hVal] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_HACT_M_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,HACT,M,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] HACT[R1 hAct F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] M[hVal] CA[F=:11 R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_PACT_LAST_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,PACT,LAST,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] PACT[R1 R1 pAct R1 F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] LAST=1[] OK[R3] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_PACT_LAST_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,PACT,LAST,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] PACT[R1 R1 pAct R1 F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] LAST=1[] CA[R3 F=:13 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_PACT_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,PACT,HACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] PACT[R1 R1 pAct R1 F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] HACT[hAct F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_PACT_PACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,PACT,PACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] PACT[R1 R1 pAct R1 F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] PACT[R1 pAct R1 F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_PACT_M_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,PACT,M,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] PACT[R1 R1 pAct R1 F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] M[hVal] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_PACT_M_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,PACT,M,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] PACT[R1 R1 pAct R1 F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] M[hVal] CA[F=:11 R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_SLNK_LAST_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,SLNK,LAST,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] SLNK[F=><:151 R51 N1=1:52 R52 N1=0:52 R51 N-1=0:51] LAST=1[] OK[R52] result=LookupOK after[] sel{1~Doc: S1, Line No.: 52} get{2/S1/52} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_SLNK_LAST_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,SLNK,LAST,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] SLNK[F=><:151 R51 N1=1:52 R52 N1=0:52 R51 N-1=0:51] LAST=1[] CA[R52 F=:152 R52] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 52} get{2/S1/52} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_SLNK_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,SLNK,HACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] SLNK[F=><:151 R51 N1=1:52 R52 N1=0:52 R51 N-1=0:51] HACT[hAct F=>:151 R51 N1=1:52 R52 N1=0:52 R51 N-1=0:51] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_SLNK_PACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,SLNK,PACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] SLNK[F=><:151 R51 N1=1:52 R52 N1=0:52 R51 N-1=0:51] PACT[R51 pAct R51 F=>:151 R51 N1=1:52 R52 N1=0:52 R51 N-1=0:51] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_SLNK_M_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,SLNK,M,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] SLNK[F=><:151 R51 N1=1:52 R52 N1=0:52 R51 N-1=0:51] M[hVal] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_SLNK_M_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,SLNK,M,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] SLNK[F=><:151 R51 N1=1:52 R52 N1=0:52 R51 N-1=0:51] M[hVal] CA[F=:151 R51] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3R')]
    procedure R3_P3R_F_SLNK_SLNK_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3R(3, 'F,SLNK,SLNK,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] SLNK[F=><:151 R51 N1=1:52 R52 N1=0:52 R51 N-1=0:51] SLNK[] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_F2_SLNK_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,F*,SLNK,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] F*[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] SLNK[F=><:151 R51 N1=1:52 R52 N1=1:100 R100 N1=0:100 R51 N-1=0:51] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_NEXT_NEXT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,NEXT,NEXT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] NEXT=1[] NEXT=1[] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_NEXT_NEXT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,NEXT,NEXT,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] NEXT=1[] NEXT=1[] CA[F=:13 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_NEXT_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,NEXT,HACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] NEXT=1[] HACT[R2 hAct F=>:12 R2 N1=1:3 R3 N1=0:3 R2 N-1=-1:1 R1 N-1=0:1] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_NEXT_HACT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,NEXT,HACT,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] NEXT=1[] HACT[R2 hAct F=>:12 R2 N1=1:3 R3 N1=0:3 R2 N-1=-1:1 R1 N-1=0:1] CA[R2 F=:12 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_NEXT_PACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,NEXT,PACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] NEXT=1[] PACT[R2 R2 pAct R2 F=>:12 R2 N1=1:3 R3 N1=0:3 R2 N-1=-1:1 R1 N-1=0:1] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_NEXT_PACT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,NEXT,PACT,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] NEXT=1[] PACT[R2 R2 pAct R2 F=>:12 R2 N1=1:3 R3 N1=0:3 R2 N-1=-1:1 R1 N-1=0:1] CA[R2 F=:12 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_LAST_NEXT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,LAST,NEXT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] LAST=1[] NEXT=1[] OK[] result=LookupOK after[] sel{0~Doc: S1, Line No.: 0} get{0/S1/0} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_LAST_NEXT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,LAST,NEXT,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] LAST=1[] NEXT=1[] CA[] result=LookupCancel after[] sel{0~Doc: S1, Line No.: 0} get{0/S1/0} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_LAST_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,LAST,HACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] LAST=1[] HACT[R3 hAct F=>:13 R3 N1=0:3 N-1=-1:2 R2 N-1=-1:1 R1 N-1=0:1] OK[R3] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_LAST_HACT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,LAST,HACT,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] LAST=1[] HACT[R3 hAct F=>:13 R3 N1=0:3 N-1=-1:2 R2 N-1=-1:1 R1 N-1=0:1] CA[R3 F=:13 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_LAST_PACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,LAST,PACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] LAST=1[] PACT[R3 R3 pAct R3 F=>:13 R3 N1=0:3 N-1=-1:2 R2 N-1=-1:1 R1 N-1=0:1] OK[R3] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_LAST_PACT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,LAST,PACT,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] LAST=1[] PACT[R3 R3 pAct R3 F=>:13 R3 N1=0:3 N-1=-1:2 R2 N-1=-1:1 R1 N-1=0:1] CA[R3 F=:13 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_HACT_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,HACT,HACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] HACT[R1 hAct F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] HACT[hAct F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_HACT_PACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,HACT,PACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] HACT[R1 hAct F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] PACT[R1 pAct R1 F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_HACT_M_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,HACT,M,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] HACT[R1 hAct F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] M[hVal] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_HACT_M_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,HACT,M,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] HACT[R1 hAct F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] M[hVal] CA[F=:11 R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_PACT_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,PACT,HACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] PACT[R1 R1 pAct R1 F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] HACT[hAct F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_PACT_PACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,PACT,PACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] PACT[R1 R1 pAct R1 F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] PACT[R1 pAct R1 F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_PACT_M_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,PACT,M,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] PACT[R1 R1 pAct R1 F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] M[hVal] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_PACT_M_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,PACT,M,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] PACT[R1 R1 pAct R1 F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] M[hVal] CA[F=:11 R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_SLNK_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,SLNK,HACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] SLNK[F=><:151 R51 N1=1:52 R52 N1=0:52 R51 N-1=0:51] HACT[hAct F=>:151 R51 N1=1:52 R52 N1=0:52 R51 N-1=0:51] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_SLNK_PACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,SLNK,PACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] SLNK[F=><:151 R51 N1=1:52 R52 N1=0:52 R51 N-1=0:51] PACT[R51 pAct R51 F=>:151 R51 N1=1:52 R52 N1=0:52 R51 N-1=0:51] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_SLNK_M_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,SLNK,M,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] SLNK[F=><:151 R51 N1=1:52 R52 N1=0:52 R51 N-1=0:51] M[hVal] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_SLNK_M_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,SLNK,M,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] SLNK[F=><:151 R51 N1=1:52 R52 N1=0:52 R51 N-1=0:51] M[hVal] CA[F=:151 R51] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_SLNK_SLNK_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,SLNK,SLNK,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] SLNK[F=><:151 R51 N1=1:52 R52 N1=0:52 R51 N-1=0:51] SLNK[] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_PSET_F2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,PSET,F*,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] PSET[] F*[R1 F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_PSET_NEXT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,PSET,NEXT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] PSET[] NEXT=1[R1] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_PSET_LAST_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,PSET,LAST,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] PSET[] LAST=1[R1] OK[R3] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_PSET_M_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,PSET,M,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] PSET[] M[R1 hVal] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_PSET_M_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,PSET,M,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] PSET[] M[R1 hVal] CA[F=:11 R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_PSET_SFLD_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,PSET,SFLD,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] PSET[] SFLD[R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/5/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_PSET_SFLD_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,PSET,SFLD,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] PSET[] SFLD[R1] CA[F=:11 R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/5/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP3E')]
    procedure R3_P3E_F_PSET_SLNK_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP3E(3, 'F,PSET,SLNK,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] PSET[] SLNK[R1 F=><:151 R51 N1=1:52 R52 N1=0:52 R51 N-1=0:51] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_F2_SLNK_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,F*,SLNK,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] F*[R1 R2 R3] SLNK[R51 R52 R100 R51] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_NEXT_NEXT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,NEXT,NEXT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] NEXT=1[] NEXT=1[] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_NEXT_NEXT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,NEXT,NEXT,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] NEXT=1[] NEXT=1[] CA[R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_NEXT_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,NEXT,HACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] NEXT=1[] HACT[R2 hAct R2 R3 R2 R1] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_NEXT_HACT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,NEXT,HACT,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] NEXT=1[] HACT[R2 hAct R2 R3 R2 R1] CA[R2 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_NEXT_PACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,NEXT,PACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] NEXT=1[] PACT[R2 R2 pAct R2 R2 R3 R2 R1] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_NEXT_PACT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,NEXT,PACT,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] NEXT=1[] PACT[R2 R2 pAct R2 R2 R3 R2 R1] CA[R2 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_LAST_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,LAST,HACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] LAST=1[] HACT[hAct R3 R2 R1] OK[R3] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_LAST_HACT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,LAST,HACT,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] LAST=1[] HACT[hAct R3 R2 R1] CA[R3 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_LAST_PACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,LAST,PACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] LAST=1[] PACT[R3 pAct R3 R3 R2 R1] OK[R3] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_LAST_PACT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,LAST,PACT,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] LAST=1[] PACT[R3 pAct R3 R3 R2 R1] CA[R3 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_LAST_M_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,LAST,M,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] LAST=1[] M[hVal] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_LAST_M_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,LAST,M,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] LAST=1[] M[hVal] CA[R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_HACT_LAST_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,HACT,LAST,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] HACT[R1 hAct R1 R2 R3 R1] LAST=1[] OK[R3] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_HACT_LAST_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,HACT,LAST,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] HACT[R1 hAct R1 R2 R3 R1] LAST=1[] CA[R3 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_HACT_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,HACT,HACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] HACT[R1 hAct R1 R2 R3 R1] HACT[hAct R1 R2 R3 R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_HACT_PACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,HACT,PACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] HACT[R1 hAct R1 R2 R3 R1] PACT[R1 pAct R1 R1 R2 R3 R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_HACT_M_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,HACT,M,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] HACT[R1 hAct R1 R2 R3 R1] M[hVal] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_HACT_M_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,HACT,M,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] HACT[R1 hAct R1 R2 R3 R1] M[hVal] CA[R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_PACT_LAST_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,PACT,LAST,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] PACT[R1 R1 pAct R1 R1 R2 R3 R1] LAST=1[] OK[R3] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_PACT_LAST_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,PACT,LAST,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] PACT[R1 R1 pAct R1 R1 R2 R3 R1] LAST=1[] CA[R3 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_PACT_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,PACT,HACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] PACT[R1 R1 pAct R1 R1 R2 R3 R1] HACT[hAct R1 R2 R3 R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_PACT_PACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,PACT,PACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] PACT[R1 R1 pAct R1 R1 R2 R3 R1] PACT[R1 pAct R1 R1 R2 R3 R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_PACT_M_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,PACT,M,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] PACT[R1 R1 pAct R1 R1 R2 R3 R1] M[hVal] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_PACT_M_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,PACT,M,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] PACT[R1 R1 pAct R1 R1 R2 R3 R1] M[hVal] CA[R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_SLNK_LAST_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,SLNK,LAST,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] SLNK[R51 R52 R51] LAST=1[] OK[R52] result=LookupOK after[] sel{1~Doc: S1, Line No.: 52} get{2/S1/52} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_SLNK_LAST_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,SLNK,LAST,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] SLNK[R51 R52 R51] LAST=1[] CA[R52 R52] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 52} get{2/S1/52} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_SLNK_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,SLNK,HACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] SLNK[R51 R52 R51] HACT[hAct R51 R52 R51] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_SLNK_PACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,SLNK,PACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] SLNK[R51 R52 R51] PACT[R51 pAct R51 R51 R52 R51] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_SLNK_M_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,SLNK,M,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] SLNK[R51 R52 R51] M[hVal] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_SLNK_M_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,SLNK,M,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] SLNK[R51 R52 R51] M[hVal] CA[R51] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1R')]
    procedure R3_P1R_F_SLNK_SLNK_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1R(3, 'F,SLNK,SLNK,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] SLNK[R51 R52 R51] SLNK[] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_F2_SLNK_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,F*,SLNK,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] F*[R1 R2 R3] SLNK[R51 R52 R100 R51] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_NEXT_NEXT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,NEXT,NEXT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] NEXT=1[] NEXT=1[] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_NEXT_NEXT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,NEXT,NEXT,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] NEXT=1[] NEXT=1[] CA[R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_NEXT_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,NEXT,HACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] NEXT=1[] HACT[R2 hAct R2 R3 R2 R1] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_NEXT_HACT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,NEXT,HACT,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] NEXT=1[] HACT[R2 hAct R2 R3 R2 R1] CA[R2 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_NEXT_PACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,NEXT,PACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] NEXT=1[] PACT[R2 R2 pAct R2 R2 R3 R2 R1] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_NEXT_PACT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,NEXT,PACT,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] NEXT=1[] PACT[R2 R2 pAct R2 R2 R3 R2 R1] CA[R2 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_LAST_NEXT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,LAST,NEXT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] LAST=1[] NEXT=1[] OK[] result=LookupOK after[] sel{0~Doc: S1, Line No.: 0} get{0/S1/0} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_LAST_NEXT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,LAST,NEXT,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] LAST=1[] NEXT=1[] CA[] result=LookupCancel after[] sel{0~Doc: S1, Line No.: 0} get{0/S1/0} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_LAST_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,LAST,HACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] LAST=1[] HACT[R3 hAct R3 R2 R1] OK[R3] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_LAST_HACT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,LAST,HACT,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] LAST=1[] HACT[R3 hAct R3 R2 R1] CA[R3 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_LAST_PACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,LAST,PACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] LAST=1[] PACT[R3 R3 pAct R3 R3 R2 R1] OK[R3] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_LAST_PACT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,LAST,PACT,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] LAST=1[] PACT[R3 R3 pAct R3 R3 R2 R1] CA[R3 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_HACT_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,HACT,HACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] HACT[R1 hAct R1 R2 R3 R1] HACT[hAct R1 R2 R3 R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_HACT_PACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,HACT,PACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] HACT[R1 hAct R1 R2 R3 R1] PACT[R1 pAct R1 R1 R2 R3 R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_HACT_M_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,HACT,M,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] HACT[R1 hAct R1 R2 R3 R1] M[hVal] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_HACT_M_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,HACT,M,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] HACT[R1 hAct R1 R2 R3 R1] M[hVal] CA[R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_PACT_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,PACT,HACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] PACT[R1 R1 pAct R1 R1 R2 R3 R1] HACT[hAct R1 R2 R3 R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_PACT_PACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,PACT,PACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] PACT[R1 R1 pAct R1 R1 R2 R3 R1] PACT[R1 pAct R1 R1 R2 R3 R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_PACT_M_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,PACT,M,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] PACT[R1 R1 pAct R1 R1 R2 R3 R1] M[hVal] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_PACT_M_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,PACT,M,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] PACT[R1 R1 pAct R1 R1 R2 R3 R1] M[hVal] CA[R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_SLNK_HACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,SLNK,HACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] SLNK[R51 R52 R51] HACT[hAct R51 R52 R51] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_SLNK_PACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,SLNK,PACT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] SLNK[R51 R52 R51] PACT[R51 pAct R51 R51 R52 R51] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_SLNK_M_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,SLNK,M,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] SLNK[R51 R52 R51] M[hVal] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_SLNK_M_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,SLNK,M,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] SLNK[R51 R52 R51] M[hVal] CA[R51] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_SLNK_SLNK_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,SLNK,SLNK,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] SLNK[R51 R52 R51] SLNK[] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_PSET_F2_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,PSET,F*,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] PSET[] F*[R1 R1 R2 R3] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_PSET_NEXT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,PSET,NEXT,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] PSET[] NEXT=1[R1] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_PSET_LAST_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,PSET,LAST,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] PSET[] LAST=1[R1] OK[R3] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_PSET_M_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,PSET,M,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] PSET[] M[R1 hVal] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_PSET_M_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,PSET,M,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] PSET[] M[R1 hVal] CA[R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_PSET_SFLD_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,PSET,SFLD,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] PSET[] SFLD[R1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/5/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_PSET_SFLD_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,PSET,SFLD,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] PSET[] SFLD[R1] CA[R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/5/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerP1E')]
    procedure R3_P1E_F_PSET_SLNK_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunP1E(3, 'F,PSET,SLNK,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] PSET[] SLNK[R1 R51 R52 R51] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/1');
        Observer.Verify();
    end;
}
