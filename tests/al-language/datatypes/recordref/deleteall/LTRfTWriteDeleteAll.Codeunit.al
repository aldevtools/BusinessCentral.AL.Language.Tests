// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-insert-method
// Scope: in-scope
// Fixtures used: tables 73000, 73001 (RfTObjects.al), codeunit 73010 (RfTHelpers.al), Probe Observer
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Init, Insert, Modify, Delete, Rename, DeleteAll, Validate, TestField, FieldError on RecordRef/FieldRef.
// BC versions: 29 (27 and 28 by CI)

codeunit 56681 "LT RfT Write DeleteAll"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure DeleteAll_Variants()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT RfT Helper";
        RecRef: RecordRef;
    begin
        Helper.Seed();
        RecRef.Open(73001);
        RecRef.Field(3).SetRange(10, 20);
        RecRef.DeleteAll();
        RecRef.Reset();
        Observer.Observe('after_filtered_delete', Format(RecRef.Count()));
        RecRef.DeleteAll(true);
        Observer.Observe('after_delete_all', Format(RecRef.Count()));
        RecRef.DeleteAll(false);
        Observer.Observe('delete_all_empty', Format(RecRef.Count()));
        Observer.Expect('after_filtered_delete', '3');
        Observer.Expect('after_delete_all', '0');
        Observer.Expect('delete_all_empty', '0');
        Observer.Verify();
    end;
}
