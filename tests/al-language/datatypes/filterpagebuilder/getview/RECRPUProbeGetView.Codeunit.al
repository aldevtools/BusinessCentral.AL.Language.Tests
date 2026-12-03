// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/library
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), System Application "Base64 Convert" and "Temp Blob"; own tables 76620 to 76622, 76625 and 76626,
//   codeunit 76623 (a manual subscriber), test codeunit 76624
// local object: the OnDelete trigger that logs the order of the deletes, the Media and MediaSet fields whose Tenant Media rows are counted,
//   and a subscriber bound only inside one test are what is under test.
// Probe (al-runner issue 7632): record paths that no corpus test pinned. Area:
//   DeleteAll(true) on a record sorted descending (by Ascending(false), by a descending secondary key) with a stored filter: the order of the
//   OnDelete calls; DeleteAll() and DeleteAll(true) on rows that hold Media and MediaSet values: the Tenant Media rows of those values after it,
//   next to a row-by-row Delete; Count of the Company table; the SystemId a record holds after a failed Insert whose result is used (a
//   temporary record and a normal one with Insert(false, true)); AreFieldsLoaded after a Modify of a record nothing was fetched into, after
//   SetLoadFields without a fetch then Modify, and after Get, Clear and the assignment of one field; SystemRowVersion of a temporary record
//   after Insert and Modify; FilterPageBuilder.GetView with a Boolean filter, localized and not;
//   whether "Filter Helper Triggers".MakeDateFilter is raised for a Date filter text with a piece it cannot read when the filter has
//   placeholders, and in a session whose language is not English;
//   Blob.Length
//   and HasValue of a stored Blob before and after CalcFields; a [FilterPageHandler] that points its RecordRef at another record or table.
// Every test records what BC produced with Observer.Expect and ends in Verify().
// BC versions: 27, 28, 29

codeunit 56589 "REC RPU Probe GetView"
{
    Subtype = Test;
    TestPermissions = Disabled;





    var
        Observer: Codeunit "Probe Observer";
        FilterPageMode: Integer;




    // FilterPageBuilder.GetView of a record with a Boolean filter, localized (true) and not (false).
    [Test]
    procedure FilterPageBuilder_GetView_BooleanFilter()
    var
        Row: Record "REC RPU Row";
        Builder: FilterPageBuilder;
    begin
        Clear(Observer);
        Row.SetRange(Flag, true);
        Builder.AddRecord('Rows', Row);
        Builder.AddField('Rows', Row.Flag);
        Observer.Observe('getview false', Builder.GetView('Rows', false));
        Observer.Observe('getview true', Builder.GetView('Rows', true));
        Clear(Builder);
        Row.SetFilter(Flag, '%1', false);
        Row.SetRange(Grp, 1, 3);
        Builder.AddRecord('Rows', Row);
        Observer.Observe('getview false two', Builder.GetView('Rows', false));
        Observer.Observe('getview true two', Builder.GetView('Rows', true));
        Observer.Expect('getview false', 'VERSION(1) SORTING(Field1) WHERE(Field4=1(1))');
        Observer.Expect('getview true', 'VERSION(1) SORTING(No.) WHERE(Flag=FILTER(true))');
        Observer.Expect('getview false two', 'VERSION(1) SORTING(Field1) WHERE(Field4=1(0),Field6=1(1..3))');
        Observer.Expect('getview true two', 'VERSION(1) SORTING(No.) WHERE(Flag=FILTER(false),Grp=FILTER(1..3))');
        Observer.Verify();
    end;
}
