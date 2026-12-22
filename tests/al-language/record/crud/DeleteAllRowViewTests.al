// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-deleteall-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the objects of DeleteAllRowViewObjects.al (62851-62855, 62857-62859); the tables
//   "LT DRV XApp Row" (93978) and "LT DRV XApp Log" (93979) of cross-app fixture A (tests/al-language-xapp-a/DrvXaObjects.al).
// local object: see DeleteAllRowViewObjects.al (the deleted table's own triggers, extension and subscribers are under test).
// Probe (al-runner issue 10441): what Rec holds in each row's OnDelete during DeleteAll(true) (filters, view, filter group, marks,
//   Count), and which rows DeleteAll(true) goes on to run and delete when a row's OnDelete (or a table extension's delete trigger, or
//   a delete event subscriber) changes Rec's view, moves Rec to another row, or changes, inserts or reads other rows. Rows are
//   1-4 with Grp 20, 30, 10, 40; a log line: D (row, Note, GetFilters at the start of OnDelete), V (GetView), G (FilterGroup and
//   the filters of group 2), C (Count), M (MarkedOnly, Mark), A (row, Note, GetFilters, GetView after the act); on "LT DRV Evt"
//   SB/EB/D/EA/SA (OnBeforeDeleteEvent, extension OnBeforeDelete, own OnDelete, extension OnAfterDelete, OnAfterDeleteEvent).
//   After the call: cf/cv (the caller's GetFilters/GetView), left (rows left in the table).
//   Round 2 adds Q (AreFieldsLoaded(Grp), then Grp, in a later row's OnDelete), the table "LT DRV Sub" (no OnDelete, no extension,
//   only delete event subscribers: SB/SA), the table "LT DRV XApp Row" of another app (its own OnDelete logs D/A to its log table),
//   and guarded runs (RunGuarded: the rows committed first, the DeleteAll inside asserterror with Error('NOERR') at the end): err
//   (the error that ended the run), cf/cv/left read inside before NOERR ('-' when BC raised), leftafter (rows after the rollback).
//   Round 3 adds a caller moved to another company with ChangeCompany (RunOtherCompany: rows 1-4 in both companies, the DeleteAll
//   inside asserterror; other-company: the database has a second company, which the cells need; lefthere: the rows left in the
//   session's company), the table "LT DRV TT Row" (TableType = Temporary; its D line's t= is IsTemporary of Rec, not RunTrigger as
//   on SB/SA; tmp: IsTemporary of the caller's record), and rows 1-5 (Grp 20, 30, 10, 40, 50) where row 1 narrows the view
//   (SetRange(Grp, 40, 50) or SetFilter("Entry No.", '1|4..5')) and row 4 runs SetLoadFields(Note) or nothing.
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
//   - On "LT DRV Evt" (a table extension and delete event subscribers) every trigger and event of a row sees the same Rec with the
//     caller's filters; SetRange("Entry No.", 1) in any of them for row 1 shows in the later ones and ends the loop (2, 3 left).
//   - The caller's record keeps its own filters and view after DeleteAll(true), whatever the triggers did to Rec.
//     DeleteAll(false) runs no OnDelete and deletes the rows of the caller's filter.
//   - Round 2, a view change in the second row to run (rows 1-4): SetRange("Entry No.", 2) in row 2 under 1..4 ends the loop (3, 4
//     left); SetFilter 2..9 in row 2 under 1..2 runs and deletes rows 3 and 4 (filter 2..9); Reset() in row 2 under 1..2 runs rows 3
//     and 4 with no filter (the table is empty). Under a descending caller, SetRange("Entry No.", 3) in row 3 (the first) ends the
//     loop (1, 2 left).
//   - FilterGroup: FilterGroup(2); SetRange("Entry No.", 1); FilterGroup(0) in row 1 ends the loop (2-4 left; Rec's group 0 still
//     shows 1..4); the same without FilterGroup(0) ends it too (Rec's GetFilters shows "Entry No.: 1", group 2). FilterGroup(2);
//     SetRange 1..3 left current runs rows 2 and 3 with Rec still in filter group 2 (FilterGroup() is 2, GetFilters shows 1..3) and
//     leaves row 4.
//   - SetView('WHERE(Entry No.=FILTER(1|3))') in row 1 under 1..4 runs row 3 next (filter "Entry No.: 1|3"; 2, 4 left).
//   - Marks (the caller marks rows 1 and 3, MarkedOnly(true)): MarkedOnly(false) in row 1 runs rows 2, 3 and 4 with no filter
//     (MarkedOnly false; row 3 keeps its mark, 2 and 4 have none) and empties the table; Mark(false) on the own row runs row 3
//     (MarkedOnly, marked; 2, 4 left); ClearMarks() ends the loop (2-4 left). Row 1 is deleted in each.
//   - Load fields: with no SetLoadFields, and after SetLoadFields(Note) in row 1, rows 2 and 3 have Grp loaded (30, 10). After
//     SetLoadFields(Note, Mode) in row 1, row 2 has Grp not loaded (AreFieldsLoaded false; reading it gives 30) and row 3 has it
//     loaded (10).
//   - Rec itself: Note := 'MOD'; Rec.Modify() in row 1 raises nothing; rows 2-4 run and the table is empty. Rec.Rename(9) in row 1
//     raises nothing: the Delete removes row 9 (the renamed row) and the loop ends (2-4 left; Rec in A shows 9). Rec.Delete() in row
//     1 makes DeleteAll(true) raise "The LT DRV Row does not exist. Identification fields and values: Entry No.='1'" (code
//     DB:RecordNotFound) after row 1's OnDelete; the rollback leaves rows 1-4.
//   - Error('X') in row 2's OnDelete (rows 1-4 committed, DeleteAll inside asserterror): rows 1 and 2 ran, the error is X (code
//     Dialog), and the rollback leaves rows 1-4 (row 1's delete is undone).
//   - A temporary record, rows 1-3 under 1..2: Reset() in row 1 runs rows 2 and 3 with no filter; SetFilter 1..9 in row 1 runs rows 2
//     and 3 with 1..9; both empty the table (as on the database table).
//   - A table of another app (cross-app fixture A) with its own OnDelete, DeleteAll(true) from this app, rows 1-3 under 1..3: each
//     OnDelete sees the caller's filter and every row is deleted; SetRange to the own row in row 1 ends the loop (2, 3 left);
//     SetRange("Entry No.", 3) skips row 2 and runs row 3 with filter 3 (2 left), as on a table of this app.
//   - A table with only OnBeforeDeleteEvent/OnAfterDeleteEvent subscribers, rows 1-3 under 1..3: in DeleteAll(true) and (false)
//     both see the caller's filters; SetRange to the own row in OnBeforeDeleteEvent shows in OnAfterDeleteEvent and ends the loop.
//   - DeleteAll(false) on "LT DRV Evt": both events see the caller's filters; SetRange("Entry No.", 1) in OnBeforeDeleteEvent for
//     row 1 ends the loop (2, 3 left).
//   - Round 3, a caller moved to another company with ChangeCompany (rows 1-4 in both companies): the rows of that company run
//     (n=OTH1...) with the caller's filters, and a view change in row 1 acts as in the session's company: SetRange to the own row
//     under 1..4 ends the loop (2-4 left), SetFilter 1..9 under 1..2 runs rows 2-4 with 1..9, SetRange("Entry No.") under 1..2 runs
//     rows 2-4 with no filter (both empty that company). No error; the rows of the session's company stay (lefthere 1;2;3;4;).
//   - A table with TableType = Temporary, rows 1-4: the caller's record and Rec in each OnDelete are temporary (tmp, t=Yes), Rec
//     has the caller's filters, and the same three acts give the same rows as on the database table (2-4 left; rows 2-4 run with
//     1..9; rows 2-4 run with no filter).
//   - Rows 1-5 (Grp 20, 30, 10, 40, 50) under 1..5, row 1 narrows the view (SetRange(Grp, 40, 50), or SetFilter("Entry No.",
//     '1|4..5')): rows 2 and 3 are skipped and left, rows 4 and 5 run with the narrowed filter; SetLoadFields(Note) in row 4
//     changes nothing: row 5 runs next with Grp loaded (Q 5 ld=y grp=50) and rows 2 and 3 stay left.
// Compared with codeunit 90667 "DRO Probe" (DROLog.Codeunit.al, al-runner issue 9401): the order of the log lines repeats its values
//   (rows in the caller's key and order; per row OnBeforeDeleteEvent, extension OnBeforeDelete, OnDelete, extension OnAfterDelete,
//   OnAfterDeleteEvent; DeleteAll(false) runs only the two events, RunTrigger false). New here: Rec's filters, view, filter group,
//   marks and Count at each of those places, and what a view change there does to the rows that follow.
// Cells added beyond the issue: Ascending(true) in the first row under a descending caller (does the loop follow a direction
//   change both ways), and the no-act references on the temporary record and on the table with an extension and subscribers.
//   Round 2: FilterGroup(2) left current with a range that keeps rows (the filter group the next rows' Rec has); ClearMarks() in
//   the trigger; the load-fields reference without SetLoadFields and SetLoadFields(Note, Mode); SetRange("Entry No.", 3) on the
//   table of another app; DeleteAll(true) and DeleteAll(false) on the table with subscribers only, each with no act.
//   Round 3: SetRange("Entry No.") (the filter removed) after ChangeCompany and on the TableType = Temporary table, and the
//   no-act references of both.
// Not measured: Mark(true) or Mark(false) on another row from the trigger (it needs Rec moved to that row, which Get(3) above
//   already shows); a view change in a third or later row; FilterGroup values other than 2; SetView with a SORTING or ORDER
//   part; SetLoadFields in the caller; an error in the first row or in a subscriber or extension trigger; a table extension of
//   another app; tables with an extension trigger but no own OnDelete; ModifyAll.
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

    // CLAIM: DeleteAll(true) under SetRange 1..3 hands each row's OnDelete a Rec with the caller's filter and view; row 4 is left.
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

    // CLAIM: under the caller's SetFilter on Note (not a key field) each row's Rec in OnDelete carries that filter and view.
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

    // CLAIM: under the caller's SetCurrentKey(Grp), Ascending(false) each row's Rec has that key and order in GetView (rows 2, 1, 3).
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

    // CLAIM: the caller's SetRange 1..3 in FilterGroup(2) is in group 2 of each row's Rec, which is in group 0 with no filter there.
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

    // CLAIM: Rec.Count() in row 1's OnDelete counts the rows of the caller's view with the current row (3 under SetRange 1..3).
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

    // CLAIM: SetRange("Entry No.", 1) in row 1's OnDelete under the caller's 1..3 ends the loop: rows 2 and 3 do not run, are left.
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

    // CLAIM: SetRange("Entry No.", 3) in row 1's OnDelete under 1..3 skips row 2 (left) and runs row 3 with the filter 3.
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

    // CLAIM: SetFilter("Entry No.", '1..9') in row 1's OnDelete under the caller's 1..2 also runs and deletes row 3.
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

    // CLAIM: Reset() in row 1's OnDelete under the caller's 1..2 runs rows 2-4 with no filter and deletes the whole table.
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

    // CLAIM: SetRange("Entry No.") in row 1's OnDelete under the caller's 1..2 runs rows 2-4 with no filter and empties the table.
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

    // CLAIM: SetRange(Grp, 10) in row 1's OnDelete under 1..3 skips row 2 (Grp 30, left) and runs row 3 with both filters.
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

    // CLAIM: SetCurrentKey(Grp) in row 1's OnDelete runs row 2 (Grp 30 after row 1's 20) next and leaves row 3 (Grp 10).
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

    // CLAIM: Ascending(false) in row 1's OnDelete under 1..3 ends the loop: rows 2 and 3 do not run and are left.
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

    // CLAIM: under a descending caller (row 3 runs first) Ascending(true) in row 3's OnDelete ends the loop and leaves rows 1 and 2,
    //   so the loop follows a direction change in Rec both ways (Ascending(false) in the cell above).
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

    // CLAIM: row 2's Note, changed to NEW2 by row 1's OnDelete through another record variable, reads NEW2 in row 2's own OnDelete.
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

    // CLAIM: row 2, taken out of the caller's Note filter by row 1's OnDelete through another record, does not run and is left.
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

    // CLAIM: row 5, inserted inside the caller's range 1..9 by row 1's OnDelete through another record, runs and is deleted.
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

    // CLAIM: Rec.Get(3) in row 1's OnDelete makes the Delete remove row 3 instead of row 1 and ends the loop (rows 1 and 2 left).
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

    // CLAIM: on the table with an extension and subscribers each row's triggers and events all see Rec with the caller's filter 1..3.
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

    // CLAIM: SetRange("Entry No.", 1) in row 1's own OnDelete shows in the later extension trigger and event and ends the loop.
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

    // CLAIM: SetRange("Entry No.", 1) in row 1's table extension OnBeforeDelete shows in OnDelete and later and ends the loop.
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

    // CLAIM: SetRange("Entry No.", 1) in row 1's table extension OnAfterDelete shows in OnAfterDeleteEvent and ends the loop.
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

    // CLAIM: Rec.SetRange("Entry No.", 1) in row 1's OnBeforeDeleteEvent subscriber shows in every later trigger and ends the loop.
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

    // CLAIM: Rec.SetRange("Entry No.", 1) in row 1's OnAfterDeleteEvent subscriber, the row's last place, still ends the loop.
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

    // CLAIM: on a temporary record under SetRange 1..2 each row's OnDelete sees the caller's filter and both rows are deleted.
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

    // CLAIM: on a temporary record SetRange("Entry No.", 1) in row 1's OnDelete under 1..2 ends the loop and leaves row 2.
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

    // CLAIM: under the caller's MarkedOnly(true) only marked rows 1 and 3 run, each Rec with MarkedOnly, its mark and "Marked: Yes".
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

    // CLAIM: DeleteAll(false) under SetRange 1..3 runs no OnDelete and deletes the rows of the caller's filter (row 4 left).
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

    // CLAIM: SetFilter("Entry No.", '1..9') in row 1's OnDelete under 1..3 keeps rows 2 and 3 in view; they run with 1..9.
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

    // Round 2 (the cells the first round left out). Helpers first, then the tests.

    // The rows left in "LT DRV Row", in key order ("1;2;").
    local procedure LeftRows(): Text
    var
        R: Record "LT DRV Row";
        Left: Text;
    begin
        if R.FindSet() then
            repeat
                Left += Format(R."Entry No.") + ';';
            until R.Next() = 0;
        exit(Left);
    end;

    // Commits the seeded rows, then runs DeleteAll(true) under SetRange FromNo..ToNo inside asserterror, which ends with
    // Error('NOERR') when BC raised nothing. err: the error that ended the run (BC's, or NOERR); cf, cv, left: the caller's filters
    // and view and the rows left, read inside before NOERR ('-' when BC raised); leftafter: the rows left after the rollback.
    // The committed rows stay for the later tests of this codeunit (each test's Initialize deletes them first); the test isolation of
    // the test runner (TestIsolation = Codeunit) removes them when the test codeunit ends.
    local procedure RunGuarded(var Observer: Codeunit "Probe Observer"; FromNo: Integer; ToNo: Integer)
    var
        R: Record "LT DRV Row";
        InF: Text;
        InV: Text;
        InLeft: Text;
    begin
        Commit();
        Log.Reset();
        InF := '-';
        InV := '-';
        InLeft := '-';
        asserterror begin
            R.SetRange("Entry No.", FromNo, ToNo);
            R.DeleteAll(true);
            InF := R.GetFilters();
            InV := R.GetView();
            InLeft := LeftRows();
            Error('NOERR');
        end;
        Observer.ObserveError('err');
        ObserveLog(Observer);
        Observer.Observe('cf', InF);
        Observer.Observe('cv', InV);
        Observer.Observe('left', InLeft);
        Observer.Observe('leftafter', LeftRows());
    end;

    // Rows 1-4 with each row's Mode as given; the caller marks rows 1 and 3, sets MarkedOnly(true) and runs DeleteAll(true).
    local procedure RunMarked(var Observer: Codeunit "Probe Observer")
    var
        R: Record "LT DRV Row";
    begin
        Log.Reset();
        R.Get(1);
        R.Mark(true);
        R.Get(3);
        R.Mark(true);
        R.MarkedOnly(true);
        R.DeleteAll(true);
        ObserveRun(Observer, R);
    end;

    local procedure SeedTemp3(var TempR: Record "LT DRV Row" temporary; FirstMode: Code[20])
    var
        i: Integer;
    begin
        for i := 1 to 3 do begin
            TempR.Init();
            TempR."Entry No." := i;
            TempR.Note := 'ROW' + Format(i);
            TempR.Grp := GrpOf(i);
            if i = 1 then
                TempR.Mode := FirstMode;
            TempR.Insert(false);
        end;
    end;

    // Rows 1-3 of the cross-app fixture A table "LT DRV XApp Row" (row 1 with FirstMode), DeleteAll(true) under SetRange 1..3;
    // the log is the fixture's log table.
    local procedure RunXApp(var Observer: Codeunit "Probe Observer"; FirstMode: Code[20])
    var
        XRow: Record "LT DRV XApp Row";
        XLog: Record "LT DRV XApp Log";
        Left: Text;
        i: Integer;
    begin
        XRow.DeleteAll(false);
        XLog.DeleteAll(false);
        for i := 1 to 3 do begin
            XRow.Init();
            XRow."Entry No." := i;
            XRow.Note := 'ROW' + Format(i);
            XRow.Grp := GrpOf(i);
            if i = 1 then
                XRow.Mode := FirstMode;
            XRow.Insert(false);
        end;
        XRow.SetRange("Entry No.", 1, 3);
        XRow.DeleteAll(true);
        Observer.Observe('lines', Format(XLog.Count()));
        i := 0;
        if XLog.FindSet() then
            repeat
                i += 1;
                Observer.Observe('l' + Format(i), XLog.Line);
            until XLog.Next() = 0;
        Observer.Observe('cf', XRow.GetFilters());
        XRow.Reset();
        if XRow.FindSet() then
            repeat
                Left += Format(XRow."Entry No.") + ';';
            until XRow.Next() = 0;
        Observer.Observe('left', Left);
    end;

    // Rows 1-3 of "LT DRV Sub" (no OnDelete, no extension; delete event subscribers only; row 1 with FirstMode),
    // DeleteAll(RunTrigger) under SetRange 1..3.
    local procedure RunSub(var Observer: Codeunit "Probe Observer"; FirstMode: Code[20]; RunTrigger: Boolean)
    var
        S: Record "LT DRV Sub";
        Left: Text;
        i: Integer;
    begin
        S.DeleteAll(false);
        for i := 1 to 3 do begin
            S.Init();
            S."Entry No." := i;
            S.Note := 'ROW' + Format(i);
            S.Grp := GrpOf(i);
            if i = 1 then
                S.Mode := FirstMode;
            S.Insert(false);
        end;
        Log.Reset();
        S.SetRange("Entry No.", 1, 3);
        S.DeleteAll(RunTrigger);
        ObserveLog(Observer);
        Observer.Observe('cf', S.GetFilters());
        S.Reset();
        if S.FindSet() then
            repeat
                Left += Format(S."Entry No.") + ';';
            until S.Next() = 0;
        Observer.Observe('left', Left);
    end;

    // Rows 1-3 of "LT DRV Evt" (row 1 with FirstMode), DeleteAll(false) under SetRange 1..3.
    local procedure RunEvtFalse(var Observer: Codeunit "Probe Observer"; FirstMode: Code[20])
    var
        Evt: Record "LT DRV Evt";
        Left: Text;
    begin
        SeedEvt(3, FirstMode);
        Log.Reset();
        Evt.SetRange("Entry No.", 1, 3);
        Evt.DeleteAll(false);
        ObserveLog(Observer);
        Observer.Observe('cf', Evt.GetFilters());
        Evt.Reset();
        if Evt.FindSet() then
            repeat
                Left += Format(Evt."Entry No.") + ';';
            until Evt.Next() = 0;
        Observer.Observe('left', Left);
    end;

    // CLAIM: SetRange("Entry No.", 2) in row 2's OnDelete under the caller's 1..4 ends the loop and leaves rows 3 and 4.
    [Test]
    procedure DeleteAllTrue_SetRangeOwnRowInSecond_EndsLoop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(4);
        SetMode(2, 'R2');
        RunRange(Observer, 1, 4);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..4');
        Observer.Expect('l2', 'D 2 n=ROW2 f=Entry No.: 1..4');
        Observer.Expect('l3', 'A 2 n=ROW2 f=Entry No.: 2 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(2))');
        Observer.Expect('cf', 'Entry No.: 1..4');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..4))');
        Observer.Expect('left', '3;4;');
        Observer.Verify();
    end;

    // CLAIM: SetFilter("Entry No.", '2..9') in row 2's OnDelete under the caller's 1..2 also runs and deletes rows 3 and 4.
    [Test]
    procedure DeleteAllTrue_SetFilterWiderInSecond_DeletesRowsOutsideCaller()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(4);
        SetMode(2, 'F29');
        RunRange(Observer, 1, 2);
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..2');
        Observer.Expect('l2', 'D 2 n=ROW2 f=Entry No.: 1..2');
        Observer.Expect('l3', 'A 2 n=ROW2 f=Entry No.: 2..9 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(2..9))');
        Observer.Expect('l4', 'D 3 n=ROW3 f=Entry No.: 2..9');
        Observer.Expect('l5', 'D 4 n=ROW4 f=Entry No.: 2..9');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..2))');
        Observer.Expect('left', '');
        Observer.Verify();
    end;

    // CLAIM: Reset() in row 2's OnDelete under the caller's 1..2 runs rows 3 and 4 with no filter and deletes the whole table.
    [Test]
    procedure DeleteAllTrue_ResetInSecond_DeletesWholeTable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(4);
        SetMode(2, 'RESET');
        RunRange(Observer, 1, 2);
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..2');
        Observer.Expect('l2', 'D 2 n=ROW2 f=Entry No.: 1..2');
        Observer.Expect('l3', 'A 2 n=ROW2 f= v=VERSION(1) SORTING(Entry No.)');
        Observer.Expect('l4', 'D 3 n=ROW3 f=');
        Observer.Expect('l5', 'D 4 n=ROW4 f=');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..2))');
        Observer.Expect('left', '');
        Observer.Verify();
    end;

    // CLAIM: FilterGroup(2); SetRange("Entry No.", 1); FilterGroup(0) in row 1's OnDelete under 1..4 ends the loop (rows 2-4 left)
    //   while Rec's group 0 still shows 1..4.
    [Test]
    procedure DeleteAllTrue_FilterGroup2RangeOwnRowInFirst_EndsLoop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(4);
        SetMode(1, 'FG2R1');
        SetMode(2, 'FG2');
        SetMode(3, 'FG2');
        SetMode(4, 'FG2');
        RunRange(Observer, 1, 4);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..4');
        Observer.Expect('l2', 'A 1 n=ROW1 f=Entry No.: 1..4 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..4))');
        Observer.Expect('cf', 'Entry No.: 1..4');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..4))');
        Observer.Expect('left', '2;3;4;');
        Observer.Verify();
    end;

    // CLAIM: FilterGroup(2); SetRange("Entry No.", 1) left current in row 1's OnDelete under 1..4 ends the loop (rows 2-4 left).
    [Test]
    procedure DeleteAllTrue_FilterGroup2LeftCurrentRangeOwnRowInFirst_EndsLoop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(4);
        SetMode(1, 'FG2KEEP');
        SetMode(2, 'FG2');
        SetMode(3, 'FG2');
        SetMode(4, 'FG2');
        RunRange(Observer, 1, 4);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..4');
        Observer.Expect('l2', 'A 1 n=ROW1 f=Entry No.: 1 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1))');
        Observer.Expect('cf', 'Entry No.: 1..4');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..4))');
        Observer.Expect('left', '2;3;4;');
        Observer.Verify();
    end;

    // CLAIM: FilterGroup(2); SetRange("Entry No.", 1, 3) left current in row 1's OnDelete under 1..4 runs rows 2 and 3 with Rec
    //   in filter group 2 holding 1..3, and leaves row 4.
    [Test]
    procedure DeleteAllTrue_FilterGroup2LeftCurrentWideRangeInFirst_NextRowsInGroup2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(4);
        SetMode(1, 'FG2WIDE');
        SetMode(2, 'FG2');
        SetMode(3, 'FG2');
        SetMode(4, 'FG2');
        RunRange(Observer, 1, 4);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..4');
        Observer.Expect('l2', 'A 1 n=ROW1 f=Entry No.: 1..3 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('l3', 'D 2 n=ROW2 f=Entry No.: 1..3');
        Observer.Expect('l4', 'G 2 fg=2 g2=Entry No.: 1..3');
        Observer.Expect('l5', 'D 3 n=ROW3 f=Entry No.: 1..3');
        Observer.Expect('l6', 'G 3 fg=2 g2=Entry No.: 1..3');
        Observer.Expect('cf', 'Entry No.: 1..4');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..4))');
        Observer.Expect('left', '4;');
        Observer.Verify();
    end;

    // CLAIM: SetView('WHERE(Entry No.=FILTER(1|3))') in row 1's OnDelete under 1..4 runs row 3 next and leaves rows 2 and 4.
    [Test]
    procedure DeleteAllTrue_SetViewInFirst_SkipsToRowInNewView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(4);
        SetMode(1, 'SETVIEW');
        RunRange(Observer, 1, 4);
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..4');
        Observer.Expect('l2', 'A 1 n=ROW1 f=Entry No.: 1|3 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1|3))');
        Observer.Expect('l3', 'D 3 n=ROW3 f=Entry No.: 1|3');
        Observer.Expect('cf', 'Entry No.: 1..4');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..4))');
        Observer.Expect('left', '2;4;');
        Observer.Verify();
    end;

    // CLAIM: MarkedOnly(false) in row 1's OnDelete under the caller's marks on 1 and 3 runs rows 2-4 unfiltered; the table is empty.
    [Test]
    procedure DeleteAllTrue_MarkedOnlyFalseInFirst_UnmarkedRowsRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(4);
        SetMode(1, 'MOFF');
        SetMode(2, 'MARK');
        SetMode(3, 'MARK');
        SetMode(4, 'MARK');
        RunMarked(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Marked: Yes');
        Observer.Expect('l2', 'A 1 n=ROW1 f= v=VERSION(1) SORTING(Entry No.)');
        Observer.Expect('l3', 'D 2 n=ROW2 f=');
        Observer.Expect('l4', 'M 2 mo=n mk=n');
        Observer.Expect('l5', 'D 3 n=ROW3 f=');
        Observer.Expect('l6', 'M 3 mo=n mk=y');
        Observer.Expect('l7', 'D 4 n=ROW4 f=');
        Observer.Expect('l8', 'M 4 mo=n mk=n');
        Observer.Expect('cf', 'Marked: Yes');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.)');
        Observer.Expect('left', '');
        Observer.Verify();
    end;

    // CLAIM: Mark(false) on the own row in row 1's OnDelete keeps MarkedOnly: marked row 3 runs next and rows 2 and 4 are left.
    [Test]
    procedure DeleteAllTrue_MarkFalseOwnRowInFirst_NextMarkedRowRuns()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(4);
        SetMode(1, 'MKOFF');
        SetMode(2, 'MARK');
        SetMode(3, 'MARK');
        SetMode(4, 'MARK');
        RunMarked(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Marked: Yes');
        Observer.Expect('l2', 'A 1 n=ROW1 f=Marked: Yes v=VERSION(1) SORTING(Entry No.)');
        Observer.Expect('l3', 'D 3 n=ROW3 f=Marked: Yes');
        Observer.Expect('l4', 'M 3 mo=y mk=y');
        Observer.Expect('cf', 'Marked: Yes');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.)');
        Observer.Expect('left', '2;4;');
        Observer.Verify();
    end;

    // CLAIM: ClearMarks() in row 1's OnDelete under the caller's MarkedOnly(true) ends the loop and leaves rows 2-4.
    [Test]
    procedure DeleteAllTrue_ClearMarksInFirst_EndsLoop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(4);
        SetMode(1, 'CLRMK');
        SetMode(2, 'MARK');
        SetMode(3, 'MARK');
        SetMode(4, 'MARK');
        RunMarked(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Marked: Yes');
        Observer.Expect('l2', 'A 1 n=ROW1 f=Marked: Yes v=VERSION(1) SORTING(Entry No.)');
        Observer.Expect('cf', 'Marked: Yes');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.)');
        Observer.Expect('left', '2;3;4;');
        Observer.Verify();
    end;

    // CLAIM: with no SetLoadFields, rows 2 and 3 have Grp loaded (30, 10) in their OnDelete under SetRange 1..3.
    [Test]
    procedure DeleteAllTrue_NoLoadFields_NextRowsGrpLoaded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(3);
        SetMode(2, 'SHOWGRP');
        SetMode(3, 'SHOWGRP');
        RunRange(Observer, 1, 3);
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..3');
        Observer.Expect('l2', 'D 2 n=ROW2 f=Entry No.: 1..3');
        Observer.Expect('l3', 'Q 2 ld=y grp=30');
        Observer.Expect('l4', 'D 3 n=ROW3 f=Entry No.: 1..3');
        Observer.Expect('l5', 'Q 3 ld=y grp=10');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('left', '');
        Observer.Verify();
    end;

    // CLAIM: SetLoadFields(Note) in row 1's OnDelete leaves Grp loaded in rows 2 and 3 (30, 10).
    [Test]
    procedure DeleteAllTrue_SetLoadFieldsNoteInFirst_NextRowsGrpLoaded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(3);
        SetMode(1, 'SLF');
        SetMode(2, 'SHOWGRP');
        SetMode(3, 'SHOWGRP');
        RunRange(Observer, 1, 3);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..3');
        Observer.Expect('l2', 'A 1 n=ROW1 f=Entry No.: 1..3 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('l3', 'D 2 n=ROW2 f=Entry No.: 1..3');
        Observer.Expect('l4', 'Q 2 ld=y grp=30');
        Observer.Expect('l5', 'D 3 n=ROW3 f=Entry No.: 1..3');
        Observer.Expect('l6', 'Q 3 ld=y grp=10');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('left', '');
        Observer.Verify();
    end;

    // CLAIM: after SetLoadFields(Note, Mode) in row 1's OnDelete row 2 has Grp not loaded (reading gives 30), row 3 has it loaded.
    [Test]
    procedure DeleteAllTrue_SetLoadFieldsNoteModeInFirst_NextRowGrpNotLoaded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(3);
        SetMode(1, 'SLFM');
        SetMode(2, 'SHOWGRP');
        SetMode(3, 'SHOWGRP');
        RunRange(Observer, 1, 3);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..3');
        Observer.Expect('l2', 'A 1 n=ROW1 f=Entry No.: 1..3 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('l3', 'D 2 n=ROW2 f=Entry No.: 1..3');
        Observer.Expect('l4', 'Q 2 ld=n grp=30');
        Observer.Expect('l5', 'D 3 n=ROW3 f=Entry No.: 1..3');
        Observer.Expect('l6', 'Q 3 ld=y grp=10');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('left', '');
        Observer.Verify();
    end;

    // CLAIM: Rec.Note := 'MOD' and Rec.Modify() in row 1's OnDelete raise nothing; rows 2-4 run and the table is empty.
    [Test]
    procedure DeleteAllTrue_ModifyRecInFirst_DeletesAllRows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(4);
        SetMode(1, 'MODREC');
        RunRange(Observer, 1, 4);
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..4');
        Observer.Expect('l2', 'A 1 n=MOD f=Entry No.: 1..4 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..4))');
        Observer.Expect('l3', 'D 2 n=ROW2 f=Entry No.: 1..4');
        Observer.Expect('l4', 'D 3 n=ROW3 f=Entry No.: 1..4');
        Observer.Expect('l5', 'D 4 n=ROW4 f=Entry No.: 1..4');
        Observer.Expect('cf', 'Entry No.: 1..4');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..4))');
        Observer.Expect('left', '');
        Observer.Verify();
    end;

    // CLAIM: Rec.Rename(9) in row 1's OnDelete raises nothing; the Delete removes row 9 and the loop ends (rows 2-4 left).
    [Test]
    procedure DeleteAllTrue_RenameRecInFirst_DeletesRenamedRowAndEnds()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(4);
        SetMode(1, 'REN9');
        RunGuarded(Observer, 1, 4);
        Observer.Expect('err|text', 'NOERR');
        Observer.Expect('err|code', 'Dialog');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..4');
        Observer.Expect('l2', 'A 9 n=ROW1 f=Entry No.: 1..4 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..4))');
        Observer.Expect('cf', 'Entry No.: 1..4');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..4))');
        Observer.Expect('left', '2;3;4;');
        Observer.Expect('leftafter', '1;2;3;4;');
        Observer.Verify();
    end;

    // CLAIM: Rec.Delete() in row 1's OnDelete makes DeleteAll(true) raise DB:RecordNotFound for row 1; the rollback leaves rows 1-4.
    [Test]
    procedure DeleteAllTrue_DeleteRecInFirst_RecordNotFoundError()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(4);
        SetMode(1, 'DELREC');
        RunGuarded(Observer, 1, 4);
        Observer.Expect('err|text', 'The LT DRV Row does not exist. Identification fields and values: Entry No.=''1''');
        Observer.Expect('err|code', 'DB:RecordNotFound');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..4');
        Observer.Expect('l2', 'A 1 n=ROW1 f=Entry No.: 1..4 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..4))');
        Observer.Expect('cf', '-');
        Observer.Expect('cv', '-');
        Observer.Expect('left', '-');
        Observer.Expect('leftafter', '1;2;3;4;');
        Observer.Verify();
    end;

    // CLAIM: Error('X') in row 2's OnDelete ends DeleteAll(true) with X after rows 1 and 2 ran; the rollback leaves rows 1-4.
    [Test]
    procedure DeleteAllTrue_ErrorInSecond_RollsBackEveryRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(4);
        SetMode(2, 'ERR');
        RunGuarded(Observer, 1, 4);
        Observer.Expect('err|text', 'X');
        Observer.Expect('err|code', 'Dialog');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..4');
        Observer.Expect('l2', 'D 2 n=ROW2 f=Entry No.: 1..4');
        Observer.Expect('cf', '-');
        Observer.Expect('cv', '-');
        Observer.Expect('left', '-');
        Observer.Expect('leftafter', '1;2;3;4;');
        Observer.Verify();
    end;

    // CLAIM: on a temporary record Reset() in row 1's OnDelete under 1..2 runs rows 2 and 3 with no filter and empties the table.
    [Test]
    procedure DeleteAllTrue_Temporary_ResetInFirst_DeletesWholeTable()
    var
        Observer: Codeunit "Probe Observer";
        TempR: Record "LT DRV Row" temporary;
    begin
        Initialize();
        SeedTemp3(TempR, 'RESET');
        Log.Reset();
        TempR.SetRange("Entry No.", 1, 2);
        TempR.DeleteAll(true);
        ObserveRun(Observer, TempR);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..2');
        Observer.Expect('l2', 'A 1 n=ROW1 f= v=VERSION(1) SORTING(Entry No.)');
        Observer.Expect('l3', 'D 2 n=ROW2 f=');
        Observer.Expect('l4', 'D 3 n=ROW3 f=');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..2))');
        Observer.Expect('left', '');
        Observer.Verify();
    end;

    // CLAIM: on a temporary record SetFilter("Entry No.", '1..9') in row 1's OnDelete under 1..2 runs rows 2 and 3 with 1..9.
    [Test]
    procedure DeleteAllTrue_Temporary_SetFilterWiderInFirst_DeletesRowOutsideCaller()
    var
        Observer: Codeunit "Probe Observer";
        TempR: Record "LT DRV Row" temporary;
    begin
        Initialize();
        SeedTemp3(TempR, 'F19');
        Log.Reset();
        TempR.SetRange("Entry No.", 1, 2);
        TempR.DeleteAll(true);
        ObserveRun(Observer, TempR);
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

    // CLAIM: DeleteAll(true) on a table of another app runs its OnDelete for rows 1-3 with the caller's filter and deletes them.
    [Test]
    procedure DeleteAllTrue_XApp_NoAct_DeletesAll()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunXApp(Observer, '');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..3');
        Observer.Expect('l2', 'D 2 n=ROW2 f=Entry No.: 1..3');
        Observer.Expect('l3', 'D 3 n=ROW3 f=Entry No.: 1..3');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('left', '');
        Observer.Verify();
    end;

    // CLAIM: SetRange to the own row in row 1's OnDelete of a table of another app ends the loop and leaves rows 2 and 3.
    [Test]
    procedure DeleteAllTrue_XApp_SetRangeOwnRowInFirst_EndsLoop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunXApp(Observer, 'RANGE');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..3');
        Observer.Expect('l2', 'A 1 f=Entry No.: 1 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1))');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('left', '2;3;');
        Observer.Verify();
    end;

    // CLAIM: SetRange("Entry No.", 3) in row 1's OnDelete of a table of another app skips row 2 (left) and runs row 3 with filter 3.
    [Test]
    procedure DeleteAllTrue_XApp_SetRangeLaterRowInFirst_SkipsToThatRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunXApp(Observer, 'R3');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..3');
        Observer.Expect('l2', 'A 1 f=Entry No.: 3 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(3))');
        Observer.Expect('l3', 'D 3 n=ROW3 f=Entry No.: 3');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('left', '2;');
        Observer.Verify();
    end;

    // CLAIM: on a table with only delete event subscribers both events of each row see the caller's filter and every row is deleted.
    [Test]
    procedure DeleteAllTrue_Sub_NoAct_SubscribersRunPerRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunSub(Observer, '', true);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'SB 1 t=y f=Entry No.: 1..3');
        Observer.Expect('l2', 'SA 1 t=y f=Entry No.: 1..3');
        Observer.Expect('l3', 'SB 2 t=y f=Entry No.: 1..3');
        Observer.Expect('l4', 'SA 2 t=y f=Entry No.: 1..3');
        Observer.Expect('l5', 'SB 3 t=y f=Entry No.: 1..3');
        Observer.Expect('l6', 'SA 3 t=y f=Entry No.: 1..3');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('left', '');
        Observer.Verify();
    end;

    // CLAIM: on that table SetRange to the own row in row 1's OnBeforeDeleteEvent shows in OnAfterDeleteEvent and ends the loop.
    [Test]
    procedure DeleteAllTrue_Sub_SetRangeOwnRowInOnBeforeDeleteEvent_EndsLoop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunSub(Observer, 'SUBB', true);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'SB 1 t=y f=Entry No.: 1..3');
        Observer.Expect('l2', 'SA 1 t=y f=Entry No.: 1');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('left', '2;3;');
        Observer.Verify();
    end;

    // CLAIM: on that table DeleteAll(false) runs both events per row (RunTrigger false) with the caller's filter; all rows go.
    [Test]
    procedure DeleteAllFalse_Sub_NoAct_SubscribersRunPerRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunSub(Observer, '', false);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'SB 1 t=n f=Entry No.: 1..3');
        Observer.Expect('l2', 'SA 1 t=n f=Entry No.: 1..3');
        Observer.Expect('l3', 'SB 2 t=n f=Entry No.: 1..3');
        Observer.Expect('l4', 'SA 2 t=n f=Entry No.: 1..3');
        Observer.Expect('l5', 'SB 3 t=n f=Entry No.: 1..3');
        Observer.Expect('l6', 'SA 3 t=n f=Entry No.: 1..3');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('left', '');
        Observer.Verify();
    end;

    // CLAIM: on that table DeleteAll(false) with SetRange to the own row in row 1's OnBeforeDeleteEvent ends the loop (2, 3 left).
    [Test]
    procedure DeleteAllFalse_Sub_SetRangeOwnRowInOnBeforeDeleteEvent_EndsLoop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunSub(Observer, 'SUBB', false);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'SB 1 t=n f=Entry No.: 1..3');
        Observer.Expect('l2', 'SA 1 t=n f=Entry No.: 1');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('left', '2;3;');
        Observer.Verify();
    end;

    // CLAIM: DeleteAll(false) on the table with extension and subscribers runs only the two events per row, with the caller's filter.
    [Test]
    procedure DeleteAllFalse_Evt_NoAct_OnlySubscribersRunPerRow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunEvtFalse(Observer, '');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'SB 1 t=n f=Entry No.: 1..3');
        Observer.Expect('l2', 'SA 1 t=n f=Entry No.: 1..3');
        Observer.Expect('l3', 'SB 2 t=n f=Entry No.: 1..3');
        Observer.Expect('l4', 'SA 2 t=n f=Entry No.: 1..3');
        Observer.Expect('l5', 'SB 3 t=n f=Entry No.: 1..3');
        Observer.Expect('l6', 'SA 3 t=n f=Entry No.: 1..3');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('left', '');
        Observer.Verify();
    end;

    // CLAIM: DeleteAll(false) there with Rec.SetRange("Entry No.", 1) in row 1's OnBeforeDeleteEvent ends the loop (rows 2, 3 left).
    [Test]
    procedure DeleteAllFalse_Evt_SetRangeOwnRowInOnBeforeDeleteEvent_EndsLoop()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunEvtFalse(Observer, 'SUBB');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'SB 1 t=n f=Entry No.: 1..3');
        Observer.Expect('l2', 'SA 1 t=n f=Entry No.: 1');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('left', '2;3;');
        Observer.Verify();
    end;

    // CLAIM: under a descending caller SetRange("Entry No.", 3) in row 3's OnDelete (the first to run) ends the loop (1, 2 left).
    [Test]
    procedure DeleteAllTrue_CallerDescending_SetRangeOwnRowInFirst_EndsLoop()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT DRV Row";
    begin
        Initialize();
        Seed(3);
        SetMode(3, 'R3');
        Log.Reset();
        R.Ascending(false);
        R.SetRange("Entry No.", 1, 3);
        R.DeleteAll(true);
        ObserveRun(Observer, R);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'D 3 n=ROW3 f=Entry No.: 1..3');
        Observer.Expect('l2', 'A 3 n=ROW3 f=Entry No.: 3 v=VERSION(1) SORTING(Entry No.) ORDER(Descending) WHERE(Entry No.=FILTER(3))');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) ORDER(Descending) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('left', '1;2;');
        Observer.Verify();
    end;

    // Round 3. Helpers first, then the tests.

    // The first company other than the current one ('' when the database has only one company).
    local procedure OtherCompanyName(): Text
    var
        Company: Record Company;
    begin
        Company.SetFilter(Name, '<>%1', CompanyName());
        if Company.FindFirst() then
            exit(Company.Name);
        exit('');
    end;

    // Rows 1..Count here (Note ROW<n>, no Mode) and in another company (Note OTH<n>, row 1 with FirstMode); the caller moves to the
    // other company with ChangeCompany, sets SetRange FromNo..ToNo and runs DeleteAll(true) inside asserterror, which ends with
    // Error('NOERR') when BC raised nothing (nothing is committed: the rollback removes the rows of both companies). other-company: a
    // second company exists; err: the error that ended the run; cf, cv, left (rows left in the other company), lefthere (rows left in
    // this company): read inside before NOERR ('-' when BC raised).
    local procedure RunOtherCompany(var Observer: Codeunit "Probe Observer"; Count: Integer; FirstMode: Code[20]; FromNo: Integer; ToNo: Integer)
    var
        R: Record "LT DRV Row";
        O: Record "LT DRV Row";
        Name: Text;
        Left: Text;
        InF: Text;
        InV: Text;
        InHere: Text;
        i: Integer;
    begin
        Name := OtherCompanyName();
        Observer.Observe('other-company', Format(Name <> ''));
        if Name = '' then
            exit;
        Seed(Count);
        O.ChangeCompany(Name);
        O.DeleteAll(false);
        for i := 1 to Count do begin
            O.Init();
            O."Entry No." := i;
            O.Note := 'OTH' + Format(i);
            O.Grp := GrpOf(i);
            if i = 1 then
                O.Mode := FirstMode;
            O.Insert(false);
        end;
        Log.Reset();
        InF := '-';
        InV := '-';
        Left := '-';
        InHere := '-';
        asserterror begin
            R.ChangeCompany(Name);
            R.SetRange("Entry No.", FromNo, ToNo);
            R.DeleteAll(true);
            InF := R.GetFilters();
            InV := R.GetView();
            Left := '';
            O.Reset();
            if O.FindSet() then
                repeat
                    Left += Format(O."Entry No.") + ';';
                until O.Next() = 0;
            InHere := LeftRows();
            Error('NOERR');
        end;
        Observer.ObserveError('err');
        ObserveLog(Observer);
        Observer.Observe('cf', InF);
        Observer.Observe('cv', InV);
        Observer.Observe('left', Left);
        Observer.Observe('lefthere', InHere);
    end;

    // Rows 1..Count of "LT DRV TT Row" (TableType = Temporary; row 1 with FirstMode), inserted and deleted through one record
    // variable, DeleteAll(true) under SetRange FromNo..ToNo. tmp: IsTemporary of the caller's record.
    local procedure RunTableTypeTemp(var Observer: Codeunit "Probe Observer"; Count: Integer; FirstMode: Code[20]; FromNo: Integer; ToNo: Integer)
    var
        TT: Record "LT DRV TT Row";
        Left: Text;
        i: Integer;
    begin
        Observer.Observe('tmp', Format(TT.IsTemporary()));
        for i := 1 to Count do begin
            TT.Init();
            TT."Entry No." := i;
            TT.Note := 'ROW' + Format(i);
            TT.Grp := GrpOf(i);
            if i = 1 then
                TT.Mode := FirstMode;
            TT.Insert(false);
        end;
        Log.Reset();
        TT.SetRange("Entry No.", FromNo, ToNo);
        TT.DeleteAll(true);
        ObserveLog(Observer);
        Observer.Observe('cf', TT.GetFilters());
        Observer.Observe('cv', TT.GetView());
        TT.Reset();
        if TT.FindSet() then
            repeat
                Left += Format(TT."Entry No.") + ';';
            until TT.Next() = 0;
        Observer.Observe('left', Left);
    end;

    // CLAIM: after ChangeCompany the other company's rows 1-3 run with the caller's filter; the session company's rows all stay.
    [Test]
    procedure DeleteAllTrue_ChangeCompany_NoAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunOtherCompany(Observer, 4, '', 1, 3);
        Observer.Expect('other-company', 'Yes');
        Observer.Expect('err|text', 'NOERR');
        Observer.Expect('err|code', 'Dialog');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'D 1 n=OTH1 f=Entry No.: 1..3');
        Observer.Expect('l2', 'D 2 n=OTH2 f=Entry No.: 1..3');
        Observer.Expect('l3', 'D 3 n=OTH3 f=Entry No.: 1..3');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('left', '4;');
        Observer.Expect('lefthere', '1;2;3;4;');
        Observer.Verify();
    end;

    // CLAIM: after ChangeCompany SetRange to the own row in row 1's OnDelete under 1..4 ends the loop (rows 2-4 left there).
    [Test]
    procedure DeleteAllTrue_ChangeCompany_SetRangeOwnRowInFirst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunOtherCompany(Observer, 4, 'RANGE', 1, 4);
        Observer.Expect('other-company', 'Yes');
        Observer.Expect('err|text', 'NOERR');
        Observer.Expect('err|code', 'Dialog');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'D 1 n=OTH1 f=Entry No.: 1..4');
        Observer.Expect('l2', 'A 1 n=OTH1 f=Entry No.: 1 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1))');
        Observer.Expect('cf', 'Entry No.: 1..4');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..4))');
        Observer.Expect('left', '2;3;4;');
        Observer.Expect('lefthere', '1;2;3;4;');
        Observer.Verify();
    end;

    // CLAIM: after ChangeCompany SetFilter("Entry No.", '1..9') in row 1's OnDelete under 1..2 runs rows 2-4 with 1..9.
    [Test]
    procedure DeleteAllTrue_ChangeCompany_SetFilterWiderInFirst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunOtherCompany(Observer, 4, 'F19', 1, 2);
        Observer.Expect('other-company', 'Yes');
        Observer.Expect('err|text', 'NOERR');
        Observer.Expect('err|code', 'Dialog');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'D 1 n=OTH1 f=Entry No.: 1..2');
        Observer.Expect('l2', 'A 1 n=OTH1 f=Entry No.: 1..9 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..9))');
        Observer.Expect('l3', 'D 2 n=OTH2 f=Entry No.: 1..9');
        Observer.Expect('l4', 'D 3 n=OTH3 f=Entry No.: 1..9');
        Observer.Expect('l5', 'D 4 n=OTH4 f=Entry No.: 1..9');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..2))');
        Observer.Expect('left', '');
        Observer.Expect('lefthere', '1;2;3;4;');
        Observer.Verify();
    end;

    // CLAIM: after ChangeCompany SetRange("Entry No.") in row 1's OnDelete under 1..2 runs rows 2-4 with no filter.
    [Test]
    procedure DeleteAllTrue_ChangeCompany_RemoveRangeInFirst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunOtherCompany(Observer, 4, 'CLEAR', 1, 2);
        Observer.Expect('other-company', 'Yes');
        Observer.Expect('err|text', 'NOERR');
        Observer.Expect('err|code', 'Dialog');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'D 1 n=OTH1 f=Entry No.: 1..2');
        Observer.Expect('l2', 'A 1 n=OTH1 f= v=VERSION(1) SORTING(Entry No.)');
        Observer.Expect('l3', 'D 2 n=OTH2 f=');
        Observer.Expect('l4', 'D 3 n=OTH3 f=');
        Observer.Expect('l5', 'D 4 n=OTH4 f=');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..2))');
        Observer.Expect('left', '');
        Observer.Expect('lefthere', '1;2;3;4;');
        Observer.Verify();
    end;

    // CLAIM: on a TableType = Temporary table the caller and each row's Rec are temporary and Rec carries the caller's filter 1..3.
    [Test]
    procedure DeleteAllTrue_TableTypeTemporary_NoAct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunTableTypeTemp(Observer, 4, '', 1, 3);
        Observer.Expect('tmp', 'Yes');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'D 1 n=ROW1 t=Yes f=Entry No.: 1..3');
        Observer.Expect('l2', 'D 2 n=ROW2 t=Yes f=Entry No.: 1..3');
        Observer.Expect('l3', 'D 3 n=ROW3 t=Yes f=Entry No.: 1..3');
        Observer.Expect('cf', 'Entry No.: 1..3');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..3))');
        Observer.Expect('left', '4;');
        Observer.Verify();
    end;

    // CLAIM: on a TableType = Temporary table SetRange to the own row in row 1's OnDelete under 1..4 ends the loop (rows 2-4 left).
    [Test]
    procedure DeleteAllTrue_TableTypeTemporary_SetRangeOwnRowInFirst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunTableTypeTemp(Observer, 4, 'RANGE', 1, 4);
        Observer.Expect('tmp', 'Yes');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'D 1 n=ROW1 t=Yes f=Entry No.: 1..4');
        Observer.Expect('l2', 'A 1 f=Entry No.: 1 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1))');
        Observer.Expect('cf', 'Entry No.: 1..4');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..4))');
        Observer.Expect('left', '2;3;4;');
        Observer.Verify();
    end;

    // CLAIM: on a TableType = Temporary table SetFilter("Entry No.", '1..9') in row 1's OnDelete under 1..2 runs rows 2-4 with 1..9.
    [Test]
    procedure DeleteAllTrue_TableTypeTemporary_SetFilterWiderInFirst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunTableTypeTemp(Observer, 4, 'F19', 1, 2);
        Observer.Expect('tmp', 'Yes');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'D 1 n=ROW1 t=Yes f=Entry No.: 1..2');
        Observer.Expect('l2', 'A 1 f=Entry No.: 1..9 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..9))');
        Observer.Expect('l3', 'D 2 n=ROW2 t=Yes f=Entry No.: 1..9');
        Observer.Expect('l4', 'D 3 n=ROW3 t=Yes f=Entry No.: 1..9');
        Observer.Expect('l5', 'D 4 n=ROW4 t=Yes f=Entry No.: 1..9');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..2))');
        Observer.Expect('left', '');
        Observer.Verify();
    end;

    // CLAIM: on a TableType = Temporary table SetRange("Entry No.") in row 1's OnDelete under 1..2 runs rows 2-4 with no filter.
    [Test]
    procedure DeleteAllTrue_TableTypeTemporary_RemoveRangeInFirst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunTableTypeTemp(Observer, 4, 'CLEAR', 1, 2);
        Observer.Expect('tmp', 'Yes');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'D 1 n=ROW1 t=Yes f=Entry No.: 1..2');
        Observer.Expect('l2', 'A 1 f= v=VERSION(1) SORTING(Entry No.)');
        Observer.Expect('l3', 'D 2 n=ROW2 t=Yes f=');
        Observer.Expect('l4', 'D 3 n=ROW3 t=Yes f=');
        Observer.Expect('l5', 'D 4 n=ROW4 t=Yes f=');
        Observer.Expect('cf', 'Entry No.: 1..2');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..2))');
        Observer.Expect('left', '');
        Observer.Verify();
    end;

    // CLAIM: SetRange(Grp, 40, 50) in row 1's OnDelete under 1..5 skips rows 2 and 3 (left) and runs rows 4 and 5 with the
    //   narrowed filter, row 5 with Grp loaded.
    [Test]
    procedure DeleteAllTrue_NarrowInFirst_NoActInFourth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(5);
        SetMode(1, 'GRP4050');
        SetMode(5, 'SHOWGRP');
        RunRange(Observer, 1, 5);
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..5');
        Observer.Expect('l2', 'A 1 n=ROW1 f=Entry No.: 1..5, Grp: 40..50 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..5),Grp=FILTER(40..50))');
        Observer.Expect('l3', 'D 4 n=ROW4 f=Entry No.: 1..5, Grp: 40..50');
        Observer.Expect('l4', 'D 5 n=ROW5 f=Entry No.: 1..5, Grp: 40..50');
        Observer.Expect('l5', 'Q 5 ld=y grp=50');
        Observer.Expect('cf', 'Entry No.: 1..5');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..5))');
        Observer.Expect('left', '2;3;');
        Observer.Verify();
    end;

    // CLAIM: after that narrowing SetLoadFields(Note) in row 4's OnDelete changes nothing: row 5 runs with Grp loaded; 2, 3 left.
    [Test]
    procedure DeleteAllTrue_NarrowInFirst_SetLoadFieldsInFourth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(5);
        SetMode(1, 'GRP4050');
        SetMode(4, 'SLF');
        SetMode(5, 'SHOWGRP');
        RunRange(Observer, 1, 5);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..5');
        Observer.Expect('l2', 'A 1 n=ROW1 f=Entry No.: 1..5, Grp: 40..50 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..5),Grp=FILTER(40..50))');
        Observer.Expect('l3', 'D 4 n=ROW4 f=Entry No.: 1..5, Grp: 40..50');
        Observer.Expect('l4', 'A 4 n=ROW4 f=Entry No.: 1..5, Grp: 40..50 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..5),Grp=FILTER(40..50))');
        Observer.Expect('l5', 'D 5 n=ROW5 f=Entry No.: 1..5, Grp: 40..50');
        Observer.Expect('l6', 'Q 5 ld=y grp=50');
        Observer.Expect('cf', 'Entry No.: 1..5');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..5))');
        Observer.Expect('left', '2;3;');
        Observer.Verify();
    end;

    // CLAIM: SetFilter("Entry No.", '1|4..5') in row 1's OnDelete skips rows 2 and 3 (left) and runs rows 4 and 5 with that filter.
    [Test]
    procedure DeleteAllTrue_NarrowKeyInFirst_NoActInFourth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(5);
        SetMode(1, 'F145');
        SetMode(5, 'SHOWGRP');
        RunRange(Observer, 1, 5);
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..5');
        Observer.Expect('l2', 'A 1 n=ROW1 f=Entry No.: 1|4..5 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1|4..5))');
        Observer.Expect('l3', 'D 4 n=ROW4 f=Entry No.: 1|4..5');
        Observer.Expect('l4', 'D 5 n=ROW5 f=Entry No.: 1|4..5');
        Observer.Expect('l5', 'Q 5 ld=y grp=50');
        Observer.Expect('cf', 'Entry No.: 1..5');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..5))');
        Observer.Expect('left', '2;3;');
        Observer.Verify();
    end;

    // CLAIM: after the key narrowing SetLoadFields(Note) in row 4's OnDelete changes nothing: row 5 runs with Grp loaded; 2, 3 left.
    [Test]
    procedure DeleteAllTrue_NarrowKeyInFirst_SetLoadFieldsInFourth()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(5);
        SetMode(1, 'F145');
        SetMode(4, 'SLF');
        SetMode(5, 'SHOWGRP');
        RunRange(Observer, 1, 5);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'D 1 n=ROW1 f=Entry No.: 1..5');
        Observer.Expect('l2', 'A 1 n=ROW1 f=Entry No.: 1|4..5 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1|4..5))');
        Observer.Expect('l3', 'D 4 n=ROW4 f=Entry No.: 1|4..5');
        Observer.Expect('l4', 'A 4 n=ROW4 f=Entry No.: 1|4..5 v=VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1|4..5))');
        Observer.Expect('l5', 'D 5 n=ROW5 f=Entry No.: 1|4..5');
        Observer.Expect('l6', 'Q 5 ld=y grp=50');
        Observer.Expect('cf', 'Entry No.: 1..5');
        Observer.Expect('cv', 'VERSION(1) SORTING(Entry No.) WHERE(Entry No.=FILTER(1..5))');
        Observer.Expect('left', '2;3;');
        Observer.Verify();
    end;
}
