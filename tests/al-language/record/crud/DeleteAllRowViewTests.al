// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-deleteall-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the objects of DeleteAllRowViewObjects.al (62851-62855).
// local object: see DeleteAllRowViewObjects.al (the deleted table's own triggers, extension and subscribers are under test).
// Probe (al-runner issue 10441): what Rec holds in each row's OnDelete during DeleteAll(true) (filters, view, filter group, marks,
//   Count), and which rows DeleteAll(true) goes on to run and delete when a row's OnDelete (or a table extension's delete trigger, or
//   a delete event subscriber) changes Rec's view, moves Rec to another row, or changes, inserts or reads other rows. Rows are
//   1-4 with Grp 20, 30, 10, 40; a log line: D (row, Note, GetFilters at the start of OnDelete), V (GetView), G (FilterGroup and
//   the filters of group 2), C (Count), M (MarkedOnly, Mark), A (row, Note, GetFilters, GetView after the act); on "LT DRV Evt"
//   SB/EB/D/EA/SA (OnBeforeDeleteEvent, extension OnBeforeDelete, own OnDelete, extension OnAfterDelete, OnAfterDeleteEvent).
//   After the call: cf/cv (the caller's GetFilters/GetView), left (rows left in the table).
// Probe: measured on BC 27.5, 28.5 and 29.0 (BC on Linux, the corpus CI leg setup).
// Facts:
//   - Rec in each row's OnDelete carries the caller's view: the caller's filters (on the key, on Note), key and order (GetView:
//     SORTING(Grp) ORDER(Descending)), its filter group 2 filter in group 2 (Rec is in group 0, GetFilters there is empty), and
//     MarkedOnly with the row's mark (GetFilters shows "Marked: Yes"). Rows run in the caller's key and order (Grp descending: 2, 1,
//     3); rows outside the view are left. Count() in row 1's OnDelete counts the rows of the view with the current row (3).
//   - The loop goes on from Rec as the trigger left it: the next row is the one after Rec's current key value in Rec's current
//     filters, key and order, read from the table at that moment. SetRange("Entry No.", 1) in row 1 ends the loop (2, 3 left), on a
//     temporary record too; SetRange("Entry No.", 3) skips row 2 and runs row 3 (filter 3); SetFilter 1..9 under the caller's 1..2
//     runs and deletes row 3; Reset() or SetRange("Entry No.") under 1..2 deletes the whole table (rows 3, 4 run with no filter);
//     SetRange(Grp, 10) skips row 2 (Grp 30) and runs row 3 with "Entry No.: 1..3, Grp: 10"; SetCurrentKey(Grp) runs row 2 (Grp 30
//     after row 1's 20) and leaves row 3 (Grp 10); Ascending(false) in row 1, or Ascending(true) in row 3 under a descending caller,
//     ends the loop; Get(3) in row 1 makes the Delete remove row 3 (row 1 stays) and ends the loop (1, 2 left).
//   - Rows are read when the loop reaches them: row 2's Note changed by row 1's OnDelete through another record shows the new value
//     in row 2's OnDelete; a change that takes row 2 out of the caller's Note filter skips it (left); row 5 inserted inside the
//     caller's range by row 1's OnDelete is run and deleted.
//   - On a table with a table extension and delete event subscribers each row runs OnBeforeDeleteEvent (RunTrigger true), the
//     extension's OnBeforeDelete, the own OnDelete, the extension's OnAfterDelete, then OnAfterDeleteEvent, all on the same Rec
//     with the caller's filters; SetRange("Entry No.", 1) in any of them for row 1 shows in the later ones and ends the loop.
//   - The caller's record keeps its own filters and view after DeleteAll(true), whatever the triggers did to Rec.
//     DeleteAll(false) runs no OnDelete and deletes the rows of the caller's filter.
// Cells added beyond the issue: Ascending(true) in the first row under a descending caller (does the loop follow a direction
//   change both ways), and the no-act references on the temporary record and on the table with an extension and subscribers.
// Not measured: a view change in a row other than the first one to run (except Ascending(true) in the first under a descending
//   caller); FilterGroup, SetView, SetLoadFields, MarkedOnly or Mark changes in the trigger; Delete, Rename or Modify of Rec itself
//   in the trigger (DeleteAllSkipsDeleted.al deletes other rows); an error in the trigger; a temporary record with other acts;
//   tables of another app; ModifyAll.
// BC versions: 27, 28, 29

codeunit 62856 "LT DRV Row Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT DRV Log";

    local procedure Initialize()
    var
        Row: Record "LT DRV Row";
        Evt: Record "LT DRV Evt";
    begin
        Row.DeleteAll(false);
        Evt.DeleteAll(false);
        Log.Reset();
    end;

    // Rows 1..Count: Note ROW<n>, Grp 20, 30, 10, 40 (rows 1-4: the Grp order is 3, 1, 2, 4), no Mode.
    local procedure Seed(Count: Integer)
    var
        Row: Record "LT DRV Row";
        i: Integer;
    begin
        for i := 1 to Count do begin
            Row.Init();
            Row."Entry No." := i;
            Row.Note := 'ROW' + Format(i);
            Row.Grp := GrpOf(i);
            Row.Insert(false);
        end;
    end;

    local procedure GrpOf(No: Integer): Integer
    begin
        case No of
            1:
                exit(20);
            2:
                exit(30);
            3:
                exit(10);
        end;
        exit(No * 10);
    end;

    local procedure SetMode(No: Integer; NewMode: Code[20])
    var
        Row: Record "LT DRV Row";
    begin
        Row.Get(No);
        Row.Mode := NewMode;
        Row.Modify(false);
    end;

    local procedure SetNote(No: Integer; NewNote: Text[30])
    var
        Row: Record "LT DRV Row";
    begin
        Row.Get(No);
        Row.Note := NewNote;
        Row.Modify(false);
    end;

    local procedure ObserveLog(var Observer: Codeunit "Probe Observer")
    var
        i: Integer;
    begin
        Observer.Observe('lines', Format(Log.Count()));
        for i := 1 to Log.Count() do
            Observer.Observe('l' + Format(i), Log.Line(i));
    end;

    // The log, the caller's filters and view after the DeleteAll, and the rows left in the table (R is reset).
    local procedure ObserveRun(var Observer: Codeunit "Probe Observer"; var R: Record "LT DRV Row")
    var
        Left: Text;
    begin
        ObserveLog(Observer);
        Observer.Observe('cf', R.GetFilters());
        Observer.Observe('cv', R.GetView());
        R.Reset();
        if R.FindSet() then
            repeat
                Left += Format(R."Entry No.") + ';';
            until R.Next() = 0;
        Observer.Observe('left', Left);
    end;

    local procedure SeedEvt(Count: Integer; FirstMode: Code[20])
    var
        Evt: Record "LT DRV Evt";
        i: Integer;
    begin
        for i := 1 to Count do begin
            Evt.Init();
            Evt."Entry No." := i;
            Evt.Note := 'ROW' + Format(i);
            Evt.Grp := GrpOf(i);
            if i = 1 then
                Evt.Mode := FirstMode;
            Evt.Insert(false);
        end;
    end;

    // Rows 1-3 of "LT DRV Evt" (row 1 with FirstMode), DeleteAll(true) under SetRange 1..3.
    local procedure RunEvt(var Observer: Codeunit "Probe Observer"; FirstMode: Code[20])
    var
        Evt: Record "LT DRV Evt";
        Left: Text;
    begin
        SeedEvt(3, FirstMode);
        Log.Reset();
        Evt.SetRange("Entry No.", 1, 3);
        Evt.DeleteAll(true);
        ObserveLog(Observer);
        Observer.Observe('cf', Evt.GetFilters());
        Evt.Reset();
        if Evt.FindSet() then
            repeat
                Left += Format(Evt."Entry No.") + ';';
            until Evt.Next() = 0;
        Observer.Observe('left', Left);
    end;

    // Rows 1-3 (each row's Mode as given, row 4 when Count is 4), DeleteAll(true) under SetRange 1..3 or 1..ToNo.
    local procedure RunRange(var Observer: Codeunit "Probe Observer"; FromNo: Integer; ToNo: Integer)
    var
        R: Record "LT DRV Row";
    begin
        Log.Reset();
        R.SetRange("Entry No.", FromNo, ToNo);
        R.DeleteAll(true);
        ObserveRun(Observer, R);
    end;

    // 1. No act: what each row's OnDelete sees in Rec under the caller's SetRange on the key (row 4 outside it).
    [Test]
    procedure DeleteAllTrue_CallerKeyRange_RecCarriesCallerView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(4);
        SetMode(1, 'VIEW');
        SetMode(2, 'VIEW');
        SetMode(3, 'VIEW');
        SetMode(4, 'VIEW');
        RunRange(Observer, 1, 3);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..3');
        Observer.Expect('l2', 'V 1 VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('l3', 'D 2 n=ROW2 f=Entry No.: 1..3');
        Observer.Expect('l4', 'V 2 VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('l5', 'D 3 n=ROW3 f=Entry No.: 1..3');
        Observer.Expect('l6', 'V 3 VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('left', '4;');
        Observer.Verify();
    end;

    // 1. The same under a caller's SetFilter on Note (a non-key field), row 4 outside it.
    [Test]
    procedure DeleteAllTrue_CallerNoteFilter_RecCarriesCallerView()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT DRV Row";
    begin
        Initialize();
        Seed(4);
        SetMode(1, 'VIEW');
        SetMode(2, 'VIEW');
        SetMode(3, 'VIEW');
        SetMode(4, 'VIEW');
        SetNote(4, 'SKIP');
        Log.Reset();
        R.SetFilter(Note, 'ROW*');
        R.DeleteAll(true);
        ObserveRun(Observer, R);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Note: ROW*');
        Observer.Expect('l2', 'V 1 VERSION(1) SORTING(Entry No.) WHERE(Note=FILTER(ROW*))');
        Observer.Expect('l3', 'D 2 n=ROW2 f=Note: ROW*');
        Observer.Expect('l4', 'V 2 VERSION(1) SORTING(Entry No.) WHERE(Note=FILTER(ROW*))');
        Observer.Expect('l5', 'D 3 n=ROW3 f=Note: ROW*');
        Observer.Expect('l6', 'V 3 VERSION(1) SORTING(Entry No.) WHERE(Note=FILTER(ROW*))');
        Observer.Expect('cf', 'Note: ROW*');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Note=FILTER(ROW*))');
        Observer.Expect('left', '4;');
        Observer.Verify();
    end;

    // 1. The same under the caller's SetCurrentKey(Grp) and Ascending(false), SetRange 1..3: row order and Rec's view.
    [Test]
    procedure DeleteAllTrue_CallerKeyGrpDescending_RowsInCallerOrder()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT DRV Row";
    begin
        Initialize();
        Seed(4);
        SetMode(1, 'VIEW');
        SetMode(2, 'VIEW');
        SetMode(3, 'VIEW');
        SetMode(4, 'VIEW');
        Log.Reset();
        R.SetCurrentKey(Grp);
        R.Ascending(false);
        R.SetRange("Entry No.", 1, 3);
        R.DeleteAll(true);
        ObserveRun(Observer, R);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'D 2 n=ROW2 f=Entry No.: 1..3');
        Observer.Expect('l2', 'V 2 VERSION(1) SORTING(Grp) ORDER(Descending) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('l3', 'D 1 n=ROW1 f=Entry No.: 1..3');
        Observer.Expect('l4', 'V 1 VERSION(1) SORTING(Grp) ORDER(Descending) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('l5', 'D 3 n=ROW3 f=Entry No.: 1..3');
        Observer.Expect('l6', 'V 3 VERSION(1) SORTING(Grp) ORDER(Descending) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('cv', 'VERSION(1) SORTING(Grp) ORDER(Descending) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('left', '4;');
        Observer.Verify();
    end;

    // 2. The caller's SetRange 1..3 in FilterGroup(2), none in group 0: Rec's filters in group 0 and in group 2 per row.
    [Test]
    procedure DeleteAllTrue_CallerFilterGroup2_RecKeepsGroup2()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT DRV Row";
    begin
        Initialize();
        Seed(4);
        SetMode(1, 'FG2');
        SetMode(2, 'FG2');
        SetMode(3, 'FG2');
        SetMode(4, 'FG2');
        Log.Reset();
        R.FilterGroup(2);
        R.SetRange("Entry No.", 1, 3);
        R.FilterGroup(0);
        R.DeleteAll(true);
        R.FilterGroup(2);
        Observer.Observe('cf2', R.GetFilters());
        R.FilterGroup(0);
        ObserveRun(Observer, R);
        Observer.Expect('cf2', 'Entry No.: 1..3');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'D 1 n=ROW1 f=');
        Observer.Expect('l2', 'G 1 fg=0 g2=Entry No.: 1..3');
        Observer.Expect('l3', 'D 2 n=ROW2 f=');
        Observer.Expect('l4', 'G 2 fg=0 g2=Entry No.: 1..3');
        Observer.Expect('l5', 'D 3 n=ROW3 f=');
        Observer.Expect('l6', 'G 3 fg=0 g2=Entry No.: 1..3');
        Observer.Expect('cf', '');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.)');
        Observer.Expect('left', '4;');
        Observer.Verify();
    end;

    // 3. Rec.Count() in row 1's OnDelete under SetRange 1..3, row 4 outside it.
    [Test]
    procedure DeleteAllTrue_CountInFirst_CountsViewWithCurrentRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(4);
        SetMode(1, 'COUNT');
        RunRange(Observer, 1, 3);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..3');
        Observer.Expect('l2', 'C 1 3');
        Observer.Expect('l3', 'D 2 n=ROW2 f=Entry No.: 1..3');
        Observer.Expect('l4', 'D 3 n=ROW3 f=Entry No.: 1..3');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('left', '4;');
        Observer.Verify();
    end;

    // The reference: row 1's OnDelete runs SetRange("Entry No.", 1) (its own row), rows 1-3 under SetRange 1..3.
    [Test]
    procedure DeleteAllTrue_SetRangeOwnRowInFirst_EndsLoop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(3);
        SetMode(1, 'RANGE');
        RunRange(Observer, 1, 3);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..3');
        Observer.Expect('l2', 'A 1 n=ROW1 f=Entry No.: 1 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1))');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('left', '2;3;');
        Observer.Verify();
    end;

    // 4. Row 1's OnDelete runs SetRange("Entry No.", 3), rows 1-3 under SetRange 1..3.
    [Test]
    procedure DeleteAllTrue_SetRangeLaterRowInFirst_SkipsToThatRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(3);
        SetMode(1, 'R3');
        RunRange(Observer, 1, 3);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..3');
        Observer.Expect('l2', 'A 1 n=ROW1 f=Entry No.: 3 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(3))');
        Observer.Expect('l3', 'D 3 n=ROW3 f=Entry No.: 3');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('left', '2;');
        Observer.Verify();
    end;

    // 5. Row 1's OnDelete runs SetFilter("Entry No.", '1..9'), rows 1-3 under SetRange 1..2 (row 3 outside the caller's filter).
    [Test]
    procedure DeleteAllTrue_SetFilterWiderInFirst_DeletesRowOutsideCaller()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(3);
        SetMode(1, 'F19');
        RunRange(Observer, 1, 2);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..2');
        Observer.Expect('l2', 'A 1 n=ROW1 f=Entry No.: 1..9 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..9))');
        Observer.Expect('l3', 'D 2 n=ROW2 f=Entry No.: 1..9');
        Observer.Expect('l4', 'D 3 n=ROW3 f=Entry No.: 1..9');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..2))');
        Observer.Expect('left', '');
        Observer.Verify();
    end;

    // 6. Row 1's OnDelete runs Reset(), rows 1-4 under SetRange 1..2.
    [Test]
    procedure DeleteAllTrue_ResetInFirst_DeletesWholeTable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(4);
        SetMode(1, 'RESET');
        RunRange(Observer, 1, 2);
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..2');
        Observer.Expect('l2', 'A 1 n=ROW1 f= v=VERSION(1) SORTING(Entry No.)');
        Observer.Expect('l3', 'D 2 n=ROW2 f=');
        Observer.Expect('l4', 'D 3 n=ROW3 f=');
        Observer.Expect('l5', 'D 4 n=ROW4 f=');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..2))');
        Observer.Expect('left', '');
        Observer.Verify();
    end;

    // 6. Row 1's OnDelete runs SetRange("Entry No.") (the filter removed), rows 1-4 under SetRange 1..2.
    [Test]
    procedure DeleteAllTrue_RemoveRangeInFirst_DeletesWholeTable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(4);
        SetMode(1, 'CLEAR');
        RunRange(Observer, 1, 2);
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..2');
        Observer.Expect('l2', 'A 1 n=ROW1 f= v=VERSION(1) SORTING(Entry No.)');
        Observer.Expect('l3', 'D 2 n=ROW2 f=');
        Observer.Expect('l4', 'D 3 n=ROW3 f=');
        Observer.Expect('l5', 'D 4 n=ROW4 f=');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..2))');
        Observer.Expect('left', '');
        Observer.Verify();
    end;

    // 7. Row 1's OnDelete runs SetRange(Grp, 10) (row 3's Grp; row 2 has 30), rows 1-3 under SetRange 1..3.
    [Test]
    procedure DeleteAllTrue_SetRangeGrpInFirst_SkipsRowOutsideNewView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(3);
        SetMode(1, 'GRP10');
        RunRange(Observer, 1, 3);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..3');
        Observer.Expect('l2', 'A 1 n=ROW1 f=Entry No.: 1..3, Grp: 10 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..3),Grp=FILTER(10))');
        Observer.Expect('l3', 'D 3 n=ROW3 f=Entry No.: 1..3, Grp: 10');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('left', '2;');
        Observer.Verify();
    end;

    // 8. Row 1's OnDelete runs SetCurrentKey(Grp) (Grp order 3, 1, 2), rows 1-3 under SetRange 1..3.
    [Test]
    procedure DeleteAllTrue_SetCurrentKeyGrpInFirst_FollowsNewKey()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(3);
        SetMode(1, 'KEYGRP');
        RunRange(Observer, 1, 3);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..3');
        Observer.Expect('l2', 'A 1 n=ROW1 f=Entry No.: 1..3 v=VERSION(1) SORTING(Grp) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('l3', 'D 2 n=ROW2 f=Entry No.: 1..3');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('left', '3;');
        Observer.Verify();
    end;

    // 8. Row 1's OnDelete runs Ascending(false), rows 1-3 under SetRange 1..3.
    [Test]
    procedure DeleteAllTrue_AscendingFalseInFirst_EndsLoop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(3);
        SetMode(1, 'DESC');
        RunRange(Observer, 1, 3);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..3');
        Observer.Expect('l2', 'A 1 n=ROW1 f=Entry No.: 1..3 v=VERSION(1) SORTING(Entry No.) ORDER(Descending) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('left', '2;3;');
        Observer.Verify();
    end;

    // 8, added: the caller sorts descending (row 3 runs first) and row 3's OnDelete runs Ascending(true); this tells whether the
    // loop follows a direction change in Rec both ways.
    [Test]
    procedure DeleteAllTrue_CallerDescending_AscendingTrueInFirst_EndsLoop()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT DRV Row";
    begin
        Initialize();
        Seed(3);
        SetMode(3, 'ASC');
        Log.Reset();
        R.Ascending(false);
        R.SetRange("Entry No.", 1, 3);
        R.DeleteAll(true);
        ObserveRun(Observer, R);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'D 3 n=ROW3 f=Entry No.: 1..3');
        Observer.Expect('l2', 'A 3 n=ROW3 f=Entry No.: 1..3 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) ORDER(Descending) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('left', '1;2;');
        Observer.Verify();
    end;

    // 9. Row 1's OnDelete changes row 2's Note to NEW2 through another record variable: row 2's Note in its own OnDelete.
    [Test]
    procedure DeleteAllTrue_ModifyNextRowInFirst_NextRowReadsNewValue()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(3);
        SetMode(1, 'MOD2');
        RunRange(Observer, 1, 3);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..3');
        Observer.Expect('l2', 'A 1 n=ROW1 f=Entry No.: 1..3 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('l3', 'D 2 n=NEW2 f=Entry No.: 1..3');
        Observer.Expect('l4', 'D 3 n=ROW3 f=Entry No.: 1..3');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('left', '');
        Observer.Verify();
    end;

    // 10. Caller SetRange(Note, 'KEEP') over rows 1-3 all KEEP; row 1's OnDelete changes row 2's Note to GONE through another record.
    [Test]
    procedure DeleteAllTrue_NextRowLeavesCallerFilterInFirst_RowSkipped()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT DRV Row";
    begin
        Initialize();
        Seed(3);
        SetNote(1, 'KEEP');
        SetNote(2, 'KEEP');
        SetNote(3, 'KEEP');
        SetMode(1, 'GONE2');
        Log.Reset();
        R.SetRange(Note, 'KEEP');
        R.DeleteAll(true);
        ObserveRun(Observer, R);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'D 1 n=KEEP f=Note: KEEP');
        Observer.Expect('l2', 'A 1 n=KEEP f=Note: KEEP v=VERSION(1) SORTING(Entry No.) WHERE(Note=FILTER(KEEP))');
        Observer.Expect('l3', 'D 3 n=KEEP f=Note: KEEP');
        Observer.Expect('cf', 'Note: KEEP');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Note=FILTER(KEEP))');
        Observer.Expect('left', '2;');
        Observer.Verify();
    end;

    // 11. Caller SetRange 1..9 over rows 1-2; row 1's OnDelete inserts row 5 through another record.
    [Test]
    procedure DeleteAllTrue_InsertRowInCallerRangeInFirst_NewRowDeleted()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(2);
        SetMode(1, 'INS5');
        RunRange(Observer, 1, 9);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..9');
        Observer.Expect('l2', 'A 1 n=ROW1 f=Entry No.: 1..9 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..9))');
        Observer.Expect('l3', 'D 2 n=ROW2 f=Entry No.: 1..9');
        Observer.Expect('l4', 'D 5 n=ROW5 f=Entry No.: 1..9');
        Observer.Expect('cf', 'Entry No.: 1..9');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..9))');
        Observer.Expect('left', '');
        Observer.Verify();
    end;

    // 12. Row 1's OnDelete runs Rec.Get(3), rows 1-3 under SetRange 1..3.
    [Test]
    procedure DeleteAllTrue_GetOtherRowInFirst_DeletesThatRowAndEnds()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(3);
        SetMode(1, 'GET3');
        RunRange(Observer, 1, 3);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..3');
        Observer.Expect('l2', 'A 3 n=ROW3 f=Entry No.: 1..3 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('left', '1;2;');
        Observer.Verify();
    end;

    // 13, the reference on the table with an extension and subscribers: no act, the order of the triggers and events per row.
    [Test]
    procedure DeleteAllTrue_Evt_NoAct_TriggerOrderPerRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunEvt(Observer, '');
        Observer.Expect('lines', '15');
        Observer.Expect('l1', 'SB 1 t=y f=Entry No.: 1..3');
        Observer.Expect('l2', 'EB 1 f=Entry No.: 1..3');
        Observer.Expect('l3', 'D 1 f=Entry No.: 1..3');
        Observer.Expect('l4', 'EA 1 f=Entry No.: 1..3');
        Observer.Expect('l5', 'SA 1 t=y f=Entry No.: 1..3');
        Observer.Expect('l6', 'SB 2 t=y f=Entry No.: 1..3');
        Observer.Expect('l7', 'EB 2 f=Entry No.: 1..3');
        Observer.Expect('l8', 'D 2 f=Entry No.: 1..3');
        Observer.Expect('l9', 'EA 2 f=Entry No.: 1..3');
        Observer.Expect('l10', 'SA 2 t=y f=Entry No.: 1..3');
        Observer.Expect('l11', 'SB 3 t=y f=Entry No.: 1..3');
        Observer.Expect('l12', 'EB 3 f=Entry No.: 1..3');
        Observer.Expect('l13', 'D 3 f=Entry No.: 1..3');
        Observer.Expect('l14', 'EA 3 f=Entry No.: 1..3');
        Observer.Expect('l15', 'SA 3 t=y f=Entry No.: 1..3');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('left', '');
        Observer.Verify();
    end;

    // 13, the same table: SetRange("Entry No.", 1) in row 1's own OnDelete.
    [Test]
    procedure DeleteAllTrue_Evt_SetRangeOwnRowInOnDelete_EndsLoop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunEvt(Observer, 'OWN');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'SB 1 t=y f=Entry No.: 1..3');
        Observer.Expect('l2', 'EB 1 f=Entry No.: 1..3');
        Observer.Expect('l3', 'D 1 f=Entry No.: 1..3');
        Observer.Expect('l4', 'EA 1 f=Entry No.: 1');
        Observer.Expect('l5', 'SA 1 t=y f=Entry No.: 1');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('left', '2;3;');
        Observer.Verify();
    end;

    // 13a. SetRange("Entry No.", 1) in row 1's table extension OnBeforeDelete.
    [Test]
    procedure DeleteAllTrue_Evt_SetRangeInExtOnBeforeDelete_EndsLoop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunEvt(Observer, 'EXTB');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'SB 1 t=y f=Entry No.: 1..3');
        Observer.Expect('l2', 'EB 1 f=Entry No.: 1..3');
        Observer.Expect('l3', 'D 1 f=Entry No.: 1');
        Observer.Expect('l4', 'EA 1 f=Entry No.: 1');
        Observer.Expect('l5', 'SA 1 t=y f=Entry No.: 1');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('left', '2;3;');
        Observer.Verify();
    end;

    // 13b. SetRange("Entry No.", 1) in row 1's table extension OnAfterDelete.
    [Test]
    procedure DeleteAllTrue_Evt_SetRangeInExtOnAfterDelete_EndsLoop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunEvt(Observer, 'EXTA');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'SB 1 t=y f=Entry No.: 1..3');
        Observer.Expect('l2', 'EB 1 f=Entry No.: 1..3');
        Observer.Expect('l3', 'D 1 f=Entry No.: 1..3');
        Observer.Expect('l4', 'EA 1 f=Entry No.: 1..3');
        Observer.Expect('l5', 'SA 1 t=y f=Entry No.: 1');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('left', '2;3;');
        Observer.Verify();
    end;

    // 13c. Rec.SetRange("Entry No.", 1) in an OnBeforeDeleteEvent subscriber for row 1.
    [Test]
    procedure DeleteAllTrue_Evt_SetRangeInOnBeforeDeleteEvent_EndsLoop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunEvt(Observer, 'SUBB');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'SB 1 t=y f=Entry No.: 1..3');
        Observer.Expect('l2', 'EB 1 f=Entry No.: 1');
        Observer.Expect('l3', 'D 1 f=Entry No.: 1');
        Observer.Expect('l4', 'EA 1 f=Entry No.: 1');
        Observer.Expect('l5', 'SA 1 t=y f=Entry No.: 1');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('left', '2;3;');
        Observer.Verify();
    end;

    // 13d. Rec.SetRange("Entry No.", 1) in an OnAfterDeleteEvent subscriber for row 1.
    [Test]
    procedure DeleteAllTrue_Evt_SetRangeInOnAfterDeleteEvent_EndsLoop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunEvt(Observer, 'SUBA');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'SB 1 t=y f=Entry No.: 1..3');
        Observer.Expect('l2', 'EB 1 f=Entry No.: 1..3');
        Observer.Expect('l3', 'D 1 f=Entry No.: 1..3');
        Observer.Expect('l4', 'EA 1 f=Entry No.: 1..3');
        Observer.Expect('l5', 'SA 1 t=y f=Entry No.: 1..3');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('left', '2;3;');
        Observer.Verify();
    end;

    // 14. A temporary record, rows 1-2 under SetRange 1..2: no act (the reference).
    [Test]
    procedure DeleteAllTrue_Temporary_NoAct_DeletesBoth()
    var
        Observer: Codeunit "Probe Observer";
        TempR: Record "LT DRV Row" temporary;
    begin
        Initialize();
        SeedTemp(TempR, '');
        Log.Reset();
        TempR.SetRange("Entry No.", 1, 2);
        TempR.DeleteAll(true);
        ObserveRun(Observer, TempR);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..2');
        Observer.Expect('l2', 'D 2 n=ROW2 f=Entry No.: 1..2');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..2))');
        Observer.Expect('left', '');
        Observer.Verify();
    end;

    // 14. A temporary record, rows 1-2 under SetRange 1..2: row 1's OnDelete runs SetRange("Entry No.", 1).
    [Test]
    procedure DeleteAllTrue_Temporary_SetRangeOwnRowInFirst_EndsLoop()
    var
        Observer: Codeunit "Probe Observer";
        TempR: Record "LT DRV Row" temporary;
    begin
        Initialize();
        SeedTemp(TempR, 'RANGE');
        Log.Reset();
        TempR.SetRange("Entry No.", 1, 2);
        TempR.DeleteAll(true);
        ObserveRun(Observer, TempR);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..2');
        Observer.Expect('l2', 'A 1 n=ROW1 f=Entry No.: 1 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1))');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..2))');
        Observer.Expect('left', '2;');
        Observer.Verify();
    end;

    local procedure SeedTemp(var TempR: Record "LT DRV Row" temporary; FirstMode: Code[20])
    var
        i: Integer;
    begin
        for i := 1 to 2 do begin
            TempR.Init();
            TempR."Entry No." := i;
            TempR.Note := 'ROW' + Format(i);
            TempR.Grp := GrpOf(i);
            if i = 1 then
                TempR.Mode := FirstMode;
            TempR.Insert(false);
        end;
    end;

    // 15. The caller marks rows 1 and 3 of 1-3 and sets MarkedOnly(true): MarkedOnly, Mark and the filters in each row's OnDelete.
    [Test]
    procedure DeleteAllTrue_CallerMarkedOnly_MarkedRowsRun()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT DRV Row";
    begin
        Initialize();
        Seed(3);
        SetMode(1, 'MARK');
        SetMode(2, 'MARK');
        SetMode(3, 'MARK');
        Log.Reset();
        R.Get(1);
        R.Mark(true);
        R.Get(3);
        R.Mark(true);
        R.MarkedOnly(true);
        R.DeleteAll(true);
        ObserveRun(Observer, R);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Marked: Yes');
        Observer.Expect('l2', 'M 1 mo=y mk=y');
        Observer.Expect('l3', 'D 3 n=ROW3 f=Marked: Yes');
        Observer.Expect('l4', 'M 3 mo=y mk=y');
        Observer.Expect('cf', 'Marked: Yes');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.)');
        Observer.Expect('left', '2;');
        Observer.Verify();
    end;

    // 16. Control: DeleteAll(false) over rows 1-4 under SetRange 1..3, row 1 with Mode R3: no OnDelete runs.
    [Test]
    procedure DeleteAllFalse_CallerKeyRange_NoTriggerRowsDeleted()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT DRV Row";
    begin
        Initialize();
        Seed(4);
        SetMode(1, 'R3');
        Log.Reset();
        R.SetRange("Entry No.", 1, 3);
        R.DeleteAll(false);
        ObserveRun(Observer, R);
        Observer.Expect('lines', '0');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('left', '4;');
        Observer.Verify();
    end;

    // 16. Control: row 1's OnDelete runs SetFilter("Entry No.", '1..9'), rows 1-3 under SetRange 1..3 (every row stays in the view).
    [Test]
    procedure DeleteAllTrue_SetFilterKeepsRowsInFirst_DeletesAll()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(3);
        SetMode(1, 'F19');
        RunRange(Observer, 1, 3);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..3');
        Observer.Expect('l2', 'A 1 n=ROW1 f=Entry No.: 1..9 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..9))');
        Observer.Expect('l3', 'D 2 n=ROW2 f=Entry No.: 1..9');
        Observer.Expect('l4', 'D 3 n=ROW3 f=Entry No.: 1..9');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('left', '');
        Observer.Verify();
    end;
}
