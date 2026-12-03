// Probe: the table's global variables on a page's Rec. An insert or modify the page performs without a field validation before it, and the validations the client runs to stamp filter values on a new row.
// Settles: md:613 (insert of a draft row, modify after an action changed Rec, which globals OnInsert / OnModify see), md:614 (validation run for a filter-stamped default: counter before and after).

codeunit 56894 "W2 Glob Tests Modify"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        Row: Record "W2 Glob Row";
        Log: Codeunit "W2 Glob Log";
    begin
        Row.DeleteAll();
        Row."No." := 'A';
        Row.Category := 'stamp';
        Row.Insert();
        Row."No." := 'B';
        Row.Category := 'other';
        Row.Insert();
        Log.Take();
    end;

    [Test]
    procedure Modify_AfterActionChangedRec_NoModifyCall()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "W2 Glob Log";
        Row: Record "W2 Glob Row";
        Pg: TestPage "W2 Glob Card";
    begin
        Seed();
        Pg.OpenEdit();
        Pg.GoToKey('B');
        Pg.BumpRec.Invoke();
        Pg.ChangeRec.Invoke();
        Observer.Observe('counter_after_change', Pg.LastCount.Value());
        Observer.Observe('payload_shown', Pg.Payload.Value());
        Log.Take();
        Pg.Close();
        Observer.Observe('close_log', Log.Take());
        Row.Get('B');
        Observer.Observe('payload_saved', Format(Row.Payload));
        Observer.Observe('seen_by_OnModify', Row.SeenModify);
        Observer.Expect('counter_after_change', '2');
        Observer.Expect('payload_shown', '77');
        Observer.Expect('close_log', '');
        Observer.Expect('payload_saved', '77');
        Observer.Expect('seen_by_OnModify', 'counter=0');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_ActionCallsModifyItself()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "W2 Glob Log";
        Row: Record "W2 Glob Row";
        Pg: TestPage "W2 Glob Card";
    begin
        Seed();
        Pg.OpenEdit();
        Pg.GoToKey('B');
        Pg.BumpRec.Invoke();
        Log.Take();
        Pg.ChangeAndModifyRec.Invoke();
        Observer.Observe('action_log', Log.Take());
        Observer.Observe('counter_after_change', Pg.LastCount.Value());
        Pg.Close();
        Observer.Observe('close_log', Log.Take());
        Row.Get('B');
        Observer.Observe('payload_saved', Format(Row.Payload));
        Observer.Observe('seen_by_OnModify', Row.SeenModify);
        Observer.Expect('action_log', '');
        Observer.Expect('counter_after_change', '2');
        Observer.Expect('close_log', '');
        Observer.Expect('payload_saved', '88');
        Observer.Expect('seen_by_OnModify', '');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_AfterActionThenMoveToAnotherRow()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "W2 Glob Log";
        Row: Record "W2 Glob Row";
        Pg: TestPage "W2 Glob Card";
    begin
        Seed();
        Pg.OpenEdit();
        Pg.GoToKey('B');
        Pg.BumpRec.Invoke();
        Pg.ChangeRec.Invoke();
        Log.Take();
        Pg.GoToKey('A');
        Observer.Observe('move_log', Log.Take());
        Pg.Close();
        Row.Get('B');
        Observer.Observe('payload_saved', Format(Row.Payload));
        Observer.Observe('seen_by_OnModify', Row.SeenModify);
        Observer.Expect('move_log', '');
        Observer.Expect('payload_saved', '77');
        Observer.Expect('seen_by_OnModify', 'counter=0');
        Observer.Verify();
    end;
}
