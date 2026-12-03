// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/filterpagebuilder/filterpagebuilder-data-type
// Scope: in-scope
// Fixtures used: table 74209 "LT PlT Row" (PlTRow.Table.al), self-contained codeunit 74212 (the handlers observe through the codeunit-level observer)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Members: FilterPageBuilder.AddTable, AddRecord, AddField, AddFieldNo, PageCaption, Count, Name, GetView, SetView, RunModal with a [FilterPageHandler].
// BC versions: 29 (27 and 28 by CI)

codeunit 56383 "LT PlT FilterPageBu AddFieldNo"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure AddFieldNo_Variants()
    var
        Fpb: FilterPageBuilder;
        Row: Record "LT PlT Row";
    begin
        Fpb.AddTable('Rows', Database::"LT PlT Row");
        Fpb.AddFieldNo('Rows', 1);
        Observer.Observe('add_field_no', 'no error');
        Fpb.AddFieldNo('Rows', 2, 'xyz');
        Observer.Observe('add_field_no_filter', 'no error');
        Observer.Observe('view_after', Fpb.GetView('Rows'));
        Fpb.AddFieldNo('Rows', 3, '1..9');
        Observer.Observe('view_after_amount', Fpb.GetView('Rows'));
        Observer.Expect('add_field_no', 'no error');
        Observer.Expect('add_field_no_filter', 'no error');
        Observer.Expect('view_after', 'VERSION(1) SORTING(No.) WHERE(Name=FILTER(xyz))');
        Observer.Expect('view_after_amount', 'VERSION(1) SORTING(No.) WHERE(Name=FILTER(xyz),Amount=FILTER(1..9))');
        Observer.Verify();
    end;
}
