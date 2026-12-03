// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT PnG List (70135), LT PnG Card (70134), LT PnG Item (70130), LT PnG Log (70133)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles probes-needed.md rows 82 (TestPage: CurrPage.Update outside SetValue/action schedules no re-read; a list that loses its only row after an action without Update), 83 (the re-read keeps the client's unsaved edits) and 89 (a repeater row keeps the buffer OnAfterGetRecord left; xRec of such a row)
// Facts: trigger logs (AGR / AGCR) of open with and without CurrPage.Update in OnOpenPage, of modify / delete actions with and without Update, of an edited unsaved field followed by Update, of an OnAfterGetRecord buffer edit
// BC versions: 29 (27 and 28 by CI)

codeunit 70177 "LT PnG Refresh"
{
    Subtype = Test;
    TestPermissions = Disabled;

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

    local procedure QlRows(): Text
    var
        Row: Record "LT QL Act Row";
        Result: Text;
    begin
        if Row.FindSet() then
            repeat
                if Result <> '' then
                    Result += ' ';
                Result += Row."No." + ':' + Row.Name + ',' + Format(Row.Qty);
            until Row.Next() = 0;
        exit(Result);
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

    [Test]
    procedure QL_RecAssign_OtherChanged_ThenClose()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT QL Act List";
    begin
        SeedQlRows();
        List.OpenEdit();
        Observer.Observe('log-open', QlTake());
        List.TakeOtherChanged.Invoke();
        Observer.Observe('log-action', QlTake());
        Observer.Observe('shown-after-action', List.NoF.Value() + ',' + List.NameF.Value());
        Observer.Observe('stored-after-action', QlRows());
        Observer.Observe('close-ok', Format(TryCloseQlList(List)));
        Observer.ObserveError('close');
        Observer.Observe('log-close', QlTake());
        Observer.Observe('stored-after-close', QlRows());
        Observer.Expect('log-open', 'P.AGR(A,orig A);P.AGR(B,orig B);P.AGR(C,orig C);P.AGR(A,orig A);P.AGR(A,orig A);P.AGCR(A,orig A x=,)');
        Observer.Expect('log-action', 'P.AGR(A,orig A);ACT.end(B,changed B x=A,orig A);P.AGR(B,changed B);P.AGR(B,orig B);P.AGR(C,orig C);P.AGR(B,orig B);P.AGR(A,orig A);P.AGR(B,orig B);P.AGR(B,orig B);P.AGCR(B,orig B x=A,orig A)');
        Observer.Expect('shown-after-action', 'B,orig B');
        Observer.Expect('stored-after-action', 'A:orig A,1 B:orig B,2 C:orig C,3');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored-after-close', 'A:orig A,1 B:orig B,2 C:orig C,3');
        Observer.Verify();
    end;

    [Test]
    procedure QL_RecAssign_OtherChangedUpdate_ThenClose()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT QL Act List";
    begin
        SeedQlRows();
        List.OpenEdit();
        Observer.Observe('log-open', QlTake());
        List.TakeOtherChangedUpdate.Invoke();
        Observer.Observe('log-action', QlTake());
        Observer.Observe('shown-after-action', List.NoF.Value() + ',' + List.NameF.Value());
        Observer.Observe('stored-after-action', QlRows());
        Observer.Observe('close-ok', Format(TryCloseQlList(List)));
        Observer.ObserveError('close');
        Observer.Observe('log-close', QlTake());
        Observer.Observe('stored-after-close', QlRows());
        Observer.Expect('log-open', 'P.AGR(A,orig A);P.AGR(B,orig B);P.AGR(C,orig C);P.AGR(A,orig A);P.AGR(A,orig A);P.AGCR(A,orig A x=,)');
        Observer.Expect('log-action', 'P.AGR(A,orig A);ACT.end(B,changed B x=A,orig A);P.AGR(B,changed B);P.AGR(B,orig B);P.AGR(C,orig C);P.AGR(B,orig B);P.AGR(A,orig A);P.AGR(B,orig B);P.AGR(B,orig B);P.AGCR(B,orig B x=A,orig A)');
        Observer.Expect('shown-after-action', 'B,orig B');
        Observer.Expect('stored-after-action', 'A:orig A,1 B:orig B,2 C:orig C,3');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored-after-close', 'A:orig A,1 B:orig B,2 C:orig C,3');
        Observer.Verify();
    end;

    [Test]
    procedure QL_RecAssign_TempChanged_ThenClose()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT QL Act List";
    begin
        SeedQlRows();
        List.OpenEdit();
        Observer.Observe('log-open', QlTake());
        List.TakeTempChanged.Invoke();
        Observer.Observe('log-action', QlTake());
        Observer.Observe('shown-after-action', List.NoF.Value() + ',' + List.NameF.Value());
        Observer.Observe('stored-after-action', QlRows());
        Observer.Observe('close-ok', Format(TryCloseQlList(List)));
        Observer.ObserveError('close');
        Observer.Observe('log-close', QlTake());
        Observer.Observe('stored-after-close', QlRows());
        Observer.Expect('log-open', 'P.AGR(A,orig A);P.AGR(B,orig B);P.AGR(C,orig C);P.AGR(A,orig A);P.AGR(A,orig A);P.AGCR(A,orig A x=,)');
        Observer.Expect('log-action', 'P.AGR(A,orig A);ACT.end(B,temp B x=A,orig A);P.AGR(B,temp B);P.AGR(B,orig B);P.AGR(C,orig C);P.AGR(B,orig B);P.AGR(A,orig A);P.AGR(B,orig B);P.AGR(B,orig B);P.AGCR(B,orig B x=A,orig A)');
        Observer.Expect('shown-after-action', 'B,orig B');
        Observer.Expect('stored-after-action', 'A:orig A,1 B:orig B,2 C:orig C,3');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored-after-close', 'A:orig A,1 B:orig B,2 C:orig C,3');
        Observer.Verify();
    end;

    [Test]
    procedure QL_RecAssign_OtherUnchanged_ThenClose()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT QL Act List";
    begin
        SeedQlRows();
        List.OpenEdit();
        Observer.Observe('log-open', QlTake());
        List.TakeOtherUnchanged.Invoke();
        Observer.Observe('log-action', QlTake());
        Observer.Observe('shown-after-action', List.NoF.Value() + ',' + List.NameF.Value());
        Observer.Observe('stored-after-action', QlRows());
        Observer.Observe('close-ok', Format(TryCloseQlList(List)));
        Observer.ObserveError('close');
        Observer.Observe('log-close', QlTake());
        Observer.Observe('stored-after-close', QlRows());
        Observer.Expect('log-open', 'P.AGR(A,orig A);P.AGR(B,orig B);P.AGR(C,orig C);P.AGR(A,orig A);P.AGR(A,orig A);P.AGCR(A,orig A x=,)');
        Observer.Expect('log-action', 'P.AGR(A,orig A);ACT.end(B,orig B x=A,orig A);P.AGR(B,orig B);P.AGR(B,orig B);P.AGR(C,orig C);P.AGR(B,orig B);P.AGR(A,orig A);P.AGR(B,orig B);P.AGR(B,orig B);P.AGCR(B,orig B x=A,orig A)');
        Observer.Expect('shown-after-action', 'B,orig B');
        Observer.Expect('stored-after-action', 'A:orig A,1 B:orig B,2 C:orig C,3');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored-after-close', 'A:orig A,1 B:orig B,2 C:orig C,3');
        Observer.Verify();
    end;

    [Test]
    procedure QL_RecAssign_OwnRowChanged_ThenClose()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT QL Act List";
    begin
        SeedQlRows();
        List.OpenEdit();
        Observer.Observe('log-open', QlTake());
        List.ChangeOwnRow.Invoke();
        Observer.Observe('log-action', QlTake());
        Observer.Observe('shown-after-action', List.NoF.Value() + ',' + List.NameF.Value());
        Observer.Observe('stored-after-action', QlRows());
        Observer.Observe('close-ok', Format(TryCloseQlList(List)));
        Observer.ObserveError('close');
        Observer.Observe('log-close', QlTake());
        Observer.Observe('stored-after-close', QlRows());
        Observer.Expect('log-open', 'P.AGR(A,orig A);P.AGR(B,orig B);P.AGR(C,orig C);P.AGR(A,orig A);P.AGR(A,orig A);P.AGCR(A,orig A x=,)');
        Observer.Expect('log-action', 'P.AGR(A,orig A);ACT.end(A,own changed x=A,orig A);P.AGR(A,own changed);P.MODR(A,own changed x=A,orig A);T.MOD(A,own changed x=A,orig A);P.AGR(A,own changed);P.AGR(B,orig B);P.AGR(C,orig C);P.AGR(A,own changed);P.AGR(A,own changed);P.AGCR(A,own changed x=A,own changed)');
        Observer.Expect('shown-after-action', 'A,own changed');
        Observer.Expect('stored-after-action', 'A:own changed,1 B:orig B,2 C:orig C,3');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored-after-close', 'A:own changed,1 B:orig B,2 C:orig C,3');
        Observer.Verify();
    end;

    [Test]
    procedure QL_RecAssign_OtherChanged_CloseInAction()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT QL Act List";
    begin
        SeedQlRows();
        List.OpenEdit();
        QlTake();
        List.TakeOtherChangedClose.Invoke();
        Observer.Observe('log-action', QlTake());
        Observer.Observe('stored-after-action', QlRows());
        Observer.Observe('close-ok', Format(TryCloseQlList(List)));
        Observer.ObserveError('close');
        Observer.Observe('log-close', QlTake());
        Observer.Observe('stored-after-close', QlRows());
        Observer.Expect('log-action', 'P.AGR(A,orig A);P.AGR(A,orig A);ACT.end(A,orig A x=A,orig A);P.AGR(A,orig A)');
        Observer.Expect('stored-after-action', 'A:orig A,1 B:orig B,2 C:orig C,3');
        Observer.Expect('close-ok', 'No');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('log-close', '');
        Observer.Expect('stored-after-close', 'A:orig A,1 B:orig B,2 C:orig C,3');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryCloseQlList(var List: TestPage "LT QL Act List")
    begin
        List.Close();
    end;

    // ---- Writer QN (2026-10-21), al-runtime-rs PR 5594: CurrPage.Close() in a list action after `Rec := Other` on pages with OnQueryClosePage
    // and OnClosePage (Worksheet LT QN Close Sheet, List LT QN Close List; fixtures in PnGQlFixtures.al): the order of the close triggers and
    // the shown-row read back, Rec and xRec in each; also opened with Page.RunModal and closed from the action inside a ModalPageHandler. ----
    // Probed by corpus CI on BC 29.0 (batch run 39595069689); 27.5 and 28.5 by the final check.
    // Results: with CurrPage.Close() in the action the shown row is read back (OnAfterGetRecord) BEFORE the close triggers, so
    // OnQueryClosePage (CloseAction OK, or LookupCancel under Page.RunModal) and then OnClosePage see the shown row as Rec and xRec; then the
    // action goes on with Rec the shown row, and one more OnAfterGetRecord follows. Nothing is stored, also when the action changed a field of
    // its own row before Close (no OnModifyRecord). Worksheet and List alike; Page.RunModal returns LookupCancel and leaves the record var on
    // the first row. Without Close in the action, a later TestPage.Close() runs the close triggers on the other row with its stored values.

    [Test]
    procedure QN_CloseQ_WarmUp()
    var
        Sheet: TestPage "LT QN Close Sheet";
        List: TestPage "LT QN Close List";
    begin
        SeedQlRows();
        if TryOpenQnSheet(Sheet) then
            if TryCloseQnSheet(Sheet) then;
        if TryOpenQnList(List) then
            if TryCloseQnList(List) then;
        ClearLastError();
    end;

    // Opens and closes each new page once before the asserted tests (see QL_RecAssign_WarmUp: a first Close of a freshly published page once
    // failed on BC 28.5 with 'The page definition has changed'). The close triggers log, which fails inside a TryFunction; nothing is asserted.
    [TryFunction]
    local procedure TryOpenQnSheet(var Sheet: TestPage "LT QN Close Sheet")
    begin
        Sheet.OpenView();
    end;

    [TryFunction]
    local procedure TryCloseQnSheet(var Sheet: TestPage "LT QN Close Sheet")
    begin
        Sheet.Close();
    end;

    [TryFunction]
    local procedure TryOpenQnList(var List: TestPage "LT QN Close List")
    begin
        List.OpenView();
    end;

    [TryFunction]
    local procedure TryCloseQnList(var List: TestPage "LT QN Close List")
    begin
        List.Close();
    end;

    [Test]
    procedure QN_CloseQ_Sheet_OtherChanged_CloseInAction()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT QN Close Sheet";
    begin
        SeedQlRows();
        List.OpenEdit();
        Observer.Observe('log-open', QlTake());
        List.TakeOtherChangedClose.Invoke();
        Observer.Observe('log-action', QlTake());
        Observer.Observe('stored-after-action', QlRows());
        asserterror List.Close();
        Observer.ObserveError('close');
        Observer.Expect('log-open', 'P.AGR(A,orig A);P.AGR(B,orig B);P.AGR(C,orig C);P.AGR(A,orig A);P.AGR(A,orig A);P.AGCR(A,orig A x=,)');
        Observer.Expect('log-action', 'P.AGR(A,orig A);P.AGR(A,orig A);P.QCP(A,orig A x=A,orig A a=OK);P.CP(A,orig A x=A,orig A);ACT.end(A,orig A x=A,orig A);P.AGR(A,orig A)');
        Observer.Expect('stored-after-action', 'A:orig A,1 B:orig B,2 C:orig C,3');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure QN_CloseQ_Sheet_OtherUnchanged_CloseInAction()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT QN Close Sheet";
    begin
        SeedQlRows();
        List.OpenEdit();
        Observer.Observe('log-open', QlTake());
        List.TakeOtherUnchangedClose.Invoke();
        Observer.Observe('log-action', QlTake());
        Observer.Observe('stored-after-action', QlRows());
        asserterror List.Close();
        Observer.ObserveError('close');
        Observer.Expect('log-open', 'P.AGR(A,orig A);P.AGR(B,orig B);P.AGR(C,orig C);P.AGR(A,orig A);P.AGR(A,orig A);P.AGCR(A,orig A x=,)');
        Observer.Expect('log-action', 'P.AGR(A,orig A);P.AGR(A,orig A);P.QCP(A,orig A x=A,orig A a=OK);P.CP(A,orig A x=A,orig A);ACT.end(A,orig A x=A,orig A);P.AGR(A,orig A)');
        Observer.Expect('stored-after-action', 'A:orig A,1 B:orig B,2 C:orig C,3');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure QN_CloseQ_Sheet_TempChanged_CloseInAction()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT QN Close Sheet";
    begin
        SeedQlRows();
        List.OpenEdit();
        Observer.Observe('log-open', QlTake());
        List.TakeTempChangedClose.Invoke();
        Observer.Observe('log-action', QlTake());
        Observer.Observe('stored-after-action', QlRows());
        asserterror List.Close();
        Observer.ObserveError('close');
        Observer.Expect('log-open', 'P.AGR(A,orig A);P.AGR(B,orig B);P.AGR(C,orig C);P.AGR(A,orig A);P.AGR(A,orig A);P.AGCR(A,orig A x=,)');
        Observer.Expect('log-action', 'P.AGR(A,orig A);P.AGR(A,orig A);P.QCP(A,orig A x=A,orig A a=OK);P.CP(A,orig A x=A,orig A);ACT.end(A,orig A x=A,orig A);P.AGR(A,orig A)');
        Observer.Expect('stored-after-action', 'A:orig A,1 B:orig B,2 C:orig C,3');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure QN_CloseQ_Sheet_OwnRowChanged_CloseInAction()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT QN Close Sheet";
    begin
        SeedQlRows();
        List.OpenEdit();
        Observer.Observe('log-open', QlTake());
        List.ChangeOwnRowClose.Invoke();
        Observer.Observe('log-action', QlTake());
        Observer.Observe('stored-after-action', QlRows());
        asserterror List.Close();
        Observer.ObserveError('close');
        Observer.Expect('log-open', 'P.AGR(A,orig A);P.AGR(B,orig B);P.AGR(C,orig C);P.AGR(A,orig A);P.AGR(A,orig A);P.AGCR(A,orig A x=,)');
        Observer.Expect('log-action', 'P.AGR(A,orig A);P.QCP(A,orig A x=A,orig A a=OK);P.CP(A,orig A x=A,orig A);ACT.end(A,orig A x=A,orig A);P.AGR(A,orig A)');
        Observer.Expect('stored-after-action', 'A:orig A,1 B:orig B,2 C:orig C,3');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure QN_CloseQ_Sheet_NoChange_CloseInAction()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT QN Close Sheet";
    begin
        SeedQlRows();
        List.OpenEdit();
        Observer.Observe('log-open', QlTake());
        List.CloseOnly.Invoke();
        Observer.Observe('log-action', QlTake());
        Observer.Observe('stored-after-action', QlRows());
        asserterror List.Close();
        Observer.ObserveError('close');
        Observer.Expect('log-open', 'P.AGR(A,orig A);P.AGR(B,orig B);P.AGR(C,orig C);P.AGR(A,orig A);P.AGR(A,orig A);P.AGCR(A,orig A x=,)');
        Observer.Expect('log-action', 'P.AGR(A,orig A);P.QCP(A,orig A x=A,orig A a=OK);P.CP(A,orig A x=A,orig A);ACT.end(A,orig A x=A,orig A);P.AGR(A,orig A)');
        Observer.Expect('stored-after-action', 'A:orig A,1 B:orig B,2 C:orig C,3');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure QN_CloseQ_Sheet_OtherChanged_ThenTestPageClose()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT QN Close Sheet";
    begin
        SeedQlRows();
        List.OpenEdit();
        QlTake();
        List.TakeOtherChanged.Invoke();
        Observer.Observe('log-action', QlTake());
        List.Close();
        Observer.Observe('log-close', QlTake());
        Observer.Observe('stored-after-close', QlRows());
        Observer.Expect('log-action', 'P.AGR(A,orig A);ACT.end(B,changed B x=A,orig A);P.AGR(B,changed B);P.AGR(B,orig B);P.AGR(C,orig C);P.AGR(B,orig B);P.AGR(A,orig A);P.AGR(B,orig B);P.AGR(B,orig B);P.AGCR(B,orig B x=A,orig A)');
        Observer.Expect('log-close', 'P.QCP(B,orig B x=B,orig B a=OK);P.CP(B,orig B x=B,orig B)');
        Observer.Expect('stored-after-close', 'A:orig A,1 B:orig B,2 C:orig C,3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('QnCloseSheetOtherChangedHandler')]
    procedure QN_CloseQ_Sheet_RunModal_OtherChanged_CloseInAction()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT QL Act Row";
        Result: Action;
    begin
        SeedQlRows();
        Result := Page.RunModal(Page::"LT QN Close Sheet", Row);
        Observer.Observe('run-modal-result', Format(Result));
        Observer.Observe('row-after', Row."No." + ',' + Row.Name);
        Observer.Observe('log', QlTake());
        Observer.Observe('stored-after', QlRows());
        Observer.Expect('run-modal-result', 'LookupCancel');
        Observer.Expect('row-after', 'A,orig A');
        Observer.Expect('log', 'P.AGR(A,orig A);P.AGR(B,orig B);P.AGR(C,orig C);P.AGR(A,orig A);P.AGR(A,orig A);P.AGCR(A,orig A x=,);MPH.in;P.AGR(A,orig A);P.AGR(A,orig A);P.QCP(A,orig A x=A,orig A a=LookupCancel);P.CP(A,orig A x=A,orig A);ACT.end(A,orig A x=A,orig A);P.AGR(A,orig A);MPH.out');
        Observer.Expect('stored-after', 'A:orig A,1 B:orig B,2 C:orig C,3');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure QnCloseSheetOtherChangedHandler(var List: TestPage "LT QN Close Sheet")
    var
        Log: Codeunit "LT PnG Log";
    begin
        Log.Add('MPH.in');
        List.TakeOtherChangedClose.Invoke();
        Log.Add('MPH.out');
    end;

    [Test]
    procedure QN_CloseQ_List_OtherChanged_CloseInAction()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT QN Close List";
    begin
        SeedQlRows();
        List.OpenEdit();
        Observer.Observe('log-open', QlTake());
        List.TakeOtherChangedClose.Invoke();
        Observer.Observe('log-action', QlTake());
        Observer.Observe('stored-after-action', QlRows());
        asserterror List.Close();
        Observer.ObserveError('close');
        Observer.Expect('log-open', 'P.AGR(A,orig A);P.AGR(B,orig B);P.AGR(C,orig C);P.AGR(A,orig A);P.AGR(A,orig A);P.AGCR(A,orig A x=,)');
        Observer.Expect('log-action', 'P.AGR(A,orig A);P.AGR(A,orig A);P.QCP(A,orig A x=A,orig A a=OK);P.CP(A,orig A x=A,orig A);ACT.end(A,orig A x=A,orig A);P.AGR(A,orig A)');
        Observer.Expect('stored-after-action', 'A:orig A,1 B:orig B,2 C:orig C,3');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure QN_CloseQ_List_OwnRowChanged_CloseInAction()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT QN Close List";
    begin
        SeedQlRows();
        List.OpenEdit();
        Observer.Observe('log-open', QlTake());
        List.ChangeOwnRowClose.Invoke();
        Observer.Observe('log-action', QlTake());
        Observer.Observe('stored-after-action', QlRows());
        asserterror List.Close();
        Observer.ObserveError('close');
        Observer.Expect('log-open', 'P.AGR(A,orig A);P.AGR(B,orig B);P.AGR(C,orig C);P.AGR(A,orig A);P.AGR(A,orig A);P.AGCR(A,orig A x=,)');
        Observer.Expect('log-action', 'P.AGR(A,orig A);P.QCP(A,orig A x=A,orig A a=OK);P.CP(A,orig A x=A,orig A);ACT.end(A,orig A x=A,orig A);P.AGR(A,orig A)');
        Observer.Expect('stored-after-action', 'A:orig A,1 B:orig B,2 C:orig C,3');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure QN_CloseQ_List_NoChange_CloseInAction()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT QN Close List";
    begin
        SeedQlRows();
        List.OpenEdit();
        Observer.Observe('log-open', QlTake());
        List.CloseOnly.Invoke();
        Observer.Observe('log-action', QlTake());
        Observer.Observe('stored-after-action', QlRows());
        asserterror List.Close();
        Observer.ObserveError('close');
        Observer.Expect('log-open', 'P.AGR(A,orig A);P.AGR(B,orig B);P.AGR(C,orig C);P.AGR(A,orig A);P.AGR(A,orig A);P.AGCR(A,orig A x=,)');
        Observer.Expect('log-action', 'P.AGR(A,orig A);P.QCP(A,orig A x=A,orig A a=OK);P.CP(A,orig A x=A,orig A);ACT.end(A,orig A x=A,orig A);P.AGR(A,orig A)');
        Observer.Expect('stored-after-action', 'A:orig A,1 B:orig B,2 C:orig C,3');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Verify();
    end;

    [Test]
    procedure QN_CloseQ_List_OtherChanged_ThenTestPageClose()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT QN Close List";
    begin
        SeedQlRows();
        List.OpenEdit();
        QlTake();
        List.TakeOtherChanged.Invoke();
        Observer.Observe('log-action', QlTake());
        List.Close();
        Observer.Observe('log-close', QlTake());
        Observer.Observe('stored-after-close', QlRows());
        Observer.Expect('log-action', 'P.AGR(A,orig A);ACT.end(B,changed B x=A,orig A);P.AGR(B,changed B);P.AGR(B,orig B);P.AGR(C,orig C);P.AGR(B,orig B);P.AGR(A,orig A);P.AGR(B,orig B);P.AGR(B,orig B);P.AGCR(B,orig B x=A,orig A)');
        Observer.Expect('log-close', 'P.QCP(B,orig B x=B,orig B a=OK);P.CP(B,orig B x=B,orig B)');
        Observer.Expect('stored-after-close', 'A:orig A,1 B:orig B,2 C:orig C,3');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('QnCloseListOtherChangedHandler')]
    procedure QN_CloseQ_List_RunModal_OtherChanged_CloseInAction()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT QL Act Row";
        Result: Action;
    begin
        SeedQlRows();
        Result := Page.RunModal(Page::"LT QN Close List", Row);
        Observer.Observe('run-modal-result', Format(Result));
        Observer.Observe('row-after', Row."No." + ',' + Row.Name);
        Observer.Observe('log', QlTake());
        Observer.Observe('stored-after', QlRows());
        Observer.Expect('run-modal-result', 'LookupCancel');
        Observer.Expect('row-after', 'A,orig A');
        Observer.Expect('log', 'P.AGR(A,orig A);P.AGR(B,orig B);P.AGR(C,orig C);P.AGR(A,orig A);P.AGR(A,orig A);P.AGCR(A,orig A x=,);MPH.in;P.AGR(A,orig A);P.AGR(A,orig A);P.QCP(A,orig A x=A,orig A a=LookupCancel);P.CP(A,orig A x=A,orig A);ACT.end(A,orig A x=A,orig A);P.AGR(A,orig A);MPH.out');
        Observer.Expect('stored-after', 'A:orig A,1 B:orig B,2 C:orig C,3');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure QnCloseListOtherChangedHandler(var List: TestPage "LT QN Close List")
    var
        Log: Codeunit "LT PnG Log";
    begin
        Log.Add('MPH.in');
        List.TakeOtherChangedClose.Invoke();
        Log.Add('MPH.out');
    end;
}
