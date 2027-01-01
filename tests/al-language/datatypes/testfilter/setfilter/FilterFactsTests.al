// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfilter/testfilter-setfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); FilterFactsFixtures.al (enum FFC Doc, table FFC Line, 21 pages FFC H <code>, codeunit FFC Log)
// Probe: what TestPage.Filter.SetFilter does on the Enum field DocType of a List or Worksheet page, and what the page does with its rows
//   afterwards (al-runner issue 6924, runner pull request 10952, review round 2). Page codes are explained in FilterFactsFixtures.al. A test name
//   says <group>_<page code>_<route>: group Text (filter texts), Land (landing after a filter), Route (open routes and row counts),
//   NextOnly (Next past the last row), Update (CurrPage.Update). Route is Edit, View, New (OpenNew), Trap (Page.Run) or Modal (RunModal).
//   Every value is written by a log entry of the page, so the tests assert text, not UI state.
//
// What BC does (28.5 equals 29.0 equals 27.5 in every cell):
//  1. Atoms of the text. The text is split at '|'. An atom stays only when it is exactly a value CAPTION (case-sensitive, no blanks, no quotes)
//     or one of the operator forms <>Order, Quote..Order, >Order, >=Order, <Order, <=Order, Order.., ..Order, Order&<>Quote. Of the atoms the
//     tests try (the list below), every other one is dropped (a bare ordinal such as 1 is not tried here; WorksheetEnumEqFilter.al shows it is kept): order, ORDER, 'Order', "Order", ' Order ', the enum NAME when it differs from the caption (Mock against the caption
//     Mock Document), =Order, *, O*, (Order), blank atoms. 'Order|' and '|Order' keep Order, 'Order||Quote' keeps Order|Quote, 'Order | Quote'
//     and 'order|quote' keep nothing, '=Order|Quote' keeps Quote only.
//     Tests: Text_WT_____Edit, Text_WTf____Edit, Text_WTf____View, Text_WTfnac_Edit, Text_WD_____Edit, Text_WDf____Edit, Text_WDf____View,
//     Text_WDfnac_Edit, Text_LT_____Edit, Text_LTf____Edit, Text_LTf____View, Text_LD_____Edit, Text_LDf____Edit, Text_LDf____View.
//  2. Result of the call. SetFilter always returns without an error, also when every atom is dropped. On a page with no earlier filter GetFilter
//     is then '' and every row shows (an earlier filter is not tried here; WorksheetEnumEqFilter.al shows that it stays).
//     GetFilter shows captions for plain atoms. For the operator forms <>Order, Quote..Order, Order.. and ..Order it shows the ordinal (<>1, 0..1,
//     1.., ..1); for >Order (Mock Document|Blanket Order), >=Order (Order|Mock Document|Blanket Order), <Order (Quote), <=Order (Quote|Order) and
//     Order&<>Quote (Order) it shows a list of captions. Tests: same as rule 1 (keys set and fill).
//  3. Same result for every page shape: temporary and database source, List and Worksheet, with and without OnFindRecord, Edit and View
//     (a List in View mode has no blank row after the last). Tests: the Text tests above, compared over their page codes.
//  4. The call reads again. With OnFindRecord the log shows F- (also when the text is dropped); with OnNextRecord, OnAfterGetRecord and
//     OnAfterGetCurrRecord the rows are read again. Tests: Text_WTf____*, Text_WTfnac_Edit, Text_WDf____*, Text_WDfnac_Edit, Land_* (log keys).
//  5. Landing. After a filter that matches, the current row is the FIRST matching row, wherever the cursor was (start rows 1, 2 and 3; filter
//     Order lands on 2, <>Order on 1). With no match (one row, filter Order) the current Id is 0 and First and Next return false. Same for the
//     trigger sets fn, fna, fnc, fnac, temporary and database, Edit and View.
//     Tests: Land_WTfn___*, Land_WTfna__*, Land_WTfn_c_*, Land_WTfnac_*, Land_WDfn___*, Land_WDfna__*, Land_WDfn_c_*, Land_WDfnac_*
//     (no match: the r1.landO and r1.landQ keys of Route_W*_Edit and Route_W*_View).
//  6. Routes. Edit, View and Page.Run (Trap) give the same fill, set and walk values. RunModal with a handler differs only in the open log
//     (one more read F=> before F=><). OpenNew on a Worksheet (temporary and database, all 8 Route tests ending in _New) raises "The view mode
//     'Create' is not supported by the page ID '<id>'." (the id replaced by <id>). A List accepts OpenNew: a temporary list behaves like Edit;
//     a database list opens on the new line only (current Id 0, First false) until a filter is set.
//     Tests: Route_W*_Edit, _View, _Trap, _Modal, _New and Route_L*_Edit, _View, _Trap, _Modal, _New.
//  7. Row counts 1, 2, 6, 19 and 20 are measured (the Worksheet tests Route_W*_Edit and _View take all five; the other routes 2 and 6). On a database Worksheet
//     with OnNextRecord, Last asks OnNextRecord once more at 20 rows (log N1>0) and does not at 19; with OnAfterGetRecord the Last read adds
//     A20;N1>0;C0. Tests: Route_WDfn___Edit, Route_WDfn___View, Route_WDfnac_Edit, Route_WDfnac_View (keys r19.* and r20.*).
//  8. Next past the last row. On a Worksheet with only OnNextRecord (Edit and View, temporary and database, 1, 2, 3, 6, 19, 20 rows) Next
//     lands on the blank line (Id 0, true), the next Next returns false, and OnNextRecord is not asked for that step (empty log).
//     Tests: NextOnly_WD_n___Edit, NextOnly_WD_n___View, NextOnly_WT_n___Edit, NextOnly_WT_n___View.
//  9. CurrPage.Update(false) in OnAfterGetCurrRecord during the reread of the Fill action (temporary Worksheet, trigger sets fnac, ac, c;
//     budget 1 or 3; with and without Rec.Modify of the current row) does not refresh: the log shows C1;U1; and nothing after, only one U
//     even with budget 3; a Modify of the current row in the trigger shows in the control (Name U1).
//     Tests: Update_WTfnacu, Update_WT__acu, Update_WT___cu.
//
// Not measured: a bare ordinal atom such as 1, a filter set earlier on the page, Option and Boolean fields, Card pages, shown parts (other probes), other cultures or captions per language, enums with
//   extension values, SourceTableView, other keys, descending order, operators beyond those listed.
// local object: the page shapes (type, source, host triggers) are what the tests check; every id 85612-85659 is outside the ranges of the other probes.
// CLAIM: TestPage.Filter.SetFilter on the Enum field of a List or Worksheet page keeps, of the atoms tried here, only those that are a caption or an operator form, returns without error, reads the page again and lands on the first matching row (nine rules below, the same on 27.5, 28.5 and 29.0).
// BC versions: 27.5, 28.5, 29.0
codeunit 85615 "FFC Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "FFC Log";
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    var
        Line: Record "FFC Line";
    begin
        Line.DeleteAll();
        Log.Take();
        ClearLastError();
    end;

    local procedure YN(Value: Boolean): Text
    begin
        if Value then
            exit('Y');
        exit('N');
    end;

    [TryFunction]
    local procedure Set_WT____(var P: TestPage "FFC H WT----"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WT____(var P: TestPage "FFC H WT----"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WT____(var P: TestPage "FFC H WT----"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        if Scn = 'upd' then
            Log.Arm();
        P.Fill.Invoke();
        Log.Put(Pfx + 'fill', Log.Take());
        Log.SetUpd(0, 0);
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WT____(P, 'G' + Format(Start), false));
                    Ok := Set_WT____(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WT____(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WT____(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WT____(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WT____(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WT____(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WT____(var P: TestPage "FFC H WT----")
    begin
        P.OpenNew();
    end;

    local procedure Run_WT____(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WT----";
    begin
        Initialize();
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WT____(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WT----"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WT----");
                end;
        end;
        Scn_WT____(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WT____(var P: TestPage "FFC H WT----")
    begin
        Scn_WT____(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WT____()
    begin
        Page.RunModal(Page::"FFC H WT----");
    end;

    local procedure RunM_WT____(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
    begin
        Initialize();
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WT____();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_WTf___(var P: TestPage "FFC H WTf---"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WTf___(var P: TestPage "FFC H WTf---"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WTf___(var P: TestPage "FFC H WTf---"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        if Scn = 'upd' then
            Log.Arm();
        P.Fill.Invoke();
        Log.Put(Pfx + 'fill', Log.Take());
        Log.SetUpd(0, 0);
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WTf___(P, 'G' + Format(Start), false));
                    Ok := Set_WTf___(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WTf___(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WTf___(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WTf___(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WTf___(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WTf___(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WTf___(var P: TestPage "FFC H WTf---")
    begin
        P.OpenNew();
    end;

    local procedure Run_WTf___(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WTf---";
    begin
        Initialize();
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WTf___(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WTf---"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WTf---");
                end;
        end;
        Scn_WTf___(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WTf___(var P: TestPage "FFC H WTf---")
    begin
        Scn_WTf___(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WTf___()
    begin
        Page.RunModal(Page::"FFC H WTf---");
    end;

    local procedure RunM_WTf___(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
    begin
        Initialize();
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WTf___();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_WTfnac(var P: TestPage "FFC H WTfnac"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WTfnac(var P: TestPage "FFC H WTfnac"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WTfnac(var P: TestPage "FFC H WTfnac"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        if Scn = 'upd' then
            Log.Arm();
        P.Fill.Invoke();
        Log.Put(Pfx + 'fill', Log.Take());
        Log.SetUpd(0, 0);
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WTfnac(P, 'G' + Format(Start), false));
                    Ok := Set_WTfnac(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WTfnac(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WTfnac(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WTfnac(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WTfnac(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WTfnac(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WTfnac(var P: TestPage "FFC H WTfnac")
    begin
        P.OpenNew();
    end;

    local procedure Run_WTfnac(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WTfnac";
    begin
        Initialize();
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WTfnac(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WTfnac"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WTfnac");
                end;
        end;
        Scn_WTfnac(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WTfnac(var P: TestPage "FFC H WTfnac")
    begin
        Scn_WTfnac(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WTfnac()
    begin
        Page.RunModal(Page::"FFC H WTfnac");
    end;

    local procedure RunM_WTfnac(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
    begin
        Initialize();
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WTfnac();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_WD____(var P: TestPage "FFC H WD----"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WD____(var P: TestPage "FFC H WD----"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WD____(var P: TestPage "FFC H WD----"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WD____(P, 'G' + Format(Start), false));
                    Ok := Set_WD____(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WD____(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WD____(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WD____(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WD____(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WD____(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WD____(var P: TestPage "FFC H WD----")
    begin
        P.OpenNew();
    end;

    local procedure Run_WD____(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WD----";
        Line: Record "FFC Line";
    begin
        Initialize();
        Line.Fill(Log.Rows());
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WD____(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WD----"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WD----");
                end;
        end;
        Scn_WD____(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WD____(var P: TestPage "FFC H WD----")
    begin
        Scn_WD____(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WD____()
    begin
        Page.RunModal(Page::"FFC H WD----");
    end;

    local procedure RunM_WD____(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Line: Record "FFC Line";
        Ok: Boolean;
    begin
        Initialize();
        Line.Fill(Log.Rows());
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WD____();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_WDf___(var P: TestPage "FFC H WDf---"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WDf___(var P: TestPage "FFC H WDf---"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WDf___(var P: TestPage "FFC H WDf---"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WDf___(P, 'G' + Format(Start), false));
                    Ok := Set_WDf___(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WDf___(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WDf___(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WDf___(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WDf___(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WDf___(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WDf___(var P: TestPage "FFC H WDf---")
    begin
        P.OpenNew();
    end;

    local procedure Run_WDf___(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WDf---";
        Line: Record "FFC Line";
    begin
        Initialize();
        Line.Fill(Log.Rows());
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WDf___(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WDf---"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WDf---");
                end;
        end;
        Scn_WDf___(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WDf___(var P: TestPage "FFC H WDf---")
    begin
        Scn_WDf___(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WDf___()
    begin
        Page.RunModal(Page::"FFC H WDf---");
    end;

    local procedure RunM_WDf___(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Line: Record "FFC Line";
        Ok: Boolean;
    begin
        Initialize();
        Line.Fill(Log.Rows());
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WDf___();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_WDfnac(var P: TestPage "FFC H WDfnac"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WDfnac(var P: TestPage "FFC H WDfnac"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WDfnac(var P: TestPage "FFC H WDfnac"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WDfnac(P, 'G' + Format(Start), false));
                    Ok := Set_WDfnac(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WDfnac(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WDfnac(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WDfnac(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WDfnac(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WDfnac(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WDfnac(var P: TestPage "FFC H WDfnac")
    begin
        P.OpenNew();
    end;

    local procedure Run_WDfnac(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WDfnac";
        Line: Record "FFC Line";
    begin
        Initialize();
        Line.Fill(Log.Rows());
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WDfnac(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WDfnac"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WDfnac");
                end;
        end;
        Scn_WDfnac(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WDfnac(var P: TestPage "FFC H WDfnac")
    begin
        Scn_WDfnac(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WDfnac()
    begin
        Page.RunModal(Page::"FFC H WDfnac");
    end;

    local procedure RunM_WDfnac(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Line: Record "FFC Line";
        Ok: Boolean;
    begin
        Initialize();
        Line.Fill(Log.Rows());
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WDfnac();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_LT____(var P: TestPage "FFC H LT----"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_LT____(var P: TestPage "FFC H LT----"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_LT____(var P: TestPage "FFC H LT----"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        if Scn = 'upd' then
            Log.Arm();
        P.Fill.Invoke();
        Log.Put(Pfx + 'fill', Log.Take());
        Log.SetUpd(0, 0);
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_LT____(P, 'G' + Format(Start), false));
                    Ok := Set_LT____(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_LT____(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_LT____(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_LT____(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_LT____(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_LT____(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_LT____(var P: TestPage "FFC H LT----")
    begin
        P.OpenNew();
    end;

    local procedure Run_LT____(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H LT----";
    begin
        Initialize();
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_LT____(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H LT----"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H LT----");
                end;
        end;
        Scn_LT____(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_LT____(var P: TestPage "FFC H LT----")
    begin
        Scn_LT____(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_LT____()
    begin
        Page.RunModal(Page::"FFC H LT----");
    end;

    local procedure RunM_LT____(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
    begin
        Initialize();
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_LT____();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_LTf___(var P: TestPage "FFC H LTf---"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_LTf___(var P: TestPage "FFC H LTf---"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_LTf___(var P: TestPage "FFC H LTf---"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        if Scn = 'upd' then
            Log.Arm();
        P.Fill.Invoke();
        Log.Put(Pfx + 'fill', Log.Take());
        Log.SetUpd(0, 0);
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_LTf___(P, 'G' + Format(Start), false));
                    Ok := Set_LTf___(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_LTf___(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_LTf___(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_LTf___(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_LTf___(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_LTf___(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_LTf___(var P: TestPage "FFC H LTf---")
    begin
        P.OpenNew();
    end;

    local procedure Run_LTf___(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H LTf---";
    begin
        Initialize();
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_LTf___(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H LTf---"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H LTf---");
                end;
        end;
        Scn_LTf___(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_LTf___(var P: TestPage "FFC H LTf---")
    begin
        Scn_LTf___(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_LTf___()
    begin
        Page.RunModal(Page::"FFC H LTf---");
    end;

    local procedure RunM_LTf___(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
    begin
        Initialize();
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_LTf___();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_LD____(var P: TestPage "FFC H LD----"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_LD____(var P: TestPage "FFC H LD----"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_LD____(var P: TestPage "FFC H LD----"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_LD____(P, 'G' + Format(Start), false));
                    Ok := Set_LD____(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_LD____(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_LD____(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_LD____(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_LD____(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_LD____(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_LD____(var P: TestPage "FFC H LD----")
    begin
        P.OpenNew();
    end;

    local procedure Run_LD____(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H LD----";
        Line: Record "FFC Line";
    begin
        Initialize();
        Line.Fill(Log.Rows());
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_LD____(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H LD----"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H LD----");
                end;
        end;
        Scn_LD____(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_LD____(var P: TestPage "FFC H LD----")
    begin
        Scn_LD____(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_LD____()
    begin
        Page.RunModal(Page::"FFC H LD----");
    end;

    local procedure RunM_LD____(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Line: Record "FFC Line";
        Ok: Boolean;
    begin
        Initialize();
        Line.Fill(Log.Rows());
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_LD____();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_LDf___(var P: TestPage "FFC H LDf---"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_LDf___(var P: TestPage "FFC H LDf---"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_LDf___(var P: TestPage "FFC H LDf---"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_LDf___(P, 'G' + Format(Start), false));
                    Ok := Set_LDf___(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_LDf___(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_LDf___(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_LDf___(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_LDf___(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_LDf___(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_LDf___(var P: TestPage "FFC H LDf---")
    begin
        P.OpenNew();
    end;

    local procedure Run_LDf___(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H LDf---";
        Line: Record "FFC Line";
    begin
        Initialize();
        Line.Fill(Log.Rows());
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_LDf___(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H LDf---"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H LDf---");
                end;
        end;
        Scn_LDf___(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_LDf___(var P: TestPage "FFC H LDf---")
    begin
        Scn_LDf___(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_LDf___()
    begin
        Page.RunModal(Page::"FFC H LDf---");
    end;

    local procedure RunM_LDf___(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Line: Record "FFC Line";
        Ok: Boolean;
    begin
        Initialize();
        Line.Fill(Log.Rows());
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_LDf___();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_WTfn__(var P: TestPage "FFC H WTfn--"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WTfn__(var P: TestPage "FFC H WTfn--"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WTfn__(var P: TestPage "FFC H WTfn--"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        if Scn = 'upd' then
            Log.Arm();
        P.Fill.Invoke();
        Log.Put(Pfx + 'fill', Log.Take());
        Log.SetUpd(0, 0);
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WTfn__(P, 'G' + Format(Start), false));
                    Ok := Set_WTfn__(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WTfn__(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WTfn__(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WTfn__(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WTfn__(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WTfn__(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WTfn__(var P: TestPage "FFC H WTfn--")
    begin
        P.OpenNew();
    end;

    local procedure Run_WTfn__(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WTfn--";
    begin
        Initialize();
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WTfn__(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WTfn--"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WTfn--");
                end;
        end;
        Scn_WTfn__(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WTfn__(var P: TestPage "FFC H WTfn--")
    begin
        Scn_WTfn__(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WTfn__()
    begin
        Page.RunModal(Page::"FFC H WTfn--");
    end;

    local procedure RunM_WTfn__(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
    begin
        Initialize();
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WTfn__();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_WTfna_(var P: TestPage "FFC H WTfna-"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WTfna_(var P: TestPage "FFC H WTfna-"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WTfna_(var P: TestPage "FFC H WTfna-"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        if Scn = 'upd' then
            Log.Arm();
        P.Fill.Invoke();
        Log.Put(Pfx + 'fill', Log.Take());
        Log.SetUpd(0, 0);
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WTfna_(P, 'G' + Format(Start), false));
                    Ok := Set_WTfna_(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WTfna_(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WTfna_(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WTfna_(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WTfna_(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WTfna_(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WTfna_(var P: TestPage "FFC H WTfna-")
    begin
        P.OpenNew();
    end;

    local procedure Run_WTfna_(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WTfna-";
    begin
        Initialize();
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WTfna_(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WTfna-"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WTfna-");
                end;
        end;
        Scn_WTfna_(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WTfna_(var P: TestPage "FFC H WTfna-")
    begin
        Scn_WTfna_(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WTfna_()
    begin
        Page.RunModal(Page::"FFC H WTfna-");
    end;

    local procedure RunM_WTfna_(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
    begin
        Initialize();
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WTfna_();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_WTfn_c(var P: TestPage "FFC H WTfn-c"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WTfn_c(var P: TestPage "FFC H WTfn-c"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WTfn_c(var P: TestPage "FFC H WTfn-c"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        if Scn = 'upd' then
            Log.Arm();
        P.Fill.Invoke();
        Log.Put(Pfx + 'fill', Log.Take());
        Log.SetUpd(0, 0);
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WTfn_c(P, 'G' + Format(Start), false));
                    Ok := Set_WTfn_c(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WTfn_c(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WTfn_c(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WTfn_c(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WTfn_c(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WTfn_c(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WTfn_c(var P: TestPage "FFC H WTfn-c")
    begin
        P.OpenNew();
    end;

    local procedure Run_WTfn_c(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WTfn-c";
    begin
        Initialize();
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WTfn_c(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WTfn-c"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WTfn-c");
                end;
        end;
        Scn_WTfn_c(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WTfn_c(var P: TestPage "FFC H WTfn-c")
    begin
        Scn_WTfn_c(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WTfn_c()
    begin
        Page.RunModal(Page::"FFC H WTfn-c");
    end;

    local procedure RunM_WTfn_c(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
    begin
        Initialize();
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WTfn_c();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_WDfn__(var P: TestPage "FFC H WDfn--"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WDfn__(var P: TestPage "FFC H WDfn--"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WDfn__(var P: TestPage "FFC H WDfn--"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WDfn__(P, 'G' + Format(Start), false));
                    Ok := Set_WDfn__(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WDfn__(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WDfn__(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WDfn__(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WDfn__(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WDfn__(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WDfn__(var P: TestPage "FFC H WDfn--")
    begin
        P.OpenNew();
    end;

    local procedure Run_WDfn__(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WDfn--";
        Line: Record "FFC Line";
    begin
        Initialize();
        Line.Fill(Log.Rows());
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WDfn__(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WDfn--"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WDfn--");
                end;
        end;
        Scn_WDfn__(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WDfn__(var P: TestPage "FFC H WDfn--")
    begin
        Scn_WDfn__(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WDfn__()
    begin
        Page.RunModal(Page::"FFC H WDfn--");
    end;

    local procedure RunM_WDfn__(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Line: Record "FFC Line";
        Ok: Boolean;
    begin
        Initialize();
        Line.Fill(Log.Rows());
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WDfn__();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_WDfna_(var P: TestPage "FFC H WDfna-"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WDfna_(var P: TestPage "FFC H WDfna-"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WDfna_(var P: TestPage "FFC H WDfna-"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WDfna_(P, 'G' + Format(Start), false));
                    Ok := Set_WDfna_(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WDfna_(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WDfna_(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WDfna_(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WDfna_(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WDfna_(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WDfna_(var P: TestPage "FFC H WDfna-")
    begin
        P.OpenNew();
    end;

    local procedure Run_WDfna_(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WDfna-";
        Line: Record "FFC Line";
    begin
        Initialize();
        Line.Fill(Log.Rows());
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WDfna_(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WDfna-"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WDfna-");
                end;
        end;
        Scn_WDfna_(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WDfna_(var P: TestPage "FFC H WDfna-")
    begin
        Scn_WDfna_(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WDfna_()
    begin
        Page.RunModal(Page::"FFC H WDfna-");
    end;

    local procedure RunM_WDfna_(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Line: Record "FFC Line";
        Ok: Boolean;
    begin
        Initialize();
        Line.Fill(Log.Rows());
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WDfna_();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_WDfn_c(var P: TestPage "FFC H WDfn-c"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WDfn_c(var P: TestPage "FFC H WDfn-c"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WDfn_c(var P: TestPage "FFC H WDfn-c"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WDfn_c(P, 'G' + Format(Start), false));
                    Ok := Set_WDfn_c(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WDfn_c(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WDfn_c(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WDfn_c(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WDfn_c(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WDfn_c(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WDfn_c(var P: TestPage "FFC H WDfn-c")
    begin
        P.OpenNew();
    end;

    local procedure Run_WDfn_c(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WDfn-c";
        Line: Record "FFC Line";
    begin
        Initialize();
        Line.Fill(Log.Rows());
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WDfn_c(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WDfn-c"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WDfn-c");
                end;
        end;
        Scn_WDfn_c(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WDfn_c(var P: TestPage "FFC H WDfn-c")
    begin
        Scn_WDfn_c(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WDfn_c()
    begin
        Page.RunModal(Page::"FFC H WDfn-c");
    end;

    local procedure RunM_WDfn_c(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Line: Record "FFC Line";
        Ok: Boolean;
    begin
        Initialize();
        Line.Fill(Log.Rows());
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WDfn_c();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_WD_n__(var P: TestPage "FFC H WD-n--"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WD_n__(var P: TestPage "FFC H WD-n--"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WD_n__(var P: TestPage "FFC H WD-n--"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WD_n__(P, 'G' + Format(Start), false));
                    Ok := Set_WD_n__(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WD_n__(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WD_n__(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WD_n__(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WD_n__(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WD_n__(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WD_n__(var P: TestPage "FFC H WD-n--")
    begin
        P.OpenNew();
    end;

    local procedure Run_WD_n__(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WD-n--";
        Line: Record "FFC Line";
    begin
        Initialize();
        Line.Fill(Log.Rows());
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WD_n__(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WD-n--"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WD-n--");
                end;
        end;
        Scn_WD_n__(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WD_n__(var P: TestPage "FFC H WD-n--")
    begin
        Scn_WD_n__(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WD_n__()
    begin
        Page.RunModal(Page::"FFC H WD-n--");
    end;

    local procedure RunM_WD_n__(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Line: Record "FFC Line";
        Ok: Boolean;
    begin
        Initialize();
        Line.Fill(Log.Rows());
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WD_n__();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_WT_n__(var P: TestPage "FFC H WT-n--"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WT_n__(var P: TestPage "FFC H WT-n--"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WT_n__(var P: TestPage "FFC H WT-n--"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        if Scn = 'upd' then
            Log.Arm();
        P.Fill.Invoke();
        Log.Put(Pfx + 'fill', Log.Take());
        Log.SetUpd(0, 0);
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WT_n__(P, 'G' + Format(Start), false));
                    Ok := Set_WT_n__(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WT_n__(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WT_n__(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WT_n__(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WT_n__(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WT_n__(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WT_n__(var P: TestPage "FFC H WT-n--")
    begin
        P.OpenNew();
    end;

    local procedure Run_WT_n__(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WT-n--";
    begin
        Initialize();
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WT_n__(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WT-n--"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WT-n--");
                end;
        end;
        Scn_WT_n__(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WT_n__(var P: TestPage "FFC H WT-n--")
    begin
        Scn_WT_n__(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WT_n__()
    begin
        Page.RunModal(Page::"FFC H WT-n--");
    end;

    local procedure RunM_WT_n__(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
    begin
        Initialize();
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WT_n__();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_WTfnacu(var P: TestPage "FFC H WTfnacu"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WTfnacu(var P: TestPage "FFC H WTfnacu"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WTfnacu(var P: TestPage "FFC H WTfnacu"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        if Scn = 'upd' then
            Log.Arm();
        P.Fill.Invoke();
        Log.Put(Pfx + 'fill', Log.Take());
        Log.SetUpd(0, 0);
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WTfnacu(P, 'G' + Format(Start), false));
                    Ok := Set_WTfnacu(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WTfnacu(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WTfnacu(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WTfnacu(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WTfnacu(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WTfnacu(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WTfnacu(var P: TestPage "FFC H WTfnacu")
    begin
        P.OpenNew();
    end;

    local procedure Run_WTfnacu(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WTfnacu";
    begin
        Initialize();
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WTfnacu(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WTfnacu"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WTfnacu");
                end;
        end;
        Scn_WTfnacu(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WTfnacu(var P: TestPage "FFC H WTfnacu")
    begin
        Scn_WTfnacu(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WTfnacu()
    begin
        Page.RunModal(Page::"FFC H WTfnacu");
    end;

    local procedure RunM_WTfnacu(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
    begin
        Initialize();
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WTfnacu();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_WT__acu(var P: TestPage "FFC H WT--acu"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WT__acu(var P: TestPage "FFC H WT--acu"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WT__acu(var P: TestPage "FFC H WT--acu"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        if Scn = 'upd' then
            Log.Arm();
        P.Fill.Invoke();
        Log.Put(Pfx + 'fill', Log.Take());
        Log.SetUpd(0, 0);
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WT__acu(P, 'G' + Format(Start), false));
                    Ok := Set_WT__acu(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WT__acu(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WT__acu(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WT__acu(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WT__acu(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WT__acu(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WT__acu(var P: TestPage "FFC H WT--acu")
    begin
        P.OpenNew();
    end;

    local procedure Run_WT__acu(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WT--acu";
    begin
        Initialize();
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WT__acu(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WT--acu"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WT--acu");
                end;
        end;
        Scn_WT__acu(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WT__acu(var P: TestPage "FFC H WT--acu")
    begin
        Scn_WT__acu(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WT__acu()
    begin
        Page.RunModal(Page::"FFC H WT--acu");
    end;

    local procedure RunM_WT__acu(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
    begin
        Initialize();
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WT__acu();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [TryFunction]
    local procedure Set_WT___cu(var P: TestPage "FFC H WT---cu"; Txt: Text)
    begin
        P.Filter.SetFilter(DocType, Txt);
    end;

    local procedure Ops_WT___cu(var P: TestPage "FFC H WT---cu"; Ops: Text; WithName: Boolean): Text
    var
        Op: Text;
        Ok: Boolean;
        Res: Text;
        Cur: Text;
        KeyNo: Integer;
    begin
        foreach Op in Ops.Split(',') do begin
            Ok := true;
            case CopyStr(Op, 1, 1) of
                'F':
                    Ok := P.First();
                'N':
                    Ok := P.Next();
                'P':
                    Ok := P.Previous();
                'L':
                    Ok := P.Last();
                'G':
                    begin
                        Evaluate(KeyNo, CopyStr(Op, 2));
                        Ok := P.GoToKey(KeyNo);
                    end;
            end;
            Cur := P.IdCtl.Value();
            if WithName then
                Cur += '/' + P.NameCtl.Value();
            Res += Op + ':' + YN(Ok) + ':' + Cur + ':' + Log.Take() + '~';
        end;
        exit(Res);
    end;

    local procedure Scn_WT___cu(var P: TestPage "FFC H WT---cu"; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
        Err: Text;
    begin
        Log.Put(Pfx + 'open', Log.Take());
        if Scn = 'upd' then
            Log.Arm();
        P.Fill.Invoke();
        Log.Put(Pfx + 'fill', Log.Take());
        Log.SetUpd(0, 0);
        case Scn of
            'text', 'land':
                begin
                    if Start > 0 then
                        Log.Put(Pfx + 'go', Ops_WT___cu(P, 'G' + Format(Start), false));
                    Ok := Set_WT___cu(P, Txt);
                    Err := '';
                    if not Ok then
                        Err := GetLastErrorText();
                    ClearLastError();
                    Log.Put(Pfx + 'set', YN(Ok) + '|' + Err + '|' + P.Filter.GetFilter(DocType) + '|' + P.IdCtl.Value() + '|' + Log.Take());
                    if Scn = 'text' then
                        Log.Put(Pfx + 'walk', Ops_WT___cu(P, 'F,N,N,N,N,N,N,N', false))
                    else
                        Log.Put(Pfx + 'walk', Ops_WT___cu(P, 'N,F,N,N,N,N,N,N,L,N,N', false));
                end;
            'fill':
                Log.Put(Pfx + 'walk', Ops_WT___cu(P, 'C,F,N,N,N,L,N,N', false));
            'blank':
                Log.Put(Pfx + 'walk', Ops_WT___cu(P, 'C,L,N,N,P,P', false));
            'upd':
                Log.Put(Pfx + 'walk', Ops_WT___cu(P, 'C,F,N,N,N,N,N,N', true));
        end;
    end;

    [TryFunction]
    local procedure TryNew_WT___cu(var P: TestPage "FFC H WT---cu")
    begin
        P.OpenNew();
    end;

    local procedure Run_WT___cu(Route: Text; Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        P: TestPage "FFC H WT---cu";
    begin
        Initialize();
        case Route of
            'Edit':
                P.OpenEdit();
            'View':
                P.OpenView();
            'New':
                if not TryNew_WT___cu(P) then begin
                    Log.Put(Pfx + 'err', GetLastErrorText().Replace(Format(Page::"FFC H WT---cu"), '<id>'));
                    ClearLastError();
                    exit;
                end;
            'Trap':
                begin
                    P.Trap();
                    Page.Run(Page::"FFC H WT---cu");
                end;
        end;
        Scn_WT___cu(P, Scn, Pfx, Txt, Start);
        P.Close();
    end;

    [ModalPageHandler]
    procedure Modal_WT___cu(var P: TestPage "FFC H WT---cu")
    begin
        Scn_WT___cu(P, Log.PScn(), Log.PPfx(), Log.PTxt(), Log.PStart());
    end;

    [TryFunction]
    local procedure TryModal_WT___cu()
    begin
        Page.RunModal(Page::"FFC H WT---cu");
    end;

    local procedure RunM_WT___cu(Scn: Text; Pfx: Text; Txt: Text; Start: Integer)
    var
        Ok: Boolean;
    begin
        Initialize();
        Log.SetPending(Scn, Pfx, Txt, Start);
        Ok := TryModal_WT___cu();
        if not Ok then
            Log.Put(Pfx + 'err', GetLastErrorText());
        ClearLastError();
    end;

    [Test]
    procedure Text_WT_____Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't00.', 'Order', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't01.', 'order', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't02.', 'ORDER', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't03.', '''Order''', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't04.', '"Order"', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't05.', ' Order ', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't06.', ''' Order ''', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't07.', 'Mock Document', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't08.', 'mock document', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't09.', 'MOCK DOCUMENT', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't10.', '''Mock Document''', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't11.', '"Mock Document"', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't12.', ' Mock Document ', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't13.', 'Mock', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't14.', 'mock', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't15.', '''Mock''', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't16.', '"Mock"', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't17.', ' Mock ', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't18.', 'Blanket Order', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't19.', 'blanket order', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't20.', 'Order|Quote', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't21.', 'Order|', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't22.', '|Order', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't23.', 'Order||Quote', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't24.', '|', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't25.', ' | ', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't26.', '||', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't27.', 'Order | Quote', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't28.', 'order|quote', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't29.', '''Order''|''Quote''', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't30.', '<>Order', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't31.', 'Quote..Order', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't32.', '', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't33.', ' ', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't34.', '=Order', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't35.', '=Order|Quote', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't36.', 'Quote|=Order', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't37.', '>Order', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't38.', '>=Order', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't39.', '<Order', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't40.', '<=Order', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't41.', 'Order..', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't42.', '..Order', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't43.', '*', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't44.', 'O*', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't45.', 'Order&<>Quote', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'text', 't46.', '(Order)', 0);
        Log.Flush(Observer);
        Observer.Expect('t00.open', '');
        Observer.Expect('t00.fill', '');
        Observer.Expect('t00.set', 'Y||Order|2|');
        Observer.Expect('t00.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t01.open', '');
        Observer.Expect('t01.fill', '');
        Observer.Expect('t01.set', 'Y|||1|');
        Observer.Expect('t01.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t02.open', '');
        Observer.Expect('t02.fill', '');
        Observer.Expect('t02.set', 'Y|||1|');
        Observer.Expect('t02.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t03.open', '');
        Observer.Expect('t03.fill', '');
        Observer.Expect('t03.set', 'Y|||1|');
        Observer.Expect('t03.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t04.open', '');
        Observer.Expect('t04.fill', '');
        Observer.Expect('t04.set', 'Y|||1|');
        Observer.Expect('t04.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t05.open', '');
        Observer.Expect('t05.fill', '');
        Observer.Expect('t05.set', 'Y|||1|');
        Observer.Expect('t05.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t06.open', '');
        Observer.Expect('t06.fill', '');
        Observer.Expect('t06.set', 'Y|||1|');
        Observer.Expect('t06.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t07.open', '');
        Observer.Expect('t07.fill', '');
        Observer.Expect('t07.set', 'Y||Mock Document|3|');
        Observer.Expect('t07.walk', 'F:Y:3:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t08.open', '');
        Observer.Expect('t08.fill', '');
        Observer.Expect('t08.set', 'Y|||1|');
        Observer.Expect('t08.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t09.open', '');
        Observer.Expect('t09.fill', '');
        Observer.Expect('t09.set', 'Y|||1|');
        Observer.Expect('t09.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t10.open', '');
        Observer.Expect('t10.fill', '');
        Observer.Expect('t10.set', 'Y|||1|');
        Observer.Expect('t10.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t11.open', '');
        Observer.Expect('t11.fill', '');
        Observer.Expect('t11.set', 'Y|||1|');
        Observer.Expect('t11.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t12.open', '');
        Observer.Expect('t12.fill', '');
        Observer.Expect('t12.set', 'Y|||1|');
        Observer.Expect('t12.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t13.open', '');
        Observer.Expect('t13.fill', '');
        Observer.Expect('t13.set', 'Y|||1|');
        Observer.Expect('t13.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t14.open', '');
        Observer.Expect('t14.fill', '');
        Observer.Expect('t14.set', 'Y|||1|');
        Observer.Expect('t14.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t15.open', '');
        Observer.Expect('t15.fill', '');
        Observer.Expect('t15.set', 'Y|||1|');
        Observer.Expect('t15.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t16.open', '');
        Observer.Expect('t16.fill', '');
        Observer.Expect('t16.set', 'Y|||1|');
        Observer.Expect('t16.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t17.open', '');
        Observer.Expect('t17.fill', '');
        Observer.Expect('t17.set', 'Y|||1|');
        Observer.Expect('t17.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t18.open', '');
        Observer.Expect('t18.fill', '');
        Observer.Expect('t18.set', 'Y||Blanket Order|4|');
        Observer.Expect('t18.walk', 'F:Y:4:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t19.open', '');
        Observer.Expect('t19.fill', '');
        Observer.Expect('t19.set', 'Y|||1|');
        Observer.Expect('t19.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t20.open', '');
        Observer.Expect('t20.fill', '');
        Observer.Expect('t20.set', 'Y||Order|Quote|1|');
        Observer.Expect('t20.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t21.open', '');
        Observer.Expect('t21.fill', '');
        Observer.Expect('t21.set', 'Y||Order|2|');
        Observer.Expect('t21.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t22.open', '');
        Observer.Expect('t22.fill', '');
        Observer.Expect('t22.set', 'Y||Order|2|');
        Observer.Expect('t22.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t23.open', '');
        Observer.Expect('t23.fill', '');
        Observer.Expect('t23.set', 'Y||Order|Quote|1|');
        Observer.Expect('t23.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t24.open', '');
        Observer.Expect('t24.fill', '');
        Observer.Expect('t24.set', 'Y|||1|');
        Observer.Expect('t24.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t25.open', '');
        Observer.Expect('t25.fill', '');
        Observer.Expect('t25.set', 'Y|||1|');
        Observer.Expect('t25.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t26.open', '');
        Observer.Expect('t26.fill', '');
        Observer.Expect('t26.set', 'Y|||1|');
        Observer.Expect('t26.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t27.open', '');
        Observer.Expect('t27.fill', '');
        Observer.Expect('t27.set', 'Y|||1|');
        Observer.Expect('t27.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t28.open', '');
        Observer.Expect('t28.fill', '');
        Observer.Expect('t28.set', 'Y|||1|');
        Observer.Expect('t28.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t29.open', '');
        Observer.Expect('t29.fill', '');
        Observer.Expect('t29.set', 'Y|||1|');
        Observer.Expect('t29.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t30.open', '');
        Observer.Expect('t30.fill', '');
        Observer.Expect('t30.set', 'Y||<>1|1|');
        Observer.Expect('t30.walk', 'F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t31.open', '');
        Observer.Expect('t31.fill', '');
        Observer.Expect('t31.set', 'Y||0..1|1|');
        Observer.Expect('t31.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t32.open', '');
        Observer.Expect('t32.fill', '');
        Observer.Expect('t32.set', 'Y|||1|');
        Observer.Expect('t32.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t33.open', '');
        Observer.Expect('t33.fill', '');
        Observer.Expect('t33.set', 'Y|||1|');
        Observer.Expect('t33.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t34.open', '');
        Observer.Expect('t34.fill', '');
        Observer.Expect('t34.set', 'Y|||1|');
        Observer.Expect('t34.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t35.open', '');
        Observer.Expect('t35.fill', '');
        Observer.Expect('t35.set', 'Y||Quote|1|');
        Observer.Expect('t35.walk', 'F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t36.open', '');
        Observer.Expect('t36.fill', '');
        Observer.Expect('t36.set', 'Y||Quote|1|');
        Observer.Expect('t36.walk', 'F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t37.open', '');
        Observer.Expect('t37.fill', '');
        Observer.Expect('t37.set', 'Y||Mock Document|Blanket Order|3|');
        Observer.Expect('t37.walk', 'F:Y:3:~N:Y:4:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t38.open', '');
        Observer.Expect('t38.fill', '');
        Observer.Expect('t38.set', 'Y||Order|Mock Document|Blanket Order|2|');
        Observer.Expect('t38.walk', 'F:Y:2:~N:Y:3:~N:Y:4:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t39.open', '');
        Observer.Expect('t39.fill', '');
        Observer.Expect('t39.set', 'Y||Quote|1|');
        Observer.Expect('t39.walk', 'F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t40.open', '');
        Observer.Expect('t40.fill', '');
        Observer.Expect('t40.set', 'Y||Quote|Order|1|');
        Observer.Expect('t40.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t41.open', '');
        Observer.Expect('t41.fill', '');
        Observer.Expect('t41.set', 'Y||1..|2|');
        Observer.Expect('t41.walk', 'F:Y:2:~N:Y:3:~N:Y:4:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t42.open', '');
        Observer.Expect('t42.fill', '');
        Observer.Expect('t42.set', 'Y||..1|1|');
        Observer.Expect('t42.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t43.open', '');
        Observer.Expect('t43.fill', '');
        Observer.Expect('t43.set', 'Y|||1|');
        Observer.Expect('t43.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t44.open', '');
        Observer.Expect('t44.fill', '');
        Observer.Expect('t44.set', 'Y|||1|');
        Observer.Expect('t44.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t45.open', '');
        Observer.Expect('t45.fill', '');
        Observer.Expect('t45.set', 'Y||Order|2|');
        Observer.Expect('t45.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t46.open', '');
        Observer.Expect('t46.fill', '');
        Observer.Expect('t46.set', 'Y|||1|');
        Observer.Expect('t46.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Verify();
    end;

    [Test]
    procedure Text_WTf____Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't00.', 'Order', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't01.', 'order', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't02.', 'ORDER', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't03.', '''Order''', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't04.', '"Order"', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't05.', ' Order ', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't06.', ''' Order ''', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't07.', 'Mock Document', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't08.', 'mock document', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't09.', 'MOCK DOCUMENT', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't10.', '''Mock Document''', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't11.', '"Mock Document"', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't12.', ' Mock Document ', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't13.', 'Mock', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't14.', 'mock', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't15.', '''Mock''', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't16.', '"Mock"', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't17.', ' Mock ', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't18.', 'Blanket Order', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't19.', 'blanket order', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't20.', 'Order|Quote', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't21.', 'Order|', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't22.', '|Order', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't23.', 'Order||Quote', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't24.', '|', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't25.', ' | ', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't26.', '||', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't27.', 'Order | Quote', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't28.', 'order|quote', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't29.', '''Order''|''Quote''', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't30.', '<>Order', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't31.', 'Quote..Order', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't32.', '', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't33.', ' ', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't34.', '=Order', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't35.', '=Order|Quote', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't36.', 'Quote|=Order', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't37.', '>Order', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't38.', '>=Order', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't39.', '<Order', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't40.', '<=Order', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't41.', 'Order..', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't42.', '..Order', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't43.', '*', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't44.', 'O*', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't45.', 'Order&<>Quote', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'text', 't46.', '(Order)', 0);
        Log.Flush(Observer);
        Observer.Expect('t00.open', 'F=><;');
        Observer.Expect('t00.fill', 'F=>;');
        Observer.Expect('t00.set', 'Y||Order|2|F-;');
        Observer.Expect('t00.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t01.open', 'F=><;');
        Observer.Expect('t01.fill', 'F=>;');
        Observer.Expect('t01.set', 'Y|||1|F-;');
        Observer.Expect('t01.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t02.open', 'F=><;');
        Observer.Expect('t02.fill', 'F=>;');
        Observer.Expect('t02.set', 'Y|||1|F-;');
        Observer.Expect('t02.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t03.open', 'F=><;');
        Observer.Expect('t03.fill', 'F=>;');
        Observer.Expect('t03.set', 'Y|||1|F-;');
        Observer.Expect('t03.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t04.open', 'F=><;');
        Observer.Expect('t04.fill', 'F=>;');
        Observer.Expect('t04.set', 'Y|||1|F-;');
        Observer.Expect('t04.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t05.open', 'F=><;');
        Observer.Expect('t05.fill', 'F=>;');
        Observer.Expect('t05.set', 'Y|||1|F-;');
        Observer.Expect('t05.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t06.open', 'F=><;');
        Observer.Expect('t06.fill', 'F=>;');
        Observer.Expect('t06.set', 'Y|||1|F-;');
        Observer.Expect('t06.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t07.open', 'F=><;');
        Observer.Expect('t07.fill', 'F=>;');
        Observer.Expect('t07.set', 'Y||Mock Document|3|F-;');
        Observer.Expect('t07.walk', 'F:Y:3:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t08.open', 'F=><;');
        Observer.Expect('t08.fill', 'F=>;');
        Observer.Expect('t08.set', 'Y|||1|F-;');
        Observer.Expect('t08.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t09.open', 'F=><;');
        Observer.Expect('t09.fill', 'F=>;');
        Observer.Expect('t09.set', 'Y|||1|F-;');
        Observer.Expect('t09.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t10.open', 'F=><;');
        Observer.Expect('t10.fill', 'F=>;');
        Observer.Expect('t10.set', 'Y|||1|F-;');
        Observer.Expect('t10.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t11.open', 'F=><;');
        Observer.Expect('t11.fill', 'F=>;');
        Observer.Expect('t11.set', 'Y|||1|F-;');
        Observer.Expect('t11.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t12.open', 'F=><;');
        Observer.Expect('t12.fill', 'F=>;');
        Observer.Expect('t12.set', 'Y|||1|F-;');
        Observer.Expect('t12.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t13.open', 'F=><;');
        Observer.Expect('t13.fill', 'F=>;');
        Observer.Expect('t13.set', 'Y|||1|F-;');
        Observer.Expect('t13.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t14.open', 'F=><;');
        Observer.Expect('t14.fill', 'F=>;');
        Observer.Expect('t14.set', 'Y|||1|F-;');
        Observer.Expect('t14.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t15.open', 'F=><;');
        Observer.Expect('t15.fill', 'F=>;');
        Observer.Expect('t15.set', 'Y|||1|F-;');
        Observer.Expect('t15.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t16.open', 'F=><;');
        Observer.Expect('t16.fill', 'F=>;');
        Observer.Expect('t16.set', 'Y|||1|F-;');
        Observer.Expect('t16.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t17.open', 'F=><;');
        Observer.Expect('t17.fill', 'F=>;');
        Observer.Expect('t17.set', 'Y|||1|F-;');
        Observer.Expect('t17.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t18.open', 'F=><;');
        Observer.Expect('t18.fill', 'F=>;');
        Observer.Expect('t18.set', 'Y||Blanket Order|4|F-;');
        Observer.Expect('t18.walk', 'F:Y:4:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t19.open', 'F=><;');
        Observer.Expect('t19.fill', 'F=>;');
        Observer.Expect('t19.set', 'Y|||1|F-;');
        Observer.Expect('t19.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t20.open', 'F=><;');
        Observer.Expect('t20.fill', 'F=>;');
        Observer.Expect('t20.set', 'Y||Order|Quote|1|F-;');
        Observer.Expect('t20.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t21.open', 'F=><;');
        Observer.Expect('t21.fill', 'F=>;');
        Observer.Expect('t21.set', 'Y||Order|2|F-;');
        Observer.Expect('t21.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t22.open', 'F=><;');
        Observer.Expect('t22.fill', 'F=>;');
        Observer.Expect('t22.set', 'Y||Order|2|F-;');
        Observer.Expect('t22.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t23.open', 'F=><;');
        Observer.Expect('t23.fill', 'F=>;');
        Observer.Expect('t23.set', 'Y||Order|Quote|1|F-;');
        Observer.Expect('t23.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t24.open', 'F=><;');
        Observer.Expect('t24.fill', 'F=>;');
        Observer.Expect('t24.set', 'Y|||1|F-;');
        Observer.Expect('t24.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t25.open', 'F=><;');
        Observer.Expect('t25.fill', 'F=>;');
        Observer.Expect('t25.set', 'Y|||1|F-;');
        Observer.Expect('t25.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t26.open', 'F=><;');
        Observer.Expect('t26.fill', 'F=>;');
        Observer.Expect('t26.set', 'Y|||1|F-;');
        Observer.Expect('t26.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t27.open', 'F=><;');
        Observer.Expect('t27.fill', 'F=>;');
        Observer.Expect('t27.set', 'Y|||1|F-;');
        Observer.Expect('t27.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t28.open', 'F=><;');
        Observer.Expect('t28.fill', 'F=>;');
        Observer.Expect('t28.set', 'Y|||1|F-;');
        Observer.Expect('t28.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t29.open', 'F=><;');
        Observer.Expect('t29.fill', 'F=>;');
        Observer.Expect('t29.set', 'Y|||1|F-;');
        Observer.Expect('t29.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t30.open', 'F=><;');
        Observer.Expect('t30.fill', 'F=>;');
        Observer.Expect('t30.set', 'Y||<>1|1|F-;');
        Observer.Expect('t30.walk', 'F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t31.open', 'F=><;');
        Observer.Expect('t31.fill', 'F=>;');
        Observer.Expect('t31.set', 'Y||0..1|1|F-;');
        Observer.Expect('t31.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t32.open', 'F=><;');
        Observer.Expect('t32.fill', 'F=>;');
        Observer.Expect('t32.set', 'Y|||1|F-;');
        Observer.Expect('t32.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t33.open', 'F=><;');
        Observer.Expect('t33.fill', 'F=>;');
        Observer.Expect('t33.set', 'Y|||1|F-;');
        Observer.Expect('t33.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t34.open', 'F=><;');
        Observer.Expect('t34.fill', 'F=>;');
        Observer.Expect('t34.set', 'Y|||1|F-;');
        Observer.Expect('t34.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t35.open', 'F=><;');
        Observer.Expect('t35.fill', 'F=>;');
        Observer.Expect('t35.set', 'Y||Quote|1|F-;');
        Observer.Expect('t35.walk', 'F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t36.open', 'F=><;');
        Observer.Expect('t36.fill', 'F=>;');
        Observer.Expect('t36.set', 'Y||Quote|1|F-;');
        Observer.Expect('t36.walk', 'F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t37.open', 'F=><;');
        Observer.Expect('t37.fill', 'F=>;');
        Observer.Expect('t37.set', 'Y||Mock Document|Blanket Order|3|F-;');
        Observer.Expect('t37.walk', 'F:Y:3:~N:Y:4:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t38.open', 'F=><;');
        Observer.Expect('t38.fill', 'F=>;');
        Observer.Expect('t38.set', 'Y||Order|Mock Document|Blanket Order|2|F-;');
        Observer.Expect('t38.walk', 'F:Y:2:~N:Y:3:~N:Y:4:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t39.open', 'F=><;');
        Observer.Expect('t39.fill', 'F=>;');
        Observer.Expect('t39.set', 'Y||Quote|1|F-;');
        Observer.Expect('t39.walk', 'F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t40.open', 'F=><;');
        Observer.Expect('t40.fill', 'F=>;');
        Observer.Expect('t40.set', 'Y||Quote|Order|1|F-;');
        Observer.Expect('t40.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t41.open', 'F=><;');
        Observer.Expect('t41.fill', 'F=>;');
        Observer.Expect('t41.set', 'Y||1..|2|F-;');
        Observer.Expect('t41.walk', 'F:Y:2:~N:Y:3:~N:Y:4:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t42.open', 'F=><;');
        Observer.Expect('t42.fill', 'F=>;');
        Observer.Expect('t42.set', 'Y||..1|1|F-;');
        Observer.Expect('t42.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t43.open', 'F=><;');
        Observer.Expect('t43.fill', 'F=>;');
        Observer.Expect('t43.set', 'Y|||1|F-;');
        Observer.Expect('t43.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t44.open', 'F=><;');
        Observer.Expect('t44.fill', 'F=>;');
        Observer.Expect('t44.set', 'Y|||1|F-;');
        Observer.Expect('t44.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t45.open', 'F=><;');
        Observer.Expect('t45.fill', 'F=>;');
        Observer.Expect('t45.set', 'Y||Order|2|F-;');
        Observer.Expect('t45.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t46.open', 'F=><;');
        Observer.Expect('t46.fill', 'F=>;');
        Observer.Expect('t46.set', 'Y|||1|F-;');
        Observer.Expect('t46.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Verify();
    end;

    [Test]
    procedure Text_WTf____View()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't00.', 'Order', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't01.', 'order', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't02.', 'ORDER', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't03.', '''Order''', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't04.', '"Order"', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't05.', ' Order ', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't06.', ''' Order ''', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't07.', 'Mock Document', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't08.', 'mock document', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't09.', 'MOCK DOCUMENT', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't10.', '''Mock Document''', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't11.', '"Mock Document"', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't12.', ' Mock Document ', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't13.', 'Mock', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't14.', 'mock', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't15.', '''Mock''', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't16.', '"Mock"', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't17.', ' Mock ', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't18.', 'Blanket Order', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't19.', 'blanket order', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't20.', 'Order|Quote', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't21.', 'Order|', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't22.', '|Order', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't23.', 'Order||Quote', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't24.', '|', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't25.', ' | ', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't26.', '||', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't27.', 'Order | Quote', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't28.', 'order|quote', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't29.', '''Order''|''Quote''', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't30.', '<>Order', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't31.', 'Quote..Order', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't32.', '', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't33.', ' ', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't34.', '=Order', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't35.', '=Order|Quote', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't36.', 'Quote|=Order', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't37.', '>Order', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't38.', '>=Order', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't39.', '<Order', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't40.', '<=Order', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't41.', 'Order..', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't42.', '..Order', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't43.', '*', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't44.', 'O*', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't45.', 'Order&<>Quote', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'text', 't46.', '(Order)', 0);
        Log.Flush(Observer);
        Observer.Expect('t00.open', 'F=><;');
        Observer.Expect('t00.fill', 'F=>;');
        Observer.Expect('t00.set', 'Y||Order|2|F-;');
        Observer.Expect('t00.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t01.open', 'F=><;');
        Observer.Expect('t01.fill', 'F=>;');
        Observer.Expect('t01.set', 'Y|||1|F-;');
        Observer.Expect('t01.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t02.open', 'F=><;');
        Observer.Expect('t02.fill', 'F=>;');
        Observer.Expect('t02.set', 'Y|||1|F-;');
        Observer.Expect('t02.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t03.open', 'F=><;');
        Observer.Expect('t03.fill', 'F=>;');
        Observer.Expect('t03.set', 'Y|||1|F-;');
        Observer.Expect('t03.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t04.open', 'F=><;');
        Observer.Expect('t04.fill', 'F=>;');
        Observer.Expect('t04.set', 'Y|||1|F-;');
        Observer.Expect('t04.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t05.open', 'F=><;');
        Observer.Expect('t05.fill', 'F=>;');
        Observer.Expect('t05.set', 'Y|||1|F-;');
        Observer.Expect('t05.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t06.open', 'F=><;');
        Observer.Expect('t06.fill', 'F=>;');
        Observer.Expect('t06.set', 'Y|||1|F-;');
        Observer.Expect('t06.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t07.open', 'F=><;');
        Observer.Expect('t07.fill', 'F=>;');
        Observer.Expect('t07.set', 'Y||Mock Document|3|F-;');
        Observer.Expect('t07.walk', 'F:Y:3:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t08.open', 'F=><;');
        Observer.Expect('t08.fill', 'F=>;');
        Observer.Expect('t08.set', 'Y|||1|F-;');
        Observer.Expect('t08.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t09.open', 'F=><;');
        Observer.Expect('t09.fill', 'F=>;');
        Observer.Expect('t09.set', 'Y|||1|F-;');
        Observer.Expect('t09.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t10.open', 'F=><;');
        Observer.Expect('t10.fill', 'F=>;');
        Observer.Expect('t10.set', 'Y|||1|F-;');
        Observer.Expect('t10.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t11.open', 'F=><;');
        Observer.Expect('t11.fill', 'F=>;');
        Observer.Expect('t11.set', 'Y|||1|F-;');
        Observer.Expect('t11.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t12.open', 'F=><;');
        Observer.Expect('t12.fill', 'F=>;');
        Observer.Expect('t12.set', 'Y|||1|F-;');
        Observer.Expect('t12.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t13.open', 'F=><;');
        Observer.Expect('t13.fill', 'F=>;');
        Observer.Expect('t13.set', 'Y|||1|F-;');
        Observer.Expect('t13.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t14.open', 'F=><;');
        Observer.Expect('t14.fill', 'F=>;');
        Observer.Expect('t14.set', 'Y|||1|F-;');
        Observer.Expect('t14.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t15.open', 'F=><;');
        Observer.Expect('t15.fill', 'F=>;');
        Observer.Expect('t15.set', 'Y|||1|F-;');
        Observer.Expect('t15.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t16.open', 'F=><;');
        Observer.Expect('t16.fill', 'F=>;');
        Observer.Expect('t16.set', 'Y|||1|F-;');
        Observer.Expect('t16.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t17.open', 'F=><;');
        Observer.Expect('t17.fill', 'F=>;');
        Observer.Expect('t17.set', 'Y|||1|F-;');
        Observer.Expect('t17.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t18.open', 'F=><;');
        Observer.Expect('t18.fill', 'F=>;');
        Observer.Expect('t18.set', 'Y||Blanket Order|4|F-;');
        Observer.Expect('t18.walk', 'F:Y:4:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t19.open', 'F=><;');
        Observer.Expect('t19.fill', 'F=>;');
        Observer.Expect('t19.set', 'Y|||1|F-;');
        Observer.Expect('t19.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t20.open', 'F=><;');
        Observer.Expect('t20.fill', 'F=>;');
        Observer.Expect('t20.set', 'Y||Order|Quote|1|F-;');
        Observer.Expect('t20.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t21.open', 'F=><;');
        Observer.Expect('t21.fill', 'F=>;');
        Observer.Expect('t21.set', 'Y||Order|2|F-;');
        Observer.Expect('t21.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t22.open', 'F=><;');
        Observer.Expect('t22.fill', 'F=>;');
        Observer.Expect('t22.set', 'Y||Order|2|F-;');
        Observer.Expect('t22.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t23.open', 'F=><;');
        Observer.Expect('t23.fill', 'F=>;');
        Observer.Expect('t23.set', 'Y||Order|Quote|1|F-;');
        Observer.Expect('t23.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t24.open', 'F=><;');
        Observer.Expect('t24.fill', 'F=>;');
        Observer.Expect('t24.set', 'Y|||1|F-;');
        Observer.Expect('t24.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t25.open', 'F=><;');
        Observer.Expect('t25.fill', 'F=>;');
        Observer.Expect('t25.set', 'Y|||1|F-;');
        Observer.Expect('t25.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t26.open', 'F=><;');
        Observer.Expect('t26.fill', 'F=>;');
        Observer.Expect('t26.set', 'Y|||1|F-;');
        Observer.Expect('t26.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t27.open', 'F=><;');
        Observer.Expect('t27.fill', 'F=>;');
        Observer.Expect('t27.set', 'Y|||1|F-;');
        Observer.Expect('t27.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t28.open', 'F=><;');
        Observer.Expect('t28.fill', 'F=>;');
        Observer.Expect('t28.set', 'Y|||1|F-;');
        Observer.Expect('t28.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t29.open', 'F=><;');
        Observer.Expect('t29.fill', 'F=>;');
        Observer.Expect('t29.set', 'Y|||1|F-;');
        Observer.Expect('t29.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t30.open', 'F=><;');
        Observer.Expect('t30.fill', 'F=>;');
        Observer.Expect('t30.set', 'Y||<>1|1|F-;');
        Observer.Expect('t30.walk', 'F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t31.open', 'F=><;');
        Observer.Expect('t31.fill', 'F=>;');
        Observer.Expect('t31.set', 'Y||0..1|1|F-;');
        Observer.Expect('t31.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t32.open', 'F=><;');
        Observer.Expect('t32.fill', 'F=>;');
        Observer.Expect('t32.set', 'Y|||1|F-;');
        Observer.Expect('t32.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t33.open', 'F=><;');
        Observer.Expect('t33.fill', 'F=>;');
        Observer.Expect('t33.set', 'Y|||1|F-;');
        Observer.Expect('t33.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t34.open', 'F=><;');
        Observer.Expect('t34.fill', 'F=>;');
        Observer.Expect('t34.set', 'Y|||1|F-;');
        Observer.Expect('t34.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t35.open', 'F=><;');
        Observer.Expect('t35.fill', 'F=>;');
        Observer.Expect('t35.set', 'Y||Quote|1|F-;');
        Observer.Expect('t35.walk', 'F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t36.open', 'F=><;');
        Observer.Expect('t36.fill', 'F=>;');
        Observer.Expect('t36.set', 'Y||Quote|1|F-;');
        Observer.Expect('t36.walk', 'F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t37.open', 'F=><;');
        Observer.Expect('t37.fill', 'F=>;');
        Observer.Expect('t37.set', 'Y||Mock Document|Blanket Order|3|F-;');
        Observer.Expect('t37.walk', 'F:Y:3:~N:Y:4:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t38.open', 'F=><;');
        Observer.Expect('t38.fill', 'F=>;');
        Observer.Expect('t38.set', 'Y||Order|Mock Document|Blanket Order|2|F-;');
        Observer.Expect('t38.walk', 'F:Y:2:~N:Y:3:~N:Y:4:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t39.open', 'F=><;');
        Observer.Expect('t39.fill', 'F=>;');
        Observer.Expect('t39.set', 'Y||Quote|1|F-;');
        Observer.Expect('t39.walk', 'F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t40.open', 'F=><;');
        Observer.Expect('t40.fill', 'F=>;');
        Observer.Expect('t40.set', 'Y||Quote|Order|1|F-;');
        Observer.Expect('t40.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t41.open', 'F=><;');
        Observer.Expect('t41.fill', 'F=>;');
        Observer.Expect('t41.set', 'Y||1..|2|F-;');
        Observer.Expect('t41.walk', 'F:Y:2:~N:Y:3:~N:Y:4:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t42.open', 'F=><;');
        Observer.Expect('t42.fill', 'F=>;');
        Observer.Expect('t42.set', 'Y||..1|1|F-;');
        Observer.Expect('t42.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t43.open', 'F=><;');
        Observer.Expect('t43.fill', 'F=>;');
        Observer.Expect('t43.set', 'Y|||1|F-;');
        Observer.Expect('t43.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t44.open', 'F=><;');
        Observer.Expect('t44.fill', 'F=>;');
        Observer.Expect('t44.set', 'Y|||1|F-;');
        Observer.Expect('t44.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t45.open', 'F=><;');
        Observer.Expect('t45.fill', 'F=>;');
        Observer.Expect('t45.set', 'Y||Order|2|F-;');
        Observer.Expect('t45.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t46.open', 'F=><;');
        Observer.Expect('t46.fill', 'F=>;');
        Observer.Expect('t46.set', 'Y|||1|F-;');
        Observer.Expect('t46.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Verify();
    end;

    [Test]
    procedure Text_WTfnac_Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't00.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't01.', 'order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't02.', 'ORDER', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't03.', '''Order''', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't04.', '"Order"', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't05.', ' Order ', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't06.', ''' Order ''', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't07.', 'Mock Document', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't08.', 'mock document', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't09.', 'MOCK DOCUMENT', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't10.', '''Mock Document''', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't11.', '"Mock Document"', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't12.', ' Mock Document ', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't13.', 'Mock', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't14.', 'mock', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't15.', '''Mock''', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't16.', '"Mock"', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't17.', ' Mock ', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't18.', 'Blanket Order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't19.', 'blanket order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't20.', 'Order|Quote', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't21.', 'Order|', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't22.', '|Order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't23.', 'Order||Quote', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't24.', '|', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't25.', ' | ', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't26.', '||', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't27.', 'Order | Quote', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't28.', 'order|quote', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't29.', '''Order''|''Quote''', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't30.', '<>Order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't31.', 'Quote..Order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't32.', '', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't33.', ' ', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't34.', '=Order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't35.', '=Order|Quote', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't36.', 'Quote|=Order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't37.', '>Order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't38.', '>=Order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't39.', '<Order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't40.', '<=Order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't41.', 'Order..', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't42.', '..Order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't43.', '*', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't44.', 'O*', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't45.', 'Order&<>Quote', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'text', 't46.', '(Order)', 0);
        Log.Flush(Observer);
        Observer.Expect('t00.open', 'F=><;C0;C0;');
        Observer.Expect('t00.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t00.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;A2;F=;A2;C2;');
        Observer.Expect('t00.walk', 'F:Y:2:~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t01.open', 'F=><;C0;C0;');
        Observer.Expect('t01.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t01.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t01.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t02.open', 'F=><;C0;C0;');
        Observer.Expect('t02.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t02.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t02.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t03.open', 'F=><;C0;C0;');
        Observer.Expect('t03.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t03.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t03.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t04.open', 'F=><;C0;C0;');
        Observer.Expect('t04.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t04.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t04.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t05.open', 'F=><;C0;C0;');
        Observer.Expect('t05.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t05.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t05.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t06.open', 'F=><;C0;C0;');
        Observer.Expect('t06.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t06.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t06.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t07.open', 'F=><;C0;C0;');
        Observer.Expect('t07.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t07.set', 'Y||Mock Document|3|F-;A3;N1>0;F=;A3;C3;');
        Observer.Expect('t07.walk', 'F:Y:3:~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t08.open', 'F=><;C0;C0;');
        Observer.Expect('t08.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t08.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t08.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t09.open', 'F=><;C0;C0;');
        Observer.Expect('t09.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t09.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t09.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t10.open', 'F=><;C0;C0;');
        Observer.Expect('t10.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t10.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t10.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t11.open', 'F=><;C0;C0;');
        Observer.Expect('t11.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t11.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t11.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t12.open', 'F=><;C0;C0;');
        Observer.Expect('t12.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t12.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t12.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t13.open', 'F=><;C0;C0;');
        Observer.Expect('t13.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t13.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t13.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t14.open', 'F=><;C0;C0;');
        Observer.Expect('t14.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t14.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t14.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t15.open', 'F=><;C0;C0;');
        Observer.Expect('t15.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t15.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t15.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t16.open', 'F=><;C0;C0;');
        Observer.Expect('t16.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t16.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t16.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t17.open', 'F=><;C0;C0;');
        Observer.Expect('t17.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t17.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t17.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t18.open', 'F=><;C0;C0;');
        Observer.Expect('t18.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t18.set', 'Y||Blanket Order|4|F-;A4;N1>0;F=;A4;C4;');
        Observer.Expect('t18.walk', 'F:Y:4:~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t19.open', 'F=><;C0;C0;');
        Observer.Expect('t19.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t19.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t19.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t20.open', 'F=><;C0;C0;');
        Observer.Expect('t20.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t20.set', 'Y||Order|Quote|1|F-;A1;N1>1;A2;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t20.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t21.open', 'F=><;C0;C0;');
        Observer.Expect('t21.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t21.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;A2;F=;A2;C2;');
        Observer.Expect('t21.walk', 'F:Y:2:~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t22.open', 'F=><;C0;C0;');
        Observer.Expect('t22.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t22.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;A2;F=;A2;C2;');
        Observer.Expect('t22.walk', 'F:Y:2:~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t23.open', 'F=><;C0;C0;');
        Observer.Expect('t23.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t23.set', 'Y||Order|Quote|1|F-;A1;N1>1;A2;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t23.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t24.open', 'F=><;C0;C0;');
        Observer.Expect('t24.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t24.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t24.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t25.open', 'F=><;C0;C0;');
        Observer.Expect('t25.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t25.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t25.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t26.open', 'F=><;C0;C0;');
        Observer.Expect('t26.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t26.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t26.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t27.open', 'F=><;C0;C0;');
        Observer.Expect('t27.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t27.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t27.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t28.open', 'F=><;C0;C0;');
        Observer.Expect('t28.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t28.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t28.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t29.open', 'F=><;C0;C0;');
        Observer.Expect('t29.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t29.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t29.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t30.open', 'F=><;C0;C0;');
        Observer.Expect('t30.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t30.set', 'Y||<>1|1|F-;A1;N1>1;A3;N1>1;A4;N1>1;A5;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t30.walk', 'F:Y:1:~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t31.open', 'F=><;C0;C0;');
        Observer.Expect('t31.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t31.set', 'Y||0..1|1|F-;A1;N1>1;A2;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t31.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t32.open', 'F=><;C0;C0;');
        Observer.Expect('t32.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t32.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t32.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t33.open', 'F=><;C0;C0;');
        Observer.Expect('t33.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t33.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t33.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t34.open', 'F=><;C0;C0;');
        Observer.Expect('t34.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t34.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t34.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t35.open', 'F=><;C0;C0;');
        Observer.Expect('t35.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t35.set', 'Y||Quote|1|F-;A1;N1>1;A5;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t35.walk', 'F:Y:1:~N:Y:5:A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t36.open', 'F=><;C0;C0;');
        Observer.Expect('t36.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t36.set', 'Y||Quote|1|F-;A1;N1>1;A5;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t36.walk', 'F:Y:1:~N:Y:5:A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t37.open', 'F=><;C0;C0;');
        Observer.Expect('t37.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t37.set', 'Y||Mock Document|Blanket Order|3|F-;A3;N1>1;A4;N1>0;A3;F=;A3;C3;');
        Observer.Expect('t37.walk', 'F:Y:3:~N:Y:4:A4;F=;A4;C4;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t38.open', 'F=><;C0;C0;');
        Observer.Expect('t38.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t38.set', 'Y||Order|Mock Document|Blanket Order|2|F-;A2;N1>1;A3;N1>1;A4;N1>1;A6;N1>0;A2;F=;A2;C2;');
        Observer.Expect('t38.walk', 'F:Y:2:~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t39.open', 'F=><;C0;C0;');
        Observer.Expect('t39.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t39.set', 'Y||Quote|1|F-;A1;N1>1;A5;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t39.walk', 'F:Y:1:~N:Y:5:A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t40.open', 'F=><;C0;C0;');
        Observer.Expect('t40.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t40.set', 'Y||Quote|Order|1|F-;A1;N1>1;A2;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t40.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t41.open', 'F=><;C0;C0;');
        Observer.Expect('t41.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t41.set', 'Y||1..|2|F-;A2;N1>1;A3;N1>1;A4;N1>1;A6;N1>0;A2;F=;A2;C2;');
        Observer.Expect('t41.walk', 'F:Y:2:~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t42.open', 'F=><;C0;C0;');
        Observer.Expect('t42.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t42.set', 'Y||..1|1|F-;A1;N1>1;A2;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t42.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t43.open', 'F=><;C0;C0;');
        Observer.Expect('t43.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t43.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t43.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t44.open', 'F=><;C0;C0;');
        Observer.Expect('t44.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t44.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t44.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t45.open', 'F=><;C0;C0;');
        Observer.Expect('t45.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t45.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;A2;F=;A2;C2;');
        Observer.Expect('t45.walk', 'F:Y:2:~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t46.open', 'F=><;C0;C0;');
        Observer.Expect('t46.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t46.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t46.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Verify();
    end;

    [Test]
    procedure Text_WD_____Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't00.', 'Order', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't01.', 'order', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't02.', 'ORDER', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't03.', '''Order''', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't04.', '"Order"', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't05.', ' Order ', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't06.', ''' Order ''', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't07.', 'Mock Document', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't08.', 'mock document', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't09.', 'MOCK DOCUMENT', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't10.', '''Mock Document''', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't11.', '"Mock Document"', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't12.', ' Mock Document ', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't13.', 'Mock', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't14.', 'mock', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't15.', '''Mock''', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't16.', '"Mock"', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't17.', ' Mock ', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't18.', 'Blanket Order', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't19.', 'blanket order', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't20.', 'Order|Quote', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't21.', 'Order|', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't22.', '|Order', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't23.', 'Order||Quote', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't24.', '|', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't25.', ' | ', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't26.', '||', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't27.', 'Order | Quote', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't28.', 'order|quote', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't29.', '''Order''|''Quote''', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't30.', '<>Order', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't31.', 'Quote..Order', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't32.', '', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't33.', ' ', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't34.', '=Order', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't35.', '=Order|Quote', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't36.', 'Quote|=Order', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't37.', '>Order', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't38.', '>=Order', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't39.', '<Order', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't40.', '<=Order', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't41.', 'Order..', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't42.', '..Order', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't43.', '*', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't44.', 'O*', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't45.', 'Order&<>Quote', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'text', 't46.', '(Order)', 0);
        Log.Flush(Observer);
        Observer.Expect('t00.open', '');
        Observer.Expect('t00.set', 'Y||Order|2|');
        Observer.Expect('t00.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t01.open', '');
        Observer.Expect('t01.set', 'Y|||1|');
        Observer.Expect('t01.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t02.open', '');
        Observer.Expect('t02.set', 'Y|||1|');
        Observer.Expect('t02.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t03.open', '');
        Observer.Expect('t03.set', 'Y|||1|');
        Observer.Expect('t03.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t04.open', '');
        Observer.Expect('t04.set', 'Y|||1|');
        Observer.Expect('t04.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t05.open', '');
        Observer.Expect('t05.set', 'Y|||1|');
        Observer.Expect('t05.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t06.open', '');
        Observer.Expect('t06.set', 'Y|||1|');
        Observer.Expect('t06.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t07.open', '');
        Observer.Expect('t07.set', 'Y||Mock Document|3|');
        Observer.Expect('t07.walk', 'F:Y:3:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t08.open', '');
        Observer.Expect('t08.set', 'Y|||1|');
        Observer.Expect('t08.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t09.open', '');
        Observer.Expect('t09.set', 'Y|||1|');
        Observer.Expect('t09.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t10.open', '');
        Observer.Expect('t10.set', 'Y|||1|');
        Observer.Expect('t10.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t11.open', '');
        Observer.Expect('t11.set', 'Y|||1|');
        Observer.Expect('t11.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t12.open', '');
        Observer.Expect('t12.set', 'Y|||1|');
        Observer.Expect('t12.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t13.open', '');
        Observer.Expect('t13.set', 'Y|||1|');
        Observer.Expect('t13.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t14.open', '');
        Observer.Expect('t14.set', 'Y|||1|');
        Observer.Expect('t14.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t15.open', '');
        Observer.Expect('t15.set', 'Y|||1|');
        Observer.Expect('t15.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t16.open', '');
        Observer.Expect('t16.set', 'Y|||1|');
        Observer.Expect('t16.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t17.open', '');
        Observer.Expect('t17.set', 'Y|||1|');
        Observer.Expect('t17.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t18.open', '');
        Observer.Expect('t18.set', 'Y||Blanket Order|4|');
        Observer.Expect('t18.walk', 'F:Y:4:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t19.open', '');
        Observer.Expect('t19.set', 'Y|||1|');
        Observer.Expect('t19.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t20.open', '');
        Observer.Expect('t20.set', 'Y||Order|Quote|1|');
        Observer.Expect('t20.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t21.open', '');
        Observer.Expect('t21.set', 'Y||Order|2|');
        Observer.Expect('t21.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t22.open', '');
        Observer.Expect('t22.set', 'Y||Order|2|');
        Observer.Expect('t22.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t23.open', '');
        Observer.Expect('t23.set', 'Y||Order|Quote|1|');
        Observer.Expect('t23.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t24.open', '');
        Observer.Expect('t24.set', 'Y|||1|');
        Observer.Expect('t24.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t25.open', '');
        Observer.Expect('t25.set', 'Y|||1|');
        Observer.Expect('t25.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t26.open', '');
        Observer.Expect('t26.set', 'Y|||1|');
        Observer.Expect('t26.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t27.open', '');
        Observer.Expect('t27.set', 'Y|||1|');
        Observer.Expect('t27.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t28.open', '');
        Observer.Expect('t28.set', 'Y|||1|');
        Observer.Expect('t28.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t29.open', '');
        Observer.Expect('t29.set', 'Y|||1|');
        Observer.Expect('t29.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t30.open', '');
        Observer.Expect('t30.set', 'Y||<>1|1|');
        Observer.Expect('t30.walk', 'F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t31.open', '');
        Observer.Expect('t31.set', 'Y||0..1|1|');
        Observer.Expect('t31.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t32.open', '');
        Observer.Expect('t32.set', 'Y|||1|');
        Observer.Expect('t32.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t33.open', '');
        Observer.Expect('t33.set', 'Y|||1|');
        Observer.Expect('t33.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t34.open', '');
        Observer.Expect('t34.set', 'Y|||1|');
        Observer.Expect('t34.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t35.open', '');
        Observer.Expect('t35.set', 'Y||Quote|1|');
        Observer.Expect('t35.walk', 'F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t36.open', '');
        Observer.Expect('t36.set', 'Y||Quote|1|');
        Observer.Expect('t36.walk', 'F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t37.open', '');
        Observer.Expect('t37.set', 'Y||Mock Document|Blanket Order|3|');
        Observer.Expect('t37.walk', 'F:Y:3:~N:Y:4:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t38.open', '');
        Observer.Expect('t38.set', 'Y||Order|Mock Document|Blanket Order|2|');
        Observer.Expect('t38.walk', 'F:Y:2:~N:Y:3:~N:Y:4:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t39.open', '');
        Observer.Expect('t39.set', 'Y||Quote|1|');
        Observer.Expect('t39.walk', 'F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t40.open', '');
        Observer.Expect('t40.set', 'Y||Quote|Order|1|');
        Observer.Expect('t40.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t41.open', '');
        Observer.Expect('t41.set', 'Y||1..|2|');
        Observer.Expect('t41.walk', 'F:Y:2:~N:Y:3:~N:Y:4:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t42.open', '');
        Observer.Expect('t42.set', 'Y||..1|1|');
        Observer.Expect('t42.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t43.open', '');
        Observer.Expect('t43.set', 'Y|||1|');
        Observer.Expect('t43.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t44.open', '');
        Observer.Expect('t44.set', 'Y|||1|');
        Observer.Expect('t44.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t45.open', '');
        Observer.Expect('t45.set', 'Y||Order|2|');
        Observer.Expect('t45.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t46.open', '');
        Observer.Expect('t46.set', 'Y|||1|');
        Observer.Expect('t46.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Verify();
    end;

    [Test]
    procedure Text_WDf____Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't00.', 'Order', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't01.', 'order', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't02.', 'ORDER', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't03.', '''Order''', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't04.', '"Order"', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't05.', ' Order ', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't06.', ''' Order ''', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't07.', 'Mock Document', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't08.', 'mock document', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't09.', 'MOCK DOCUMENT', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't10.', '''Mock Document''', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't11.', '"Mock Document"', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't12.', ' Mock Document ', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't13.', 'Mock', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't14.', 'mock', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't15.', '''Mock''', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't16.', '"Mock"', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't17.', ' Mock ', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't18.', 'Blanket Order', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't19.', 'blanket order', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't20.', 'Order|Quote', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't21.', 'Order|', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't22.', '|Order', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't23.', 'Order||Quote', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't24.', '|', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't25.', ' | ', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't26.', '||', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't27.', 'Order | Quote', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't28.', 'order|quote', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't29.', '''Order''|''Quote''', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't30.', '<>Order', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't31.', 'Quote..Order', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't32.', '', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't33.', ' ', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't34.', '=Order', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't35.', '=Order|Quote', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't36.', 'Quote|=Order', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't37.', '>Order', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't38.', '>=Order', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't39.', '<Order', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't40.', '<=Order', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't41.', 'Order..', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't42.', '..Order', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't43.', '*', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't44.', 'O*', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't45.', 'Order&<>Quote', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'text', 't46.', '(Order)', 0);
        Log.Flush(Observer);
        Observer.Expect('t00.open', 'F=><;');
        Observer.Expect('t00.set', 'Y||Order|2|F-;');
        Observer.Expect('t00.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t01.open', 'F=><;');
        Observer.Expect('t01.set', 'Y|||1|F-;');
        Observer.Expect('t01.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t02.open', 'F=><;');
        Observer.Expect('t02.set', 'Y|||1|F-;');
        Observer.Expect('t02.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t03.open', 'F=><;');
        Observer.Expect('t03.set', 'Y|||1|F-;');
        Observer.Expect('t03.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t04.open', 'F=><;');
        Observer.Expect('t04.set', 'Y|||1|F-;');
        Observer.Expect('t04.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t05.open', 'F=><;');
        Observer.Expect('t05.set', 'Y|||1|F-;');
        Observer.Expect('t05.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t06.open', 'F=><;');
        Observer.Expect('t06.set', 'Y|||1|F-;');
        Observer.Expect('t06.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t07.open', 'F=><;');
        Observer.Expect('t07.set', 'Y||Mock Document|3|F-;');
        Observer.Expect('t07.walk', 'F:Y:3:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t08.open', 'F=><;');
        Observer.Expect('t08.set', 'Y|||1|F-;');
        Observer.Expect('t08.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t09.open', 'F=><;');
        Observer.Expect('t09.set', 'Y|||1|F-;');
        Observer.Expect('t09.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t10.open', 'F=><;');
        Observer.Expect('t10.set', 'Y|||1|F-;');
        Observer.Expect('t10.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t11.open', 'F=><;');
        Observer.Expect('t11.set', 'Y|||1|F-;');
        Observer.Expect('t11.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t12.open', 'F=><;');
        Observer.Expect('t12.set', 'Y|||1|F-;');
        Observer.Expect('t12.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t13.open', 'F=><;');
        Observer.Expect('t13.set', 'Y|||1|F-;');
        Observer.Expect('t13.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t14.open', 'F=><;');
        Observer.Expect('t14.set', 'Y|||1|F-;');
        Observer.Expect('t14.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t15.open', 'F=><;');
        Observer.Expect('t15.set', 'Y|||1|F-;');
        Observer.Expect('t15.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t16.open', 'F=><;');
        Observer.Expect('t16.set', 'Y|||1|F-;');
        Observer.Expect('t16.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t17.open', 'F=><;');
        Observer.Expect('t17.set', 'Y|||1|F-;');
        Observer.Expect('t17.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t18.open', 'F=><;');
        Observer.Expect('t18.set', 'Y||Blanket Order|4|F-;');
        Observer.Expect('t18.walk', 'F:Y:4:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t19.open', 'F=><;');
        Observer.Expect('t19.set', 'Y|||1|F-;');
        Observer.Expect('t19.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t20.open', 'F=><;');
        Observer.Expect('t20.set', 'Y||Order|Quote|1|F-;');
        Observer.Expect('t20.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t21.open', 'F=><;');
        Observer.Expect('t21.set', 'Y||Order|2|F-;');
        Observer.Expect('t21.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t22.open', 'F=><;');
        Observer.Expect('t22.set', 'Y||Order|2|F-;');
        Observer.Expect('t22.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t23.open', 'F=><;');
        Observer.Expect('t23.set', 'Y||Order|Quote|1|F-;');
        Observer.Expect('t23.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t24.open', 'F=><;');
        Observer.Expect('t24.set', 'Y|||1|F-;');
        Observer.Expect('t24.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t25.open', 'F=><;');
        Observer.Expect('t25.set', 'Y|||1|F-;');
        Observer.Expect('t25.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t26.open', 'F=><;');
        Observer.Expect('t26.set', 'Y|||1|F-;');
        Observer.Expect('t26.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t27.open', 'F=><;');
        Observer.Expect('t27.set', 'Y|||1|F-;');
        Observer.Expect('t27.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t28.open', 'F=><;');
        Observer.Expect('t28.set', 'Y|||1|F-;');
        Observer.Expect('t28.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t29.open', 'F=><;');
        Observer.Expect('t29.set', 'Y|||1|F-;');
        Observer.Expect('t29.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t30.open', 'F=><;');
        Observer.Expect('t30.set', 'Y||<>1|1|F-;');
        Observer.Expect('t30.walk', 'F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t31.open', 'F=><;');
        Observer.Expect('t31.set', 'Y||0..1|1|F-;');
        Observer.Expect('t31.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t32.open', 'F=><;');
        Observer.Expect('t32.set', 'Y|||1|F-;');
        Observer.Expect('t32.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t33.open', 'F=><;');
        Observer.Expect('t33.set', 'Y|||1|F-;');
        Observer.Expect('t33.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t34.open', 'F=><;');
        Observer.Expect('t34.set', 'Y|||1|F-;');
        Observer.Expect('t34.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t35.open', 'F=><;');
        Observer.Expect('t35.set', 'Y||Quote|1|F-;');
        Observer.Expect('t35.walk', 'F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t36.open', 'F=><;');
        Observer.Expect('t36.set', 'Y||Quote|1|F-;');
        Observer.Expect('t36.walk', 'F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t37.open', 'F=><;');
        Observer.Expect('t37.set', 'Y||Mock Document|Blanket Order|3|F-;');
        Observer.Expect('t37.walk', 'F:Y:3:~N:Y:4:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t38.open', 'F=><;');
        Observer.Expect('t38.set', 'Y||Order|Mock Document|Blanket Order|2|F-;');
        Observer.Expect('t38.walk', 'F:Y:2:~N:Y:3:~N:Y:4:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t39.open', 'F=><;');
        Observer.Expect('t39.set', 'Y||Quote|1|F-;');
        Observer.Expect('t39.walk', 'F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t40.open', 'F=><;');
        Observer.Expect('t40.set', 'Y||Quote|Order|1|F-;');
        Observer.Expect('t40.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t41.open', 'F=><;');
        Observer.Expect('t41.set', 'Y||1..|2|F-;');
        Observer.Expect('t41.walk', 'F:Y:2:~N:Y:3:~N:Y:4:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t42.open', 'F=><;');
        Observer.Expect('t42.set', 'Y||..1|1|F-;');
        Observer.Expect('t42.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t43.open', 'F=><;');
        Observer.Expect('t43.set', 'Y|||1|F-;');
        Observer.Expect('t43.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t44.open', 'F=><;');
        Observer.Expect('t44.set', 'Y|||1|F-;');
        Observer.Expect('t44.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t45.open', 'F=><;');
        Observer.Expect('t45.set', 'Y||Order|2|F-;');
        Observer.Expect('t45.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t46.open', 'F=><;');
        Observer.Expect('t46.set', 'Y|||1|F-;');
        Observer.Expect('t46.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Verify();
    end;

    [Test]
    procedure Text_WDf____View()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't00.', 'Order', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't01.', 'order', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't02.', 'ORDER', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't03.', '''Order''', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't04.', '"Order"', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't05.', ' Order ', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't06.', ''' Order ''', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't07.', 'Mock Document', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't08.', 'mock document', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't09.', 'MOCK DOCUMENT', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't10.', '''Mock Document''', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't11.', '"Mock Document"', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't12.', ' Mock Document ', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't13.', 'Mock', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't14.', 'mock', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't15.', '''Mock''', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't16.', '"Mock"', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't17.', ' Mock ', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't18.', 'Blanket Order', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't19.', 'blanket order', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't20.', 'Order|Quote', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't21.', 'Order|', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't22.', '|Order', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't23.', 'Order||Quote', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't24.', '|', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't25.', ' | ', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't26.', '||', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't27.', 'Order | Quote', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't28.', 'order|quote', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't29.', '''Order''|''Quote''', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't30.', '<>Order', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't31.', 'Quote..Order', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't32.', '', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't33.', ' ', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't34.', '=Order', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't35.', '=Order|Quote', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't36.', 'Quote|=Order', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't37.', '>Order', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't38.', '>=Order', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't39.', '<Order', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't40.', '<=Order', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't41.', 'Order..', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't42.', '..Order', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't43.', '*', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't44.', 'O*', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't45.', 'Order&<>Quote', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'text', 't46.', '(Order)', 0);
        Log.Flush(Observer);
        Observer.Expect('t00.open', 'F=><;');
        Observer.Expect('t00.set', 'Y||Order|2|F-;');
        Observer.Expect('t00.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t01.open', 'F=><;');
        Observer.Expect('t01.set', 'Y|||1|F-;');
        Observer.Expect('t01.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t02.open', 'F=><;');
        Observer.Expect('t02.set', 'Y|||1|F-;');
        Observer.Expect('t02.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t03.open', 'F=><;');
        Observer.Expect('t03.set', 'Y|||1|F-;');
        Observer.Expect('t03.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t04.open', 'F=><;');
        Observer.Expect('t04.set', 'Y|||1|F-;');
        Observer.Expect('t04.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t05.open', 'F=><;');
        Observer.Expect('t05.set', 'Y|||1|F-;');
        Observer.Expect('t05.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t06.open', 'F=><;');
        Observer.Expect('t06.set', 'Y|||1|F-;');
        Observer.Expect('t06.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t07.open', 'F=><;');
        Observer.Expect('t07.set', 'Y||Mock Document|3|F-;');
        Observer.Expect('t07.walk', 'F:Y:3:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t08.open', 'F=><;');
        Observer.Expect('t08.set', 'Y|||1|F-;');
        Observer.Expect('t08.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t09.open', 'F=><;');
        Observer.Expect('t09.set', 'Y|||1|F-;');
        Observer.Expect('t09.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t10.open', 'F=><;');
        Observer.Expect('t10.set', 'Y|||1|F-;');
        Observer.Expect('t10.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t11.open', 'F=><;');
        Observer.Expect('t11.set', 'Y|||1|F-;');
        Observer.Expect('t11.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t12.open', 'F=><;');
        Observer.Expect('t12.set', 'Y|||1|F-;');
        Observer.Expect('t12.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t13.open', 'F=><;');
        Observer.Expect('t13.set', 'Y|||1|F-;');
        Observer.Expect('t13.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t14.open', 'F=><;');
        Observer.Expect('t14.set', 'Y|||1|F-;');
        Observer.Expect('t14.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t15.open', 'F=><;');
        Observer.Expect('t15.set', 'Y|||1|F-;');
        Observer.Expect('t15.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t16.open', 'F=><;');
        Observer.Expect('t16.set', 'Y|||1|F-;');
        Observer.Expect('t16.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t17.open', 'F=><;');
        Observer.Expect('t17.set', 'Y|||1|F-;');
        Observer.Expect('t17.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t18.open', 'F=><;');
        Observer.Expect('t18.set', 'Y||Blanket Order|4|F-;');
        Observer.Expect('t18.walk', 'F:Y:4:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t19.open', 'F=><;');
        Observer.Expect('t19.set', 'Y|||1|F-;');
        Observer.Expect('t19.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t20.open', 'F=><;');
        Observer.Expect('t20.set', 'Y||Order|Quote|1|F-;');
        Observer.Expect('t20.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t21.open', 'F=><;');
        Observer.Expect('t21.set', 'Y||Order|2|F-;');
        Observer.Expect('t21.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t22.open', 'F=><;');
        Observer.Expect('t22.set', 'Y||Order|2|F-;');
        Observer.Expect('t22.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t23.open', 'F=><;');
        Observer.Expect('t23.set', 'Y||Order|Quote|1|F-;');
        Observer.Expect('t23.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t24.open', 'F=><;');
        Observer.Expect('t24.set', 'Y|||1|F-;');
        Observer.Expect('t24.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t25.open', 'F=><;');
        Observer.Expect('t25.set', 'Y|||1|F-;');
        Observer.Expect('t25.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t26.open', 'F=><;');
        Observer.Expect('t26.set', 'Y|||1|F-;');
        Observer.Expect('t26.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t27.open', 'F=><;');
        Observer.Expect('t27.set', 'Y|||1|F-;');
        Observer.Expect('t27.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t28.open', 'F=><;');
        Observer.Expect('t28.set', 'Y|||1|F-;');
        Observer.Expect('t28.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t29.open', 'F=><;');
        Observer.Expect('t29.set', 'Y|||1|F-;');
        Observer.Expect('t29.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t30.open', 'F=><;');
        Observer.Expect('t30.set', 'Y||<>1|1|F-;');
        Observer.Expect('t30.walk', 'F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t31.open', 'F=><;');
        Observer.Expect('t31.set', 'Y||0..1|1|F-;');
        Observer.Expect('t31.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t32.open', 'F=><;');
        Observer.Expect('t32.set', 'Y|||1|F-;');
        Observer.Expect('t32.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t33.open', 'F=><;');
        Observer.Expect('t33.set', 'Y|||1|F-;');
        Observer.Expect('t33.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t34.open', 'F=><;');
        Observer.Expect('t34.set', 'Y|||1|F-;');
        Observer.Expect('t34.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t35.open', 'F=><;');
        Observer.Expect('t35.set', 'Y||Quote|1|F-;');
        Observer.Expect('t35.walk', 'F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t36.open', 'F=><;');
        Observer.Expect('t36.set', 'Y||Quote|1|F-;');
        Observer.Expect('t36.walk', 'F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t37.open', 'F=><;');
        Observer.Expect('t37.set', 'Y||Mock Document|Blanket Order|3|F-;');
        Observer.Expect('t37.walk', 'F:Y:3:~N:Y:4:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t38.open', 'F=><;');
        Observer.Expect('t38.set', 'Y||Order|Mock Document|Blanket Order|2|F-;');
        Observer.Expect('t38.walk', 'F:Y:2:~N:Y:3:~N:Y:4:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t39.open', 'F=><;');
        Observer.Expect('t39.set', 'Y||Quote|1|F-;');
        Observer.Expect('t39.walk', 'F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t40.open', 'F=><;');
        Observer.Expect('t40.set', 'Y||Quote|Order|1|F-;');
        Observer.Expect('t40.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t41.open', 'F=><;');
        Observer.Expect('t41.set', 'Y||1..|2|F-;');
        Observer.Expect('t41.walk', 'F:Y:2:~N:Y:3:~N:Y:4:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t42.open', 'F=><;');
        Observer.Expect('t42.set', 'Y||..1|1|F-;');
        Observer.Expect('t42.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t43.open', 'F=><;');
        Observer.Expect('t43.set', 'Y|||1|F-;');
        Observer.Expect('t43.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t44.open', 'F=><;');
        Observer.Expect('t44.set', 'Y|||1|F-;');
        Observer.Expect('t44.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t45.open', 'F=><;');
        Observer.Expect('t45.set', 'Y||Order|2|F-;');
        Observer.Expect('t45.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t46.open', 'F=><;');
        Observer.Expect('t46.set', 'Y|||1|F-;');
        Observer.Expect('t46.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Verify();
    end;

    [Test]
    procedure Text_WDfnac_Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't00.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't01.', 'order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't02.', 'ORDER', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't03.', '''Order''', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't04.', '"Order"', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't05.', ' Order ', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't06.', ''' Order ''', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't07.', 'Mock Document', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't08.', 'mock document', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't09.', 'MOCK DOCUMENT', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't10.', '''Mock Document''', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't11.', '"Mock Document"', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't12.', ' Mock Document ', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't13.', 'Mock', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't14.', 'mock', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't15.', '''Mock''', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't16.', '"Mock"', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't17.', ' Mock ', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't18.', 'Blanket Order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't19.', 'blanket order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't20.', 'Order|Quote', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't21.', 'Order|', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't22.', '|Order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't23.', 'Order||Quote', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't24.', '|', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't25.', ' | ', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't26.', '||', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't27.', 'Order | Quote', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't28.', 'order|quote', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't29.', '''Order''|''Quote''', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't30.', '<>Order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't31.', 'Quote..Order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't32.', '', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't33.', ' ', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't34.', '=Order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't35.', '=Order|Quote', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't36.', 'Quote|=Order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't37.', '>Order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't38.', '>=Order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't39.', '<Order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't40.', '<=Order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't41.', 'Order..', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't42.', '..Order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't43.', '*', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't44.', 'O*', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't45.', 'Order&<>Quote', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'text', 't46.', '(Order)', 0);
        Log.Flush(Observer);
        Observer.Expect('t00.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t00.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;A2;F=;A2;C2;');
        Observer.Expect('t00.walk', 'F:Y:2:~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t01.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t01.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t01.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t02.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t02.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t02.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t03.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t03.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t03.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t04.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t04.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t04.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t05.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t05.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t05.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t06.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t06.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t06.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t07.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t07.set', 'Y||Mock Document|3|F-;A3;N1>0;F=;A3;C3;');
        Observer.Expect('t07.walk', 'F:Y:3:~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t08.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t08.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t08.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t09.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t09.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t09.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t10.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t10.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t10.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t11.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t11.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t11.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t12.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t12.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t12.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t13.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t13.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t13.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t14.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t14.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t14.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t15.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t15.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t15.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t16.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t16.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t16.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t17.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t17.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t17.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t18.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t18.set', 'Y||Blanket Order|4|F-;A4;N1>0;F=;A4;C4;');
        Observer.Expect('t18.walk', 'F:Y:4:~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t19.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t19.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t19.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t20.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t20.set', 'Y||Order|Quote|1|F-;A1;N1>1;A2;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t20.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t21.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t21.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;A2;F=;A2;C2;');
        Observer.Expect('t21.walk', 'F:Y:2:~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t22.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t22.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;A2;F=;A2;C2;');
        Observer.Expect('t22.walk', 'F:Y:2:~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t23.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t23.set', 'Y||Order|Quote|1|F-;A1;N1>1;A2;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t23.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t24.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t24.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t24.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t25.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t25.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t25.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t26.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t26.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t26.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t27.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t27.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t27.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t28.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t28.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t28.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t29.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t29.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t29.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t30.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t30.set', 'Y||<>1|1|F-;A1;N1>1;A3;N1>1;A4;N1>1;A5;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t30.walk', 'F:Y:1:~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t31.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t31.set', 'Y||0..1|1|F-;A1;N1>1;A2;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t31.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t32.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t32.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t32.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t33.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t33.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t33.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t34.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t34.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t34.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t35.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t35.set', 'Y||Quote|1|F-;A1;N1>1;A5;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t35.walk', 'F:Y:1:~N:Y:5:A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t36.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t36.set', 'Y||Quote|1|F-;A1;N1>1;A5;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t36.walk', 'F:Y:1:~N:Y:5:A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t37.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t37.set', 'Y||Mock Document|Blanket Order|3|F-;A3;N1>1;A4;N1>0;A3;F=;A3;C3;');
        Observer.Expect('t37.walk', 'F:Y:3:~N:Y:4:A4;F=;A4;C4;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t38.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t38.set', 'Y||Order|Mock Document|Blanket Order|2|F-;A2;N1>1;A3;N1>1;A4;N1>1;A6;N1>0;A2;F=;A2;C2;');
        Observer.Expect('t38.walk', 'F:Y:2:~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t39.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t39.set', 'Y||Quote|1|F-;A1;N1>1;A5;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t39.walk', 'F:Y:1:~N:Y:5:A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t40.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t40.set', 'Y||Quote|Order|1|F-;A1;N1>1;A2;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t40.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t41.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t41.set', 'Y||1..|2|F-;A2;N1>1;A3;N1>1;A4;N1>1;A6;N1>0;A2;F=;A2;C2;');
        Observer.Expect('t41.walk', 'F:Y:2:~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t42.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t42.set', 'Y||..1|1|F-;A1;N1>1;A2;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t42.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t43.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t43.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t43.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t44.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t44.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t44.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('t45.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t45.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;A2;F=;A2;C2;');
        Observer.Expect('t45.walk', 'F:Y:2:~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t46.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('t46.set', 'Y|||1|F-;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;F=;A1;C1;');
        Observer.Expect('t46.walk', 'F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Verify();
    end;

    [Test]
    procedure Text_LT_____Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't00.', 'Order', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't01.', 'order', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't02.', 'ORDER', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't03.', '''Order''', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't04.', '"Order"', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't05.', ' Order ', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't06.', ''' Order ''', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't07.', 'Mock Document', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't08.', 'mock document', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't09.', 'MOCK DOCUMENT', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't10.', '''Mock Document''', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't11.', '"Mock Document"', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't12.', ' Mock Document ', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't13.', 'Mock', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't14.', 'mock', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't15.', '''Mock''', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't16.', '"Mock"', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't17.', ' Mock ', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't18.', 'Blanket Order', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't19.', 'blanket order', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't20.', 'Order|Quote', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't21.', 'Order|', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't22.', '|Order', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't23.', 'Order||Quote', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't24.', '|', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't25.', ' | ', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't26.', '||', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't27.', 'Order | Quote', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't28.', 'order|quote', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't29.', '''Order''|''Quote''', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't30.', '<>Order', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't31.', 'Quote..Order', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't32.', '', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't33.', ' ', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't34.', '=Order', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't35.', '=Order|Quote', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't36.', 'Quote|=Order', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't37.', '>Order', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't38.', '>=Order', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't39.', '<Order', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't40.', '<=Order', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't41.', 'Order..', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't42.', '..Order', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't43.', '*', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't44.', 'O*', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't45.', 'Order&<>Quote', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'text', 't46.', '(Order)', 0);
        Log.Flush(Observer);
        Observer.Expect('t00.open', '');
        Observer.Expect('t00.fill', '');
        Observer.Expect('t00.set', 'Y||Order|2|');
        Observer.Expect('t00.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t01.open', '');
        Observer.Expect('t01.fill', '');
        Observer.Expect('t01.set', 'Y|||1|');
        Observer.Expect('t01.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t02.open', '');
        Observer.Expect('t02.fill', '');
        Observer.Expect('t02.set', 'Y|||1|');
        Observer.Expect('t02.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t03.open', '');
        Observer.Expect('t03.fill', '');
        Observer.Expect('t03.set', 'Y|||1|');
        Observer.Expect('t03.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t04.open', '');
        Observer.Expect('t04.fill', '');
        Observer.Expect('t04.set', 'Y|||1|');
        Observer.Expect('t04.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t05.open', '');
        Observer.Expect('t05.fill', '');
        Observer.Expect('t05.set', 'Y|||1|');
        Observer.Expect('t05.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t06.open', '');
        Observer.Expect('t06.fill', '');
        Observer.Expect('t06.set', 'Y|||1|');
        Observer.Expect('t06.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t07.open', '');
        Observer.Expect('t07.fill', '');
        Observer.Expect('t07.set', 'Y||Mock Document|3|');
        Observer.Expect('t07.walk', 'F:Y:3:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t08.open', '');
        Observer.Expect('t08.fill', '');
        Observer.Expect('t08.set', 'Y|||1|');
        Observer.Expect('t08.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t09.open', '');
        Observer.Expect('t09.fill', '');
        Observer.Expect('t09.set', 'Y|||1|');
        Observer.Expect('t09.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t10.open', '');
        Observer.Expect('t10.fill', '');
        Observer.Expect('t10.set', 'Y|||1|');
        Observer.Expect('t10.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t11.open', '');
        Observer.Expect('t11.fill', '');
        Observer.Expect('t11.set', 'Y|||1|');
        Observer.Expect('t11.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t12.open', '');
        Observer.Expect('t12.fill', '');
        Observer.Expect('t12.set', 'Y|||1|');
        Observer.Expect('t12.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t13.open', '');
        Observer.Expect('t13.fill', '');
        Observer.Expect('t13.set', 'Y|||1|');
        Observer.Expect('t13.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t14.open', '');
        Observer.Expect('t14.fill', '');
        Observer.Expect('t14.set', 'Y|||1|');
        Observer.Expect('t14.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t15.open', '');
        Observer.Expect('t15.fill', '');
        Observer.Expect('t15.set', 'Y|||1|');
        Observer.Expect('t15.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t16.open', '');
        Observer.Expect('t16.fill', '');
        Observer.Expect('t16.set', 'Y|||1|');
        Observer.Expect('t16.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t17.open', '');
        Observer.Expect('t17.fill', '');
        Observer.Expect('t17.set', 'Y|||1|');
        Observer.Expect('t17.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t18.open', '');
        Observer.Expect('t18.fill', '');
        Observer.Expect('t18.set', 'Y||Blanket Order|4|');
        Observer.Expect('t18.walk', 'F:Y:4:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t19.open', '');
        Observer.Expect('t19.fill', '');
        Observer.Expect('t19.set', 'Y|||1|');
        Observer.Expect('t19.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t20.open', '');
        Observer.Expect('t20.fill', '');
        Observer.Expect('t20.set', 'Y||Order|Quote|1|');
        Observer.Expect('t20.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t21.open', '');
        Observer.Expect('t21.fill', '');
        Observer.Expect('t21.set', 'Y||Order|2|');
        Observer.Expect('t21.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t22.open', '');
        Observer.Expect('t22.fill', '');
        Observer.Expect('t22.set', 'Y||Order|2|');
        Observer.Expect('t22.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t23.open', '');
        Observer.Expect('t23.fill', '');
        Observer.Expect('t23.set', 'Y||Order|Quote|1|');
        Observer.Expect('t23.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t24.open', '');
        Observer.Expect('t24.fill', '');
        Observer.Expect('t24.set', 'Y|||1|');
        Observer.Expect('t24.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t25.open', '');
        Observer.Expect('t25.fill', '');
        Observer.Expect('t25.set', 'Y|||1|');
        Observer.Expect('t25.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t26.open', '');
        Observer.Expect('t26.fill', '');
        Observer.Expect('t26.set', 'Y|||1|');
        Observer.Expect('t26.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t27.open', '');
        Observer.Expect('t27.fill', '');
        Observer.Expect('t27.set', 'Y|||1|');
        Observer.Expect('t27.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t28.open', '');
        Observer.Expect('t28.fill', '');
        Observer.Expect('t28.set', 'Y|||1|');
        Observer.Expect('t28.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t29.open', '');
        Observer.Expect('t29.fill', '');
        Observer.Expect('t29.set', 'Y|||1|');
        Observer.Expect('t29.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t30.open', '');
        Observer.Expect('t30.fill', '');
        Observer.Expect('t30.set', 'Y||<>1|1|');
        Observer.Expect('t30.walk', 'F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t31.open', '');
        Observer.Expect('t31.fill', '');
        Observer.Expect('t31.set', 'Y||0..1|1|');
        Observer.Expect('t31.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t32.open', '');
        Observer.Expect('t32.fill', '');
        Observer.Expect('t32.set', 'Y|||1|');
        Observer.Expect('t32.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t33.open', '');
        Observer.Expect('t33.fill', '');
        Observer.Expect('t33.set', 'Y|||1|');
        Observer.Expect('t33.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t34.open', '');
        Observer.Expect('t34.fill', '');
        Observer.Expect('t34.set', 'Y|||1|');
        Observer.Expect('t34.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t35.open', '');
        Observer.Expect('t35.fill', '');
        Observer.Expect('t35.set', 'Y||Quote|1|');
        Observer.Expect('t35.walk', 'F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t36.open', '');
        Observer.Expect('t36.fill', '');
        Observer.Expect('t36.set', 'Y||Quote|1|');
        Observer.Expect('t36.walk', 'F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t37.open', '');
        Observer.Expect('t37.fill', '');
        Observer.Expect('t37.set', 'Y||Mock Document|Blanket Order|3|');
        Observer.Expect('t37.walk', 'F:Y:3:~N:Y:4:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t38.open', '');
        Observer.Expect('t38.fill', '');
        Observer.Expect('t38.set', 'Y||Order|Mock Document|Blanket Order|2|');
        Observer.Expect('t38.walk', 'F:Y:2:~N:Y:3:~N:Y:4:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t39.open', '');
        Observer.Expect('t39.fill', '');
        Observer.Expect('t39.set', 'Y||Quote|1|');
        Observer.Expect('t39.walk', 'F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t40.open', '');
        Observer.Expect('t40.fill', '');
        Observer.Expect('t40.set', 'Y||Quote|Order|1|');
        Observer.Expect('t40.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t41.open', '');
        Observer.Expect('t41.fill', '');
        Observer.Expect('t41.set', 'Y||1..|2|');
        Observer.Expect('t41.walk', 'F:Y:2:~N:Y:3:~N:Y:4:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t42.open', '');
        Observer.Expect('t42.fill', '');
        Observer.Expect('t42.set', 'Y||..1|1|');
        Observer.Expect('t42.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t43.open', '');
        Observer.Expect('t43.fill', '');
        Observer.Expect('t43.set', 'Y|||1|');
        Observer.Expect('t43.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t44.open', '');
        Observer.Expect('t44.fill', '');
        Observer.Expect('t44.set', 'Y|||1|');
        Observer.Expect('t44.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t45.open', '');
        Observer.Expect('t45.fill', '');
        Observer.Expect('t45.set', 'Y||Order|2|');
        Observer.Expect('t45.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t46.open', '');
        Observer.Expect('t46.fill', '');
        Observer.Expect('t46.set', 'Y|||1|');
        Observer.Expect('t46.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Verify();
    end;

    [Test]
    procedure Text_LTf____Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't00.', 'Order', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't01.', 'order', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't02.', 'ORDER', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't03.', '''Order''', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't04.', '"Order"', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't05.', ' Order ', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't06.', ''' Order ''', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't07.', 'Mock Document', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't08.', 'mock document', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't09.', 'MOCK DOCUMENT', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't10.', '''Mock Document''', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't11.', '"Mock Document"', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't12.', ' Mock Document ', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't13.', 'Mock', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't14.', 'mock', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't15.', '''Mock''', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't16.', '"Mock"', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't17.', ' Mock ', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't18.', 'Blanket Order', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't19.', 'blanket order', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't20.', 'Order|Quote', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't21.', 'Order|', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't22.', '|Order', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't23.', 'Order||Quote', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't24.', '|', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't25.', ' | ', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't26.', '||', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't27.', 'Order | Quote', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't28.', 'order|quote', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't29.', '''Order''|''Quote''', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't30.', '<>Order', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't31.', 'Quote..Order', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't32.', '', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't33.', ' ', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't34.', '=Order', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't35.', '=Order|Quote', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't36.', 'Quote|=Order', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't37.', '>Order', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't38.', '>=Order', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't39.', '<Order', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't40.', '<=Order', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't41.', 'Order..', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't42.', '..Order', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't43.', '*', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't44.', 'O*', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't45.', 'Order&<>Quote', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'text', 't46.', '(Order)', 0);
        Log.Flush(Observer);
        Observer.Expect('t00.open', 'F=><;');
        Observer.Expect('t00.fill', 'F=>;');
        Observer.Expect('t00.set', 'Y||Order|2|F-;');
        Observer.Expect('t00.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t01.open', 'F=><;');
        Observer.Expect('t01.fill', 'F=>;');
        Observer.Expect('t01.set', 'Y|||1|F-;');
        Observer.Expect('t01.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t02.open', 'F=><;');
        Observer.Expect('t02.fill', 'F=>;');
        Observer.Expect('t02.set', 'Y|||1|F-;');
        Observer.Expect('t02.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t03.open', 'F=><;');
        Observer.Expect('t03.fill', 'F=>;');
        Observer.Expect('t03.set', 'Y|||1|F-;');
        Observer.Expect('t03.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t04.open', 'F=><;');
        Observer.Expect('t04.fill', 'F=>;');
        Observer.Expect('t04.set', 'Y|||1|F-;');
        Observer.Expect('t04.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t05.open', 'F=><;');
        Observer.Expect('t05.fill', 'F=>;');
        Observer.Expect('t05.set', 'Y|||1|F-;');
        Observer.Expect('t05.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t06.open', 'F=><;');
        Observer.Expect('t06.fill', 'F=>;');
        Observer.Expect('t06.set', 'Y|||1|F-;');
        Observer.Expect('t06.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t07.open', 'F=><;');
        Observer.Expect('t07.fill', 'F=>;');
        Observer.Expect('t07.set', 'Y||Mock Document|3|F-;');
        Observer.Expect('t07.walk', 'F:Y:3:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t08.open', 'F=><;');
        Observer.Expect('t08.fill', 'F=>;');
        Observer.Expect('t08.set', 'Y|||1|F-;');
        Observer.Expect('t08.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t09.open', 'F=><;');
        Observer.Expect('t09.fill', 'F=>;');
        Observer.Expect('t09.set', 'Y|||1|F-;');
        Observer.Expect('t09.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t10.open', 'F=><;');
        Observer.Expect('t10.fill', 'F=>;');
        Observer.Expect('t10.set', 'Y|||1|F-;');
        Observer.Expect('t10.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t11.open', 'F=><;');
        Observer.Expect('t11.fill', 'F=>;');
        Observer.Expect('t11.set', 'Y|||1|F-;');
        Observer.Expect('t11.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t12.open', 'F=><;');
        Observer.Expect('t12.fill', 'F=>;');
        Observer.Expect('t12.set', 'Y|||1|F-;');
        Observer.Expect('t12.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t13.open', 'F=><;');
        Observer.Expect('t13.fill', 'F=>;');
        Observer.Expect('t13.set', 'Y|||1|F-;');
        Observer.Expect('t13.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t14.open', 'F=><;');
        Observer.Expect('t14.fill', 'F=>;');
        Observer.Expect('t14.set', 'Y|||1|F-;');
        Observer.Expect('t14.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t15.open', 'F=><;');
        Observer.Expect('t15.fill', 'F=>;');
        Observer.Expect('t15.set', 'Y|||1|F-;');
        Observer.Expect('t15.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t16.open', 'F=><;');
        Observer.Expect('t16.fill', 'F=>;');
        Observer.Expect('t16.set', 'Y|||1|F-;');
        Observer.Expect('t16.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t17.open', 'F=><;');
        Observer.Expect('t17.fill', 'F=>;');
        Observer.Expect('t17.set', 'Y|||1|F-;');
        Observer.Expect('t17.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t18.open', 'F=><;');
        Observer.Expect('t18.fill', 'F=>;');
        Observer.Expect('t18.set', 'Y||Blanket Order|4|F-;');
        Observer.Expect('t18.walk', 'F:Y:4:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t19.open', 'F=><;');
        Observer.Expect('t19.fill', 'F=>;');
        Observer.Expect('t19.set', 'Y|||1|F-;');
        Observer.Expect('t19.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t20.open', 'F=><;');
        Observer.Expect('t20.fill', 'F=>;');
        Observer.Expect('t20.set', 'Y||Order|Quote|1|F-;');
        Observer.Expect('t20.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t21.open', 'F=><;');
        Observer.Expect('t21.fill', 'F=>;');
        Observer.Expect('t21.set', 'Y||Order|2|F-;');
        Observer.Expect('t21.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t22.open', 'F=><;');
        Observer.Expect('t22.fill', 'F=>;');
        Observer.Expect('t22.set', 'Y||Order|2|F-;');
        Observer.Expect('t22.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t23.open', 'F=><;');
        Observer.Expect('t23.fill', 'F=>;');
        Observer.Expect('t23.set', 'Y||Order|Quote|1|F-;');
        Observer.Expect('t23.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t24.open', 'F=><;');
        Observer.Expect('t24.fill', 'F=>;');
        Observer.Expect('t24.set', 'Y|||1|F-;');
        Observer.Expect('t24.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t25.open', 'F=><;');
        Observer.Expect('t25.fill', 'F=>;');
        Observer.Expect('t25.set', 'Y|||1|F-;');
        Observer.Expect('t25.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t26.open', 'F=><;');
        Observer.Expect('t26.fill', 'F=>;');
        Observer.Expect('t26.set', 'Y|||1|F-;');
        Observer.Expect('t26.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t27.open', 'F=><;');
        Observer.Expect('t27.fill', 'F=>;');
        Observer.Expect('t27.set', 'Y|||1|F-;');
        Observer.Expect('t27.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t28.open', 'F=><;');
        Observer.Expect('t28.fill', 'F=>;');
        Observer.Expect('t28.set', 'Y|||1|F-;');
        Observer.Expect('t28.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t29.open', 'F=><;');
        Observer.Expect('t29.fill', 'F=>;');
        Observer.Expect('t29.set', 'Y|||1|F-;');
        Observer.Expect('t29.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t30.open', 'F=><;');
        Observer.Expect('t30.fill', 'F=>;');
        Observer.Expect('t30.set', 'Y||<>1|1|F-;');
        Observer.Expect('t30.walk', 'F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t31.open', 'F=><;');
        Observer.Expect('t31.fill', 'F=>;');
        Observer.Expect('t31.set', 'Y||0..1|1|F-;');
        Observer.Expect('t31.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t32.open', 'F=><;');
        Observer.Expect('t32.fill', 'F=>;');
        Observer.Expect('t32.set', 'Y|||1|F-;');
        Observer.Expect('t32.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t33.open', 'F=><;');
        Observer.Expect('t33.fill', 'F=>;');
        Observer.Expect('t33.set', 'Y|||1|F-;');
        Observer.Expect('t33.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t34.open', 'F=><;');
        Observer.Expect('t34.fill', 'F=>;');
        Observer.Expect('t34.set', 'Y|||1|F-;');
        Observer.Expect('t34.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t35.open', 'F=><;');
        Observer.Expect('t35.fill', 'F=>;');
        Observer.Expect('t35.set', 'Y||Quote|1|F-;');
        Observer.Expect('t35.walk', 'F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t36.open', 'F=><;');
        Observer.Expect('t36.fill', 'F=>;');
        Observer.Expect('t36.set', 'Y||Quote|1|F-;');
        Observer.Expect('t36.walk', 'F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t37.open', 'F=><;');
        Observer.Expect('t37.fill', 'F=>;');
        Observer.Expect('t37.set', 'Y||Mock Document|Blanket Order|3|F-;');
        Observer.Expect('t37.walk', 'F:Y:3:~N:Y:4:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t38.open', 'F=><;');
        Observer.Expect('t38.fill', 'F=>;');
        Observer.Expect('t38.set', 'Y||Order|Mock Document|Blanket Order|2|F-;');
        Observer.Expect('t38.walk', 'F:Y:2:~N:Y:3:~N:Y:4:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t39.open', 'F=><;');
        Observer.Expect('t39.fill', 'F=>;');
        Observer.Expect('t39.set', 'Y||Quote|1|F-;');
        Observer.Expect('t39.walk', 'F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t40.open', 'F=><;');
        Observer.Expect('t40.fill', 'F=>;');
        Observer.Expect('t40.set', 'Y||Quote|Order|1|F-;');
        Observer.Expect('t40.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t41.open', 'F=><;');
        Observer.Expect('t41.fill', 'F=>;');
        Observer.Expect('t41.set', 'Y||1..|2|F-;');
        Observer.Expect('t41.walk', 'F:Y:2:~N:Y:3:~N:Y:4:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t42.open', 'F=><;');
        Observer.Expect('t42.fill', 'F=>;');
        Observer.Expect('t42.set', 'Y||..1|1|F-;');
        Observer.Expect('t42.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t43.open', 'F=><;');
        Observer.Expect('t43.fill', 'F=>;');
        Observer.Expect('t43.set', 'Y|||1|F-;');
        Observer.Expect('t43.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t44.open', 'F=><;');
        Observer.Expect('t44.fill', 'F=>;');
        Observer.Expect('t44.set', 'Y|||1|F-;');
        Observer.Expect('t44.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t45.open', 'F=><;');
        Observer.Expect('t45.fill', 'F=>;');
        Observer.Expect('t45.set', 'Y||Order|2|F-;');
        Observer.Expect('t45.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t46.open', 'F=><;');
        Observer.Expect('t46.fill', 'F=>;');
        Observer.Expect('t46.set', 'Y|||1|F-;');
        Observer.Expect('t46.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Verify();
    end;

    [Test]
    procedure Text_LTf____View()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't00.', 'Order', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't01.', 'order', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't02.', 'ORDER', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't03.', '''Order''', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't04.', '"Order"', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't05.', ' Order ', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't06.', ''' Order ''', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't07.', 'Mock Document', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't08.', 'mock document', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't09.', 'MOCK DOCUMENT', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't10.', '''Mock Document''', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't11.', '"Mock Document"', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't12.', ' Mock Document ', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't13.', 'Mock', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't14.', 'mock', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't15.', '''Mock''', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't16.', '"Mock"', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't17.', ' Mock ', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't18.', 'Blanket Order', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't19.', 'blanket order', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't20.', 'Order|Quote', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't21.', 'Order|', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't22.', '|Order', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't23.', 'Order||Quote', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't24.', '|', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't25.', ' | ', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't26.', '||', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't27.', 'Order | Quote', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't28.', 'order|quote', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't29.', '''Order''|''Quote''', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't30.', '<>Order', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't31.', 'Quote..Order', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't32.', '', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't33.', ' ', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't34.', '=Order', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't35.', '=Order|Quote', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't36.', 'Quote|=Order', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't37.', '>Order', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't38.', '>=Order', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't39.', '<Order', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't40.', '<=Order', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't41.', 'Order..', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't42.', '..Order', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't43.', '*', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't44.', 'O*', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't45.', 'Order&<>Quote', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'text', 't46.', '(Order)', 0);
        Log.Flush(Observer);
        Observer.Expect('t00.open', 'F=><;');
        Observer.Expect('t00.fill', 'F=><;');
        Observer.Expect('t00.set', 'Y||Order|2|F-;');
        Observer.Expect('t00.walk', 'F:Y:2:~N:Y:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t01.open', 'F=><;');
        Observer.Expect('t01.fill', 'F=><;');
        Observer.Expect('t01.set', 'Y|||1|F-;');
        Observer.Expect('t01.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t02.open', 'F=><;');
        Observer.Expect('t02.fill', 'F=><;');
        Observer.Expect('t02.set', 'Y|||1|F-;');
        Observer.Expect('t02.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t03.open', 'F=><;');
        Observer.Expect('t03.fill', 'F=><;');
        Observer.Expect('t03.set', 'Y|||1|F-;');
        Observer.Expect('t03.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t04.open', 'F=><;');
        Observer.Expect('t04.fill', 'F=><;');
        Observer.Expect('t04.set', 'Y|||1|F-;');
        Observer.Expect('t04.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t05.open', 'F=><;');
        Observer.Expect('t05.fill', 'F=><;');
        Observer.Expect('t05.set', 'Y|||1|F-;');
        Observer.Expect('t05.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t06.open', 'F=><;');
        Observer.Expect('t06.fill', 'F=><;');
        Observer.Expect('t06.set', 'Y|||1|F-;');
        Observer.Expect('t06.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t07.open', 'F=><;');
        Observer.Expect('t07.fill', 'F=><;');
        Observer.Expect('t07.set', 'Y||Mock Document|3|F-;');
        Observer.Expect('t07.walk', 'F:Y:3:~N:N:3:~N:N:3:~N:N:3:~N:N:3:~N:N:3:~N:N:3:~N:N:3:~');
        Observer.Expect('t08.open', 'F=><;');
        Observer.Expect('t08.fill', 'F=><;');
        Observer.Expect('t08.set', 'Y|||1|F-;');
        Observer.Expect('t08.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t09.open', 'F=><;');
        Observer.Expect('t09.fill', 'F=><;');
        Observer.Expect('t09.set', 'Y|||1|F-;');
        Observer.Expect('t09.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t10.open', 'F=><;');
        Observer.Expect('t10.fill', 'F=><;');
        Observer.Expect('t10.set', 'Y|||1|F-;');
        Observer.Expect('t10.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t11.open', 'F=><;');
        Observer.Expect('t11.fill', 'F=><;');
        Observer.Expect('t11.set', 'Y|||1|F-;');
        Observer.Expect('t11.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t12.open', 'F=><;');
        Observer.Expect('t12.fill', 'F=><;');
        Observer.Expect('t12.set', 'Y|||1|F-;');
        Observer.Expect('t12.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t13.open', 'F=><;');
        Observer.Expect('t13.fill', 'F=><;');
        Observer.Expect('t13.set', 'Y|||1|F-;');
        Observer.Expect('t13.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t14.open', 'F=><;');
        Observer.Expect('t14.fill', 'F=><;');
        Observer.Expect('t14.set', 'Y|||1|F-;');
        Observer.Expect('t14.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t15.open', 'F=><;');
        Observer.Expect('t15.fill', 'F=><;');
        Observer.Expect('t15.set', 'Y|||1|F-;');
        Observer.Expect('t15.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t16.open', 'F=><;');
        Observer.Expect('t16.fill', 'F=><;');
        Observer.Expect('t16.set', 'Y|||1|F-;');
        Observer.Expect('t16.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t17.open', 'F=><;');
        Observer.Expect('t17.fill', 'F=><;');
        Observer.Expect('t17.set', 'Y|||1|F-;');
        Observer.Expect('t17.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t18.open', 'F=><;');
        Observer.Expect('t18.fill', 'F=><;');
        Observer.Expect('t18.set', 'Y||Blanket Order|4|F-;');
        Observer.Expect('t18.walk', 'F:Y:4:~N:N:4:~N:N:4:~N:N:4:~N:N:4:~N:N:4:~N:N:4:~N:N:4:~');
        Observer.Expect('t19.open', 'F=><;');
        Observer.Expect('t19.fill', 'F=><;');
        Observer.Expect('t19.set', 'Y|||1|F-;');
        Observer.Expect('t19.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t20.open', 'F=><;');
        Observer.Expect('t20.fill', 'F=><;');
        Observer.Expect('t20.set', 'Y||Order|Quote|1|F-;');
        Observer.Expect('t20.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t21.open', 'F=><;');
        Observer.Expect('t21.fill', 'F=><;');
        Observer.Expect('t21.set', 'Y||Order|2|F-;');
        Observer.Expect('t21.walk', 'F:Y:2:~N:Y:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t22.open', 'F=><;');
        Observer.Expect('t22.fill', 'F=><;');
        Observer.Expect('t22.set', 'Y||Order|2|F-;');
        Observer.Expect('t22.walk', 'F:Y:2:~N:Y:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t23.open', 'F=><;');
        Observer.Expect('t23.fill', 'F=><;');
        Observer.Expect('t23.set', 'Y||Order|Quote|1|F-;');
        Observer.Expect('t23.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t24.open', 'F=><;');
        Observer.Expect('t24.fill', 'F=><;');
        Observer.Expect('t24.set', 'Y|||1|F-;');
        Observer.Expect('t24.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t25.open', 'F=><;');
        Observer.Expect('t25.fill', 'F=><;');
        Observer.Expect('t25.set', 'Y|||1|F-;');
        Observer.Expect('t25.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t26.open', 'F=><;');
        Observer.Expect('t26.fill', 'F=><;');
        Observer.Expect('t26.set', 'Y|||1|F-;');
        Observer.Expect('t26.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t27.open', 'F=><;');
        Observer.Expect('t27.fill', 'F=><;');
        Observer.Expect('t27.set', 'Y|||1|F-;');
        Observer.Expect('t27.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t28.open', 'F=><;');
        Observer.Expect('t28.fill', 'F=><;');
        Observer.Expect('t28.set', 'Y|||1|F-;');
        Observer.Expect('t28.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t29.open', 'F=><;');
        Observer.Expect('t29.fill', 'F=><;');
        Observer.Expect('t29.set', 'Y|||1|F-;');
        Observer.Expect('t29.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t30.open', 'F=><;');
        Observer.Expect('t30.fill', 'F=><;');
        Observer.Expect('t30.set', 'Y||<>1|1|F-;');
        Observer.Expect('t30.walk', 'F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:N:5:~N:N:5:~N:N:5:~N:N:5:~');
        Observer.Expect('t31.open', 'F=><;');
        Observer.Expect('t31.fill', 'F=><;');
        Observer.Expect('t31.set', 'Y||0..1|1|F-;');
        Observer.Expect('t31.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t32.open', 'F=><;');
        Observer.Expect('t32.fill', 'F=><;');
        Observer.Expect('t32.set', 'Y|||1|F-;');
        Observer.Expect('t32.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t33.open', 'F=><;');
        Observer.Expect('t33.fill', 'F=><;');
        Observer.Expect('t33.set', 'Y|||1|F-;');
        Observer.Expect('t33.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t34.open', 'F=><;');
        Observer.Expect('t34.fill', 'F=><;');
        Observer.Expect('t34.set', 'Y|||1|F-;');
        Observer.Expect('t34.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t35.open', 'F=><;');
        Observer.Expect('t35.fill', 'F=><;');
        Observer.Expect('t35.set', 'Y||Quote|1|F-;');
        Observer.Expect('t35.walk', 'F:Y:1:~N:Y:5:~N:N:5:~N:N:5:~N:N:5:~N:N:5:~N:N:5:~N:N:5:~');
        Observer.Expect('t36.open', 'F=><;');
        Observer.Expect('t36.fill', 'F=><;');
        Observer.Expect('t36.set', 'Y||Quote|1|F-;');
        Observer.Expect('t36.walk', 'F:Y:1:~N:Y:5:~N:N:5:~N:N:5:~N:N:5:~N:N:5:~N:N:5:~N:N:5:~');
        Observer.Expect('t37.open', 'F=><;');
        Observer.Expect('t37.fill', 'F=><;');
        Observer.Expect('t37.set', 'Y||Mock Document|Blanket Order|3|F-;');
        Observer.Expect('t37.walk', 'F:Y:3:~N:Y:4:~N:N:4:~N:N:4:~N:N:4:~N:N:4:~N:N:4:~N:N:4:~');
        Observer.Expect('t38.open', 'F=><;');
        Observer.Expect('t38.fill', 'F=><;');
        Observer.Expect('t38.set', 'Y||Order|Mock Document|Blanket Order|2|F-;');
        Observer.Expect('t38.walk', 'F:Y:2:~N:Y:3:~N:Y:4:~N:Y:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t39.open', 'F=><;');
        Observer.Expect('t39.fill', 'F=><;');
        Observer.Expect('t39.set', 'Y||Quote|1|F-;');
        Observer.Expect('t39.walk', 'F:Y:1:~N:Y:5:~N:N:5:~N:N:5:~N:N:5:~N:N:5:~N:N:5:~N:N:5:~');
        Observer.Expect('t40.open', 'F=><;');
        Observer.Expect('t40.fill', 'F=><;');
        Observer.Expect('t40.set', 'Y||Quote|Order|1|F-;');
        Observer.Expect('t40.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t41.open', 'F=><;');
        Observer.Expect('t41.fill', 'F=><;');
        Observer.Expect('t41.set', 'Y||1..|2|F-;');
        Observer.Expect('t41.walk', 'F:Y:2:~N:Y:3:~N:Y:4:~N:Y:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t42.open', 'F=><;');
        Observer.Expect('t42.fill', 'F=><;');
        Observer.Expect('t42.set', 'Y||..1|1|F-;');
        Observer.Expect('t42.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t43.open', 'F=><;');
        Observer.Expect('t43.fill', 'F=><;');
        Observer.Expect('t43.set', 'Y|||1|F-;');
        Observer.Expect('t43.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t44.open', 'F=><;');
        Observer.Expect('t44.fill', 'F=><;');
        Observer.Expect('t44.set', 'Y|||1|F-;');
        Observer.Expect('t44.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t45.open', 'F=><;');
        Observer.Expect('t45.fill', 'F=><;');
        Observer.Expect('t45.set', 'Y||Order|2|F-;');
        Observer.Expect('t45.walk', 'F:Y:2:~N:Y:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t46.open', 'F=><;');
        Observer.Expect('t46.fill', 'F=><;');
        Observer.Expect('t46.set', 'Y|||1|F-;');
        Observer.Expect('t46.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Verify();
    end;

    [Test]
    procedure Text_LD_____Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't00.', 'Order', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't01.', 'order', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't02.', 'ORDER', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't03.', '''Order''', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't04.', '"Order"', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't05.', ' Order ', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't06.', ''' Order ''', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't07.', 'Mock Document', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't08.', 'mock document', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't09.', 'MOCK DOCUMENT', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't10.', '''Mock Document''', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't11.', '"Mock Document"', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't12.', ' Mock Document ', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't13.', 'Mock', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't14.', 'mock', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't15.', '''Mock''', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't16.', '"Mock"', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't17.', ' Mock ', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't18.', 'Blanket Order', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't19.', 'blanket order', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't20.', 'Order|Quote', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't21.', 'Order|', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't22.', '|Order', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't23.', 'Order||Quote', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't24.', '|', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't25.', ' | ', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't26.', '||', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't27.', 'Order | Quote', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't28.', 'order|quote', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't29.', '''Order''|''Quote''', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't30.', '<>Order', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't31.', 'Quote..Order', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't32.', '', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't33.', ' ', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't34.', '=Order', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't35.', '=Order|Quote', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't36.', 'Quote|=Order', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't37.', '>Order', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't38.', '>=Order', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't39.', '<Order', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't40.', '<=Order', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't41.', 'Order..', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't42.', '..Order', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't43.', '*', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't44.', 'O*', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't45.', 'Order&<>Quote', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'text', 't46.', '(Order)', 0);
        Log.Flush(Observer);
        Observer.Expect('t00.open', '');
        Observer.Expect('t00.set', 'Y||Order|2|');
        Observer.Expect('t00.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t01.open', '');
        Observer.Expect('t01.set', 'Y|||1|');
        Observer.Expect('t01.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t02.open', '');
        Observer.Expect('t02.set', 'Y|||1|');
        Observer.Expect('t02.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t03.open', '');
        Observer.Expect('t03.set', 'Y|||1|');
        Observer.Expect('t03.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t04.open', '');
        Observer.Expect('t04.set', 'Y|||1|');
        Observer.Expect('t04.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t05.open', '');
        Observer.Expect('t05.set', 'Y|||1|');
        Observer.Expect('t05.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t06.open', '');
        Observer.Expect('t06.set', 'Y|||1|');
        Observer.Expect('t06.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t07.open', '');
        Observer.Expect('t07.set', 'Y||Mock Document|3|');
        Observer.Expect('t07.walk', 'F:Y:3:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t08.open', '');
        Observer.Expect('t08.set', 'Y|||1|');
        Observer.Expect('t08.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t09.open', '');
        Observer.Expect('t09.set', 'Y|||1|');
        Observer.Expect('t09.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t10.open', '');
        Observer.Expect('t10.set', 'Y|||1|');
        Observer.Expect('t10.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t11.open', '');
        Observer.Expect('t11.set', 'Y|||1|');
        Observer.Expect('t11.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t12.open', '');
        Observer.Expect('t12.set', 'Y|||1|');
        Observer.Expect('t12.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t13.open', '');
        Observer.Expect('t13.set', 'Y|||1|');
        Observer.Expect('t13.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t14.open', '');
        Observer.Expect('t14.set', 'Y|||1|');
        Observer.Expect('t14.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t15.open', '');
        Observer.Expect('t15.set', 'Y|||1|');
        Observer.Expect('t15.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t16.open', '');
        Observer.Expect('t16.set', 'Y|||1|');
        Observer.Expect('t16.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t17.open', '');
        Observer.Expect('t17.set', 'Y|||1|');
        Observer.Expect('t17.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t18.open', '');
        Observer.Expect('t18.set', 'Y||Blanket Order|4|');
        Observer.Expect('t18.walk', 'F:Y:4:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t19.open', '');
        Observer.Expect('t19.set', 'Y|||1|');
        Observer.Expect('t19.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t20.open', '');
        Observer.Expect('t20.set', 'Y||Order|Quote|1|');
        Observer.Expect('t20.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t21.open', '');
        Observer.Expect('t21.set', 'Y||Order|2|');
        Observer.Expect('t21.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t22.open', '');
        Observer.Expect('t22.set', 'Y||Order|2|');
        Observer.Expect('t22.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t23.open', '');
        Observer.Expect('t23.set', 'Y||Order|Quote|1|');
        Observer.Expect('t23.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t24.open', '');
        Observer.Expect('t24.set', 'Y|||1|');
        Observer.Expect('t24.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t25.open', '');
        Observer.Expect('t25.set', 'Y|||1|');
        Observer.Expect('t25.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t26.open', '');
        Observer.Expect('t26.set', 'Y|||1|');
        Observer.Expect('t26.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t27.open', '');
        Observer.Expect('t27.set', 'Y|||1|');
        Observer.Expect('t27.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t28.open', '');
        Observer.Expect('t28.set', 'Y|||1|');
        Observer.Expect('t28.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t29.open', '');
        Observer.Expect('t29.set', 'Y|||1|');
        Observer.Expect('t29.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t30.open', '');
        Observer.Expect('t30.set', 'Y||<>1|1|');
        Observer.Expect('t30.walk', 'F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t31.open', '');
        Observer.Expect('t31.set', 'Y||0..1|1|');
        Observer.Expect('t31.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t32.open', '');
        Observer.Expect('t32.set', 'Y|||1|');
        Observer.Expect('t32.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t33.open', '');
        Observer.Expect('t33.set', 'Y|||1|');
        Observer.Expect('t33.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t34.open', '');
        Observer.Expect('t34.set', 'Y|||1|');
        Observer.Expect('t34.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t35.open', '');
        Observer.Expect('t35.set', 'Y||Quote|1|');
        Observer.Expect('t35.walk', 'F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t36.open', '');
        Observer.Expect('t36.set', 'Y||Quote|1|');
        Observer.Expect('t36.walk', 'F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t37.open', '');
        Observer.Expect('t37.set', 'Y||Mock Document|Blanket Order|3|');
        Observer.Expect('t37.walk', 'F:Y:3:~N:Y:4:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t38.open', '');
        Observer.Expect('t38.set', 'Y||Order|Mock Document|Blanket Order|2|');
        Observer.Expect('t38.walk', 'F:Y:2:~N:Y:3:~N:Y:4:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t39.open', '');
        Observer.Expect('t39.set', 'Y||Quote|1|');
        Observer.Expect('t39.walk', 'F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t40.open', '');
        Observer.Expect('t40.set', 'Y||Quote|Order|1|');
        Observer.Expect('t40.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t41.open', '');
        Observer.Expect('t41.set', 'Y||1..|2|');
        Observer.Expect('t41.walk', 'F:Y:2:~N:Y:3:~N:Y:4:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t42.open', '');
        Observer.Expect('t42.set', 'Y||..1|1|');
        Observer.Expect('t42.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t43.open', '');
        Observer.Expect('t43.set', 'Y|||1|');
        Observer.Expect('t43.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t44.open', '');
        Observer.Expect('t44.set', 'Y|||1|');
        Observer.Expect('t44.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t45.open', '');
        Observer.Expect('t45.set', 'Y||Order|2|');
        Observer.Expect('t45.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t46.open', '');
        Observer.Expect('t46.set', 'Y|||1|');
        Observer.Expect('t46.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Verify();
    end;

    [Test]
    procedure Text_LDf____Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't00.', 'Order', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't01.', 'order', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't02.', 'ORDER', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't03.', '''Order''', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't04.', '"Order"', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't05.', ' Order ', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't06.', ''' Order ''', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't07.', 'Mock Document', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't08.', 'mock document', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't09.', 'MOCK DOCUMENT', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't10.', '''Mock Document''', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't11.', '"Mock Document"', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't12.', ' Mock Document ', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't13.', 'Mock', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't14.', 'mock', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't15.', '''Mock''', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't16.', '"Mock"', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't17.', ' Mock ', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't18.', 'Blanket Order', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't19.', 'blanket order', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't20.', 'Order|Quote', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't21.', 'Order|', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't22.', '|Order', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't23.', 'Order||Quote', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't24.', '|', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't25.', ' | ', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't26.', '||', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't27.', 'Order | Quote', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't28.', 'order|quote', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't29.', '''Order''|''Quote''', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't30.', '<>Order', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't31.', 'Quote..Order', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't32.', '', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't33.', ' ', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't34.', '=Order', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't35.', '=Order|Quote', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't36.', 'Quote|=Order', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't37.', '>Order', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't38.', '>=Order', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't39.', '<Order', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't40.', '<=Order', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't41.', 'Order..', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't42.', '..Order', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't43.', '*', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't44.', 'O*', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't45.', 'Order&<>Quote', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'text', 't46.', '(Order)', 0);
        Log.Flush(Observer);
        Observer.Expect('t00.open', 'F=><;');
        Observer.Expect('t00.set', 'Y||Order|2|F-;');
        Observer.Expect('t00.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t01.open', 'F=><;');
        Observer.Expect('t01.set', 'Y|||1|F-;');
        Observer.Expect('t01.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t02.open', 'F=><;');
        Observer.Expect('t02.set', 'Y|||1|F-;');
        Observer.Expect('t02.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t03.open', 'F=><;');
        Observer.Expect('t03.set', 'Y|||1|F-;');
        Observer.Expect('t03.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t04.open', 'F=><;');
        Observer.Expect('t04.set', 'Y|||1|F-;');
        Observer.Expect('t04.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t05.open', 'F=><;');
        Observer.Expect('t05.set', 'Y|||1|F-;');
        Observer.Expect('t05.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t06.open', 'F=><;');
        Observer.Expect('t06.set', 'Y|||1|F-;');
        Observer.Expect('t06.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t07.open', 'F=><;');
        Observer.Expect('t07.set', 'Y||Mock Document|3|F-;');
        Observer.Expect('t07.walk', 'F:Y:3:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t08.open', 'F=><;');
        Observer.Expect('t08.set', 'Y|||1|F-;');
        Observer.Expect('t08.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t09.open', 'F=><;');
        Observer.Expect('t09.set', 'Y|||1|F-;');
        Observer.Expect('t09.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t10.open', 'F=><;');
        Observer.Expect('t10.set', 'Y|||1|F-;');
        Observer.Expect('t10.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t11.open', 'F=><;');
        Observer.Expect('t11.set', 'Y|||1|F-;');
        Observer.Expect('t11.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t12.open', 'F=><;');
        Observer.Expect('t12.set', 'Y|||1|F-;');
        Observer.Expect('t12.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t13.open', 'F=><;');
        Observer.Expect('t13.set', 'Y|||1|F-;');
        Observer.Expect('t13.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t14.open', 'F=><;');
        Observer.Expect('t14.set', 'Y|||1|F-;');
        Observer.Expect('t14.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t15.open', 'F=><;');
        Observer.Expect('t15.set', 'Y|||1|F-;');
        Observer.Expect('t15.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t16.open', 'F=><;');
        Observer.Expect('t16.set', 'Y|||1|F-;');
        Observer.Expect('t16.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t17.open', 'F=><;');
        Observer.Expect('t17.set', 'Y|||1|F-;');
        Observer.Expect('t17.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t18.open', 'F=><;');
        Observer.Expect('t18.set', 'Y||Blanket Order|4|F-;');
        Observer.Expect('t18.walk', 'F:Y:4:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t19.open', 'F=><;');
        Observer.Expect('t19.set', 'Y|||1|F-;');
        Observer.Expect('t19.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t20.open', 'F=><;');
        Observer.Expect('t20.set', 'Y||Order|Quote|1|F-;');
        Observer.Expect('t20.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t21.open', 'F=><;');
        Observer.Expect('t21.set', 'Y||Order|2|F-;');
        Observer.Expect('t21.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t22.open', 'F=><;');
        Observer.Expect('t22.set', 'Y||Order|2|F-;');
        Observer.Expect('t22.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t23.open', 'F=><;');
        Observer.Expect('t23.set', 'Y||Order|Quote|1|F-;');
        Observer.Expect('t23.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t24.open', 'F=><;');
        Observer.Expect('t24.set', 'Y|||1|F-;');
        Observer.Expect('t24.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t25.open', 'F=><;');
        Observer.Expect('t25.set', 'Y|||1|F-;');
        Observer.Expect('t25.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t26.open', 'F=><;');
        Observer.Expect('t26.set', 'Y|||1|F-;');
        Observer.Expect('t26.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t27.open', 'F=><;');
        Observer.Expect('t27.set', 'Y|||1|F-;');
        Observer.Expect('t27.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t28.open', 'F=><;');
        Observer.Expect('t28.set', 'Y|||1|F-;');
        Observer.Expect('t28.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t29.open', 'F=><;');
        Observer.Expect('t29.set', 'Y|||1|F-;');
        Observer.Expect('t29.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t30.open', 'F=><;');
        Observer.Expect('t30.set', 'Y||<>1|1|F-;');
        Observer.Expect('t30.walk', 'F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t31.open', 'F=><;');
        Observer.Expect('t31.set', 'Y||0..1|1|F-;');
        Observer.Expect('t31.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t32.open', 'F=><;');
        Observer.Expect('t32.set', 'Y|||1|F-;');
        Observer.Expect('t32.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t33.open', 'F=><;');
        Observer.Expect('t33.set', 'Y|||1|F-;');
        Observer.Expect('t33.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t34.open', 'F=><;');
        Observer.Expect('t34.set', 'Y|||1|F-;');
        Observer.Expect('t34.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t35.open', 'F=><;');
        Observer.Expect('t35.set', 'Y||Quote|1|F-;');
        Observer.Expect('t35.walk', 'F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t36.open', 'F=><;');
        Observer.Expect('t36.set', 'Y||Quote|1|F-;');
        Observer.Expect('t36.walk', 'F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t37.open', 'F=><;');
        Observer.Expect('t37.set', 'Y||Mock Document|Blanket Order|3|F-;');
        Observer.Expect('t37.walk', 'F:Y:3:~N:Y:4:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t38.open', 'F=><;');
        Observer.Expect('t38.set', 'Y||Order|Mock Document|Blanket Order|2|F-;');
        Observer.Expect('t38.walk', 'F:Y:2:~N:Y:3:~N:Y:4:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t39.open', 'F=><;');
        Observer.Expect('t39.set', 'Y||Quote|1|F-;');
        Observer.Expect('t39.walk', 'F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t40.open', 'F=><;');
        Observer.Expect('t40.set', 'Y||Quote|Order|1|F-;');
        Observer.Expect('t40.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t41.open', 'F=><;');
        Observer.Expect('t41.set', 'Y||1..|2|F-;');
        Observer.Expect('t41.walk', 'F:Y:2:~N:Y:3:~N:Y:4:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t42.open', 'F=><;');
        Observer.Expect('t42.set', 'Y||..1|1|F-;');
        Observer.Expect('t42.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t43.open', 'F=><;');
        Observer.Expect('t43.set', 'Y|||1|F-;');
        Observer.Expect('t43.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t44.open', 'F=><;');
        Observer.Expect('t44.set', 'Y|||1|F-;');
        Observer.Expect('t44.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('t45.open', 'F=><;');
        Observer.Expect('t45.set', 'Y||Order|2|F-;');
        Observer.Expect('t45.walk', 'F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('t46.open', 'F=><;');
        Observer.Expect('t46.set', 'Y|||1|F-;');
        Observer.Expect('t46.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Verify();
    end;

    [Test]
    procedure Text_LDf____View()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't00.', 'Order', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't01.', 'order', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't02.', 'ORDER', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't03.', '''Order''', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't04.', '"Order"', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't05.', ' Order ', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't06.', ''' Order ''', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't07.', 'Mock Document', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't08.', 'mock document', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't09.', 'MOCK DOCUMENT', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't10.', '''Mock Document''', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't11.', '"Mock Document"', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't12.', ' Mock Document ', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't13.', 'Mock', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't14.', 'mock', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't15.', '''Mock''', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't16.', '"Mock"', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't17.', ' Mock ', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't18.', 'Blanket Order', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't19.', 'blanket order', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't20.', 'Order|Quote', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't21.', 'Order|', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't22.', '|Order', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't23.', 'Order||Quote', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't24.', '|', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't25.', ' | ', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't26.', '||', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't27.', 'Order | Quote', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't28.', 'order|quote', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't29.', '''Order''|''Quote''', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't30.', '<>Order', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't31.', 'Quote..Order', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't32.', '', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't33.', ' ', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't34.', '=Order', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't35.', '=Order|Quote', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't36.', 'Quote|=Order', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't37.', '>Order', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't38.', '>=Order', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't39.', '<Order', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't40.', '<=Order', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't41.', 'Order..', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't42.', '..Order', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't43.', '*', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't44.', 'O*', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't45.', 'Order&<>Quote', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'text', 't46.', '(Order)', 0);
        Log.Flush(Observer);
        Observer.Expect('t00.open', 'F=><;');
        Observer.Expect('t00.set', 'Y||Order|2|F-;');
        Observer.Expect('t00.walk', 'F:Y:2:~N:Y:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t01.open', 'F=><;');
        Observer.Expect('t01.set', 'Y|||1|F-;');
        Observer.Expect('t01.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t02.open', 'F=><;');
        Observer.Expect('t02.set', 'Y|||1|F-;');
        Observer.Expect('t02.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t03.open', 'F=><;');
        Observer.Expect('t03.set', 'Y|||1|F-;');
        Observer.Expect('t03.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t04.open', 'F=><;');
        Observer.Expect('t04.set', 'Y|||1|F-;');
        Observer.Expect('t04.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t05.open', 'F=><;');
        Observer.Expect('t05.set', 'Y|||1|F-;');
        Observer.Expect('t05.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t06.open', 'F=><;');
        Observer.Expect('t06.set', 'Y|||1|F-;');
        Observer.Expect('t06.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t07.open', 'F=><;');
        Observer.Expect('t07.set', 'Y||Mock Document|3|F-;');
        Observer.Expect('t07.walk', 'F:Y:3:~N:N:3:~N:N:3:~N:N:3:~N:N:3:~N:N:3:~N:N:3:~N:N:3:~');
        Observer.Expect('t08.open', 'F=><;');
        Observer.Expect('t08.set', 'Y|||1|F-;');
        Observer.Expect('t08.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t09.open', 'F=><;');
        Observer.Expect('t09.set', 'Y|||1|F-;');
        Observer.Expect('t09.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t10.open', 'F=><;');
        Observer.Expect('t10.set', 'Y|||1|F-;');
        Observer.Expect('t10.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t11.open', 'F=><;');
        Observer.Expect('t11.set', 'Y|||1|F-;');
        Observer.Expect('t11.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t12.open', 'F=><;');
        Observer.Expect('t12.set', 'Y|||1|F-;');
        Observer.Expect('t12.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t13.open', 'F=><;');
        Observer.Expect('t13.set', 'Y|||1|F-;');
        Observer.Expect('t13.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t14.open', 'F=><;');
        Observer.Expect('t14.set', 'Y|||1|F-;');
        Observer.Expect('t14.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t15.open', 'F=><;');
        Observer.Expect('t15.set', 'Y|||1|F-;');
        Observer.Expect('t15.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t16.open', 'F=><;');
        Observer.Expect('t16.set', 'Y|||1|F-;');
        Observer.Expect('t16.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t17.open', 'F=><;');
        Observer.Expect('t17.set', 'Y|||1|F-;');
        Observer.Expect('t17.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t18.open', 'F=><;');
        Observer.Expect('t18.set', 'Y||Blanket Order|4|F-;');
        Observer.Expect('t18.walk', 'F:Y:4:~N:N:4:~N:N:4:~N:N:4:~N:N:4:~N:N:4:~N:N:4:~N:N:4:~');
        Observer.Expect('t19.open', 'F=><;');
        Observer.Expect('t19.set', 'Y|||1|F-;');
        Observer.Expect('t19.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t20.open', 'F=><;');
        Observer.Expect('t20.set', 'Y||Order|Quote|1|F-;');
        Observer.Expect('t20.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t21.open', 'F=><;');
        Observer.Expect('t21.set', 'Y||Order|2|F-;');
        Observer.Expect('t21.walk', 'F:Y:2:~N:Y:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t22.open', 'F=><;');
        Observer.Expect('t22.set', 'Y||Order|2|F-;');
        Observer.Expect('t22.walk', 'F:Y:2:~N:Y:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t23.open', 'F=><;');
        Observer.Expect('t23.set', 'Y||Order|Quote|1|F-;');
        Observer.Expect('t23.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t24.open', 'F=><;');
        Observer.Expect('t24.set', 'Y|||1|F-;');
        Observer.Expect('t24.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t25.open', 'F=><;');
        Observer.Expect('t25.set', 'Y|||1|F-;');
        Observer.Expect('t25.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t26.open', 'F=><;');
        Observer.Expect('t26.set', 'Y|||1|F-;');
        Observer.Expect('t26.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t27.open', 'F=><;');
        Observer.Expect('t27.set', 'Y|||1|F-;');
        Observer.Expect('t27.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t28.open', 'F=><;');
        Observer.Expect('t28.set', 'Y|||1|F-;');
        Observer.Expect('t28.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t29.open', 'F=><;');
        Observer.Expect('t29.set', 'Y|||1|F-;');
        Observer.Expect('t29.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t30.open', 'F=><;');
        Observer.Expect('t30.set', 'Y||<>1|1|F-;');
        Observer.Expect('t30.walk', 'F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:N:5:~N:N:5:~N:N:5:~N:N:5:~');
        Observer.Expect('t31.open', 'F=><;');
        Observer.Expect('t31.set', 'Y||0..1|1|F-;');
        Observer.Expect('t31.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t32.open', 'F=><;');
        Observer.Expect('t32.set', 'Y|||1|F-;');
        Observer.Expect('t32.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t33.open', 'F=><;');
        Observer.Expect('t33.set', 'Y|||1|F-;');
        Observer.Expect('t33.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t34.open', 'F=><;');
        Observer.Expect('t34.set', 'Y|||1|F-;');
        Observer.Expect('t34.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t35.open', 'F=><;');
        Observer.Expect('t35.set', 'Y||Quote|1|F-;');
        Observer.Expect('t35.walk', 'F:Y:1:~N:Y:5:~N:N:5:~N:N:5:~N:N:5:~N:N:5:~N:N:5:~N:N:5:~');
        Observer.Expect('t36.open', 'F=><;');
        Observer.Expect('t36.set', 'Y||Quote|1|F-;');
        Observer.Expect('t36.walk', 'F:Y:1:~N:Y:5:~N:N:5:~N:N:5:~N:N:5:~N:N:5:~N:N:5:~N:N:5:~');
        Observer.Expect('t37.open', 'F=><;');
        Observer.Expect('t37.set', 'Y||Mock Document|Blanket Order|3|F-;');
        Observer.Expect('t37.walk', 'F:Y:3:~N:Y:4:~N:N:4:~N:N:4:~N:N:4:~N:N:4:~N:N:4:~N:N:4:~');
        Observer.Expect('t38.open', 'F=><;');
        Observer.Expect('t38.set', 'Y||Order|Mock Document|Blanket Order|2|F-;');
        Observer.Expect('t38.walk', 'F:Y:2:~N:Y:3:~N:Y:4:~N:Y:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t39.open', 'F=><;');
        Observer.Expect('t39.set', 'Y||Quote|1|F-;');
        Observer.Expect('t39.walk', 'F:Y:1:~N:Y:5:~N:N:5:~N:N:5:~N:N:5:~N:N:5:~N:N:5:~N:N:5:~');
        Observer.Expect('t40.open', 'F=><;');
        Observer.Expect('t40.set', 'Y||Quote|Order|1|F-;');
        Observer.Expect('t40.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t41.open', 'F=><;');
        Observer.Expect('t41.set', 'Y||1..|2|F-;');
        Observer.Expect('t41.walk', 'F:Y:2:~N:Y:3:~N:Y:4:~N:Y:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t42.open', 'F=><;');
        Observer.Expect('t42.set', 'Y||..1|1|F-;');
        Observer.Expect('t42.walk', 'F:Y:1:~N:Y:2:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t43.open', 'F=><;');
        Observer.Expect('t43.set', 'Y|||1|F-;');
        Observer.Expect('t43.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t44.open', 'F=><;');
        Observer.Expect('t44.set', 'Y|||1|F-;');
        Observer.Expect('t44.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t45.open', 'F=><;');
        Observer.Expect('t45.set', 'Y||Order|2|F-;');
        Observer.Expect('t45.walk', 'F:Y:2:~N:Y:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~');
        Observer.Expect('t46.open', 'F=><;');
        Observer.Expect('t46.set', 'Y|||1|F-;');
        Observer.Expect('t46.walk', 'F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:6:~N:N:6:~N:N:6:~');
        Observer.Verify();
    end;

    [Test]
    procedure Land_WTfn___Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WTfn__('Edit', 'land', 'o.s0.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfn__('Edit', 'land', 'o.s2.', 'Order', 2);
        Log.SetRows(6);
        Run_WTfn__('Edit', 'land', 'o.s3.', 'Order', 3);
        Log.SetRows(6);
        Run_WTfn__('Edit', 'land', 'n.s0.', '<>Order', 0);
        Log.SetRows(6);
        Run_WTfn__('Edit', 'land', 'n.s2.', '<>Order', 2);
        Log.SetRows(6);
        Run_WTfn__('Edit', 'land', 'n.s3.', '<>Order', 3);
        Log.Flush(Observer);
        Observer.Expect('o.s0.open', 'F=><;');
        Observer.Expect('o.s0.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('o.s0.set', 'Y||Order|2|F-;N1>1;N1>0;');
        Observer.Expect('o.s0.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('o.s2.open', 'F=><;');
        Observer.Expect('o.s2.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('o.s2.go', 'G2:Y:2:~');
        Observer.Expect('o.s2.set', 'Y||Order|2|F-;N1>1;N1>0;');
        Observer.Expect('o.s2.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('o.s3.open', 'F=><;');
        Observer.Expect('o.s3.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('o.s3.go', 'G3:Y:3:~');
        Observer.Expect('o.s3.set', 'Y||Order|2|F-;N1>1;N1>0;');
        Observer.Expect('o.s3.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('n.s0.open', 'F=><;');
        Observer.Expect('n.s0.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('n.s0.set', 'Y||<>1|1|F-;N1>1;N1>1;N1>1;N1>0;');
        Observer.Expect('n.s0.walk', 'N:Y:3:~F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('n.s2.open', 'F=><;');
        Observer.Expect('n.s2.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('n.s2.go', 'G2:Y:2:~');
        Observer.Expect('n.s2.set', 'Y||<>1|1|F-;N1>1;N1>1;N1>1;N1>0;');
        Observer.Expect('n.s2.walk', 'N:Y:3:~F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('n.s3.open', 'F=><;');
        Observer.Expect('n.s3.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('n.s3.go', 'G3:Y:3:~');
        Observer.Expect('n.s3.set', 'Y||<>1|1|F-;N1>1;N1>1;N1>1;N1>0;');
        Observer.Expect('n.s3.walk', 'N:Y:3:~F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Verify();
    end;

    [Test]
    procedure Land_WTfn___View()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WTfn__('View', 'land', 'o.s0.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfn__('View', 'land', 'o.s2.', 'Order', 2);
        Log.SetRows(6);
        Run_WTfn__('View', 'land', 'o.s3.', 'Order', 3);
        Log.SetRows(6);
        Run_WTfn__('View', 'land', 'n.s0.', '<>Order', 0);
        Log.SetRows(6);
        Run_WTfn__('View', 'land', 'n.s2.', '<>Order', 2);
        Log.SetRows(6);
        Run_WTfn__('View', 'land', 'n.s3.', '<>Order', 3);
        Log.Flush(Observer);
        Observer.Expect('o.s0.open', 'F=><;');
        Observer.Expect('o.s0.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('o.s0.set', 'Y||Order|2|F-;N1>1;N1>0;');
        Observer.Expect('o.s0.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('o.s2.open', 'F=><;');
        Observer.Expect('o.s2.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('o.s2.go', 'G2:Y:2:~');
        Observer.Expect('o.s2.set', 'Y||Order|2|F-;N1>1;N1>0;');
        Observer.Expect('o.s2.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('o.s3.open', 'F=><;');
        Observer.Expect('o.s3.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('o.s3.go', 'G3:Y:3:~');
        Observer.Expect('o.s3.set', 'Y||Order|2|F-;N1>1;N1>0;');
        Observer.Expect('o.s3.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('n.s0.open', 'F=><;');
        Observer.Expect('n.s0.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('n.s0.set', 'Y||<>1|1|F-;N1>1;N1>1;N1>1;N1>0;');
        Observer.Expect('n.s0.walk', 'N:Y:3:~F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('n.s2.open', 'F=><;');
        Observer.Expect('n.s2.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('n.s2.go', 'G2:Y:2:~');
        Observer.Expect('n.s2.set', 'Y||<>1|1|F-;N1>1;N1>1;N1>1;N1>0;');
        Observer.Expect('n.s2.walk', 'N:Y:3:~F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('n.s3.open', 'F=><;');
        Observer.Expect('n.s3.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('n.s3.go', 'G3:Y:3:~');
        Observer.Expect('n.s3.set', 'Y||<>1|1|F-;N1>1;N1>1;N1>1;N1>0;');
        Observer.Expect('n.s3.walk', 'N:Y:3:~F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Verify();
    end;

    [Test]
    procedure Land_WTfna__Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WTfna_('Edit', 'land', 'o.s0.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfna_('Edit', 'land', 'o.s2.', 'Order', 2);
        Log.SetRows(6);
        Run_WTfna_('Edit', 'land', 'o.s3.', 'Order', 3);
        Log.SetRows(6);
        Run_WTfna_('Edit', 'land', 'n.s0.', '<>Order', 0);
        Log.SetRows(6);
        Run_WTfna_('Edit', 'land', 'n.s2.', '<>Order', 2);
        Log.SetRows(6);
        Run_WTfna_('Edit', 'land', 'n.s3.', '<>Order', 3);
        Log.Flush(Observer);
        Observer.Expect('o.s0.open', 'F=><;');
        Observer.Expect('o.s0.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;');
        Observer.Expect('o.s0.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;');
        Observer.Expect('o.s0.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('o.s2.open', 'F=><;');
        Observer.Expect('o.s2.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;');
        Observer.Expect('o.s2.go', 'G2:Y:2:~');
        Observer.Expect('o.s2.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;');
        Observer.Expect('o.s2.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('o.s3.open', 'F=><;');
        Observer.Expect('o.s3.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;');
        Observer.Expect('o.s3.go', 'G3:Y:3:~');
        Observer.Expect('o.s3.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;');
        Observer.Expect('o.s3.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('n.s0.open', 'F=><;');
        Observer.Expect('n.s0.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;');
        Observer.Expect('n.s0.set', 'Y||<>1|1|F-;A1;N1>1;A3;N1>1;A4;N1>1;A5;N1>0;');
        Observer.Expect('n.s0.walk', 'N:Y:3:~F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('n.s2.open', 'F=><;');
        Observer.Expect('n.s2.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;');
        Observer.Expect('n.s2.go', 'G2:Y:2:~');
        Observer.Expect('n.s2.set', 'Y||<>1|1|F-;A1;N1>1;A3;N1>1;A4;N1>1;A5;N1>0;');
        Observer.Expect('n.s2.walk', 'N:Y:3:~F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('n.s3.open', 'F=><;');
        Observer.Expect('n.s3.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;');
        Observer.Expect('n.s3.go', 'G3:Y:3:~');
        Observer.Expect('n.s3.set', 'Y||<>1|1|F-;A1;N1>1;A3;N1>1;A4;N1>1;A5;N1>0;');
        Observer.Expect('n.s3.walk', 'N:Y:3:~F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Verify();
    end;

    [Test]
    procedure Land_WTfna__View()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WTfna_('View', 'land', 'o.s0.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfna_('View', 'land', 'o.s2.', 'Order', 2);
        Log.SetRows(6);
        Run_WTfna_('View', 'land', 'o.s3.', 'Order', 3);
        Log.SetRows(6);
        Run_WTfna_('View', 'land', 'n.s0.', '<>Order', 0);
        Log.SetRows(6);
        Run_WTfna_('View', 'land', 'n.s2.', '<>Order', 2);
        Log.SetRows(6);
        Run_WTfna_('View', 'land', 'n.s3.', '<>Order', 3);
        Log.Flush(Observer);
        Observer.Expect('o.s0.open', 'F=><;');
        Observer.Expect('o.s0.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;');
        Observer.Expect('o.s0.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;');
        Observer.Expect('o.s0.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('o.s2.open', 'F=><;');
        Observer.Expect('o.s2.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;');
        Observer.Expect('o.s2.go', 'G2:Y:2:~');
        Observer.Expect('o.s2.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;');
        Observer.Expect('o.s2.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('o.s3.open', 'F=><;');
        Observer.Expect('o.s3.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;');
        Observer.Expect('o.s3.go', 'G3:Y:3:~');
        Observer.Expect('o.s3.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;');
        Observer.Expect('o.s3.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('n.s0.open', 'F=><;');
        Observer.Expect('n.s0.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;');
        Observer.Expect('n.s0.set', 'Y||<>1|1|F-;A1;N1>1;A3;N1>1;A4;N1>1;A5;N1>0;');
        Observer.Expect('n.s0.walk', 'N:Y:3:~F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('n.s2.open', 'F=><;');
        Observer.Expect('n.s2.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;');
        Observer.Expect('n.s2.go', 'G2:Y:2:~');
        Observer.Expect('n.s2.set', 'Y||<>1|1|F-;A1;N1>1;A3;N1>1;A4;N1>1;A5;N1>0;');
        Observer.Expect('n.s2.walk', 'N:Y:3:~F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('n.s3.open', 'F=><;');
        Observer.Expect('n.s3.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;');
        Observer.Expect('n.s3.go', 'G3:Y:3:~');
        Observer.Expect('n.s3.set', 'Y||<>1|1|F-;A1;N1>1;A3;N1>1;A4;N1>1;A5;N1>0;');
        Observer.Expect('n.s3.walk', 'N:Y:3:~F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Verify();
    end;

    [Test]
    procedure Land_WTfn_c_Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WTfn_c('Edit', 'land', 'o.s0.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfn_c('Edit', 'land', 'o.s2.', 'Order', 2);
        Log.SetRows(6);
        Run_WTfn_c('Edit', 'land', 'o.s3.', 'Order', 3);
        Log.SetRows(6);
        Run_WTfn_c('Edit', 'land', 'n.s0.', '<>Order', 0);
        Log.SetRows(6);
        Run_WTfn_c('Edit', 'land', 'n.s2.', '<>Order', 2);
        Log.SetRows(6);
        Run_WTfn_c('Edit', 'land', 'n.s3.', '<>Order', 3);
        Log.Flush(Observer);
        Observer.Expect('o.s0.open', 'F=><;C0;C0;');
        Observer.Expect('o.s0.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;F=;C1;');
        Observer.Expect('o.s0.set', 'Y||Order|2|F-;N1>1;N1>0;F=;C2;');
        Observer.Expect('o.s0.walk', 'N:Y:6:F=;C6;~F:Y:2:F=;C2;~N:Y:6:F=;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:C0;C0;F=;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('o.s2.open', 'F=><;C0;C0;');
        Observer.Expect('o.s2.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;F=;C1;');
        Observer.Expect('o.s2.go', 'G2:Y:2:F=;C2;~');
        Observer.Expect('o.s2.set', 'Y||Order|2|F-;N1>1;N1>0;F=;C2;');
        Observer.Expect('o.s2.walk', 'N:Y:6:F=;C6;~F:Y:2:F=;C2;~N:Y:6:F=;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:C0;C0;F=;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('o.s3.open', 'F=><;C0;C0;');
        Observer.Expect('o.s3.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;F=;C1;');
        Observer.Expect('o.s3.go', 'G3:Y:3:F=;C2;F=;C3;~');
        Observer.Expect('o.s3.set', 'Y||Order|2|F-;N1>1;N1>0;F=;C2;');
        Observer.Expect('o.s3.walk', 'N:Y:6:F=;C6;~F:Y:2:F=;C2;~N:Y:6:F=;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:C0;C0;F=;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('n.s0.open', 'F=><;C0;C0;');
        Observer.Expect('n.s0.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;F=;C1;');
        Observer.Expect('n.s0.set', 'Y||<>1|1|F-;N1>1;N1>1;N1>1;N1>0;F=;C1;');
        Observer.Expect('n.s0.walk', 'N:Y:3:F=;C3;~F:Y:1:F=;C1;~N:Y:3:F=;C3;~N:Y:4:F=;C4;~N:Y:5:F=;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~L:Y:5:C0;C0;F=;C5;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('n.s2.open', 'F=><;C0;C0;');
        Observer.Expect('n.s2.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;F=;C1;');
        Observer.Expect('n.s2.go', 'G2:Y:2:F=;C2;~');
        Observer.Expect('n.s2.set', 'Y||<>1|1|F-;N1>1;N1>1;N1>1;N1>0;F=;C1;');
        Observer.Expect('n.s2.walk', 'N:Y:3:F=;C3;~F:Y:1:F=;C1;~N:Y:3:F=;C3;~N:Y:4:F=;C4;~N:Y:5:F=;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~L:Y:5:C0;C0;F=;C5;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('n.s3.open', 'F=><;C0;C0;');
        Observer.Expect('n.s3.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;F=;C1;');
        Observer.Expect('n.s3.go', 'G3:Y:3:F=;C2;F=;C3;~');
        Observer.Expect('n.s3.set', 'Y||<>1|1|F-;N1>1;N1>1;N1>1;N1>0;F=;C1;');
        Observer.Expect('n.s3.walk', 'N:Y:3:F=;C3;~F:Y:1:F=;C1;~N:Y:3:F=;C3;~N:Y:4:F=;C4;~N:Y:5:F=;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~L:Y:5:C0;C0;F=;C5;~N:Y:0:C0;~N:N:0:~');
        Observer.Verify();
    end;

    [Test]
    procedure Land_WTfn_c_View()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WTfn_c('View', 'land', 'o.s0.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfn_c('View', 'land', 'o.s2.', 'Order', 2);
        Log.SetRows(6);
        Run_WTfn_c('View', 'land', 'o.s3.', 'Order', 3);
        Log.SetRows(6);
        Run_WTfn_c('View', 'land', 'n.s0.', '<>Order', 0);
        Log.SetRows(6);
        Run_WTfn_c('View', 'land', 'n.s2.', '<>Order', 2);
        Log.SetRows(6);
        Run_WTfn_c('View', 'land', 'n.s3.', '<>Order', 3);
        Log.Flush(Observer);
        Observer.Expect('o.s0.open', 'F=><;C0;C0;');
        Observer.Expect('o.s0.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;F=;C1;');
        Observer.Expect('o.s0.set', 'Y||Order|2|F-;N1>1;N1>0;F=;C2;');
        Observer.Expect('o.s0.walk', 'N:Y:6:F=;C6;~F:Y:2:F=;C2;~N:Y:6:F=;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:C0;C0;F=;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('o.s2.open', 'F=><;C0;C0;');
        Observer.Expect('o.s2.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;F=;C1;');
        Observer.Expect('o.s2.go', 'G2:Y:2:F=;C2;~');
        Observer.Expect('o.s2.set', 'Y||Order|2|F-;N1>1;N1>0;F=;C2;');
        Observer.Expect('o.s2.walk', 'N:Y:6:F=;C6;~F:Y:2:F=;C2;~N:Y:6:F=;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:C0;C0;F=;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('o.s3.open', 'F=><;C0;C0;');
        Observer.Expect('o.s3.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;F=;C1;');
        Observer.Expect('o.s3.go', 'G3:Y:3:F=;C2;F=;C3;~');
        Observer.Expect('o.s3.set', 'Y||Order|2|F-;N1>1;N1>0;F=;C2;');
        Observer.Expect('o.s3.walk', 'N:Y:6:F=;C6;~F:Y:2:F=;C2;~N:Y:6:F=;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:C0;C0;F=;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('n.s0.open', 'F=><;C0;C0;');
        Observer.Expect('n.s0.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;F=;C1;');
        Observer.Expect('n.s0.set', 'Y||<>1|1|F-;N1>1;N1>1;N1>1;N1>0;F=;C1;');
        Observer.Expect('n.s0.walk', 'N:Y:3:F=;C3;~F:Y:1:F=;C1;~N:Y:3:F=;C3;~N:Y:4:F=;C4;~N:Y:5:F=;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~L:Y:5:C0;C0;F=;C5;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('n.s2.open', 'F=><;C0;C0;');
        Observer.Expect('n.s2.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;F=;C1;');
        Observer.Expect('n.s2.go', 'G2:Y:2:F=;C2;~');
        Observer.Expect('n.s2.set', 'Y||<>1|1|F-;N1>1;N1>1;N1>1;N1>0;F=;C1;');
        Observer.Expect('n.s2.walk', 'N:Y:3:F=;C3;~F:Y:1:F=;C1;~N:Y:3:F=;C3;~N:Y:4:F=;C4;~N:Y:5:F=;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~L:Y:5:C0;C0;F=;C5;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('n.s3.open', 'F=><;C0;C0;');
        Observer.Expect('n.s3.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;F=;C1;');
        Observer.Expect('n.s3.go', 'G3:Y:3:F=;C2;F=;C3;~');
        Observer.Expect('n.s3.set', 'Y||<>1|1|F-;N1>1;N1>1;N1>1;N1>0;F=;C1;');
        Observer.Expect('n.s3.walk', 'N:Y:3:F=;C3;~F:Y:1:F=;C1;~N:Y:3:F=;C3;~N:Y:4:F=;C4;~N:Y:5:F=;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~L:Y:5:C0;C0;F=;C5;~N:Y:0:C0;~N:N:0:~');
        Observer.Verify();
    end;

    [Test]
    procedure Land_WTfnac_Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WTfnac('Edit', 'land', 'o.s0.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'land', 'o.s2.', 'Order', 2);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'land', 'o.s3.', 'Order', 3);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'land', 'n.s0.', '<>Order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'land', 'n.s2.', '<>Order', 2);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'land', 'n.s3.', '<>Order', 3);
        Log.Flush(Observer);
        Observer.Expect('o.s0.open', 'F=><;C0;C0;');
        Observer.Expect('o.s0.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('o.s0.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;A2;F=;A2;C2;');
        Observer.Expect('o.s0.walk', 'N:Y:6:A6;F=;A6;C6;~F:Y:2:A2;F=;A2;C2;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:C0;C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('o.s2.open', 'F=><;C0;C0;');
        Observer.Expect('o.s2.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('o.s2.go', 'G2:Y:2:A2;F=;A2;C2;~');
        Observer.Expect('o.s2.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;A2;F=;A2;C2;');
        Observer.Expect('o.s2.walk', 'N:Y:6:A6;F=;A6;C6;~F:Y:2:A2;F=;A2;C2;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:C0;C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('o.s3.open', 'F=><;C0;C0;');
        Observer.Expect('o.s3.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('o.s3.go', 'G3:Y:3:A2;F=;A2;C2;A3;F=;A3;C3;~');
        Observer.Expect('o.s3.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;A2;F=;A2;C2;');
        Observer.Expect('o.s3.walk', 'N:Y:6:A6;F=;A6;C6;~F:Y:2:A2;F=;A2;C2;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:C0;C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('n.s0.open', 'F=><;C0;C0;');
        Observer.Expect('n.s0.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('n.s0.set', 'Y||<>1|1|F-;A1;N1>1;A3;N1>1;A4;N1>1;A5;N1>0;A1;F=;A1;C1;');
        Observer.Expect('n.s0.walk', 'N:Y:3:A3;F=;A3;C3;~F:Y:1:A1;F=;A1;C1;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~L:Y:5:C0;C0;A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('n.s2.open', 'F=><;C0;C0;');
        Observer.Expect('n.s2.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('n.s2.go', 'G2:Y:2:A2;F=;A2;C2;~');
        Observer.Expect('n.s2.set', 'Y||<>1|1|F-;A1;N1>1;A3;N1>1;A4;N1>1;A5;N1>0;A1;F=;A1;C1;');
        Observer.Expect('n.s2.walk', 'N:Y:3:A3;F=;A3;C3;~F:Y:1:A1;F=;A1;C1;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~L:Y:5:C0;C0;A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('n.s3.open', 'F=><;C0;C0;');
        Observer.Expect('n.s3.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('n.s3.go', 'G3:Y:3:A2;F=;A2;C2;A3;F=;A3;C3;~');
        Observer.Expect('n.s3.set', 'Y||<>1|1|F-;A1;N1>1;A3;N1>1;A4;N1>1;A5;N1>0;A1;F=;A1;C1;');
        Observer.Expect('n.s3.walk', 'N:Y:3:A3;F=;A3;C3;~F:Y:1:A1;F=;A1;C1;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~L:Y:5:C0;C0;A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~');
        Observer.Verify();
    end;

    [Test]
    procedure Land_WTfnac_View()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WTfnac('View', 'land', 'o.s0.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfnac('View', 'land', 'o.s2.', 'Order', 2);
        Log.SetRows(6);
        Run_WTfnac('View', 'land', 'o.s3.', 'Order', 3);
        Log.SetRows(6);
        Run_WTfnac('View', 'land', 'n.s0.', '<>Order', 0);
        Log.SetRows(6);
        Run_WTfnac('View', 'land', 'n.s2.', '<>Order', 2);
        Log.SetRows(6);
        Run_WTfnac('View', 'land', 'n.s3.', '<>Order', 3);
        Log.Flush(Observer);
        Observer.Expect('o.s0.open', 'F=><;C0;C0;');
        Observer.Expect('o.s0.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('o.s0.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;A2;F=;A2;C2;');
        Observer.Expect('o.s0.walk', 'N:Y:6:A6;F=;A6;C6;~F:Y:2:A2;F=;A2;C2;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:C0;C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('o.s2.open', 'F=><;C0;C0;');
        Observer.Expect('o.s2.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('o.s2.go', 'G2:Y:2:A2;F=;A2;C2;~');
        Observer.Expect('o.s2.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;A2;F=;A2;C2;');
        Observer.Expect('o.s2.walk', 'N:Y:6:A6;F=;A6;C6;~F:Y:2:A2;F=;A2;C2;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:C0;C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('o.s3.open', 'F=><;C0;C0;');
        Observer.Expect('o.s3.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('o.s3.go', 'G3:Y:3:A2;F=;A2;C2;A3;F=;A3;C3;~');
        Observer.Expect('o.s3.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;A2;F=;A2;C2;');
        Observer.Expect('o.s3.walk', 'N:Y:6:A6;F=;A6;C6;~F:Y:2:A2;F=;A2;C2;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:C0;C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('n.s0.open', 'F=><;C0;C0;');
        Observer.Expect('n.s0.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('n.s0.set', 'Y||<>1|1|F-;A1;N1>1;A3;N1>1;A4;N1>1;A5;N1>0;A1;F=;A1;C1;');
        Observer.Expect('n.s0.walk', 'N:Y:3:A3;F=;A3;C3;~F:Y:1:A1;F=;A1;C1;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~L:Y:5:C0;C0;A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('n.s2.open', 'F=><;C0;C0;');
        Observer.Expect('n.s2.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('n.s2.go', 'G2:Y:2:A2;F=;A2;C2;~');
        Observer.Expect('n.s2.set', 'Y||<>1|1|F-;A1;N1>1;A3;N1>1;A4;N1>1;A5;N1>0;A1;F=;A1;C1;');
        Observer.Expect('n.s2.walk', 'N:Y:3:A3;F=;A3;C3;~F:Y:1:A1;F=;A1;C1;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~L:Y:5:C0;C0;A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('n.s3.open', 'F=><;C0;C0;');
        Observer.Expect('n.s3.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('n.s3.go', 'G3:Y:3:A2;F=;A2;C2;A3;F=;A3;C3;~');
        Observer.Expect('n.s3.set', 'Y||<>1|1|F-;A1;N1>1;A3;N1>1;A4;N1>1;A5;N1>0;A1;F=;A1;C1;');
        Observer.Expect('n.s3.walk', 'N:Y:3:A3;F=;A3;C3;~F:Y:1:A1;F=;A1;C1;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~L:Y:5:C0;C0;A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~');
        Observer.Verify();
    end;

    [Test]
    procedure Land_WDfn___Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WDfn__('Edit', 'land', 'o.s0.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfn__('Edit', 'land', 'o.s2.', 'Order', 2);
        Log.SetRows(6);
        Run_WDfn__('Edit', 'land', 'o.s3.', 'Order', 3);
        Log.SetRows(6);
        Run_WDfn__('Edit', 'land', 'n.s0.', '<>Order', 0);
        Log.SetRows(6);
        Run_WDfn__('Edit', 'land', 'n.s2.', '<>Order', 2);
        Log.SetRows(6);
        Run_WDfn__('Edit', 'land', 'n.s3.', '<>Order', 3);
        Log.Flush(Observer);
        Observer.Expect('o.s0.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('o.s0.set', 'Y||Order|2|F-;N1>1;N1>0;');
        Observer.Expect('o.s0.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('o.s2.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('o.s2.go', 'G2:Y:2:~');
        Observer.Expect('o.s2.set', 'Y||Order|2|F-;N1>1;N1>0;');
        Observer.Expect('o.s2.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('o.s3.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('o.s3.go', 'G3:Y:3:~');
        Observer.Expect('o.s3.set', 'Y||Order|2|F-;N1>1;N1>0;');
        Observer.Expect('o.s3.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('n.s0.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('n.s0.set', 'Y||<>1|1|F-;N1>1;N1>1;N1>1;N1>0;');
        Observer.Expect('n.s0.walk', 'N:Y:3:~F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('n.s2.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('n.s2.go', 'G2:Y:2:~');
        Observer.Expect('n.s2.set', 'Y||<>1|1|F-;N1>1;N1>1;N1>1;N1>0;');
        Observer.Expect('n.s2.walk', 'N:Y:3:~F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('n.s3.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('n.s3.go', 'G3:Y:3:~');
        Observer.Expect('n.s3.set', 'Y||<>1|1|F-;N1>1;N1>1;N1>1;N1>0;');
        Observer.Expect('n.s3.walk', 'N:Y:3:~F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Verify();
    end;

    [Test]
    procedure Land_WDfn___View()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WDfn__('View', 'land', 'o.s0.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfn__('View', 'land', 'o.s2.', 'Order', 2);
        Log.SetRows(6);
        Run_WDfn__('View', 'land', 'o.s3.', 'Order', 3);
        Log.SetRows(6);
        Run_WDfn__('View', 'land', 'n.s0.', '<>Order', 0);
        Log.SetRows(6);
        Run_WDfn__('View', 'land', 'n.s2.', '<>Order', 2);
        Log.SetRows(6);
        Run_WDfn__('View', 'land', 'n.s3.', '<>Order', 3);
        Log.Flush(Observer);
        Observer.Expect('o.s0.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('o.s0.set', 'Y||Order|2|F-;N1>1;N1>0;');
        Observer.Expect('o.s0.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('o.s2.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('o.s2.go', 'G2:Y:2:~');
        Observer.Expect('o.s2.set', 'Y||Order|2|F-;N1>1;N1>0;');
        Observer.Expect('o.s2.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('o.s3.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('o.s3.go', 'G3:Y:3:~');
        Observer.Expect('o.s3.set', 'Y||Order|2|F-;N1>1;N1>0;');
        Observer.Expect('o.s3.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('n.s0.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('n.s0.set', 'Y||<>1|1|F-;N1>1;N1>1;N1>1;N1>0;');
        Observer.Expect('n.s0.walk', 'N:Y:3:~F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('n.s2.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('n.s2.go', 'G2:Y:2:~');
        Observer.Expect('n.s2.set', 'Y||<>1|1|F-;N1>1;N1>1;N1>1;N1>0;');
        Observer.Expect('n.s2.walk', 'N:Y:3:~F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('n.s3.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('n.s3.go', 'G3:Y:3:~');
        Observer.Expect('n.s3.set', 'Y||<>1|1|F-;N1>1;N1>1;N1>1;N1>0;');
        Observer.Expect('n.s3.walk', 'N:Y:3:~F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Verify();
    end;

    [Test]
    procedure Land_WDfna__Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WDfna_('Edit', 'land', 'o.s0.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfna_('Edit', 'land', 'o.s2.', 'Order', 2);
        Log.SetRows(6);
        Run_WDfna_('Edit', 'land', 'o.s3.', 'Order', 3);
        Log.SetRows(6);
        Run_WDfna_('Edit', 'land', 'n.s0.', '<>Order', 0);
        Log.SetRows(6);
        Run_WDfna_('Edit', 'land', 'n.s2.', '<>Order', 2);
        Log.SetRows(6);
        Run_WDfna_('Edit', 'land', 'n.s3.', '<>Order', 3);
        Log.Flush(Observer);
        Observer.Expect('o.s0.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;');
        Observer.Expect('o.s0.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;');
        Observer.Expect('o.s0.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('o.s2.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;');
        Observer.Expect('o.s2.go', 'G2:Y:2:~');
        Observer.Expect('o.s2.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;');
        Observer.Expect('o.s2.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('o.s3.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;');
        Observer.Expect('o.s3.go', 'G3:Y:3:~');
        Observer.Expect('o.s3.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;');
        Observer.Expect('o.s3.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('n.s0.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;');
        Observer.Expect('n.s0.set', 'Y||<>1|1|F-;A1;N1>1;A3;N1>1;A4;N1>1;A5;N1>0;');
        Observer.Expect('n.s0.walk', 'N:Y:3:~F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('n.s2.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;');
        Observer.Expect('n.s2.go', 'G2:Y:2:~');
        Observer.Expect('n.s2.set', 'Y||<>1|1|F-;A1;N1>1;A3;N1>1;A4;N1>1;A5;N1>0;');
        Observer.Expect('n.s2.walk', 'N:Y:3:~F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('n.s3.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;');
        Observer.Expect('n.s3.go', 'G3:Y:3:~');
        Observer.Expect('n.s3.set', 'Y||<>1|1|F-;A1;N1>1;A3;N1>1;A4;N1>1;A5;N1>0;');
        Observer.Expect('n.s3.walk', 'N:Y:3:~F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Verify();
    end;

    [Test]
    procedure Land_WDfna__View()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WDfna_('View', 'land', 'o.s0.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfna_('View', 'land', 'o.s2.', 'Order', 2);
        Log.SetRows(6);
        Run_WDfna_('View', 'land', 'o.s3.', 'Order', 3);
        Log.SetRows(6);
        Run_WDfna_('View', 'land', 'n.s0.', '<>Order', 0);
        Log.SetRows(6);
        Run_WDfna_('View', 'land', 'n.s2.', '<>Order', 2);
        Log.SetRows(6);
        Run_WDfna_('View', 'land', 'n.s3.', '<>Order', 3);
        Log.Flush(Observer);
        Observer.Expect('o.s0.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;');
        Observer.Expect('o.s0.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;');
        Observer.Expect('o.s0.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('o.s2.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;');
        Observer.Expect('o.s2.go', 'G2:Y:2:~');
        Observer.Expect('o.s2.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;');
        Observer.Expect('o.s2.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('o.s3.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;');
        Observer.Expect('o.s3.go', 'G3:Y:3:~');
        Observer.Expect('o.s3.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;');
        Observer.Expect('o.s3.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('n.s0.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;');
        Observer.Expect('n.s0.set', 'Y||<>1|1|F-;A1;N1>1;A3;N1>1;A4;N1>1;A5;N1>0;');
        Observer.Expect('n.s0.walk', 'N:Y:3:~F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('n.s2.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;');
        Observer.Expect('n.s2.go', 'G2:Y:2:~');
        Observer.Expect('n.s2.set', 'Y||<>1|1|F-;A1;N1>1;A3;N1>1;A4;N1>1;A5;N1>0;');
        Observer.Expect('n.s2.walk', 'N:Y:3:~F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('n.s3.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;');
        Observer.Expect('n.s3.go', 'G3:Y:3:~');
        Observer.Expect('n.s3.set', 'Y||<>1|1|F-;A1;N1>1;A3;N1>1;A4;N1>1;A5;N1>0;');
        Observer.Expect('n.s3.walk', 'N:Y:3:~F:Y:1:~N:Y:3:~N:Y:4:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Verify();
    end;

    [Test]
    procedure Land_WDfn_c_Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WDfn_c('Edit', 'land', 'o.s0.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfn_c('Edit', 'land', 'o.s2.', 'Order', 2);
        Log.SetRows(6);
        Run_WDfn_c('Edit', 'land', 'o.s3.', 'Order', 3);
        Log.SetRows(6);
        Run_WDfn_c('Edit', 'land', 'n.s0.', '<>Order', 0);
        Log.SetRows(6);
        Run_WDfn_c('Edit', 'land', 'n.s2.', '<>Order', 2);
        Log.SetRows(6);
        Run_WDfn_c('Edit', 'land', 'n.s3.', '<>Order', 3);
        Log.Flush(Observer);
        Observer.Expect('o.s0.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;F=;C1;');
        Observer.Expect('o.s0.set', 'Y||Order|2|F-;N1>1;N1>0;F=;C2;');
        Observer.Expect('o.s0.walk', 'N:Y:6:F=;C6;~F:Y:2:F=;C2;~N:Y:6:F=;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:C0;C0;F=;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('o.s2.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;F=;C1;');
        Observer.Expect('o.s2.go', 'G2:Y:2:F=;C2;~');
        Observer.Expect('o.s2.set', 'Y||Order|2|F-;N1>1;N1>0;F=;C2;');
        Observer.Expect('o.s2.walk', 'N:Y:6:F=;C6;~F:Y:2:F=;C2;~N:Y:6:F=;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:C0;C0;F=;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('o.s3.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;F=;C1;');
        Observer.Expect('o.s3.go', 'G3:Y:3:F=;C2;F=;C3;~');
        Observer.Expect('o.s3.set', 'Y||Order|2|F-;N1>1;N1>0;F=;C2;');
        Observer.Expect('o.s3.walk', 'N:Y:6:F=;C6;~F:Y:2:F=;C2;~N:Y:6:F=;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:C0;C0;F=;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('n.s0.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;F=;C1;');
        Observer.Expect('n.s0.set', 'Y||<>1|1|F-;N1>1;N1>1;N1>1;N1>0;F=;C1;');
        Observer.Expect('n.s0.walk', 'N:Y:3:F=;C3;~F:Y:1:F=;C1;~N:Y:3:F=;C3;~N:Y:4:F=;C4;~N:Y:5:F=;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~L:Y:5:C0;C0;F=;C5;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('n.s2.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;F=;C1;');
        Observer.Expect('n.s2.go', 'G2:Y:2:F=;C2;~');
        Observer.Expect('n.s2.set', 'Y||<>1|1|F-;N1>1;N1>1;N1>1;N1>0;F=;C1;');
        Observer.Expect('n.s2.walk', 'N:Y:3:F=;C3;~F:Y:1:F=;C1;~N:Y:3:F=;C3;~N:Y:4:F=;C4;~N:Y:5:F=;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~L:Y:5:C0;C0;F=;C5;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('n.s3.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;F=;C1;');
        Observer.Expect('n.s3.go', 'G3:Y:3:F=;C2;F=;C3;~');
        Observer.Expect('n.s3.set', 'Y||<>1|1|F-;N1>1;N1>1;N1>1;N1>0;F=;C1;');
        Observer.Expect('n.s3.walk', 'N:Y:3:F=;C3;~F:Y:1:F=;C1;~N:Y:3:F=;C3;~N:Y:4:F=;C4;~N:Y:5:F=;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~L:Y:5:C0;C0;F=;C5;~N:Y:0:C0;~N:N:0:~');
        Observer.Verify();
    end;

    [Test]
    procedure Land_WDfn_c_View()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WDfn_c('View', 'land', 'o.s0.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfn_c('View', 'land', 'o.s2.', 'Order', 2);
        Log.SetRows(6);
        Run_WDfn_c('View', 'land', 'o.s3.', 'Order', 3);
        Log.SetRows(6);
        Run_WDfn_c('View', 'land', 'n.s0.', '<>Order', 0);
        Log.SetRows(6);
        Run_WDfn_c('View', 'land', 'n.s2.', '<>Order', 2);
        Log.SetRows(6);
        Run_WDfn_c('View', 'land', 'n.s3.', '<>Order', 3);
        Log.Flush(Observer);
        Observer.Expect('o.s0.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;F=;C1;');
        Observer.Expect('o.s0.set', 'Y||Order|2|F-;N1>1;N1>0;F=;C2;');
        Observer.Expect('o.s0.walk', 'N:Y:6:F=;C6;~F:Y:2:F=;C2;~N:Y:6:F=;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:C0;C0;F=;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('o.s2.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;F=;C1;');
        Observer.Expect('o.s2.go', 'G2:Y:2:F=;C2;~');
        Observer.Expect('o.s2.set', 'Y||Order|2|F-;N1>1;N1>0;F=;C2;');
        Observer.Expect('o.s2.walk', 'N:Y:6:F=;C6;~F:Y:2:F=;C2;~N:Y:6:F=;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:C0;C0;F=;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('o.s3.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;F=;C1;');
        Observer.Expect('o.s3.go', 'G3:Y:3:F=;C2;F=;C3;~');
        Observer.Expect('o.s3.set', 'Y||Order|2|F-;N1>1;N1>0;F=;C2;');
        Observer.Expect('o.s3.walk', 'N:Y:6:F=;C6;~F:Y:2:F=;C2;~N:Y:6:F=;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:C0;C0;F=;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('n.s0.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;F=;C1;');
        Observer.Expect('n.s0.set', 'Y||<>1|1|F-;N1>1;N1>1;N1>1;N1>0;F=;C1;');
        Observer.Expect('n.s0.walk', 'N:Y:3:F=;C3;~F:Y:1:F=;C1;~N:Y:3:F=;C3;~N:Y:4:F=;C4;~N:Y:5:F=;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~L:Y:5:C0;C0;F=;C5;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('n.s2.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;F=;C1;');
        Observer.Expect('n.s2.go', 'G2:Y:2:F=;C2;~');
        Observer.Expect('n.s2.set', 'Y||<>1|1|F-;N1>1;N1>1;N1>1;N1>0;F=;C1;');
        Observer.Expect('n.s2.walk', 'N:Y:3:F=;C3;~F:Y:1:F=;C1;~N:Y:3:F=;C3;~N:Y:4:F=;C4;~N:Y:5:F=;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~L:Y:5:C0;C0;F=;C5;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('n.s3.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;F=;C1;');
        Observer.Expect('n.s3.go', 'G3:Y:3:F=;C2;F=;C3;~');
        Observer.Expect('n.s3.set', 'Y||<>1|1|F-;N1>1;N1>1;N1>1;N1>0;F=;C1;');
        Observer.Expect('n.s3.walk', 'N:Y:3:F=;C3;~F:Y:1:F=;C1;~N:Y:3:F=;C3;~N:Y:4:F=;C4;~N:Y:5:F=;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~L:Y:5:C0;C0;F=;C5;~N:Y:0:C0;~N:N:0:~');
        Observer.Verify();
    end;

    [Test]
    procedure Land_WDfnac_Edit()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WDfnac('Edit', 'land', 'o.s0.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'land', 'o.s2.', 'Order', 2);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'land', 'o.s3.', 'Order', 3);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'land', 'n.s0.', '<>Order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'land', 'n.s2.', '<>Order', 2);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'land', 'n.s3.', '<>Order', 3);
        Log.Flush(Observer);
        Observer.Expect('o.s0.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('o.s0.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;A2;F=;A2;C2;');
        Observer.Expect('o.s0.walk', 'N:Y:6:A6;F=;A6;C6;~F:Y:2:A2;F=;A2;C2;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:C0;C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('o.s2.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('o.s2.go', 'G2:Y:2:A2;F=;A2;C2;~');
        Observer.Expect('o.s2.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;A2;F=;A2;C2;');
        Observer.Expect('o.s2.walk', 'N:Y:6:A6;F=;A6;C6;~F:Y:2:A2;F=;A2;C2;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:C0;C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('o.s3.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('o.s3.go', 'G3:Y:3:A2;F=;A2;C2;A3;F=;A3;C3;~');
        Observer.Expect('o.s3.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;A2;F=;A2;C2;');
        Observer.Expect('o.s3.walk', 'N:Y:6:A6;F=;A6;C6;~F:Y:2:A2;F=;A2;C2;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:C0;C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('n.s0.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('n.s0.set', 'Y||<>1|1|F-;A1;N1>1;A3;N1>1;A4;N1>1;A5;N1>0;A1;F=;A1;C1;');
        Observer.Expect('n.s0.walk', 'N:Y:3:A3;F=;A3;C3;~F:Y:1:A1;F=;A1;C1;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~L:Y:5:C0;C0;A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('n.s2.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('n.s2.go', 'G2:Y:2:A2;F=;A2;C2;~');
        Observer.Expect('n.s2.set', 'Y||<>1|1|F-;A1;N1>1;A3;N1>1;A4;N1>1;A5;N1>0;A1;F=;A1;C1;');
        Observer.Expect('n.s2.walk', 'N:Y:3:A3;F=;A3;C3;~F:Y:1:A1;F=;A1;C1;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~L:Y:5:C0;C0;A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('n.s3.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('n.s3.go', 'G3:Y:3:A2;F=;A2;C2;A3;F=;A3;C3;~');
        Observer.Expect('n.s3.set', 'Y||<>1|1|F-;A1;N1>1;A3;N1>1;A4;N1>1;A5;N1>0;A1;F=;A1;C1;');
        Observer.Expect('n.s3.walk', 'N:Y:3:A3;F=;A3;C3;~F:Y:1:A1;F=;A1;C1;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~L:Y:5:C0;C0;A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~');
        Observer.Verify();
    end;

    [Test]
    procedure Land_WDfnac_View()
    begin
        Log.Reset();
        Log.SetRows(6);
        Run_WDfnac('View', 'land', 'o.s0.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfnac('View', 'land', 'o.s2.', 'Order', 2);
        Log.SetRows(6);
        Run_WDfnac('View', 'land', 'o.s3.', 'Order', 3);
        Log.SetRows(6);
        Run_WDfnac('View', 'land', 'n.s0.', '<>Order', 0);
        Log.SetRows(6);
        Run_WDfnac('View', 'land', 'n.s2.', '<>Order', 2);
        Log.SetRows(6);
        Run_WDfnac('View', 'land', 'n.s3.', '<>Order', 3);
        Log.Flush(Observer);
        Observer.Expect('o.s0.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('o.s0.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;A2;F=;A2;C2;');
        Observer.Expect('o.s0.walk', 'N:Y:6:A6;F=;A6;C6;~F:Y:2:A2;F=;A2;C2;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:C0;C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('o.s2.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('o.s2.go', 'G2:Y:2:A2;F=;A2;C2;~');
        Observer.Expect('o.s2.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;A2;F=;A2;C2;');
        Observer.Expect('o.s2.walk', 'N:Y:6:A6;F=;A6;C6;~F:Y:2:A2;F=;A2;C2;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:C0;C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('o.s3.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('o.s3.go', 'G3:Y:3:A2;F=;A2;C2;A3;F=;A3;C3;~');
        Observer.Expect('o.s3.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;A2;F=;A2;C2;');
        Observer.Expect('o.s3.walk', 'N:Y:6:A6;F=;A6;C6;~F:Y:2:A2;F=;A2;C2;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:C0;C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('n.s0.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('n.s0.set', 'Y||<>1|1|F-;A1;N1>1;A3;N1>1;A4;N1>1;A5;N1>0;A1;F=;A1;C1;');
        Observer.Expect('n.s0.walk', 'N:Y:3:A3;F=;A3;C3;~F:Y:1:A1;F=;A1;C1;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~L:Y:5:C0;C0;A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('n.s2.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('n.s2.go', 'G2:Y:2:A2;F=;A2;C2;~');
        Observer.Expect('n.s2.set', 'Y||<>1|1|F-;A1;N1>1;A3;N1>1;A4;N1>1;A5;N1>0;A1;F=;A1;C1;');
        Observer.Expect('n.s2.walk', 'N:Y:3:A3;F=;A3;C3;~F:Y:1:A1;F=;A1;C1;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~L:Y:5:C0;C0;A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('n.s3.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('n.s3.go', 'G3:Y:3:A2;F=;A2;C2;A3;F=;A3;C3;~');
        Observer.Expect('n.s3.set', 'Y||<>1|1|F-;A1;N1>1;A3;N1>1;A4;N1>1;A5;N1>0;A1;F=;A1;C1;');
        Observer.Expect('n.s3.walk', 'N:Y:3:A3;F=;A3;C3;~F:Y:1:A1;F=;A1;C1;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~N:Y:5:A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~L:Y:5:C0;C0;A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_WT_____Edit()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WT____('Edit', 'fill', 'r1.fill.', '', 0);
        Log.SetRows(1);
        Run_WT____('Edit', 'land', 'r1.landO.', 'Order', 0);
        Log.SetRows(1);
        Run_WT____('Edit', 'land', 'r1.landQ.', 'Quote', 0);
        Log.SetRows(1);
        Run_WT____('Edit', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WT____('Edit', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WT____('Edit', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WT____('Edit', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WT____('Edit', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WT____('Edit', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WT____('Edit', 'fill', 'r19.fill.', '', 0);
        Log.SetRows(19);
        Run_WT____('Edit', 'land', 'r19.landO.', 'Order', 0);
        Log.SetRows(19);
        Run_WT____('Edit', 'land', 'r19.landQ.', 'Quote', 0);
        Log.SetRows(19);
        Run_WT____('Edit', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WT____('Edit', 'fill', 'r20.fill.', '', 0);
        Log.SetRows(20);
        Run_WT____('Edit', 'land', 'r20.landO.', 'Order', 0);
        Log.SetRows(20);
        Run_WT____('Edit', 'land', 'r20.landQ.', 'Quote', 0);
        Log.SetRows(20);
        Run_WT____('Edit', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r1.fill.open', '');
        Observer.Expect('r1.fill.fill', '');
        Observer.Expect('r1.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r1.landO.open', '');
        Observer.Expect('r1.landO.fill', '');
        Observer.Expect('r1.landO.set', 'Y||Order|0|');
        Observer.Expect('r1.landO.walk', 'N:N:0:~F:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('r1.landQ.open', '');
        Observer.Expect('r1.landQ.fill', '');
        Observer.Expect('r1.landQ.set', 'Y||Quote|1|');
        Observer.Expect('r1.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r1.blank.open', '');
        Observer.Expect('r1.blank.fill', '');
        Observer.Expect('r1.blank.walk', 'C:Y:1:~L:Y:1:~N:Y:0:~N:N:0:~P:Y:1:~P:N:1:~');
        Observer.Expect('r2.fill.open', '');
        Observer.Expect('r2.fill.fill', '');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', '');
        Observer.Expect('r2.landO.fill', '');
        Observer.Expect('r2.landO.set', 'Y||Order|2|');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landQ.open', '');
        Observer.Expect('r2.landQ.fill', '');
        Observer.Expect('r2.landQ.set', 'Y||Quote|1|');
        Observer.Expect('r2.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', '');
        Observer.Expect('r2.blank.fill', '');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', '');
        Observer.Expect('r6.fill.fill', '');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', '');
        Observer.Expect('r6.landO.fill', '');
        Observer.Expect('r6.landO.set', 'Y||Order|2|');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landQ.open', '');
        Observer.Expect('r6.landQ.fill', '');
        Observer.Expect('r6.landQ.set', 'Y||Quote|1|');
        Observer.Expect('r6.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', '');
        Observer.Expect('r6.blank.fill', '');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Expect('r19.fill.open', '');
        Observer.Expect('r19.fill.fill', '');
        Observer.Expect('r19.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:19:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.landO.open', '');
        Observer.Expect('r19.landO.fill', '');
        Observer.Expect('r19.landO.set', 'Y||Order|2|');
        Observer.Expect('r19.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:10:~N:Y:14:~N:Y:18:~N:Y:0:~N:N:0:~L:Y:18:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.landQ.open', '');
        Observer.Expect('r19.landQ.fill', '');
        Observer.Expect('r19.landQ.set', 'Y||Quote|1|');
        Observer.Expect('r19.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:9:~N:Y:13:~N:Y:17:~N:Y:0:~N:N:0:~L:Y:17:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.blank.open', '');
        Observer.Expect('r19.blank.fill', '');
        Observer.Expect('r19.blank.walk', 'C:Y:1:~L:Y:19:~N:Y:0:~N:N:0:~P:Y:19:~P:Y:18:~');
        Observer.Expect('r20.fill.open', '');
        Observer.Expect('r20.fill.fill', '');
        Observer.Expect('r20.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:20:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.landO.open', '');
        Observer.Expect('r20.landO.fill', '');
        Observer.Expect('r20.landO.set', 'Y||Order|2|');
        Observer.Expect('r20.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:10:~N:Y:14:~N:Y:18:~N:Y:0:~N:N:0:~L:Y:18:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.landQ.open', '');
        Observer.Expect('r20.landQ.fill', '');
        Observer.Expect('r20.landQ.set', 'Y||Quote|1|');
        Observer.Expect('r20.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:9:~N:Y:13:~N:Y:17:~N:Y:0:~N:N:0:~L:Y:17:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.blank.open', '');
        Observer.Expect('r20.blank.fill', '');
        Observer.Expect('r20.blank.walk', 'C:Y:1:~L:Y:20:~N:Y:0:~N:N:0:~P:Y:20:~P:Y:19:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_WT_____View()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WT____('View', 'fill', 'r1.fill.', '', 0);
        Log.SetRows(1);
        Run_WT____('View', 'land', 'r1.landO.', 'Order', 0);
        Log.SetRows(1);
        Run_WT____('View', 'land', 'r1.landQ.', 'Quote', 0);
        Log.SetRows(1);
        Run_WT____('View', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WT____('View', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WT____('View', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WT____('View', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WT____('View', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WT____('View', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WT____('View', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WT____('View', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WT____('View', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WT____('View', 'fill', 'r19.fill.', '', 0);
        Log.SetRows(19);
        Run_WT____('View', 'land', 'r19.landO.', 'Order', 0);
        Log.SetRows(19);
        Run_WT____('View', 'land', 'r19.landQ.', 'Quote', 0);
        Log.SetRows(19);
        Run_WT____('View', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WT____('View', 'fill', 'r20.fill.', '', 0);
        Log.SetRows(20);
        Run_WT____('View', 'land', 'r20.landO.', 'Order', 0);
        Log.SetRows(20);
        Run_WT____('View', 'land', 'r20.landQ.', 'Quote', 0);
        Log.SetRows(20);
        Run_WT____('View', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r1.fill.open', '');
        Observer.Expect('r1.fill.fill', '');
        Observer.Expect('r1.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r1.landO.open', '');
        Observer.Expect('r1.landO.fill', '');
        Observer.Expect('r1.landO.set', 'Y||Order|0|');
        Observer.Expect('r1.landO.walk', 'N:N:0:~F:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('r1.landQ.open', '');
        Observer.Expect('r1.landQ.fill', '');
        Observer.Expect('r1.landQ.set', 'Y||Quote|1|');
        Observer.Expect('r1.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r1.blank.open', '');
        Observer.Expect('r1.blank.fill', '');
        Observer.Expect('r1.blank.walk', 'C:Y:1:~L:Y:1:~N:Y:0:~N:N:0:~P:Y:1:~P:N:1:~');
        Observer.Expect('r2.fill.open', '');
        Observer.Expect('r2.fill.fill', '');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', '');
        Observer.Expect('r2.landO.fill', '');
        Observer.Expect('r2.landO.set', 'Y||Order|2|');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landQ.open', '');
        Observer.Expect('r2.landQ.fill', '');
        Observer.Expect('r2.landQ.set', 'Y||Quote|1|');
        Observer.Expect('r2.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', '');
        Observer.Expect('r2.blank.fill', '');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', '');
        Observer.Expect('r6.fill.fill', '');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', '');
        Observer.Expect('r6.landO.fill', '');
        Observer.Expect('r6.landO.set', 'Y||Order|2|');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landQ.open', '');
        Observer.Expect('r6.landQ.fill', '');
        Observer.Expect('r6.landQ.set', 'Y||Quote|1|');
        Observer.Expect('r6.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', '');
        Observer.Expect('r6.blank.fill', '');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Expect('r19.fill.open', '');
        Observer.Expect('r19.fill.fill', '');
        Observer.Expect('r19.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:19:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.landO.open', '');
        Observer.Expect('r19.landO.fill', '');
        Observer.Expect('r19.landO.set', 'Y||Order|2|');
        Observer.Expect('r19.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:10:~N:Y:14:~N:Y:18:~N:Y:0:~N:N:0:~L:Y:18:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.landQ.open', '');
        Observer.Expect('r19.landQ.fill', '');
        Observer.Expect('r19.landQ.set', 'Y||Quote|1|');
        Observer.Expect('r19.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:9:~N:Y:13:~N:Y:17:~N:Y:0:~N:N:0:~L:Y:17:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.blank.open', '');
        Observer.Expect('r19.blank.fill', '');
        Observer.Expect('r19.blank.walk', 'C:Y:1:~L:Y:19:~N:Y:0:~N:N:0:~P:Y:19:~P:Y:18:~');
        Observer.Expect('r20.fill.open', '');
        Observer.Expect('r20.fill.fill', '');
        Observer.Expect('r20.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:20:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.landO.open', '');
        Observer.Expect('r20.landO.fill', '');
        Observer.Expect('r20.landO.set', 'Y||Order|2|');
        Observer.Expect('r20.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:10:~N:Y:14:~N:Y:18:~N:Y:0:~N:N:0:~L:Y:18:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.landQ.open', '');
        Observer.Expect('r20.landQ.fill', '');
        Observer.Expect('r20.landQ.set', 'Y||Quote|1|');
        Observer.Expect('r20.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:9:~N:Y:13:~N:Y:17:~N:Y:0:~N:N:0:~L:Y:17:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.blank.open', '');
        Observer.Expect('r20.blank.fill', '');
        Observer.Expect('r20.blank.walk', 'C:Y:1:~L:Y:20:~N:Y:0:~N:N:0:~P:Y:20:~P:Y:19:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_WT_____New()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_WT____('New', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WT____('New', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WT____('New', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WT____('New', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WT____('New', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WT____('New', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WT____('New', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WT____('New', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r2.landO.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r2.landQ.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r2.blank.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r6.fill.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r6.landO.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r6.landQ.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r6.blank.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Verify();
    end;

    [Test]
    procedure Route_WT_____Trap()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_WT____('Trap', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WT____('Trap', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WT____('Trap', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WT____('Trap', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WT____('Trap', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WT____('Trap', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WT____('Trap', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WT____('Trap', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', '');
        Observer.Expect('r2.fill.fill', '');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', '');
        Observer.Expect('r2.landO.fill', '');
        Observer.Expect('r2.landO.set', 'Y||Order|2|');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landQ.open', '');
        Observer.Expect('r2.landQ.fill', '');
        Observer.Expect('r2.landQ.set', 'Y||Quote|1|');
        Observer.Expect('r2.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', '');
        Observer.Expect('r2.blank.fill', '');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', '');
        Observer.Expect('r6.fill.fill', '');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', '');
        Observer.Expect('r6.landO.fill', '');
        Observer.Expect('r6.landO.set', 'Y||Order|2|');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landQ.open', '');
        Observer.Expect('r6.landQ.fill', '');
        Observer.Expect('r6.landQ.set', 'Y||Quote|1|');
        Observer.Expect('r6.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', '');
        Observer.Expect('r6.blank.fill', '');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal_WT____')]
    procedure Route_WT_____Modal()
    begin
        Log.Reset();
        Log.SetRows(2);
        RunM_WT____('fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        RunM_WT____('land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        RunM_WT____('land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        RunM_WT____('blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        RunM_WT____('fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        RunM_WT____('land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        RunM_WT____('land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        RunM_WT____('blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', '');
        Observer.Expect('r2.fill.fill', '');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', '');
        Observer.Expect('r2.landO.fill', '');
        Observer.Expect('r2.landO.set', 'Y||Order|2|');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landQ.open', '');
        Observer.Expect('r2.landQ.fill', '');
        Observer.Expect('r2.landQ.set', 'Y||Quote|1|');
        Observer.Expect('r2.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', '');
        Observer.Expect('r2.blank.fill', '');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', '');
        Observer.Expect('r6.fill.fill', '');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', '');
        Observer.Expect('r6.landO.fill', '');
        Observer.Expect('r6.landO.set', 'Y||Order|2|');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landQ.open', '');
        Observer.Expect('r6.landQ.fill', '');
        Observer.Expect('r6.landQ.set', 'Y||Quote|1|');
        Observer.Expect('r6.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', '');
        Observer.Expect('r6.blank.fill', '');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_WTf____Edit()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WTf___('Edit', 'fill', 'r1.fill.', '', 0);
        Log.SetRows(1);
        Run_WTf___('Edit', 'land', 'r1.landO.', 'Order', 0);
        Log.SetRows(1);
        Run_WTf___('Edit', 'land', 'r1.landQ.', 'Quote', 0);
        Log.SetRows(1);
        Run_WTf___('Edit', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WTf___('Edit', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WTf___('Edit', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WTf___('Edit', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WTf___('Edit', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WTf___('Edit', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WTf___('Edit', 'fill', 'r19.fill.', '', 0);
        Log.SetRows(19);
        Run_WTf___('Edit', 'land', 'r19.landO.', 'Order', 0);
        Log.SetRows(19);
        Run_WTf___('Edit', 'land', 'r19.landQ.', 'Quote', 0);
        Log.SetRows(19);
        Run_WTf___('Edit', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WTf___('Edit', 'fill', 'r20.fill.', '', 0);
        Log.SetRows(20);
        Run_WTf___('Edit', 'land', 'r20.landO.', 'Order', 0);
        Log.SetRows(20);
        Run_WTf___('Edit', 'land', 'r20.landQ.', 'Quote', 0);
        Log.SetRows(20);
        Run_WTf___('Edit', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r1.fill.open', 'F=><;');
        Observer.Expect('r1.fill.fill', 'F=>;');
        Observer.Expect('r1.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r1.landO.open', 'F=><;');
        Observer.Expect('r1.landO.fill', 'F=>;');
        Observer.Expect('r1.landO.set', 'Y||Order|0|F-;');
        Observer.Expect('r1.landO.walk', 'N:N:0:~F:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('r1.landQ.open', 'F=><;');
        Observer.Expect('r1.landQ.fill', 'F=>;');
        Observer.Expect('r1.landQ.set', 'Y||Quote|1|F-;');
        Observer.Expect('r1.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r1.blank.open', 'F=><;');
        Observer.Expect('r1.blank.fill', 'F=>;');
        Observer.Expect('r1.blank.walk', 'C:Y:1:~L:Y:1:~N:Y:0:~N:N:0:~P:Y:1:~P:N:1:~');
        Observer.Expect('r2.fill.open', 'F=><;');
        Observer.Expect('r2.fill.fill', 'F=>;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', 'F=><;');
        Observer.Expect('r2.landO.fill', 'F=>;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landQ.open', 'F=><;');
        Observer.Expect('r2.landQ.fill', 'F=>;');
        Observer.Expect('r2.landQ.set', 'Y||Quote|1|F-;');
        Observer.Expect('r2.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', 'F=><;');
        Observer.Expect('r2.blank.fill', 'F=>;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', 'F=><;');
        Observer.Expect('r6.fill.fill', 'F=>;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', 'F=><;');
        Observer.Expect('r6.landO.fill', 'F=>;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landQ.open', 'F=><;');
        Observer.Expect('r6.landQ.fill', 'F=>;');
        Observer.Expect('r6.landQ.set', 'Y||Quote|1|F-;');
        Observer.Expect('r6.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', 'F=><;');
        Observer.Expect('r6.blank.fill', 'F=>;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Expect('r19.fill.open', 'F=><;');
        Observer.Expect('r19.fill.fill', 'F=>;');
        Observer.Expect('r19.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:19:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.landO.open', 'F=><;');
        Observer.Expect('r19.landO.fill', 'F=>;');
        Observer.Expect('r19.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r19.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:10:~N:Y:14:~N:Y:18:~N:Y:0:~N:N:0:~L:Y:18:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.landQ.open', 'F=><;');
        Observer.Expect('r19.landQ.fill', 'F=>;');
        Observer.Expect('r19.landQ.set', 'Y||Quote|1|F-;');
        Observer.Expect('r19.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:9:~N:Y:13:~N:Y:17:~N:Y:0:~N:N:0:~L:Y:17:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.blank.open', 'F=><;');
        Observer.Expect('r19.blank.fill', 'F=>;');
        Observer.Expect('r19.blank.walk', 'C:Y:1:~L:Y:19:~N:Y:0:~N:N:0:~P:Y:19:~P:Y:18:~');
        Observer.Expect('r20.fill.open', 'F=><;');
        Observer.Expect('r20.fill.fill', 'F=>;');
        Observer.Expect('r20.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:20:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.landO.open', 'F=><;');
        Observer.Expect('r20.landO.fill', 'F=>;');
        Observer.Expect('r20.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r20.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:10:~N:Y:14:~N:Y:18:~N:Y:0:~N:N:0:~L:Y:18:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.landQ.open', 'F=><;');
        Observer.Expect('r20.landQ.fill', 'F=>;');
        Observer.Expect('r20.landQ.set', 'Y||Quote|1|F-;');
        Observer.Expect('r20.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:9:~N:Y:13:~N:Y:17:~N:Y:0:~N:N:0:~L:Y:17:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.blank.open', 'F=><;');
        Observer.Expect('r20.blank.fill', 'F=>;');
        Observer.Expect('r20.blank.walk', 'C:Y:1:~L:Y:20:~N:Y:0:~N:N:0:~P:Y:20:~P:Y:19:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_WTf____View()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WTf___('View', 'fill', 'r1.fill.', '', 0);
        Log.SetRows(1);
        Run_WTf___('View', 'land', 'r1.landO.', 'Order', 0);
        Log.SetRows(1);
        Run_WTf___('View', 'land', 'r1.landQ.', 'Quote', 0);
        Log.SetRows(1);
        Run_WTf___('View', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WTf___('View', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WTf___('View', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WTf___('View', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WTf___('View', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WTf___('View', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WTf___('View', 'fill', 'r19.fill.', '', 0);
        Log.SetRows(19);
        Run_WTf___('View', 'land', 'r19.landO.', 'Order', 0);
        Log.SetRows(19);
        Run_WTf___('View', 'land', 'r19.landQ.', 'Quote', 0);
        Log.SetRows(19);
        Run_WTf___('View', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WTf___('View', 'fill', 'r20.fill.', '', 0);
        Log.SetRows(20);
        Run_WTf___('View', 'land', 'r20.landO.', 'Order', 0);
        Log.SetRows(20);
        Run_WTf___('View', 'land', 'r20.landQ.', 'Quote', 0);
        Log.SetRows(20);
        Run_WTf___('View', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r1.fill.open', 'F=><;');
        Observer.Expect('r1.fill.fill', 'F=>;');
        Observer.Expect('r1.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r1.landO.open', 'F=><;');
        Observer.Expect('r1.landO.fill', 'F=>;');
        Observer.Expect('r1.landO.set', 'Y||Order|0|F-;');
        Observer.Expect('r1.landO.walk', 'N:N:0:~F:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('r1.landQ.open', 'F=><;');
        Observer.Expect('r1.landQ.fill', 'F=>;');
        Observer.Expect('r1.landQ.set', 'Y||Quote|1|F-;');
        Observer.Expect('r1.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r1.blank.open', 'F=><;');
        Observer.Expect('r1.blank.fill', 'F=>;');
        Observer.Expect('r1.blank.walk', 'C:Y:1:~L:Y:1:~N:Y:0:~N:N:0:~P:Y:1:~P:N:1:~');
        Observer.Expect('r2.fill.open', 'F=><;');
        Observer.Expect('r2.fill.fill', 'F=>;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', 'F=><;');
        Observer.Expect('r2.landO.fill', 'F=>;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landQ.open', 'F=><;');
        Observer.Expect('r2.landQ.fill', 'F=>;');
        Observer.Expect('r2.landQ.set', 'Y||Quote|1|F-;');
        Observer.Expect('r2.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', 'F=><;');
        Observer.Expect('r2.blank.fill', 'F=>;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', 'F=><;');
        Observer.Expect('r6.fill.fill', 'F=>;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', 'F=><;');
        Observer.Expect('r6.landO.fill', 'F=>;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landQ.open', 'F=><;');
        Observer.Expect('r6.landQ.fill', 'F=>;');
        Observer.Expect('r6.landQ.set', 'Y||Quote|1|F-;');
        Observer.Expect('r6.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', 'F=><;');
        Observer.Expect('r6.blank.fill', 'F=>;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Expect('r19.fill.open', 'F=><;');
        Observer.Expect('r19.fill.fill', 'F=>;');
        Observer.Expect('r19.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:19:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.landO.open', 'F=><;');
        Observer.Expect('r19.landO.fill', 'F=>;');
        Observer.Expect('r19.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r19.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:10:~N:Y:14:~N:Y:18:~N:Y:0:~N:N:0:~L:Y:18:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.landQ.open', 'F=><;');
        Observer.Expect('r19.landQ.fill', 'F=>;');
        Observer.Expect('r19.landQ.set', 'Y||Quote|1|F-;');
        Observer.Expect('r19.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:9:~N:Y:13:~N:Y:17:~N:Y:0:~N:N:0:~L:Y:17:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.blank.open', 'F=><;');
        Observer.Expect('r19.blank.fill', 'F=>;');
        Observer.Expect('r19.blank.walk', 'C:Y:1:~L:Y:19:~N:Y:0:~N:N:0:~P:Y:19:~P:Y:18:~');
        Observer.Expect('r20.fill.open', 'F=><;');
        Observer.Expect('r20.fill.fill', 'F=>;');
        Observer.Expect('r20.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:20:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.landO.open', 'F=><;');
        Observer.Expect('r20.landO.fill', 'F=>;');
        Observer.Expect('r20.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r20.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:10:~N:Y:14:~N:Y:18:~N:Y:0:~N:N:0:~L:Y:18:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.landQ.open', 'F=><;');
        Observer.Expect('r20.landQ.fill', 'F=>;');
        Observer.Expect('r20.landQ.set', 'Y||Quote|1|F-;');
        Observer.Expect('r20.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:9:~N:Y:13:~N:Y:17:~N:Y:0:~N:N:0:~L:Y:17:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.blank.open', 'F=><;');
        Observer.Expect('r20.blank.fill', 'F=>;');
        Observer.Expect('r20.blank.walk', 'C:Y:1:~L:Y:20:~N:Y:0:~N:N:0:~P:Y:20:~P:Y:19:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_WTf____New()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_WTf___('New', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WTf___('New', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WTf___('New', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WTf___('New', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WTf___('New', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WTf___('New', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WTf___('New', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WTf___('New', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r2.landO.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r2.landQ.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r2.blank.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r6.fill.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r6.landO.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r6.landQ.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r6.blank.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Verify();
    end;

    [Test]
    procedure Route_WTf____Trap()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_WTf___('Trap', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WTf___('Trap', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WTf___('Trap', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WTf___('Trap', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WTf___('Trap', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WTf___('Trap', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WTf___('Trap', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WTf___('Trap', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', 'F=><;');
        Observer.Expect('r2.fill.fill', 'F=>;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', 'F=><;');
        Observer.Expect('r2.landO.fill', 'F=>;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landQ.open', 'F=><;');
        Observer.Expect('r2.landQ.fill', 'F=>;');
        Observer.Expect('r2.landQ.set', 'Y||Quote|1|F-;');
        Observer.Expect('r2.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', 'F=><;');
        Observer.Expect('r2.blank.fill', 'F=>;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', 'F=><;');
        Observer.Expect('r6.fill.fill', 'F=>;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', 'F=><;');
        Observer.Expect('r6.landO.fill', 'F=>;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landQ.open', 'F=><;');
        Observer.Expect('r6.landQ.fill', 'F=>;');
        Observer.Expect('r6.landQ.set', 'Y||Quote|1|F-;');
        Observer.Expect('r6.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', 'F=><;');
        Observer.Expect('r6.blank.fill', 'F=>;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal_WTf___')]
    procedure Route_WTf____Modal()
    begin
        Log.Reset();
        Log.SetRows(2);
        RunM_WTf___('fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        RunM_WTf___('land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        RunM_WTf___('land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        RunM_WTf___('blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        RunM_WTf___('fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        RunM_WTf___('land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        RunM_WTf___('land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        RunM_WTf___('blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', 'F=>;F=><;');
        Observer.Expect('r2.fill.fill', 'F=>;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', 'F=>;F=><;');
        Observer.Expect('r2.landO.fill', 'F=>;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landQ.open', 'F=>;F=><;');
        Observer.Expect('r2.landQ.fill', 'F=>;');
        Observer.Expect('r2.landQ.set', 'Y||Quote|1|F-;');
        Observer.Expect('r2.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', 'F=>;F=><;');
        Observer.Expect('r2.blank.fill', 'F=>;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', 'F=>;F=><;');
        Observer.Expect('r6.fill.fill', 'F=>;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', 'F=>;F=><;');
        Observer.Expect('r6.landO.fill', 'F=>;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landQ.open', 'F=>;F=><;');
        Observer.Expect('r6.landQ.fill', 'F=>;');
        Observer.Expect('r6.landQ.set', 'Y||Quote|1|F-;');
        Observer.Expect('r6.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', 'F=>;F=><;');
        Observer.Expect('r6.blank.fill', 'F=>;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_WTfn___Edit()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WTfn__('Edit', 'fill', 'r1.fill.', '', 0);
        Log.SetRows(1);
        Run_WTfn__('Edit', 'land', 'r1.landO.', 'Order', 0);
        Log.SetRows(1);
        Run_WTfn__('Edit', 'land', 'r1.landQ.', 'Quote', 0);
        Log.SetRows(1);
        Run_WTfn__('Edit', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WTfn__('Edit', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WTfn__('Edit', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WTfn__('Edit', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WTfn__('Edit', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WTfn__('Edit', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WTfn__('Edit', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfn__('Edit', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WTfn__('Edit', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WTfn__('Edit', 'fill', 'r19.fill.', '', 0);
        Log.SetRows(19);
        Run_WTfn__('Edit', 'land', 'r19.landO.', 'Order', 0);
        Log.SetRows(19);
        Run_WTfn__('Edit', 'land', 'r19.landQ.', 'Quote', 0);
        Log.SetRows(19);
        Run_WTfn__('Edit', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WTfn__('Edit', 'fill', 'r20.fill.', '', 0);
        Log.SetRows(20);
        Run_WTfn__('Edit', 'land', 'r20.landO.', 'Order', 0);
        Log.SetRows(20);
        Run_WTfn__('Edit', 'land', 'r20.landQ.', 'Quote', 0);
        Log.SetRows(20);
        Run_WTfn__('Edit', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r1.fill.open', 'F=><;');
        Observer.Expect('r1.fill.fill', 'F=>;N1>0;N-1>0;');
        Observer.Expect('r1.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r1.landO.open', 'F=><;');
        Observer.Expect('r1.landO.fill', 'F=>;N1>0;N-1>0;');
        Observer.Expect('r1.landO.set', 'Y||Order|0|F-;');
        Observer.Expect('r1.landO.walk', 'N:N:0:~F:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('r1.landQ.open', 'F=><;');
        Observer.Expect('r1.landQ.fill', 'F=>;N1>0;N-1>0;');
        Observer.Expect('r1.landQ.set', 'Y||Quote|1|F-;N1>0;');
        Observer.Expect('r1.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r1.blank.open', 'F=><;');
        Observer.Expect('r1.blank.fill', 'F=>;N1>0;N-1>0;');
        Observer.Expect('r1.blank.walk', 'C:Y:1:~L:Y:1:~N:Y:0:~N:N:0:~P:Y:1:~P:N:1:~');
        Observer.Expect('r2.fill.open', 'F=><;');
        Observer.Expect('r2.fill.fill', 'F=>;N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', 'F=><;');
        Observer.Expect('r2.landO.fill', 'F=>;N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;N1>0;');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landQ.open', 'F=><;');
        Observer.Expect('r2.landQ.fill', 'F=>;N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.landQ.set', 'Y||Quote|1|F-;N1>0;');
        Observer.Expect('r2.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', 'F=><;');
        Observer.Expect('r2.blank.fill', 'F=>;N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', 'F=><;');
        Observer.Expect('r6.fill.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', 'F=><;');
        Observer.Expect('r6.landO.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;N1>1;N1>0;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landQ.open', 'F=><;');
        Observer.Expect('r6.landQ.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.landQ.set', 'Y||Quote|1|F-;N1>1;N1>0;');
        Observer.Expect('r6.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', 'F=><;');
        Observer.Expect('r6.blank.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Expect('r19.fill.open', 'F=><;');
        Observer.Expect('r19.fill.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r19.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:19:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.landO.open', 'F=><;');
        Observer.Expect('r19.landO.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r19.landO.set', 'Y||Order|2|F-;N1>1;N1>1;N1>1;N1>1;N1>0;');
        Observer.Expect('r19.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:10:~N:Y:14:~N:Y:18:~N:Y:0:~N:N:0:~L:Y:18:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.landQ.open', 'F=><;');
        Observer.Expect('r19.landQ.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r19.landQ.set', 'Y||Quote|1|F-;N1>1;N1>1;N1>1;N1>1;N1>0;');
        Observer.Expect('r19.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:9:~N:Y:13:~N:Y:17:~N:Y:0:~N:N:0:~L:Y:17:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.blank.open', 'F=><;');
        Observer.Expect('r19.blank.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r19.blank.walk', 'C:Y:1:~L:Y:19:~N:Y:0:~N:N:0:~P:Y:19:~P:Y:18:~');
        Observer.Expect('r20.fill.open', 'F=><;');
        Observer.Expect('r20.fill.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N-1>0;N1>0;');
        Observer.Expect('r20.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:20:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.landO.open', 'F=><;');
        Observer.Expect('r20.landO.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N-1>0;N1>0;');
        Observer.Expect('r20.landO.set', 'Y||Order|2|F-;N1>1;N1>1;N1>1;N1>1;N1>0;');
        Observer.Expect('r20.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:10:~N:Y:14:~N:Y:18:~N:Y:0:~N:N:0:~L:Y:18:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.landQ.open', 'F=><;');
        Observer.Expect('r20.landQ.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N-1>0;N1>0;');
        Observer.Expect('r20.landQ.set', 'Y||Quote|1|F-;N1>1;N1>1;N1>1;N1>1;N1>0;');
        Observer.Expect('r20.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:9:~N:Y:13:~N:Y:17:~N:Y:0:~N:N:0:~L:Y:17:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.blank.open', 'F=><;');
        Observer.Expect('r20.blank.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N-1>0;N1>0;');
        Observer.Expect('r20.blank.walk', 'C:Y:1:~L:Y:20:~N:Y:0:~N:N:0:~P:Y:20:~P:Y:19:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_WTfn___View()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WTfn__('View', 'fill', 'r1.fill.', '', 0);
        Log.SetRows(1);
        Run_WTfn__('View', 'land', 'r1.landO.', 'Order', 0);
        Log.SetRows(1);
        Run_WTfn__('View', 'land', 'r1.landQ.', 'Quote', 0);
        Log.SetRows(1);
        Run_WTfn__('View', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WTfn__('View', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WTfn__('View', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WTfn__('View', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WTfn__('View', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WTfn__('View', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WTfn__('View', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfn__('View', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WTfn__('View', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WTfn__('View', 'fill', 'r19.fill.', '', 0);
        Log.SetRows(19);
        Run_WTfn__('View', 'land', 'r19.landO.', 'Order', 0);
        Log.SetRows(19);
        Run_WTfn__('View', 'land', 'r19.landQ.', 'Quote', 0);
        Log.SetRows(19);
        Run_WTfn__('View', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WTfn__('View', 'fill', 'r20.fill.', '', 0);
        Log.SetRows(20);
        Run_WTfn__('View', 'land', 'r20.landO.', 'Order', 0);
        Log.SetRows(20);
        Run_WTfn__('View', 'land', 'r20.landQ.', 'Quote', 0);
        Log.SetRows(20);
        Run_WTfn__('View', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r1.fill.open', 'F=><;');
        Observer.Expect('r1.fill.fill', 'F=>;N1>0;N-1>0;');
        Observer.Expect('r1.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r1.landO.open', 'F=><;');
        Observer.Expect('r1.landO.fill', 'F=>;N1>0;N-1>0;');
        Observer.Expect('r1.landO.set', 'Y||Order|0|F-;');
        Observer.Expect('r1.landO.walk', 'N:N:0:~F:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('r1.landQ.open', 'F=><;');
        Observer.Expect('r1.landQ.fill', 'F=>;N1>0;N-1>0;');
        Observer.Expect('r1.landQ.set', 'Y||Quote|1|F-;N1>0;');
        Observer.Expect('r1.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r1.blank.open', 'F=><;');
        Observer.Expect('r1.blank.fill', 'F=>;N1>0;N-1>0;');
        Observer.Expect('r1.blank.walk', 'C:Y:1:~L:Y:1:~N:Y:0:~N:N:0:~P:Y:1:~P:N:1:~');
        Observer.Expect('r2.fill.open', 'F=><;');
        Observer.Expect('r2.fill.fill', 'F=>;N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', 'F=><;');
        Observer.Expect('r2.landO.fill', 'F=>;N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;N1>0;');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landQ.open', 'F=><;');
        Observer.Expect('r2.landQ.fill', 'F=>;N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.landQ.set', 'Y||Quote|1|F-;N1>0;');
        Observer.Expect('r2.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', 'F=><;');
        Observer.Expect('r2.blank.fill', 'F=>;N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', 'F=><;');
        Observer.Expect('r6.fill.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', 'F=><;');
        Observer.Expect('r6.landO.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;N1>1;N1>0;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landQ.open', 'F=><;');
        Observer.Expect('r6.landQ.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.landQ.set', 'Y||Quote|1|F-;N1>1;N1>0;');
        Observer.Expect('r6.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', 'F=><;');
        Observer.Expect('r6.blank.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Expect('r19.fill.open', 'F=><;');
        Observer.Expect('r19.fill.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r19.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:19:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.landO.open', 'F=><;');
        Observer.Expect('r19.landO.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r19.landO.set', 'Y||Order|2|F-;N1>1;N1>1;N1>1;N1>1;N1>0;');
        Observer.Expect('r19.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:10:~N:Y:14:~N:Y:18:~N:Y:0:~N:N:0:~L:Y:18:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.landQ.open', 'F=><;');
        Observer.Expect('r19.landQ.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r19.landQ.set', 'Y||Quote|1|F-;N1>1;N1>1;N1>1;N1>1;N1>0;');
        Observer.Expect('r19.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:9:~N:Y:13:~N:Y:17:~N:Y:0:~N:N:0:~L:Y:17:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.blank.open', 'F=><;');
        Observer.Expect('r19.blank.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r19.blank.walk', 'C:Y:1:~L:Y:19:~N:Y:0:~N:N:0:~P:Y:19:~P:Y:18:~');
        Observer.Expect('r20.fill.open', 'F=><;');
        Observer.Expect('r20.fill.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N-1>0;N1>0;');
        Observer.Expect('r20.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:20:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.landO.open', 'F=><;');
        Observer.Expect('r20.landO.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N-1>0;N1>0;');
        Observer.Expect('r20.landO.set', 'Y||Order|2|F-;N1>1;N1>1;N1>1;N1>1;N1>0;');
        Observer.Expect('r20.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:10:~N:Y:14:~N:Y:18:~N:Y:0:~N:N:0:~L:Y:18:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.landQ.open', 'F=><;');
        Observer.Expect('r20.landQ.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N-1>0;N1>0;');
        Observer.Expect('r20.landQ.set', 'Y||Quote|1|F-;N1>1;N1>1;N1>1;N1>1;N1>0;');
        Observer.Expect('r20.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:9:~N:Y:13:~N:Y:17:~N:Y:0:~N:N:0:~L:Y:17:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.blank.open', 'F=><;');
        Observer.Expect('r20.blank.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N-1>0;N1>0;');
        Observer.Expect('r20.blank.walk', 'C:Y:1:~L:Y:20:~N:Y:0:~N:N:0:~P:Y:20:~P:Y:19:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_WTfn___New()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_WTfn__('New', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WTfn__('New', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WTfn__('New', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WTfn__('New', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WTfn__('New', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WTfn__('New', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfn__('New', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WTfn__('New', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r2.landO.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r2.landQ.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r2.blank.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r6.fill.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r6.landO.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r6.landQ.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r6.blank.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Verify();
    end;

    [Test]
    procedure Route_WTfn___Trap()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_WTfn__('Trap', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WTfn__('Trap', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WTfn__('Trap', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WTfn__('Trap', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WTfn__('Trap', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WTfn__('Trap', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfn__('Trap', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WTfn__('Trap', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', 'F=><;');
        Observer.Expect('r2.fill.fill', 'F=>;N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', 'F=><;');
        Observer.Expect('r2.landO.fill', 'F=>;N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;N1>0;');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landQ.open', 'F=><;');
        Observer.Expect('r2.landQ.fill', 'F=>;N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.landQ.set', 'Y||Quote|1|F-;N1>0;');
        Observer.Expect('r2.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', 'F=><;');
        Observer.Expect('r2.blank.fill', 'F=>;N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', 'F=><;');
        Observer.Expect('r6.fill.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', 'F=><;');
        Observer.Expect('r6.landO.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;N1>1;N1>0;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landQ.open', 'F=><;');
        Observer.Expect('r6.landQ.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.landQ.set', 'Y||Quote|1|F-;N1>1;N1>0;');
        Observer.Expect('r6.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', 'F=><;');
        Observer.Expect('r6.blank.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal_WTfn__')]
    procedure Route_WTfn___Modal()
    begin
        Log.Reset();
        Log.SetRows(2);
        RunM_WTfn__('fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        RunM_WTfn__('land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        RunM_WTfn__('land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        RunM_WTfn__('blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        RunM_WTfn__('fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        RunM_WTfn__('land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        RunM_WTfn__('land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        RunM_WTfn__('blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', 'F=>;F=><;');
        Observer.Expect('r2.fill.fill', 'F=>;N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', 'F=>;F=><;');
        Observer.Expect('r2.landO.fill', 'F=>;N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;N1>0;');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landQ.open', 'F=>;F=><;');
        Observer.Expect('r2.landQ.fill', 'F=>;N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.landQ.set', 'Y||Quote|1|F-;N1>0;');
        Observer.Expect('r2.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', 'F=>;F=><;');
        Observer.Expect('r2.blank.fill', 'F=>;N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', 'F=>;F=><;');
        Observer.Expect('r6.fill.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', 'F=>;F=><;');
        Observer.Expect('r6.landO.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;N1>1;N1>0;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landQ.open', 'F=>;F=><;');
        Observer.Expect('r6.landQ.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.landQ.set', 'Y||Quote|1|F-;N1>1;N1>0;');
        Observer.Expect('r6.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', 'F=>;F=><;');
        Observer.Expect('r6.blank.fill', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_WTfnac_Edit()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WTfnac('Edit', 'fill', 'r1.fill.', '', 0);
        Log.SetRows(1);
        Run_WTfnac('Edit', 'land', 'r1.landO.', 'Order', 0);
        Log.SetRows(1);
        Run_WTfnac('Edit', 'land', 'r1.landQ.', 'Quote', 0);
        Log.SetRows(1);
        Run_WTfnac('Edit', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WTfnac('Edit', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WTfnac('Edit', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WTfnac('Edit', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WTfnac('Edit', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WTfnac('Edit', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WTfnac('Edit', 'fill', 'r19.fill.', '', 0);
        Log.SetRows(19);
        Run_WTfnac('Edit', 'land', 'r19.landO.', 'Order', 0);
        Log.SetRows(19);
        Run_WTfnac('Edit', 'land', 'r19.landQ.', 'Quote', 0);
        Log.SetRows(19);
        Run_WTfnac('Edit', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WTfnac('Edit', 'fill', 'r20.fill.', '', 0);
        Log.SetRows(20);
        Run_WTfnac('Edit', 'land', 'r20.landO.', 'Order', 0);
        Log.SetRows(20);
        Run_WTfnac('Edit', 'land', 'r20.landQ.', 'Quote', 0);
        Log.SetRows(20);
        Run_WTfnac('Edit', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r1.fill.open', 'F=><;C0;C0;');
        Observer.Expect('r1.fill.fill', 'A1;F=>;A1;N1>0;N-1>0;F=;A1;C1;');
        Observer.Expect('r1.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:0:C0;~N:N:0:~N:N:0:~L:Y:1:C0;C0;A1;F=;A1;C1;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r1.landO.open', 'F=><;C0;C0;');
        Observer.Expect('r1.landO.fill', 'A1;F=>;A1;N1>0;N-1>0;F=;A1;C1;');
        Observer.Expect('r1.landO.set', 'Y||Order|0|F-;C0;C0;');
        Observer.Expect('r1.landO.walk', 'N:N:0:~F:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:N:0:C0;C0;~N:N:0:~N:N:0:~');
        Observer.Expect('r1.landQ.open', 'F=><;C0;C0;');
        Observer.Expect('r1.landQ.fill', 'A1;F=>;A1;N1>0;N-1>0;F=;A1;C1;');
        Observer.Expect('r1.landQ.set', 'Y||Quote|1|F-;A1;N1>0;F=;A1;C1;');
        Observer.Expect('r1.landQ.walk', 'N:Y:0:C0;~F:Y:1:A1;F=;A1;C1;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:C0;C0;A1;F=;A1;C1;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r1.blank.open', 'F=><;C0;C0;');
        Observer.Expect('r1.blank.fill', 'A1;F=>;A1;N1>0;N-1>0;F=;A1;C1;');
        Observer.Expect('r1.blank.walk', 'C:Y:1:~L:Y:1:C0;A1;F=;A1;C1;~N:Y:0:C0;~N:N:0:~P:Y:1:A1;F=;A1;C1;~P:N:1:~');
        Observer.Expect('r2.fill.open', 'F=><;C0;C0;');
        Observer.Expect('r2.fill.fill', 'A1;F=>;A1;N1>1;A2;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~L:Y:2:C0;C0;A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r2.landO.open', 'F=><;C0;C0;');
        Observer.Expect('r2.landO.fill', 'A1;F=>;A1;N1>1;A2;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;A2;N1>0;F=;A2;C2;');
        Observer.Expect('r2.landO.walk', 'N:Y:0:C0;~F:Y:2:A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:C0;C0;A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r2.landQ.open', 'F=><;C0;C0;');
        Observer.Expect('r2.landQ.fill', 'A1;F=>;A1;N1>1;A2;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r2.landQ.set', 'Y||Quote|1|F-;A1;N1>0;F=;A1;C1;');
        Observer.Expect('r2.landQ.walk', 'N:Y:0:C0;~F:Y:1:A1;F=;A1;C1;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:C0;C0;A1;F=;A1;C1;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r2.blank.open', 'F=><;C0;C0;');
        Observer.Expect('r2.blank.fill', 'A1;F=>;A1;N1>1;A2;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:C0;A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~P:Y:2:A2;F=;A2;C2;~P:Y:1:A1;F=;A1;C1;~');
        Observer.Expect('r6.fill.open', 'F=><;C0;C0;');
        Observer.Expect('r6.fill.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~L:Y:6:C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r6.landO.open', 'F=><;C0;C0;');
        Observer.Expect('r6.landO.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;A2;F=;A2;C2;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:A6;F=;A6;C6;~F:Y:2:A2;F=;A2;C2;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:C0;C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r6.landQ.open', 'F=><;C0;C0;');
        Observer.Expect('r6.landQ.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r6.landQ.set', 'Y||Quote|1|F-;A1;N1>1;A5;N1>0;A1;F=;A1;C1;');
        Observer.Expect('r6.landQ.walk', 'N:Y:5:A5;F=;A5;C5;~F:Y:1:A1;F=;A1;C1;~N:Y:5:A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:5:C0;C0;A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r6.blank.open', 'F=><;C0;C0;');
        Observer.Expect('r6.blank.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~P:Y:6:A6;F=;A6;C6;~P:Y:5:A5;F=;A5;C5;~');
        Observer.Expect('r19.fill.open', 'F=><;C0;C0;');
        Observer.Expect('r19.fill.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>1;A7;N1>1;A8;N1>1;A9;N1>1;A10;N1>1;A11;N1>1;A12;N1>1;A13;N1>1;A14;N1>1;A15;N1>1;A16;N1>1;A17;N1>1;A18;N1>1;A19;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r19.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~L:Y:19:C0;A19;F=;A19;C19;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r19.landO.open', 'F=><;C0;C0;');
        Observer.Expect('r19.landO.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>1;A7;N1>1;A8;N1>1;A9;N1>1;A10;N1>1;A11;N1>1;A12;N1>1;A13;N1>1;A14;N1>1;A15;N1>1;A16;N1>1;A17;N1>1;A18;N1>1;A19;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r19.landO.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>1;A10;N1>1;A14;N1>1;A18;N1>0;A2;F=;A2;C2;');
        Observer.Expect('r19.landO.walk', 'N:Y:6:A6;F=;A6;C6;~F:Y:2:A2;F=;A2;C2;~N:Y:6:A6;F=;A6;C6;~N:Y:10:A10;F=;A10;C10;~N:Y:14:A14;F=;A14;C14;~N:Y:18:A18;F=;A18;C18;~N:Y:0:C0;~N:N:0:~L:Y:18:C0;C0;A18;F=;A18;C18;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r19.landQ.open', 'F=><;C0;C0;');
        Observer.Expect('r19.landQ.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>1;A7;N1>1;A8;N1>1;A9;N1>1;A10;N1>1;A11;N1>1;A12;N1>1;A13;N1>1;A14;N1>1;A15;N1>1;A16;N1>1;A17;N1>1;A18;N1>1;A19;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r19.landQ.set', 'Y||Quote|1|F-;A1;N1>1;A5;N1>1;A9;N1>1;A13;N1>1;A17;N1>0;A1;F=;A1;C1;');
        Observer.Expect('r19.landQ.walk', 'N:Y:5:A5;F=;A5;C5;~F:Y:1:A1;F=;A1;C1;~N:Y:5:A5;F=;A5;C5;~N:Y:9:A9;F=;A9;C9;~N:Y:13:A13;F=;A13;C13;~N:Y:17:A17;F=;A17;C17;~N:Y:0:C0;~N:N:0:~L:Y:17:C0;C0;A17;F=;A17;C17;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r19.blank.open', 'F=><;C0;C0;');
        Observer.Expect('r19.blank.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>1;A7;N1>1;A8;N1>1;A9;N1>1;A10;N1>1;A11;N1>1;A12;N1>1;A13;N1>1;A14;N1>1;A15;N1>1;A16;N1>1;A17;N1>1;A18;N1>1;A19;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r19.blank.walk', 'C:Y:1:~L:Y:19:C0;A19;F=;A19;C19;~N:Y:0:C0;~N:N:0:~P:Y:19:A19;F=;A19;C19;~P:Y:18:A18;F=;A18;C18;~');
        Observer.Expect('r20.fill.open', 'F=><;C0;C0;');
        Observer.Expect('r20.fill.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>1;A7;N1>1;A8;N1>1;A9;N1>1;A10;N1>1;A11;N1>1;A12;N1>1;A13;N1>1;A14;N1>1;A15;N1>1;A16;N1>1;A17;N1>1;A18;N1>1;A19;N1>1;A20;A1;N-1>0;A20;N1>0;F=;A1;C1;');
        Observer.Expect('r20.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~L:Y:20:C0;A20;F=;A20;C20;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r20.landO.open', 'F=><;C0;C0;');
        Observer.Expect('r20.landO.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>1;A7;N1>1;A8;N1>1;A9;N1>1;A10;N1>1;A11;N1>1;A12;N1>1;A13;N1>1;A14;N1>1;A15;N1>1;A16;N1>1;A17;N1>1;A18;N1>1;A19;N1>1;A20;A1;N-1>0;A20;N1>0;F=;A1;C1;');
        Observer.Expect('r20.landO.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>1;A10;N1>1;A14;N1>1;A18;N1>0;A2;F=;A2;C2;');
        Observer.Expect('r20.landO.walk', 'N:Y:6:A6;F=;A6;C6;~F:Y:2:A2;F=;A2;C2;~N:Y:6:A6;F=;A6;C6;~N:Y:10:A10;F=;A10;C10;~N:Y:14:A14;F=;A14;C14;~N:Y:18:A18;F=;A18;C18;~N:Y:0:C0;~N:N:0:~L:Y:18:C0;C0;A18;F=;A18;C18;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r20.landQ.open', 'F=><;C0;C0;');
        Observer.Expect('r20.landQ.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>1;A7;N1>1;A8;N1>1;A9;N1>1;A10;N1>1;A11;N1>1;A12;N1>1;A13;N1>1;A14;N1>1;A15;N1>1;A16;N1>1;A17;N1>1;A18;N1>1;A19;N1>1;A20;A1;N-1>0;A20;N1>0;F=;A1;C1;');
        Observer.Expect('r20.landQ.set', 'Y||Quote|1|F-;A1;N1>1;A5;N1>1;A9;N1>1;A13;N1>1;A17;N1>0;A1;F=;A1;C1;');
        Observer.Expect('r20.landQ.walk', 'N:Y:5:A5;F=;A5;C5;~F:Y:1:A1;F=;A1;C1;~N:Y:5:A5;F=;A5;C5;~N:Y:9:A9;F=;A9;C9;~N:Y:13:A13;F=;A13;C13;~N:Y:17:A17;F=;A17;C17;~N:Y:0:C0;~N:N:0:~L:Y:17:C0;C0;A17;F=;A17;C17;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r20.blank.open', 'F=><;C0;C0;');
        Observer.Expect('r20.blank.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>1;A7;N1>1;A8;N1>1;A9;N1>1;A10;N1>1;A11;N1>1;A12;N1>1;A13;N1>1;A14;N1>1;A15;N1>1;A16;N1>1;A17;N1>1;A18;N1>1;A19;N1>1;A20;A1;N-1>0;A20;N1>0;F=;A1;C1;');
        Observer.Expect('r20.blank.walk', 'C:Y:1:~L:Y:20:C0;A20;F=;A20;C20;~N:Y:0:C0;~N:N:0:~P:Y:20:A20;F=;A20;C20;~P:Y:19:A19;F=;A19;C19;~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_WTfnac_View()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WTfnac('View', 'fill', 'r1.fill.', '', 0);
        Log.SetRows(1);
        Run_WTfnac('View', 'land', 'r1.landO.', 'Order', 0);
        Log.SetRows(1);
        Run_WTfnac('View', 'land', 'r1.landQ.', 'Quote', 0);
        Log.SetRows(1);
        Run_WTfnac('View', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WTfnac('View', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WTfnac('View', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WTfnac('View', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WTfnac('View', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WTfnac('View', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WTfnac('View', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfnac('View', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WTfnac('View', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WTfnac('View', 'fill', 'r19.fill.', '', 0);
        Log.SetRows(19);
        Run_WTfnac('View', 'land', 'r19.landO.', 'Order', 0);
        Log.SetRows(19);
        Run_WTfnac('View', 'land', 'r19.landQ.', 'Quote', 0);
        Log.SetRows(19);
        Run_WTfnac('View', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WTfnac('View', 'fill', 'r20.fill.', '', 0);
        Log.SetRows(20);
        Run_WTfnac('View', 'land', 'r20.landO.', 'Order', 0);
        Log.SetRows(20);
        Run_WTfnac('View', 'land', 'r20.landQ.', 'Quote', 0);
        Log.SetRows(20);
        Run_WTfnac('View', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r1.fill.open', 'F=><;C0;C0;');
        Observer.Expect('r1.fill.fill', 'A1;F=>;A1;N1>0;N-1>0;F=;A1;C1;');
        Observer.Expect('r1.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:0:C0;~N:N:0:~N:N:0:~L:Y:1:C0;C0;A1;F=;A1;C1;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r1.landO.open', 'F=><;C0;C0;');
        Observer.Expect('r1.landO.fill', 'A1;F=>;A1;N1>0;N-1>0;F=;A1;C1;');
        Observer.Expect('r1.landO.set', 'Y||Order|0|F-;C0;C0;');
        Observer.Expect('r1.landO.walk', 'N:N:0:~F:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:N:0:C0;C0;~N:N:0:~N:N:0:~');
        Observer.Expect('r1.landQ.open', 'F=><;C0;C0;');
        Observer.Expect('r1.landQ.fill', 'A1;F=>;A1;N1>0;N-1>0;F=;A1;C1;');
        Observer.Expect('r1.landQ.set', 'Y||Quote|1|F-;A1;N1>0;F=;A1;C1;');
        Observer.Expect('r1.landQ.walk', 'N:Y:0:C0;~F:Y:1:A1;F=;A1;C1;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:C0;C0;A1;F=;A1;C1;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r1.blank.open', 'F=><;C0;C0;');
        Observer.Expect('r1.blank.fill', 'A1;F=>;A1;N1>0;N-1>0;F=;A1;C1;');
        Observer.Expect('r1.blank.walk', 'C:Y:1:~L:Y:1:C0;A1;F=;A1;C1;~N:Y:0:C0;~N:N:0:~P:Y:1:A1;F=;A1;C1;~P:N:1:~');
        Observer.Expect('r2.fill.open', 'F=><;C0;C0;');
        Observer.Expect('r2.fill.fill', 'A1;F=>;A1;N1>1;A2;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~L:Y:2:C0;C0;A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r2.landO.open', 'F=><;C0;C0;');
        Observer.Expect('r2.landO.fill', 'A1;F=>;A1;N1>1;A2;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;A2;N1>0;F=;A2;C2;');
        Observer.Expect('r2.landO.walk', 'N:Y:0:C0;~F:Y:2:A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:C0;C0;A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r2.landQ.open', 'F=><;C0;C0;');
        Observer.Expect('r2.landQ.fill', 'A1;F=>;A1;N1>1;A2;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r2.landQ.set', 'Y||Quote|1|F-;A1;N1>0;F=;A1;C1;');
        Observer.Expect('r2.landQ.walk', 'N:Y:0:C0;~F:Y:1:A1;F=;A1;C1;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:C0;C0;A1;F=;A1;C1;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r2.blank.open', 'F=><;C0;C0;');
        Observer.Expect('r2.blank.fill', 'A1;F=>;A1;N1>1;A2;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:C0;A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~P:Y:2:A2;F=;A2;C2;~P:Y:1:A1;F=;A1;C1;~');
        Observer.Expect('r6.fill.open', 'F=><;C0;C0;');
        Observer.Expect('r6.fill.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~L:Y:6:C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r6.landO.open', 'F=><;C0;C0;');
        Observer.Expect('r6.landO.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;A2;F=;A2;C2;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:A6;F=;A6;C6;~F:Y:2:A2;F=;A2;C2;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:C0;C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r6.landQ.open', 'F=><;C0;C0;');
        Observer.Expect('r6.landQ.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r6.landQ.set', 'Y||Quote|1|F-;A1;N1>1;A5;N1>0;A1;F=;A1;C1;');
        Observer.Expect('r6.landQ.walk', 'N:Y:5:A5;F=;A5;C5;~F:Y:1:A1;F=;A1;C1;~N:Y:5:A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:5:C0;C0;A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r6.blank.open', 'F=><;C0;C0;');
        Observer.Expect('r6.blank.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~P:Y:6:A6;F=;A6;C6;~P:Y:5:A5;F=;A5;C5;~');
        Observer.Expect('r19.fill.open', 'F=><;C0;C0;');
        Observer.Expect('r19.fill.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>1;A7;N1>1;A8;N1>1;A9;N1>1;A10;N1>1;A11;N1>1;A12;N1>1;A13;N1>1;A14;N1>1;A15;N1>1;A16;N1>1;A17;N1>1;A18;N1>1;A19;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r19.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~L:Y:19:C0;A19;F=;A19;C19;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r19.landO.open', 'F=><;C0;C0;');
        Observer.Expect('r19.landO.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>1;A7;N1>1;A8;N1>1;A9;N1>1;A10;N1>1;A11;N1>1;A12;N1>1;A13;N1>1;A14;N1>1;A15;N1>1;A16;N1>1;A17;N1>1;A18;N1>1;A19;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r19.landO.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>1;A10;N1>1;A14;N1>1;A18;N1>0;A2;F=;A2;C2;');
        Observer.Expect('r19.landO.walk', 'N:Y:6:A6;F=;A6;C6;~F:Y:2:A2;F=;A2;C2;~N:Y:6:A6;F=;A6;C6;~N:Y:10:A10;F=;A10;C10;~N:Y:14:A14;F=;A14;C14;~N:Y:18:A18;F=;A18;C18;~N:Y:0:C0;~N:N:0:~L:Y:18:C0;C0;A18;F=;A18;C18;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r19.landQ.open', 'F=><;C0;C0;');
        Observer.Expect('r19.landQ.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>1;A7;N1>1;A8;N1>1;A9;N1>1;A10;N1>1;A11;N1>1;A12;N1>1;A13;N1>1;A14;N1>1;A15;N1>1;A16;N1>1;A17;N1>1;A18;N1>1;A19;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r19.landQ.set', 'Y||Quote|1|F-;A1;N1>1;A5;N1>1;A9;N1>1;A13;N1>1;A17;N1>0;A1;F=;A1;C1;');
        Observer.Expect('r19.landQ.walk', 'N:Y:5:A5;F=;A5;C5;~F:Y:1:A1;F=;A1;C1;~N:Y:5:A5;F=;A5;C5;~N:Y:9:A9;F=;A9;C9;~N:Y:13:A13;F=;A13;C13;~N:Y:17:A17;F=;A17;C17;~N:Y:0:C0;~N:N:0:~L:Y:17:C0;C0;A17;F=;A17;C17;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r19.blank.open', 'F=><;C0;C0;');
        Observer.Expect('r19.blank.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>1;A7;N1>1;A8;N1>1;A9;N1>1;A10;N1>1;A11;N1>1;A12;N1>1;A13;N1>1;A14;N1>1;A15;N1>1;A16;N1>1;A17;N1>1;A18;N1>1;A19;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r19.blank.walk', 'C:Y:1:~L:Y:19:C0;A19;F=;A19;C19;~N:Y:0:C0;~N:N:0:~P:Y:19:A19;F=;A19;C19;~P:Y:18:A18;F=;A18;C18;~');
        Observer.Expect('r20.fill.open', 'F=><;C0;C0;');
        Observer.Expect('r20.fill.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>1;A7;N1>1;A8;N1>1;A9;N1>1;A10;N1>1;A11;N1>1;A12;N1>1;A13;N1>1;A14;N1>1;A15;N1>1;A16;N1>1;A17;N1>1;A18;N1>1;A19;N1>1;A20;A1;N-1>0;A20;N1>0;F=;A1;C1;');
        Observer.Expect('r20.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~L:Y:20:C0;A20;F=;A20;C20;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r20.landO.open', 'F=><;C0;C0;');
        Observer.Expect('r20.landO.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>1;A7;N1>1;A8;N1>1;A9;N1>1;A10;N1>1;A11;N1>1;A12;N1>1;A13;N1>1;A14;N1>1;A15;N1>1;A16;N1>1;A17;N1>1;A18;N1>1;A19;N1>1;A20;A1;N-1>0;A20;N1>0;F=;A1;C1;');
        Observer.Expect('r20.landO.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>1;A10;N1>1;A14;N1>1;A18;N1>0;A2;F=;A2;C2;');
        Observer.Expect('r20.landO.walk', 'N:Y:6:A6;F=;A6;C6;~F:Y:2:A2;F=;A2;C2;~N:Y:6:A6;F=;A6;C6;~N:Y:10:A10;F=;A10;C10;~N:Y:14:A14;F=;A14;C14;~N:Y:18:A18;F=;A18;C18;~N:Y:0:C0;~N:N:0:~L:Y:18:C0;C0;A18;F=;A18;C18;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r20.landQ.open', 'F=><;C0;C0;');
        Observer.Expect('r20.landQ.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>1;A7;N1>1;A8;N1>1;A9;N1>1;A10;N1>1;A11;N1>1;A12;N1>1;A13;N1>1;A14;N1>1;A15;N1>1;A16;N1>1;A17;N1>1;A18;N1>1;A19;N1>1;A20;A1;N-1>0;A20;N1>0;F=;A1;C1;');
        Observer.Expect('r20.landQ.set', 'Y||Quote|1|F-;A1;N1>1;A5;N1>1;A9;N1>1;A13;N1>1;A17;N1>0;A1;F=;A1;C1;');
        Observer.Expect('r20.landQ.walk', 'N:Y:5:A5;F=;A5;C5;~F:Y:1:A1;F=;A1;C1;~N:Y:5:A5;F=;A5;C5;~N:Y:9:A9;F=;A9;C9;~N:Y:13:A13;F=;A13;C13;~N:Y:17:A17;F=;A17;C17;~N:Y:0:C0;~N:N:0:~L:Y:17:C0;C0;A17;F=;A17;C17;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r20.blank.open', 'F=><;C0;C0;');
        Observer.Expect('r20.blank.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>1;A7;N1>1;A8;N1>1;A9;N1>1;A10;N1>1;A11;N1>1;A12;N1>1;A13;N1>1;A14;N1>1;A15;N1>1;A16;N1>1;A17;N1>1;A18;N1>1;A19;N1>1;A20;A1;N-1>0;A20;N1>0;F=;A1;C1;');
        Observer.Expect('r20.blank.walk', 'C:Y:1:~L:Y:20:C0;A20;F=;A20;C20;~N:Y:0:C0;~N:N:0:~P:Y:20:A20;F=;A20;C20;~P:Y:19:A19;F=;A19;C19;~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_WTfnac_New()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_WTfnac('New', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WTfnac('New', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WTfnac('New', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WTfnac('New', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WTfnac('New', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WTfnac('New', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfnac('New', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WTfnac('New', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r2.landO.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r2.landQ.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r2.blank.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r6.fill.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r6.landO.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r6.landQ.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r6.blank.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Verify();
    end;

    [Test]
    procedure Route_WTfnac_Trap()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_WTfnac('Trap', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WTfnac('Trap', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WTfnac('Trap', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WTfnac('Trap', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WTfnac('Trap', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WTfnac('Trap', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WTfnac('Trap', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WTfnac('Trap', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', 'F=><;C0;C0;');
        Observer.Expect('r2.fill.fill', 'A1;F=>;A1;N1>1;A2;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~L:Y:2:C0;C0;A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r2.landO.open', 'F=><;C0;C0;');
        Observer.Expect('r2.landO.fill', 'A1;F=>;A1;N1>1;A2;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;A2;N1>0;F=;A2;C2;');
        Observer.Expect('r2.landO.walk', 'N:Y:0:C0;~F:Y:2:A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:C0;C0;A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r2.landQ.open', 'F=><;C0;C0;');
        Observer.Expect('r2.landQ.fill', 'A1;F=>;A1;N1>1;A2;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r2.landQ.set', 'Y||Quote|1|F-;A1;N1>0;F=;A1;C1;');
        Observer.Expect('r2.landQ.walk', 'N:Y:0:C0;~F:Y:1:A1;F=;A1;C1;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:C0;C0;A1;F=;A1;C1;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r2.blank.open', 'F=><;C0;C0;');
        Observer.Expect('r2.blank.fill', 'A1;F=>;A1;N1>1;A2;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:C0;A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~P:Y:2:A2;F=;A2;C2;~P:Y:1:A1;F=;A1;C1;~');
        Observer.Expect('r6.fill.open', 'F=><;C0;C0;');
        Observer.Expect('r6.fill.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~L:Y:6:C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r6.landO.open', 'F=><;C0;C0;');
        Observer.Expect('r6.landO.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;A2;F=;A2;C2;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:A6;F=;A6;C6;~F:Y:2:A2;F=;A2;C2;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:C0;C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r6.landQ.open', 'F=><;C0;C0;');
        Observer.Expect('r6.landQ.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r6.landQ.set', 'Y||Quote|1|F-;A1;N1>1;A5;N1>0;A1;F=;A1;C1;');
        Observer.Expect('r6.landQ.walk', 'N:Y:5:A5;F=;A5;C5;~F:Y:1:A1;F=;A1;C1;~N:Y:5:A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:5:C0;C0;A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r6.blank.open', 'F=><;C0;C0;');
        Observer.Expect('r6.blank.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~P:Y:6:A6;F=;A6;C6;~P:Y:5:A5;F=;A5;C5;~');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal_WTfnac')]
    procedure Route_WTfnac_Modal()
    begin
        Log.Reset();
        Log.SetRows(2);
        RunM_WTfnac('fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        RunM_WTfnac('land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        RunM_WTfnac('land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        RunM_WTfnac('blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        RunM_WTfnac('fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        RunM_WTfnac('land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        RunM_WTfnac('land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        RunM_WTfnac('blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', 'F=>;F=><;C0;C0;');
        Observer.Expect('r2.fill.fill', 'A1;F=>;A1;N1>1;A2;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~L:Y:2:C0;C0;A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r2.landO.open', 'F=>;F=><;C0;C0;');
        Observer.Expect('r2.landO.fill', 'A1;F=>;A1;N1>1;A2;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;A2;N1>0;F=;A2;C2;');
        Observer.Expect('r2.landO.walk', 'N:Y:0:C0;~F:Y:2:A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:C0;C0;A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r2.landQ.open', 'F=>;F=><;C0;C0;');
        Observer.Expect('r2.landQ.fill', 'A1;F=>;A1;N1>1;A2;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r2.landQ.set', 'Y||Quote|1|F-;A1;N1>0;F=;A1;C1;');
        Observer.Expect('r2.landQ.walk', 'N:Y:0:C0;~F:Y:1:A1;F=;A1;C1;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:C0;C0;A1;F=;A1;C1;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r2.blank.open', 'F=>;F=><;C0;C0;');
        Observer.Expect('r2.blank.fill', 'A1;F=>;A1;N1>1;A2;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:C0;A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~P:Y:2:A2;F=;A2;C2;~P:Y:1:A1;F=;A1;C1;~');
        Observer.Expect('r6.fill.open', 'F=>;F=><;C0;C0;');
        Observer.Expect('r6.fill.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~L:Y:6:C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r6.landO.open', 'F=>;F=><;C0;C0;');
        Observer.Expect('r6.landO.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;A2;F=;A2;C2;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:A6;F=;A6;C6;~F:Y:2:A2;F=;A2;C2;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:C0;C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r6.landQ.open', 'F=>;F=><;C0;C0;');
        Observer.Expect('r6.landQ.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r6.landQ.set', 'Y||Quote|1|F-;A1;N1>1;A5;N1>0;A1;F=;A1;C1;');
        Observer.Expect('r6.landQ.walk', 'N:Y:5:A5;F=;A5;C5;~F:Y:1:A1;F=;A1;C1;~N:Y:5:A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:5:C0;C0;A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r6.blank.open', 'F=>;F=><;C0;C0;');
        Observer.Expect('r6.blank.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~P:Y:6:A6;F=;A6;C6;~P:Y:5:A5;F=;A5;C5;~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_WD_____Edit()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WD____('Edit', 'fill', 'r1.fill.', '', 0);
        Log.SetRows(1);
        Run_WD____('Edit', 'land', 'r1.landO.', 'Order', 0);
        Log.SetRows(1);
        Run_WD____('Edit', 'land', 'r1.landQ.', 'Quote', 0);
        Log.SetRows(1);
        Run_WD____('Edit', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WD____('Edit', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WD____('Edit', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WD____('Edit', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WD____('Edit', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WD____('Edit', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WD____('Edit', 'fill', 'r19.fill.', '', 0);
        Log.SetRows(19);
        Run_WD____('Edit', 'land', 'r19.landO.', 'Order', 0);
        Log.SetRows(19);
        Run_WD____('Edit', 'land', 'r19.landQ.', 'Quote', 0);
        Log.SetRows(19);
        Run_WD____('Edit', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WD____('Edit', 'fill', 'r20.fill.', '', 0);
        Log.SetRows(20);
        Run_WD____('Edit', 'land', 'r20.landO.', 'Order', 0);
        Log.SetRows(20);
        Run_WD____('Edit', 'land', 'r20.landQ.', 'Quote', 0);
        Log.SetRows(20);
        Run_WD____('Edit', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r1.fill.open', '');
        Observer.Expect('r1.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r1.landO.open', '');
        Observer.Expect('r1.landO.set', 'Y||Order|0|');
        Observer.Expect('r1.landO.walk', 'N:N:0:~F:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('r1.landQ.open', '');
        Observer.Expect('r1.landQ.set', 'Y||Quote|1|');
        Observer.Expect('r1.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r1.blank.open', '');
        Observer.Expect('r1.blank.walk', 'C:Y:1:~L:Y:1:~N:Y:0:~N:N:0:~P:Y:1:~P:N:1:~');
        Observer.Expect('r2.fill.open', '');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', '');
        Observer.Expect('r2.landO.set', 'Y||Order|2|');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landQ.open', '');
        Observer.Expect('r2.landQ.set', 'Y||Quote|1|');
        Observer.Expect('r2.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', '');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', '');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', '');
        Observer.Expect('r6.landO.set', 'Y||Order|2|');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landQ.open', '');
        Observer.Expect('r6.landQ.set', 'Y||Quote|1|');
        Observer.Expect('r6.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', '');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Expect('r19.fill.open', '');
        Observer.Expect('r19.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:19:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.landO.open', '');
        Observer.Expect('r19.landO.set', 'Y||Order|2|');
        Observer.Expect('r19.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:10:~N:Y:14:~N:Y:18:~N:Y:0:~N:N:0:~L:Y:18:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.landQ.open', '');
        Observer.Expect('r19.landQ.set', 'Y||Quote|1|');
        Observer.Expect('r19.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:9:~N:Y:13:~N:Y:17:~N:Y:0:~N:N:0:~L:Y:17:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.blank.open', '');
        Observer.Expect('r19.blank.walk', 'C:Y:1:~L:Y:19:~N:Y:0:~N:N:0:~P:Y:19:~P:Y:18:~');
        Observer.Expect('r20.fill.open', '');
        Observer.Expect('r20.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:20:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.landO.open', '');
        Observer.Expect('r20.landO.set', 'Y||Order|2|');
        Observer.Expect('r20.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:10:~N:Y:14:~N:Y:18:~N:Y:0:~N:N:0:~L:Y:18:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.landQ.open', '');
        Observer.Expect('r20.landQ.set', 'Y||Quote|1|');
        Observer.Expect('r20.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:9:~N:Y:13:~N:Y:17:~N:Y:0:~N:N:0:~L:Y:17:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.blank.open', '');
        Observer.Expect('r20.blank.walk', 'C:Y:1:~L:Y:20:~N:Y:0:~N:N:0:~P:Y:20:~P:Y:19:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_WD_____View()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WD____('View', 'fill', 'r1.fill.', '', 0);
        Log.SetRows(1);
        Run_WD____('View', 'land', 'r1.landO.', 'Order', 0);
        Log.SetRows(1);
        Run_WD____('View', 'land', 'r1.landQ.', 'Quote', 0);
        Log.SetRows(1);
        Run_WD____('View', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WD____('View', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WD____('View', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WD____('View', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WD____('View', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WD____('View', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WD____('View', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WD____('View', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WD____('View', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WD____('View', 'fill', 'r19.fill.', '', 0);
        Log.SetRows(19);
        Run_WD____('View', 'land', 'r19.landO.', 'Order', 0);
        Log.SetRows(19);
        Run_WD____('View', 'land', 'r19.landQ.', 'Quote', 0);
        Log.SetRows(19);
        Run_WD____('View', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WD____('View', 'fill', 'r20.fill.', '', 0);
        Log.SetRows(20);
        Run_WD____('View', 'land', 'r20.landO.', 'Order', 0);
        Log.SetRows(20);
        Run_WD____('View', 'land', 'r20.landQ.', 'Quote', 0);
        Log.SetRows(20);
        Run_WD____('View', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r1.fill.open', '');
        Observer.Expect('r1.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r1.landO.open', '');
        Observer.Expect('r1.landO.set', 'Y||Order|0|');
        Observer.Expect('r1.landO.walk', 'N:N:0:~F:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('r1.landQ.open', '');
        Observer.Expect('r1.landQ.set', 'Y||Quote|1|');
        Observer.Expect('r1.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r1.blank.open', '');
        Observer.Expect('r1.blank.walk', 'C:Y:1:~L:Y:1:~N:Y:0:~N:N:0:~P:Y:1:~P:N:1:~');
        Observer.Expect('r2.fill.open', '');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', '');
        Observer.Expect('r2.landO.set', 'Y||Order|2|');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landQ.open', '');
        Observer.Expect('r2.landQ.set', 'Y||Quote|1|');
        Observer.Expect('r2.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', '');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', '');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', '');
        Observer.Expect('r6.landO.set', 'Y||Order|2|');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landQ.open', '');
        Observer.Expect('r6.landQ.set', 'Y||Quote|1|');
        Observer.Expect('r6.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', '');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Expect('r19.fill.open', '');
        Observer.Expect('r19.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:19:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.landO.open', '');
        Observer.Expect('r19.landO.set', 'Y||Order|2|');
        Observer.Expect('r19.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:10:~N:Y:14:~N:Y:18:~N:Y:0:~N:N:0:~L:Y:18:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.landQ.open', '');
        Observer.Expect('r19.landQ.set', 'Y||Quote|1|');
        Observer.Expect('r19.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:9:~N:Y:13:~N:Y:17:~N:Y:0:~N:N:0:~L:Y:17:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.blank.open', '');
        Observer.Expect('r19.blank.walk', 'C:Y:1:~L:Y:19:~N:Y:0:~N:N:0:~P:Y:19:~P:Y:18:~');
        Observer.Expect('r20.fill.open', '');
        Observer.Expect('r20.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:20:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.landO.open', '');
        Observer.Expect('r20.landO.set', 'Y||Order|2|');
        Observer.Expect('r20.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:10:~N:Y:14:~N:Y:18:~N:Y:0:~N:N:0:~L:Y:18:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.landQ.open', '');
        Observer.Expect('r20.landQ.set', 'Y||Quote|1|');
        Observer.Expect('r20.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:9:~N:Y:13:~N:Y:17:~N:Y:0:~N:N:0:~L:Y:17:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.blank.open', '');
        Observer.Expect('r20.blank.walk', 'C:Y:1:~L:Y:20:~N:Y:0:~N:N:0:~P:Y:20:~P:Y:19:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_WD_____New()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_WD____('New', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WD____('New', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WD____('New', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WD____('New', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WD____('New', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WD____('New', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WD____('New', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WD____('New', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r2.landO.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r2.landQ.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r2.blank.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r6.fill.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r6.landO.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r6.landQ.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r6.blank.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Verify();
    end;

    [Test]
    procedure Route_WD_____Trap()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_WD____('Trap', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WD____('Trap', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WD____('Trap', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WD____('Trap', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WD____('Trap', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WD____('Trap', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WD____('Trap', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WD____('Trap', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', '');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', '');
        Observer.Expect('r2.landO.set', 'Y||Order|2|');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landQ.open', '');
        Observer.Expect('r2.landQ.set', 'Y||Quote|1|');
        Observer.Expect('r2.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', '');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', '');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', '');
        Observer.Expect('r6.landO.set', 'Y||Order|2|');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landQ.open', '');
        Observer.Expect('r6.landQ.set', 'Y||Quote|1|');
        Observer.Expect('r6.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', '');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal_WD____')]
    procedure Route_WD_____Modal()
    begin
        Log.Reset();
        Log.SetRows(2);
        RunM_WD____('fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        RunM_WD____('land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        RunM_WD____('land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        RunM_WD____('blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        RunM_WD____('fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        RunM_WD____('land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        RunM_WD____('land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        RunM_WD____('blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', '');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', '');
        Observer.Expect('r2.landO.set', 'Y||Order|2|');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landQ.open', '');
        Observer.Expect('r2.landQ.set', 'Y||Quote|1|');
        Observer.Expect('r2.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', '');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', '');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', '');
        Observer.Expect('r6.landO.set', 'Y||Order|2|');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landQ.open', '');
        Observer.Expect('r6.landQ.set', 'Y||Quote|1|');
        Observer.Expect('r6.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', '');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_WDf____Edit()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WDf___('Edit', 'fill', 'r1.fill.', '', 0);
        Log.SetRows(1);
        Run_WDf___('Edit', 'land', 'r1.landO.', 'Order', 0);
        Log.SetRows(1);
        Run_WDf___('Edit', 'land', 'r1.landQ.', 'Quote', 0);
        Log.SetRows(1);
        Run_WDf___('Edit', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WDf___('Edit', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WDf___('Edit', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WDf___('Edit', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WDf___('Edit', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WDf___('Edit', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WDf___('Edit', 'fill', 'r19.fill.', '', 0);
        Log.SetRows(19);
        Run_WDf___('Edit', 'land', 'r19.landO.', 'Order', 0);
        Log.SetRows(19);
        Run_WDf___('Edit', 'land', 'r19.landQ.', 'Quote', 0);
        Log.SetRows(19);
        Run_WDf___('Edit', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WDf___('Edit', 'fill', 'r20.fill.', '', 0);
        Log.SetRows(20);
        Run_WDf___('Edit', 'land', 'r20.landO.', 'Order', 0);
        Log.SetRows(20);
        Run_WDf___('Edit', 'land', 'r20.landQ.', 'Quote', 0);
        Log.SetRows(20);
        Run_WDf___('Edit', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r1.fill.open', 'F=><;');
        Observer.Expect('r1.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r1.landO.open', 'F=><;');
        Observer.Expect('r1.landO.set', 'Y||Order|0|F-;');
        Observer.Expect('r1.landO.walk', 'N:N:0:~F:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('r1.landQ.open', 'F=><;');
        Observer.Expect('r1.landQ.set', 'Y||Quote|1|F-;');
        Observer.Expect('r1.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r1.blank.open', 'F=><;');
        Observer.Expect('r1.blank.walk', 'C:Y:1:~L:Y:1:~N:Y:0:~N:N:0:~P:Y:1:~P:N:1:~');
        Observer.Expect('r2.fill.open', 'F=><;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', 'F=><;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landQ.open', 'F=><;');
        Observer.Expect('r2.landQ.set', 'Y||Quote|1|F-;');
        Observer.Expect('r2.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', 'F=><;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', 'F=><;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', 'F=><;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landQ.open', 'F=><;');
        Observer.Expect('r6.landQ.set', 'Y||Quote|1|F-;');
        Observer.Expect('r6.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', 'F=><;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Expect('r19.fill.open', 'F=><;');
        Observer.Expect('r19.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:19:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.landO.open', 'F=><;');
        Observer.Expect('r19.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r19.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:10:~N:Y:14:~N:Y:18:~N:Y:0:~N:N:0:~L:Y:18:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.landQ.open', 'F=><;');
        Observer.Expect('r19.landQ.set', 'Y||Quote|1|F-;');
        Observer.Expect('r19.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:9:~N:Y:13:~N:Y:17:~N:Y:0:~N:N:0:~L:Y:17:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.blank.open', 'F=><;');
        Observer.Expect('r19.blank.walk', 'C:Y:1:~L:Y:19:~N:Y:0:~N:N:0:~P:Y:19:~P:Y:18:~');
        Observer.Expect('r20.fill.open', 'F=><;');
        Observer.Expect('r20.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:20:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.landO.open', 'F=><;');
        Observer.Expect('r20.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r20.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:10:~N:Y:14:~N:Y:18:~N:Y:0:~N:N:0:~L:Y:18:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.landQ.open', 'F=><;');
        Observer.Expect('r20.landQ.set', 'Y||Quote|1|F-;');
        Observer.Expect('r20.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:9:~N:Y:13:~N:Y:17:~N:Y:0:~N:N:0:~L:Y:17:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.blank.open', 'F=><;');
        Observer.Expect('r20.blank.walk', 'C:Y:1:~L:Y:20:~N:Y:0:~N:N:0:~P:Y:20:~P:Y:19:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_WDf____View()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WDf___('View', 'fill', 'r1.fill.', '', 0);
        Log.SetRows(1);
        Run_WDf___('View', 'land', 'r1.landO.', 'Order', 0);
        Log.SetRows(1);
        Run_WDf___('View', 'land', 'r1.landQ.', 'Quote', 0);
        Log.SetRows(1);
        Run_WDf___('View', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WDf___('View', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WDf___('View', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WDf___('View', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WDf___('View', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WDf___('View', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WDf___('View', 'fill', 'r19.fill.', '', 0);
        Log.SetRows(19);
        Run_WDf___('View', 'land', 'r19.landO.', 'Order', 0);
        Log.SetRows(19);
        Run_WDf___('View', 'land', 'r19.landQ.', 'Quote', 0);
        Log.SetRows(19);
        Run_WDf___('View', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WDf___('View', 'fill', 'r20.fill.', '', 0);
        Log.SetRows(20);
        Run_WDf___('View', 'land', 'r20.landO.', 'Order', 0);
        Log.SetRows(20);
        Run_WDf___('View', 'land', 'r20.landQ.', 'Quote', 0);
        Log.SetRows(20);
        Run_WDf___('View', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r1.fill.open', 'F=><;');
        Observer.Expect('r1.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r1.landO.open', 'F=><;');
        Observer.Expect('r1.landO.set', 'Y||Order|0|F-;');
        Observer.Expect('r1.landO.walk', 'N:N:0:~F:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('r1.landQ.open', 'F=><;');
        Observer.Expect('r1.landQ.set', 'Y||Quote|1|F-;');
        Observer.Expect('r1.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r1.blank.open', 'F=><;');
        Observer.Expect('r1.blank.walk', 'C:Y:1:~L:Y:1:~N:Y:0:~N:N:0:~P:Y:1:~P:N:1:~');
        Observer.Expect('r2.fill.open', 'F=><;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', 'F=><;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landQ.open', 'F=><;');
        Observer.Expect('r2.landQ.set', 'Y||Quote|1|F-;');
        Observer.Expect('r2.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', 'F=><;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', 'F=><;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', 'F=><;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landQ.open', 'F=><;');
        Observer.Expect('r6.landQ.set', 'Y||Quote|1|F-;');
        Observer.Expect('r6.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', 'F=><;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Expect('r19.fill.open', 'F=><;');
        Observer.Expect('r19.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:19:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.landO.open', 'F=><;');
        Observer.Expect('r19.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r19.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:10:~N:Y:14:~N:Y:18:~N:Y:0:~N:N:0:~L:Y:18:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.landQ.open', 'F=><;');
        Observer.Expect('r19.landQ.set', 'Y||Quote|1|F-;');
        Observer.Expect('r19.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:9:~N:Y:13:~N:Y:17:~N:Y:0:~N:N:0:~L:Y:17:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.blank.open', 'F=><;');
        Observer.Expect('r19.blank.walk', 'C:Y:1:~L:Y:19:~N:Y:0:~N:N:0:~P:Y:19:~P:Y:18:~');
        Observer.Expect('r20.fill.open', 'F=><;');
        Observer.Expect('r20.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:20:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.landO.open', 'F=><;');
        Observer.Expect('r20.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r20.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:10:~N:Y:14:~N:Y:18:~N:Y:0:~N:N:0:~L:Y:18:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.landQ.open', 'F=><;');
        Observer.Expect('r20.landQ.set', 'Y||Quote|1|F-;');
        Observer.Expect('r20.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:9:~N:Y:13:~N:Y:17:~N:Y:0:~N:N:0:~L:Y:17:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.blank.open', 'F=><;');
        Observer.Expect('r20.blank.walk', 'C:Y:1:~L:Y:20:~N:Y:0:~N:N:0:~P:Y:20:~P:Y:19:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_WDf____New()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_WDf___('New', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WDf___('New', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WDf___('New', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WDf___('New', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WDf___('New', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WDf___('New', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WDf___('New', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WDf___('New', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r2.landO.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r2.landQ.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r2.blank.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r6.fill.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r6.landO.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r6.landQ.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r6.blank.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Verify();
    end;

    [Test]
    procedure Route_WDf____Trap()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_WDf___('Trap', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WDf___('Trap', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WDf___('Trap', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WDf___('Trap', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WDf___('Trap', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WDf___('Trap', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WDf___('Trap', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WDf___('Trap', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', 'F=><;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', 'F=><;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landQ.open', 'F=><;');
        Observer.Expect('r2.landQ.set', 'Y||Quote|1|F-;');
        Observer.Expect('r2.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', 'F=><;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', 'F=><;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', 'F=><;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landQ.open', 'F=><;');
        Observer.Expect('r6.landQ.set', 'Y||Quote|1|F-;');
        Observer.Expect('r6.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', 'F=><;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal_WDf___')]
    procedure Route_WDf____Modal()
    begin
        Log.Reset();
        Log.SetRows(2);
        RunM_WDf___('fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        RunM_WDf___('land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        RunM_WDf___('land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        RunM_WDf___('blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        RunM_WDf___('fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        RunM_WDf___('land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        RunM_WDf___('land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        RunM_WDf___('blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', 'F=>;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', 'F=>;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landQ.open', 'F=>;');
        Observer.Expect('r2.landQ.set', 'Y||Quote|1|F-;');
        Observer.Expect('r2.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', 'F=>;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', 'F=>;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', 'F=>;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landQ.open', 'F=>;');
        Observer.Expect('r6.landQ.set', 'Y||Quote|1|F-;');
        Observer.Expect('r6.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', 'F=>;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_WDfn___Edit()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WDfn__('Edit', 'fill', 'r1.fill.', '', 0);
        Log.SetRows(1);
        Run_WDfn__('Edit', 'land', 'r1.landO.', 'Order', 0);
        Log.SetRows(1);
        Run_WDfn__('Edit', 'land', 'r1.landQ.', 'Quote', 0);
        Log.SetRows(1);
        Run_WDfn__('Edit', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WDfn__('Edit', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WDfn__('Edit', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WDfn__('Edit', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WDfn__('Edit', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WDfn__('Edit', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WDfn__('Edit', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfn__('Edit', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WDfn__('Edit', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WDfn__('Edit', 'fill', 'r19.fill.', '', 0);
        Log.SetRows(19);
        Run_WDfn__('Edit', 'land', 'r19.landO.', 'Order', 0);
        Log.SetRows(19);
        Run_WDfn__('Edit', 'land', 'r19.landQ.', 'Quote', 0);
        Log.SetRows(19);
        Run_WDfn__('Edit', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WDfn__('Edit', 'fill', 'r20.fill.', '', 0);
        Log.SetRows(20);
        Run_WDfn__('Edit', 'land', 'r20.landO.', 'Order', 0);
        Log.SetRows(20);
        Run_WDfn__('Edit', 'land', 'r20.landQ.', 'Quote', 0);
        Log.SetRows(20);
        Run_WDfn__('Edit', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r1.fill.open', 'F=><;N1>0;N-1>0;');
        Observer.Expect('r1.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r1.landO.open', 'F=><;N1>0;N-1>0;');
        Observer.Expect('r1.landO.set', 'Y||Order|0|F-;');
        Observer.Expect('r1.landO.walk', 'N:N:0:~F:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('r1.landQ.open', 'F=><;N1>0;N-1>0;');
        Observer.Expect('r1.landQ.set', 'Y||Quote|1|F-;N1>0;');
        Observer.Expect('r1.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r1.blank.open', 'F=><;N1>0;N-1>0;');
        Observer.Expect('r1.blank.walk', 'C:Y:1:~L:Y:1:~N:Y:0:~N:N:0:~P:Y:1:~P:N:1:~');
        Observer.Expect('r2.fill.open', 'F=><;N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', 'F=><;N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;N1>0;');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landQ.open', 'F=><;N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.landQ.set', 'Y||Quote|1|F-;N1>0;');
        Observer.Expect('r2.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', 'F=><;N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;N1>1;N1>0;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landQ.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.landQ.set', 'Y||Quote|1|F-;N1>1;N1>0;');
        Observer.Expect('r6.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Expect('r19.fill.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r19.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:19:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.landO.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r19.landO.set', 'Y||Order|2|F-;N1>1;N1>1;N1>1;N1>1;N1>0;');
        Observer.Expect('r19.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:10:~N:Y:14:~N:Y:18:~N:Y:0:~N:N:0:~L:Y:18:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.landQ.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r19.landQ.set', 'Y||Quote|1|F-;N1>1;N1>1;N1>1;N1>1;N1>0;');
        Observer.Expect('r19.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:9:~N:Y:13:~N:Y:17:~N:Y:0:~N:N:0:~L:Y:17:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.blank.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r19.blank.walk', 'C:Y:1:~L:Y:19:~N:Y:0:~N:N:0:~P:Y:19:~P:Y:18:~');
        Observer.Expect('r20.fill.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N-1>0;');
        Observer.Expect('r20.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:20:N1>0;~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.landO.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N-1>0;');
        Observer.Expect('r20.landO.set', 'Y||Order|2|F-;N1>1;N1>1;N1>1;N1>1;N1>0;');
        Observer.Expect('r20.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:10:~N:Y:14:~N:Y:18:~N:Y:0:~N:N:0:~L:Y:18:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.landQ.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N-1>0;');
        Observer.Expect('r20.landQ.set', 'Y||Quote|1|F-;N1>1;N1>1;N1>1;N1>1;N1>0;');
        Observer.Expect('r20.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:9:~N:Y:13:~N:Y:17:~N:Y:0:~N:N:0:~L:Y:17:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.blank.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N-1>0;');
        Observer.Expect('r20.blank.walk', 'C:Y:1:~L:Y:20:N1>0;~N:Y:0:~N:N:0:~P:Y:20:~P:Y:19:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_WDfn___View()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WDfn__('View', 'fill', 'r1.fill.', '', 0);
        Log.SetRows(1);
        Run_WDfn__('View', 'land', 'r1.landO.', 'Order', 0);
        Log.SetRows(1);
        Run_WDfn__('View', 'land', 'r1.landQ.', 'Quote', 0);
        Log.SetRows(1);
        Run_WDfn__('View', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WDfn__('View', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WDfn__('View', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WDfn__('View', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WDfn__('View', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WDfn__('View', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WDfn__('View', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfn__('View', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WDfn__('View', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WDfn__('View', 'fill', 'r19.fill.', '', 0);
        Log.SetRows(19);
        Run_WDfn__('View', 'land', 'r19.landO.', 'Order', 0);
        Log.SetRows(19);
        Run_WDfn__('View', 'land', 'r19.landQ.', 'Quote', 0);
        Log.SetRows(19);
        Run_WDfn__('View', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WDfn__('View', 'fill', 'r20.fill.', '', 0);
        Log.SetRows(20);
        Run_WDfn__('View', 'land', 'r20.landO.', 'Order', 0);
        Log.SetRows(20);
        Run_WDfn__('View', 'land', 'r20.landQ.', 'Quote', 0);
        Log.SetRows(20);
        Run_WDfn__('View', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r1.fill.open', 'F=><;N1>0;N-1>0;');
        Observer.Expect('r1.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r1.landO.open', 'F=><;N1>0;N-1>0;');
        Observer.Expect('r1.landO.set', 'Y||Order|0|F-;');
        Observer.Expect('r1.landO.walk', 'N:N:0:~F:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('r1.landQ.open', 'F=><;N1>0;N-1>0;');
        Observer.Expect('r1.landQ.set', 'Y||Quote|1|F-;N1>0;');
        Observer.Expect('r1.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r1.blank.open', 'F=><;N1>0;N-1>0;');
        Observer.Expect('r1.blank.walk', 'C:Y:1:~L:Y:1:~N:Y:0:~N:N:0:~P:Y:1:~P:N:1:~');
        Observer.Expect('r2.fill.open', 'F=><;N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', 'F=><;N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;N1>0;');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landQ.open', 'F=><;N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.landQ.set', 'Y||Quote|1|F-;N1>0;');
        Observer.Expect('r2.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', 'F=><;N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;N1>1;N1>0;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landQ.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.landQ.set', 'Y||Quote|1|F-;N1>1;N1>0;');
        Observer.Expect('r6.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Expect('r19.fill.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r19.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:19:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.landO.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r19.landO.set', 'Y||Order|2|F-;N1>1;N1>1;N1>1;N1>1;N1>0;');
        Observer.Expect('r19.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:10:~N:Y:14:~N:Y:18:~N:Y:0:~N:N:0:~L:Y:18:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.landQ.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r19.landQ.set', 'Y||Quote|1|F-;N1>1;N1>1;N1>1;N1>1;N1>0;');
        Observer.Expect('r19.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:9:~N:Y:13:~N:Y:17:~N:Y:0:~N:N:0:~L:Y:17:~N:Y:0:~N:N:0:~');
        Observer.Expect('r19.blank.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r19.blank.walk', 'C:Y:1:~L:Y:19:~N:Y:0:~N:N:0:~P:Y:19:~P:Y:18:~');
        Observer.Expect('r20.fill.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N-1>0;');
        Observer.Expect('r20.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:20:N1>0;~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.landO.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N-1>0;');
        Observer.Expect('r20.landO.set', 'Y||Order|2|F-;N1>1;N1>1;N1>1;N1>1;N1>0;');
        Observer.Expect('r20.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:10:~N:Y:14:~N:Y:18:~N:Y:0:~N:N:0:~L:Y:18:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.landQ.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N-1>0;');
        Observer.Expect('r20.landQ.set', 'Y||Quote|1|F-;N1>1;N1>1;N1>1;N1>1;N1>0;');
        Observer.Expect('r20.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:9:~N:Y:13:~N:Y:17:~N:Y:0:~N:N:0:~L:Y:17:~N:Y:0:~N:N:0:~');
        Observer.Expect('r20.blank.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N-1>0;');
        Observer.Expect('r20.blank.walk', 'C:Y:1:~L:Y:20:N1>0;~N:Y:0:~N:N:0:~P:Y:20:~P:Y:19:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_WDfn___New()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_WDfn__('New', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WDfn__('New', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WDfn__('New', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WDfn__('New', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WDfn__('New', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WDfn__('New', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfn__('New', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WDfn__('New', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r2.landO.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r2.landQ.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r2.blank.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r6.fill.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r6.landO.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r6.landQ.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r6.blank.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Verify();
    end;

    [Test]
    procedure Route_WDfn___Trap()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_WDfn__('Trap', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WDfn__('Trap', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WDfn__('Trap', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WDfn__('Trap', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WDfn__('Trap', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WDfn__('Trap', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfn__('Trap', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WDfn__('Trap', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', 'F=><;N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', 'F=><;N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;N1>0;');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landQ.open', 'F=><;N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.landQ.set', 'Y||Quote|1|F-;N1>0;');
        Observer.Expect('r2.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', 'F=><;N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;N1>1;N1>0;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landQ.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.landQ.set', 'Y||Quote|1|F-;N1>1;N1>0;');
        Observer.Expect('r6.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', 'F=><;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal_WDfn__')]
    procedure Route_WDfn___Modal()
    begin
        Log.Reset();
        Log.SetRows(2);
        RunM_WDfn__('fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        RunM_WDfn__('land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        RunM_WDfn__('land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        RunM_WDfn__('blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        RunM_WDfn__('fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        RunM_WDfn__('land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        RunM_WDfn__('land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        RunM_WDfn__('blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', 'F=>;N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', 'F=>;N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;N1>0;');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landQ.open', 'F=>;N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.landQ.set', 'Y||Quote|1|F-;N1>0;');
        Observer.Expect('r2.landQ.walk', 'N:Y:0:~F:Y:1:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', 'F=>;N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;N1>1;N1>0;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landQ.open', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.landQ.set', 'Y||Quote|1|F-;N1>1;N1>0;');
        Observer.Expect('r6.landQ.walk', 'N:Y:5:~F:Y:1:~N:Y:5:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:5:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', 'F=>;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_WDfnac_Edit()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WDfnac('Edit', 'fill', 'r1.fill.', '', 0);
        Log.SetRows(1);
        Run_WDfnac('Edit', 'land', 'r1.landO.', 'Order', 0);
        Log.SetRows(1);
        Run_WDfnac('Edit', 'land', 'r1.landQ.', 'Quote', 0);
        Log.SetRows(1);
        Run_WDfnac('Edit', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WDfnac('Edit', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WDfnac('Edit', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WDfnac('Edit', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WDfnac('Edit', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WDfnac('Edit', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WDfnac('Edit', 'fill', 'r19.fill.', '', 0);
        Log.SetRows(19);
        Run_WDfnac('Edit', 'land', 'r19.landO.', 'Order', 0);
        Log.SetRows(19);
        Run_WDfnac('Edit', 'land', 'r19.landQ.', 'Quote', 0);
        Log.SetRows(19);
        Run_WDfnac('Edit', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WDfnac('Edit', 'fill', 'r20.fill.', '', 0);
        Log.SetRows(20);
        Run_WDfnac('Edit', 'land', 'r20.landO.', 'Order', 0);
        Log.SetRows(20);
        Run_WDfnac('Edit', 'land', 'r20.landQ.', 'Quote', 0);
        Log.SetRows(20);
        Run_WDfnac('Edit', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r1.fill.open', 'F=><;A1;N1>0;N-1>0;F=;A1;C1;');
        Observer.Expect('r1.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:0:C0;~N:N:0:~N:N:0:~L:Y:1:C0;C0;A1;F=;A1;C1;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r1.landO.open', 'F=><;A1;N1>0;N-1>0;F=;A1;C1;');
        Observer.Expect('r1.landO.set', 'Y||Order|0|F-;C0;C0;');
        Observer.Expect('r1.landO.walk', 'N:N:0:~F:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:N:0:C0;C0;~N:N:0:~N:N:0:~');
        Observer.Expect('r1.landQ.open', 'F=><;A1;N1>0;N-1>0;F=;A1;C1;');
        Observer.Expect('r1.landQ.set', 'Y||Quote|1|F-;A1;N1>0;F=;A1;C1;');
        Observer.Expect('r1.landQ.walk', 'N:Y:0:C0;~F:Y:1:A1;F=;A1;C1;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:C0;C0;A1;F=;A1;C1;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r1.blank.open', 'F=><;A1;N1>0;N-1>0;F=;A1;C1;');
        Observer.Expect('r1.blank.walk', 'C:Y:1:~L:Y:1:C0;A1;F=;A1;C1;~N:Y:0:C0;~N:N:0:~P:Y:1:A1;F=;A1;C1;~P:N:1:~');
        Observer.Expect('r2.fill.open', 'F=><;A1;N1>1;A2;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~L:Y:2:C0;C0;A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r2.landO.open', 'F=><;A1;N1>1;A2;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;A2;N1>0;F=;A2;C2;');
        Observer.Expect('r2.landO.walk', 'N:Y:0:C0;~F:Y:2:A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:C0;C0;A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r2.landQ.open', 'F=><;A1;N1>1;A2;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r2.landQ.set', 'Y||Quote|1|F-;A1;N1>0;F=;A1;C1;');
        Observer.Expect('r2.landQ.walk', 'N:Y:0:C0;~F:Y:1:A1;F=;A1;C1;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:C0;C0;A1;F=;A1;C1;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r2.blank.open', 'F=><;A1;N1>1;A2;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:C0;A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~P:Y:2:A2;F=;A2;C2;~P:Y:1:A1;F=;A1;C1;~');
        Observer.Expect('r6.fill.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~L:Y:6:C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r6.landO.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;A2;F=;A2;C2;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:A6;F=;A6;C6;~F:Y:2:A2;F=;A2;C2;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:C0;C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r6.landQ.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r6.landQ.set', 'Y||Quote|1|F-;A1;N1>1;A5;N1>0;A1;F=;A1;C1;');
        Observer.Expect('r6.landQ.walk', 'N:Y:5:A5;F=;A5;C5;~F:Y:1:A1;F=;A1;C1;~N:Y:5:A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:5:C0;C0;A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r6.blank.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~P:Y:6:A6;F=;A6;C6;~P:Y:5:A5;F=;A5;C5;~');
        Observer.Expect('r19.fill.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>1;A7;N1>1;A8;N1>1;A9;N1>1;A10;N1>1;A11;N1>1;A12;N1>1;A13;N1>1;A14;N1>1;A15;N1>1;A16;N1>1;A17;N1>1;A18;N1>1;A19;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r19.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~L:Y:19:C0;A19;F=;A19;C19;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r19.landO.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>1;A7;N1>1;A8;N1>1;A9;N1>1;A10;N1>1;A11;N1>1;A12;N1>1;A13;N1>1;A14;N1>1;A15;N1>1;A16;N1>1;A17;N1>1;A18;N1>1;A19;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r19.landO.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>1;A10;N1>1;A14;N1>1;A18;N1>0;A2;F=;A2;C2;');
        Observer.Expect('r19.landO.walk', 'N:Y:6:A6;F=;A6;C6;~F:Y:2:A2;F=;A2;C2;~N:Y:6:A6;F=;A6;C6;~N:Y:10:A10;F=;A10;C10;~N:Y:14:A14;F=;A14;C14;~N:Y:18:A18;F=;A18;C18;~N:Y:0:C0;~N:N:0:~L:Y:18:C0;C0;A18;F=;A18;C18;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r19.landQ.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>1;A7;N1>1;A8;N1>1;A9;N1>1;A10;N1>1;A11;N1>1;A12;N1>1;A13;N1>1;A14;N1>1;A15;N1>1;A16;N1>1;A17;N1>1;A18;N1>1;A19;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r19.landQ.set', 'Y||Quote|1|F-;A1;N1>1;A5;N1>1;A9;N1>1;A13;N1>1;A17;N1>0;A1;F=;A1;C1;');
        Observer.Expect('r19.landQ.walk', 'N:Y:5:A5;F=;A5;C5;~F:Y:1:A1;F=;A1;C1;~N:Y:5:A5;F=;A5;C5;~N:Y:9:A9;F=;A9;C9;~N:Y:13:A13;F=;A13;C13;~N:Y:17:A17;F=;A17;C17;~N:Y:0:C0;~N:N:0:~L:Y:17:C0;C0;A17;F=;A17;C17;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r19.blank.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>1;A7;N1>1;A8;N1>1;A9;N1>1;A10;N1>1;A11;N1>1;A12;N1>1;A13;N1>1;A14;N1>1;A15;N1>1;A16;N1>1;A17;N1>1;A18;N1>1;A19;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r19.blank.walk', 'C:Y:1:~L:Y:19:C0;A19;F=;A19;C19;~N:Y:0:C0;~N:N:0:~P:Y:19:A19;F=;A19;C19;~P:Y:18:A18;F=;A18;C18;~');
        Observer.Expect('r20.fill.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>1;A7;N1>1;A8;N1>1;A9;N1>1;A10;N1>1;A11;N1>1;A12;N1>1;A13;N1>1;A14;N1>1;A15;N1>1;A16;N1>1;A17;N1>1;A18;N1>1;A19;N1>1;A20;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r20.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~L:Y:20:A20;N1>0;C0;A20;F=;A20;C20;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r20.landO.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>1;A7;N1>1;A8;N1>1;A9;N1>1;A10;N1>1;A11;N1>1;A12;N1>1;A13;N1>1;A14;N1>1;A15;N1>1;A16;N1>1;A17;N1>1;A18;N1>1;A19;N1>1;A20;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r20.landO.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>1;A10;N1>1;A14;N1>1;A18;N1>0;A2;F=;A2;C2;');
        Observer.Expect('r20.landO.walk', 'N:Y:6:A6;F=;A6;C6;~F:Y:2:A2;F=;A2;C2;~N:Y:6:A6;F=;A6;C6;~N:Y:10:A10;F=;A10;C10;~N:Y:14:A14;F=;A14;C14;~N:Y:18:A18;F=;A18;C18;~N:Y:0:C0;~N:N:0:~L:Y:18:C0;C0;A18;F=;A18;C18;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r20.landQ.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>1;A7;N1>1;A8;N1>1;A9;N1>1;A10;N1>1;A11;N1>1;A12;N1>1;A13;N1>1;A14;N1>1;A15;N1>1;A16;N1>1;A17;N1>1;A18;N1>1;A19;N1>1;A20;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r20.landQ.set', 'Y||Quote|1|F-;A1;N1>1;A5;N1>1;A9;N1>1;A13;N1>1;A17;N1>0;A1;F=;A1;C1;');
        Observer.Expect('r20.landQ.walk', 'N:Y:5:A5;F=;A5;C5;~F:Y:1:A1;F=;A1;C1;~N:Y:5:A5;F=;A5;C5;~N:Y:9:A9;F=;A9;C9;~N:Y:13:A13;F=;A13;C13;~N:Y:17:A17;F=;A17;C17;~N:Y:0:C0;~N:N:0:~L:Y:17:C0;C0;A17;F=;A17;C17;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r20.blank.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>1;A7;N1>1;A8;N1>1;A9;N1>1;A10;N1>1;A11;N1>1;A12;N1>1;A13;N1>1;A14;N1>1;A15;N1>1;A16;N1>1;A17;N1>1;A18;N1>1;A19;N1>1;A20;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r20.blank.walk', 'C:Y:1:~L:Y:20:A20;N1>0;C0;A20;F=;A20;C20;~N:Y:0:C0;~N:N:0:~P:Y:20:A20;F=;A20;C20;~P:Y:19:A19;F=;A19;C19;~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_WDfnac_View()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WDfnac('View', 'fill', 'r1.fill.', '', 0);
        Log.SetRows(1);
        Run_WDfnac('View', 'land', 'r1.landO.', 'Order', 0);
        Log.SetRows(1);
        Run_WDfnac('View', 'land', 'r1.landQ.', 'Quote', 0);
        Log.SetRows(1);
        Run_WDfnac('View', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WDfnac('View', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WDfnac('View', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WDfnac('View', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WDfnac('View', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WDfnac('View', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WDfnac('View', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfnac('View', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WDfnac('View', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WDfnac('View', 'fill', 'r19.fill.', '', 0);
        Log.SetRows(19);
        Run_WDfnac('View', 'land', 'r19.landO.', 'Order', 0);
        Log.SetRows(19);
        Run_WDfnac('View', 'land', 'r19.landQ.', 'Quote', 0);
        Log.SetRows(19);
        Run_WDfnac('View', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WDfnac('View', 'fill', 'r20.fill.', '', 0);
        Log.SetRows(20);
        Run_WDfnac('View', 'land', 'r20.landO.', 'Order', 0);
        Log.SetRows(20);
        Run_WDfnac('View', 'land', 'r20.landQ.', 'Quote', 0);
        Log.SetRows(20);
        Run_WDfnac('View', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r1.fill.open', 'F=><;A1;N1>0;N-1>0;F=;A1;C1;');
        Observer.Expect('r1.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:0:C0;~N:N:0:~N:N:0:~L:Y:1:C0;C0;A1;F=;A1;C1;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r1.landO.open', 'F=><;A1;N1>0;N-1>0;F=;A1;C1;');
        Observer.Expect('r1.landO.set', 'Y||Order|0|F-;C0;C0;');
        Observer.Expect('r1.landO.walk', 'N:N:0:~F:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:N:0:C0;C0;~N:N:0:~N:N:0:~');
        Observer.Expect('r1.landQ.open', 'F=><;A1;N1>0;N-1>0;F=;A1;C1;');
        Observer.Expect('r1.landQ.set', 'Y||Quote|1|F-;A1;N1>0;F=;A1;C1;');
        Observer.Expect('r1.landQ.walk', 'N:Y:0:C0;~F:Y:1:A1;F=;A1;C1;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:C0;C0;A1;F=;A1;C1;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r1.blank.open', 'F=><;A1;N1>0;N-1>0;F=;A1;C1;');
        Observer.Expect('r1.blank.walk', 'C:Y:1:~L:Y:1:C0;A1;F=;A1;C1;~N:Y:0:C0;~N:N:0:~P:Y:1:A1;F=;A1;C1;~P:N:1:~');
        Observer.Expect('r2.fill.open', 'F=><;A1;N1>1;A2;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~L:Y:2:C0;C0;A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r2.landO.open', 'F=><;A1;N1>1;A2;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;A2;N1>0;F=;A2;C2;');
        Observer.Expect('r2.landO.walk', 'N:Y:0:C0;~F:Y:2:A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:C0;C0;A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r2.landQ.open', 'F=><;A1;N1>1;A2;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r2.landQ.set', 'Y||Quote|1|F-;A1;N1>0;F=;A1;C1;');
        Observer.Expect('r2.landQ.walk', 'N:Y:0:C0;~F:Y:1:A1;F=;A1;C1;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:C0;C0;A1;F=;A1;C1;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r2.blank.open', 'F=><;A1;N1>1;A2;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:C0;A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~P:Y:2:A2;F=;A2;C2;~P:Y:1:A1;F=;A1;C1;~');
        Observer.Expect('r6.fill.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~L:Y:6:C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r6.landO.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;A2;F=;A2;C2;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:A6;F=;A6;C6;~F:Y:2:A2;F=;A2;C2;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:C0;C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r6.landQ.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r6.landQ.set', 'Y||Quote|1|F-;A1;N1>1;A5;N1>0;A1;F=;A1;C1;');
        Observer.Expect('r6.landQ.walk', 'N:Y:5:A5;F=;A5;C5;~F:Y:1:A1;F=;A1;C1;~N:Y:5:A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:5:C0;C0;A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r6.blank.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~P:Y:6:A6;F=;A6;C6;~P:Y:5:A5;F=;A5;C5;~');
        Observer.Expect('r19.fill.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>1;A7;N1>1;A8;N1>1;A9;N1>1;A10;N1>1;A11;N1>1;A12;N1>1;A13;N1>1;A14;N1>1;A15;N1>1;A16;N1>1;A17;N1>1;A18;N1>1;A19;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r19.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~L:Y:19:C0;A19;F=;A19;C19;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r19.landO.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>1;A7;N1>1;A8;N1>1;A9;N1>1;A10;N1>1;A11;N1>1;A12;N1>1;A13;N1>1;A14;N1>1;A15;N1>1;A16;N1>1;A17;N1>1;A18;N1>1;A19;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r19.landO.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>1;A10;N1>1;A14;N1>1;A18;N1>0;A2;F=;A2;C2;');
        Observer.Expect('r19.landO.walk', 'N:Y:6:A6;F=;A6;C6;~F:Y:2:A2;F=;A2;C2;~N:Y:6:A6;F=;A6;C6;~N:Y:10:A10;F=;A10;C10;~N:Y:14:A14;F=;A14;C14;~N:Y:18:A18;F=;A18;C18;~N:Y:0:C0;~N:N:0:~L:Y:18:C0;C0;A18;F=;A18;C18;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r19.landQ.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>1;A7;N1>1;A8;N1>1;A9;N1>1;A10;N1>1;A11;N1>1;A12;N1>1;A13;N1>1;A14;N1>1;A15;N1>1;A16;N1>1;A17;N1>1;A18;N1>1;A19;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r19.landQ.set', 'Y||Quote|1|F-;A1;N1>1;A5;N1>1;A9;N1>1;A13;N1>1;A17;N1>0;A1;F=;A1;C1;');
        Observer.Expect('r19.landQ.walk', 'N:Y:5:A5;F=;A5;C5;~F:Y:1:A1;F=;A1;C1;~N:Y:5:A5;F=;A5;C5;~N:Y:9:A9;F=;A9;C9;~N:Y:13:A13;F=;A13;C13;~N:Y:17:A17;F=;A17;C17;~N:Y:0:C0;~N:N:0:~L:Y:17:C0;C0;A17;F=;A17;C17;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r19.blank.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>1;A7;N1>1;A8;N1>1;A9;N1>1;A10;N1>1;A11;N1>1;A12;N1>1;A13;N1>1;A14;N1>1;A15;N1>1;A16;N1>1;A17;N1>1;A18;N1>1;A19;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r19.blank.walk', 'C:Y:1:~L:Y:19:C0;A19;F=;A19;C19;~N:Y:0:C0;~N:N:0:~P:Y:19:A19;F=;A19;C19;~P:Y:18:A18;F=;A18;C18;~');
        Observer.Expect('r20.fill.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>1;A7;N1>1;A8;N1>1;A9;N1>1;A10;N1>1;A11;N1>1;A12;N1>1;A13;N1>1;A14;N1>1;A15;N1>1;A16;N1>1;A17;N1>1;A18;N1>1;A19;N1>1;A20;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r20.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~L:Y:20:A20;N1>0;C0;A20;F=;A20;C20;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r20.landO.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>1;A7;N1>1;A8;N1>1;A9;N1>1;A10;N1>1;A11;N1>1;A12;N1>1;A13;N1>1;A14;N1>1;A15;N1>1;A16;N1>1;A17;N1>1;A18;N1>1;A19;N1>1;A20;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r20.landO.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>1;A10;N1>1;A14;N1>1;A18;N1>0;A2;F=;A2;C2;');
        Observer.Expect('r20.landO.walk', 'N:Y:6:A6;F=;A6;C6;~F:Y:2:A2;F=;A2;C2;~N:Y:6:A6;F=;A6;C6;~N:Y:10:A10;F=;A10;C10;~N:Y:14:A14;F=;A14;C14;~N:Y:18:A18;F=;A18;C18;~N:Y:0:C0;~N:N:0:~L:Y:18:C0;C0;A18;F=;A18;C18;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r20.landQ.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>1;A7;N1>1;A8;N1>1;A9;N1>1;A10;N1>1;A11;N1>1;A12;N1>1;A13;N1>1;A14;N1>1;A15;N1>1;A16;N1>1;A17;N1>1;A18;N1>1;A19;N1>1;A20;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r20.landQ.set', 'Y||Quote|1|F-;A1;N1>1;A5;N1>1;A9;N1>1;A13;N1>1;A17;N1>0;A1;F=;A1;C1;');
        Observer.Expect('r20.landQ.walk', 'N:Y:5:A5;F=;A5;C5;~F:Y:1:A1;F=;A1;C1;~N:Y:5:A5;F=;A5;C5;~N:Y:9:A9;F=;A9;C9;~N:Y:13:A13;F=;A13;C13;~N:Y:17:A17;F=;A17;C17;~N:Y:0:C0;~N:N:0:~L:Y:17:C0;C0;A17;F=;A17;C17;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r20.blank.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>1;A7;N1>1;A8;N1>1;A9;N1>1;A10;N1>1;A11;N1>1;A12;N1>1;A13;N1>1;A14;N1>1;A15;N1>1;A16;N1>1;A17;N1>1;A18;N1>1;A19;N1>1;A20;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r20.blank.walk', 'C:Y:1:~L:Y:20:A20;N1>0;C0;A20;F=;A20;C20;~N:Y:0:C0;~N:N:0:~P:Y:20:A20;F=;A20;C20;~P:Y:19:A19;F=;A19;C19;~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_WDfnac_New()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_WDfnac('New', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WDfnac('New', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WDfnac('New', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WDfnac('New', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WDfnac('New', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WDfnac('New', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfnac('New', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WDfnac('New', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r2.landO.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r2.landQ.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r2.blank.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r6.fill.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r6.landO.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r6.landQ.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Expect('r6.blank.err', 'The view mode ''Create'' is not supported by the page ID ''<id>''.');
        Observer.Verify();
    end;

    [Test]
    procedure Route_WDfnac_Trap()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_WDfnac('Trap', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_WDfnac('Trap', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_WDfnac('Trap', 'land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        Run_WDfnac('Trap', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_WDfnac('Trap', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_WDfnac('Trap', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_WDfnac('Trap', 'land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        Run_WDfnac('Trap', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', 'F=><;A1;N1>1;A2;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~L:Y:2:C0;C0;A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r2.landO.open', 'F=><;A1;N1>1;A2;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;A2;N1>0;F=;A2;C2;');
        Observer.Expect('r2.landO.walk', 'N:Y:0:C0;~F:Y:2:A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:C0;C0;A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r2.landQ.open', 'F=><;A1;N1>1;A2;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r2.landQ.set', 'Y||Quote|1|F-;A1;N1>0;F=;A1;C1;');
        Observer.Expect('r2.landQ.walk', 'N:Y:0:C0;~F:Y:1:A1;F=;A1;C1;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:C0;C0;A1;F=;A1;C1;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r2.blank.open', 'F=><;A1;N1>1;A2;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:C0;A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~P:Y:2:A2;F=;A2;C2;~P:Y:1:A1;F=;A1;C1;~');
        Observer.Expect('r6.fill.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~L:Y:6:C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r6.landO.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;A2;F=;A2;C2;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:A6;F=;A6;C6;~F:Y:2:A2;F=;A2;C2;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:C0;C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r6.landQ.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r6.landQ.set', 'Y||Quote|1|F-;A1;N1>1;A5;N1>0;A1;F=;A1;C1;');
        Observer.Expect('r6.landQ.walk', 'N:Y:5:A5;F=;A5;C5;~F:Y:1:A1;F=;A1;C1;~N:Y:5:A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:5:C0;C0;A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r6.blank.open', 'F=><;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~P:Y:6:A6;F=;A6;C6;~P:Y:5:A5;F=;A5;C5;~');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal_WDfnac')]
    procedure Route_WDfnac_Modal()
    begin
        Log.Reset();
        Log.SetRows(2);
        RunM_WDfnac('fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        RunM_WDfnac('land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        RunM_WDfnac('land', 'r2.landQ.', 'Quote', 0);
        Log.SetRows(2);
        RunM_WDfnac('blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        RunM_WDfnac('fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        RunM_WDfnac('land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        RunM_WDfnac('land', 'r6.landQ.', 'Quote', 0);
        Log.SetRows(6);
        RunM_WDfnac('blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', 'F=>;A1;N1>1;A2;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~L:Y:2:C0;C0;A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r2.landO.open', 'F=>;A1;N1>1;A2;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;A2;N1>0;F=;A2;C2;');
        Observer.Expect('r2.landO.walk', 'N:Y:0:C0;~F:Y:2:A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:C0;C0;A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r2.landQ.open', 'F=>;A1;N1>1;A2;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r2.landQ.set', 'Y||Quote|1|F-;A1;N1>0;F=;A1;C1;');
        Observer.Expect('r2.landQ.walk', 'N:Y:0:C0;~F:Y:1:A1;F=;A1;C1;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:1:C0;C0;A1;F=;A1;C1;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r2.blank.open', 'F=>;A1;N1>1;A2;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:C0;A2;F=;A2;C2;~N:Y:0:C0;~N:N:0:~P:Y:2:A2;F=;A2;C2;~P:Y:1:A1;F=;A1;C1;~');
        Observer.Expect('r6.fill.open', 'F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:A2;F=;A2;C2;~N:Y:3:A3;F=;A3;C3;~N:Y:4:A4;F=;A4;C4;~L:Y:6:C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r6.landO.open', 'F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;A2;N1>1;A6;N1>0;A2;F=;A2;C2;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:A6;F=;A6;C6;~F:Y:2:A2;F=;A2;C2;~N:Y:6:A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:C0;C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r6.landQ.open', 'F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r6.landQ.set', 'Y||Quote|1|F-;A1;N1>1;A5;N1>0;A1;F=;A1;C1;');
        Observer.Expect('r6.landQ.walk', 'N:Y:5:A5;F=;A5;C5;~F:Y:1:A1;F=;A1;C1;~N:Y:5:A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:5:C0;C0;A5;F=;A5;C5;~N:Y:0:C0;~N:N:0:~');
        Observer.Expect('r6.blank.open', 'F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:C0;A6;F=;A6;C6;~N:Y:0:C0;~N:N:0:~P:Y:6:A6;F=;A6;C6;~P:Y:5:A5;F=;A5;C5;~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_LT_____Edit()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_LT____('Edit', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_LT____('Edit', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_LT____('Edit', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_LT____('Edit', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', '');
        Observer.Expect('r2.fill.fill', '');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', '');
        Observer.Expect('r2.landO.fill', '');
        Observer.Expect('r2.landO.set', 'Y||Order|2|');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', '');
        Observer.Expect('r2.blank.fill', '');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', '');
        Observer.Expect('r6.fill.fill', '');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', '');
        Observer.Expect('r6.landO.fill', '');
        Observer.Expect('r6.landO.set', 'Y||Order|2|');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', '');
        Observer.Expect('r6.blank.fill', '');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_LT_____View()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_LT____('View', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_LT____('View', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_LT____('View', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_LT____('View', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_LT____('View', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_LT____('View', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', '');
        Observer.Expect('r2.fill.fill', '');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:N:2:~N:N:2:~L:Y:2:~N:N:2:~N:N:2:~');
        Observer.Expect('r2.landO.open', '');
        Observer.Expect('r2.landO.fill', '');
        Observer.Expect('r2.landO.set', 'Y||Order|2|');
        Observer.Expect('r2.landO.walk', 'N:N:2:~F:Y:2:~N:N:2:~N:N:2:~N:N:2:~N:N:2:~N:N:2:~N:N:2:~L:Y:2:~N:N:2:~N:N:2:~');
        Observer.Expect('r2.blank.open', '');
        Observer.Expect('r2.blank.fill', '');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:N:2:~N:N:2:~P:Y:1:~P:N:1:~');
        Observer.Expect('r6.fill.open', '');
        Observer.Expect('r6.fill.fill', '');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('r6.landO.open', '');
        Observer.Expect('r6.landO.fill', '');
        Observer.Expect('r6.landO.set', 'Y||Order|2|');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~L:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('r6.blank.open', '');
        Observer.Expect('r6.blank.fill', '');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:N:6:~N:N:6:~P:Y:5:~P:Y:4:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_LT_____New()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_LT____('New', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_LT____('New', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_LT____('New', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_LT____('New', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_LT____('New', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_LT____('New', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', '');
        Observer.Expect('r2.fill.fill', '');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', '');
        Observer.Expect('r2.landO.fill', '');
        Observer.Expect('r2.landO.set', 'Y||Order|2|');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', '');
        Observer.Expect('r2.blank.fill', '');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', '');
        Observer.Expect('r6.fill.fill', '');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', '');
        Observer.Expect('r6.landO.fill', '');
        Observer.Expect('r6.landO.set', 'Y||Order|2|');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', '');
        Observer.Expect('r6.blank.fill', '');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_LT_____Trap()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_LT____('Trap', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_LT____('Trap', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_LT____('Trap', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_LT____('Trap', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_LT____('Trap', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_LT____('Trap', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', '');
        Observer.Expect('r2.fill.fill', '');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', '');
        Observer.Expect('r2.landO.fill', '');
        Observer.Expect('r2.landO.set', 'Y||Order|2|');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', '');
        Observer.Expect('r2.blank.fill', '');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', '');
        Observer.Expect('r6.fill.fill', '');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', '');
        Observer.Expect('r6.landO.fill', '');
        Observer.Expect('r6.landO.set', 'Y||Order|2|');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', '');
        Observer.Expect('r6.blank.fill', '');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal_LT____')]
    procedure Route_LT_____Modal()
    begin
        Log.Reset();
        Log.SetRows(2);
        RunM_LT____('fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        RunM_LT____('land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        RunM_LT____('blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        RunM_LT____('fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        RunM_LT____('land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        RunM_LT____('blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', '');
        Observer.Expect('r2.fill.fill', '');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', '');
        Observer.Expect('r2.landO.fill', '');
        Observer.Expect('r2.landO.set', 'Y||Order|2|');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', '');
        Observer.Expect('r2.blank.fill', '');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', '');
        Observer.Expect('r6.fill.fill', '');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', '');
        Observer.Expect('r6.landO.fill', '');
        Observer.Expect('r6.landO.set', 'Y||Order|2|');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', '');
        Observer.Expect('r6.blank.fill', '');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_LTf____Edit()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_LTf___('Edit', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_LTf___('Edit', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_LTf___('Edit', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_LTf___('Edit', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', 'F=><;');
        Observer.Expect('r2.fill.fill', 'F=>;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', 'F=><;');
        Observer.Expect('r2.landO.fill', 'F=>;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', 'F=><;');
        Observer.Expect('r2.blank.fill', 'F=>;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', 'F=><;');
        Observer.Expect('r6.fill.fill', 'F=>;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', 'F=><;');
        Observer.Expect('r6.landO.fill', 'F=>;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', 'F=><;');
        Observer.Expect('r6.blank.fill', 'F=>;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_LTf____View()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_LTf___('View', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_LTf___('View', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_LTf___('View', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_LTf___('View', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', 'F=><;');
        Observer.Expect('r2.fill.fill', 'F=><;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:N:2:~N:N:2:~L:Y:2:~N:N:2:~N:N:2:~');
        Observer.Expect('r2.landO.open', 'F=><;');
        Observer.Expect('r2.landO.fill', 'F=><;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r2.landO.walk', 'N:N:2:~F:Y:2:~N:N:2:~N:N:2:~N:N:2:~N:N:2:~N:N:2:~N:N:2:~L:Y:2:~N:N:2:~N:N:2:~');
        Observer.Expect('r2.blank.open', 'F=><;');
        Observer.Expect('r2.blank.fill', 'F=><;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:N:2:~N:N:2:~P:Y:1:~P:N:1:~');
        Observer.Expect('r6.fill.open', 'F=><;');
        Observer.Expect('r6.fill.fill', 'F=><;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('r6.landO.open', 'F=><;');
        Observer.Expect('r6.landO.fill', 'F=><;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~L:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('r6.blank.open', 'F=><;');
        Observer.Expect('r6.blank.fill', 'F=><;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:N:6:~N:N:6:~P:Y:5:~P:Y:4:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_LTf____New()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_LTf___('New', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_LTf___('New', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_LTf___('New', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_LTf___('New', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_LTf___('New', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_LTf___('New', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', '');
        Observer.Expect('r2.fill.fill', 'F=>;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', '');
        Observer.Expect('r2.landO.fill', 'F=>;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', '');
        Observer.Expect('r2.blank.fill', 'F=>;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', '');
        Observer.Expect('r6.fill.fill', 'F=>;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', '');
        Observer.Expect('r6.landO.fill', 'F=>;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', '');
        Observer.Expect('r6.blank.fill', 'F=>;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_LTf____Trap()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_LTf___('Trap', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_LTf___('Trap', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_LTf___('Trap', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_LTf___('Trap', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_LTf___('Trap', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_LTf___('Trap', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', 'F=><;');
        Observer.Expect('r2.fill.fill', 'F=>;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', 'F=><;');
        Observer.Expect('r2.landO.fill', 'F=>;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', 'F=><;');
        Observer.Expect('r2.blank.fill', 'F=>;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', 'F=><;');
        Observer.Expect('r6.fill.fill', 'F=>;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', 'F=><;');
        Observer.Expect('r6.landO.fill', 'F=>;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', 'F=><;');
        Observer.Expect('r6.blank.fill', 'F=>;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal_LTf___')]
    procedure Route_LTf____Modal()
    begin
        Log.Reset();
        Log.SetRows(2);
        RunM_LTf___('fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        RunM_LTf___('land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        RunM_LTf___('blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        RunM_LTf___('fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        RunM_LTf___('land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        RunM_LTf___('blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', 'F=>;F=><;');
        Observer.Expect('r2.fill.fill', 'F=>;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', 'F=>;F=><;');
        Observer.Expect('r2.landO.fill', 'F=>;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', 'F=>;F=><;');
        Observer.Expect('r2.blank.fill', 'F=>;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', 'F=>;F=><;');
        Observer.Expect('r6.fill.fill', 'F=>;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', 'F=>;F=><;');
        Observer.Expect('r6.landO.fill', 'F=>;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', 'F=>;F=><;');
        Observer.Expect('r6.blank.fill', 'F=>;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_LD_____Edit()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_LD____('Edit', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_LD____('Edit', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_LD____('Edit', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_LD____('Edit', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', '');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', '');
        Observer.Expect('r2.landO.set', 'Y||Order|2|');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', '');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', '');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', '');
        Observer.Expect('r6.landO.set', 'Y||Order|2|');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', '');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_LD_____View()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_LD____('View', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_LD____('View', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_LD____('View', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_LD____('View', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_LD____('View', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_LD____('View', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', '');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:N:2:~N:N:2:~L:Y:2:~N:N:2:~N:N:2:~');
        Observer.Expect('r2.landO.open', '');
        Observer.Expect('r2.landO.set', 'Y||Order|2|');
        Observer.Expect('r2.landO.walk', 'N:N:2:~F:Y:2:~N:N:2:~N:N:2:~N:N:2:~N:N:2:~N:N:2:~N:N:2:~L:Y:2:~N:N:2:~N:N:2:~');
        Observer.Expect('r2.blank.open', '');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:N:2:~N:N:2:~P:Y:1:~P:N:1:~');
        Observer.Expect('r6.fill.open', '');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('r6.landO.open', '');
        Observer.Expect('r6.landO.set', 'Y||Order|2|');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~L:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('r6.blank.open', '');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:N:6:~N:N:6:~P:Y:5:~P:Y:4:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_LD_____New()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_LD____('New', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_LD____('New', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_LD____('New', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_LD____('New', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_LD____('New', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_LD____('New', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', '');
        Observer.Expect('r2.fill.walk', 'C:Y:0:~F:N:0:~N:N:0:~N:N:0:~N:N:0:~L:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', '');
        Observer.Expect('r2.landO.set', 'Y||Order|2|');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', '');
        Observer.Expect('r2.blank.walk', 'C:Y:0:~L:N:0:~N:N:0:~N:N:0:~P:N:0:~P:N:0:~');
        Observer.Expect('r6.fill.open', '');
        Observer.Expect('r6.fill.walk', 'C:Y:0:~F:N:0:~N:N:0:~N:N:0:~N:N:0:~L:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', '');
        Observer.Expect('r6.landO.set', 'Y||Order|2|');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', '');
        Observer.Expect('r6.blank.walk', 'C:Y:0:~L:N:0:~N:N:0:~N:N:0:~P:N:0:~P:N:0:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_LD_____Trap()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_LD____('Trap', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_LD____('Trap', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_LD____('Trap', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_LD____('Trap', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_LD____('Trap', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_LD____('Trap', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', '');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', '');
        Observer.Expect('r2.landO.set', 'Y||Order|2|');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', '');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', '');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', '');
        Observer.Expect('r6.landO.set', 'Y||Order|2|');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', '');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal_LD____')]
    procedure Route_LD_____Modal()
    begin
        Log.Reset();
        Log.SetRows(2);
        RunM_LD____('fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        RunM_LD____('land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        RunM_LD____('blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        RunM_LD____('fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        RunM_LD____('land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        RunM_LD____('blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', '');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', '');
        Observer.Expect('r2.landO.set', 'Y||Order|2|');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', '');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', '');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', '');
        Observer.Expect('r6.landO.set', 'Y||Order|2|');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', '');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_LDf____Edit()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_LDf___('Edit', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_LDf___('Edit', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_LDf___('Edit', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_LDf___('Edit', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', 'F=><;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', 'F=><;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', 'F=><;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', 'F=><;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', 'F=><;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', 'F=><;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_LDf____View()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_LDf___('View', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_LDf___('View', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_LDf___('View', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_LDf___('View', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', 'F=><;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:N:2:~N:N:2:~L:Y:2:~N:N:2:~N:N:2:~');
        Observer.Expect('r2.landO.open', 'F=><;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r2.landO.walk', 'N:N:2:~F:Y:2:~N:N:2:~N:N:2:~N:N:2:~N:N:2:~N:N:2:~N:N:2:~L:Y:2:~N:N:2:~N:N:2:~');
        Observer.Expect('r2.blank.open', 'F=><;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:N:2:~N:N:2:~P:Y:1:~P:N:1:~');
        Observer.Expect('r6.fill.open', 'F=><;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('r6.landO.open', 'F=><;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~N:N:6:~L:Y:6:~N:N:6:~N:N:6:~');
        Observer.Expect('r6.blank.open', 'F=><;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:N:6:~N:N:6:~P:Y:5:~P:Y:4:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_LDf____New()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_LDf___('New', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_LDf___('New', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_LDf___('New', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_LDf___('New', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_LDf___('New', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_LDf___('New', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', '');
        Observer.Expect('r2.fill.walk', 'C:Y:0:~F:N:0:~N:N:0:~N:N:0:~N:N:0:~L:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', '');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', '');
        Observer.Expect('r2.blank.walk', 'C:Y:0:~L:N:0:~N:N:0:~N:N:0:~P:N:0:~P:N:0:~');
        Observer.Expect('r6.fill.open', '');
        Observer.Expect('r6.fill.walk', 'C:Y:0:~F:N:0:~N:N:0:~N:N:0:~N:N:0:~L:N:0:~N:N:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', '');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', '');
        Observer.Expect('r6.blank.walk', 'C:Y:0:~L:N:0:~N:N:0:~N:N:0:~P:N:0:~P:N:0:~');
        Observer.Verify();
    end;

    [Test]
    procedure Route_LDf____Trap()
    begin
        Log.Reset();
        Log.SetRows(2);
        Run_LDf___('Trap', 'fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        Run_LDf___('Trap', 'land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        Run_LDf___('Trap', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        Run_LDf___('Trap', 'fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        Run_LDf___('Trap', 'land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        Run_LDf___('Trap', 'blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', 'F=><;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', 'F=><;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', 'F=><;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', 'F=><;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', 'F=><;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', 'F=><;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Modal_LDf___')]
    procedure Route_LDf____Modal()
    begin
        Log.Reset();
        Log.SetRows(2);
        RunM_LDf___('fill', 'r2.fill.', '', 0);
        Log.SetRows(2);
        RunM_LDf___('land', 'r2.landO.', 'Order', 0);
        Log.SetRows(2);
        RunM_LDf___('blank', 'r2.blank.', '', 0);
        Log.SetRows(6);
        RunM_LDf___('fill', 'r6.fill.', '', 0);
        Log.SetRows(6);
        RunM_LDf___('land', 'r6.landO.', 'Order', 0);
        Log.SetRows(6);
        RunM_LDf___('blank', 'r6.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r2.fill.open', 'F=>;');
        Observer.Expect('r2.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.landO.open', 'F=>;');
        Observer.Expect('r2.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r2.landO.walk', 'N:Y:0:~F:Y:2:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:2:~N:Y:0:~N:N:0:~');
        Observer.Expect('r2.blank.open', 'F=>;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r6.fill.open', 'F=>;');
        Observer.Expect('r6.fill.walk', 'C:Y:1:~F:Y:1:~N:Y:2:~N:Y:3:~N:Y:4:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.landO.open', 'F=>;');
        Observer.Expect('r6.landO.set', 'Y||Order|2|F-;');
        Observer.Expect('r6.landO.walk', 'N:Y:6:~F:Y:2:~N:Y:6:~N:Y:0:~N:N:0:~N:N:0:~N:N:0:~N:N:0:~L:Y:6:~N:Y:0:~N:N:0:~');
        Observer.Expect('r6.blank.open', 'F=>;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Verify();
    end;

    [Test]
    procedure NextOnly_WD_n___Edit()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WD_n__('Edit', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WD_n__('Edit', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(3);
        Run_WD_n__('Edit', 'blank', 'r3.blank.', '', 0);
        Log.SetRows(6);
        Run_WD_n__('Edit', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WD_n__('Edit', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WD_n__('Edit', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r1.blank.open', 'N1>0;N-1>0;');
        Observer.Expect('r1.blank.walk', 'C:Y:1:~L:Y:1:~N:Y:0:~N:N:0:~P:Y:1:~P:N:1:~');
        Observer.Expect('r2.blank.open', 'N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r3.blank.open', 'N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r3.blank.walk', 'C:Y:1:~L:Y:3:~N:Y:0:~N:N:0:~P:Y:3:~P:Y:2:~');
        Observer.Expect('r6.blank.open', 'N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Expect('r19.blank.open', 'N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r19.blank.walk', 'C:Y:1:~L:Y:19:~N:Y:0:~N:N:0:~P:Y:19:~P:Y:18:~');
        Observer.Expect('r20.blank.open', 'N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N-1>0;');
        Observer.Expect('r20.blank.walk', 'C:Y:1:~L:Y:20:~N:Y:0:~N:N:0:~P:Y:20:~P:Y:19:~');
        Observer.Verify();
    end;

    [Test]
    procedure NextOnly_WD_n___View()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WD_n__('View', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WD_n__('View', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(3);
        Run_WD_n__('View', 'blank', 'r3.blank.', '', 0);
        Log.SetRows(6);
        Run_WD_n__('View', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WD_n__('View', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WD_n__('View', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r1.blank.open', 'N1>0;N-1>0;');
        Observer.Expect('r1.blank.walk', 'C:Y:1:~L:Y:1:~N:Y:0:~N:N:0:~P:Y:1:~P:N:1:~');
        Observer.Expect('r2.blank.open', 'N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r3.blank.open', 'N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r3.blank.walk', 'C:Y:1:~L:Y:3:~N:Y:0:~N:N:0:~P:Y:3:~P:Y:2:~');
        Observer.Expect('r6.blank.open', 'N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Expect('r19.blank.open', 'N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r19.blank.walk', 'C:Y:1:~L:Y:19:~N:Y:0:~N:N:0:~P:Y:19:~P:Y:18:~');
        Observer.Expect('r20.blank.open', 'N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N-1>0;');
        Observer.Expect('r20.blank.walk', 'C:Y:1:~L:Y:20:~N:Y:0:~N:N:0:~P:Y:20:~P:Y:19:~');
        Observer.Verify();
    end;

    [Test]
    procedure NextOnly_WT_n___Edit()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WT_n__('Edit', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WT_n__('Edit', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(3);
        Run_WT_n__('Edit', 'blank', 'r3.blank.', '', 0);
        Log.SetRows(6);
        Run_WT_n__('Edit', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WT_n__('Edit', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WT_n__('Edit', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r1.blank.open', '');
        Observer.Expect('r1.blank.fill', 'N1>0;N-1>0;');
        Observer.Expect('r1.blank.walk', 'C:Y:1:~L:Y:1:~N:Y:0:~N:N:0:~P:Y:1:~P:N:1:~');
        Observer.Expect('r2.blank.open', '');
        Observer.Expect('r2.blank.fill', 'N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r3.blank.open', '');
        Observer.Expect('r3.blank.fill', 'N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r3.blank.walk', 'C:Y:1:~L:Y:3:~N:Y:0:~N:N:0:~P:Y:3:~P:Y:2:~');
        Observer.Expect('r6.blank.open', '');
        Observer.Expect('r6.blank.fill', 'N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Expect('r19.blank.open', '');
        Observer.Expect('r19.blank.fill', 'N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r19.blank.walk', 'C:Y:1:~L:Y:19:~N:Y:0:~N:N:0:~P:Y:19:~P:Y:18:~');
        Observer.Expect('r20.blank.open', '');
        Observer.Expect('r20.blank.fill', 'N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N-1>0;');
        Observer.Expect('r20.blank.walk', 'C:Y:1:~L:Y:20:~N:Y:0:~N:N:0:~P:Y:20:~P:Y:19:~');
        Observer.Verify();
    end;

    [Test]
    procedure NextOnly_WT_n___View()
    begin
        Log.Reset();
        Log.SetRows(1);
        Run_WT_n__('View', 'blank', 'r1.blank.', '', 0);
        Log.SetRows(2);
        Run_WT_n__('View', 'blank', 'r2.blank.', '', 0);
        Log.SetRows(3);
        Run_WT_n__('View', 'blank', 'r3.blank.', '', 0);
        Log.SetRows(6);
        Run_WT_n__('View', 'blank', 'r6.blank.', '', 0);
        Log.SetRows(19);
        Run_WT_n__('View', 'blank', 'r19.blank.', '', 0);
        Log.SetRows(20);
        Run_WT_n__('View', 'blank', 'r20.blank.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('r1.blank.open', '');
        Observer.Expect('r1.blank.fill', 'N1>0;N-1>0;');
        Observer.Expect('r1.blank.walk', 'C:Y:1:~L:Y:1:~N:Y:0:~N:N:0:~P:Y:1:~P:N:1:~');
        Observer.Expect('r2.blank.open', '');
        Observer.Expect('r2.blank.fill', 'N1>1;N1>0;N-1>0;');
        Observer.Expect('r2.blank.walk', 'C:Y:1:~L:Y:2:~N:Y:0:~N:N:0:~P:Y:2:~P:Y:1:~');
        Observer.Expect('r3.blank.open', '');
        Observer.Expect('r3.blank.fill', 'N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r3.blank.walk', 'C:Y:1:~L:Y:3:~N:Y:0:~N:N:0:~P:Y:3:~P:Y:2:~');
        Observer.Expect('r6.blank.open', '');
        Observer.Expect('r6.blank.fill', 'N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r6.blank.walk', 'C:Y:1:~L:Y:6:~N:Y:0:~N:N:0:~P:Y:6:~P:Y:5:~');
        Observer.Expect('r19.blank.open', '');
        Observer.Expect('r19.blank.fill', 'N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>0;N-1>0;');
        Observer.Expect('r19.blank.walk', 'C:Y:1:~L:Y:19:~N:Y:0:~N:N:0:~P:Y:19:~P:Y:18:~');
        Observer.Expect('r20.blank.open', '');
        Observer.Expect('r20.blank.fill', 'N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N1>1;N-1>0;');
        Observer.Expect('r20.blank.walk', 'C:Y:1:~L:Y:20:~N:Y:0:~N:N:0:~P:Y:20:~P:Y:19:~');
        Observer.Verify();
    end;

    [Test]
    procedure Update_WTfnacu()
    begin
        Log.Reset();
        Log.SetRows(6);
        Log.SetUpd(0, 0);
        Run_WTfnacu('Edit', 'upd', 'm0b0.', '', 0);
        Log.SetRows(6);
        Log.SetUpd(1, 1);
        Run_WTfnacu('Edit', 'upd', 'm1b1.', '', 0);
        Log.SetRows(6);
        Log.SetUpd(1, 3);
        Run_WTfnacu('Edit', 'upd', 'm1b3.', '', 0);
        Log.SetRows(6);
        Log.SetUpd(2, 1);
        Run_WTfnacu('Edit', 'upd', 'm2b1.', '', 0);
        Log.SetRows(6);
        Log.SetUpd(2, 3);
        Run_WTfnacu('Edit', 'upd', 'm2b3.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('m0b0.open', 'F=><;C0;C0;');
        Observer.Expect('m0b0.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;');
        Observer.Expect('m0b0.walk', 'C:Y:1/R1:~F:Y:1/R1:~N:Y:2/R2:A2;F=;A2;C2;~N:Y:3/R3:A3;F=;A3;C3;~N:Y:4/R4:A4;F=;A4;C4;~N:Y:5/R5:A5;F=;A5;C5;~N:Y:6/R6:A6;F=;A6;C6;~N:Y:0/:C0;~');
        Observer.Expect('m1b1.open', 'F=><;C0;C0;');
        Observer.Expect('m1b1.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;U1;');
        Observer.Expect('m1b1.walk', 'C:Y:1/R1:~F:Y:1/R1:~N:Y:2/R2:A2;F=;A2;C2;~N:Y:3/R3:A3;F=;A3;C3;~N:Y:4/R4:A4;F=;A4;C4;~N:Y:5/R5:A5;F=;A5;C5;~N:Y:6/R6:A6;F=;A6;C6;~N:Y:0/:C0;~');
        Observer.Expect('m1b3.open', 'F=><;C0;C0;');
        Observer.Expect('m1b3.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;U1;');
        Observer.Expect('m1b3.walk', 'C:Y:1/R1:~F:Y:1/R1:~N:Y:2/R2:A2;F=;A2;C2;~N:Y:3/R3:A3;F=;A3;C3;~N:Y:4/R4:A4;F=;A4;C4;~N:Y:5/R5:A5;F=;A5;C5;~N:Y:6/R6:A6;F=;A6;C6;~N:Y:0/:C0;~');
        Observer.Expect('m2b1.open', 'F=><;C0;C0;');
        Observer.Expect('m2b1.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;U1;');
        Observer.Expect('m2b1.walk', 'C:Y:1/U1:~F:Y:1/U1:~N:Y:2/R2:A2;F=;A2;C2;~N:Y:3/R3:A3;F=;A3;C3;~N:Y:4/R4:A4;F=;A4;C4;~N:Y:5/R5:A5;F=;A5;C5;~N:Y:6/R6:A6;F=;A6;C6;~N:Y:0/:C0;~');
        Observer.Expect('m2b3.open', 'F=><;C0;C0;');
        Observer.Expect('m2b3.fill', 'A1;F=>;A1;N1>1;A2;N1>1;A3;N1>1;A4;N1>1;A5;N1>1;A6;N1>0;A1;N-1>0;F=;A1;C1;U1;');
        Observer.Expect('m2b3.walk', 'C:Y:1/U1:~F:Y:1/U1:~N:Y:2/R2:A2;F=;A2;C2;~N:Y:3/R3:A3;F=;A3;C3;~N:Y:4/R4:A4;F=;A4;C4;~N:Y:5/R5:A5;F=;A5;C5;~N:Y:6/R6:A6;F=;A6;C6;~N:Y:0/:C0;~');
        Observer.Verify();
    end;

    [Test]
    procedure Update_WT__acu()
    begin
        Log.Reset();
        Log.SetRows(6);
        Log.SetUpd(0, 0);
        Run_WT__acu('Edit', 'upd', 'm0b0.', '', 0);
        Log.SetRows(6);
        Log.SetUpd(1, 1);
        Run_WT__acu('Edit', 'upd', 'm1b1.', '', 0);
        Log.SetRows(6);
        Log.SetUpd(1, 3);
        Run_WT__acu('Edit', 'upd', 'm1b3.', '', 0);
        Log.SetRows(6);
        Log.SetUpd(2, 1);
        Run_WT__acu('Edit', 'upd', 'm2b1.', '', 0);
        Log.SetRows(6);
        Log.SetUpd(2, 3);
        Run_WT__acu('Edit', 'upd', 'm2b3.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('m0b0.open', 'C0;C0;');
        Observer.Expect('m0b0.fill', 'A1;A1;A2;A3;A4;A5;A6;A1;A1;C1;');
        Observer.Expect('m0b0.walk', 'C:Y:1/R1:~F:Y:1/R1:~N:Y:2/R2:A2;A2;C2;~N:Y:3/R3:A3;A3;C3;~N:Y:4/R4:A4;A4;C4;~N:Y:5/R5:A5;A5;C5;~N:Y:6/R6:A6;A6;C6;~N:Y:0/:C0;~');
        Observer.Expect('m1b1.open', 'C0;C0;');
        Observer.Expect('m1b1.fill', 'A1;A1;A2;A3;A4;A5;A6;A1;A1;C1;U1;');
        Observer.Expect('m1b1.walk', 'C:Y:1/R1:~F:Y:1/R1:~N:Y:2/R2:A2;A2;C2;~N:Y:3/R3:A3;A3;C3;~N:Y:4/R4:A4;A4;C4;~N:Y:5/R5:A5;A5;C5;~N:Y:6/R6:A6;A6;C6;~N:Y:0/:C0;~');
        Observer.Expect('m1b3.open', 'C0;C0;');
        Observer.Expect('m1b3.fill', 'A1;A1;A2;A3;A4;A5;A6;A1;A1;C1;U1;');
        Observer.Expect('m1b3.walk', 'C:Y:1/R1:~F:Y:1/R1:~N:Y:2/R2:A2;A2;C2;~N:Y:3/R3:A3;A3;C3;~N:Y:4/R4:A4;A4;C4;~N:Y:5/R5:A5;A5;C5;~N:Y:6/R6:A6;A6;C6;~N:Y:0/:C0;~');
        Observer.Expect('m2b1.open', 'C0;C0;');
        Observer.Expect('m2b1.fill', 'A1;A1;A2;A3;A4;A5;A6;A1;A1;C1;U1;');
        Observer.Expect('m2b1.walk', 'C:Y:1/U1:~F:Y:1/U1:~N:Y:2/R2:A2;A2;C2;~N:Y:3/R3:A3;A3;C3;~N:Y:4/R4:A4;A4;C4;~N:Y:5/R5:A5;A5;C5;~N:Y:6/R6:A6;A6;C6;~N:Y:0/:C0;~');
        Observer.Expect('m2b3.open', 'C0;C0;');
        Observer.Expect('m2b3.fill', 'A1;A1;A2;A3;A4;A5;A6;A1;A1;C1;U1;');
        Observer.Expect('m2b3.walk', 'C:Y:1/U1:~F:Y:1/U1:~N:Y:2/R2:A2;A2;C2;~N:Y:3/R3:A3;A3;C3;~N:Y:4/R4:A4;A4;C4;~N:Y:5/R5:A5;A5;C5;~N:Y:6/R6:A6;A6;C6;~N:Y:0/:C0;~');
        Observer.Verify();
    end;

    [Test]
    procedure Update_WT___cu()
    begin
        Log.Reset();
        Log.SetRows(6);
        Log.SetUpd(0, 0);
        Run_WT___cu('Edit', 'upd', 'm0b0.', '', 0);
        Log.SetRows(6);
        Log.SetUpd(1, 1);
        Run_WT___cu('Edit', 'upd', 'm1b1.', '', 0);
        Log.SetRows(6);
        Log.SetUpd(1, 3);
        Run_WT___cu('Edit', 'upd', 'm1b3.', '', 0);
        Log.SetRows(6);
        Log.SetUpd(2, 1);
        Run_WT___cu('Edit', 'upd', 'm2b1.', '', 0);
        Log.SetRows(6);
        Log.SetUpd(2, 3);
        Run_WT___cu('Edit', 'upd', 'm2b3.', '', 0);
        Log.Flush(Observer);
        Observer.Expect('m0b0.open', 'C0;C0;');
        Observer.Expect('m0b0.fill', 'C1;');
        Observer.Expect('m0b0.walk', 'C:Y:1/R1:~F:Y:1/R1:~N:Y:2/R2:C2;~N:Y:3/R3:C3;~N:Y:4/R4:C4;~N:Y:5/R5:C5;~N:Y:6/R6:C6;~N:Y:0/:C0;~');
        Observer.Expect('m1b1.open', 'C0;C0;');
        Observer.Expect('m1b1.fill', 'C1;U1;');
        Observer.Expect('m1b1.walk', 'C:Y:1/R1:~F:Y:1/R1:~N:Y:2/R2:C2;~N:Y:3/R3:C3;~N:Y:4/R4:C4;~N:Y:5/R5:C5;~N:Y:6/R6:C6;~N:Y:0/:C0;~');
        Observer.Expect('m1b3.open', 'C0;C0;');
        Observer.Expect('m1b3.fill', 'C1;U1;');
        Observer.Expect('m1b3.walk', 'C:Y:1/R1:~F:Y:1/R1:~N:Y:2/R2:C2;~N:Y:3/R3:C3;~N:Y:4/R4:C4;~N:Y:5/R5:C5;~N:Y:6/R6:C6;~N:Y:0/:C0;~');
        Observer.Expect('m2b1.open', 'C0;C0;');
        Observer.Expect('m2b1.fill', 'C1;U1;');
        Observer.Expect('m2b1.walk', 'C:Y:1/U1:~F:Y:1/U1:~N:Y:2/R2:C2;~N:Y:3/R3:C3;~N:Y:4/R4:C4;~N:Y:5/R5:C5;~N:Y:6/R6:C6;~N:Y:0/:C0;~');
        Observer.Expect('m2b3.open', 'C0;C0;');
        Observer.Expect('m2b3.fill', 'C1;U1;');
        Observer.Expect('m2b3.walk', 'C:Y:1/U1:~F:Y:1/U1:~N:Y:2/R2:C2;~N:Y:3/R3:C3;~N:Y:4/R4:C4;~N:Y:5/R5:C5;~N:Y:6/R6:C6;~N:Y:0/:C0;~');
        Observer.Verify();
    end;

}
