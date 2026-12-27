// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); LT RZ Line / Log Mgt / Update pages (RzFixtures.al, writer RZ)
// Probe: a field's OnValidate sets a filter on Rec that leaves the row the page stands on, then calls CurrPage.Update(false) or Update(true).
//   Which row the page stands on afterwards, which rows it lists, and the triggers on the way. Pages: a Worksheet with the filter field in a
//   header group, without OnFindRecord/OnNextRecord (the shape of al-runner issue 5824) and with them; a List whose filter field is a
//   repeater field. Data: A G1, B G2, C G1, D G2, E G1, F G2. The same move after an ACTION is pinned in pages/lt-ai-list-order/AiListOrderTests.al.
// Result (BC 27.5, 28.5, 29.0 alike; corpus CI runs 40176621199, 40176636772, 40176653266): when the filter leaves the current row, the page stands on the next row of the filtered set after
//   the old key, or on the previous one when none follows (B/G1 -> C, D/G1 -> E, A/G2 -> B, F/G1 -> E), the same with Update(true), on the
//   Worksheet with and without OnFindRecord/OnNextRecord and on the List. With OnFindRecord the page asks Find('=>') first and Find('=><')
//   when that finds nothing. A filter with no rows leaves a blank row; removing the filter again opens on the first row.
// Writer SF (al-runner issues 5914 and 5888; CI legs 27.5, 28.5, 29.0 alike): after that refresh every move reads the row it lands on as
//   it does without a refresh: twice before OnAfterGetCurrRecord in the primary key (Next `R:C;R:C;C:C`), three times in the key
//   ByGroupName that OnOpenPage set with SetCurrentKey (SfRefreshKeyFixtures.al); GoToRecord steps through the rows of the view from the
//   current row. In the other key the refresh itself reads the row it starts from once more (`R:3;R:3;R:1;R:3;R:3;R:3;C:3`).
// Writer RZG (al-runner issue 6924, base page 7002 "Sales Prices"): page 88915 "LT RZ Update List Curr" is a List with a header group,
//   DelayedInsert and ONLY OnAfterGetCurrRecord. The header field runs CurrPage.SaveRecord() and CurrPage.Update(false) and sets the
//   "Group Code" filter before the Update or after it in the same trigger, in filter group 0 or 2 (RZG_<open>_<G0|G2><Before|After>_*).
//   Matrix: 4 filter modes x (current row B drops out with a row after it, F drops out as the last row, C stays), plus G2After with the
//   first row A dropping out and with an empty view, and G2After under OpenView. Each cell logs the field trigger steps and every
//   OnAfterGetCurrRecord call with its key, the row the page stands on, then First() and a key read, and the rows of the view.
//   Not measured: SaveValues = true (page 7002 has it; it carries the header globals from one test to the next), OnOpenPage filters,
//   a field trigger without CurrPage.SaveRecord() before the Update, and the After modes on a page with both row triggers
//   (OnAfterGetRecord as well as OnAfterGetCurrRecord).
//   Measured (corpus CI run 47554123844, BC 27.5, 28.5, 29.0 alike): the page settles after the trigger on the filters at its end, on the
//   next row else the previous one, with one OnAfterGetCurrRecord, in all four filter modes; under OpenEdit the rows of the view end with
//   the empty new line (`A,C,E,,`), under OpenView they do not. RZG_Edit_G2After_A_G2_DropsRow: First() on the row the page already
//   stands on logs no OnAfterGetCurrRecord (`Yes|B|`). RZG_Edit_G2After_B_G9_EmptyView: the empty view logs OnAfterGetCurrRecord twice with
//   no key (`C:;C:`) and lists no new line (corpus CI run 47559740374, BC 27.5, 28.5, 29.0 alike).
// Writer RZG follow-up (review of corpus PR 1990): RZG_View_G2After_F_G1_DropsRow, RZG_View_G2After_A_G2_DropsRow and
//   RZG_View_G2After_B_G9_EmptyView repeat the last row, first row and empty view moves under OpenView (no new line).
//   RZG_Edit_<mode>_B_G1_Group0Filter turn on the log mode 88915 (LT RZ Log Mgt.SetMode), so page 88915 adds the token
//   `A:g0 <filter>` after A:done: Rec.GetFilter("Group Code") read in filter group 0, which shows which group holds the filter.
//   Measured on BC 27.5, 28.5 and 29.0 (identical values): the OpenView moves drop the row as the OpenEdit cells do; the empty view
//   (G9) logs no C: token, so under OpenView OnAfterGetCurrRecord does not run when the Update leaves no row (the OpenEdit cell
//   logs C:;C:); A:g0 shows G1 in the G0 modes and is empty in the G2 modes (the filter lives in filter group 2 there).
// Writer RZG OpenView G0Before (review of corpus PR 2035): RZG_View_G0Before_* repeat the OpenView moves (current row B or F
//   drops out, first row A drops out, empty view G9) with the filter set in filter group 0 BEFORE CurrPage.Update(false),
//   the mode the merged OpenView cells did not cover (they use G2After).
//   Measured on BC 27.5, 28.5 and 29.0.
// Writer RTU (al-runner issue 6924, a partner suite): a Worksheet whose source table is temporary and whose rows the caller hands
//   over with Rec.Copy(Source, true) before LookupMode(true) and RunModal; a header field's OnValidate sets a filter on Rec that
//   leaves the row the page stands on and calls CurrPage.Update(false), then an action reads the rows of the view through
//   Copy(Rec, true) and FindSet, then OK. The page declares only OnAfterGetRecord (no OnAfterGetCurrRecord, no
//   OnFindRecord/OnNextRecord). Cells RTU_<page>_<start>_<filter>[_Save], 18 in all:
//   - page: TempGetRec (page 88916, the partner shape), TempBoth (88917, the same with OnAfterGetCurrRecord as well), DbGetRec
//     (88918, the table LT RZ Line itself, opened with OpenEdit, only OnAfterGetRecord);
//   - move: B to G1 (rows after it), F to G1 (last row), A to G2 (first row), C to G1 (kept, control), B to G9 (no row left),
//     B to G1 with Update(true).
//   Each cell observes the row the page opens on and the log of the open, the filter step (as the RZ cells), the row shown after it,
//   the rows the action reads (S:<rows>), Next() and the rows of the view, and for the temporary pages the action RunModal returns
//   and the log after it. Log: R:<key> OnAfterGetRecord, C:<key> OnAfterGetCurrRecord, A:filter/done <key> the field trigger.
//   Already pinned: the plain Worksheet over the table with both row triggers (RZ_PlainWs_*), page 88915 with only
//   OnAfterGetCurrRecord (RZG_*), a temporary Worksheet filled before Run with an edit from its first row (PNLORLog.Codeunit.al
//   TempWs_*). Not pinned: the cells above.
//   Result: measured on BC 27.5, 28.5 and 29.0, all alike (18 cells asserted): when the header filter leaves the row the page
//   stands on, CurrPage.Update moves it to the next row of the new view (B to C, A to B with G2), or to the previous row when the
//   left row was the last one (F to E); a kept row stays (C). The same on both temporary pages (with or without
//   OnAfterGetCurrRecord) and on the table page, for Update(false) and Update(true). The page never stops: the action reads the
//   filtered rows, Next walks them, OK returns LookupOK. A filter that leaves no row gives an empty view on the table page; on
//   the temporary lookup pages the OK action is then not found (cells RTU_Temp*_B_G9 assert that error, code TestActionNotFound).
//   Not measured: OnFindRecord/OnNextRecord on the temporary page, a filter in filter group 2, SaveValues, a part.
// Object ids 88920 (writer RZ), page 88915 (writer RZG), pages 88916 to 88918 (writer RTU).
// BC versions: 27, 28, 29

codeunit 88920 "LT RZ Update From Validate"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        // Global so the helpers can record; every test starts with Discard (a failed test leaves no pairs behind).
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT RZ Log Mgt";

    // The four rows of issue 5824 on the plain Worksheet.
    [Test]
    procedure RZ_PlainWs_B_G1()
    begin
        PlainWs('B', 'G1', false);
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:filter B;A:done B;R:C;R:E;R:C;R:A;R:C;R:C;C:C');
        Observer.Expect('current', 'C');
        Observer.Expect('next', 'Yes|E');
        Observer.Expect('rows', 'A,C,E,');
        Observer.Verify();
    end;

    [Test]
    procedure RZ_PlainWs_D_G1()
    begin
        PlainWs('D', 'G1', false);
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:filter D;A:done D;R:E;R:C;R:A;R:E;R:E;C:E');
        Observer.Expect('current', 'E');
        Observer.Expect('next', 'No|E');
        Observer.Expect('rows', 'A,C,E,');
        Observer.Verify();
    end;

    [Test]
    procedure RZ_PlainWs_A_G2()
    begin
        PlainWs('A', 'G2', false);
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:filter A;A:done A;R:B;R:D;R:F;R:B;R:B;C:B');
        Observer.Expect('current', 'B');
        Observer.Expect('next', 'Yes|D');
        Observer.Expect('rows', 'B,D,F,');
        Observer.Verify();
    end;

    [Test]
    procedure RZ_PlainWs_F_G1()
    begin
        PlainWs('F', 'G1', false);
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:filter F;A:done F;R:E;R:C;R:A;R:E;R:E;C:E');
        Observer.Expect('current', 'E');
        Observer.Expect('next', 'No|E');
        Observer.Expect('rows', 'A,C,E,');
        Observer.Verify();
    end;

    // The filter keeps the current row.
    [Test]
    procedure RZ_PlainWs_C_G1_Keeps()
    begin
        PlainWs('C', 'G1', false);
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:filter C;A:done C;R:C;R:E;R:C;R:A;R:C;R:C;C:C');
        Observer.Expect('current', 'C');
        Observer.Expect('next', 'Yes|E');
        Observer.Expect('rows', 'A,C,E,');
        Observer.Verify();
    end;

    // The filter leaves no row at all.
    [Test]
    procedure RZ_PlainWs_B_Empty()
    begin
        PlainWs('B', 'G9', false);
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:filter B;A:done B;C:');
        Observer.Expect('current', '');
        Observer.Expect('next', 'No|');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    // Update(true) instead of Update(false).
    [Test]
    procedure RZ_PlainWs_B_G1_Save()
    begin
        PlainWs('B', 'G1', true);
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:filter B;A:done B;R:C;R:E;R:C;R:A;R:C;R:C;C:C');
        Observer.Expect('current', 'C');
        Observer.Expect('next', 'Yes|E');
        Observer.Expect('rows', 'A,C,E,');
        Observer.Verify();
    end;

    [Test]
    procedure RZ_PlainWs_F_G1_Save()
    begin
        PlainWs('F', 'G1', true);
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:filter F;A:done F;R:E;R:C;R:A;R:E;R:E;C:E');
        Observer.Expect('current', 'E');
        Observer.Expect('next', 'No|E');
        Observer.Expect('rows', 'A,C,E,');
        Observer.Verify();
    end;

    // The filter set and then removed again: which row the page stands on after each step.
    [Test]
    procedure RZ_PlainWs_B_G1_ThenCleared()
    var
        Ws: TestPage "LT RZ Update Ws Plain";
    begin
        Observer.Discard();
        Log.SeedLines();
        Ws.OpenEdit();
        Ws.GoToKey('B');
        Ws.GroupFilter.SetValue('G1');
        Observer.Observe('current after G1', Ws."No.".Value());
        Log.Clear();
        Ws.GroupFilter.SetValue('');
        Observer.Observe('clear log', Log.Take());
        Observer.Observe('current after clear', Ws."No.".Value());
        Observer.Observe('rows', PlainWsRows(Ws));
        Ws.Close();
        Observer.Expect('current after G1', 'C');
        Observer.Expect('clear log', 'A:filter C;A:done C;R:C;R:D;R:E;R:F;R:C;R:B;R:A;R:C;R:C;C:C');
        Observer.Expect('current after clear', 'C');
        Observer.Expect('rows', 'A,B,C,D,E,F,');
        Observer.Verify();
    end;

    [Test]
    procedure RZ_PlainWs_B_Empty_ThenCleared()
    var
        Ws: TestPage "LT RZ Update Ws Plain";
    begin
        Observer.Discard();
        Log.SeedLines();
        Ws.OpenEdit();
        Ws.GoToKey('B');
        Ws.GroupFilter.SetValue('G9');
        Observer.Observe('current after G9', Ws."No.".Value());
        Log.Clear();
        Ws.GroupFilter.SetValue('');
        Observer.Observe('clear log', Log.Take());
        Observer.Observe('current after clear', Ws."No.".Value());
        Observer.Observe('rows', PlainWsRows(Ws));
        Ws.Close();
        Observer.Expect('current after G9', '');
        Observer.Expect('clear log', 'A:filter ;A:done ;R:A;R:B;R:C;R:D;R:E;R:F;R:A;R:A;C:A');
        Observer.Expect('current after clear', 'A');
        Observer.Expect('rows', 'A,B,C,D,E,F,');
        Observer.Verify();
    end;

    // The Worksheet with OnFindRecord and OnNextRecord.
    [Test]
    procedure RZ_LoggedWs_B_G1()
    begin
        LoggedWs('B', 'G1', false);
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:filter B;A:done B;F:=>=Yes;R:C;N:1=1;R:E;N:1=0;R:C;N:-1=-1;R:A;N:-1=0;R:C;F:==Yes;R:C;C:C');
        Observer.Expect('current', 'C');
        Observer.Expect('rows', 'A,C,E,');
        Observer.Verify();
    end;

    [Test]
    procedure RZ_LoggedWs_F_G1()
    begin
        LoggedWs('F', 'G1', false);
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:filter F;A:done F;F:=>=No;F:=><=Yes;R:E;N:1=0;N:-1=-1;R:C;N:-1=-1;R:A;N:-1=0;R:E;F:==Yes;R:E;C:E');
        Observer.Expect('current', 'E');
        Observer.Expect('rows', 'A,C,E,');
        Observer.Verify();
    end;

    [Test]
    procedure RZ_LoggedWs_A_G2()
    begin
        LoggedWs('A', 'G2', false);
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:filter A;A:done A;F:=>=Yes;R:B;N:1=1;R:D;N:1=1;R:F;N:1=0;R:B;N:-1=0;F:==Yes;R:B;C:B');
        Observer.Expect('current', 'B');
        Observer.Expect('rows', 'B,D,F,');
        Observer.Verify();
    end;

    [Test]
    procedure RZ_LoggedWs_B_G1_Save()
    begin
        LoggedWs('B', 'G1', true);
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:filter B;A:done B;F:=>=Yes;R:C;N:1=1;R:E;N:1=0;R:C;N:-1=-1;R:A;N:-1=0;R:C;F:==Yes;R:C;C:C');
        Observer.Expect('current', 'C');
        Observer.Expect('rows', 'A,C,E,');
        Observer.Verify();
    end;

    // The List, filter field in the repeater.
    [Test]
    procedure RZ_PlainList_B_G1()
    begin
        PlainList('B', 'G1');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:filter B;A:done B;R:C;R:E;R:C;R:A;R:C;R:C;C:C');
        Observer.Expect('current', 'C');
        Observer.Expect('rows', 'A,C,E,');
        Observer.Verify();
    end;

    [Test]
    procedure RZ_PlainList_F_G1()
    begin
        PlainList('F', 'G1');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:filter F;A:done F;R:E;R:C;R:A;R:E;R:E;C:E');
        Observer.Expect('current', 'E');
        Observer.Expect('rows', 'A,C,E,');
        Observer.Verify();
    end;

    [Test]
    procedure RZ_PlainList_A_G2()
    begin
        PlainList('A', 'G2');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:filter A;A:done A;R:B;R:D;R:F;R:B;R:B;C:B');
        Observer.Expect('current', 'B');
        Observer.Expect('rows', 'B,D,F,');
        Observer.Verify();
    end;

    local procedure PlainWs(StartNo: Code[20]; GroupCode: Code[20]; SaveRecord: Boolean)
    var
        Ws: TestPage "LT RZ Update Ws Plain";
    begin
        Observer.Discard();
        Log.SeedLines();
        Log.Clear();
        Ws.OpenEdit();
        Observer.Observe('goto', Format(Ws.GoToKey(StartNo)));
        Log.Clear();
        if SaveRecord then
            Ws.GroupFilterSave.SetValue(GroupCode)
        else
            Ws.GroupFilter.SetValue(GroupCode);
        Observer.Observe('validate log', Log.Take());
        Observer.Observe('current', Ws."No.".Value());
        Observer.Observe('next', Format(Ws.Next()) + '|' + Ws."No.".Value());
        Observer.Observe('rows', PlainWsRows(Ws));
        Ws.Close();
    end;

    local procedure LoggedWs(StartNo: Code[20]; GroupCode: Code[20]; SaveRecord: Boolean)
    var
        Ws: TestPage "LT RZ Update Ws";
    begin
        Observer.Discard();
        Log.SeedLines();
        Log.Clear();
        Ws.OpenEdit();
        Observer.Observe('goto', Format(Ws.GoToKey(StartNo)));
        Log.Clear();
        if SaveRecord then
            Ws.GroupFilterSave.SetValue(GroupCode)
        else
            Ws.GroupFilter.SetValue(GroupCode);
        Observer.Observe('validate log', Log.Take());
        Observer.Observe('current', Ws."No.".Value());
        Observer.Observe('rows', LoggedWsRows(Ws));
        Ws.Close();
    end;

    local procedure PlainList(StartNo: Code[20]; GroupCode: Code[20])
    var
        Lst: TestPage "LT RZ Update List Plain";
        Result: Text;
    begin
        Observer.Discard();
        Log.SeedLines();
        Log.Clear();
        Lst.OpenEdit();
        Observer.Observe('goto', Format(Lst.GoToKey(StartNo)));
        Log.Clear();
        Lst.GroupFilter.SetValue(GroupCode);
        Observer.Observe('validate log', Log.Take());
        Observer.Observe('current', Lst."No.".Value());
        if Lst.First() then
            repeat
                Result += Lst."No.".Value() + ',';
            until not Lst.Next();
        Observer.Observe('rows', Result);
        Lst.Close();
    end;

    local procedure PlainWsRows(var Ws: TestPage "LT RZ Update Ws Plain") Result: Text
    begin
        if Ws.First() then
            repeat
                Result += Ws."No.".Value() + ',';
            until not Ws.Next();
    end;

    local procedure LoggedWsRows(var Ws: TestPage "LT RZ Update Ws") Result: Text
    begin
        if Ws.First() then
            repeat
                Result += Ws."No.".Value() + ',';
            until not Ws.Next();
    end;

    // ---- AL Runner issue 5914 (writer SF): the moves AFTER the refresh of a field's OnValidate that changed the filters and called
    // CurrPage.Update(false), on the plain Worksheet in its primary key. Each step observes the row the page stands on and the trigger log.

    [Test]
    procedure SF_PlainWs_Next_WithoutRefresh()
    var
        Ws: TestPage "LT RZ Update Ws Plain";
    begin
        Observer.Discard();
        Log.SeedLines();
        Log.Clear();
        Ws.OpenEdit();
        Observer.Observe('open', Ws."No.".Value() + '|' + Log.Take());
        Ws.Next();
        Observer.Observe('next', Ws."No.".Value() + '|' + Log.Take());
        Ws.Close();
        Observer.Expect('open', 'A|R:A;R:B;R:C;R:D;R:E;R:F;R:A;R:A;C:A');
        Observer.Expect('next', 'B|R:B;R:B;C:B');
        Observer.Verify();
    end;

    [Test]
    procedure SF_PlainWs_FilterKeepsRow_Next()
    var
        Ws: TestPage "LT RZ Update Ws Plain";
    begin
        Observer.Discard();
        Log.SeedLines();
        Log.Clear();
        Ws.OpenEdit();
        Log.Clear();
        Ws.GroupFilter.SetValue('G1');
        Observer.Observe('validate', Ws."No.".Value() + '|' + Log.Take());
        Ws.Next();
        Observer.Observe('next', Ws."No.".Value() + '|' + Log.Take());
        Ws.Close();
        Observer.Expect('validate', 'A|A:filter A;A:done A;R:A;R:C;R:E;R:A;R:A;C:A');
        Observer.Expect('next', 'C|R:C;R:C;C:C');
        Observer.Verify();
    end;

    [Test]
    procedure SF_PlainWs_FilterDropsRow_Next_Clear_GoToRecord()
    var
        Ws: TestPage "LT RZ Update Ws Plain";
        Line: Record "LT RZ Line";
    begin
        Observer.Discard();
        Log.SeedLines();
        Log.Clear();
        Ws.OpenEdit();
        Log.Clear();
        Ws.GroupFilter.SetValue('G2');
        Observer.Observe('validate', Ws."No.".Value() + '|' + Log.Take());
        Ws.Next();
        Observer.Observe('next', Ws."No.".Value() + '|' + Log.Take());
        Ws.GroupFilter.SetValue('');
        Observer.Observe('cleared', Ws."No.".Value() + '|' + Log.Take());
        Line.Get('C');
        Ws.GoToRecord(Line);
        Observer.Observe('gotorecord', Ws."No.".Value() + '|' + Log.Take());
        Ws.Close();
        Observer.Expect('validate', 'B|A:filter A;A:done A;R:B;R:D;R:F;R:B;R:B;C:B');
        Observer.Expect('next', 'D|R:D;R:D;C:D');
        Observer.Expect('cleared', 'D|A:filter D;A:done D;R:D;R:E;R:F;R:D;R:C;R:B;R:A;R:D;R:D;C:D');
        Observer.Expect('gotorecord', 'C|R:A;R:A;C:A;R:B;R:B;C:B;R:C;R:C;C:C');
        Observer.Verify();
    end;

    [Test]
    procedure SF_PlainWs_FilterKeepsRow_GoToRecord()
    var
        Ws: TestPage "LT RZ Update Ws Plain";
        Line: Record "LT RZ Line";
    begin
        Observer.Discard();
        Log.SeedLines();
        Log.Clear();
        Ws.OpenEdit();
        Ws.GroupFilter.SetValue('G1');
        Log.Clear();
        Line.Get('E');
        Ws.GoToRecord(Line);
        Observer.Observe('gotorecord', Ws."No.".Value() + '|' + Log.Take());
        Ws.Close();
        Observer.Expect('gotorecord', 'E|R:C;R:C;C:C;R:E;R:E;C:E');
        Observer.Verify();
    end;

    [Test]
    procedure SF_PlainWs_GoToRecord_WithoutRefresh()
    var
        Ws: TestPage "LT RZ Update Ws Plain";
        Line: Record "LT RZ Line";
    begin
        Observer.Discard();
        Log.SeedLines();
        Log.Clear();
        Ws.OpenEdit();
        Log.Clear();
        Line.Get('C');
        Ws.GoToRecord(Line);
        Observer.Observe('gotorecord', Ws."No.".Value() + '|' + Log.Take());
        Ws.Close();
        Observer.Expect('gotorecord', 'C|R:B;R:B;C:B;R:C;R:C;C:C');
        Observer.Verify();
    end;

    // ---- AL Runner issue 5888 (writer SF): the same refresh on a Worksheet that calls SetCurrentKey(Grp, Name) in OnOpenPage (a key
    // other than the primary key, page 89301), next to the same page in the primary key (page 89302). Objects in SfRefreshKeyFixtures.al.

    local procedure SfSeedRefreshRows()
    begin
        SfDeleteRefreshRows();
        SfAddRefreshRow(1, 'A', 'N4');
        SfAddRefreshRow(2, 'B', 'N3');
        SfAddRefreshRow(3, 'A', 'N2');
        SfAddRefreshRow(4, 'B', 'N1');
        Log.Clear();
    end;

    local procedure SfDeleteRefreshRows()
    var
        Row: Record "LT SF Refresh Row";
    begin
        Row.DeleteAll();
    end;

    local procedure SfAddRefreshRow(Id: Integer; Grp: Code[10]; Name: Code[20])
    var
        Row: Record "LT SF Refresh Row";
    begin
        Row.Init();
        Row.Id := Id;
        Row.Grp := Grp;
        Row.Name := Name;
        Row.Insert();
    end;

    [Test]
    procedure SF_Key_FilterKeepsRow_Next()
    var
        Ws: TestPage "LT SF Refresh Key Ws";
    begin
        Observer.Discard();
        SfSeedRefreshRows();
        Ws.OpenEdit();
        Observer.Observe('open', Ws.Id.Value() + '|' + Log.Take());
        Ws.GroupFilter.SetValue('A');
        Observer.Observe('validate', Ws.Id.Value() + '|' + Log.Take());
        Ws.Next();
        Observer.Observe('next', Ws.Id.Value() + '|' + Log.Take());
        Ws.Close();
        Observer.Expect('open', '3|R:3;R:1;R:4;R:2;R:3;R:3;R:3;C:3');
        Observer.Expect('validate', '3|R:3;R:3;R:1;R:3;R:3;R:3;C:3');
        Observer.Expect('next', '1|R:1;R:1;R:1;C:1');
        Observer.Verify();
    end;

    [Test]
    procedure SF_Key_FilterDropsRow_Next_Clear_GoToRecord()
    var
        Ws: TestPage "LT SF Refresh Key Ws";
        Row: Record "LT SF Refresh Row";
    begin
        Observer.Discard();
        SfSeedRefreshRows();
        Ws.OpenEdit();
        Observer.Observe('open', Ws.Id.Value() + '|' + Log.Take());
        Ws.GroupFilter.SetValue('B');
        Observer.Observe('validate', Ws.Id.Value() + '|' + Log.Take());
        Ws.Next();
        Observer.Observe('next', Ws.Id.Value() + '|' + Log.Take());
        Ws.GroupFilter.SetValue('');
        Observer.Observe('cleared', Ws.Id.Value() + '|' + Log.Take());
        Row.Get(1);
        Ws.GoToRecord(Row);
        Observer.Observe('gotorecord', Ws.Id.Value() + '|' + Log.Take());
        Ws.Close();
        Observer.Expect('open', '3|R:3;R:1;R:4;R:2;R:3;R:3;R:3;C:3');
        Observer.Expect('validate', '4|R:3;R:4;R:2;R:4;R:4;R:4;C:4');
        Observer.Expect('next', '2|R:2;R:2;R:2;C:2');
        Observer.Expect('cleared', '2|R:2;R:2;R:4;R:1;R:3;R:2;R:2;R:2;C:2');
        Observer.Expect('gotorecord', '1|R:3;R:3;R:3;C:3;R:1;R:1;R:1;C:1');
        Observer.Verify();
    end;

    [Test]
    procedure SF_Pk_FilterKeepsRow_Next()
    var
        Ws: TestPage "LT SF Refresh Pk Ws";
    begin
        Observer.Discard();
        SfSeedRefreshRows();
        Ws.OpenEdit();
        Observer.Observe('open', Ws.Id.Value() + '|' + Log.Take());
        Ws.GroupFilter.SetValue('A');
        Observer.Observe('validate', Ws.Id.Value() + '|' + Log.Take());
        Ws.Next();
        Observer.Observe('next', Ws.Id.Value() + '|' + Log.Take());
        Ws.Close();
        Observer.Expect('open', '1|R:1;R:2;R:3;R:4;R:1;R:1;C:1');
        Observer.Expect('validate', '1|R:1;R:3;R:1;R:1;C:1');
        Observer.Expect('next', '3|R:3;R:3;C:3');
        Observer.Verify();
    end;

    [Test]
    procedure SF_Pk_FilterDropsRow_Next_Clear_GoToRecord()
    var
        Ws: TestPage "LT SF Refresh Pk Ws";
        Row: Record "LT SF Refresh Row";
    begin
        Observer.Discard();
        SfSeedRefreshRows();
        Ws.OpenEdit();
        Observer.Observe('open', Ws.Id.Value() + '|' + Log.Take());
        Ws.GroupFilter.SetValue('B');
        Observer.Observe('validate', Ws.Id.Value() + '|' + Log.Take());
        Ws.Next();
        Observer.Observe('next', Ws.Id.Value() + '|' + Log.Take());
        Ws.GroupFilter.SetValue('');
        Observer.Observe('cleared', Ws.Id.Value() + '|' + Log.Take());
        Row.Get(3);
        Ws.GoToRecord(Row);
        Observer.Observe('gotorecord', Ws.Id.Value() + '|' + Log.Take());
        Ws.Close();
        Observer.Expect('open', '1|R:1;R:2;R:3;R:4;R:1;R:1;C:1');
        Observer.Expect('validate', '2|R:2;R:4;R:2;R:2;C:2');
        Observer.Expect('next', '4|R:4;R:4;C:4');
        Observer.Expect('cleared', '4|R:4;R:3;R:2;R:1;R:4;R:4;C:4');
        Observer.Expect('gotorecord', '3|R:1;R:1;C:1;R:2;R:2;C:2;R:3;R:3;C:3');
        Observer.Verify();
    end;

    // ---- Writer RZG: a List with only OnAfterGetCurrRecord (base page 7002 shape), filter before vs after CurrPage.Update(false).

    // filter group 0 set BEFORE CurrPage.Update(false); start row B, new filter G1.
    [Test]
    procedure RZG_Edit_G0Before_B_G1_DropsRow()
    begin
        RzgCurrList(false, 0, 'B', 'G1');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:start B;A:updated B;A:done B;C:C');
        Observer.Expect('current', 'C');
        Observer.Expect('first', 'Yes|A|C:A');
        Observer.Expect('rows', 'A,C,E,,');
        Observer.Verify();
    end;

    // filter group 0 set BEFORE CurrPage.Update(false); start row F, new filter G1.
    [Test]
    procedure RZG_Edit_G0Before_F_G1_DropsRow()
    begin
        RzgCurrList(false, 0, 'F', 'G1');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:start F;A:updated F;A:done F;C:E');
        Observer.Expect('current', 'E');
        Observer.Expect('first', 'Yes|A|C:A');
        Observer.Expect('rows', 'A,C,E,,');
        Observer.Verify();
    end;

    // filter group 0 set BEFORE CurrPage.Update(false); start row C, new filter G1.
    [Test]
    procedure RZG_Edit_G0Before_C_G1_KeepsRow()
    begin
        RzgCurrList(false, 0, 'C', 'G1');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:start C;A:updated C;A:done C;C:C');
        Observer.Expect('current', 'C');
        Observer.Expect('first', 'Yes|A|C:A');
        Observer.Expect('rows', 'A,C,E,,');
        Observer.Verify();
    end;

    // filter group 2 set BEFORE CurrPage.Update(false); start row B, new filter G1.
    [Test]
    procedure RZG_Edit_G2Before_B_G1_DropsRow()
    begin
        RzgCurrList(false, 1, 'B', 'G1');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:start B;A:updated B;A:done B;C:C');
        Observer.Expect('current', 'C');
        Observer.Expect('first', 'Yes|A|C:A');
        Observer.Expect('rows', 'A,C,E,,');
        Observer.Verify();
    end;

    // filter group 2 set BEFORE CurrPage.Update(false); start row F, new filter G1.
    [Test]
    procedure RZG_Edit_G2Before_F_G1_DropsRow()
    begin
        RzgCurrList(false, 1, 'F', 'G1');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:start F;A:updated F;A:done F;C:E');
        Observer.Expect('current', 'E');
        Observer.Expect('first', 'Yes|A|C:A');
        Observer.Expect('rows', 'A,C,E,,');
        Observer.Verify();
    end;

    // filter group 2 set BEFORE CurrPage.Update(false); start row C, new filter G1.
    [Test]
    procedure RZG_Edit_G2Before_C_G1_KeepsRow()
    begin
        RzgCurrList(false, 1, 'C', 'G1');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:start C;A:updated C;A:done C;C:C');
        Observer.Expect('current', 'C');
        Observer.Expect('first', 'Yes|A|C:A');
        Observer.Expect('rows', 'A,C,E,,');
        Observer.Verify();
    end;

    // filter group 0 set AFTER CurrPage.Update(false), in the same trigger; start row B, new filter G1.
    [Test]
    procedure RZG_Edit_G0After_B_G1_DropsRow()
    begin
        RzgCurrList(false, 2, 'B', 'G1');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:start B;A:updated B;A:done B;C:C');
        Observer.Expect('current', 'C');
        Observer.Expect('first', 'Yes|A|C:A');
        Observer.Expect('rows', 'A,C,E,,');
        Observer.Verify();
    end;

    // filter group 0 set AFTER CurrPage.Update(false), in the same trigger; start row F, new filter G1.
    [Test]
    procedure RZG_Edit_G0After_F_G1_DropsRow()
    begin
        RzgCurrList(false, 2, 'F', 'G1');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:start F;A:updated F;A:done F;C:E');
        Observer.Expect('current', 'E');
        Observer.Expect('first', 'Yes|A|C:A');
        Observer.Expect('rows', 'A,C,E,,');
        Observer.Verify();
    end;

    // filter group 0 set AFTER CurrPage.Update(false), in the same trigger; start row C, new filter G1.
    [Test]
    procedure RZG_Edit_G0After_C_G1_KeepsRow()
    begin
        RzgCurrList(false, 2, 'C', 'G1');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:start C;A:updated C;A:done C;C:C');
        Observer.Expect('current', 'C');
        Observer.Expect('first', 'Yes|A|C:A');
        Observer.Expect('rows', 'A,C,E,,');
        Observer.Verify();
    end;

    // filter group 2 set AFTER CurrPage.Update(false), in the same trigger (page 7002 with a partner header field); start row B, new filter G1.
    [Test]
    procedure RZG_Edit_G2After_B_G1_DropsRow()
    begin
        RzgCurrList(false, 3, 'B', 'G1');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:start B;A:updated B;A:done B;C:C');
        Observer.Expect('current', 'C');
        Observer.Expect('first', 'Yes|A|C:A');
        Observer.Expect('rows', 'A,C,E,,');
        Observer.Verify();
    end;

    // filter group 2 set AFTER CurrPage.Update(false), in the same trigger (page 7002 with a partner header field); start row F, new filter G1.
    [Test]
    procedure RZG_Edit_G2After_F_G1_DropsRow()
    begin
        RzgCurrList(false, 3, 'F', 'G1');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:start F;A:updated F;A:done F;C:E');
        Observer.Expect('current', 'E');
        Observer.Expect('first', 'Yes|A|C:A');
        Observer.Expect('rows', 'A,C,E,,');
        Observer.Verify();
    end;

    // filter group 2 set AFTER CurrPage.Update(false), in the same trigger (page 7002 with a partner header field); start row C, new filter G1.
    [Test]
    procedure RZG_Edit_G2After_C_G1_KeepsRow()
    begin
        RzgCurrList(false, 3, 'C', 'G1');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:start C;A:updated C;A:done C;C:C');
        Observer.Expect('current', 'C');
        Observer.Expect('first', 'Yes|A|C:A');
        Observer.Expect('rows', 'A,C,E,,');
        Observer.Verify();
    end;

    // filter group 2 set AFTER CurrPage.Update(false), in the same trigger (page 7002 with a partner header field); start row A, new filter G2.
    [Test]
    procedure RZG_Edit_G2After_A_G2_DropsRow()
    begin
        RzgCurrList(false, 3, 'A', 'G2');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:start A;A:updated A;A:done A;C:B');
        Observer.Expect('current', 'B');
        Observer.Expect('first', 'Yes|B|');
        Observer.Expect('rows', 'B,D,F,,');
        Observer.Verify();
    end;

    // filter group 2 set AFTER CurrPage.Update(false), in the same trigger (page 7002 with a partner header field); start row B, new filter G9.
    [Test]
    procedure RZG_Edit_G2After_B_G9_EmptyView()
    begin
        RzgCurrList(false, 3, 'B', 'G9');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:start B;A:updated B;A:done B;C:;C:');
        Observer.Expect('current', '');
        Observer.Expect('first', 'No||');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    // filter group 2 set AFTER CurrPage.Update(false), in the same trigger (page 7002 with a partner header field); start row B, new filter G1.
    [Test]
    procedure RZG_View_G2After_B_G1_DropsRow()
    begin
        RzgCurrList(true, 3, 'B', 'G1');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:start B;A:updated B;A:done B;C:C');
        Observer.Expect('current', 'C');
        Observer.Expect('first', 'Yes|A|C:A');
        Observer.Expect('rows', 'A,C,E,');
        Observer.Verify();
    end;

    // filter group 2 set AFTER CurrPage.Update(false), in the same trigger (page 7002 with a partner header field); start row C, new filter G1.
    [Test]
    procedure RZG_View_G2After_C_G1_KeepsRow()
    begin
        RzgCurrList(true, 3, 'C', 'G1');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:start C;A:updated C;A:done C;C:C');
        Observer.Expect('current', 'C');
        Observer.Expect('first', 'Yes|A|C:A');
        Observer.Expect('rows', 'A,C,E,');
        Observer.Verify();
    end;

    // ---- Writer RZG follow-up (review of corpus PR 1990): OpenView moves and the group 0 filter token.

    // filter group 2 set AFTER CurrPage.Update(false) under OpenView; start row F (the last row), new filter G1.
    [Test]
    procedure RZG_View_G2After_F_G1_DropsRow()
    begin
        RzgCurrList(true, 3, 'F', 'G1');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:start F;A:updated F;A:done F;C:E');
        Observer.Expect('current', 'E');
        Observer.Expect('first', 'Yes|A|C:A');
        Observer.Expect('rows', 'A,C,E,');
        Observer.Verify();
    end;

    // filter group 2 set AFTER CurrPage.Update(false) under OpenView; start row A (the first row), new filter G2.
    [Test]
    procedure RZG_View_G2After_A_G2_DropsRow()
    begin
        RzgCurrList(true, 3, 'A', 'G2');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:start A;A:updated A;A:done A;C:B');
        Observer.Expect('current', 'B');
        Observer.Expect('first', 'Yes|B|');
        Observer.Expect('rows', 'B,D,F,');
        Observer.Verify();
    end;

    // filter group 2 set AFTER CurrPage.Update(false) under OpenView; start row B, new filter G9 (no row).
    [Test]
    procedure RZG_View_G2After_B_G9_EmptyView()
    begin
        RzgCurrList(true, 3, 'B', 'G9');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:start B;A:updated B;A:done B');
        Observer.Expect('current', '');
        Observer.Expect('first', 'No||');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    // mode G0Before with log mode 88915: the A:g0 token shows the Group Code filter as filter group 0 sees it.
    [Test]
    procedure RZG_Edit_G0Before_B_G1_Group0Filter()
    begin
        RzgCurrListGroup0Token(0, 'B', 'G1');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:start B;A:updated B;A:done B;A:g0 G1;C:C');
        Observer.Expect('current', 'C');
        Observer.Expect('first', 'Yes|A|C:A');
        Observer.Expect('rows', 'A,C,E,,');
        Observer.Verify();
    end;

    // mode G2Before with log mode 88915: the A:g0 token shows the Group Code filter as filter group 0 sees it.
    [Test]
    procedure RZG_Edit_G2Before_B_G1_Group0Filter()
    begin
        RzgCurrListGroup0Token(1, 'B', 'G1');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:start B;A:updated B;A:done B;A:g0 ;C:C');
        Observer.Expect('current', 'C');
        Observer.Expect('first', 'Yes|A|C:A');
        Observer.Expect('rows', 'A,C,E,,');
        Observer.Verify();
    end;

    // mode G0After with log mode 88915: the A:g0 token shows the Group Code filter as filter group 0 sees it.
    [Test]
    procedure RZG_Edit_G0After_B_G1_Group0Filter()
    begin
        RzgCurrListGroup0Token(2, 'B', 'G1');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:start B;A:updated B;A:done B;A:g0 G1;C:C');
        Observer.Expect('current', 'C');
        Observer.Expect('first', 'Yes|A|C:A');
        Observer.Expect('rows', 'A,C,E,,');
        Observer.Verify();
    end;

    // mode G2After with log mode 88915: the A:g0 token shows the Group Code filter as filter group 0 sees it.
    [Test]
    procedure RZG_Edit_G2After_B_G1_Group0Filter()
    begin
        RzgCurrListGroup0Token(3, 'B', 'G1');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:start B;A:updated B;A:done B;A:g0 ;C:C');
        Observer.Expect('current', 'C');
        Observer.Expect('first', 'Yes|A|C:A');
        Observer.Expect('rows', 'A,C,E,,');
        Observer.Verify();
    end;

    // RzgCurrList under OpenEdit with log mode 88915 on, so page 88915 logs A:g0 <filter>; the mode row is removed again before the
    // test ends (it lives in table ALT Shape 13 with Id = -1).
    local procedure RzgCurrListGroup0Token(Mode: Integer; StartNo: Code[20]; GroupCode: Code[20])
    begin
        Log.SetMode(88915);
        RzgCurrListOpen(false, Mode, StartNo, GroupCode);
        Log.SetMode(0);
    end;

    // RZG helper: opens page 88915 (OpenView or OpenEdit), goes to StartNo, validates the header field of Mode (0 = FilterBefore,
    // 1 = FilterBeforeG2, 2 = FilterAfter, 3 = FilterAfterG2) with GroupCode, then observes the trigger log of that step, the row the
    // page stands on, First() with the key read and the log of that move, and every row of the view. It sets the log mode back to 0
    // first, so a token cell that failed before its own reset does not change the cells after it.
    local procedure RzgCurrList(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20])
    begin
        Log.SetMode(0);
        RzgCurrListOpen(ViewMode, Mode, StartNo, GroupCode);
    end;

    local procedure RzgCurrListOpen(ViewMode: Boolean; Mode: Integer; StartNo: Code[20]; GroupCode: Code[20])
    var
        Lst: TestPage "LT RZ Update List Curr";
        Result: Text;
        FirstFound: Boolean;
    begin
        Observer.Discard();
        Log.SeedLines();
        Log.Clear();
        if ViewMode then
            Lst.OpenView()
        else
            Lst.OpenEdit();
        Observer.Observe('goto', Format(Lst.GoToKey(StartNo)));
        Log.Clear();
        case Mode of
            0:
                Lst.FilterBefore.SetValue(GroupCode);
            1:
                Lst.FilterBeforeG2.SetValue(GroupCode);
            2:
                Lst.FilterAfter.SetValue(GroupCode);
            3:
                Lst.FilterAfterG2.SetValue(GroupCode);
        end;
        Observer.Observe('validate log', Log.Take());
        Observer.Observe('current', Lst."No.".Value());
        FirstFound := Lst.First();
        Observer.Observe('first', Format(FirstFound) + '|' + Lst."No.".Value() + '|' + Log.Take());
        if Lst.First() then
            repeat
                Result += Lst."No.".Value() + ',';
            until not Lst.Next();
        Observer.Observe('rows', Result);
        Lst.Close();
    end;

    // ---- Writer RZG OpenView G0Before (review of corpus PR 2035): filter group 0 set BEFORE CurrPage.Update(false) under OpenView.

    // filter group 0 set BEFORE CurrPage.Update(false) under OpenView; start row B, new filter G1.
    [Test]
    procedure RZG_View_G0Before_B_G1_DropsRow()
    begin
        RzgCurrList(true, 0, 'B', 'G1');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:start B;A:updated B;A:done B;C:C');
        Observer.Expect('current', 'C');
        Observer.Expect('first', 'Yes|A|C:A');
        Observer.Expect('rows', 'A,C,E,');
        Observer.Verify();
    end;

    // filter group 0 set BEFORE CurrPage.Update(false) under OpenView; start row F (the last row), new filter G1.
    [Test]
    procedure RZG_View_G0Before_F_G1_DropsRow()
    begin
        RzgCurrList(true, 0, 'F', 'G1');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:start F;A:updated F;A:done F;C:E');
        Observer.Expect('current', 'E');
        Observer.Expect('first', 'Yes|A|C:A');
        Observer.Expect('rows', 'A,C,E,');
        Observer.Verify();
    end;

    // filter group 0 set BEFORE CurrPage.Update(false) under OpenView; start row A (the first row), new filter G2.
    [Test]
    procedure RZG_View_G0Before_A_G2_DropsRow()
    begin
        RzgCurrList(true, 0, 'A', 'G2');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:start A;A:updated A;A:done A;C:B');
        Observer.Expect('current', 'B');
        Observer.Expect('first', 'Yes|B|');
        Observer.Expect('rows', 'B,D,F,');
        Observer.Verify();
    end;

    // filter group 0 set BEFORE CurrPage.Update(false) under OpenView; start row B, new filter G9 (no row).
    [Test]
    procedure RZG_View_G0Before_B_G9_EmptyView()
    begin
        RzgCurrList(true, 0, 'B', 'G9');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:start B;A:updated B;A:done B');
        Observer.Expect('current', '');
        Observer.Expect('first', 'No||');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    // ---- Writer RTU (al-runner issue 6924): CurrPage.Update after a header filter that leaves the current row, on a temporary
    // Worksheet filled before RunModal (pages 88916, 88917) and on the table (page 88918). See the file header.
    var
        RtuStart: Code[20];
        RtuGroup: Code[20];
        RtuSave: Boolean;

    local procedure RtuTemp(Both: Boolean; StartNo: Code[20]; GroupCode: Code[20]; SaveRecord: Boolean)
    var
        Line: Record "LT RZ Line";
        Source: Record "LT RZ Line" temporary;
        WsGetRec: Page "LT RZ Temp Ws GetRec";
        WsBoth: Page "LT RZ Temp Ws Both";
        Result: Action;
    begin
        Observer.Discard();
        Log.SeedLines();
        Log.Clear();
        if Line.FindSet() then
            repeat
                Source := Line;
                Source.Insert();
            until Line.Next() = 0;
        Line.DeleteAll();
        Source.FindSet();
        RtuStart := StartNo;
        RtuGroup := GroupCode;
        RtuSave := SaveRecord;
        if Both then begin
            WsBoth.LookupMode(true);
            WsBoth.SetSource(Source);
            WsBoth.Editable(true);
            Result := WsBoth.RunModal();
        end else begin
            WsGetRec.LookupMode(true);
            WsGetRec.SetSource(Source);
            WsGetRec.Editable(true);
            Result := WsGetRec.RunModal();
        end;
        Observer.Observe('action', Format(Result));
        Observer.Observe('log after', Log.Take());
    end;

    [ModalPageHandler]
    procedure RtuTempGetRecHandler(var Ws: TestPage "LT RZ Temp Ws GetRec")
    begin
        Observer.Observe('opened on', Ws."No.".Value());
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('goto', Format(Ws.GoToKey(RtuStart)));
        Log.Clear();
        if RtuSave then
            Ws.GroupFilterSave.SetValue(RtuGroup)
        else
            Ws.GroupFilter.SetValue(RtuGroup);
        Observer.Observe('validate log', Log.Take());
        Observer.Observe('current', Ws."No.".Value());
        Ws.ReadRows.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('next', Format(Ws.Next()) + '|' + Ws."No.".Value());
        Observer.Observe('rows', RtuTempGetRecRows(Ws));
        Log.Clear();
        Ws.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure RtuTempBothHandler(var Ws: TestPage "LT RZ Temp Ws Both")
    begin
        Observer.Observe('opened on', Ws."No.".Value());
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('goto', Format(Ws.GoToKey(RtuStart)));
        Log.Clear();
        if RtuSave then
            Ws.GroupFilterSave.SetValue(RtuGroup)
        else
            Ws.GroupFilter.SetValue(RtuGroup);
        Observer.Observe('validate log', Log.Take());
        Observer.Observe('current', Ws."No.".Value());
        Ws.ReadRows.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('next', Format(Ws.Next()) + '|' + Ws."No.".Value());
        Observer.Observe('rows', RtuTempBothRows(Ws));
        Log.Clear();
        Ws.OK().Invoke();
    end;

    local procedure RtuDb(StartNo: Code[20]; GroupCode: Code[20]; SaveRecord: Boolean)
    var
        Ws: TestPage "LT RZ Db Ws GetRec";
    begin
        Observer.Discard();
        Log.SeedLines();
        Log.Clear();
        Ws.OpenEdit();
        Observer.Observe('opened on', Ws."No.".Value());
        Observer.Observe('log of the open', Log.Take());
        Observer.Observe('goto', Format(Ws.GoToKey(StartNo)));
        Log.Clear();
        if SaveRecord then
            Ws.GroupFilterSave.SetValue(GroupCode)
        else
            Ws.GroupFilter.SetValue(GroupCode);
        Observer.Observe('validate log', Log.Take());
        Observer.Observe('current', Ws."No.".Value());
        Ws.ReadRows.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('next', Format(Ws.Next()) + '|' + Ws."No.".Value());
        Observer.Observe('rows', RtuDbRows(Ws));
        Ws.Close();
    end;

    local procedure RtuTempGetRecRows(var Ws: TestPage "LT RZ Temp Ws GetRec") Result: Text
    begin
        if Ws.First() then
            repeat
                Result += Ws."No.".Value() + ',';
            until not Ws.Next();
    end;

    local procedure RtuTempBothRows(var Ws: TestPage "LT RZ Temp Ws Both") Result: Text
    begin
        if Ws.First() then
            repeat
                Result += Ws."No.".Value() + ',';
            until not Ws.Next();
    end;

    local procedure RtuDbRows(var Ws: TestPage "LT RZ Db Ws GetRec") Result: Text
    begin
        if Ws.First() then
            repeat
                Result += Ws."No.".Value() + ',';
            until not Ws.Next();
    end;

    // TempGetRec: current row B leaves, rows after it.
    // CLAIM: measured on BC 27.5, 28.5 and 29.0: after the filter step page 88916 stands on row C, the view and the action read A,C,E, OK makes RunModal return LookupOK.
    [Test]
    [HandlerFunctions('RtuTempGetRecHandler')]
    procedure RTU_TempGetRec_B_G1()
    begin
        RtuTemp(false, 'B', 'G1', false);
        Observer.Expect('opened on', 'A');
        Observer.Expect('log of the open', 'R:A;R:B;R:C;R:D;R:E;R:F;R:A');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'R:B;A:filter B;A:done B;R:C;R:E;R:C;R:A');
        Observer.Expect('current', 'C');
        Observer.Expect('action log', 'R:C;R:C;S:A,C,E,;R:C;R:C;R:E;R:C;R:A');
        Observer.Expect('next', 'Yes|E');
        Observer.Expect('rows', 'A,C,E,');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log after', 'R:E');
        Observer.Verify();
    end;

    // TempGetRec: current row F leaves as the last row.
    // CLAIM: measured on BC 27.5, 28.5 and 29.0: after the filter step page 88916 stands on row E, the view and the action read A,C,E, OK makes RunModal return LookupOK.
    [Test]
    [HandlerFunctions('RtuTempGetRecHandler')]
    procedure RTU_TempGetRec_F_G1()
    begin
        RtuTemp(false, 'F', 'G1', false);
        Observer.Expect('opened on', 'A');
        Observer.Expect('log of the open', 'R:A;R:B;R:C;R:D;R:E;R:F;R:A');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'R:F;A:filter F;A:done F;R:E;R:C;R:A');
        Observer.Expect('current', 'E');
        Observer.Expect('action log', 'R:E;R:E;S:A,C,E,;R:E;R:E;R:C;R:A');
        Observer.Expect('next', 'No|E');
        Observer.Expect('rows', 'A,C,E,');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log after', 'R:E');
        Observer.Verify();
    end;

    // TempGetRec: first row A leaves (the partner shape: the page opens on its first row).
    // CLAIM: measured on BC 27.5, 28.5 and 29.0: after the filter step page 88916 stands on row B, the view and the action read B,D,F, OK makes RunModal return LookupOK.
    [Test]
    [HandlerFunctions('RtuTempGetRecHandler')]
    procedure RTU_TempGetRec_A_G2()
    begin
        RtuTemp(false, 'A', 'G2', false);
        Observer.Expect('opened on', 'A');
        Observer.Expect('log of the open', 'R:A;R:B;R:C;R:D;R:E;R:F;R:A');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:filter A;A:done A;R:B;R:D;R:F;R:B');
        Observer.Expect('current', 'B');
        Observer.Expect('action log', 'R:B;S:B,D,F,;R:B;R:B;R:D;R:F;R:B');
        Observer.Expect('next', 'Yes|D');
        Observer.Expect('rows', 'B,D,F,');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log after', 'R:F');
        Observer.Verify();
    end;

    // TempGetRec: the filter keeps the current row C (control).
    // CLAIM: measured on BC 27.5, 28.5 and 29.0: after the filter step page 88916 stands on row C, the view and the action read A,C,E, OK makes RunModal return LookupOK.
    [Test]
    [HandlerFunctions('RtuTempGetRecHandler')]
    procedure RTU_TempGetRec_C_G1()
    begin
        RtuTemp(false, 'C', 'G1', false);
        Observer.Expect('opened on', 'A');
        Observer.Expect('log of the open', 'R:A;R:B;R:C;R:D;R:E;R:F;R:A');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'R:C;A:filter C;A:done C;R:C;R:E;R:C;R:A');
        Observer.Expect('current', 'C');
        Observer.Expect('action log', 'R:C;R:C;S:A,C,E,;R:C;R:C;R:E;R:C;R:A');
        Observer.Expect('next', 'Yes|E');
        Observer.Expect('rows', 'A,C,E,');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log after', 'R:E');
        Observer.Verify();
    end;

    // TempGetRec: the filter leaves no row.
    // CLAIM: measured on BC 27.5, 28.5 and 29.0: the filter leaves no row, page 88916 shows an empty view (current row empty, Next false), and OK on that empty lookup view raises TestActionNotFound (The built-in action = OK is not found on the page.).
    [Test]
    [HandlerFunctions('RtuTempGetRecHandler')]
    procedure RTU_TempGetRec_B_G9()
    begin
        asserterror RtuTemp(false, 'B', 'G9', false);
        Observer.ObserveError('ok on the empty view');
        Observer.Expect('opened on', 'A');
        Observer.Expect('log of the open', 'R:A;R:B;R:C;R:D;R:E;R:F;R:A');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'R:B;A:filter B;A:done B');
        Observer.Expect('current', '');
        Observer.Expect('action log', 'S:');
        Observer.Expect('next', 'No|');
        Observer.Expect('rows', '');
        Observer.Expect('ok on the empty view|text', 'The built-in action = OK is not found on the page.');
        Observer.Expect('ok on the empty view|code', 'TestActionNotFound');
        Observer.Verify();
    end;

    // TempGetRec: CurrPage.Update(true) instead of Update(false).
    // CLAIM: measured on BC 27.5, 28.5 and 29.0: after the filter step page 88916 stands on row C, the view and the action read A,C,E, OK makes RunModal return LookupOK.
    [Test]
    [HandlerFunctions('RtuTempGetRecHandler')]
    procedure RTU_TempGetRec_B_G1_Save()
    begin
        RtuTemp(false, 'B', 'G1', true);
        Observer.Expect('opened on', 'A');
        Observer.Expect('log of the open', 'R:A;R:B;R:C;R:D;R:E;R:F;R:A');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'R:B;A:filter B;A:done B;R:C;R:E;R:C;R:A');
        Observer.Expect('current', 'C');
        Observer.Expect('action log', 'R:C;R:C;S:A,C,E,;R:C;R:C;R:E;R:C;R:A');
        Observer.Expect('next', 'Yes|E');
        Observer.Expect('rows', 'A,C,E,');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log after', 'R:E');
        Observer.Verify();
    end;

    // TempBoth: current row B leaves, rows after it.
    // CLAIM: measured on BC 27.5, 28.5 and 29.0: after the filter step page 88917 stands on row C, the view and the action read A,C,E, OK makes RunModal return LookupOK.
    [Test]
    [HandlerFunctions('RtuTempBothHandler')]
    procedure RTU_TempBoth_B_G1()
    begin
        RtuTemp(true, 'B', 'G1', false);
        Observer.Expect('opened on', 'A');
        Observer.Expect('log of the open', 'R:A;R:B;R:C;R:D;R:E;R:F;R:A;R:A;C:A');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:filter B;A:done B;R:C;R:E;R:C;R:A;R:C;R:C;C:C');
        Observer.Expect('current', 'C');
        Observer.Expect('action log', 'R:C;S:A,C,E,;R:C;R:C;R:E;R:C;R:A;R:C;R:C;C:C');
        Observer.Expect('next', 'Yes|E');
        Observer.Expect('rows', 'A,C,E,');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log after', '');
        Observer.Verify();
    end;

    // TempBoth: current row F leaves as the last row.
    // CLAIM: measured on BC 27.5, 28.5 and 29.0: after the filter step page 88917 stands on row E, the view and the action read A,C,E, OK makes RunModal return LookupOK.
    [Test]
    [HandlerFunctions('RtuTempBothHandler')]
    procedure RTU_TempBoth_F_G1()
    begin
        RtuTemp(true, 'F', 'G1', false);
        Observer.Expect('opened on', 'A');
        Observer.Expect('log of the open', 'R:A;R:B;R:C;R:D;R:E;R:F;R:A;R:A;C:A');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:filter F;A:done F;R:E;R:C;R:A;R:E;R:E;C:E');
        Observer.Expect('current', 'E');
        Observer.Expect('action log', 'R:E;S:A,C,E,;R:E;R:E;R:C;R:A;R:E;R:E;C:E');
        Observer.Expect('next', 'No|E');
        Observer.Expect('rows', 'A,C,E,');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log after', '');
        Observer.Verify();
    end;

    // TempBoth: first row A leaves (the partner shape: the page opens on its first row).
    // CLAIM: measured on BC 27.5, 28.5 and 29.0: after the filter step page 88917 stands on row B, the view and the action read B,D,F, OK makes RunModal return LookupOK.
    [Test]
    [HandlerFunctions('RtuTempBothHandler')]
    procedure RTU_TempBoth_A_G2()
    begin
        RtuTemp(true, 'A', 'G2', false);
        Observer.Expect('opened on', 'A');
        Observer.Expect('log of the open', 'R:A;R:B;R:C;R:D;R:E;R:F;R:A;R:A;C:A');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:filter A;A:done A;R:B;R:D;R:F;R:B;R:B;C:B');
        Observer.Expect('current', 'B');
        Observer.Expect('action log', 'R:B;S:B,D,F,;R:B;R:B;R:D;R:F;R:B;R:B;C:B');
        Observer.Expect('next', 'Yes|D');
        Observer.Expect('rows', 'B,D,F,');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log after', '');
        Observer.Verify();
    end;

    // TempBoth: the filter keeps the current row C (control).
    // CLAIM: measured on BC 27.5, 28.5 and 29.0: after the filter step page 88917 stands on row C, the view and the action read A,C,E, OK makes RunModal return LookupOK.
    [Test]
    [HandlerFunctions('RtuTempBothHandler')]
    procedure RTU_TempBoth_C_G1()
    begin
        RtuTemp(true, 'C', 'G1', false);
        Observer.Expect('opened on', 'A');
        Observer.Expect('log of the open', 'R:A;R:B;R:C;R:D;R:E;R:F;R:A;R:A;C:A');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:filter C;A:done C;R:C;R:E;R:C;R:A;R:C;R:C;C:C');
        Observer.Expect('current', 'C');
        Observer.Expect('action log', 'R:C;S:A,C,E,;R:C;R:C;R:E;R:C;R:A;R:C;R:C;C:C');
        Observer.Expect('next', 'Yes|E');
        Observer.Expect('rows', 'A,C,E,');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log after', '');
        Observer.Verify();
    end;

    // TempBoth: the filter leaves no row.
    // CLAIM: measured on BC 27.5, 28.5 and 29.0: the filter leaves no row, page 88917 shows an empty view (current row empty, Next false), and OK on that empty lookup view raises TestActionNotFound (The built-in action = OK is not found on the page.).
    [Test]
    [HandlerFunctions('RtuTempBothHandler')]
    procedure RTU_TempBoth_B_G9()
    begin
        asserterror RtuTemp(true, 'B', 'G9', false);
        Observer.ObserveError('ok on the empty view');
        Observer.Expect('opened on', 'A');
        Observer.Expect('log of the open', 'R:A;R:B;R:C;R:D;R:E;R:F;R:A;R:A;C:A');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:filter B;A:done B;C:');
        Observer.Expect('current', '');
        Observer.Expect('action log', 'S:;C:');
        Observer.Expect('next', 'No|');
        Observer.Expect('rows', '');
        Observer.Expect('ok on the empty view|text', 'The built-in action = OK is not found on the page.');
        Observer.Expect('ok on the empty view|code', 'TestActionNotFound');
        Observer.Verify();
    end;

    // TempBoth: CurrPage.Update(true) instead of Update(false).
    // CLAIM: measured on BC 27.5, 28.5 and 29.0: after the filter step page 88917 stands on row C, the view and the action read A,C,E, OK makes RunModal return LookupOK.
    [Test]
    [HandlerFunctions('RtuTempBothHandler')]
    procedure RTU_TempBoth_B_G1_Save()
    begin
        RtuTemp(true, 'B', 'G1', true);
        Observer.Expect('opened on', 'A');
        Observer.Expect('log of the open', 'R:A;R:B;R:C;R:D;R:E;R:F;R:A;R:A;C:A');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:filter B;A:done B;R:C;R:E;R:C;R:A;R:C;R:C;C:C');
        Observer.Expect('current', 'C');
        Observer.Expect('action log', 'R:C;S:A,C,E,;R:C;R:C;R:E;R:C;R:A;R:C;R:C;C:C');
        Observer.Expect('next', 'Yes|E');
        Observer.Expect('rows', 'A,C,E,');
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log after', '');
        Observer.Verify();
    end;

    // DbGetRec: current row B leaves, rows after it.
    // CLAIM: measured on BC 27.5, 28.5 and 29.0: after the filter step page 88918 stands on row C, the view and the action read A,C,E.
    [Test]
    procedure RTU_DbGetRec_B_G1()
    begin
        RtuDb('B', 'G1', false);
        Observer.Expect('opened on', 'A');
        Observer.Expect('log of the open', 'R:A;R:B;R:C;R:D;R:E;R:F;R:A');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'R:B;A:filter B;A:done B;R:C;R:E;R:C;R:A');
        Observer.Expect('current', 'C');
        Observer.Expect('action log', 'R:C;R:C;S:A,C,E,;R:C;R:C;R:E;R:C;R:A');
        Observer.Expect('next', 'Yes|E');
        Observer.Expect('rows', 'A,C,E,');
        Observer.Verify();
    end;

    // DbGetRec: current row F leaves as the last row.
    // CLAIM: measured on BC 27.5, 28.5 and 29.0: after the filter step page 88918 stands on row E, the view and the action read A,C,E.
    [Test]
    procedure RTU_DbGetRec_F_G1()
    begin
        RtuDb('F', 'G1', false);
        Observer.Expect('opened on', 'A');
        Observer.Expect('log of the open', 'R:A;R:B;R:C;R:D;R:E;R:F;R:A');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'R:F;A:filter F;A:done F;R:E;R:C;R:A');
        Observer.Expect('current', 'E');
        Observer.Expect('action log', 'R:E;R:E;S:A,C,E,;R:E;R:E;R:C;R:A');
        Observer.Expect('next', 'No|E');
        Observer.Expect('rows', 'A,C,E,');
        Observer.Verify();
    end;

    // DbGetRec: first row A leaves (the partner shape: the page opens on its first row).
    // CLAIM: measured on BC 27.5, 28.5 and 29.0: after the filter step page 88918 stands on row B, the view and the action read B,D,F.
    [Test]
    procedure RTU_DbGetRec_A_G2()
    begin
        RtuDb('A', 'G2', false);
        Observer.Expect('opened on', 'A');
        Observer.Expect('log of the open', 'R:A;R:B;R:C;R:D;R:E;R:F;R:A');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'A:filter A;A:done A;R:B;R:D;R:F;R:B');
        Observer.Expect('current', 'B');
        Observer.Expect('action log', 'R:B;S:B,D,F,;R:B;R:B;R:D;R:F;R:B');
        Observer.Expect('next', 'Yes|D');
        Observer.Expect('rows', 'B,D,F,');
        Observer.Verify();
    end;

    // DbGetRec: the filter keeps the current row C (control).
    // CLAIM: measured on BC 27.5, 28.5 and 29.0: after the filter step page 88918 stands on row C, the view and the action read A,C,E.
    [Test]
    procedure RTU_DbGetRec_C_G1()
    begin
        RtuDb('C', 'G1', false);
        Observer.Expect('opened on', 'A');
        Observer.Expect('log of the open', 'R:A;R:B;R:C;R:D;R:E;R:F;R:A');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'R:C;A:filter C;A:done C;R:C;R:E;R:C;R:A');
        Observer.Expect('current', 'C');
        Observer.Expect('action log', 'R:C;R:C;S:A,C,E,;R:C;R:C;R:E;R:C;R:A');
        Observer.Expect('next', 'Yes|E');
        Observer.Expect('rows', 'A,C,E,');
        Observer.Verify();
    end;

    // DbGetRec: the filter leaves no row.
    // CLAIM: measured on BC 27.5, 28.5 and 29.0: the filter leaves no row, page 88918 shows an empty view (current row empty, Next false).
    [Test]
    procedure RTU_DbGetRec_B_G9()
    begin
        RtuDb('B', 'G9', false);
        Observer.Expect('opened on', 'A');
        Observer.Expect('log of the open', 'R:A;R:B;R:C;R:D;R:E;R:F;R:A');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'R:B;A:filter B;A:done B');
        Observer.Expect('current', '');
        Observer.Expect('action log', 'S:');
        Observer.Expect('next', 'No|');
        Observer.Expect('rows', '');
        Observer.Verify();
    end;

    // DbGetRec: CurrPage.Update(true) instead of Update(false).
    // CLAIM: measured on BC 27.5, 28.5 and 29.0: after the filter step page 88918 stands on row C, the view and the action read A,C,E.
    [Test]
    procedure RTU_DbGetRec_B_G1_Save()
    begin
        RtuDb('B', 'G1', true);
        Observer.Expect('opened on', 'A');
        Observer.Expect('log of the open', 'R:A;R:B;R:C;R:D;R:E;R:F;R:A');
        Observer.Expect('goto', 'Yes');
        Observer.Expect('validate log', 'R:B;A:filter B;A:done B;R:C;R:E;R:C;R:A');
        Observer.Expect('current', 'C');
        Observer.Expect('action log', 'R:C;R:C;S:A,C,E,;R:C;R:C;R:E;R:C;R:A');
        Observer.Expect('next', 'Yes|E');
        Observer.Expect('rows', 'A,C,E,');
        Observer.Verify();
    end;
}

// local object: the page shape is what the RZG cells measure: a List with a header group, DelayedInsert and only OnAfterGetCurrRecord
// (no OnAfterGetRecord, no OnFindRecord/OnNextRecord), as base page 7002 "Sales Prices". Each header field's OnValidate runs
// CurrPage.SaveRecord() and CurrPage.Update(false), and sets the "Group Code" filter before or after the Update, in filter group 0 or 2.
// Log (LT RZ Log Mgt): A:start/updated/done <key> = Rec in the field trigger at its start, after CurrPage.Update(false) and at its end;
// C:<key> = OnAfterGetCurrRecord. With log mode 88915 also A:g0 <filter> = Rec.GetFilter("Group Code") in filter group 0 after A:done.
page 88915 "LT RZ Update List Curr"
{
    PageType = List;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(FilterBefore; FilterBefore)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBefore, 0, false);
                    end;
                }
                field(FilterBeforeG2; FilterBeforeG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterBeforeG2, 2, false);
                    end;
                }
                field(FilterAfter; FilterAfter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfter, 0, true);
                    end;
                }
                field(FilterAfterG2; FilterAfterG2)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(FilterAfterG2, 2, true);
                    end;
                }
            }
            repeater(Lines)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code") { ApplicationArea = All; }
            }
        }
    }

    var
        FilterBefore: Code[20];
        FilterBeforeG2: Code[20];
        FilterAfter: Code[20];
        FilterAfterG2: Code[20];

    local procedure ApplyFilter(NewFilter: Code[20]; Group: Integer; AfterUpdate: Boolean)
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('A:start ' + Rec."No.");
        CurrPage.SaveRecord();
        if not AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        CurrPage.Update(false);
        Log.Add('A:updated ' + Rec."No.");
        if AfterUpdate then
            SetGroupFilter(NewFilter, Group);
        Log.Add('A:done ' + Rec."No.");
        if Log.GetMode() = 88915 then
            Log.Add('A:g0 ' + Rec.GetFilter("Group Code"));
    end;

    local procedure SetGroupFilter(NewFilter: Code[20]; Group: Integer)
    begin
        Rec.FilterGroup(Group);
        if NewFilter = '' then
            Rec.SetRange("Group Code")
        else
            Rec.SetRange("Group Code", NewFilter);
        Rec.FilterGroup(0);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;
}

// local object: the page shape is what the RTU cells measure: a Worksheet, temporary source table, rows handed over with SetSource before RunModal, only OnAfterGetRecord, no OnFindRecord/OnNextRecord,
// a header field whose OnValidate filters Rec and calls CurrPage.Update(false) (GroupFilter) or Update(true) (GroupFilterSave), and an
// action that reads the rows of the view through Copy(Rec, true) (Copy(Rec) on the table page). Log (LT RZ Log Mgt): A:filter/done <key>, R:<key>, C:<key>, S:<rows>.
page 88916 "LT RZ Temp Ws GetRec"
{
    PageType = Worksheet;
    SourceTable = "LT RZ Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(GroupFilter; GroupFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(GroupFilter, false);
                    end;
                }
                field(GroupFilterSave; GroupFilterSave)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(GroupFilterSave, true);
                    end;
                }
            }
            repeater(Lines)
            {
                Editable = false;
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code") { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadRows)
            {
                ApplicationArea = All;
                Caption = 'Read Rows';

                trigger OnAction()
                var
                    Rows: Record "LT RZ Line" temporary;
                    Log: Codeunit "LT RZ Log Mgt";
                    Seen: Text;
                begin
                    Rows.Copy(Rec, true);
                    if Rows.FindSet() then
                        repeat
                            Seen += Rows."No." + ',';
                        until Rows.Next() = 0;
                    Log.Add('S:' + Seen);
                end;
            }
        }
    }

    var
        GroupFilter: Code[20];
        GroupFilterSave: Code[20];

    procedure SetSource(var Source: Record "LT RZ Line" temporary)
    begin
        Rec.Copy(Source, true);
    end;

    local procedure ApplyFilter(NewFilter: Code[20]; SaveRecord: Boolean)
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('A:filter ' + Rec."No.");
        if NewFilter = '' then
            Rec.SetRange("Group Code")
        else
            Rec.SetRange("Group Code", NewFilter);
        CurrPage.Update(SaveRecord);
        Log.Add('A:done ' + Rec."No.");
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}

// local object: the page shape is what the RTU cells measure: a Worksheet, temporary source table, rows handed over with SetSource before RunModal, OnAfterGetRecord and OnAfterGetCurrRecord, no OnFindRecord/OnNextRecord,
// a header field whose OnValidate filters Rec and calls CurrPage.Update(false) (GroupFilter) or Update(true) (GroupFilterSave), and an
// action that reads the rows of the view through Copy(Rec, true) (Copy(Rec) on the table page). Log (LT RZ Log Mgt): A:filter/done <key>, R:<key>, C:<key>, S:<rows>.
page 88917 "LT RZ Temp Ws Both"
{
    PageType = Worksheet;
    SourceTable = "LT RZ Line";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(GroupFilter; GroupFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(GroupFilter, false);
                    end;
                }
                field(GroupFilterSave; GroupFilterSave)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(GroupFilterSave, true);
                    end;
                }
            }
            repeater(Lines)
            {
                Editable = false;
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code") { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadRows)
            {
                ApplicationArea = All;
                Caption = 'Read Rows';

                trigger OnAction()
                var
                    Rows: Record "LT RZ Line" temporary;
                    Log: Codeunit "LT RZ Log Mgt";
                    Seen: Text;
                begin
                    Rows.Copy(Rec, true);
                    if Rows.FindSet() then
                        repeat
                            Seen += Rows."No." + ',';
                        until Rows.Next() = 0;
                    Log.Add('S:' + Seen);
                end;
            }
        }
    }

    var
        GroupFilter: Code[20];
        GroupFilterSave: Code[20];

    procedure SetSource(var Source: Record "LT RZ Line" temporary)
    begin
        Rec.Copy(Source, true);
    end;

    local procedure ApplyFilter(NewFilter: Code[20]; SaveRecord: Boolean)
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('A:filter ' + Rec."No.");
        if NewFilter = '' then
            Rec.SetRange("Group Code")
        else
            Rec.SetRange("Group Code", NewFilter);
        CurrPage.Update(SaveRecord);
        Log.Add('A:done ' + Rec."No.");
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('C:' + Rec."No.");
    end;
}

// local object: the page shape is what the RTU cells measure: a Worksheet, the table LT RZ Line itself, only OnAfterGetRecord, no OnFindRecord/OnNextRecord,
// a header field whose OnValidate filters Rec and calls CurrPage.Update(false) (GroupFilter) or Update(true) (GroupFilterSave), and an
// action that reads the rows of the view through Copy(Rec, true) (Copy(Rec) on the table page). Log (LT RZ Log Mgt): A:filter/done <key>, R:<key>, C:<key>, S:<rows>.
page 88918 "LT RZ Db Ws GetRec"
{
    PageType = Worksheet;
    SourceTable = "LT RZ Line";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(GroupFilter; GroupFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(GroupFilter, false);
                    end;
                }
                field(GroupFilterSave; GroupFilterSave)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        ApplyFilter(GroupFilterSave, true);
                    end;
                }
            }
            repeater(Lines)
            {
                Editable = false;
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Group Code"; Rec."Group Code") { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReadRows)
            {
                ApplicationArea = All;
                Caption = 'Read Rows';

                trigger OnAction()
                var
                    Rows: Record "LT RZ Line";
                    Log: Codeunit "LT RZ Log Mgt";
                    Seen: Text;
                begin
                    Rows.Copy(Rec);
                    if Rows.FindSet() then
                        repeat
                            Seen += Rows."No." + ',';
                        until Rows.Next() = 0;
                    Log.Add('S:' + Seen);
                end;
            }
        }
    }

    var
        GroupFilter: Code[20];
        GroupFilterSave: Code[20];

    local procedure ApplyFilter(NewFilter: Code[20]; SaveRecord: Boolean)
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('A:filter ' + Rec."No.");
        if NewFilter = '' then
            Rec.SetRange("Group Code")
        else
            Rec.SetRange("Group Code", NewFilter);
        CurrPage.Update(SaveRecord);
        Log.Add('A:done ' + Rec."No.");
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT RZ Log Mgt";
    begin
        Log.Add('R:' + Rec."No.");
    end;
}
