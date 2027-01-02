// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe: which row a page stands on, what it reads and what the test page answers after CurrPage.Update(false) from a header field's OnValidate that filters
//   rows away, by page type, row count, data change and open mode (al-runner issue 6924, an outside suite).
// local object: each page shape is what its cells measure, so the objects are not shared fixtures.
// BC versions: 27, 28, 29
// Log tokens: a bare tag OnAfterGetRecord of that row; C:<tag> OnAfterGetCurrRecord; [<tag> and ]<tag> start and end of the header OnValidate; S(<rows>) the
//   action that reads the view with Copy(Rec, true); v:<tag> the Boolean's OnValidate.
// Measured first in a standalone app on BC 28.5, then on 27.5, 28.5 and 29.0 by the CI run of this file's pull request.
// Not measured: Update(true); OnFindRecord/OnNextRecord; filter group 2; an extension of another app; BC versions before 27.

codeunit 64380 "LT WR2 H1 WsIns Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Observer: Codeunit "Probe Observer";
        Expected: Text;
        Log: Codeunit "LT WR2 Log";
        Out: Text;
        Steps: Text;
        Phase: Integer;
    // CLAIM: a temporary Worksheet that allows insert and delete, 10 rows, RunModal; Cell(10, '', 'goto:P1;ord:P2'): the rows shown, the trigger log, each step's result and the rows are those of the expected text.
    [Test]
    [HandlerFunctions('HH')]
    procedure H1_WsIns_MidOrdP2()
    begin
        Observer.Discard();
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|goto:P1=ok:A3:|ord:P2=ok:B1:A3 [A3 ]A3 B1 B2 B3 B4 B5 B1|all=B1:B1 S(B1,B2,B3,B4,B5,) B1 B1 B2 B3 B4 B5 B1|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,,|ok=ok|res=OK: || next=Yes:B2:|next2=Yes:B3:|sel=ok:B3:B3 v:B3|ok=ok|res=OK:';
        Cell(10, '', 'goto:P1;ord:P2');
    end;

    local procedure Cell(Count: Integer; Mode: Text; NewSteps: Text)
    var
        TempLine: Record "LT WR2 Line" temporary;
        Lines: Page "LT WR2 WsIns";
        Result: Action;
    begin
        Out := '';
        Steps := NewSteps;
        for Phase := 1 to 3 do begin
            if Phase > 1 then
                Out += ' || ';
            Log.Take();
            TempLine.Reset();
            TempLine.DeleteAll();
            Fill(TempLine, Count);
            if TempLine.FindSet() then;
            Clear(Lines);
            Lines.SetMode(Mode);
            Lines.SetLinesToDisplay(TempLine);
            Lines.Editable(true);
            Result := Lines.RunModal();
            Out += '|res=' + Format(Result) + ':' + Log.Take();
        end;
        Observer.Observe('cell', DelChr(Out, '>', ' '));
        Observer.Expect('cell', Expected);
        Observer.Verify();
    end;

    local procedure Fill(var TempLine: Record "LT WR2 Line" temporary; Count: Integer)
    var
        N: Integer;
        Half: Integer;
        Doc: Integer;
        Nr: Integer;
    begin
        Half := (Count + 1) div 2;
        for N := 1 to Count do begin
            if N <= Half then begin Doc := 1; Nr := N; end else begin Doc := 2; Nr := N - Half; end;
            TempLine.Init();
            TempLine."Document No." := 'P' + Format(Doc);
            TempLine."Line No." := Nr * 10000;
            TempLine."No." := 'I' + Format(Nr);
            TempLine."Planned Receipt Date" := 20260120D;
            TempLine.Tag := CopyStr('AB', Doc, 1) + Format(Nr);
            if TempLine.Tag = 'A3' then TempLine."Planned Receipt Date" := 20260115D;
            if TempLine.Tag = 'B4' then TempLine."Planned Receipt Date" := 20260117D;
            TempLine.Insert();
        end;
    end;

    [TryFunction]
    local procedure TryStep(var P: TestPage "LT WR2 WsIns"; Op: Text; Arg: Text)
    var
        Days: Integer;
    begin
        case Op of
            'ord': P.OrderNoFld.SetValue(Arg);
            'date': begin Evaluate(Days, Arg); P.PlannedDateFld.SetValue(20260120D + Days); end;
            'fsno': P.Filter.SetFilter("No.", Arg);
            'goto': P.GoToKey(CopyStr(Arg, 1, 2), 30000);
            'sel': P.SelFld.SetValue(true);
            
            'act': P.SelectAllAction.Invoke();
        end;
    end;
    [TryFunction]
    local procedure TryOk(var P: TestPage "LT WR2 WsIns")
    begin
        P.OK().Invoke();
    end;
    [ModalPageHandler]
    procedure HH(var P: TestPage "LT WR2 WsIns")
    var
        Step: Text;
        Outcome: Text;
        Rows: Text;
    begin
        if Phase = 1 then
            Out += 'open=' + P.Tag.Value() + ':' + Log.Take();
        foreach Step in Steps.Split(';') do
            if Step <> '' then begin
                if TryStep(P, Step.Split(':').Get(1), Step.Split(':').Get(2)) then
                    Outcome := 'ok'
                else
                    Outcome := GetLastErrorCode();
                ClearLastError();
                if Phase = 1 then
                    Out += '|' + Step + '=' + Outcome + ':' + P.Tag.Value() + ':' + Log.Take();
            end;
        Log.Take();
        case Phase of
            1:
                begin
                    P.SelectAllAction.Invoke();
                    Out += '|all=' + P.Tag.Value() + ':' + Log.Take();
                end;
            2:
                begin
                    Out += 'first=' + Format(P.First()) + ':' + P.Tag.Value() + ':' + Log.Take();
                    if P.Tag.Value() <> '' then
                        repeat
                            Rows += P.Tag.Value() + ',';
                        until not P.Next();
                    Out += '|rows=' + Rows;
                    Log.Take();
                end;
            3:
                begin
                    Out += 'next=' + Format(P.Next()) + ':' + P.Tag.Value() + ':' + Log.Take();
                    Out += '|next2=' + Format(P.Next()) + ':' + P.Tag.Value() + ':' + Log.Take();
                    if TryStep(P, 'sel', '') then
                        Outcome := 'ok'
                    else
                        Outcome := GetLastErrorCode();
                    ClearLastError();
                    Out += '|sel=' + Outcome + ':' + P.Tag.Value() + ':' + Log.Take();
                end;
        end;
        if TryOk(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorCode();
        ClearLastError();
        Out += '|ok=' + Outcome;
    end;
}

codeunit 64381 "LT WR2 H1 ListIns Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Observer: Codeunit "Probe Observer";
        Expected: Text;
        Log: Codeunit "LT WR2 Log";
        Out: Text;
        Steps: Text;
        Phase: Integer;
    // CLAIM: a temporary List that allows insert and delete, 10 rows, RunModal; Cell(10, '', 'ord:P2'): the rows shown, the trigger log, each step's result and the rows are those of the expected text.
    [Test]
    [HandlerFunctions('HH')]
    procedure H1_ListIns_OrdP2()
    begin
        Observer.Discard();
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|ord:P2=ok:B1:[A1 ]A1 B1 B2 B3 B4 B5 B1|all=B1:B1 S(B1,B2,B3,B4,B5,) B1 B1 B2 B3 B4 B5 B1|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,,|ok=ok|res=OK: || next=Yes:B2:|next2=Yes:B3:|sel=ok:B3:B3 v:B3|ok=ok|res=OK:';
        Cell(10, '', 'ord:P2');
    end;

    local procedure Cell(Count: Integer; Mode: Text; NewSteps: Text)
    var
        TempLine: Record "LT WR2 Line" temporary;
        Lines: Page "LT WR2 ListIns";
        Result: Action;
    begin
        Out := '';
        Steps := NewSteps;
        for Phase := 1 to 3 do begin
            if Phase > 1 then
                Out += ' || ';
            Log.Take();
            TempLine.Reset();
            TempLine.DeleteAll();
            Fill(TempLine, Count);
            if TempLine.FindSet() then;
            Clear(Lines);
            Lines.SetMode(Mode);
            Lines.SetLinesToDisplay(TempLine);
            Lines.Editable(true);
            Result := Lines.RunModal();
            Out += '|res=' + Format(Result) + ':' + Log.Take();
        end;
        Observer.Observe('cell', DelChr(Out, '>', ' '));
        Observer.Expect('cell', Expected);
        Observer.Verify();
    end;

    local procedure Fill(var TempLine: Record "LT WR2 Line" temporary; Count: Integer)
    var
        N: Integer;
        Half: Integer;
        Doc: Integer;
        Nr: Integer;
    begin
        Half := (Count + 1) div 2;
        for N := 1 to Count do begin
            if N <= Half then begin Doc := 1; Nr := N; end else begin Doc := 2; Nr := N - Half; end;
            TempLine.Init();
            TempLine."Document No." := 'P' + Format(Doc);
            TempLine."Line No." := Nr * 10000;
            TempLine."No." := 'I' + Format(Nr);
            TempLine."Planned Receipt Date" := 20260120D;
            TempLine.Tag := CopyStr('AB', Doc, 1) + Format(Nr);
            if TempLine.Tag = 'A3' then TempLine."Planned Receipt Date" := 20260115D;
            if TempLine.Tag = 'B4' then TempLine."Planned Receipt Date" := 20260117D;
            TempLine.Insert();
        end;
    end;

    [TryFunction]
    local procedure TryStep(var P: TestPage "LT WR2 ListIns"; Op: Text; Arg: Text)
    var
        Days: Integer;
    begin
        case Op of
            'ord': P.OrderNoFld.SetValue(Arg);
            'date': begin Evaluate(Days, Arg); P.PlannedDateFld.SetValue(20260120D + Days); end;
            'fsno': P.Filter.SetFilter("No.", Arg);
            'goto': P.GoToKey(CopyStr(Arg, 1, 2), 30000);
            'sel': P.SelFld.SetValue(true);
            
            'act': P.SelectAllAction.Invoke();
        end;
    end;
    [TryFunction]
    local procedure TryOk(var P: TestPage "LT WR2 ListIns")
    begin
        P.OK().Invoke();
    end;
    [ModalPageHandler]
    procedure HH(var P: TestPage "LT WR2 ListIns")
    var
        Step: Text;
        Outcome: Text;
        Rows: Text;
    begin
        if Phase = 1 then
            Out += 'open=' + P.Tag.Value() + ':' + Log.Take();
        foreach Step in Steps.Split(';') do
            if Step <> '' then begin
                if TryStep(P, Step.Split(':').Get(1), Step.Split(':').Get(2)) then
                    Outcome := 'ok'
                else
                    Outcome := GetLastErrorCode();
                ClearLastError();
                if Phase = 1 then
                    Out += '|' + Step + '=' + Outcome + ':' + P.Tag.Value() + ':' + Log.Take();
            end;
        Log.Take();
        case Phase of
            1:
                begin
                    P.SelectAllAction.Invoke();
                    Out += '|all=' + P.Tag.Value() + ':' + Log.Take();
                end;
            2:
                begin
                    Out += 'first=' + Format(P.First()) + ':' + P.Tag.Value() + ':' + Log.Take();
                    if P.Tag.Value() <> '' then
                        repeat
                            Rows += P.Tag.Value() + ',';
                        until not P.Next();
                    Out += '|rows=' + Rows;
                    Log.Take();
                end;
            3:
                begin
                    Out += 'next=' + Format(P.Next()) + ':' + P.Tag.Value() + ':' + Log.Take();
                    Out += '|next2=' + Format(P.Next()) + ':' + P.Tag.Value() + ':' + Log.Take();
                    if TryStep(P, 'sel', '') then
                        Outcome := 'ok'
                    else
                        Outcome := GetLastErrorCode();
                    ClearLastError();
                    Out += '|sel=' + Outcome + ':' + P.Tag.Value() + ':' + Log.Take();
                end;
        end;
        if TryOk(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorCode();
        ClearLastError();
        Out += '|ok=' + Outcome;
    end;
}

codeunit 64386 "LT WR2 H1 ExtTwo Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Observer: Codeunit "Probe Observer";
        Expected: Text;
        Log: Codeunit "LT WR2 Log";
        Out: Text;
        Steps: Text;
        Phase: Integer;
    // CLAIM: a temporary page with two page extensions of this app, 10 rows, RunModal; Cell(10, '', 'goto:P1;ord:P2'): the rows shown, the trigger log, each step's result and the rows are those of the expected text.
    [Test]
    [HandlerFunctions('HH')]
    procedure H1_ExtTwo_MidOrdP2()
    begin
        Observer.Discard();
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|goto:P1=ok:A3:|ord:P2=ok:B1:A3 [A3 ]A3 B1 B2 B3 B4 B5 B1|all=B1:B1 S(B1,B2,B3,B4,B5,) B1 B1 B2 B3 B4 B5 B1|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|next2=Yes:B3:|sel=ok:B3:B3 v:B3|ok=ok|res=OK:';
        Cell(10, '', 'goto:P1;ord:P2');
    end;

    local procedure Cell(Count: Integer; Mode: Text; NewSteps: Text)
    var
        TempLine: Record "LT WR2 Line" temporary;
        Lines: Page "LT WR2 ExtTwo";
        Result: Action;
    begin
        Out := '';
        Steps := NewSteps;
        for Phase := 1 to 3 do begin
            if Phase > 1 then
                Out += ' || ';
            Log.Take();
            TempLine.Reset();
            TempLine.DeleteAll();
            Fill(TempLine, Count);
            if TempLine.FindSet() then;
            Clear(Lines);
            Lines.SetMode(Mode);
            Lines.SetLinesToDisplay(TempLine);
            Lines.Editable(true);
            Result := Lines.RunModal();
            Out += '|res=' + Format(Result) + ':' + Log.Take();
        end;
        Observer.Observe('cell', DelChr(Out, '>', ' '));
        Observer.Expect('cell', Expected);
        Observer.Verify();
    end;

    local procedure Fill(var TempLine: Record "LT WR2 Line" temporary; Count: Integer)
    var
        N: Integer;
        Half: Integer;
        Doc: Integer;
        Nr: Integer;
    begin
        Half := (Count + 1) div 2;
        for N := 1 to Count do begin
            if N <= Half then begin Doc := 1; Nr := N; end else begin Doc := 2; Nr := N - Half; end;
            TempLine.Init();
            TempLine."Document No." := 'P' + Format(Doc);
            TempLine."Line No." := Nr * 10000;
            TempLine."No." := 'I' + Format(Nr);
            TempLine."Planned Receipt Date" := 20260120D;
            TempLine.Tag := CopyStr('AB', Doc, 1) + Format(Nr);
            if TempLine.Tag = 'A3' then TempLine."Planned Receipt Date" := 20260115D;
            if TempLine.Tag = 'B4' then TempLine."Planned Receipt Date" := 20260117D;
            TempLine.Insert();
        end;
    end;

    [TryFunction]
    local procedure TryStep(var P: TestPage "LT WR2 ExtTwo"; Op: Text; Arg: Text)
    var
        Days: Integer;
    begin
        case Op of
            'ord': P.OrderNoFld.SetValue(Arg);
            'date': begin Evaluate(Days, Arg); P.PlannedDateFld.SetValue(20260120D + Days); end;
            'fsno': P.Filter.SetFilter("No.", Arg);
            'goto': P.GoToKey(CopyStr(Arg, 1, 2), 30000);
            'sel': P.SelFld.SetValue(true);
            
            'act': P.SelectAllAction.Invoke();
        end;
    end;
    [TryFunction]
    local procedure TryOk(var P: TestPage "LT WR2 ExtTwo")
    begin
        P.OK().Invoke();
    end;
    [ModalPageHandler]
    procedure HH(var P: TestPage "LT WR2 ExtTwo")
    var
        Step: Text;
        Outcome: Text;
        Rows: Text;
    begin
        if Phase = 1 then
            Out += 'open=' + P.Tag.Value() + ':' + Log.Take();
        foreach Step in Steps.Split(';') do
            if Step <> '' then begin
                if TryStep(P, Step.Split(':').Get(1), Step.Split(':').Get(2)) then
                    Outcome := 'ok'
                else
                    Outcome := GetLastErrorCode();
                ClearLastError();
                if Phase = 1 then
                    Out += '|' + Step + '=' + Outcome + ':' + P.Tag.Value() + ':' + Log.Take();
            end;
        Log.Take();
        case Phase of
            1:
                begin
                    P.SelectAllAction.Invoke();
                    Out += '|all=' + P.Tag.Value() + ':' + Log.Take();
                end;
            2:
                begin
                    Out += 'first=' + Format(P.First()) + ':' + P.Tag.Value() + ':' + Log.Take();
                    if P.Tag.Value() <> '' then
                        repeat
                            Rows += P.Tag.Value() + ',';
                        until not P.Next();
                    Out += '|rows=' + Rows;
                    Log.Take();
                end;
            3:
                begin
                    Out += 'next=' + Format(P.Next()) + ':' + P.Tag.Value() + ':' + Log.Take();
                    Out += '|next2=' + Format(P.Next()) + ':' + P.Tag.Value() + ':' + Log.Take();
                    if TryStep(P, 'sel', '') then
                        Outcome := 'ok'
                    else
                        Outcome := GetLastErrorCode();
                    ClearLastError();
                    Out += '|sel=' + Outcome + ':' + P.Tag.Value() + ':' + Log.Take();
                end;
        end;
        if TryOk(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorCode();
        ClearLastError();
        Out += '|ok=' + Outcome;
    end;
}

codeunit 64387 "LT WR2 H1 Card Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Observer: Codeunit "Probe Observer";
        Expected: Text;
        Log: Codeunit "LT WR2 Log";
        Out: Text;
        Steps: Text;
        Phase: Integer;
    // CLAIM: a temporary Card with a repeater, 10 rows, RunModal; Cell(10, '', ''): the rows shown, the trigger log, each step's result and the rows are those of the expected text.
    [Test]
    [HandlerFunctions('HH')]
    procedure H1_Card_Open()
    begin
        Observer.Discard();
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|all=A1:A1 S(A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,) A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A2:|next2=Yes:A3:|sel=ok:A3:A3 v:A3|ok=ok|res=OK:';
        Cell(10, '', '');
    end;

    local procedure Cell(Count: Integer; Mode: Text; NewSteps: Text)
    var
        TempLine: Record "LT WR2 Line" temporary;
        Lines: Page "LT WR2 Card";
        Result: Action;
    begin
        Out := '';
        Steps := NewSteps;
        for Phase := 1 to 3 do begin
            if Phase > 1 then
                Out += ' || ';
            Log.Take();
            TempLine.Reset();
            TempLine.DeleteAll();
            Fill(TempLine, Count);
            if TempLine.FindSet() then;
            Clear(Lines);
            Lines.SetMode(Mode);
            Lines.SetLinesToDisplay(TempLine);
            Lines.Editable(true);
            Result := Lines.RunModal();
            Out += '|res=' + Format(Result) + ':' + Log.Take();
        end;
        Observer.Observe('cell', DelChr(Out, '>', ' '));
        Observer.Expect('cell', Expected);
        Observer.Verify();
    end;

    local procedure Fill(var TempLine: Record "LT WR2 Line" temporary; Count: Integer)
    var
        N: Integer;
        Half: Integer;
        Doc: Integer;
        Nr: Integer;
    begin
        Half := (Count + 1) div 2;
        for N := 1 to Count do begin
            if N <= Half then begin Doc := 1; Nr := N; end else begin Doc := 2; Nr := N - Half; end;
            TempLine.Init();
            TempLine."Document No." := 'P' + Format(Doc);
            TempLine."Line No." := Nr * 10000;
            TempLine."No." := 'I' + Format(Nr);
            TempLine."Planned Receipt Date" := 20260120D;
            TempLine.Tag := CopyStr('AB', Doc, 1) + Format(Nr);
            if TempLine.Tag = 'A3' then TempLine."Planned Receipt Date" := 20260115D;
            if TempLine.Tag = 'B4' then TempLine."Planned Receipt Date" := 20260117D;
            TempLine.Insert();
        end;
    end;

    [TryFunction]
    local procedure TryStep(var P: TestPage "LT WR2 Card"; Op: Text; Arg: Text)
    var
        Days: Integer;
    begin
        case Op of
            'ord': P.OrderNoFld.SetValue(Arg);
            'date': begin Evaluate(Days, Arg); P.PlannedDateFld.SetValue(20260120D + Days); end;
            'fsno': P.Filter.SetFilter("No.", Arg);
            'goto': P.GoToKey(CopyStr(Arg, 1, 2), 30000);
            'sel': P.SelFld.SetValue(true);
            
            'act': P.SelectAllAction.Invoke();
        end;
    end;
    [TryFunction]
    local procedure TryOk(var P: TestPage "LT WR2 Card")
    begin
        P.OK().Invoke();
    end;
    [ModalPageHandler]
    procedure HH(var P: TestPage "LT WR2 Card")
    var
        Step: Text;
        Outcome: Text;
        Rows: Text;
    begin
        if Phase = 1 then
            Out += 'open=' + P.Tag.Value() + ':' + Log.Take();
        foreach Step in Steps.Split(';') do
            if Step <> '' then begin
                if TryStep(P, Step.Split(':').Get(1), Step.Split(':').Get(2)) then
                    Outcome := 'ok'
                else
                    Outcome := GetLastErrorCode();
                ClearLastError();
                if Phase = 1 then
                    Out += '|' + Step + '=' + Outcome + ':' + P.Tag.Value() + ':' + Log.Take();
            end;
        Log.Take();
        case Phase of
            1:
                begin
                    P.SelectAllAction.Invoke();
                    Out += '|all=' + P.Tag.Value() + ':' + Log.Take();
                end;
            2:
                begin
                    Out += 'first=' + Format(P.First()) + ':' + P.Tag.Value() + ':' + Log.Take();
                    if P.Tag.Value() <> '' then
                        repeat
                            Rows += P.Tag.Value() + ',';
                        until not P.Next();
                    Out += '|rows=' + Rows;
                    Log.Take();
                end;
            3:
                begin
                    Out += 'next=' + Format(P.Next()) + ':' + P.Tag.Value() + ':' + Log.Take();
                    Out += '|next2=' + Format(P.Next()) + ':' + P.Tag.Value() + ':' + Log.Take();
                    if TryStep(P, 'sel', '') then
                        Outcome := 'ok'
                    else
                        Outcome := GetLastErrorCode();
                    ClearLastError();
                    Out += '|sel=' + Outcome + ':' + P.Tag.Value() + ':' + Log.Take();
                end;
        end;
        if TryOk(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorCode();
        ClearLastError();
        Out += '|ok=' + Outcome;
    end;
}

codeunit 64388 "LT WR2 H1 ListPlus Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Observer: Codeunit "Probe Observer";
        Expected: Text;
        Log: Codeunit "LT WR2 Log";
        Out: Text;
        Steps: Text;
        Phase: Integer;
    // CLAIM: a temporary ListPlus, 10 rows, RunModal; Cell(10, '', ''): the rows shown, the trigger log, each step's result and the rows are those of the expected text.
    [Test]
    [HandlerFunctions('HH')]
    procedure H1_ListPlus_Open()
    begin
        Observer.Discard();
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|all=A1:A1 S(A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,) A1 A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A3,A4,A5,B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:A2:|next2=Yes:A3:|sel=ok:A3:A3 v:A3|ok=ok|res=OK:';
        Cell(10, '', '');
    end;

    local procedure Cell(Count: Integer; Mode: Text; NewSteps: Text)
    var
        TempLine: Record "LT WR2 Line" temporary;
        Lines: Page "LT WR2 ListPlus";
        Result: Action;
    begin
        Out := '';
        Steps := NewSteps;
        for Phase := 1 to 3 do begin
            if Phase > 1 then
                Out += ' || ';
            Log.Take();
            TempLine.Reset();
            TempLine.DeleteAll();
            Fill(TempLine, Count);
            if TempLine.FindSet() then;
            Clear(Lines);
            Lines.SetMode(Mode);
            Lines.SetLinesToDisplay(TempLine);
            Lines.Editable(true);
            Result := Lines.RunModal();
            Out += '|res=' + Format(Result) + ':' + Log.Take();
        end;
        Observer.Observe('cell', DelChr(Out, '>', ' '));
        Observer.Expect('cell', Expected);
        Observer.Verify();
    end;

    local procedure Fill(var TempLine: Record "LT WR2 Line" temporary; Count: Integer)
    var
        N: Integer;
        Half: Integer;
        Doc: Integer;
        Nr: Integer;
    begin
        Half := (Count + 1) div 2;
        for N := 1 to Count do begin
            if N <= Half then begin Doc := 1; Nr := N; end else begin Doc := 2; Nr := N - Half; end;
            TempLine.Init();
            TempLine."Document No." := 'P' + Format(Doc);
            TempLine."Line No." := Nr * 10000;
            TempLine."No." := 'I' + Format(Nr);
            TempLine."Planned Receipt Date" := 20260120D;
            TempLine.Tag := CopyStr('AB', Doc, 1) + Format(Nr);
            if TempLine.Tag = 'A3' then TempLine."Planned Receipt Date" := 20260115D;
            if TempLine.Tag = 'B4' then TempLine."Planned Receipt Date" := 20260117D;
            TempLine.Insert();
        end;
    end;

    [TryFunction]
    local procedure TryStep(var P: TestPage "LT WR2 ListPlus"; Op: Text; Arg: Text)
    var
        Days: Integer;
    begin
        case Op of
            'ord': P.OrderNoFld.SetValue(Arg);
            'date': begin Evaluate(Days, Arg); P.PlannedDateFld.SetValue(20260120D + Days); end;
            'fsno': P.Filter.SetFilter("No.", Arg);
            'goto': P.GoToKey(CopyStr(Arg, 1, 2), 30000);
            'sel': P.SelFld.SetValue(true);
            
            'act': P.SelectAllAction.Invoke();
        end;
    end;
    [TryFunction]
    local procedure TryOk(var P: TestPage "LT WR2 ListPlus")
    begin
        P.OK().Invoke();
    end;
    [ModalPageHandler]
    procedure HH(var P: TestPage "LT WR2 ListPlus")
    var
        Step: Text;
        Outcome: Text;
        Rows: Text;
    begin
        if Phase = 1 then
            Out += 'open=' + P.Tag.Value() + ':' + Log.Take();
        foreach Step in Steps.Split(';') do
            if Step <> '' then begin
                if TryStep(P, Step.Split(':').Get(1), Step.Split(':').Get(2)) then
                    Outcome := 'ok'
                else
                    Outcome := GetLastErrorCode();
                ClearLastError();
                if Phase = 1 then
                    Out += '|' + Step + '=' + Outcome + ':' + P.Tag.Value() + ':' + Log.Take();
            end;
        Log.Take();
        case Phase of
            1:
                begin
                    P.SelectAllAction.Invoke();
                    Out += '|all=' + P.Tag.Value() + ':' + Log.Take();
                end;
            2:
                begin
                    Out += 'first=' + Format(P.First()) + ':' + P.Tag.Value() + ':' + Log.Take();
                    if P.Tag.Value() <> '' then
                        repeat
                            Rows += P.Tag.Value() + ',';
                        until not P.Next();
                    Out += '|rows=' + Rows;
                    Log.Take();
                end;
            3:
                begin
                    Out += 'next=' + Format(P.Next()) + ':' + P.Tag.Value() + ':' + Log.Take();
                    Out += '|next2=' + Format(P.Next()) + ':' + P.Tag.Value() + ':' + Log.Take();
                    if TryStep(P, 'sel', '') then
                        Outcome := 'ok'
                    else
                        Outcome := GetLastErrorCode();
                    ClearLastError();
                    Out += '|sel=' + Outcome + ':' + P.Tag.Value() + ':' + Log.Take();
                end;
        end;
        if TryOk(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorCode();
        ClearLastError();
        Out += '|ok=' + Outcome;
    end;
}

codeunit 64389 "LT WR2 H2 Bodies Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Observer: Codeunit "Probe Observer";
        Expected: Text;
        Log: Codeunit "LT WR2 Log";
        Out: Text;
        Steps: Text;
        Phase: Integer;
    // CLAIM: a temporary Worksheet whose header OnValidate deletes the current row before CurrPage.Update(false); Cell(10, 'delcur', 'ord:P2'): the rows shown, the trigger log, each step's result and the rows are those of the expected text.
    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    [HandlerFunctions('HH')]
    procedure H2_delcur_OrdP2()
    begin
        Observer.Discard();
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|ord:P2=ok:B1:[A1 ]A1 B1 B2 B3 B4 B5 B1|all=B1:B1 S(B1,B2,B3,B4,B5,) B1 B1 B2 B3 B4 B5 B1|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|next2=Yes:B3:|sel=ok:B3:B3 v:B3|ok=ok|res=OK:';
        Cell(10, 'delcur', 'ord:P2');
    end;

    // CLAIM: a temporary Worksheet whose header OnValidate deletes the current row before CurrPage.Update(false); Cell(10, 'delcur', 'ord:P2;act:'): the rows shown, the trigger log, each step's result and the rows are those of the expected text.
    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    [HandlerFunctions('HH')]
    procedure H2_delcur_Act()
    begin
        Observer.Discard();
        Expected := 'open=A1:A1 A2 A3 A4 A5 B1 B2 B3 B4 B5 A1|ord:P2=ok:B1:[A1 ]A1 B1 B2 B3 B4 B5 B1|act:=ok:B1:B1 S(B1,B2,B3,B4,B5,) B1 B1 B2 B3 B4 B5 B1|all=B1:B1 S(B1,B2,B3,B4,B5,) B1 B1 B2 B3 B4 B5 B1|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,|ok=ok|res=OK:B5 || next=Yes:B2:|next2=Yes:B3:|sel=ok:B3:B3 v:B3|ok=ok|res=OK:';
        Cell(10, 'delcur', 'ord:P2;act:');
    end;

    local procedure Cell(Count: Integer; Mode: Text; NewSteps: Text)
    var
        TempLine: Record "LT WR2 Line" temporary;
        Lines: Page "LT WR2 H2";
        Result: Action;
    begin
        Out := '';
        Steps := NewSteps;
        for Phase := 1 to 3 do begin
            if Phase > 1 then
                Out += ' || ';
            Log.Take();
            TempLine.Reset();
            TempLine.DeleteAll();
            Fill(TempLine, Count);
            if TempLine.FindSet() then;
            Clear(Lines);
            Lines.SetMode(Mode);
            Lines.SetLinesToDisplay(TempLine);
            Lines.Editable(true);
            Result := Lines.RunModal();
            Out += '|res=' + Format(Result) + ':' + Log.Take();
        end;
        Observer.Observe('cell', DelChr(Out, '>', ' '));
        Observer.Expect('cell', Expected);
        Observer.Verify();
    end;

    local procedure Fill(var TempLine: Record "LT WR2 Line" temporary; Count: Integer)
    var
        N: Integer;
        Half: Integer;
        Doc: Integer;
        Nr: Integer;
    begin
        Half := (Count + 1) div 2;
        for N := 1 to Count do begin
            if N <= Half then begin Doc := 1; Nr := N; end else begin Doc := 2; Nr := N - Half; end;
            TempLine.Init();
            TempLine."Document No." := 'P' + Format(Doc);
            TempLine."Line No." := Nr * 10000;
            TempLine."No." := 'I' + Format(Nr);
            TempLine."Planned Receipt Date" := 20260120D;
            TempLine.Tag := CopyStr('AB', Doc, 1) + Format(Nr);
            if TempLine.Tag = 'A3' then TempLine."Planned Receipt Date" := 20260115D;
            if TempLine.Tag = 'B4' then TempLine."Planned Receipt Date" := 20260117D;
            TempLine.Insert();
        end;
    end;

    [TryFunction]
    local procedure TryStep(var P: TestPage "LT WR2 H2"; Op: Text; Arg: Text)
    var
        Days: Integer;
    begin
        case Op of
            'ord': P.OrderNoFld.SetValue(Arg);
            'date': begin Evaluate(Days, Arg); P.PlannedDateFld.SetValue(20260120D + Days); end;
            'fsno': P.Filter.SetFilter("No.", Arg);
            'goto': P.GoToKey(CopyStr(Arg, 1, 2), 30000);
            'sel': P.SelFld.SetValue(true);
            'rep': P.RepVarFld.SetValue(Arg);
            'bound': P.BoundTag.SetValue(Arg);
            'act': P.SelectAllAction.Invoke();
        end;
    end;
    [TryFunction]
    local procedure TryOk(var P: TestPage "LT WR2 H2")
    begin
        P.OK().Invoke();
    end;
    [ModalPageHandler]
    procedure HH(var P: TestPage "LT WR2 H2")
    var
        Step: Text;
        Outcome: Text;
        Rows: Text;
    begin
        if Phase = 1 then
            Out += 'open=' + P.Tag.Value() + ':' + Log.Take();
        foreach Step in Steps.Split(';') do
            if Step <> '' then begin
                if TryStep(P, Step.Split(':').Get(1), Step.Split(':').Get(2)) then
                    Outcome := 'ok'
                else
                    Outcome := GetLastErrorCode();
                ClearLastError();
                if Phase = 1 then
                    Out += '|' + Step + '=' + Outcome + ':' + P.Tag.Value() + ':' + Log.Take();
            end;
        Log.Take();
        case Phase of
            1:
                begin
                    P.SelectAllAction.Invoke();
                    Out += '|all=' + P.Tag.Value() + ':' + Log.Take();
                end;
            2:
                begin
                    Out += 'first=' + Format(P.First()) + ':' + P.Tag.Value() + ':' + Log.Take();
                    if P.Tag.Value() <> '' then
                        repeat
                            Rows += P.Tag.Value() + ',';
                        until not P.Next();
                    Out += '|rows=' + Rows;
                    Log.Take();
                end;
            3:
                begin
                    Out += 'next=' + Format(P.Next()) + ':' + P.Tag.Value() + ':' + Log.Take();
                    Out += '|next2=' + Format(P.Next()) + ':' + P.Tag.Value() + ':' + Log.Take();
                    if TryStep(P, 'sel', '') then
                        Outcome := 'ok'
                    else
                        Outcome := GetLastErrorCode();
                    ClearLastError();
                    Out += '|sel=' + Outcome + ':' + P.Tag.Value() + ':' + Log.Take();
                end;
        end;
        if TryOk(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorCode();
        ClearLastError();
        Out += '|ok=' + Outcome;
    end;
}

codeunit 64390 "LT WR2 H3 Counts Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Observer: Codeunit "Probe Observer";
        Expected: Text;
        Log: Codeunit "LT WR2 Log";
        Out: Text;
        Steps: Text;
        Phase: Integer;
    // CLAIM: a temporary Worksheet with two header filter fields, 2 to 45 rows, RunModal; Cell(2, '', 'ord:P2'): the rows shown, the trigger log, each step's result and the rows are those of the expected text.
    [Test]
    [HandlerFunctions('HH')]
    procedure H3_2_OrdP2()
    begin
        Observer.Discard();
        Expected := 'open=A1:A1 B1 A1|ord:P2=ok:B1:[A1 ]A1 B1|all=B1:B1 S(B1,) B1 B1|ok=ok|res=OK: || first=Yes:B1:|rows=B1,|ok=ok|res=OK: || next=No:B1:|next2=No:B1:|sel=ok:B1:v:B1|ok=ok|res=OK:';
        Cell(2, '', 'ord:P2');
    end;

    // CLAIM: a temporary Worksheet with two header filter fields, 2 to 45 rows, RunModal; Cell(19, '', 'ord:P9;ord:'): the rows shown, the trigger log, each step's result and the rows are those of the expected text.
    [Test]
    [HandlerFunctions('HH')]
    procedure H3_19_NoneBlank()
    begin
        Observer.Discard();
        Expected := 'open=A1:A1 A2 A3 A4 A5 A6 A7 A8 A9 A10 B1 B2 B3 B4 B5 B6 B7 B8 B9 A1|ord:P9=ok::[A1 ]A1|ord:=ok:B9:[ ] B9 B8 B7 B6 B5 B4 B3 B2 B1 A10 A9 A8 A7 A6 A5 A4 A3 A2 A1|all=B9:B9 B9 S(A1,A2,A3,A4,A5,A6,A7,A8,A9,A10,B1,B2,B3,B4,B5,B6,B7,B8,B9,) B9 B9 B8 B7 B6 B5 B4 B3 B2 B1 A10 A9 A8 A7 A6 A5 A4 A3 A2 A1|ok=ok|res=OK:B9 || first=Yes:A1:|rows=A1,A2,A3,A4,A5,A6,A7,A8,A9,A10,B1,B2,B3,B4,B5,B6,B7,B8,B9,|ok=ok|res=OK:B9 || next=No:B9:|next2=No:B9:|sel=ok:B9:B9 v:B9|ok=ok|res=OK:';
        Cell(19, '', 'ord:P9;ord:');
    end;

    // CLAIM: a temporary Worksheet with two header filter fields, 2 to 45 rows, RunModal; Cell(20, '', 'ord:P2'): the rows shown, the trigger log, each step's result and the rows are those of the expected text.
    [Test]
    [HandlerFunctions('HH')]
    procedure H3_20_OrdP2()
    begin
        Observer.Discard();
        Expected := 'open=A1:A1 A2 A3 A4 A5 A6 A7 A8 A9 A10 B1 B2 B3 B4 B5 B6 B7 B8 B9 B10 A1|ord:P2=ok:B1:[A1 ]A1 B1 B2 B3 B4 B5 B6 B7 B8 B9 B10 B1|all=B1:B1 S(B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,) B1 B1 B2 B3 B4 B5 B6 B7 B8 B9 B10 B1|ok=ok|res=OK: || first=Yes:B1:|rows=B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,|ok=ok|res=OK:B10 || next=Yes:B2:|next2=Yes:B3:|sel=ok:B3:B3 v:B3|ok=ok|res=OK:';
        Cell(20, '', 'ord:P2');
    end;

    // CLAIM: a temporary Worksheet with two header filter fields, 2 to 45 rows, RunModal; Cell(21, '', ''): the rows shown, the trigger log, each step's result and the rows are those of the expected text.
    [Test]
    [HandlerFunctions('HH')]
    procedure H3_21_Open()
    begin
        Observer.Discard();
        Expected := 'open=A1:A1 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 B1 B2 B3 B4 B5 B6 B7 B8 B9 A1|all=A1:A1 S(A1,A2,A3,A4,A5,A6,A7,A8,A9,A10,A11,B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,) A1 A1 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 B1 B2 B3 B4 B5 B6 B7 B8 B9 A1|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A3,A4,A5,A6,A7,A8,A9,A10,A11,B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,|ok=ok|res=OK: || next=Yes:A2:|next2=Yes:A3:|sel=ok:A3:A3 v:A3|ok=ok|res=OK:';
        Cell(21, '', '');
    end;

    // CLAIM: a temporary Worksheet with two header filter fields, 2 to 45 rows, RunModal; Cell(39, '', 'fsno:I3'): the rows shown, the trigger log, each step's result and the rows are those of the expected text.
    [Test]
    [HandlerFunctions('HH')]
    procedure H3_39_FsItem()
    begin
        Observer.Discard();
        Expected := 'open=A1:A1 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A1|fsno:I3=ok:A3:A3 B3|all=A3:A3 A3 S(A3,B3,) A3 A3 B3 A3|ok=ok|res=OK: || first=Yes:A3:|rows=A3,B3,|ok=ok|res=OK: || next=Yes:B3:|next2=No:B3:|sel=ok:B3:v:B3|ok=ok|res=OK:';
        Cell(39, '', 'fsno:I3');
    end;

    // CLAIM: a temporary Worksheet with two header filter fields, 2 to 45 rows, RunModal; Cell(40, '', ''): the rows shown, the trigger log, each step's result and the rows are those of the expected text.
    [Test]
    [HandlerFunctions('HH')]
    procedure H3_40_Open()
    begin
        Observer.Discard();
        Expected := 'open=A1:A1 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A1|all=A1:A1 S(A1,A2,A3,A4,A5,A6,A7,A8,A9,A10,A11,A12,A13,A14,A15,A16,A17,A18,A19,A20,B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,) A1 A1 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A1|ok=ok|res=OK: || first=Yes:A1:|rows=A1,A2,A3,A4,A5,A6,A7,A8,A9,A10,A11,A12,A13,A14,A15,A16,A17,A18,A19,A20,B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,|ok=ok|res=OK:B20 || next=Yes:A2:|next2=Yes:A3:|sel=ok:A3:A3 v:A3|ok=ok|res=OK:';
        Cell(40, '', '');
    end;

    // CLAIM: a temporary Worksheet with two header filter fields, 2 to 45 rows, RunModal; Cell(41, '', 'fsno:I3'): the rows shown, the trigger log, each step's result and the rows are those of the expected text.
    [Test]
    [HandlerFunctions('HH')]
    procedure H3_41_FsItem()
    begin
        Observer.Discard();
        Expected := 'open=A1:A1 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A1|fsno:I3=ok:A3:A3 B3|all=A3:A3 A3 S(A3,B3,) A3 A3 B3 A3|ok=ok|res=OK: || first=Yes:A3:|rows=A3,B3,|ok=ok|res=OK: || next=Yes:B3:|next2=No:B3:|sel=ok:B3:v:B3|ok=ok|res=OK:';
        Cell(41, '', 'fsno:I3');
    end;

    // CLAIM: a temporary Worksheet with two header filter fields, 2 to 45 rows, RunModal; Cell(45, '', 'fsno:I3'): the rows shown, the trigger log, each step's result and the rows are those of the expected text.
    [Test]
    [HandlerFunctions('HH')]
    procedure H3_45_NoneBlank()
    begin
        Observer.Discard();
        Expected := 'open=A1:A1 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A1|ord:P9=ok::[A1 ]A1|ord:=ok:B22:[ ] B22 B21 B20 B19 B18 B17 B16 B15 B14 B13 B12 B11 B10 B9 B8 B7 B6 B5 B4 B3 B2|all=B22:B22 B22 S(A1,A2,A3,A4,A5,A6,A7,A8,A9,A10,A11,A12,A13,A14,A15,A16,A17,A18,A19,A20,A21,A22,A23,B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,) B22 B22 B21 B20 B19 B18 B17 B16 B15 B14 B13 B12 B11 B10 B9 B8 B7 B6 B5 B4 B3 B2|ok=ok|res=OK:B22 || first=Yes:A1:B22 B2 B1 A23 A22 A21 A20 A19 A18 A17 A16 A15 A14 A13 A12 A11 A10 A9 A8 A7 A6 A5 A4 A3 A2 A1|rows=A1,A2,A3,A4,A5,A6,A7,A8,A9,A10,A11,A12,A13,A14,A15,A16,A17,A18,A19,A20,A21,A22,A23,B1,B2,B3,B4,B5,B6,B7,B8,B9,B10,B11,B12,B13,B14,B15,B16,B17,B18,B19,B20,B21,B22,|ok=ok|res=OK:B22 || next=No:B22:|next2=No:B22:|sel=ok:B22:B22 v:B22|ok=ok|res=OK:';
        Cell(45, '', 'ord:P9;ord:');
    end;

    [Test]
    [HandlerFunctions('HH')]
    procedure H3_45_FsItem()
    begin
        Observer.Discard();
        Expected := 'open=A1:A1 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A1|fsno:I3=ok:A3:A3 B3|all=A3:A3 A3 S(A3,B3,) A3 A3 B3 A3|ok=ok|res=OK: || first=Yes:A3:|rows=A3,B3,|ok=ok|res=OK: || next=Yes:B3:|next2=No:B3:|sel=ok:B3:v:B3|ok=ok|res=OK:';
        Cell(45, '', 'fsno:I3');
    end;

    local procedure Cell(Count: Integer; Mode: Text; NewSteps: Text)
    var
        TempLine: Record "LT WR2 Line" temporary;
        Lines: Page "LT WR2 Base";
        Result: Action;
    begin
        Out := '';
        Steps := NewSteps;
        for Phase := 1 to 3 do begin
            if Phase > 1 then
                Out += ' || ';
            Log.Take();
            TempLine.Reset();
            TempLine.DeleteAll();
            Fill(TempLine, Count);
            if TempLine.FindSet() then;
            Clear(Lines);
            Lines.SetMode(Mode);
            Lines.SetLinesToDisplay(TempLine);
            Lines.Editable(true);
            Result := Lines.RunModal();
            Out += '|res=' + Format(Result) + ':' + Log.Take();
        end;
        Observer.Observe('cell', DelChr(Out, '>', ' '));
        Observer.Expect('cell', Expected);
        Observer.Verify();
    end;

    local procedure Fill(var TempLine: Record "LT WR2 Line" temporary; Count: Integer)
    var
        N: Integer;
        Half: Integer;
        Doc: Integer;
        Nr: Integer;
    begin
        Half := (Count + 1) div 2;
        for N := 1 to Count do begin
            if N <= Half then begin Doc := 1; Nr := N; end else begin Doc := 2; Nr := N - Half; end;
            TempLine.Init();
            TempLine."Document No." := 'P' + Format(Doc);
            TempLine."Line No." := Nr * 10000;
            TempLine."No." := 'I' + Format(Nr);
            TempLine."Planned Receipt Date" := 20260120D;
            TempLine.Tag := CopyStr('AB', Doc, 1) + Format(Nr);
            if TempLine.Tag = 'A3' then TempLine."Planned Receipt Date" := 20260115D;
            if TempLine.Tag = 'B4' then TempLine."Planned Receipt Date" := 20260117D;
            TempLine.Insert();
        end;
    end;

    [TryFunction]
    local procedure TryStep(var P: TestPage "LT WR2 Base"; Op: Text; Arg: Text)
    var
        Days: Integer;
    begin
        case Op of
            'ord': P.OrderNoFld.SetValue(Arg);
            'date': begin Evaluate(Days, Arg); P.PlannedDateFld.SetValue(20260120D + Days); end;
            'fsno': P.Filter.SetFilter("No.", Arg);
            'goto': P.GoToKey(CopyStr(Arg, 1, 2), 30000);
            'sel': P.SelFld.SetValue(true);
            
            'act': P.SelectAllAction.Invoke();
        end;
    end;
    [TryFunction]
    local procedure TryOk(var P: TestPage "LT WR2 Base")
    begin
        P.OK().Invoke();
    end;
    [ModalPageHandler]
    procedure HH(var P: TestPage "LT WR2 Base")
    var
        Step: Text;
        Outcome: Text;
        Rows: Text;
    begin
        if Phase = 1 then
            Out += 'open=' + P.Tag.Value() + ':' + Log.Take();
        foreach Step in Steps.Split(';') do
            if Step <> '' then begin
                if TryStep(P, Step.Split(':').Get(1), Step.Split(':').Get(2)) then
                    Outcome := 'ok'
                else
                    Outcome := GetLastErrorCode();
                ClearLastError();
                if Phase = 1 then
                    Out += '|' + Step + '=' + Outcome + ':' + P.Tag.Value() + ':' + Log.Take();
            end;
        Log.Take();
        case Phase of
            1:
                begin
                    P.SelectAllAction.Invoke();
                    Out += '|all=' + P.Tag.Value() + ':' + Log.Take();
                end;
            2:
                begin
                    Out += 'first=' + Format(P.First()) + ':' + P.Tag.Value() + ':' + Log.Take();
                    if P.Tag.Value() <> '' then
                        repeat
                            Rows += P.Tag.Value() + ',';
                        until not P.Next();
                    Out += '|rows=' + Rows;
                    Log.Take();
                end;
            3:
                begin
                    Out += 'next=' + Format(P.Next()) + ':' + P.Tag.Value() + ':' + Log.Take();
                    Out += '|next2=' + Format(P.Next()) + ':' + P.Tag.Value() + ':' + Log.Take();
                    if TryStep(P, 'sel', '') then
                        Outcome := 'ok'
                    else
                        Outcome := GetLastErrorCode();
                    ClearLastError();
                    Out += '|sel=' + Outcome + ':' + P.Tag.Value() + ':' + Log.Take();
                end;
        end;
        if TryOk(P) then
            Outcome := 'ok'
        else
            Outcome := GetLastErrorCode();
        ClearLastError();
        Out += '|ok=' + Outcome;
    end;
}

codeunit 64391 "LT WR2 H4 Earlier Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Observer: Codeunit "Probe Observer";
        Expected: Text;
        Log: Codeunit "LT WR2 Log";
    // CLAIM: a List over a normal table, OpenEdit, a header field that filters and calls SaveRecord and Update(false); Cell('edit', 'f:I2;f:I3;tag;rows'): the rows shown, the trigger log, each step's result and the rows are those of the expected text.
    [Test]
    procedure H4_none_second()
    begin
        Observer.Discard();
        Expected := 'open:C:A1|f:I2=ok::[A1 ]A1 C:A2|f:I3=ok::[A2 ]A2 C:A3|tag=ok:A3:|rows=ok:A3,B3,,:C:B3 C:';
        Cell('edit', 'f:I2;f:I3;tag;rows');
    end;

    // CLAIM: a List over a normal table, OpenEdit, a header field that filters and calls SaveRecord and Update(false); Cell('edit', 'act;f:I2;tag;next;tag;rows;db'): the rows shown, the trigger log, each step's result and the rows are those of the expected text.
    [Test]
    procedure H4_act_leave()
    begin
        Observer.Discard();
        Expected := 'open:C:A1|act=ok::A C:A1|f:I2=ok::[A1 ]A1 C:A2|tag=ok:A2:|next=ok:Yes:C:B2|tag=ok:B2:|rows=ok:A2,B2,,:C:A2 C:B2 C:|db=ok:A1/I1,A2/I2,A3/I3,B1/I1,B2/I2,B3/I3,:';
        Cell('edit', 'act;f:I2;tag;next;tag;rows;db');
    end;

    // CLAIM: a List over a normal table, OpenEdit, a header field that filters and calls SaveRecord and Update(false); Cell('edit', 'find;f:I9;tag;amt;rows;db'): the rows shown, the trigger log, each step's result and the rows are those of the expected text.
    [Test]
    procedure H4_find_empty()
    begin
        Observer.Discard();
        Expected := 'open:C:A1|find=ok:Yes:C:A2 C:A3 C:B1 C:B2|f:I9=ok::[B2 ]B2 C: C:|tag=ok::|amt=ok:<0.00><><0><>:|rows=ok::|db=ok:A1/I1,A2/I2,A3/I3,B1/I1,B2/I2,B3/I3,:';
        Cell('edit', 'find;f:I9;tag;amt;rows;db');
    end;

    // CLAIM: a List over a normal table, OpenEdit, a header field that filters and calls SaveRecord and Update(false); Cell('edit', 'act;tag;f:I2;tag;next;tag;rows;db'): the rows shown, the trigger log, each step's result and the rows are those of the expected text.
    [Test]
    procedure H4_act_tag_leave()
    begin
        Observer.Discard();
        Expected := 'open:C:A1|act=ok::A C:A1|tag=ok:A1:|f:I2=ok::[A1 ]A1 C:A2|tag=ok:A2:|next=ok:Yes:C:B2|tag=ok:B2:|rows=ok:A2,B2,,:C:A2 C:B2 C:|db=ok:A1/I1,A2/I2,A3/I3,B1/I1,B2/I2,B3/I3,:';
        Cell('edit', 'act;tag;f:I2;tag;next;tag;rows;db');
    end;

    // CLAIM: a List over a normal table, OpenEdit, a header field that filters and calls SaveRecord and Update(false); Cell('edit', 'upd;next;f:I9;tag;amt;rows;db'): the rows shown, the trigger log, each step's result and the rows are those of the expected text.
    [Test]
    procedure H4_upd_next_empty()
    begin
        Observer.Discard();
        Expected := 'open:C:A1|upd=ok::U C:A1|next=ok:Yes:C:A2|f:I9=ok::[A2 ]A2 C: C:|tag=ok::|amt=ok:<0.00><><0><>:|rows=ok::|db=ok:A1/I1,A2/I2,A3/I3,B1/I1,B2/I2,B3/I3,:';
        Cell('edit', 'upd;next;f:I9;tag;amt;rows;db');
    end;

    local procedure Cell(OpenMode: Text; Script: Text)
    var
        P: TestPage "LT WR2 SQ";
        Step: Text;
        Out: Text;
        Outcome: Text;
        Ret: Text;
    begin
        Fill();
        Log.Take();
        if OpenMode = 'view' then P.OpenView() else P.OpenEdit();
        Out := 'open:' + Log.Take();
        foreach Step in Script.Split(';') do begin
            Ret := '';
            if TryStep(P, Step, Ret) then
                Outcome := 'ok'
            else
                Outcome := GetLastErrorCode();
            ClearLastError();
            Out += '|' + Step + '=' + Outcome + ':' + Ret + ':' + Log.Take();
        end;
        Observer.Observe('cell', DelChr(Out, '>', ' '));
        Observer.Expect('cell', Expected);
        Observer.Verify();
    end;

    local procedure Fill()
    var
        Line: Record "LT WR2 Line";
        Doc: Integer;
        N: Integer;
    begin
        Line.DeleteAll();
        for Doc := 1 to 2 do
            for N := 1 to 3 do begin
                Line.Init();
                Line."Document No." := 'P' + Format(Doc);
                Line."Line No." := N * 10000;
                Line."No." := 'I' + Format(N);
                Line.Amount := Doc * 10 + N;
                Line.Tag := CopyStr('AB', Doc, 1) + Format(N);
                Line.Insert();
            end;
    end;

    [TryFunction]
    local procedure TryStep(var P: TestPage "LT WR2 SQ"; Step: Text; var Ret: Text)
    var
        Op: Text;
        Arg: Text;
        N: Integer;
        Line: Record "LT WR2 Line";
        Got: Text;
    begin
        Op := Step.Split(':').Get(1);
        if Step.Contains(':') then Arg := Step.Split(':').Get(2);
        case Op of
            'f': begin P.FiltFld.SetValue(Arg); end;
            'go': begin Evaluate(N, CopyStr(Arg, 2, 1)); if CopyStr(Arg, 1, 1) = 'A' then P.GoToKey('P1', N * 10000) else P.GoToKey('P2', N * 10000); end;
            'tag': Ret := P.Tag.Value();
            'hdr': Ret := P.FiltFld.Value();
            'amt': Ret := '<' + P.Amount.Value() + '><' + P.AmountBZ.Value() + '><' + P."Line No.".Value() + '><' + P."No.".Value() + '>';
            'dec': Ret := Format(P.Amount.AsDecimal());
            'first': Ret := Format(P.First());
            'last': Ret := Format(P.Last());
            'next': Ret := Format(P.Next());
            'prev': Ret := Format(P.Previous());
            'rows': begin
                    if P.First() then
                        repeat
                            Got += P.Tag.Value() + ',';
                        until not P.Next();
                    Ret := Got;
                end;
            'db': begin
                    if Line.FindSet() then
                        repeat
                            Got += Line.Tag + '/' + Line."No." + ',';
                        until Line.Next() = 0;
                    Ret := Got;
                end;
            'act': P.Noop.Invoke();
            'upd': P.Upd.Invoke();
            'new': P.New();
            'recw': P.Tag.SetValue('X1');
            'recwno': P."No.".SetValue('I9');
            'edit': P.Edit().Invoke();
            'view': P.View().Invoke();
            'expand': P.Expand(true);
            'assert': P.Tag.AssertEquals(P.Tag.Value());
            'editable': Ret := Format(P.Editable()) + Format(P.Tag.Editable()) + Format(P.Tag.Enabled()) + Format(P.Tag.Visible());
            'caption': Ret := P.Caption();
            'getfilter': Ret := P.Filter.GetFilter("No.");
            'curkey': Ret := P.Filter.CurrentKey();
            'find': Ret := Format(P.FindFirstField(P.Tag, 'B2'));
            'findn': Ret := Format(P.FindNextField(P.Tag, 'B2'));
            'findp': Ret := Format(P.FindPreviousField(P.Tag, 'A2'));
            'fs': P.Filter.SetFilter("Document No.", Arg);
            'trap': Ret := Format(P.GetValidationError());
            'close': P.Close();
            'ok': P.OK().Invoke();
        end;
    end;
}

codeunit 64392 "LT WR2 M1 noins Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Observer: Codeunit "Probe Observer";
        Expected: Text;
        Log: Codeunit "LT WR2 Log";
    // CLAIM: the same List with InsertAllowed = false, filtered to no row; Cell('edit', 'f:I9;amt;tag;dec;editable;rows;db'): the rows shown, the trigger log, each step's result and the rows are those of the expected text.
    [Test]
    procedure M_noins_edit_empty()
    begin
        Observer.Discard();
        Expected := 'open:C:A1|f:I9=ok::[A1 ]A1 C:|amt=ok:<><><><>:|tag=ok::|dec=ok:0:|editable=ok:YesYesYesYes:|rows=ok::|db=ok:A1/I1,A2/I2,A3/I3,B1/I1,B2/I2,B3/I3,:';
        Cell('edit', 'f:I9;amt;tag;dec;editable;rows;db');
    end;

    // CLAIM: the same List with InsertAllowed = false, filtered to no row; Cell('view', 'f:I9;amt;tag;dec;editable;rows;db'): the rows shown, the trigger log, each step's result and the rows are those of the expected text.
    [Test]
    procedure M_noins_view_empty()
    begin
        Observer.Discard();
        Expected := 'open:C:A1|f:I9=ok::[A1 ]A1|amt=ok:<><><><>:|tag=ok::|dec=ok:0:|editable=ok:NoNoYesYes:|rows=ok::|db=ok:A1/I1,A2/I2,A3/I3,B1/I1,B2/I2,B3/I3,:';
        Cell('view', 'f:I9;amt;tag;dec;editable;rows;db');
    end;

    local procedure Cell(OpenMode: Text; Script: Text)
    var
        P: TestPage "LT WR2 SQ NOINS";
        Step: Text;
        Out: Text;
        Outcome: Text;
        Ret: Text;
    begin
        Fill();
        Log.Take();
        if OpenMode = 'view' then P.OpenView() else P.OpenEdit();
        Out := 'open:' + Log.Take();
        foreach Step in Script.Split(';') do begin
            Ret := '';
            if TryStep(P, Step, Ret) then
                Outcome := 'ok'
            else
                Outcome := GetLastErrorCode();
            ClearLastError();
            Out += '|' + Step + '=' + Outcome + ':' + Ret + ':' + Log.Take();
        end;
        Observer.Observe('cell', DelChr(Out, '>', ' '));
        Observer.Expect('cell', Expected);
        Observer.Verify();
    end;

    local procedure Fill()
    var
        Line: Record "LT WR2 Line";
        Doc: Integer;
        N: Integer;
    begin
        Line.DeleteAll();
        for Doc := 1 to 2 do
            for N := 1 to 3 do begin
                Line.Init();
                Line."Document No." := 'P' + Format(Doc);
                Line."Line No." := N * 10000;
                Line."No." := 'I' + Format(N);
                Line.Amount := Doc * 10 + N;
                Line.Tag := CopyStr('AB', Doc, 1) + Format(N);
                Line.Insert();
            end;
    end;

    [TryFunction]
    local procedure TryStep(var P: TestPage "LT WR2 SQ NOINS"; Step: Text; var Ret: Text)
    var
        Op: Text;
        Arg: Text;
        N: Integer;
        Line: Record "LT WR2 Line";
        Got: Text;
    begin
        Op := Step.Split(':').Get(1);
        if Step.Contains(':') then Arg := Step.Split(':').Get(2);
        case Op of
            'f': begin P.FiltFld.SetValue(Arg); end;
            'go': begin Evaluate(N, CopyStr(Arg, 2, 1)); if CopyStr(Arg, 1, 1) = 'A' then P.GoToKey('P1', N * 10000) else P.GoToKey('P2', N * 10000); end;
            'tag': Ret := P.Tag.Value();
            'hdr': Ret := P.FiltFld.Value();
            'amt': Ret := '<' + P.Amount.Value() + '><' + P.AmountBZ.Value() + '><' + P."Line No.".Value() + '><' + P."No.".Value() + '>';
            'dec': Ret := Format(P.Amount.AsDecimal());
            'first': Ret := Format(P.First());
            'last': Ret := Format(P.Last());
            'next': Ret := Format(P.Next());
            'prev': Ret := Format(P.Previous());
            'rows': begin
                    if P.First() then
                        repeat
                            Got += P.Tag.Value() + ',';
                        until not P.Next();
                    Ret := Got;
                end;
            'db': begin
                    if Line.FindSet() then
                        repeat
                            Got += Line.Tag + '/' + Line."No." + ',';
                        until Line.Next() = 0;
                    Ret := Got;
                end;
            'act': P.Noop.Invoke();
            'upd': P.Upd.Invoke();
            'new': P.New();
            'recw': P.Tag.SetValue('X1');
            'recwno': P."No.".SetValue('I9');
            'edit': P.Edit().Invoke();
            'view': P.View().Invoke();
            'expand': P.Expand(true);
            'assert': P.Tag.AssertEquals(P.Tag.Value());
            'editable': Ret := Format(P.Editable()) + Format(P.Tag.Editable()) + Format(P.Tag.Enabled()) + Format(P.Tag.Visible());
            'caption': Ret := P.Caption();
            'getfilter': Ret := P.Filter.GetFilter("No.");
            'curkey': Ret := P.Filter.CurrentKey();
            'find': Ret := Format(P.FindFirstField(P.Tag, 'B2'));
            'findn': Ret := Format(P.FindNextField(P.Tag, 'B2'));
            'findp': Ret := Format(P.FindPreviousField(P.Tag, 'A2'));
            'fs': P.Filter.SetFilter("Document No.", Arg);
            'trap': Ret := Format(P.GetValidationError());
            'close': P.Close();
            'ok': P.OK().Invoke();
        end;
    end;
}

codeunit 64393 "LT WR2 M1 plain Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Observer: Codeunit "Probe Observer";
        Expected: Text;
        Log: Codeunit "LT WR2 Log";
    // CLAIM: the same List with insert allowed, filtered to no row or to another row; Cell('edit', 'f:I9;amt;tag;dec;editable;rows;db'): the rows shown, the trigger log, each step's result and the rows are those of the expected text.
    [Test]
    procedure M_plain_edit_empty()
    begin
        Observer.Discard();
        Expected := 'open:C:A1|f:I9=ok::[A1 ]A1 C: C:|amt=ok:<0.00><><0><>:|tag=ok::|dec=ok:0:|editable=ok:YesYesYesYes:|rows=ok::|db=ok:A1/I1,A2/I2,A3/I3,B1/I1,B2/I2,B3/I3,:';
        Cell('edit', 'f:I9;amt;tag;dec;editable;rows;db');
    end;

    // CLAIM: the same List with insert allowed, filtered to no row or to another row; Cell('edit', 'f:I2;f:I9;amt'): the rows shown, the trigger log, each step's result and the rows are those of the expected text.
    [Test]
    procedure M_plain_edit_two()
    begin
        Observer.Discard();
        Expected := 'open:C:A1|f:I2=ok::[A1 ]A1 C:A2|f:I9=ok::[A2 ]A2 C: C:|amt=ok:<0.00><><0><>:';
        Cell('edit', 'f:I2;f:I9;amt');
    end;

    local procedure Cell(OpenMode: Text; Script: Text)
    var
        P: TestPage "LT WR2 SQ";
        Step: Text;
        Out: Text;
        Outcome: Text;
        Ret: Text;
    begin
        Fill();
        Log.Take();
        if OpenMode = 'view' then P.OpenView() else P.OpenEdit();
        Out := 'open:' + Log.Take();
        foreach Step in Script.Split(';') do begin
            Ret := '';
            if TryStep(P, Step, Ret) then
                Outcome := 'ok'
            else
                Outcome := GetLastErrorCode();
            ClearLastError();
            Out += '|' + Step + '=' + Outcome + ':' + Ret + ':' + Log.Take();
        end;
        Observer.Observe('cell', DelChr(Out, '>', ' '));
        Observer.Expect('cell', Expected);
        Observer.Verify();
    end;

    local procedure Fill()
    var
        Line: Record "LT WR2 Line";
        Doc: Integer;
        N: Integer;
    begin
        Line.DeleteAll();
        for Doc := 1 to 2 do
            for N := 1 to 3 do begin
                Line.Init();
                Line."Document No." := 'P' + Format(Doc);
                Line."Line No." := N * 10000;
                Line."No." := 'I' + Format(N);
                Line.Amount := Doc * 10 + N;
                Line.Tag := CopyStr('AB', Doc, 1) + Format(N);
                Line.Insert();
            end;
    end;

    [TryFunction]
    local procedure TryStep(var P: TestPage "LT WR2 SQ"; Step: Text; var Ret: Text)
    var
        Op: Text;
        Arg: Text;
        N: Integer;
        Line: Record "LT WR2 Line";
        Got: Text;
    begin
        Op := Step.Split(':').Get(1);
        if Step.Contains(':') then Arg := Step.Split(':').Get(2);
        case Op of
            'f': begin P.FiltFld.SetValue(Arg); end;
            'go': begin Evaluate(N, CopyStr(Arg, 2, 1)); if CopyStr(Arg, 1, 1) = 'A' then P.GoToKey('P1', N * 10000) else P.GoToKey('P2', N * 10000); end;
            'tag': Ret := P.Tag.Value();
            'hdr': Ret := P.FiltFld.Value();
            'amt': Ret := '<' + P.Amount.Value() + '><' + P.AmountBZ.Value() + '><' + P."Line No.".Value() + '><' + P."No.".Value() + '>';
            'dec': Ret := Format(P.Amount.AsDecimal());
            'first': Ret := Format(P.First());
            'last': Ret := Format(P.Last());
            'next': Ret := Format(P.Next());
            'prev': Ret := Format(P.Previous());
            'rows': begin
                    if P.First() then
                        repeat
                            Got += P.Tag.Value() + ',';
                        until not P.Next();
                    Ret := Got;
                end;
            'db': begin
                    if Line.FindSet() then
                        repeat
                            Got += Line.Tag + '/' + Line."No." + ',';
                        until Line.Next() = 0;
                    Ret := Got;
                end;
            'act': P.Noop.Invoke();
            'upd': P.Upd.Invoke();
            'new': P.New();
            'recw': P.Tag.SetValue('X1');
            'recwno': P."No.".SetValue('I9');
            'edit': P.Edit().Invoke();
            'view': P.View().Invoke();
            'expand': P.Expand(true);
            'assert': P.Tag.AssertEquals(P.Tag.Value());
            'editable': Ret := Format(P.Editable()) + Format(P.Tag.Editable()) + Format(P.Tag.Enabled()) + Format(P.Tag.Visible());
            'caption': Ret := P.Caption();
            'getfilter': Ret := P.Filter.GetFilter("No.");
            'curkey': Ret := P.Filter.CurrentKey();
            'find': Ret := Format(P.FindFirstField(P.Tag, 'B2'));
            'findn': Ret := Format(P.FindNextField(P.Tag, 'B2'));
            'findp': Ret := Format(P.FindPreviousField(P.Tag, 'A2'));
            'fs': P.Filter.SetFilter("Document No.", Arg);
            'trap': Ret := Format(P.GetValidationError());
            'close': P.Close();
            'ok': P.OK().Invoke();
        end;
    end;
}

codeunit 64394 "LT WR2 H5 agr edit Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Observer: Codeunit "Probe Observer";
        Expected: Text;
        Log: Codeunit "LT WR2 Log";
    // CLAIM: a List with OnAfterGetRecord, GoToKey in OpenEdit; Cell('edit', 'go:A3;go:A1;close'): the rows shown, the trigger log, each step's result and the rows are those of the expected text.
    [Test]
    procedure H5_agr_edit_00()
    begin
        Observer.Discard();
        Expected := 'open:A1 A2 A3 B1 B2 B3 A1|go:A3=ok::|go:A1=ok::|close=ok::';
        Cell('edit', 'go:A3;go:A1;close');
    end;

    // CLAIM: a List with OnAfterGetRecord, GoToKey in OpenEdit; Cell('edit', 'go:A3;go:A1;tag;close'): the rows shown, the trigger log, each step's result and the rows are those of the expected text.
    [Test]
    procedure H5_agr_edit_04()
    begin
        Observer.Discard();
        Expected := 'open:A1 A2 A3 B1 B2 B3 A1|go:A3=ok::|go:A1=ok::|tag=ok:A1:|close=ok::';
        Cell('edit', 'go:A3;go:A1;tag;close');
    end;

    // CLAIM: a List with OnAfterGetRecord, GoToKey in OpenEdit; Cell('edit', 'go:A2;close'): the rows shown, the trigger log, each step's result and the rows are those of the expected text.
    [Test]
    procedure H5_agr_edit_06()
    begin
        Observer.Discard();
        Expected := 'open:A1 A2 A3 B1 B2 B3 A1|go:A2=ok::|close=ok::A2';
        Cell('edit', 'go:A2;close');
    end;

    // CLAIM: a List with OnAfterGetRecord, GoToKey in OpenEdit; Cell('edit', 'go:A1;close'): the rows shown, the trigger log, each step's result and the rows are those of the expected text.
    [Test]
    procedure H5_agr_edit_19()
    begin
        Observer.Discard();
        Expected := 'open:A1 A2 A3 B1 B2 B3 A1|go:A1=ok::|close=ok::';
        Cell('edit', 'go:A1;close');
    end;

    // CLAIM: a List with OnAfterGetRecord, GoToKey in OpenEdit; Cell('edit', 'last;go:A1;close'): the rows shown, the trigger log, each step's result and the rows are those of the expected text.
    [Test]
    procedure H5_agr_edit_20()
    begin
        Observer.Discard();
        Expected := 'open:A1 A2 A3 B1 B2 B3 A1|last=ok:Yes:|go:A1=ok::|close=ok::A1';
        Cell('edit', 'last;go:A1;close');
    end;

    local procedure Cell(OpenMode: Text; Script: Text)
    var
        P: TestPage "LT WR2 AGR";
        Step: Text;
        Out: Text;
        Outcome: Text;
        Ret: Text;
    begin
        Fill();
        Log.Take();
        if OpenMode = 'view' then P.OpenView() else P.OpenEdit();
        Out := 'open:' + Log.Take();
        foreach Step in Script.Split(';') do begin
            Ret := '';
            if TryStep(P, Step, Ret) then
                Outcome := 'ok'
            else
                Outcome := GetLastErrorCode();
            ClearLastError();
            Out += '|' + Step + '=' + Outcome + ':' + Ret + ':' + Log.Take();
        end;
        Observer.Observe('cell', DelChr(Out, '>', ' '));
        Observer.Expect('cell', Expected);
        Observer.Verify();
    end;

    local procedure Fill()
    var
        Line: Record "LT WR2 Line";
        Doc: Integer;
        N: Integer;
    begin
        Line.DeleteAll();
        for Doc := 1 to 2 do
            for N := 1 to 3 do begin
                Line.Init();
                Line."Document No." := 'P' + Format(Doc);
                Line."Line No." := N * 10000;
                Line."No." := 'I' + Format(N);
                Line.Amount := Doc * 10 + N;
                Line.Tag := CopyStr('AB', Doc, 1) + Format(N);
                Line.Insert();
            end;
    end;

    [TryFunction]
    local procedure TryStep(var P: TestPage "LT WR2 AGR"; Step: Text; var Ret: Text)
    var
        Op: Text;
        Arg: Text;
        N: Integer;
        Line: Record "LT WR2 Line";
        Got: Text;
    begin
        Op := Step.Split(':').Get(1);
        if Step.Contains(':') then Arg := Step.Split(':').Get(2);
        case Op of
            'f': begin P.FiltFld.SetValue(Arg); end;
            'go': begin Evaluate(N, CopyStr(Arg, 2, 1)); if CopyStr(Arg, 1, 1) = 'A' then P.GoToKey('P1', N * 10000) else P.GoToKey('P2', N * 10000); end;
            'tag': Ret := P.Tag.Value();
            'hdr': Ret := P.FiltFld.Value();
            'amt': Ret := '<' + P.Amount.Value() + '><' + P.AmountBZ.Value() + '><' + P."Line No.".Value() + '><' + P."No.".Value() + '>';
            'dec': Ret := Format(P.Amount.AsDecimal());
            'first': Ret := Format(P.First());
            'last': Ret := Format(P.Last());
            'next': Ret := Format(P.Next());
            'prev': Ret := Format(P.Previous());
            'rows': begin
                    if P.First() then
                        repeat
                            Got += P.Tag.Value() + ',';
                        until not P.Next();
                    Ret := Got;
                end;
            'db': begin
                    if Line.FindSet() then
                        repeat
                            Got += Line.Tag + '/' + Line."No." + ',';
                        until Line.Next() = 0;
                    Ret := Got;
                end;
            'act': P.Noop.Invoke();
            'upd': P.Upd.Invoke();
            'new': P.New();
            'recw': P.Tag.SetValue('X1');
            'recwno': P."No.".SetValue('I9');
            'edit': P.Edit().Invoke();
            'view': P.View().Invoke();
            'expand': P.Expand(true);
            'assert': P.Tag.AssertEquals(P.Tag.Value());
            'editable': Ret := Format(P.Editable()) + Format(P.Tag.Editable()) + Format(P.Tag.Enabled()) + Format(P.Tag.Visible());
            'caption': Ret := P.Caption();
            'getfilter': Ret := P.Filter.GetFilter("No.");
            'curkey': Ret := P.Filter.CurrentKey();
            'find': Ret := Format(P.FindFirstField(P.Tag, 'B2'));
            'findn': Ret := Format(P.FindNextField(P.Tag, 'B2'));
            'findp': Ret := Format(P.FindPreviousField(P.Tag, 'A2'));
            'fs': P.Filter.SetFilter("Document No.", Arg);
            'trap': Ret := Format(P.GetValidationError());
            'close': P.Close();
            'ok': P.OK().Invoke();
        end;
    end;
}

codeunit 64395 "LT WR2 H5 agr view Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    var
        Observer: Codeunit "Probe Observer";
        Expected: Text;
        Log: Codeunit "LT WR2 Log";
    // CLAIM: a List with OnAfterGetRecord, GoToKey in OpenView; Cell('view', 'go:A3;go:A1;close'): the rows shown, the trigger log, each step's result and the rows are those of the expected text.
    [Test]
    procedure H5_agr_view_00()
    begin
        Observer.Discard();
        Expected := 'open:A1 A2 A3 B1 B2 B3 A1|go:A3=ok::|go:A1=ok::|close=ok::';
        Cell('view', 'go:A3;go:A1;close');
    end;

    // CLAIM: a List with OnAfterGetRecord, GoToKey in OpenView; Cell('view', 'last;go:A1;close'): the rows shown, the trigger log, each step's result and the rows are those of the expected text.
    [Test]
    procedure H5_agr_view_20()
    begin
        Observer.Discard();
        Expected := 'open:A1 A2 A3 B1 B2 B3 A1|last=ok:Yes:|go:A1=ok::|close=ok::';
        Cell('view', 'last;go:A1;close');
    end;

    local procedure Cell(OpenMode: Text; Script: Text)
    var
        P: TestPage "LT WR2 AGR";
        Step: Text;
        Out: Text;
        Outcome: Text;
        Ret: Text;
    begin
        Fill();
        Log.Take();
        if OpenMode = 'view' then P.OpenView() else P.OpenEdit();
        Out := 'open:' + Log.Take();
        foreach Step in Script.Split(';') do begin
            Ret := '';
            if TryStep(P, Step, Ret) then
                Outcome := 'ok'
            else
                Outcome := GetLastErrorCode();
            ClearLastError();
            Out += '|' + Step + '=' + Outcome + ':' + Ret + ':' + Log.Take();
        end;
        Observer.Observe('cell', DelChr(Out, '>', ' '));
        Observer.Expect('cell', Expected);
        Observer.Verify();
    end;

    local procedure Fill()
    var
        Line: Record "LT WR2 Line";
        Doc: Integer;
        N: Integer;
    begin
        Line.DeleteAll();
        for Doc := 1 to 2 do
            for N := 1 to 3 do begin
                Line.Init();
                Line."Document No." := 'P' + Format(Doc);
                Line."Line No." := N * 10000;
                Line."No." := 'I' + Format(N);
                Line.Amount := Doc * 10 + N;
                Line.Tag := CopyStr('AB', Doc, 1) + Format(N);
                Line.Insert();
            end;
    end;

    [TryFunction]
    local procedure TryStep(var P: TestPage "LT WR2 AGR"; Step: Text; var Ret: Text)
    var
        Op: Text;
        Arg: Text;
        N: Integer;
        Line: Record "LT WR2 Line";
        Got: Text;
    begin
        Op := Step.Split(':').Get(1);
        if Step.Contains(':') then Arg := Step.Split(':').Get(2);
        case Op of
            'f': begin P.FiltFld.SetValue(Arg); end;
            'go': begin Evaluate(N, CopyStr(Arg, 2, 1)); if CopyStr(Arg, 1, 1) = 'A' then P.GoToKey('P1', N * 10000) else P.GoToKey('P2', N * 10000); end;
            'tag': Ret := P.Tag.Value();
            'hdr': Ret := P.FiltFld.Value();
            'amt': Ret := '<' + P.Amount.Value() + '><' + P.AmountBZ.Value() + '><' + P."Line No.".Value() + '><' + P."No.".Value() + '>';
            'dec': Ret := Format(P.Amount.AsDecimal());
            'first': Ret := Format(P.First());
            'last': Ret := Format(P.Last());
            'next': Ret := Format(P.Next());
            'prev': Ret := Format(P.Previous());
            'rows': begin
                    if P.First() then
                        repeat
                            Got += P.Tag.Value() + ',';
                        until not P.Next();
                    Ret := Got;
                end;
            'db': begin
                    if Line.FindSet() then
                        repeat
                            Got += Line.Tag + '/' + Line."No." + ',';
                        until Line.Next() = 0;
                    Ret := Got;
                end;
            'act': P.Noop.Invoke();
            'upd': P.Upd.Invoke();
            'new': P.New();
            'recw': P.Tag.SetValue('X1');
            'recwno': P."No.".SetValue('I9');
            'edit': P.Edit().Invoke();
            'view': P.View().Invoke();
            'expand': P.Expand(true);
            'assert': P.Tag.AssertEquals(P.Tag.Value());
            'editable': Ret := Format(P.Editable()) + Format(P.Tag.Editable()) + Format(P.Tag.Enabled()) + Format(P.Tag.Visible());
            'caption': Ret := P.Caption();
            'getfilter': Ret := P.Filter.GetFilter("No.");
            'curkey': Ret := P.Filter.CurrentKey();
            'find': Ret := Format(P.FindFirstField(P.Tag, 'B2'));
            'findn': Ret := Format(P.FindNextField(P.Tag, 'B2'));
            'findp': Ret := Format(P.FindPreviousField(P.Tag, 'A2'));
            'fs': P.Filter.SetFilter("Document No.", Arg);
            'trap': Ret := Format(P.GetValidationError());
            'close': P.Close();
            'ok': P.OK().Invoke();
        end;
    end;
}
