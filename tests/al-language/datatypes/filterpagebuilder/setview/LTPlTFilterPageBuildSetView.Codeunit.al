// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/filterpagebuilder/filterpagebuilder-data-type
// Scope: in-scope
// Fixtures used: table 74209 "LT PlT Row" (PlTRow.Table.al), self-contained codeunit 74212 (the handlers observe through the codeunit-level observer)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Members: FilterPageBuilder.AddTable, AddRecord, AddField, AddFieldNo, PageCaption, Count, Name, GetView, SetView, RunModal with a [FilterPageHandler].
// BC versions: 29 (27 and 28 by CI)

codeunit 56382 "LT PlT FilterPageBuild SetView"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure GetSetView_RoundTrip()
    var
        Fpb: FilterPageBuilder;
    begin
        Fpb.AddTable('Rows', Database::"LT PlT Row");
        Fpb.SetView('Rows', 'WHERE(No.=FILTER(1..3))');
        Observer.Observe('names', Fpb.GetView('Rows'));
        Observer.Observe('no_names', Fpb.GetView('Rows', false));
        Fpb.SetView('Rows', 'SORTING(Name) ORDER(Descending) WHERE(Amount=FILTER(>10),Code=CONST(A))');
        Observer.Observe('sorted', Fpb.GetView('Rows'));
        Observer.Observe('sorted_no_names', Fpb.GetView('Rows', false));
        asserterror Fpb.SetView('Rows', '');
        Observer.ObserveError('af153');
        Observer.Observe('cleared', Fpb.GetView('Rows'));
        Observer.Expect('names', 'VERSION(1) SORTING(No.) WHERE(No.=FILTER(1..3))');
        Observer.Expect('no_names', 'VERSION(1) SORTING(Field1) WHERE(Field1=1(1..3))');
        Observer.Expect('sorted', 'VERSION(1) SORTING(Name) ORDER(Descending) WHERE(Amount=FILTER(>10),Code=FILTER(A))');
        Observer.Expect('sorted_no_names', 'VERSION(1) SORTING(Field2) ORDER(1) WHERE(Field3=1(>10),Field4=1(A))');
        Observer.Expect('af153|text', 'The filter page view cannot be empty.');
        Observer.Expect('af153|code', 'Argument');
        Observer.Expect('cleared', 'VERSION(1) SORTING(Name) ORDER(Descending) WHERE(Amount=FILTER(>10),Code=FILTER(A))');
        Observer.Verify();
    end;
}
