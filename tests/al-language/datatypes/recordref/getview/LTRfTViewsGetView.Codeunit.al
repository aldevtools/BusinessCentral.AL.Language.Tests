// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-setview-method
// Scope: in-scope
// Fixtures used: tables 73000, 73001 (RfTObjects.al), codeunit 73010 (RfTHelpers.al), Probe Observer
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// SetView/GetView, SetRecFilter, Mark/MarkedOnly/ClearMarks, Copy, SetTable/GetTable, Reset, filter group, CopyFilters, HasFilter, GetFilters.
// BC versions: 29 (27 and 28 by CI)

codeunit 56677 "LT RfT Views GetView"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // Corpus issue 668 item 55 (writer br): GetView after SetView and a later filter change on the same RecordRef.
    [Test]
    procedure View_SetViewThenFilterChange_GetView()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT RfT Helper";
        RecRef: RecordRef;
    begin
        Helper.Seed();
        RecRef.Open(73001);
        RecRef.SetView('SORTING(Int) WHERE(Int=FILTER(>=20))');
        Observer.Observe('after setview', RecRef.GetView());
        RecRef.Field(3).SetRange(30);
        Observer.Observe('after setrange same field', RecRef.GetView());
        RecRef.Field(2).SetFilter('Text*');
        Observer.Observe('after setfilter other field', RecRef.GetView());
        Observer.Observe('count', Format(RecRef.Count()));
        RecRef.Field(3).SetRange();
        Observer.Observe('after clearing int', RecRef.GetView(false));
        Observer.Expect('after setview', 'VERSION(1) SORTING(Int,Txt Caption) WHERE(Int=FILTER(>=20))');
        Observer.Expect('after setrange same field', 'VERSION(1) SORTING(Int,Txt Caption) WHERE(Int=FILTER(30))');
        Observer.Expect('after setfilter other field', 'VERSION(1) SORTING(Int,Txt Caption) WHERE(Txt Caption=FILTER(Text*),Int=FILTER(30))');
        Observer.Expect('count', '1');
        Observer.Expect('after clearing int', 'VERSION(1) SORTING(Field3,Field2) WHERE(Field2=1(Text*))');
        Observer.Verify();
    end;
}
