// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-passing-parameters
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 78765..78772 (BVE Row, BVE Log, BVE Describe, BVE Publisher,
//   BVE Subscriber, BVE Subscriber A, BVE Subscriber B, BVE Event View Tests)
// What this probe measures: a record passed by value to an event (integration event, codeunit and table publisher, one to three
//   parameters, two subscribers, a Variant that holds a record). In each case the subscriber sees a fresh view on the copy:
//   key Id, ascending, no filters in groups 0, 2 and 4, no marks, no mark-only mode. The caller keeps its own filters, sort
//   order, ascending flag and marks after the event returns. The copy still carries the current row and the row count.
//   Each case runs with a fresh record and after Find, FindSet/Next, FindLast, FindMinus, Get, SetAscending(false) or marking.
// Measured on: BC 27.5, 28.5, 29.0 (same result on all three, no version guard needed).
// Not measured: filter groups 1 and -1 in the event cells, a caller standing in filter group 2, SetLoadFields before the event,
//   a temporary record, a manually bound subscriber, report or page publishers, a record passed as var to an event.
//   GetAscending on a non-key field is not part of this probe: BC raises an error for it ("not part of the current sorting").

codeunit 56593 "BVE Event View Tests FindLast"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Publisher: Codeunit "BVE Publisher";
        Log: Codeunit "BVE Log";

    // Rows 1 (C-NAME, Open, 30), 2 (B-NAME, Posted, 20), 3 (A-NAME, Open, 10), 4 (D-NAME, Posted, 40).
    local procedure Seed()
    var
        Row: Record "BVE Row";
    begin
        Row.DeleteAll();
        AddRow(1, 'C-NAME', Row.Status::Open, 30);
        AddRow(2, 'B-NAME', Row.Status::Posted, 20);
        AddRow(3, 'A-NAME', Row.Status::Open, 10);
        AddRow(4, 'D-NAME', Row.Status::Posted, 40);
        Log.Reset();
    end;

    local procedure AddRow(Id: Integer; Name: Text[20]; Status: Option; Amount: Decimal)
    var
        Row: Record "BVE Row";
    begin
        Row.Id := Id;
        Row.Name := Name;
        Row.Status := Status;
        Row.Amount := Amount;
        Row.Insert();
    end;

    local procedure ObserveCaller(var Observer: Codeunit "Probe Observer"; var Row: Record "BVE Row"; Note: Text)
    begin
        Observer.Observe('note', Note);
        Observer.Observe('caller after', 'row=' + Format(Row.Id) + ' grp=' + Format(Row.FilterGroup()) + ' view=' + Row.GetView()
            + ' mark=' + Format(Row.Mark()) + ' mo=' + Format(Row.MarkedOnly()));
    end;

    [Test]
    procedure EventView_TablePublisher_FindLast_Group2_SetAscendingFalse()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVE Row";
        Note: Text;
    begin
        Seed();
        Note := 'x';
        Row.FilterGroup(2);
        Row.SetRange(Status, Row.Status::Posted);
        Row.FilterGroup(0);
        Row.SetCurrentKey(Name);
        Row.SetAscending(Name, false);
        Row.FindLast();
        Row.RaiseFromTable(Note);
        Observer.Observe('subscriber', Log.Take('table'));
        ObserveCaller(Observer, Row, Note);
        Observer.Expect('subscriber', 'row=2/B-NAME/Posted/20 grp=0 f0={} f2={} f4={} key=Id asc=Yes view=VERSION(1) SORTING(Id) n=4 mark=No mo=No marked=0 next=1:3 find==Yes:3');
        Observer.Expect('note', 'x+table');
        Observer.Expect('caller after', 'row=2 grp=0 view=VERSION(1) SORTING(Name) ORDER(Descending) mark=No mo=No');
        Observer.Verify();
    end;
}
