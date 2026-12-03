// Probe: the table's global variables on a page's Rec. An insert or modify the page performs without a field validation before it, and the validations the client runs to stamp filter values on a new row.
// Settles: md:613 (insert of a draft row, modify after an action changed Rec, which globals OnInsert / OnModify see), md:614 (validation run for a filter-stamped default: counter before and after).

codeunit 56895 "W2 Glob Tests OpenNew"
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

    // ---- md:614 ----

    [Test]
    procedure FilterStamp_OpenNewOnFilteredPage()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "W2 Glob Log";
        Pg: TestPage "W2 Glob Filter Card";
    begin
        Seed();
        Pg.OpenNew();
        Observer.Observe('open_log', Log.Take());
        Observer.Observe('category_shown', Pg.Category.Value());
        Pg.ReadRec.Invoke();
        Observer.Observe('counter_after_open', Pg.LastCount.Value());
        Pg.BumpRec.Invoke();
        Observer.Observe('counter_after_bump', Pg.LastCount.Value());
        Pg.Close();
        Observer.Observe('close_log', Log.Take());
        Observer.Expect('open_log', '');
        Observer.Expect('category_shown', '');
        Observer.Expect('counter_after_open', '0');
        Observer.Expect('counter_after_bump', '1');
        Observer.Expect('close_log', '');
        Observer.Verify();
    end;
}
