// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-setview-method
// Scope: in-scope
// Fixtures used: tables 73000, 73001 (RfTObjects.al), codeunit 73010 (RfTHelpers.al), Probe Observer
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// SetView/GetView, SetRecFilter, Mark/MarkedOnly/ClearMarks, Copy, SetTable/GetTable, Reset, filter group, CopyFilters, HasFilter, GetFilters.
// BC versions: 29 (27 and 28 by CI)

codeunit 56676 "LT RfT Views Reset"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Marks_Reset_And_Delete()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT RfT Helper";
        RecRef: RecordRef;
    begin
        Helper.Seed();
        RecRef.Open(73001);
        RecRef.FindFirst();
        RecRef.Mark(true);
        RecRef.Reset();
        Observer.Observe('markedonly_after_reset', Format(RecRef.MarkedOnly()));
        Observer.Observe('mark_after_reset', Format(RecRef.Mark()));
        RecRef.MarkedOnly(true);
        Observer.Observe('count_after_reset', Format(RecRef.Count()));
        RecRef.MarkedOnly(false);
        RecRef.FindFirst();
        RecRef.Delete();
        RecRef.MarkedOnly(true);
        Observer.Observe('count_after_delete', Format(RecRef.Count()));
        Observer.Expect('markedonly_after_reset', 'No');
        Observer.Expect('mark_after_reset', 'No');
        Observer.Expect('count_after_reset', '0');
        Observer.Expect('count_after_delete', '0');
        Observer.Verify();
    end;
}
