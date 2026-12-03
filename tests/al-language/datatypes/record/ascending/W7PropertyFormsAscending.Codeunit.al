// Batch 7 probes: Mark, MarkedOnly, Ascending, FilterGroup, WorkDate, UseRequestPage and ErrorInfo members as assignments and as calls. Observe only.
codeunit 57038 "W7 Property Forms Ascending"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        Row: Record "W7 PF Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Row.Id := 2;
        Row.Insert();
        Row.Id := 3;
        Row.Insert();
    end;

    [Test]
    procedure Ascending_AssignmentAndCall()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "W7 PF Row";
    begin
        Seed();
        Observer.Observe('start', Format(Row.Ascending()));
        Row.Ascending := false;
        Observer.Observe('after assignment, read as call', Format(Row.Ascending()));
        Observer.Observe('after assignment, read as property', Format(Row.Ascending));
        Row.FindFirst();
        Observer.Observe('first row, descending', Format(Row.Id));
        Row.Ascending(true);
        Observer.Observe('after call, read as property', Format(Row.Ascending));
        Row.FindFirst();
        Observer.Observe('first row, ascending', Format(Row.Id));
        Row.Ascending := false;
        Row.Reset();
        Observer.Observe('after Reset', Format(Row.Ascending()));
        Observer.Expect('start', 'Yes');
        Observer.Expect('after assignment, read as call', 'No');
        Observer.Expect('after assignment, read as property', 'No');
        Observer.Expect('first row, descending', '3');
        Observer.Expect('after call, read as property', 'Yes');
        Observer.Expect('first row, ascending', '1');
        Observer.Expect('after Reset', 'Yes');
        Observer.Verify();
    end;
}
