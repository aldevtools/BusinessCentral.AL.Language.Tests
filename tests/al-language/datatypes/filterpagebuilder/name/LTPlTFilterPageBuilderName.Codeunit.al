// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/filterpagebuilder/filterpagebuilder-data-type
// Scope: in-scope
// Fixtures used: table 74209 "LT PlT Row" (PlTRow.Table.al), self-contained codeunit 74212 (the handlers observe through the codeunit-level observer)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Members: FilterPageBuilder.AddTable, AddRecord, AddField, AddFieldNo, PageCaption, Count, Name, GetView, SetView, RunModal with a [FilterPageHandler].
// BC versions: 29 (27 and 28 by CI)

codeunit 56381 "LT PlT FilterPageBuilder Name"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure Name_IndexErrors()
    var
        Fpb: FilterPageBuilder;
    begin
        asserterror Observer.Observe('empty', Fpb.Name(1));
        Observer.ObserveError('empty_builder');
        Fpb.AddTable('Rows', Database::"LT PlT Row");
        asserterror Observer.Observe('zero', Fpb.Name(0));
        Observer.ObserveError('zero');
        asserterror Observer.Observe('negative', Fpb.Name(-1));
        Observer.ObserveError('negative');
        asserterror Observer.Observe('past_end', Fpb.Name(2));
        Observer.ObserveError('past_end');
        Observer.Expect('empty_builder|text', 'The filter control index value 1 is out of range. The value must be greater than or equal to 1 and less than or equal to 0.');
        Observer.Expect('empty_builder|code', 'ArgumentOutOfRange');
        Observer.Expect('zero|text', 'The filter control index value 0 is out of range. The value must be greater than or equal to 1 and less than or equal to 1.');
        Observer.Expect('zero|code', 'ArgumentOutOfRange');
        Observer.Expect('negative|text', 'The filter control index value -1 is out of range. The value must be greater than or equal to 1 and less than or equal to 1.');
        Observer.Expect('negative|code', 'ArgumentOutOfRange');
        Observer.Expect('past_end|text', 'The filter control index value 2 is out of range. The value must be greater than or equal to 1 and less than or equal to 1.');
        Observer.Expect('past_end|code', 'ArgumentOutOfRange');
        Observer.Verify();
    end;
}
