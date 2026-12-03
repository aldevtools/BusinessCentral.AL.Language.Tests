// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT PnG List (70135), LT PnG Card (70134), LT PnG Item (70130), LT PnG Log (70133)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles probes-needed.md rows 82 (TestPage: CurrPage.Update outside SetValue/action schedules no re-read; a list that loses its only row after an action without Update), 83 (the re-read keeps the client's unsaved edits) and 89 (a repeater row keeps the buffer OnAfterGetRecord left; xRec of such a row)
// Facts: trigger logs (AGR / AGCR) of open with and without CurrPage.Update in OnOpenPage, of modify / delete actions with and without Update, of an edited unsaved field followed by Update, of an OnAfterGetRecord buffer edit
// BC versions: 29 (27 and 28 by CI)

codeunit 56877 "LT PnG Refresh General"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed(Rows: Integer)
    var
        Item: Record "LT PnG Item";
        i: Integer;
    begin
        Item.DeleteAll();
        for i := 1 to Rows do begin
            Item.Init();
            Item."No." := 'U' + Format(i);
            Item.Name := 'Upd ' + Format(i);
            Item.Qty := i;
            Item.Insert();
        end;
    end;

    [Test]
    procedure ListOpenWithAndWithoutUpdateInOnOpenPage()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT PnG Log";
        List: TestPage "LT PnG List";
    begin
        Seed(3);
        Log.Reset();
        List.OpenView();
        Observer.Observe('plain-open', Log.Dump());
        List.Close();
        Log.Reset();
        Log.SetFlag('ListUpdateInOpen', true);
        List.OpenView();
        Observer.Observe('update-in-open', Log.Dump());
        List.Close();
        Log.SetFlag('ListUpdateInOpen', false);
        Observer.Expect('plain-open', 'List.OnInit;List.OnOpenPage;List.AGR(U1,Upd 1);List.AGR(U2,Upd 2);List.AGR(U3,Upd 3);List.AGR(U1,Upd 1);List.AGR(U1,Upd 1);List.AGCR(U1,)');
        Observer.Expect('update-in-open', 'List.OnInit;List.OnOpenPage;List.AGR(U1,Upd 1);List.AGR(U2,Upd 2);List.AGR(U3,Upd 3);List.AGR(U1,Upd 1);List.AGR(U1,Upd 1);List.AGCR(U1,)');
        Observer.Verify();
    end;

    [Test]
    procedure CardOpenWithAndWithoutUpdateInOnOpenPage()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT PnG Log";
        Card: TestPage "LT PnG Card";
    begin
        Seed(2);
        Log.Reset();
        Card.OpenView();
        Observer.Observe('plain-open', Log.Dump());
        Card.Close();
        Log.Reset();
        Log.SetFlag('CardUpdateInOpen', true);
        Card.OpenView();
        Observer.Observe('update-in-open', Log.Dump());
        Card.Close();
        Log.SetFlag('CardUpdateInOpen', false);
        Observer.Expect('plain-open', 'Card.OnInit;Card.OnOpenPage;Card.AGR(U1,Upd 1);Card.AGCR(U1,Upd 1)');
        Observer.Expect('update-in-open', 'Card.OnInit;Card.OnOpenPage;Card.AGR(U1,Upd 1);Card.AGCR(U1,Upd 1)');
        Observer.Verify();
    end;

    [Test]
    procedure ListLosesOneOfTwoRowsWithoutUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT PnG Log";
        List: TestPage "LT PnG List";
    begin
        Seed(2);
        List.OpenEdit();
        List.GoToKey('U1');
        Log.Reset();
        List.DeleteNoUpdate.Invoke();
        Observer.Observe('current-after', List.NoCtl.Value());
        Observer.Observe('first', Format(List.First()));
        Observer.Observe('first-no', List.NoCtl.Value());
        Observer.Observe('next', Format(List.Next()));
        Observer.Observe('log', Log.Dump());
        List.Close();
        Observer.Expect('current-after', 'U2');
        Observer.Expect('first', 'Yes');
        Observer.Expect('first-no', 'U2');
        Observer.Expect('next', 'Yes');
        Observer.Expect('log', 'List.AGR(U1,Upd 1);List.AGR(U2,Upd 2);List.AGR(U2,Upd 2);List.AGCR(U2,U1);List.AGR(U2,Upd 2);List.AGR(U2,Upd 2);List.AGCR(U2,U2);List.OnNewRecord;List.AGCR(,)');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateKeepsUnsavedEditOfTheRow()
    var
        Observer: Codeunit "Probe Observer";
        Item: Record "LT PnG Item";
        Log: Codeunit "LT PnG Log";
        Card: TestPage "LT PnG Card";
    begin
        Seed(2);
        Card.OpenEdit();
        Log.Reset();
        Card.NameCtl.SetValue('Edited by client');
        Observer.Observe('log-after-setvalue', Log.Dump());
        Item.Get('U1');
        Observer.Observe('stored-after-setvalue', Item.Name);
        Log.Reset();
        Card.UpdateOnly.Invoke();
        Observer.Observe('name-after-update', Card.NameCtl.Value());
        Observer.Observe('log-after-update', Log.Dump());
        Item.Get('U1');
        Observer.Observe('stored-after-update', Item.Name);
        Card.Close();
        Item.Get('U1');
        Observer.Observe('stored-after-close', Item.Name);
        Observer.Expect('log-after-setvalue', 'TblVal(U1,Edited by client)');
        Observer.Expect('stored-after-setvalue', 'Upd 1');
        Observer.Expect('name-after-update', 'Edited by client');
        Observer.Expect('log-after-update', 'Card.AGR(U1,Edited by client);Card.AGR(U1,Edited by client);Card.AGR(U1,Edited by client);Card.AGCR(U1,Edited by client)');
        Observer.Expect('stored-after-update', 'Edited by client');
        Observer.Expect('stored-after-close', 'Edited by client');
        Observer.Verify();
    end;

    [Test]
    procedure UpdateWithSaveKeepsEditOfTheRow()
    var
        Observer: Codeunit "Probe Observer";
        Item: Record "LT PnG Item";
        Log: Codeunit "LT PnG Log";
        Card: TestPage "LT PnG Card";
    begin
        Seed(2);
        Card.OpenEdit();
        Card.QtyCtl.SetValue(77);
        Log.Reset();
        Card.UpdateAndSave.Invoke();
        Observer.Observe('qty-after-update', Card.QtyCtl.Value());
        Item.Get('U1');
        Observer.Observe('stored-qty-after-update', Format(Item.Qty));
        Observer.Observe('log', Log.Dump());
        Card.Close();
        Observer.Expect('qty-after-update', '77');
        Observer.Expect('stored-qty-after-update', '77');
        Observer.Expect('log', 'Card.AGR(U1,Upd 1);Card.AGR(U1,Upd 1);Card.AGR(U1,Upd 1);Card.AGCR(U1,Upd 1)');
        Observer.Verify();
    end;

    [Test]
    procedure BufferEditOfOnAfterGetRecordOnAList()
    var
        Observer: Codeunit "Probe Observer";
        Item: Record "LT PnG Item";
        Log: Codeunit "LT PnG Log";
        List: TestPage "LT PnG List";
    begin
        Seed(3);
        Log.SetFlag('ListBufferEdit', true);
        Log.Reset();
        List.OpenView();
        Observer.Observe('first-name', List.NameCtl.Value());
        Observer.Observe('open-log', Log.Dump());
        Observer.Observe('next', Format(List.Next()));
        Observer.Observe('second-name', List.NameCtl.Value());
        Item.Get('U2');
        Observer.Observe('stored-second-name', Item.Name);
        Item.Name := 'Changed elsewhere';
        Item.Modify();
        Log.Reset();
        Observer.Observe('goto-first', Format(List.GoToKey('U1')));
        Observer.Observe('goto-first-name', List.NameCtl.Value());
        Observer.Observe('goto-log', Log.Dump());
        Log.Reset();
        Observer.Observe('goto-second', Format(List.GoToKey('U2')));
        Observer.Observe('second-name-after-change', List.NameCtl.Value());
        Observer.Observe('second-log', Log.Dump());
        Log.SetFlag('ListBufferEdit', false);
        List.Close();
        Observer.Expect('first-name', 'Upd 1');
        Observer.Expect('open-log', 'List.OnInit;List.OnOpenPage;List.AGR(U1,Upd 1);List.AGR(U2,Upd 2);List.AGR(U3,Upd 3);List.AGR(U1,Upd 1);List.AGR(U1,Upd 1);List.AGCR(U1,)');
        Observer.Expect('next', 'Yes');
        Observer.Expect('second-name', 'Upd 2');
        Observer.Expect('stored-second-name', 'Upd 2');
        Observer.Expect('goto-first', 'Yes');
        Observer.Expect('goto-first-name', 'Upd 1');
        Observer.Expect('goto-log', 'List.AGR(U1,Upd 1);List.AGR(U1,Upd 1);List.AGCR(U1,U2)');
        Observer.Expect('goto-second', 'Yes');
        Observer.Expect('second-name-after-change', 'Changed elsewhere');
        Observer.Expect('second-log', 'List.AGR(U2,Changed elsewhere);List.AGR(U2,Changed elsewhere);List.AGCR(U2,U1)');
        Observer.Verify();
    end;

    [Test]
    procedure BufferEditOfOnAfterGetRecordOnACard()
    var
        Observer: Codeunit "Probe Observer";
        Item: Record "LT PnG Item";
        Log: Codeunit "LT PnG Log";
        Card: TestPage "LT PnG Card";
    begin
        Seed(1);
        Log.SetFlag('CardBufferEdit', true);
        Log.Reset();
        Card.OpenEdit();
        Observer.Observe('name', Card.NameCtl.Value());
        Observer.Observe('log', Log.Dump());
        Card.QtyCtl.SetValue(9);
        Item.Get('U1');
        Observer.Observe('stored-name', Item.Name);
        Observer.Observe('stored-qty', Format(Item.Qty));
        Observer.Observe('name-after-qty', Card.NameCtl.Value());
        Log.SetFlag('CardBufferEdit', false);
        Card.Close();
        Observer.Expect('name', 'Upd 1');
        Observer.Expect('log', 'Card.OnInit;Card.OnOpenPage;Card.AGR(U1,Upd 1);Card.AGCR(U1,Upd 1)');
        Observer.Expect('stored-name', 'Upd 1');
        Observer.Expect('stored-qty', '1');
        Observer.Expect('name-after-qty', 'Upd 1');
        Observer.Verify();
    end;

    // ---- Writer QL (2026-10-21), al-runtime-rs PR 387: a list action that puts another row into Rec (Rec := Other with changed fields),
    // then Close or the page stays open; a list filtered in filter group 2 to one template and batch that loses its only row to an action.
    // Fixtures: misc/lt-probes-needed-7/PnGQlFixtures.al. ----
    // Probed by corpus CI on BC 27.5, 28.5 and 29.0 (batch runs 39559542435, 39559572012, 39559599293; the same values on all three).
    // Results: after `Rec := Other` (another stored row, changed or not, or a temporary copy with changes) the list reads its rows again and
    // shows the other row with its STORED values; no OnModifyRecord or OnModify runs, at once, on Next or on Close, and nothing is stored.
    // With CurrPage.Close() in the action, Rec is the shown row again after the Close call. A list filtered to one template and batch (filter
    // group 2 or 0, Worksheet or List) that loses its only row to an action (with or without CurrPage.Update) shows its blank line three
    // times: each time the client validates Template and Batch with the filter values, then runs OnNewRecord (Rec stamped, xRec stamped
    // too) and OnAfterGetCurrRecord; a value typed there is inserted at Close with Line No. 10000.

    local procedure SeedQlRows()
    var
        Row: Record "LT QL Act Row";
        Log: Codeunit "LT PnG Log";
    begin
        Row.DeleteAll();
        Row."No." := 'A';
        Row.Name := 'orig A';
        Row.Qty := 1;
        Row.Insert();
        Row."No." := 'B';
        Row.Name := 'orig B';
        Row.Qty := 2;
        Row.Insert();
        Row."No." := 'C';
        Row.Name := 'orig C';
        Row.Qty := 3;
        Row.Insert();
        Log.Reset();
    end;

    local procedure QlTake(): Text
    var
        Log: Codeunit "LT PnG Log";
        Result: Text;
    begin
        Result := Log.Dump();
        Log.Reset();
        exit(Result);
    end;

    // Opens and closes the list once before the asserted tests: on BC 28.5 the first Close of the freshly published page once failed with
    // 'The page definition has changed while opening the page, please try to re-open the page.' (batch run 39560986109; a tier metadata
    // flake, not page behavior). Nothing is asserted here.
    [Test]
    procedure QL_RecAssign_WarmUp()
    var
        List: TestPage "LT QL Act List";
    begin
        SeedQlRows();
        if TryOpenQlList(List) then
            if TryCloseQlList(List) then;
        ClearLastError();
    end;

    [TryFunction]
    local procedure TryOpenQlList(var List: TestPage "LT QL Act List")
    begin
        List.OpenEdit();
    end;

    [TryFunction]
    local procedure TryCloseQlList(var List: TestPage "LT QL Act List")
    begin
        List.Close();
    end;

    local procedure SeedQlJournal(WithOnlyRow: Boolean)
    var
        Line: Record "LT QL Jnl Line";
        Log: Codeunit "LT PnG Log";
    begin
        Line.DeleteAll();
        Line.Template := 'T1';
        Line.Batch := 'B2';
        Line."Line No." := 10000;
        Line.Descr := 'other batch';
        Line.Insert();
        Line.Template := 'T2';
        Line.Batch := 'B1';
        Line."Line No." := 10000;
        Line.Descr := 'other template';
        Line.Insert();
        if WithOnlyRow then begin
            Line.Template := 'T1';
            Line.Batch := 'B1';
            Line."Line No." := 10000;
            Line.Descr := 'only';
            Line.Insert();
        end;
        Log.Reset();
    end;

    local procedure QlJournal(): Text
    var
        Line: Record "LT QL Jnl Line";
        Result: Text;
    begin
        if Line.FindSet() then
            repeat
                if Result <> '' then
                    Result += ' ';
                Result += Line.Template + '/' + Line.Batch + '/' + Format(Line."Line No.") + ':' + Line.Descr;
            until Line.Next() = 0;
        exit(Result);
    end;

    [Test]
    procedure QL_Jnl_SheetFG2_OpenOnNoRow()
    var
        Observer: Codeunit "Probe Observer";
        Jnl: TestPage "LT QL Jnl Sheet FG2";
    begin
        SeedQlJournal(false);
        Jnl.OpenEdit();
        Observer.Observe('log-open', QlTake());
        Observer.Observe('shown-after-open', Jnl.TemplateF.Value() + '/' + Jnl.BatchF.Value() + '/' + Jnl.LineNoF.Value() + ':' + Jnl.DescrF.Value());
        Jnl.DescrF.SetValue('typed');
        Observer.Observe('log-typed', QlTake());
        Jnl.Close();
        Observer.Observe('log-close', QlTake());
        Observer.Observe('stored-after-close', QlJournal());
        Observer.Expect('log-open', 'T.Template.V(T1);T.Batch.V(B1);P.NEW(T1/B1/0 x=//0 below=Yes);P.AGCR(T1/B1/0 x=T1/B1/0);T.Template.V(T1);T.Batch.V(B1);P.NEW(T1/B1/0 x=//0 below=Yes);P.AGCR(T1/B1/0 x=T1/B1/0)');
        Observer.Expect('shown-after-open', 'T1/B1/0:');
        Observer.Expect('log-typed', '');
        Observer.Expect('log-close', 'P.INSR(T1/B1/10000,typed);T.INS(T1/B1/10000,typed)');
        Observer.Expect('stored-after-close', 'T1/B1/10000:typed T1/B2/10000:other batch T2/B1/10000:other template');
        Observer.Verify();
    end;


    // ---- al-runner issue 7288 (2026-11-08): a list of thirty rows (more than the twenty rows of the client's first window) with
    // OnAfterGetRecord and OnAfterGetCurrRecord and without OnFindRecord or OnNextRecord, walked with Next to a row inside or beyond the
    // first window; an action then puts another stored row into Rec with Rec.Get and does not call CurrPage.Update.
    // Fixtures: testpage/PnGBwFixtures.al (page LT BW List over ALT Shape 15). Log: G = OnAfterGetRecord, C = OnAfterGetCurrRecord
    // (with xRec), A = the end of the action (with xRec).
    // Observed by corpus CI on BC 29.0 (batch run 42454103250); the same values pass on 27.5, 28.5 and 29.0 (batch runs 42456505404,
    // 42456521814, 42456537405).
    // Results: how far the list was walked makes no difference. From R3, R20, R21, R25 and R30 the action that leaves R2 is followed by
    // the same reads (the row shown, the action, R2 as the action left it, then R2 to R21 from the table, R1 on the way back, R2 twice,
    // OnAfterGetCurrRecord with the row shown before as xRec) and the list stands on R2; Next and Previous then step from R2. A row
    // the action leaves near the end of the view is read forward to the last row, then back 20 rows from it (R24: R24 to R30, back
    // R23 to R4; R28: R28 to R30, back R27 to R8). From R3, leaving R28 (a row past the first window) reads R28 to R30 and runs
    // OnAfterGetCurrRecord once, then reads the list again from R28 the long way (OnAfterGetCurrRecord with xRec R28). On a view
    // filtered to R3..R30, leaving R2 (outside the filter) puts the list on R3, its first row, with no reads on the way back.
    // ----

    local procedure BwSeed()
    var
        Row: Record "ALT Shape 15";
        Log: Codeunit "LT PnG Log";
        RowId: Integer;
    begin
        Row.DeleteAll();
        for RowId := 1 to 30 do begin
            Row.Init();
            Row.Id := RowId;
            Row.Grp := 'R' + Format(RowId);
            Row.Insert();
        end;
        Log.Reset();
    end;

    local procedure BwWalk(var List: TestPage "LT BW List"; FromRow: Integer; ToRow: Integer)
    var
        Step: Integer;
    begin
        List.First();
        for Step := FromRow + 1 to ToRow do
            List.Next();
    end;

    // Opens and closes the list once before the asserted tests (a freshly published page once failed its first Close on BC 28.5, see
    // QL_RecAssign_WarmUp). Nothing is asserted here.
    [Test]
    procedure BW_WarmUp()
    var
        List: TestPage "LT BW List";
    begin
        BwSeed();
        if TryOpenBwList(List) then
            List.Close();
        ClearLastError();
    end;

    [TryFunction]
    local procedure TryOpenBwList(var List: TestPage "LT BW List")
    begin
        List.OpenEdit();
    end;

    // From R30, the last row of the view.
    [Test]
    procedure BW_GetRow2_FromRow30_LastRowOfView()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT BW List";
    begin
        BwSeed();
        List.OpenEdit();
        BwWalk(List, 1, 30);
        Observer.Observe('shown-before', List.NoF.Value());
        QlTake();
        List.GetRow2.Invoke();
        Observer.Observe('log-action', QlTake());
        Observer.Observe('shown-after-action', List.NoF.Value() + ',' + List.CellF.Value());
        Observer.Observe('next', Format(List.Next()));
        Observer.Observe('log-next', QlTake());
        Observer.Observe('shown-after-next', List.NoF.Value() + ',' + List.CellF.Value());
        Observer.Observe('previous', Format(List.Previous()));
        Observer.Observe('log-previous', QlTake());
        Observer.Observe('shown-after-previous', List.NoF.Value() + ',' + List.CellF.Value());
        List.Close();
        Observer.Observe('log-close', QlTake());
        Observer.Expect('shown-before', 'R30');
        Observer.Expect('log-action', 'G:R30;A:R2/x=R30;G:R2;G:R2;G:R3;G:R4;G:R5;G:R6;G:R7;G:R8;G:R9;G:R10;G:R11;G:R12;G:R13;G:R14;G:R15;G:R16;G:R17;G:R18;G:R19;G:R20;G:R21;G:R2;G:R1;G:R2;G:R2;C:R2/x=R30');
        Observer.Expect('shown-after-action', 'R2,cell of R2');
        Observer.Expect('next', 'Yes');
        Observer.Expect('log-next', 'G:R3;G:R3;C:R3/x=R2');
        Observer.Expect('shown-after-next', 'R3,cell of R3');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('log-previous', 'G:R2;G:R2;C:R2/x=R3');
        Observer.Expect('shown-after-previous', 'R2,cell of R2');
        Observer.Expect('log-close', '');
        Observer.Verify();
    end;

    // From R25, the action leaves R24, the row just above, which the window holds.
    [Test]
    procedure BW_GetRow24_FromRow25_RowAboveInWindow()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT BW List";
    begin
        BwSeed();
        List.OpenEdit();
        BwWalk(List, 1, 25);
        Observer.Observe('shown-before', List.NoF.Value());
        QlTake();
        List.GetRow24.Invoke();
        Observer.Observe('log-action', QlTake());
        Observer.Observe('shown-after-action', List.NoF.Value() + ',' + List.CellF.Value());
        Observer.Observe('next', Format(List.Next()));
        Observer.Observe('log-next', QlTake());
        Observer.Observe('shown-after-next', List.NoF.Value() + ',' + List.CellF.Value());
        Observer.Observe('previous', Format(List.Previous()));
        Observer.Observe('log-previous', QlTake());
        Observer.Observe('shown-after-previous', List.NoF.Value() + ',' + List.CellF.Value());
        List.Close();
        Observer.Observe('log-close', QlTake());
        Observer.Expect('shown-before', 'R25');
        Observer.Expect('log-action', 'G:R25;A:R24/x=R25;G:R24;G:R24;G:R25;G:R26;G:R27;G:R28;G:R29;G:R30;G:R24;G:R23;G:R22;G:R21;G:R20;G:R19;G:R18;G:R17;G:R16;G:R15;G:R14;G:R13;G:R12;G:R11;G:R10;G:R9;G:R8;G:R7;G:R6;G:R5;G:R4;G:R24;G:R24;C:R24/x=R25');
        Observer.Expect('shown-after-action', 'R24,cell of R24');
        Observer.Expect('next', 'Yes');
        Observer.Expect('log-next', 'G:R25;G:R25;C:R25/x=R24');
        Observer.Expect('shown-after-next', 'R25,cell of R25');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('log-previous', 'G:R24;G:R24;C:R24/x=R25');
        Observer.Expect('shown-after-previous', 'R24,cell of R24');
        Observer.Expect('log-close', '');
        Observer.Verify();
    end;

    // From R25, the action leaves R28, a row below.
    [Test]
    procedure BW_GetRow28_FromRow25_RowBelowInView()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT BW List";
    begin
        BwSeed();
        List.OpenEdit();
        BwWalk(List, 1, 25);
        Observer.Observe('shown-before', List.NoF.Value());
        QlTake();
        List.GetRow28.Invoke();
        Observer.Observe('log-action', QlTake());
        Observer.Observe('shown-after-action', List.NoF.Value() + ',' + List.CellF.Value());
        Observer.Observe('next', Format(List.Next()));
        Observer.Observe('log-next', QlTake());
        Observer.Observe('shown-after-next', List.NoF.Value() + ',' + List.CellF.Value());
        Observer.Observe('previous', Format(List.Previous()));
        Observer.Observe('log-previous', QlTake());
        Observer.Observe('shown-after-previous', List.NoF.Value() + ',' + List.CellF.Value());
        List.Close();
        Observer.Observe('log-close', QlTake());
        Observer.Expect('shown-before', 'R25');
        Observer.Expect('log-action', 'G:R25;A:R28/x=R25;G:R28;G:R28;G:R29;G:R30;G:R28;G:R27;G:R26;G:R25;G:R24;G:R23;G:R22;G:R21;G:R20;G:R19;G:R18;G:R17;G:R16;G:R15;G:R14;G:R13;G:R12;G:R11;G:R10;G:R9;G:R8;G:R28;G:R28;C:R28/x=R25');
        Observer.Expect('shown-after-action', 'R28,cell of R28');
        Observer.Expect('next', 'Yes');
        Observer.Expect('log-next', 'G:R29;G:R29;C:R29/x=R28');
        Observer.Expect('shown-after-next', 'R29,cell of R29');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('log-previous', 'G:R28;G:R28;C:R28/x=R29');
        Observer.Expect('shown-after-previous', 'R28,cell of R28');
        Observer.Expect('log-close', '');
        Observer.Verify();
    end;

    // A view filtered to R3..R30, from R25: the action leaves R2, a row outside the filter.
    [Test]
    procedure BW_Filtered_GetRow2_FromRow25_RowOutsideFilter()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT BW List";
    begin
        BwSeed();
        List.OpenEdit();
        List.Filter.SetFilter(Id, '3..30');
        BwWalk(List, 3, 25);
        Observer.Observe('shown-before', List.NoF.Value());
        QlTake();
        List.GetRow2.Invoke();
        Observer.Observe('log-action', QlTake());
        Observer.Observe('shown-after-action', List.NoF.Value() + ',' + List.CellF.Value());
        Observer.Observe('next', Format(List.Next()));
        Observer.Observe('log-next', QlTake());
        Observer.Observe('shown-after-next', List.NoF.Value() + ',' + List.CellF.Value());
        Observer.Observe('previous', Format(List.Previous()));
        Observer.Observe('log-previous', QlTake());
        Observer.Observe('shown-after-previous', List.NoF.Value() + ',' + List.CellF.Value());
        List.Close();
        Observer.Observe('log-close', QlTake());
        Observer.Expect('shown-before', 'R25');
        Observer.Expect('log-action', 'G:R25;A:R2/x=R25;G:R3;G:R3;G:R4;G:R5;G:R6;G:R7;G:R8;G:R9;G:R10;G:R11;G:R12;G:R13;G:R14;G:R15;G:R16;G:R17;G:R18;G:R19;G:R20;G:R21;G:R22;G:R3;G:R3;C:R3/x=R25');
        Observer.Expect('shown-after-action', 'R3,cell of R3');
        Observer.Expect('next', 'Yes');
        Observer.Expect('log-next', 'G:R4;G:R4;C:R4/x=R3');
        Observer.Expect('shown-after-next', 'R4,cell of R4');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('log-previous', 'G:R3;G:R3;C:R3/x=R4');
        Observer.Expect('shown-after-previous', 'R3,cell of R3');
        Observer.Expect('log-close', '');
        Observer.Verify();
    end;
}
