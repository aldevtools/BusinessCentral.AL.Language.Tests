// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); LT PnG List (70135), LT PnG Card (70134), LT PnG Item (70130), LT PnG Log (70133)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles probes-needed.md rows 82 (TestPage: CurrPage.Update outside SetValue/action schedules no re-read; a list that loses its only row after an action without Update), 83 (the re-read keeps the client's unsaved edits) and 89 (a repeater row keeps the buffer OnAfterGetRecord left; xRec of such a row)
// Facts: trigger logs (AGR / AGCR) of open with and without CurrPage.Update in OnOpenPage, of modify / delete actions with and without Update, of an edited unsaved field followed by Update, of an OnAfterGetRecord buffer edit
// BC versions: 29 (27 and 28 by CI)

codeunit 56880 "LT PnG Refresh Next"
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
    procedure QL_RecAssign_OtherChanged_StaysOpen_Next()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT QL Act List";
    begin
        SeedQlRows();
        List.OpenEdit();
        QlTake();
        List.TakeOtherChanged.Invoke();
        Observer.Observe('log-action', QlTake());
        Observer.Observe('next', Format(List.Next()));
        Observer.Observe('log-next', QlTake());
        Observer.Observe('shown-after-next', List.NoF.Value() + ',' + List.NameF.Value());
        Observer.Observe('stored-after-next', QlRows());
        Observer.Observe('first', Format(List.First()));
        Observer.Observe('log-first', QlTake());
        Observer.Observe('shown-after-first', List.NoF.Value() + ',' + List.NameF.Value());
        Observer.Observe('close-ok', Format(TryCloseQlList(List)));
        Observer.ObserveError('close');
        Observer.Observe('log-close', QlTake());
        Observer.Observe('stored-after-close', QlRows());
        Observer.Expect('log-action', 'P.AGR(A,orig A);ACT.end(B,changed B x=A,orig A);P.AGR(B,changed B);P.AGR(B,orig B);P.AGR(C,orig C);P.AGR(B,orig B);P.AGR(A,orig A);P.AGR(B,orig B);P.AGR(B,orig B);P.AGCR(B,orig B x=A,orig A)');
        Observer.Expect('next', 'Yes');
        Observer.Expect('log-next', 'P.AGR(C,orig C);P.AGR(C,orig C);P.AGCR(C,orig C x=B,orig B)');
        Observer.Expect('shown-after-next', 'C,orig C');
        Observer.Expect('stored-after-next', 'A:orig A,1 B:orig B,2 C:orig C,3');
        Observer.Expect('first', 'Yes');
        Observer.Expect('log-first', 'P.AGR(A,orig A);P.AGR(A,orig A);P.AGCR(A,orig A x=C,orig C)');
        Observer.Expect('shown-after-first', 'A,orig A');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored-after-close', 'A:orig A,1 B:orig B,2 C:orig C,3');
        Observer.Verify();
    end;

    [Test]
    procedure QL_RecAssign_TempChanged_StaysOpen_Next()
    var
        Observer: Codeunit "Probe Observer";
        List: TestPage "LT QL Act List";
    begin
        SeedQlRows();
        List.OpenEdit();
        QlTake();
        List.TakeTempChanged.Invoke();
        Observer.Observe('log-action', QlTake());
        Observer.Observe('next', Format(List.Next()));
        Observer.Observe('log-next', QlTake());
        Observer.Observe('shown-after-next', List.NoF.Value() + ',' + List.NameF.Value());
        Observer.Observe('stored-after-next', QlRows());
        Observer.Observe('first', Format(List.First()));
        Observer.Observe('log-first', QlTake());
        Observer.Observe('shown-after-first', List.NoF.Value() + ',' + List.NameF.Value());
        Observer.Observe('close-ok', Format(TryCloseQlList(List)));
        Observer.ObserveError('close');
        Observer.Observe('log-close', QlTake());
        Observer.Observe('stored-after-close', QlRows());
        Observer.Expect('log-action', 'P.AGR(A,orig A);ACT.end(B,temp B x=A,orig A);P.AGR(B,temp B);P.AGR(B,orig B);P.AGR(C,orig C);P.AGR(B,orig B);P.AGR(A,orig A);P.AGR(B,orig B);P.AGR(B,orig B);P.AGCR(B,orig B x=A,orig A)');
        Observer.Expect('next', 'Yes');
        Observer.Expect('log-next', 'P.AGR(C,orig C);P.AGR(C,orig C);P.AGCR(C,orig C x=B,orig B)');
        Observer.Expect('shown-after-next', 'C,orig C');
        Observer.Expect('stored-after-next', 'A:orig A,1 B:orig B,2 C:orig C,3');
        Observer.Expect('first', 'Yes');
        Observer.Expect('log-first', 'P.AGR(A,orig A);P.AGR(A,orig A);P.AGCR(A,orig A x=C,orig C)');
        Observer.Expect('shown-after-first', 'A,orig A');
        Observer.Expect('close-ok', 'Yes');
        Observer.Expect('close|text', '');
        Observer.Expect('close|code', '');
        Observer.Expect('log-close', '');
        Observer.Expect('stored-after-close', 'A:orig A,1 B:orig B,2 C:orig C,3');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryCloseQlList(var List: TestPage "LT QL Act List")
    begin
        List.Close();
    end;
}
