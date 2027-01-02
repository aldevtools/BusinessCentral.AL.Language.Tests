// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-setselectionfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), SH Trace (53001); the LT R4N tables, data codeunit and pages of the SelectionFilterNoRowRound4*.al files
// Probe (al-runner 12054, 12055): a ListPlus lookup page with a linked part, filtered by the test (F) unless said otherwise.
// Rule of this file:
//   Chains of 3 and 4 calls: the log of a chain is the sum of the logs of its steps, with the pending read of a typed row run
//   by the next call that goes to a row or sets a host value. First on row 1 after a second filter runs nothing.
//   NEXT off the last row of an editable part goes to the new line.
//   A cell is one string: every step[log of the triggers it ran], then the result, sel{Count~GetFilters}, get{Cust/Doc/Line}
//   and saved=link/host Note/line with Note 7. F:trigger names: F/N = OnFindRecord/OnNextRecord, R = OnAfterGetRecord, 2 = second part.
//   Kinds: P3 = OnFindRecord, OnNextRecord and OnAfterGetRecord, P2 = the first two, P1 = OnAfterGetRecord alone; R = read-only,
//   E = editable. The name of a test says the kind, the steps and the row count.
//   Measured on BC 28.5 in standalone apps, two equal runs; 27.5 and 29.0 compiled only.
// BC versions: 27-29

// local object: the driver of the cells of this group
codeunit 76022 "SFR4 Call Chain Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Steps: List of [Text];
        Obs: Text;
        RowCount: Integer;

    [ModalPageHandler]
    procedure ModalHandlerCP3E(var Host: TestPage "LT R4N BP3E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlayCP3E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlayCP3E(var Host: TestPage "LT R4N BP3E H"; Step: Text; var Res: Text)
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
    local procedure TrySetCP3E(var Host: TestPage "LT R4N BP3E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalCP3E(var Host: Page "LT R4N BP3E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelCP3E(var Host: Page "LT R4N BP3E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetCP3E(var Host: Page "LT R4N BP3E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunCP3E(Rows: Integer; Script: Text): Text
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
            if TryRunModalCP3E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelCP3E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetCP3E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;
    [ModalPageHandler]
    procedure ModalHandlerCP1E(var Host: TestPage "LT R4N BP1E H")
    var
        Step: Text;
        Res: Text;
    begin
        Obs += 'open[' + Log.Take() + '] ';
        foreach Step in Steps do begin
            Res := '';
            PlayCP1E(Host, Step, Res);
            Obs += Step + Res + '[' + Log.Take() + '] ';
        end;
    end;

    local procedure PlayCP1E(var Host: TestPage "LT R4N BP1E H"; Step: Text; var Res: Text)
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
    local procedure TrySetCP1E(var Host: TestPage "LT R4N BP1E H")
    begin
        Host.Lines.Note.SetValue(7);
    end;

    [TryFunction]
    local procedure TryRunModalCP1E(var Host: Page "LT R4N BP1E H"; var Result: Action)
    begin
        Result := Host.RunModal();
    end;

    [TryFunction]
    local procedure TrySelCP1E(var Host: Page "LT R4N BP1E H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetCP1E(var Host: Page "LT R4N BP1E H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    local procedure RunCP1E(Rows: Integer; Script: Text): Text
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
            if TryRunModalCP1E(Host, Result) then
                Obs += 'result=' + Format(Result, 0, 9) + ' '
            else
                Obs += 'run![' + GetLastErrorText() + '] ';
            ClearLastError();
        end else begin
            Result := Host.RunModal();
            Obs += 'result=' + Format(Result, 0, 9) + ' ';
        end;
        Obs += 'after[' + Log.Take() + '] ';
        if TrySelCP1E(Host, Value) then
            Obs += 'sel{' + Value + '} '
        else
            Obs += 'sel!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Clear(Value);
        if TryGetCP1E(Host, Value) then
            Obs += 'get{' + Value + '} '
        else
            Obs += 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        Obs += 'sellog[' + Log.Take() + '] saved=' + Data.Saved();
        exit(Obs);
    end;

    [Test]
    [HandlerFunctions('ModalHandlerCP3E')]
    procedure R4_CP3E_F_F2_PSET_PSET_SLNK_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunCP3E(3, 'F,F*,PSET,PSET,SLNK,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] F*[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] PSET[] PSET[] SLNK[R1 F=><:151 R51 N1=1:52 R52 N1=1:100 R100 N1=0:100 R51 N-1=0:51] CA[F=:151 R51] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerCP3E')]
    procedure R4_CP3E_F_FIRST_SLNK_SLNK_SFLD_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunCP3E(3, 'F,FIRST,SLNK,SLNK,SFLD,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] FIRST=1[] SLNK[F=><:151 R51 N1=1:52 R52 N1=0:52 R51 N-1=0:51] SLNK[] SFLD[] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/5/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerCP3E')]
    procedure R4_CP3E_F_NEXT_SFLD_SFLD_M_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunCP3E(3, 'F,NEXT,SFLD,SFLD,M,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] NEXT=1[] SFLD[] SFLD[] M[hVal] CA[R2 F=:12 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/5/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerCP3E')]
    procedure R4_CP3E_F_PREV_M_M_PACT_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunCP3E(3, 'F,PREV,M,M,PACT,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] PREV=0[] M[hVal] M[hVal] PACT[R1 R1 pAct R1 F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerCP3E')]
    procedure R4_CP3E_F_LAST_PACT_PACT_HACT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunCP3E(3, 'F,LAST,PACT,PACT,HACT,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] LAST=1[] PACT[R3 R3 pAct R3 F=>:13 R3 N1=0:3 N-1=-1:2 R2 N-1=-1:1 R1 N-1=0:1] PACT[R3 R3 pAct R3 F=>:13 R3 N1=0:3 N-1=-1:2 R2 N-1=-1:1 R1 N-1=0:1] HACT[R3 hAct F=>:13 R3 N1=0:3 N-1=-1:2 R2 N-1=-1:1 R1 N-1=0:1] CA[R3 F=:13 R3] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerCP3E')]
    procedure R4_CP3E_F_HACT_HACT_LAST_LAST_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunCP3E(3, 'F,HACT,HACT,LAST,LAST,OK'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] HACT[R1 hAct F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] HACT[hAct F=>:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] LAST=1[] LAST=1[] OK[R3] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerCP3E')]
    procedure R4_CP3E_F_F2_PREV_PREV_NEXT_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunCP3E(3, 'F,F*,PREV,PREV,NEXT,CA'));
        Observer.Expect('cell', 'open[F=><:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3 R1 N-1=0:1] F[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] F*[F-:11 R1 N1=1:2 R2 N1=1:3 R3 N1=0:3] PREV=0[] PREV=0[] NEXT=1[] CA[R2 F=:12 R2] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerCP1E')]
    procedure R4_CP1E_F_FIRST_NEXT_NEXT_FIRST_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunCP1E(3, 'F,FIRST,NEXT,NEXT,FIRST,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] FIRST=1[] NEXT=1[] NEXT=1[] FIRST=1[] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerCP1E')]
    procedure R4_CP1E_F_F2_FIRST_FIRST_PSET_CA_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunCP1E(3, 'F,F*,FIRST,FIRST,PSET,CA'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] F*[R1 R2 R3] FIRST=1[] FIRST=1[] PSET[] CA[R1 R1] result=LookupCancel after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalHandlerCP1E')]
    procedure R4_CP1E_F_LAST_PSET_SFLD_SLNK_OK_3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', RunCP1E(3, 'F,LAST,PSET,SFLD,SLNK,OK'));
        Observer.Expect('cell', 'open[R1 R2 R3 R1] F[R1 R2 R3] LAST=1[] PSET[] SFLD[R3] SLNK[R51 R52 R51] OK[] result=LookupOK after[] sel{1~Doc: S1, Line No.: 51} get{2/S1/51} sellog[] saved=2/5/3');
        Observer.Verify();
    end;
}
