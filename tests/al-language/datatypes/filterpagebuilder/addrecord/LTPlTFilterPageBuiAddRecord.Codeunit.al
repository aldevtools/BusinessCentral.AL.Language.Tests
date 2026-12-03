// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/filterpagebuilder/filterpagebuilder-data-type
// Scope: in-scope
// Fixtures used: table 74209 "LT PlT Row" (PlTRow.Table.al), self-contained codeunit 74212 (the handlers observe through the codeunit-level observer)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Members: FilterPageBuilder.AddTable, AddRecord, AddField, AddFieldNo, PageCaption, Count, Name, GetView, SetView, RunModal with a [FilterPageHandler].
// BC versions: 29 (27 and 28 by CI)

codeunit 56380 "LT PlT FilterPageBui AddRecord"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure AddRecord_WithFilters()
    var
        Fpb: FilterPageBuilder;
        Row: Record "LT PlT Row";
    begin
        Row.SetFilter("No.", '2..5');
        Row.SetRange(Name, 'abc');
        Fpb.AddRecord('Rows', Row);
        Observer.Observe('count', Format(Fpb.Count()));
        Observer.Observe('view', Fpb.GetView('Rows'));
        Observer.Observe('view_no_names', Fpb.GetView('Rows', false));
        Observer.Expect('count', '1');
        Observer.Expect('view', 'VERSION(1) SORTING(No.) WHERE(No.=FILTER(2..5),Name=FILTER(abc))');
        Observer.Expect('view_no_names', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(2..5),Field2=1(abc))');
        Observer.Verify();
    end;

    [Test]
    procedure AddRecord_NoFiltersAndSorting()
    var
        Fpb: FilterPageBuilder;
        Row: Record "LT PlT Row";
    begin
        Row.SetCurrentKey(Name);
        Row.Ascending(false);
        Fpb.AddRecord('Rows', Row);
        Observer.Observe('view_sorted', Fpb.GetView('Rows'));
        Observer.Expect('view_sorted', 'VERSION(1) SORTING(Name) ORDER(Descending)');
        Observer.Verify();
    end;
}
