// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects in WorksheetListFiltersFixtures.al (names start with WLM: Doc enum, Info and Line
//   tables, Log codeunit, three part pages, nine host pages) and the test codeunit WLM Tests
// Probe: from al-runner issue 6924, runner pull request 10952 (worksheet and list landing, filters). Neighbors of the shapes that pull request
//   pins (WorksheetEnumEqFilter.al, WorksheetLandingParts.al, WorksheetLandingTriggers.al): a Worksheet or List page with a page part, a part
//   with Editable = false, a CardPart in the Content area, a ListPart in the FactBoxes area, a database source table, the host triggers
//   OnFindRecord/OnNextRecord/OnAfterGetRecord/OnAfterGetCurrRecord, an action that rewrites a temporary source table (Rec.Get(3) then
//   CurrPage.Update(false)), and 6, 12, 30 and 60 rows. Every cell opens with OpenEdit and with OpenView.
// Area: TestPage.Filter.SetFilter(DocType, '=Order') then Next/First/Last/Next on a Worksheet or List TestPage; the trigger log of the walk; the
//   rows left after the walk; the part's source rows after the page closes.
// Rows: Id 1..6 Quote/Order/Mock/Quote/Order/Blanket Order; Id 7 and up cycle through the enum by Id mod 4. The temporary pages get them from the
//   action Fill (Rec.Reset, Fill(n), FindFirst, CurrPage.Update(false)).
// local object: the page shapes (Worksheet, List, parts in two areas, Editable = false) are what the test checks.
// What BC did (identical on 27.5, 28.5 and 29.0 in every cell):
//   - TestPage.Filter.SetFilter(DocType, '=Order') is called only in the cells named drop (36 cells: Edit and View). There the cursor is first
//     moved with GoToKey(3) (the cell observes Id 3 as pos3), then SetFilter returns true, GetFilter returns '', the trigger log starts with
//     H.Find:- (a reload of all rows, no filter applied) and the cursor is on row 1 afterwards; the rows stay Id 1 to 6 and the blank row.
//     A page part, a database source table, host triggers and the row count do not change that.
//   - A Worksheet shows one extra blank row after the last record in Edit and in View mode: Last() lands on the last record, the next Next()
//     returns true on Id 0 (trigger log: OnAfterGetCurrRecord only, no OnFindRecord and no OnNextRecord). A List shows the blank row in Edit
//     mode only: in View mode its Next() after Last() returns false and stays on the last row. A List in View mode also opens without
//     OnAfterGetCurrRecord and fills with OnFindRecord '=><' instead of '=>'.
//   - After the action that rewrites the source rows (Rec.Get(3), CurrPage.Update(false)) the cursor is on row 3 and First() goes to row 1.
//   - The trigger log of the load: OnFindRecord '=>' then one OnNextRecord per row read (the first page reads at most 40 rows, Last() reads the
//     rest); see the Expect lines for the sequence per cell.
// BC versions: 27, 28, 29
codeunit 80721 "WLM Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "WLM Log";
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    var
        Line: Record "WLM Line";
        Info: Record "WLM Info";
    begin
        Line.DeleteAll();
        Info.DeleteAll();
        Log.Take();
        ClearLastError();
    end;

    [TryFunction]
    local procedure TrySet_xnB(var P: TestPage "WLM H xnB"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_xnB(Mode: Text; Cell: Text; Prefill: Boolean; WithLast: Boolean; MaxIds: Integer; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLM H xnB";
        Line: Record "WLM Line";
        Info: Record "WLM Info";
        Pfx: Text;
        Ids: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        if Prefill then begin
            Line.Fill(Log.Rows());
            Log.Take();
        end;
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        if Cell = 'fill3' then
            P.Fill3.Invoke()
        else
            P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        O.Observe(Pfx + 'pos', P.IdCtl.Value());
        if Cell = 'drop' then begin
            P.GoToKey(3);
            O.Observe(Pfx + 'pos3', P.IdCtl.Value());
            Log.Take();
            Ok := TrySet_xnB(P, 'DocType', '=Order');
            O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
            if not Ok then
                O.ObserveError(Pfx + 'err2');
            O.Observe(Pfx + 'log2', Log.Take());
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        if WithLast then begin
            O.Observe(Pfx + 'last', Format(P.Last()) + ':' + P.IdCtl.Value());
            O.Observe(Pfx + 'lastlog', Log.Take());
            O.Observe(Pfx + 'newrow', Format(P.Next()) + ':' + P.IdCtl.Value());
            O.Observe(Pfx + 'newrowlog', Log.Take());
            P.First();
            Log.Take();
        end;
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < MaxIds) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
        Ok := Info.Get('R3');
        O.Observe(Pfx + 'closedb', Format(Ok) + '|' + Info.Descr);
    end;

    [TryFunction]
    local procedure TrySet_xnBe(var P: TestPage "WLM H xnBe"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_xnBe(Mode: Text; Cell: Text; Prefill: Boolean; WithLast: Boolean; MaxIds: Integer; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLM H xnBe";
        Line: Record "WLM Line";
        Info: Record "WLM Info";
        Pfx: Text;
        Ids: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        if Prefill then begin
            Line.Fill(Log.Rows());
            Log.Take();
        end;
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        if Cell = 'fill3' then
            P.Fill3.Invoke()
        else
            P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        O.Observe(Pfx + 'pos', P.IdCtl.Value());
        if Cell = 'drop' then begin
            P.GoToKey(3);
            O.Observe(Pfx + 'pos3', P.IdCtl.Value());
            Log.Take();
            Ok := TrySet_xnBe(P, 'DocType', '=Order');
            O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
            if not Ok then
                O.ObserveError(Pfx + 'err2');
            O.Observe(Pfx + 'log2', Log.Take());
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        if WithLast then begin
            O.Observe(Pfx + 'last', Format(P.Last()) + ':' + P.IdCtl.Value());
            O.Observe(Pfx + 'lastlog', Log.Take());
            O.Observe(Pfx + 'newrow', Format(P.Next()) + ':' + P.IdCtl.Value());
            O.Observe(Pfx + 'newrowlog', Log.Take());
            P.First();
            Log.Take();
        end;
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < MaxIds) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
        Ok := Info.Get('R3');
        O.Observe(Pfx + 'closedb', Format(Ok) + '|' + Info.Descr);
    end;

    [TryFunction]
    local procedure TrySet_xcB(var P: TestPage "WLM H xcB"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_xcB(Mode: Text; Cell: Text; Prefill: Boolean; WithLast: Boolean; MaxIds: Integer; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLM H xcB";
        Line: Record "WLM Line";
        Info: Record "WLM Info";
        Pfx: Text;
        Ids: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        if Prefill then begin
            Line.Fill(Log.Rows());
            Log.Take();
        end;
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        if Cell = 'fill3' then
            P.Fill3.Invoke()
        else
            P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        O.Observe(Pfx + 'pos', P.IdCtl.Value());
        if Cell = 'drop' then begin
            P.GoToKey(3);
            O.Observe(Pfx + 'pos3', P.IdCtl.Value());
            Log.Take();
            Ok := TrySet_xcB(P, 'DocType', '=Order');
            O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
            if not Ok then
                O.ObserveError(Pfx + 'err2');
            O.Observe(Pfx + 'log2', Log.Take());
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        if WithLast then begin
            O.Observe(Pfx + 'last', Format(P.Last()) + ':' + P.IdCtl.Value());
            O.Observe(Pfx + 'lastlog', Log.Take());
            O.Observe(Pfx + 'newrow', Format(P.Next()) + ':' + P.IdCtl.Value());
            O.Observe(Pfx + 'newrowlog', Log.Take());
            P.First();
            Log.Take();
        end;
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < MaxIds) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
        Ok := Info.Get('R3');
        O.Observe(Pfx + 'closedb', Format(Ok) + '|' + Info.Descr);
    end;

    [TryFunction]
    local procedure TrySet_lnM(var P: TestPage "WLM H lnM"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_lnM(Mode: Text; Cell: Text; Prefill: Boolean; WithLast: Boolean; MaxIds: Integer; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLM H lnM";
        Line: Record "WLM Line";
        Info: Record "WLM Info";
        Pfx: Text;
        Ids: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        if Prefill then begin
            Line.Fill(Log.Rows());
            Log.Take();
        end;
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        if Cell = 'fill3' then
            P.Fill3.Invoke()
        else
            P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        O.Observe(Pfx + 'pos', P.IdCtl.Value());
        if Cell = 'drop' then begin
            P.GoToKey(3);
            O.Observe(Pfx + 'pos3', P.IdCtl.Value());
            Log.Take();
            Ok := TrySet_lnM(P, 'DocType', '=Order');
            O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
            if not Ok then
                O.ObserveError(Pfx + 'err2');
            O.Observe(Pfx + 'log2', Log.Take());
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        if WithLast then begin
            O.Observe(Pfx + 'last', Format(P.Last()) + ':' + P.IdCtl.Value());
            O.Observe(Pfx + 'lastlog', Log.Take());
            O.Observe(Pfx + 'newrow', Format(P.Next()) + ':' + P.IdCtl.Value());
            O.Observe(Pfx + 'newrowlog', Log.Take());
            P.First();
            Log.Take();
        end;
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < MaxIds) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
        Ok := Info.Get('R3');
        O.Observe(Pfx + 'closedb', Format(Ok) + '|' + Info.Descr);
    end;

    [TryFunction]
    local procedure TrySet_dlM(var P: TestPage "WLM H dlM"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_dlM(Mode: Text; Cell: Text; Prefill: Boolean; WithLast: Boolean; MaxIds: Integer; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLM H dlM";
        Line: Record "WLM Line";
        Info: Record "WLM Info";
        Pfx: Text;
        Ids: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        if Prefill then begin
            Line.Fill(Log.Rows());
            Log.Take();
        end;
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        if Cell = 'fill3' then
            P.Fill3.Invoke()
        else
            P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        O.Observe(Pfx + 'pos', P.IdCtl.Value());
        if Cell = 'drop' then begin
            P.GoToKey(3);
            O.Observe(Pfx + 'pos3', P.IdCtl.Value());
            Log.Take();
            Ok := TrySet_dlM(P, 'DocType', '=Order');
            O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
            if not Ok then
                O.ObserveError(Pfx + 'err2');
            O.Observe(Pfx + 'log2', Log.Take());
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        if WithLast then begin
            O.Observe(Pfx + 'last', Format(P.Last()) + ':' + P.IdCtl.Value());
            O.Observe(Pfx + 'lastlog', Log.Take());
            O.Observe(Pfx + 'newrow', Format(P.Next()) + ':' + P.IdCtl.Value());
            O.Observe(Pfx + 'newrowlog', Log.Take());
            P.First();
            Log.Take();
        end;
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < MaxIds) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
        Ok := Info.Get('R3');
        O.Observe(Pfx + 'closedb', Format(Ok) + '|' + Info.Descr);
    end;

    [TryFunction]
    local procedure TrySet_Wfnac(var P: TestPage "WLM H Wfnac"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_Wfnac(Mode: Text; Cell: Text; Prefill: Boolean; WithLast: Boolean; MaxIds: Integer; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLM H Wfnac";
        Line: Record "WLM Line";
        Info: Record "WLM Info";
        Pfx: Text;
        Ids: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        if Prefill then begin
            Line.Fill(Log.Rows());
            Log.Take();
        end;
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        if Cell = 'fill3' then
            P.Fill3.Invoke()
        else
            P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        O.Observe(Pfx + 'pos', P.IdCtl.Value());
        if Cell = 'drop' then begin
            P.GoToKey(3);
            O.Observe(Pfx + 'pos3', P.IdCtl.Value());
            Log.Take();
            Ok := TrySet_Wfnac(P, 'DocType', '=Order');
            O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
            if not Ok then
                O.ObserveError(Pfx + 'err2');
            O.Observe(Pfx + 'log2', Log.Take());
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        if WithLast then begin
            O.Observe(Pfx + 'last', Format(P.Last()) + ':' + P.IdCtl.Value());
            O.Observe(Pfx + 'lastlog', Log.Take());
            O.Observe(Pfx + 'newrow', Format(P.Next()) + ':' + P.IdCtl.Value());
            O.Observe(Pfx + 'newrowlog', Log.Take());
            P.First();
            Log.Take();
        end;
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < MaxIds) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
    end;

    [TryFunction]
    local procedure TrySet_Dfnac(var P: TestPage "WLM H Dfnac"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_Dfnac(Mode: Text; Cell: Text; Prefill: Boolean; WithLast: Boolean; MaxIds: Integer; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLM H Dfnac";
        Line: Record "WLM Line";
        Info: Record "WLM Info";
        Pfx: Text;
        Ids: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        if Prefill then begin
            Line.Fill(Log.Rows());
            Log.Take();
        end;
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        if Cell = 'fill3' then
            P.Fill3.Invoke()
        else
            P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        O.Observe(Pfx + 'pos', P.IdCtl.Value());
        if Cell = 'drop' then begin
            P.GoToKey(3);
            O.Observe(Pfx + 'pos3', P.IdCtl.Value());
            Log.Take();
            Ok := TrySet_Dfnac(P, 'DocType', '=Order');
            O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
            if not Ok then
                O.ObserveError(Pfx + 'err2');
            O.Observe(Pfx + 'log2', Log.Take());
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        if WithLast then begin
            O.Observe(Pfx + 'last', Format(P.Last()) + ':' + P.IdCtl.Value());
            O.Observe(Pfx + 'lastlog', Log.Take());
            O.Observe(Pfx + 'newrow', Format(P.Next()) + ':' + P.IdCtl.Value());
            O.Observe(Pfx + 'newrowlog', Log.Take());
            P.First();
            Log.Take();
        end;
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < MaxIds) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
    end;

    [TryFunction]
    local procedure TrySet_Lfnac(var P: TestPage "WLM H Lfnac"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_Lfnac(Mode: Text; Cell: Text; Prefill: Boolean; WithLast: Boolean; MaxIds: Integer; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLM H Lfnac";
        Line: Record "WLM Line";
        Info: Record "WLM Info";
        Pfx: Text;
        Ids: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        if Prefill then begin
            Line.Fill(Log.Rows());
            Log.Take();
        end;
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        if Cell = 'fill3' then
            P.Fill3.Invoke()
        else
            P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        O.Observe(Pfx + 'pos', P.IdCtl.Value());
        if Cell = 'drop' then begin
            P.GoToKey(3);
            O.Observe(Pfx + 'pos3', P.IdCtl.Value());
            Log.Take();
            Ok := TrySet_Lfnac(P, 'DocType', '=Order');
            O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
            if not Ok then
                O.ObserveError(Pfx + 'err2');
            O.Observe(Pfx + 'log2', Log.Take());
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        if WithLast then begin
            O.Observe(Pfx + 'last', Format(P.Last()) + ':' + P.IdCtl.Value());
            O.Observe(Pfx + 'lastlog', Log.Take());
            O.Observe(Pfx + 'newrow', Format(P.Next()) + ':' + P.IdCtl.Value());
            O.Observe(Pfx + 'newrowlog', Log.Take());
            P.First();
            Log.Take();
        end;
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < MaxIds) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
    end;

    [TryFunction]
    local procedure TrySet_Waa(var P: TestPage "WLM H Waa"; Fld: Text; Txt: Text)
    begin
        case Fld of
            'DocType':
                P.Filter.SetFilter(DocType, Txt);
            'IsHist':
                P.Filter.SetFilter(IsHist, Txt);
        end;
    end;

    local procedure Run_Waa(Mode: Text; Cell: Text; Prefill: Boolean; WithLast: Boolean; MaxIds: Integer; var O: Codeunit "Probe Observer")
    var
        P: TestPage "WLM H Waa";
        Line: Record "WLM Line";
        Info: Record "WLM Info";
        Pfx: Text;
        Ids: Text;
        Ok: Boolean;
        Count: Integer;
    begin
        Initialize();
        Pfx := Mode + '.' + Cell + '.';
        if Prefill then begin
            Line.Fill(Log.Rows());
            Log.Take();
        end;
        if Mode = 'Edit' then
            P.OpenEdit()
        else
            P.OpenView();
        O.Observe(Pfx + 'open', Log.Take());
        if Cell = 'fill3' then
            P.Fill3.Invoke()
        else
            P.Fill.Invoke();
        O.Observe(Pfx + 'fill', Log.Take());
        O.Observe(Pfx + 'pos', P.IdCtl.Value());
        if Cell = 'drop' then begin
            P.GoToKey(3);
            O.Observe(Pfx + 'pos3', P.IdCtl.Value());
            Log.Take();
            Ok := TrySet_Waa(P, 'DocType', '=Order');
            O.Observe(Pfx + 's2', Format(Ok) + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value());
            if not Ok then
                O.ObserveError(Pfx + 'err2');
            O.Observe(Pfx + 'log2', Log.Take());
        end;
        O.Observe(Pfx + 'next', Format(P.Next()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'nextlog', Log.Take());
        O.Observe(Pfx + 'first', Format(P.First()) + ':' + P.IdCtl.Value());
        O.Observe(Pfx + 'firstlog', Log.Take());
        if WithLast then begin
            O.Observe(Pfx + 'last', Format(P.Last()) + ':' + P.IdCtl.Value());
            O.Observe(Pfx + 'lastlog', Log.Take());
            O.Observe(Pfx + 'newrow', Format(P.Next()) + ':' + P.IdCtl.Value());
            O.Observe(Pfx + 'newrowlog', Log.Take());
            P.First();
            Log.Take();
        end;
        Ids := P.IdCtl.Value();
        while P.Next() and (Count < MaxIds) do begin
            Ids += ',' + P.IdCtl.Value();
            Count += 1;
        end;
        O.Observe(Pfx + 'ids', Ids);
        P.Close();
    end;

    // CLAIM: WLM H xnB, drop, Edit: ids 1,2,3,4,5,6,0; first Yes:1
    [Test]
    procedure Cell_xnB_drop_Edit()
    begin
        Log.SetRows(0);
        Run_xnB('Edit', 'drop', false, false, 10, Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;F.AGCR:;F.AGCR:;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.pos', '1');
        Observer.Expect('Edit.drop.pos3', '3');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;

    // CLAIM: WLM H xnB, drop, View: ids 1,2,3,4,5,6,0; first Yes:1
    [Test]
    procedure Cell_xnB_drop_View()
    begin
        Log.SetRows(0);
        Run_xnB('View', 'drop', false, false, 10, Observer);
        Log.SetRows(0);
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;F.AGCR:;F.AGCR:;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.pos', '1');
        Observer.Expect('View.drop.pos3', '3');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;

    // CLAIM: WLM H xnBe, drop, Edit: ids 1,2,3,4,5,6,0; first Yes:1
    [Test]
    procedure Cell_xnBe_drop_Edit()
    begin
        Log.SetRows(0);
        Run_xnBe('Edit', 'drop', false, false, 10, Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;F.AGCR:;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.pos', '1');
        Observer.Expect('Edit.drop.pos3', '3');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;

    // CLAIM: WLM H xnBe, drop, View: ids 1,2,3,4,5,6,0; first Yes:1
    [Test]
    procedure Cell_xnBe_drop_View()
    begin
        Log.SetRows(0);
        Run_xnBe('View', 'drop', false, false, 10, Observer);
        Log.SetRows(0);
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;F.AGCR:;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.pos', '1');
        Observer.Expect('View.drop.pos3', '3');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;

    // CLAIM: WLM H xcB, drop, Edit: ids 1,2,3,4,5,6,0; first Yes:1
    [Test]
    procedure Cell_xcB_drop_Edit()
    begin
        Log.SetRows(0);
        Run_xcB('Edit', 'drop', false, false, 10, Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;F.AGCR:;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.pos', '1');
        Observer.Expect('Edit.drop.pos3', '3');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;

    // CLAIM: WLM H xcB, drop, View: ids 1,2,3,4,5,6,0; first Yes:1
    [Test]
    procedure Cell_xcB_drop_View()
    begin
        Log.SetRows(0);
        Run_xcB('View', 'drop', false, false, 10, Observer);
        Log.SetRows(0);
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.AGCR:;F.AGCR:;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.pos', '1');
        Observer.Expect('View.drop.pos3', '3');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;

    // CLAIM: WLM H lnM, drop, Edit: ids 1,2,3,4,5,6,0; first Yes:1
    [Test]
    procedure Cell_lnM_drop_Edit()
    begin
        Log.SetRows(0);
        Run_lnM('Edit', 'drop', false, false, 10, Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;F.AGCR:;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;F.Find:=>;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.pos', '1');
        Observer.Expect('Edit.drop.pos3', '3');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.Find:=><;F.AGR:R2;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;

    // CLAIM: WLM H lnM, drop, View: ids 1,2,3,4,5,6,0; first Yes:1
    [Test]
    procedure Cell_lnM_drop_View()
    begin
        Log.SetRows(0);
        Run_lnM('View', 'drop', false, false, 10, Observer);
        Log.SetRows(0);
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;F.AGCR:;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;F.Find:=>;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.pos', '1');
        Observer.Expect('View.drop.pos3', '3');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.Find:=><;F.AGR:R2;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;

    // CLAIM: WLM H dlM, drop, Edit, rows inserted before the open: ids 1,2,3,4,5,6,0; first Yes:1
    [Test]
    procedure Cell_dlM_drop_pre_Edit()
    begin
        Log.SetRows(0);
        Run_dlM('Edit', 'drop', true, false, 10, Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=>;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;F.Find:=>;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.pos', '1');
        Observer.Expect('Edit.drop.pos3', '3');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.Find:=><;F.AGR:R2;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;

    // CLAIM: WLM H dlM, drop, View, rows inserted before the open: ids 1,2,3,4,5,6,0; first Yes:1
    [Test]
    procedure Cell_dlM_drop_pre_View()
    begin
        Log.SetRows(0);
        Run_dlM('View', 'drop', true, false, 10, Observer);
        Log.SetRows(0);
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=>;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;F.Find:=>;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.pos', '1');
        Observer.Expect('View.drop.pos3', '3');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.Find:=><;F.AGR:R2;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;

    // CLAIM: WLM H dlM, drop, Edit: ids 1,2,3,4,5,6,0; first Yes:1
    [Test]
    procedure Cell_dlM_drop_Edit()
    begin
        Log.SetRows(0);
        Run_dlM('Edit', 'drop', false, false, 10, Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;F.AGCR:;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;F.Find:=>;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.pos', '1');
        Observer.Expect('Edit.drop.pos3', '3');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.Find:=><;F.AGR:R2;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('Edit.drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;

    // CLAIM: WLM H dlM, drop, View: ids 1,2,3,4,5,6,0; first Yes:1
    [Test]
    procedure Cell_dlM_drop_View()
    begin
        Log.SetRows(0);
        Run_dlM('View', 'drop', false, false, 10, Observer);
        Log.SetRows(0);
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;F.Find:=><;F.AGCR:;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;F.Find:=>;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.pos', '1');
        Observer.Expect('View.drop.pos3', '3');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;F.Find:=><;F.AGR:R2;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R2;F.AGCR:R2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;F.Find:=><;F.AGR:R1;F.Next:1>0;F.Next:-1>0;F.Find:=;F.AGR:R1;F.AGCR:R1;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Expect('View.drop.closedb', 'Yes|I3');
        Observer.Verify();
    end;

    // CLAIM: WLM H Wfnac, drop, Edit, then Last and Next past the end: ids 1,2,3,4,5,6,0; first Yes:1
    [Test]
    procedure Cell_Wfnac_drop_Edit()
    begin
        Log.SetRows(0);
        Run_Wfnac('Edit', 'drop', false, true, 10, Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.pos', '1');
        Observer.Expect('Edit.drop.pos3', '3');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.last', 'Yes:6');
        Observer.Expect('Edit.drop.lastlog', 'H.AGCR:0;H.AGR:6;H.Find:=;H.AGR:6;H.AGCR:6;');
        Observer.Expect('Edit.drop.newrow', 'Yes:0');
        Observer.Expect('Edit.drop.newrowlog', 'H.AGCR:0;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Wfnac, drop, View, then Last and Next past the end: ids 1,2,3,4,5,6,0; first Yes:1
    [Test]
    procedure Cell_Wfnac_drop_View()
    begin
        Log.SetRows(0);
        Run_Wfnac('View', 'drop', false, true, 10, Observer);
        Log.SetRows(0);
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.pos', '1');
        Observer.Expect('View.drop.pos3', '3');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.last', 'Yes:6');
        Observer.Expect('View.drop.lastlog', 'H.AGCR:0;H.AGR:6;H.Find:=;H.AGR:6;H.AGCR:6;');
        Observer.Expect('View.drop.newrow', 'Yes:0');
        Observer.Expect('View.drop.newrowlog', 'H.AGCR:0;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Dfnac, drop, Edit, then Last and Next past the end: ids 1,2,3,4,5,6,0; first Yes:1
    [Test]
    procedure Cell_Dfnac_drop_Edit()
    begin
        Log.SetRows(0);
        Run_Dfnac('Edit', 'drop', false, true, 10, Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.pos', '1');
        Observer.Expect('Edit.drop.pos3', '3');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.last', 'Yes:6');
        Observer.Expect('Edit.drop.lastlog', 'H.AGCR:0;H.AGR:6;H.Find:=;H.AGR:6;H.AGCR:6;');
        Observer.Expect('Edit.drop.newrow', 'Yes:0');
        Observer.Expect('Edit.drop.newrowlog', 'H.AGCR:0;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Dfnac, drop, View, then Last and Next past the end: ids 1,2,3,4,5,6,0; first Yes:1
    [Test]
    procedure Cell_Dfnac_drop_View()
    begin
        Log.SetRows(0);
        Run_Dfnac('View', 'drop', false, true, 10, Observer);
        Log.SetRows(0);
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.pos', '1');
        Observer.Expect('View.drop.pos3', '3');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.last', 'Yes:6');
        Observer.Expect('View.drop.lastlog', 'H.AGCR:0;H.AGR:6;H.Find:=;H.AGR:6;H.AGCR:6;');
        Observer.Expect('View.drop.newrow', 'Yes:0');
        Observer.Expect('View.drop.newrowlog', 'H.AGCR:0;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Lfnac, drop, Edit, then Last and Next past the end: ids 1,2,3,4,5,6,0; first Yes:1
    [Test]
    procedure Cell_Lfnac_drop_Edit()
    begin
        Log.SetRows(0);
        Run_Lfnac('Edit', 'drop', false, true, 10, Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.pos', '1');
        Observer.Expect('Edit.drop.pos3', '3');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.last', 'Yes:6');
        Observer.Expect('Edit.drop.lastlog', 'H.AGCR:0;H.AGR:6;H.Find:=;H.AGR:6;H.AGCR:6;');
        Observer.Expect('Edit.drop.newrow', 'Yes:0');
        Observer.Expect('Edit.drop.newrowlog', 'H.AGCR:0;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Lfnac, drop, View, then Last and Next past the end: ids 1,2,3,4,5,6; first Yes:1
    [Test]
    procedure Cell_Lfnac_drop_View()
    begin
        Log.SetRows(0);
        Run_Lfnac('View', 'drop', false, true, 10, Observer);
        Log.SetRows(0);
        Observer.Expect('View.drop.open', 'H.Find:=><;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=><;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.pos', '1');
        Observer.Expect('View.drop.pos3', '3');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.last', 'Yes:6');
        Observer.Expect('View.drop.lastlog', 'H.AGR:6;H.Find:=;H.AGR:6;H.AGCR:6;');
        Observer.Expect('View.drop.newrow', 'No:6');
        Observer.Expect('View.drop.newrowlog', '-');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6');
        Observer.Verify();
    end;

    // CLAIM: WLM H Wfnac, fill3, Edit: ids 1,2,3,4,5,6,0; first Yes:1
    [Test]
    procedure Cell_Wfnac_fill3_Edit()
    begin
        Log.SetRows(0);
        Run_Wfnac('Edit', 'fill3', false, false, 10, Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.fill3.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.fill3.fill', 'H.AGR:3;H.Find:=>;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Next:-1>-1;H.AGR:2;H.Next:-1>-1;H.AGR:1;H.Next:-1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.fill3.pos', '3');
        Observer.Expect('Edit.fill3.next', 'Yes:4');
        Observer.Expect('Edit.fill3.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;');
        Observer.Expect('Edit.fill3.first', 'Yes:1');
        Observer.Expect('Edit.fill3.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.fill3.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Wfnac, fill3, View: ids 1,2,3,4,5,6,0; first Yes:1
    [Test]
    procedure Cell_Wfnac_fill3_View()
    begin
        Log.SetRows(0);
        Run_Wfnac('View', 'fill3', false, false, 10, Observer);
        Log.SetRows(0);
        Observer.Expect('View.fill3.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.fill3.fill', 'H.AGR:3;H.Find:=>;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Next:-1>-1;H.AGR:2;H.Next:-1>-1;H.AGR:1;H.Next:-1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.fill3.pos', '3');
        Observer.Expect('View.fill3.next', 'Yes:4');
        Observer.Expect('View.fill3.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;');
        Observer.Expect('View.fill3.first', 'Yes:1');
        Observer.Expect('View.fill3.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.fill3.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Waa, fill3, Edit: ids 1,2,3,4,5,6,0; first Yes:1
    [Test]
    procedure Cell_Waa_fill3_Edit()
    begin
        Log.SetRows(0);
        Run_Waa('Edit', 'fill3', false, false, 10, Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.fill3.open', '-');
        Observer.Expect('Edit.fill3.fill', 'H.AGR:3;H.AGR:3;H.AGR:4;H.AGR:5;H.AGR:6;H.AGR:3;H.AGR:2;H.AGR:1;');
        Observer.Expect('Edit.fill3.pos', '3');
        Observer.Expect('Edit.fill3.next', 'Yes:4');
        Observer.Expect('Edit.fill3.nextlog', '-');
        Observer.Expect('Edit.fill3.first', 'Yes:1');
        Observer.Expect('Edit.fill3.firstlog', '-');
        Observer.Expect('Edit.fill3.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Waa, fill3, View: ids 1,2,3,4,5,6,0; first Yes:1
    [Test]
    procedure Cell_Waa_fill3_View()
    begin
        Log.SetRows(0);
        Run_Waa('View', 'fill3', false, false, 10, Observer);
        Log.SetRows(0);
        Observer.Expect('View.fill3.open', '-');
        Observer.Expect('View.fill3.fill', 'H.AGR:3;H.AGR:3;H.AGR:4;H.AGR:5;H.AGR:6;H.AGR:3;H.AGR:2;H.AGR:1;');
        Observer.Expect('View.fill3.pos', '3');
        Observer.Expect('View.fill3.next', 'Yes:4');
        Observer.Expect('View.fill3.nextlog', '-');
        Observer.Expect('View.fill3.first', 'Yes:1');
        Observer.Expect('View.fill3.firstlog', '-');
        Observer.Expect('View.fill3.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Dfnac, fill3, Edit: ids 1,2,3,4,5,6,0; first Yes:1
    [Test]
    procedure Cell_Dfnac_fill3_Edit()
    begin
        Log.SetRows(0);
        Run_Dfnac('Edit', 'fill3', false, false, 10, Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.fill3.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.fill3.fill', 'H.AGR:3;H.Find:=>;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Next:-1>-1;H.AGR:2;H.Next:-1>-1;H.AGR:1;H.Next:-1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.fill3.pos', '3');
        Observer.Expect('Edit.fill3.next', 'Yes:4');
        Observer.Expect('Edit.fill3.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;');
        Observer.Expect('Edit.fill3.first', 'Yes:1');
        Observer.Expect('Edit.fill3.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.fill3.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Dfnac, fill3, View: ids 1,2,3,4,5,6,0; first Yes:1
    [Test]
    procedure Cell_Dfnac_fill3_View()
    begin
        Log.SetRows(0);
        Run_Dfnac('View', 'fill3', false, false, 10, Observer);
        Log.SetRows(0);
        Observer.Expect('View.fill3.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.fill3.fill', 'H.AGR:3;H.Find:=>;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Next:-1>-1;H.AGR:2;H.Next:-1>-1;H.AGR:1;H.Next:-1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.fill3.pos', '3');
        Observer.Expect('View.fill3.next', 'Yes:4');
        Observer.Expect('View.fill3.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;');
        Observer.Expect('View.fill3.first', 'Yes:1');
        Observer.Expect('View.fill3.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.fill3.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Lfnac, fill3, Edit: ids 1,2,3,4,5,6,0; first Yes:1
    [Test]
    procedure Cell_Lfnac_fill3_Edit()
    begin
        Log.SetRows(0);
        Run_Lfnac('Edit', 'fill3', false, false, 10, Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.fill3.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.fill3.fill', 'H.AGR:3;H.Find:=>;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Next:-1>-1;H.AGR:2;H.Next:-1>-1;H.AGR:1;H.Next:-1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('Edit.fill3.pos', '3');
        Observer.Expect('Edit.fill3.next', 'Yes:4');
        Observer.Expect('Edit.fill3.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;');
        Observer.Expect('Edit.fill3.first', 'Yes:1');
        Observer.Expect('Edit.fill3.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.fill3.ids', '1,2,3,4,5,6,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Lfnac, fill3, View: ids 1,2,3,4,5,6; first Yes:1
    [Test]
    procedure Cell_Lfnac_fill3_View()
    begin
        Log.SetRows(0);
        Run_Lfnac('View', 'fill3', false, false, 10, Observer);
        Log.SetRows(0);
        Observer.Expect('View.fill3.open', 'H.Find:=><;');
        Observer.Expect('View.fill3.fill', 'H.AGR:3;H.Find:=><;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>0;H.AGR:3;H.Next:-1>-1;H.AGR:2;H.Next:-1>-1;H.AGR:1;H.Next:-1>0;H.AGR:3;H.Find:=;H.AGR:3;H.AGCR:3;');
        Observer.Expect('View.fill3.pos', '3');
        Observer.Expect('View.fill3.next', 'Yes:4');
        Observer.Expect('View.fill3.nextlog', 'H.AGR:4;H.Find:=;H.AGR:4;H.AGCR:4;');
        Observer.Expect('View.fill3.first', 'Yes:1');
        Observer.Expect('View.fill3.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.fill3.ids', '1,2,3,4,5,6');
        Observer.Verify();
    end;

    // CLAIM: WLM H Wfnac, drop, Edit, 12 rows, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,0; first Yes:1
    [Test]
    procedure Cell_Wfnac_drop_r12_Edit()
    begin
        Log.SetRows(12);
        Run_Wfnac('Edit', 'drop', false, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.pos', '1');
        Observer.Expect('Edit.drop.pos3', '3');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.last', 'Yes:12');
        Observer.Expect('Edit.drop.lastlog', 'H.AGCR:0;H.AGR:12;H.Find:=;H.AGR:12;H.AGCR:12;');
        Observer.Expect('Edit.drop.newrow', 'Yes:0');
        Observer.Expect('Edit.drop.newrowlog', 'H.AGCR:0;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,7,8,9,10,11,12,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Wfnac, drop, View, 12 rows, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,0; first Yes:1
    [Test]
    procedure Cell_Wfnac_drop_r12_View()
    begin
        Log.SetRows(12);
        Run_Wfnac('View', 'drop', false, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.pos', '1');
        Observer.Expect('View.drop.pos3', '3');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.last', 'Yes:12');
        Observer.Expect('View.drop.lastlog', 'H.AGCR:0;H.AGR:12;H.Find:=;H.AGR:12;H.AGCR:12;');
        Observer.Expect('View.drop.newrow', 'Yes:0');
        Observer.Expect('View.drop.newrowlog', 'H.AGCR:0;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,7,8,9,10,11,12,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Wfnac, plain, Edit, 12 rows, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,0; first Yes:1
    [Test]
    procedure Cell_Wfnac_plain_r12_Edit()
    begin
        Log.SetRows(12);
        Run_Wfnac('Edit', 'plain', false, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.plain.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.plain.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.plain.pos', '1');
        Observer.Expect('Edit.plain.next', 'Yes:2');
        Observer.Expect('Edit.plain.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.plain.first', 'Yes:1');
        Observer.Expect('Edit.plain.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.plain.last', 'Yes:12');
        Observer.Expect('Edit.plain.lastlog', 'H.AGCR:0;H.AGR:12;H.Find:=;H.AGR:12;H.AGCR:12;');
        Observer.Expect('Edit.plain.newrow', 'Yes:0');
        Observer.Expect('Edit.plain.newrowlog', 'H.AGCR:0;');
        Observer.Expect('Edit.plain.ids', '1,2,3,4,5,6,7,8,9,10,11,12,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Wfnac, plain, View, 12 rows, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,0; first Yes:1
    [Test]
    procedure Cell_Wfnac_plain_r12_View()
    begin
        Log.SetRows(12);
        Run_Wfnac('View', 'plain', false, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('View.plain.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.plain.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.plain.pos', '1');
        Observer.Expect('View.plain.next', 'Yes:2');
        Observer.Expect('View.plain.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.plain.first', 'Yes:1');
        Observer.Expect('View.plain.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.plain.last', 'Yes:12');
        Observer.Expect('View.plain.lastlog', 'H.AGCR:0;H.AGR:12;H.Find:=;H.AGR:12;H.AGCR:12;');
        Observer.Expect('View.plain.newrow', 'Yes:0');
        Observer.Expect('View.plain.newrowlog', 'H.AGCR:0;');
        Observer.Expect('View.plain.ids', '1,2,3,4,5,6,7,8,9,10,11,12,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Dfnac, drop, Edit, 12 rows, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,0; first Yes:1
    [Test]
    procedure Cell_Dfnac_drop_r12_Edit()
    begin
        Log.SetRows(12);
        Run_Dfnac('Edit', 'drop', false, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.pos', '1');
        Observer.Expect('Edit.drop.pos3', '3');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.last', 'Yes:12');
        Observer.Expect('Edit.drop.lastlog', 'H.AGCR:0;H.AGR:12;H.Find:=;H.AGR:12;H.AGCR:12;');
        Observer.Expect('Edit.drop.newrow', 'Yes:0');
        Observer.Expect('Edit.drop.newrowlog', 'H.AGCR:0;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,7,8,9,10,11,12,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Dfnac, drop, View, 12 rows, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,0; first Yes:1
    [Test]
    procedure Cell_Dfnac_drop_r12_View()
    begin
        Log.SetRows(12);
        Run_Dfnac('View', 'drop', false, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.pos', '1');
        Observer.Expect('View.drop.pos3', '3');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.last', 'Yes:12');
        Observer.Expect('View.drop.lastlog', 'H.AGCR:0;H.AGR:12;H.Find:=;H.AGR:12;H.AGCR:12;');
        Observer.Expect('View.drop.newrow', 'Yes:0');
        Observer.Expect('View.drop.newrowlog', 'H.AGCR:0;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,7,8,9,10,11,12,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Dfnac, plain, Edit, 12 rows, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,0; first Yes:1
    [Test]
    procedure Cell_Dfnac_plain_r12_Edit()
    begin
        Log.SetRows(12);
        Run_Dfnac('Edit', 'plain', false, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.plain.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.plain.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.plain.pos', '1');
        Observer.Expect('Edit.plain.next', 'Yes:2');
        Observer.Expect('Edit.plain.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.plain.first', 'Yes:1');
        Observer.Expect('Edit.plain.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.plain.last', 'Yes:12');
        Observer.Expect('Edit.plain.lastlog', 'H.AGCR:0;H.AGR:12;H.Find:=;H.AGR:12;H.AGCR:12;');
        Observer.Expect('Edit.plain.newrow', 'Yes:0');
        Observer.Expect('Edit.plain.newrowlog', 'H.AGCR:0;');
        Observer.Expect('Edit.plain.ids', '1,2,3,4,5,6,7,8,9,10,11,12,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Dfnac, plain, View, 12 rows, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,0; first Yes:1
    [Test]
    procedure Cell_Dfnac_plain_r12_View()
    begin
        Log.SetRows(12);
        Run_Dfnac('View', 'plain', false, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('View.plain.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.plain.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.plain.pos', '1');
        Observer.Expect('View.plain.next', 'Yes:2');
        Observer.Expect('View.plain.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.plain.first', 'Yes:1');
        Observer.Expect('View.plain.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.plain.last', 'Yes:12');
        Observer.Expect('View.plain.lastlog', 'H.AGCR:0;H.AGR:12;H.Find:=;H.AGR:12;H.AGCR:12;');
        Observer.Expect('View.plain.newrow', 'Yes:0');
        Observer.Expect('View.plain.newrowlog', 'H.AGCR:0;');
        Observer.Expect('View.plain.ids', '1,2,3,4,5,6,7,8,9,10,11,12,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Dfnac, drop, Edit, 12 rows, rows inserted before the open, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,0; first Yes:1
    [Test]
    procedure Cell_Dfnac_drop_r12_pre_Edit()
    begin
        Log.SetRows(12);
        Run_Dfnac('Edit', 'drop', true, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.pos', '1');
        Observer.Expect('Edit.drop.pos3', '3');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.last', 'Yes:12');
        Observer.Expect('Edit.drop.lastlog', 'H.AGCR:0;H.AGR:12;H.Find:=;H.AGR:12;H.AGCR:12;');
        Observer.Expect('Edit.drop.newrow', 'Yes:0');
        Observer.Expect('Edit.drop.newrowlog', 'H.AGCR:0;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,7,8,9,10,11,12,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Dfnac, drop, View, 12 rows, rows inserted before the open, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,0; first Yes:1
    [Test]
    procedure Cell_Dfnac_drop_r12_pre_View()
    begin
        Log.SetRows(12);
        Run_Dfnac('View', 'drop', true, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.pos', '1');
        Observer.Expect('View.drop.pos3', '3');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.last', 'Yes:12');
        Observer.Expect('View.drop.lastlog', 'H.AGCR:0;H.AGR:12;H.Find:=;H.AGR:12;H.AGCR:12;');
        Observer.Expect('View.drop.newrow', 'Yes:0');
        Observer.Expect('View.drop.newrowlog', 'H.AGCR:0;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,7,8,9,10,11,12,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Dfnac, plain, Edit, 12 rows, rows inserted before the open, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,0; first Yes:1
    [Test]
    procedure Cell_Dfnac_plain_r12_pre_Edit()
    begin
        Log.SetRows(12);
        Run_Dfnac('Edit', 'plain', true, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.plain.open', 'H.Find:=><;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.plain.fill', 'H.AGR:1;H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.plain.pos', '1');
        Observer.Expect('Edit.plain.next', 'Yes:2');
        Observer.Expect('Edit.plain.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.plain.first', 'Yes:1');
        Observer.Expect('Edit.plain.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.plain.last', 'Yes:12');
        Observer.Expect('Edit.plain.lastlog', 'H.AGCR:0;H.AGR:12;H.Find:=;H.AGR:12;H.AGCR:12;');
        Observer.Expect('Edit.plain.newrow', 'Yes:0');
        Observer.Expect('Edit.plain.newrowlog', 'H.AGCR:0;');
        Observer.Expect('Edit.plain.ids', '1,2,3,4,5,6,7,8,9,10,11,12,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Dfnac, plain, View, 12 rows, rows inserted before the open, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,0; first Yes:1
    [Test]
    procedure Cell_Dfnac_plain_r12_pre_View()
    begin
        Log.SetRows(12);
        Run_Dfnac('View', 'plain', true, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('View.plain.open', 'H.Find:=><;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.plain.fill', 'H.AGR:1;H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>0;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.plain.pos', '1');
        Observer.Expect('View.plain.next', 'Yes:2');
        Observer.Expect('View.plain.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.plain.first', 'Yes:1');
        Observer.Expect('View.plain.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.plain.last', 'Yes:12');
        Observer.Expect('View.plain.lastlog', 'H.AGCR:0;H.AGR:12;H.Find:=;H.AGR:12;H.AGCR:12;');
        Observer.Expect('View.plain.newrow', 'Yes:0');
        Observer.Expect('View.plain.newrowlog', 'H.AGCR:0;');
        Observer.Expect('View.plain.ids', '1,2,3,4,5,6,7,8,9,10,11,12,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Wfnac, drop, Edit, 30 rows, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,0; first Yes:1
    [Test]
    procedure Cell_Wfnac_drop_r30_Edit()
    begin
        Log.SetRows(30);
        Run_Wfnac('Edit', 'drop', false, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Next:-1>0;H.AGR:20;H.Next:1>1;H.AGR:21;H.Next:1>1;H.AGR:22;H.Next:1>1;H.AGR:23;H.Next:1>1;H.AGR:24;H.Next:1>1;H.AGR:25;H.Next:1>1;H.AGR:26;H.Next:1>1;H.AGR:27;H.Next:1>1;H.AGR:28;H.Next:1>1;H.AGR:29;H.Next:1>1;H.AGR:30;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.pos', '1');
        Observer.Expect('Edit.drop.pos3', '3');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.AGR:20;H.Next:1>1;H.AGR:21;H.Next:1>1;H.AGR:22;H.Next:1>1;H.AGR:23;H.Next:1>1;H.AGR:24;H.Next:1>1;H.AGR:25;H.Next:1>1;H.AGR:26;H.Next:1>1;H.AGR:27;H.Next:1>1;H.AGR:28;H.Next:1>1;H.AGR:29;H.Next:1>1;H.AGR:30;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.last', 'Yes:30');
        Observer.Expect('Edit.drop.lastlog', 'H.AGCR:0;H.AGR:30;H.Find:=;H.AGR:30;H.AGCR:30;');
        Observer.Expect('Edit.drop.newrow', 'Yes:0');
        Observer.Expect('Edit.drop.newrowlog', 'H.AGCR:0;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Wfnac, drop, View, 30 rows, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,0; first Yes:1
    [Test]
    procedure Cell_Wfnac_drop_r30_View()
    begin
        Log.SetRows(30);
        Run_Wfnac('View', 'drop', false, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Next:-1>0;H.AGR:20;H.Next:1>1;H.AGR:21;H.Next:1>1;H.AGR:22;H.Next:1>1;H.AGR:23;H.Next:1>1;H.AGR:24;H.Next:1>1;H.AGR:25;H.Next:1>1;H.AGR:26;H.Next:1>1;H.AGR:27;H.Next:1>1;H.AGR:28;H.Next:1>1;H.AGR:29;H.Next:1>1;H.AGR:30;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.pos', '1');
        Observer.Expect('View.drop.pos3', '3');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.AGR:20;H.Next:1>1;H.AGR:21;H.Next:1>1;H.AGR:22;H.Next:1>1;H.AGR:23;H.Next:1>1;H.AGR:24;H.Next:1>1;H.AGR:25;H.Next:1>1;H.AGR:26;H.Next:1>1;H.AGR:27;H.Next:1>1;H.AGR:28;H.Next:1>1;H.AGR:29;H.Next:1>1;H.AGR:30;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.last', 'Yes:30');
        Observer.Expect('View.drop.lastlog', 'H.AGCR:0;H.AGR:30;H.Find:=;H.AGR:30;H.AGCR:30;');
        Observer.Expect('View.drop.newrow', 'Yes:0');
        Observer.Expect('View.drop.newrowlog', 'H.AGCR:0;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Wfnac, plain, Edit, 30 rows, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,0; first Yes:1
    [Test]
    procedure Cell_Wfnac_plain_r30_Edit()
    begin
        Log.SetRows(30);
        Run_Wfnac('Edit', 'plain', false, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.plain.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.plain.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Next:-1>0;H.AGR:20;H.Next:1>1;H.AGR:21;H.Next:1>1;H.AGR:22;H.Next:1>1;H.AGR:23;H.Next:1>1;H.AGR:24;H.Next:1>1;H.AGR:25;H.Next:1>1;H.AGR:26;H.Next:1>1;H.AGR:27;H.Next:1>1;H.AGR:28;H.Next:1>1;H.AGR:29;H.Next:1>1;H.AGR:30;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.plain.pos', '1');
        Observer.Expect('Edit.plain.next', 'Yes:2');
        Observer.Expect('Edit.plain.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.plain.first', 'Yes:1');
        Observer.Expect('Edit.plain.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.plain.last', 'Yes:30');
        Observer.Expect('Edit.plain.lastlog', 'H.AGCR:0;H.AGR:30;H.Find:=;H.AGR:30;H.AGCR:30;');
        Observer.Expect('Edit.plain.newrow', 'Yes:0');
        Observer.Expect('Edit.plain.newrowlog', 'H.AGCR:0;');
        Observer.Expect('Edit.plain.ids', '1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Wfnac, plain, View, 30 rows, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,0; first Yes:1
    [Test]
    procedure Cell_Wfnac_plain_r30_View()
    begin
        Log.SetRows(30);
        Run_Wfnac('View', 'plain', false, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('View.plain.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.plain.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Next:-1>0;H.AGR:20;H.Next:1>1;H.AGR:21;H.Next:1>1;H.AGR:22;H.Next:1>1;H.AGR:23;H.Next:1>1;H.AGR:24;H.Next:1>1;H.AGR:25;H.Next:1>1;H.AGR:26;H.Next:1>1;H.AGR:27;H.Next:1>1;H.AGR:28;H.Next:1>1;H.AGR:29;H.Next:1>1;H.AGR:30;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.plain.pos', '1');
        Observer.Expect('View.plain.next', 'Yes:2');
        Observer.Expect('View.plain.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.plain.first', 'Yes:1');
        Observer.Expect('View.plain.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.plain.last', 'Yes:30');
        Observer.Expect('View.plain.lastlog', 'H.AGCR:0;H.AGR:30;H.Find:=;H.AGR:30;H.AGCR:30;');
        Observer.Expect('View.plain.newrow', 'Yes:0');
        Observer.Expect('View.plain.newrowlog', 'H.AGCR:0;');
        Observer.Expect('View.plain.ids', '1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Dfnac, drop, Edit, 30 rows, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,0; first Yes:1
    [Test]
    procedure Cell_Dfnac_drop_r30_Edit()
    begin
        Log.SetRows(30);
        Run_Dfnac('Edit', 'drop', false, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Next:-1>0;H.AGR:20;H.Next:1>1;H.AGR:21;H.Next:1>1;H.AGR:22;H.Next:1>1;H.AGR:23;H.Next:1>1;H.AGR:24;H.Next:1>1;H.AGR:25;H.Next:1>1;H.AGR:26;H.Next:1>1;H.AGR:27;H.Next:1>1;H.AGR:28;H.Next:1>1;H.AGR:29;H.Next:1>1;H.AGR:30;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.pos', '1');
        Observer.Expect('Edit.drop.pos3', '3');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.AGR:20;H.Next:1>1;H.AGR:21;H.Next:1>1;H.AGR:22;H.Next:1>1;H.AGR:23;H.Next:1>1;H.AGR:24;H.Next:1>1;H.AGR:25;H.Next:1>1;H.AGR:26;H.Next:1>1;H.AGR:27;H.Next:1>1;H.AGR:28;H.Next:1>1;H.AGR:29;H.Next:1>1;H.AGR:30;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.last', 'Yes:30');
        Observer.Expect('Edit.drop.lastlog', 'H.AGCR:0;H.AGR:30;H.Find:=;H.AGR:30;H.AGCR:30;');
        Observer.Expect('Edit.drop.newrow', 'Yes:0');
        Observer.Expect('Edit.drop.newrowlog', 'H.AGCR:0;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Dfnac, drop, View, 30 rows, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,0; first Yes:1
    [Test]
    procedure Cell_Dfnac_drop_r30_View()
    begin
        Log.SetRows(30);
        Run_Dfnac('View', 'drop', false, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Next:-1>0;H.AGR:20;H.Next:1>1;H.AGR:21;H.Next:1>1;H.AGR:22;H.Next:1>1;H.AGR:23;H.Next:1>1;H.AGR:24;H.Next:1>1;H.AGR:25;H.Next:1>1;H.AGR:26;H.Next:1>1;H.AGR:27;H.Next:1>1;H.AGR:28;H.Next:1>1;H.AGR:29;H.Next:1>1;H.AGR:30;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.pos', '1');
        Observer.Expect('View.drop.pos3', '3');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.AGR:20;H.Next:1>1;H.AGR:21;H.Next:1>1;H.AGR:22;H.Next:1>1;H.AGR:23;H.Next:1>1;H.AGR:24;H.Next:1>1;H.AGR:25;H.Next:1>1;H.AGR:26;H.Next:1>1;H.AGR:27;H.Next:1>1;H.AGR:28;H.Next:1>1;H.AGR:29;H.Next:1>1;H.AGR:30;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.last', 'Yes:30');
        Observer.Expect('View.drop.lastlog', 'H.AGCR:0;H.AGR:30;H.Find:=;H.AGR:30;H.AGCR:30;');
        Observer.Expect('View.drop.newrow', 'Yes:0');
        Observer.Expect('View.drop.newrowlog', 'H.AGCR:0;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Dfnac, plain, Edit, 30 rows, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,0; first Yes:1
    [Test]
    procedure Cell_Dfnac_plain_r30_Edit()
    begin
        Log.SetRows(30);
        Run_Dfnac('Edit', 'plain', false, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.plain.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.plain.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Next:-1>0;H.AGR:20;H.Next:1>1;H.AGR:21;H.Next:1>1;H.AGR:22;H.Next:1>1;H.AGR:23;H.Next:1>1;H.AGR:24;H.Next:1>1;H.AGR:25;H.Next:1>1;H.AGR:26;H.Next:1>1;H.AGR:27;H.Next:1>1;H.AGR:28;H.Next:1>1;H.AGR:29;H.Next:1>1;H.AGR:30;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.plain.pos', '1');
        Observer.Expect('Edit.plain.next', 'Yes:2');
        Observer.Expect('Edit.plain.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.plain.first', 'Yes:1');
        Observer.Expect('Edit.plain.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.plain.last', 'Yes:30');
        Observer.Expect('Edit.plain.lastlog', 'H.AGCR:0;H.AGR:30;H.Find:=;H.AGR:30;H.AGCR:30;');
        Observer.Expect('Edit.plain.newrow', 'Yes:0');
        Observer.Expect('Edit.plain.newrowlog', 'H.AGCR:0;');
        Observer.Expect('Edit.plain.ids', '1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Dfnac, plain, View, 30 rows, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,0; first Yes:1
    [Test]
    procedure Cell_Dfnac_plain_r30_View()
    begin
        Log.SetRows(30);
        Run_Dfnac('View', 'plain', false, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('View.plain.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.plain.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Next:-1>0;H.AGR:20;H.Next:1>1;H.AGR:21;H.Next:1>1;H.AGR:22;H.Next:1>1;H.AGR:23;H.Next:1>1;H.AGR:24;H.Next:1>1;H.AGR:25;H.Next:1>1;H.AGR:26;H.Next:1>1;H.AGR:27;H.Next:1>1;H.AGR:28;H.Next:1>1;H.AGR:29;H.Next:1>1;H.AGR:30;H.Next:1>0;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.plain.pos', '1');
        Observer.Expect('View.plain.next', 'Yes:2');
        Observer.Expect('View.plain.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.plain.first', 'Yes:1');
        Observer.Expect('View.plain.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.plain.last', 'Yes:30');
        Observer.Expect('View.plain.lastlog', 'H.AGCR:0;H.AGR:30;H.Find:=;H.AGR:30;H.AGCR:30;');
        Observer.Expect('View.plain.newrow', 'Yes:0');
        Observer.Expect('View.plain.newrowlog', 'H.AGCR:0;');
        Observer.Expect('View.plain.ids', '1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Dfnac, drop, Edit, 30 rows, rows inserted before the open, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,0; first Yes:1
    [Test]
    procedure Cell_Dfnac_drop_r30_pre_Edit()
    begin
        Log.SetRows(30);
        Run_Dfnac('Edit', 'drop', true, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.pos', '1');
        Observer.Expect('Edit.drop.pos3', '3');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.last', 'Yes:30');
        Observer.Expect('Edit.drop.lastlog', 'H.AGR:20;H.Next:1>1;H.AGR:21;H.Next:1>1;H.AGR:22;H.Next:1>1;H.AGR:23;H.Next:1>1;H.AGR:24;H.Next:1>1;H.AGR:25;H.Next:1>1;H.AGR:26;H.Next:1>1;H.AGR:27;H.Next:1>1;H.AGR:28;H.Next:1>1;H.AGR:29;H.Next:1>1;H.AGR:30;H.Next:1>0;H.AGCR:0;H.AGR:30;H.Find:=;H.AGR:30;H.AGCR:30;');
        Observer.Expect('Edit.drop.newrow', 'Yes:0');
        Observer.Expect('Edit.drop.newrowlog', 'H.AGCR:0;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Dfnac, drop, View, 30 rows, rows inserted before the open, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,0; first Yes:1
    [Test]
    procedure Cell_Dfnac_drop_r30_pre_View()
    begin
        Log.SetRows(30);
        Run_Dfnac('View', 'drop', true, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.pos', '1');
        Observer.Expect('View.drop.pos3', '3');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.last', 'Yes:30');
        Observer.Expect('View.drop.lastlog', 'H.AGR:20;H.Next:1>1;H.AGR:21;H.Next:1>1;H.AGR:22;H.Next:1>1;H.AGR:23;H.Next:1>1;H.AGR:24;H.Next:1>1;H.AGR:25;H.Next:1>1;H.AGR:26;H.Next:1>1;H.AGR:27;H.Next:1>1;H.AGR:28;H.Next:1>1;H.AGR:29;H.Next:1>1;H.AGR:30;H.Next:1>0;H.AGCR:0;H.AGR:30;H.Find:=;H.AGR:30;H.AGCR:30;');
        Observer.Expect('View.drop.newrow', 'Yes:0');
        Observer.Expect('View.drop.newrowlog', 'H.AGCR:0;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Dfnac, plain, Edit, 30 rows, rows inserted before the open, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,0; first Yes:1
    [Test]
    procedure Cell_Dfnac_plain_r30_pre_Edit()
    begin
        Log.SetRows(30);
        Run_Dfnac('Edit', 'plain', true, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.plain.open', 'H.Find:=><;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.plain.fill', 'H.AGR:1;H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.plain.pos', '1');
        Observer.Expect('Edit.plain.next', 'Yes:2');
        Observer.Expect('Edit.plain.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.plain.first', 'Yes:1');
        Observer.Expect('Edit.plain.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.plain.last', 'Yes:30');
        Observer.Expect('Edit.plain.lastlog', 'H.AGR:20;H.Next:1>1;H.AGR:21;H.Next:1>1;H.AGR:22;H.Next:1>1;H.AGR:23;H.Next:1>1;H.AGR:24;H.Next:1>1;H.AGR:25;H.Next:1>1;H.AGR:26;H.Next:1>1;H.AGR:27;H.Next:1>1;H.AGR:28;H.Next:1>1;H.AGR:29;H.Next:1>1;H.AGR:30;H.Next:1>0;H.AGCR:0;H.AGR:30;H.Find:=;H.AGR:30;H.AGCR:30;');
        Observer.Expect('Edit.plain.newrow', 'Yes:0');
        Observer.Expect('Edit.plain.newrowlog', 'H.AGCR:0;');
        Observer.Expect('Edit.plain.ids', '1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Dfnac, plain, View, 30 rows, rows inserted before the open, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,0; first Yes:1
    [Test]
    procedure Cell_Dfnac_plain_r30_pre_View()
    begin
        Log.SetRows(30);
        Run_Dfnac('View', 'plain', true, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('View.plain.open', 'H.Find:=><;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.plain.fill', 'H.AGR:1;H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.plain.pos', '1');
        Observer.Expect('View.plain.next', 'Yes:2');
        Observer.Expect('View.plain.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.plain.first', 'Yes:1');
        Observer.Expect('View.plain.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.plain.last', 'Yes:30');
        Observer.Expect('View.plain.lastlog', 'H.AGR:20;H.Next:1>1;H.AGR:21;H.Next:1>1;H.AGR:22;H.Next:1>1;H.AGR:23;H.Next:1>1;H.AGR:24;H.Next:1>1;H.AGR:25;H.Next:1>1;H.AGR:26;H.Next:1>1;H.AGR:27;H.Next:1>1;H.AGR:28;H.Next:1>1;H.AGR:29;H.Next:1>1;H.AGR:30;H.Next:1>0;H.AGCR:0;H.AGR:30;H.Find:=;H.AGR:30;H.AGCR:30;');
        Observer.Expect('View.plain.newrow', 'Yes:0');
        Observer.Expect('View.plain.newrowlog', 'H.AGCR:0;');
        Observer.Expect('View.plain.ids', '1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Wfnac, drop, Edit, 60 rows, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,0; first Yes:1
    [Test]
    procedure Cell_Wfnac_drop_r60_Edit()
    begin
        Log.SetRows(60);
        Run_Wfnac('Edit', 'drop', false, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Next:-1>0;H.AGR:20;H.Next:1>1;H.AGR:21;H.Next:1>1;H.AGR:22;H.Next:1>1;H.AGR:23;H.Next:1>1;H.AGR:24;H.Next:1>1;H.AGR:25;H.Next:1>1;H.AGR:26;H.Next:1>1;H.AGR:27;H.Next:1>1;H.AGR:28;H.Next:1>1;H.AGR:29;H.Next:1>1;H.AGR:30;H.Next:1>1;H.AGR:31;H.Next:1>1;H.AGR:32;H.Next:1>1;H.AGR:33;H.Next:1>1;H.AGR:34;H.Next:1>1;H.AGR:35;H.Next:1>1;H.AGR:36;H.Next:1>1;H.AGR:37;H.Next:1>1;H.AGR:38;H.Next:1>1;H.AGR:39;H.Next:1>1;H.AGR:40;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.pos', '1');
        Observer.Expect('Edit.drop.pos3', '3');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.AGR:20;H.Next:1>1;H.AGR:21;H.Next:1>1;H.AGR:22;H.Next:1>1;H.AGR:23;H.Next:1>1;H.AGR:24;H.Next:1>1;H.AGR:25;H.Next:1>1;H.AGR:26;H.Next:1>1;H.AGR:27;H.Next:1>1;H.AGR:28;H.Next:1>1;H.AGR:29;H.Next:1>1;H.AGR:30;H.Next:1>1;H.AGR:31;H.Next:1>1;H.AGR:32;H.Next:1>1;H.AGR:33;H.Next:1>1;H.AGR:34;H.Next:1>1;H.AGR:35;H.Next:1>1;H.AGR:36;H.Next:1>1;H.AGR:37;H.Next:1>1;H.AGR:38;H.Next:1>1;H.AGR:39;H.Next:1>1;H.AGR:40;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.last', 'Yes:60');
        Observer.Expect('Edit.drop.lastlog', 'H.AGR:40;H.Next:1>1;H.AGR:41;H.Next:1>1;H.AGR:42;H.Next:1>1;H.AGR:43;H.Next:1>1;H.AGR:44;H.Next:1>1;H.AGR:45;H.Next:1>1;H.AGR:46;H.Next:1>1;H.AGR:47;H.Next:1>1;H.AGR:48;H.Next:1>1;H.AGR:49;H.Next:1>1;H.AGR:50;H.Next:1>1;H.AGR:51;H.Next:1>1;H.AGR:52;H.Next:1>1;H.AGR:53;H.Next:1>1;H.AGR:54;H.Next:1>1;H.AGR:55;H.Next:1>1;H.AGR:56;H.Next:1>1;H.AGR:57;H.Next:1>1;H.AGR:58;H.Next:1>1;H.AGR:59;H.Next:1>1;H.AGR:60;H.Next:1>0;H.AGCR:0;H.AGR:60;H.Find:=;H.AGR:60;H.AGCR:60;');
        Observer.Expect('Edit.drop.newrow', 'Yes:0');
        Observer.Expect('Edit.drop.newrowlog', 'H.AGCR:0;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Wfnac, drop, View, 60 rows, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,0; first Yes:1
    [Test]
    procedure Cell_Wfnac_drop_r60_View()
    begin
        Log.SetRows(60);
        Run_Wfnac('View', 'drop', false, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Next:-1>0;H.AGR:20;H.Next:1>1;H.AGR:21;H.Next:1>1;H.AGR:22;H.Next:1>1;H.AGR:23;H.Next:1>1;H.AGR:24;H.Next:1>1;H.AGR:25;H.Next:1>1;H.AGR:26;H.Next:1>1;H.AGR:27;H.Next:1>1;H.AGR:28;H.Next:1>1;H.AGR:29;H.Next:1>1;H.AGR:30;H.Next:1>1;H.AGR:31;H.Next:1>1;H.AGR:32;H.Next:1>1;H.AGR:33;H.Next:1>1;H.AGR:34;H.Next:1>1;H.AGR:35;H.Next:1>1;H.AGR:36;H.Next:1>1;H.AGR:37;H.Next:1>1;H.AGR:38;H.Next:1>1;H.AGR:39;H.Next:1>1;H.AGR:40;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.pos', '1');
        Observer.Expect('View.drop.pos3', '3');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.AGR:20;H.Next:1>1;H.AGR:21;H.Next:1>1;H.AGR:22;H.Next:1>1;H.AGR:23;H.Next:1>1;H.AGR:24;H.Next:1>1;H.AGR:25;H.Next:1>1;H.AGR:26;H.Next:1>1;H.AGR:27;H.Next:1>1;H.AGR:28;H.Next:1>1;H.AGR:29;H.Next:1>1;H.AGR:30;H.Next:1>1;H.AGR:31;H.Next:1>1;H.AGR:32;H.Next:1>1;H.AGR:33;H.Next:1>1;H.AGR:34;H.Next:1>1;H.AGR:35;H.Next:1>1;H.AGR:36;H.Next:1>1;H.AGR:37;H.Next:1>1;H.AGR:38;H.Next:1>1;H.AGR:39;H.Next:1>1;H.AGR:40;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.last', 'Yes:60');
        Observer.Expect('View.drop.lastlog', 'H.AGR:40;H.Next:1>1;H.AGR:41;H.Next:1>1;H.AGR:42;H.Next:1>1;H.AGR:43;H.Next:1>1;H.AGR:44;H.Next:1>1;H.AGR:45;H.Next:1>1;H.AGR:46;H.Next:1>1;H.AGR:47;H.Next:1>1;H.AGR:48;H.Next:1>1;H.AGR:49;H.Next:1>1;H.AGR:50;H.Next:1>1;H.AGR:51;H.Next:1>1;H.AGR:52;H.Next:1>1;H.AGR:53;H.Next:1>1;H.AGR:54;H.Next:1>1;H.AGR:55;H.Next:1>1;H.AGR:56;H.Next:1>1;H.AGR:57;H.Next:1>1;H.AGR:58;H.Next:1>1;H.AGR:59;H.Next:1>1;H.AGR:60;H.Next:1>0;H.AGCR:0;H.AGR:60;H.Find:=;H.AGR:60;H.AGCR:60;');
        Observer.Expect('View.drop.newrow', 'Yes:0');
        Observer.Expect('View.drop.newrowlog', 'H.AGCR:0;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Wfnac, plain, Edit, 60 rows, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,0; first Yes:1
    [Test]
    procedure Cell_Wfnac_plain_r60_Edit()
    begin
        Log.SetRows(60);
        Run_Wfnac('Edit', 'plain', false, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.plain.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.plain.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Next:-1>0;H.AGR:20;H.Next:1>1;H.AGR:21;H.Next:1>1;H.AGR:22;H.Next:1>1;H.AGR:23;H.Next:1>1;H.AGR:24;H.Next:1>1;H.AGR:25;H.Next:1>1;H.AGR:26;H.Next:1>1;H.AGR:27;H.Next:1>1;H.AGR:28;H.Next:1>1;H.AGR:29;H.Next:1>1;H.AGR:30;H.Next:1>1;H.AGR:31;H.Next:1>1;H.AGR:32;H.Next:1>1;H.AGR:33;H.Next:1>1;H.AGR:34;H.Next:1>1;H.AGR:35;H.Next:1>1;H.AGR:36;H.Next:1>1;H.AGR:37;H.Next:1>1;H.AGR:38;H.Next:1>1;H.AGR:39;H.Next:1>1;H.AGR:40;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.plain.pos', '1');
        Observer.Expect('Edit.plain.next', 'Yes:2');
        Observer.Expect('Edit.plain.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.plain.first', 'Yes:1');
        Observer.Expect('Edit.plain.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.plain.last', 'Yes:60');
        Observer.Expect('Edit.plain.lastlog', 'H.AGR:40;H.Next:1>1;H.AGR:41;H.Next:1>1;H.AGR:42;H.Next:1>1;H.AGR:43;H.Next:1>1;H.AGR:44;H.Next:1>1;H.AGR:45;H.Next:1>1;H.AGR:46;H.Next:1>1;H.AGR:47;H.Next:1>1;H.AGR:48;H.Next:1>1;H.AGR:49;H.Next:1>1;H.AGR:50;H.Next:1>1;H.AGR:51;H.Next:1>1;H.AGR:52;H.Next:1>1;H.AGR:53;H.Next:1>1;H.AGR:54;H.Next:1>1;H.AGR:55;H.Next:1>1;H.AGR:56;H.Next:1>1;H.AGR:57;H.Next:1>1;H.AGR:58;H.Next:1>1;H.AGR:59;H.Next:1>1;H.AGR:60;H.Next:1>0;H.AGCR:0;H.AGR:60;H.Find:=;H.AGR:60;H.AGCR:60;');
        Observer.Expect('Edit.plain.newrow', 'Yes:0');
        Observer.Expect('Edit.plain.newrowlog', 'H.AGCR:0;');
        Observer.Expect('Edit.plain.ids', '1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Wfnac, plain, View, 60 rows, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,0; first Yes:1
    [Test]
    procedure Cell_Wfnac_plain_r60_View()
    begin
        Log.SetRows(60);
        Run_Wfnac('View', 'plain', false, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('View.plain.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.plain.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Next:-1>0;H.AGR:20;H.Next:1>1;H.AGR:21;H.Next:1>1;H.AGR:22;H.Next:1>1;H.AGR:23;H.Next:1>1;H.AGR:24;H.Next:1>1;H.AGR:25;H.Next:1>1;H.AGR:26;H.Next:1>1;H.AGR:27;H.Next:1>1;H.AGR:28;H.Next:1>1;H.AGR:29;H.Next:1>1;H.AGR:30;H.Next:1>1;H.AGR:31;H.Next:1>1;H.AGR:32;H.Next:1>1;H.AGR:33;H.Next:1>1;H.AGR:34;H.Next:1>1;H.AGR:35;H.Next:1>1;H.AGR:36;H.Next:1>1;H.AGR:37;H.Next:1>1;H.AGR:38;H.Next:1>1;H.AGR:39;H.Next:1>1;H.AGR:40;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.plain.pos', '1');
        Observer.Expect('View.plain.next', 'Yes:2');
        Observer.Expect('View.plain.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.plain.first', 'Yes:1');
        Observer.Expect('View.plain.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.plain.last', 'Yes:60');
        Observer.Expect('View.plain.lastlog', 'H.AGR:40;H.Next:1>1;H.AGR:41;H.Next:1>1;H.AGR:42;H.Next:1>1;H.AGR:43;H.Next:1>1;H.AGR:44;H.Next:1>1;H.AGR:45;H.Next:1>1;H.AGR:46;H.Next:1>1;H.AGR:47;H.Next:1>1;H.AGR:48;H.Next:1>1;H.AGR:49;H.Next:1>1;H.AGR:50;H.Next:1>1;H.AGR:51;H.Next:1>1;H.AGR:52;H.Next:1>1;H.AGR:53;H.Next:1>1;H.AGR:54;H.Next:1>1;H.AGR:55;H.Next:1>1;H.AGR:56;H.Next:1>1;H.AGR:57;H.Next:1>1;H.AGR:58;H.Next:1>1;H.AGR:59;H.Next:1>1;H.AGR:60;H.Next:1>0;H.AGCR:0;H.AGR:60;H.Find:=;H.AGR:60;H.AGCR:60;');
        Observer.Expect('View.plain.newrow', 'Yes:0');
        Observer.Expect('View.plain.newrowlog', 'H.AGCR:0;');
        Observer.Expect('View.plain.ids', '1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Dfnac, drop, Edit, 60 rows, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,0; first Yes:1
    [Test]
    procedure Cell_Dfnac_drop_r60_Edit()
    begin
        Log.SetRows(60);
        Run_Dfnac('Edit', 'drop', false, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Next:-1>0;H.AGR:20;H.Next:1>1;H.AGR:21;H.Next:1>1;H.AGR:22;H.Next:1>1;H.AGR:23;H.Next:1>1;H.AGR:24;H.Next:1>1;H.AGR:25;H.Next:1>1;H.AGR:26;H.Next:1>1;H.AGR:27;H.Next:1>1;H.AGR:28;H.Next:1>1;H.AGR:29;H.Next:1>1;H.AGR:30;H.Next:1>1;H.AGR:31;H.Next:1>1;H.AGR:32;H.Next:1>1;H.AGR:33;H.Next:1>1;H.AGR:34;H.Next:1>1;H.AGR:35;H.Next:1>1;H.AGR:36;H.Next:1>1;H.AGR:37;H.Next:1>1;H.AGR:38;H.Next:1>1;H.AGR:39;H.Next:1>1;H.AGR:40;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.pos', '1');
        Observer.Expect('Edit.drop.pos3', '3');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.AGR:20;H.Next:1>1;H.AGR:21;H.Next:1>1;H.AGR:22;H.Next:1>1;H.AGR:23;H.Next:1>1;H.AGR:24;H.Next:1>1;H.AGR:25;H.Next:1>1;H.AGR:26;H.Next:1>1;H.AGR:27;H.Next:1>1;H.AGR:28;H.Next:1>1;H.AGR:29;H.Next:1>1;H.AGR:30;H.Next:1>1;H.AGR:31;H.Next:1>1;H.AGR:32;H.Next:1>1;H.AGR:33;H.Next:1>1;H.AGR:34;H.Next:1>1;H.AGR:35;H.Next:1>1;H.AGR:36;H.Next:1>1;H.AGR:37;H.Next:1>1;H.AGR:38;H.Next:1>1;H.AGR:39;H.Next:1>1;H.AGR:40;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.last', 'Yes:60');
        Observer.Expect('Edit.drop.lastlog', 'H.AGR:40;H.Next:1>1;H.AGR:41;H.Next:1>1;H.AGR:42;H.Next:1>1;H.AGR:43;H.Next:1>1;H.AGR:44;H.Next:1>1;H.AGR:45;H.Next:1>1;H.AGR:46;H.Next:1>1;H.AGR:47;H.Next:1>1;H.AGR:48;H.Next:1>1;H.AGR:49;H.Next:1>1;H.AGR:50;H.Next:1>1;H.AGR:51;H.Next:1>1;H.AGR:52;H.Next:1>1;H.AGR:53;H.Next:1>1;H.AGR:54;H.Next:1>1;H.AGR:55;H.Next:1>1;H.AGR:56;H.Next:1>1;H.AGR:57;H.Next:1>1;H.AGR:58;H.Next:1>1;H.AGR:59;H.Next:1>1;H.AGR:60;H.Next:1>0;H.AGCR:0;H.AGR:60;H.Find:=;H.AGR:60;H.AGCR:60;');
        Observer.Expect('Edit.drop.newrow', 'Yes:0');
        Observer.Expect('Edit.drop.newrowlog', 'H.AGCR:0;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Dfnac, drop, View, 60 rows, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,0; first Yes:1
    [Test]
    procedure Cell_Dfnac_drop_r60_View()
    begin
        Log.SetRows(60);
        Run_Dfnac('View', 'drop', false, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Next:-1>0;H.AGR:20;H.Next:1>1;H.AGR:21;H.Next:1>1;H.AGR:22;H.Next:1>1;H.AGR:23;H.Next:1>1;H.AGR:24;H.Next:1>1;H.AGR:25;H.Next:1>1;H.AGR:26;H.Next:1>1;H.AGR:27;H.Next:1>1;H.AGR:28;H.Next:1>1;H.AGR:29;H.Next:1>1;H.AGR:30;H.Next:1>1;H.AGR:31;H.Next:1>1;H.AGR:32;H.Next:1>1;H.AGR:33;H.Next:1>1;H.AGR:34;H.Next:1>1;H.AGR:35;H.Next:1>1;H.AGR:36;H.Next:1>1;H.AGR:37;H.Next:1>1;H.AGR:38;H.Next:1>1;H.AGR:39;H.Next:1>1;H.AGR:40;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.pos', '1');
        Observer.Expect('View.drop.pos3', '3');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.AGR:20;H.Next:1>1;H.AGR:21;H.Next:1>1;H.AGR:22;H.Next:1>1;H.AGR:23;H.Next:1>1;H.AGR:24;H.Next:1>1;H.AGR:25;H.Next:1>1;H.AGR:26;H.Next:1>1;H.AGR:27;H.Next:1>1;H.AGR:28;H.Next:1>1;H.AGR:29;H.Next:1>1;H.AGR:30;H.Next:1>1;H.AGR:31;H.Next:1>1;H.AGR:32;H.Next:1>1;H.AGR:33;H.Next:1>1;H.AGR:34;H.Next:1>1;H.AGR:35;H.Next:1>1;H.AGR:36;H.Next:1>1;H.AGR:37;H.Next:1>1;H.AGR:38;H.Next:1>1;H.AGR:39;H.Next:1>1;H.AGR:40;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.last', 'Yes:60');
        Observer.Expect('View.drop.lastlog', 'H.AGR:40;H.Next:1>1;H.AGR:41;H.Next:1>1;H.AGR:42;H.Next:1>1;H.AGR:43;H.Next:1>1;H.AGR:44;H.Next:1>1;H.AGR:45;H.Next:1>1;H.AGR:46;H.Next:1>1;H.AGR:47;H.Next:1>1;H.AGR:48;H.Next:1>1;H.AGR:49;H.Next:1>1;H.AGR:50;H.Next:1>1;H.AGR:51;H.Next:1>1;H.AGR:52;H.Next:1>1;H.AGR:53;H.Next:1>1;H.AGR:54;H.Next:1>1;H.AGR:55;H.Next:1>1;H.AGR:56;H.Next:1>1;H.AGR:57;H.Next:1>1;H.AGR:58;H.Next:1>1;H.AGR:59;H.Next:1>1;H.AGR:60;H.Next:1>0;H.AGCR:0;H.AGR:60;H.Find:=;H.AGR:60;H.AGCR:60;');
        Observer.Expect('View.drop.newrow', 'Yes:0');
        Observer.Expect('View.drop.newrowlog', 'H.AGCR:0;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Dfnac, plain, Edit, 60 rows, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,0; first Yes:1
    [Test]
    procedure Cell_Dfnac_plain_r60_Edit()
    begin
        Log.SetRows(60);
        Run_Dfnac('Edit', 'plain', false, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.plain.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('Edit.plain.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Next:-1>0;H.AGR:20;H.Next:1>1;H.AGR:21;H.Next:1>1;H.AGR:22;H.Next:1>1;H.AGR:23;H.Next:1>1;H.AGR:24;H.Next:1>1;H.AGR:25;H.Next:1>1;H.AGR:26;H.Next:1>1;H.AGR:27;H.Next:1>1;H.AGR:28;H.Next:1>1;H.AGR:29;H.Next:1>1;H.AGR:30;H.Next:1>1;H.AGR:31;H.Next:1>1;H.AGR:32;H.Next:1>1;H.AGR:33;H.Next:1>1;H.AGR:34;H.Next:1>1;H.AGR:35;H.Next:1>1;H.AGR:36;H.Next:1>1;H.AGR:37;H.Next:1>1;H.AGR:38;H.Next:1>1;H.AGR:39;H.Next:1>1;H.AGR:40;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.plain.pos', '1');
        Observer.Expect('Edit.plain.next', 'Yes:2');
        Observer.Expect('Edit.plain.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.plain.first', 'Yes:1');
        Observer.Expect('Edit.plain.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.plain.last', 'Yes:60');
        Observer.Expect('Edit.plain.lastlog', 'H.AGR:40;H.Next:1>1;H.AGR:41;H.Next:1>1;H.AGR:42;H.Next:1>1;H.AGR:43;H.Next:1>1;H.AGR:44;H.Next:1>1;H.AGR:45;H.Next:1>1;H.AGR:46;H.Next:1>1;H.AGR:47;H.Next:1>1;H.AGR:48;H.Next:1>1;H.AGR:49;H.Next:1>1;H.AGR:50;H.Next:1>1;H.AGR:51;H.Next:1>1;H.AGR:52;H.Next:1>1;H.AGR:53;H.Next:1>1;H.AGR:54;H.Next:1>1;H.AGR:55;H.Next:1>1;H.AGR:56;H.Next:1>1;H.AGR:57;H.Next:1>1;H.AGR:58;H.Next:1>1;H.AGR:59;H.Next:1>1;H.AGR:60;H.Next:1>0;H.AGCR:0;H.AGR:60;H.Find:=;H.AGR:60;H.AGCR:60;');
        Observer.Expect('Edit.plain.newrow', 'Yes:0');
        Observer.Expect('Edit.plain.newrowlog', 'H.AGCR:0;');
        Observer.Expect('Edit.plain.ids', '1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Dfnac, plain, View, 60 rows, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,0; first Yes:1
    [Test]
    procedure Cell_Dfnac_plain_r60_View()
    begin
        Log.SetRows(60);
        Run_Dfnac('View', 'plain', false, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('View.plain.open', 'H.Find:=><;H.AGCR:0;H.AGCR:0;');
        Observer.Expect('View.plain.fill', 'H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Next:-1>0;H.AGR:20;H.Next:1>1;H.AGR:21;H.Next:1>1;H.AGR:22;H.Next:1>1;H.AGR:23;H.Next:1>1;H.AGR:24;H.Next:1>1;H.AGR:25;H.Next:1>1;H.AGR:26;H.Next:1>1;H.AGR:27;H.Next:1>1;H.AGR:28;H.Next:1>1;H.AGR:29;H.Next:1>1;H.AGR:30;H.Next:1>1;H.AGR:31;H.Next:1>1;H.AGR:32;H.Next:1>1;H.AGR:33;H.Next:1>1;H.AGR:34;H.Next:1>1;H.AGR:35;H.Next:1>1;H.AGR:36;H.Next:1>1;H.AGR:37;H.Next:1>1;H.AGR:38;H.Next:1>1;H.AGR:39;H.Next:1>1;H.AGR:40;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.plain.pos', '1');
        Observer.Expect('View.plain.next', 'Yes:2');
        Observer.Expect('View.plain.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.plain.first', 'Yes:1');
        Observer.Expect('View.plain.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.plain.last', 'Yes:60');
        Observer.Expect('View.plain.lastlog', 'H.AGR:40;H.Next:1>1;H.AGR:41;H.Next:1>1;H.AGR:42;H.Next:1>1;H.AGR:43;H.Next:1>1;H.AGR:44;H.Next:1>1;H.AGR:45;H.Next:1>1;H.AGR:46;H.Next:1>1;H.AGR:47;H.Next:1>1;H.AGR:48;H.Next:1>1;H.AGR:49;H.Next:1>1;H.AGR:50;H.Next:1>1;H.AGR:51;H.Next:1>1;H.AGR:52;H.Next:1>1;H.AGR:53;H.Next:1>1;H.AGR:54;H.Next:1>1;H.AGR:55;H.Next:1>1;H.AGR:56;H.Next:1>1;H.AGR:57;H.Next:1>1;H.AGR:58;H.Next:1>1;H.AGR:59;H.Next:1>1;H.AGR:60;H.Next:1>0;H.AGCR:0;H.AGR:60;H.Find:=;H.AGR:60;H.AGCR:60;');
        Observer.Expect('View.plain.newrow', 'Yes:0');
        Observer.Expect('View.plain.newrowlog', 'H.AGCR:0;');
        Observer.Expect('View.plain.ids', '1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Dfnac, drop, Edit, 60 rows, rows inserted before the open, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,0; first Yes:1
    [Test]
    procedure Cell_Dfnac_drop_r60_pre_Edit()
    begin
        Log.SetRows(60);
        Run_Dfnac('Edit', 'drop', true, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.drop.open', 'H.Find:=><;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.fill', 'H.AGR:1;H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.pos', '1');
        Observer.Expect('Edit.drop.pos3', '3');
        Observer.Expect('Edit.drop.s2', 'Yes||1');
        Observer.Expect('Edit.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.next', 'Yes:2');
        Observer.Expect('Edit.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.drop.first', 'Yes:1');
        Observer.Expect('Edit.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.drop.last', 'Yes:60');
        Observer.Expect('Edit.drop.lastlog', 'H.AGR:20;H.Next:1>1;H.AGR:21;H.Next:1>1;H.AGR:22;H.Next:1>1;H.AGR:23;H.Next:1>1;H.AGR:24;H.Next:1>1;H.AGR:25;H.Next:1>1;H.AGR:26;H.Next:1>1;H.AGR:27;H.Next:1>1;H.AGR:28;H.Next:1>1;H.AGR:29;H.Next:1>1;H.AGR:30;H.Next:1>1;H.AGR:31;H.Next:1>1;H.AGR:32;H.Next:1>1;H.AGR:33;H.Next:1>1;H.AGR:34;H.Next:1>1;H.AGR:35;H.Next:1>1;H.AGR:36;H.Next:1>1;H.AGR:37;H.Next:1>1;H.AGR:38;H.Next:1>1;H.AGR:39;H.Next:1>1;H.AGR:40;H.Next:1>1;H.AGR:41;H.Next:1>1;H.AGR:42;H.Next:1>1;H.AGR:43;H.Next:1>1;H.AGR:44;H.Next:1>1;H.AGR:45;H.Next:1>1;H.AGR:46;H.Next:1>1;H.AGR:47;H.Next:1>1;H.AGR:48;H.Next:1>1;H.AGR:49;H.Next:1>1;H.AGR:50;H.Next:1>1;H.AGR:51;H.Next:1>1;H.AGR:52;H.Next:1>1;H.AGR:53;H.Next:1>1;H.AGR:54;H.Next:1>1;H.AGR:55;H.Next:1>1;H.AGR:56;H.Next:1>1;H.AGR:57;H.Next:1>1;H.AGR:58;H.Next:1>1;H.AGR:59;H.Next:1>1;H.AGR:60;H.Next:1>0;H.AGCR:0;H.AGR:60;H.Find:=;H.AGR:60;H.AGCR:60;');
        Observer.Expect('Edit.drop.newrow', 'Yes:0');
        Observer.Expect('Edit.drop.newrowlog', 'H.AGCR:0;');
        Observer.Expect('Edit.drop.ids', '1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Dfnac, drop, View, 60 rows, rows inserted before the open, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,0; first Yes:1
    [Test]
    procedure Cell_Dfnac_drop_r60_pre_View()
    begin
        Log.SetRows(60);
        Run_Dfnac('View', 'drop', true, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('View.drop.open', 'H.Find:=><;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.fill', 'H.AGR:1;H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.pos', '1');
        Observer.Expect('View.drop.pos3', '3');
        Observer.Expect('View.drop.s2', 'Yes||1');
        Observer.Expect('View.drop.log2', 'H.Find:-;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.next', 'Yes:2');
        Observer.Expect('View.drop.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.drop.first', 'Yes:1');
        Observer.Expect('View.drop.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.drop.last', 'Yes:60');
        Observer.Expect('View.drop.lastlog', 'H.AGR:20;H.Next:1>1;H.AGR:21;H.Next:1>1;H.AGR:22;H.Next:1>1;H.AGR:23;H.Next:1>1;H.AGR:24;H.Next:1>1;H.AGR:25;H.Next:1>1;H.AGR:26;H.Next:1>1;H.AGR:27;H.Next:1>1;H.AGR:28;H.Next:1>1;H.AGR:29;H.Next:1>1;H.AGR:30;H.Next:1>1;H.AGR:31;H.Next:1>1;H.AGR:32;H.Next:1>1;H.AGR:33;H.Next:1>1;H.AGR:34;H.Next:1>1;H.AGR:35;H.Next:1>1;H.AGR:36;H.Next:1>1;H.AGR:37;H.Next:1>1;H.AGR:38;H.Next:1>1;H.AGR:39;H.Next:1>1;H.AGR:40;H.Next:1>1;H.AGR:41;H.Next:1>1;H.AGR:42;H.Next:1>1;H.AGR:43;H.Next:1>1;H.AGR:44;H.Next:1>1;H.AGR:45;H.Next:1>1;H.AGR:46;H.Next:1>1;H.AGR:47;H.Next:1>1;H.AGR:48;H.Next:1>1;H.AGR:49;H.Next:1>1;H.AGR:50;H.Next:1>1;H.AGR:51;H.Next:1>1;H.AGR:52;H.Next:1>1;H.AGR:53;H.Next:1>1;H.AGR:54;H.Next:1>1;H.AGR:55;H.Next:1>1;H.AGR:56;H.Next:1>1;H.AGR:57;H.Next:1>1;H.AGR:58;H.Next:1>1;H.AGR:59;H.Next:1>1;H.AGR:60;H.Next:1>0;H.AGCR:0;H.AGR:60;H.Find:=;H.AGR:60;H.AGCR:60;');
        Observer.Expect('View.drop.newrow', 'Yes:0');
        Observer.Expect('View.drop.newrowlog', 'H.AGCR:0;');
        Observer.Expect('View.drop.ids', '1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Dfnac, plain, Edit, 60 rows, rows inserted before the open, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,0; first Yes:1
    [Test]
    procedure Cell_Dfnac_plain_r60_pre_Edit()
    begin
        Log.SetRows(60);
        Run_Dfnac('Edit', 'plain', true, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('Edit.plain.open', 'H.Find:=><;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.plain.fill', 'H.AGR:1;H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.plain.pos', '1');
        Observer.Expect('Edit.plain.next', 'Yes:2');
        Observer.Expect('Edit.plain.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('Edit.plain.first', 'Yes:1');
        Observer.Expect('Edit.plain.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('Edit.plain.last', 'Yes:60');
        Observer.Expect('Edit.plain.lastlog', 'H.AGR:20;H.Next:1>1;H.AGR:21;H.Next:1>1;H.AGR:22;H.Next:1>1;H.AGR:23;H.Next:1>1;H.AGR:24;H.Next:1>1;H.AGR:25;H.Next:1>1;H.AGR:26;H.Next:1>1;H.AGR:27;H.Next:1>1;H.AGR:28;H.Next:1>1;H.AGR:29;H.Next:1>1;H.AGR:30;H.Next:1>1;H.AGR:31;H.Next:1>1;H.AGR:32;H.Next:1>1;H.AGR:33;H.Next:1>1;H.AGR:34;H.Next:1>1;H.AGR:35;H.Next:1>1;H.AGR:36;H.Next:1>1;H.AGR:37;H.Next:1>1;H.AGR:38;H.Next:1>1;H.AGR:39;H.Next:1>1;H.AGR:40;H.Next:1>1;H.AGR:41;H.Next:1>1;H.AGR:42;H.Next:1>1;H.AGR:43;H.Next:1>1;H.AGR:44;H.Next:1>1;H.AGR:45;H.Next:1>1;H.AGR:46;H.Next:1>1;H.AGR:47;H.Next:1>1;H.AGR:48;H.Next:1>1;H.AGR:49;H.Next:1>1;H.AGR:50;H.Next:1>1;H.AGR:51;H.Next:1>1;H.AGR:52;H.Next:1>1;H.AGR:53;H.Next:1>1;H.AGR:54;H.Next:1>1;H.AGR:55;H.Next:1>1;H.AGR:56;H.Next:1>1;H.AGR:57;H.Next:1>1;H.AGR:58;H.Next:1>1;H.AGR:59;H.Next:1>1;H.AGR:60;H.Next:1>0;H.AGCR:0;H.AGR:60;H.Find:=;H.AGR:60;H.AGCR:60;');
        Observer.Expect('Edit.plain.newrow', 'Yes:0');
        Observer.Expect('Edit.plain.newrowlog', 'H.AGCR:0;');
        Observer.Expect('Edit.plain.ids', '1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,0');
        Observer.Verify();
    end;

    // CLAIM: WLM H Dfnac, plain, View, 60 rows, rows inserted before the open, then Last and Next past the end: ids 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,0; first Yes:1
    [Test]
    procedure Cell_Dfnac_plain_r60_pre_View()
    begin
        Log.SetRows(60);
        Run_Dfnac('View', 'plain', true, true, 80, Observer);
        Log.SetRows(0);
        Observer.Expect('View.plain.open', 'H.Find:=><;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.plain.fill', 'H.AGR:1;H.AGR:1;H.Find:=>;H.AGR:1;H.Next:1>1;H.AGR:2;H.Next:1>1;H.AGR:3;H.Next:1>1;H.AGR:4;H.Next:1>1;H.AGR:5;H.Next:1>1;H.AGR:6;H.Next:1>1;H.AGR:7;H.Next:1>1;H.AGR:8;H.Next:1>1;H.AGR:9;H.Next:1>1;H.AGR:10;H.Next:1>1;H.AGR:11;H.Next:1>1;H.AGR:12;H.Next:1>1;H.AGR:13;H.Next:1>1;H.AGR:14;H.Next:1>1;H.AGR:15;H.Next:1>1;H.AGR:16;H.Next:1>1;H.AGR:17;H.Next:1>1;H.AGR:18;H.Next:1>1;H.AGR:19;H.Next:1>1;H.AGR:20;H.AGR:1;H.Next:-1>0;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.plain.pos', '1');
        Observer.Expect('View.plain.next', 'Yes:2');
        Observer.Expect('View.plain.nextlog', 'H.AGR:2;H.Find:=;H.AGR:2;H.AGCR:2;');
        Observer.Expect('View.plain.first', 'Yes:1');
        Observer.Expect('View.plain.firstlog', 'H.AGR:1;H.Find:=;H.AGR:1;H.AGCR:1;');
        Observer.Expect('View.plain.last', 'Yes:60');
        Observer.Expect('View.plain.lastlog', 'H.AGR:20;H.Next:1>1;H.AGR:21;H.Next:1>1;H.AGR:22;H.Next:1>1;H.AGR:23;H.Next:1>1;H.AGR:24;H.Next:1>1;H.AGR:25;H.Next:1>1;H.AGR:26;H.Next:1>1;H.AGR:27;H.Next:1>1;H.AGR:28;H.Next:1>1;H.AGR:29;H.Next:1>1;H.AGR:30;H.Next:1>1;H.AGR:31;H.Next:1>1;H.AGR:32;H.Next:1>1;H.AGR:33;H.Next:1>1;H.AGR:34;H.Next:1>1;H.AGR:35;H.Next:1>1;H.AGR:36;H.Next:1>1;H.AGR:37;H.Next:1>1;H.AGR:38;H.Next:1>1;H.AGR:39;H.Next:1>1;H.AGR:40;H.Next:1>1;H.AGR:41;H.Next:1>1;H.AGR:42;H.Next:1>1;H.AGR:43;H.Next:1>1;H.AGR:44;H.Next:1>1;H.AGR:45;H.Next:1>1;H.AGR:46;H.Next:1>1;H.AGR:47;H.Next:1>1;H.AGR:48;H.Next:1>1;H.AGR:49;H.Next:1>1;H.AGR:50;H.Next:1>1;H.AGR:51;H.Next:1>1;H.AGR:52;H.Next:1>1;H.AGR:53;H.Next:1>1;H.AGR:54;H.Next:1>1;H.AGR:55;H.Next:1>1;H.AGR:56;H.Next:1>1;H.AGR:57;H.Next:1>1;H.AGR:58;H.Next:1>1;H.AGR:59;H.Next:1>1;H.AGR:60;H.Next:1>0;H.AGCR:0;H.AGR:60;H.Find:=;H.AGR:60;H.AGCR:60;');
        Observer.Expect('View.plain.newrow', 'Yes:0');
        Observer.Expect('View.plain.newrowlog', 'H.AGCR:0;');
        Observer.Expect('View.plain.ids', '1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,0');
        Observer.Verify();
    end;

}
