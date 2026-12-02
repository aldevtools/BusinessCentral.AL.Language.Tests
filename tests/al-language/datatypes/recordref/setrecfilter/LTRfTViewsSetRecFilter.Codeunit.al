// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-setview-method
// Scope: in-scope
// Fixtures used: tables 73000, 73001 (RfTObjects.al), codeunit 73010 (RfTHelpers.al), Probe Observer
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// SetView/GetView, SetRecFilter, Mark/MarkedOnly/ClearMarks, Copy, SetTable/GetTable, Reset, filter group, CopyFilters, HasFilter, GetFilters.
// BC versions: 29 (27 and 28 by CI)

codeunit 56675 "LT RfT Views SetRecFilter"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure SetRecFilter_Cases()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT RfT Helper";
        RecRef: RecordRef;
    begin
        Helper.Seed();
        RecRef.Open(73001);
        RecRef.FindFirst();
        RecRef.Next(2);
        RecRef.SetRecFilter();
        Observer.Observe('count', Format(RecRef.Count()));
        Observer.Observe('view', RecRef.GetView());
        Observer.Observe('filter_code', RecRef.Field(1).GetFilter());
        Observer.Observe('filter_int', RecRef.Field(3).GetFilter());
        RecRef.Reset();
        RecRef.Init();
        RecRef.SetRecFilter();
        Observer.Observe('blank_pk_view', RecRef.GetView());
        Observer.Observe('blank_pk_count', Format(RecRef.Count()));
        Observer.Expect('count', '1');
        Observer.Expect('view', 'VERSION(1) SORTING(Code Caption) WHERE(Code Caption=FILTER(D3))');
        Observer.Expect('filter_code', 'D3');
        Observer.Expect('filter_int', '');
        Observer.Expect('blank_pk_view', 'VERSION(1) SORTING(Code Caption) WHERE(Code Caption=FILTER(D3))');
        Observer.Expect('blank_pk_count', '1');
        Observer.Verify();
    end;
}
