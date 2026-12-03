// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-insert-method
// Scope: in-scope
// Fixtures used: tables 73000, 73001 (RfTObjects.al), codeunit 73010 (RfTHelpers.al), Probe Observer
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Init, Insert, Modify, Delete, Rename, DeleteAll, Validate, TestField, FieldError on RecordRef/FieldRef.
// BC versions: 29 (27 and 28 by CI)

codeunit 56680 "LT RfT Write Delete"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Delete_Variants()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT RfT Helper";
        RecRef: RecordRef;
        B: Boolean;
    begin
        Helper.Seed();
        RecRef.Open(73001);
        RecRef.Field(1).Value := 'D1';
        Observer.Observe('delete', Format(RecRef.Delete()));
        Observer.Observe('count', Format(RecRef.Count()));
        RecRef.Field(1).Value := 'D2';
        Observer.Observe('delete_true', Format(RecRef.Delete(true)));
        RecRef.Field(1).Value := 'D3';
        Observer.Observe('delete_false', Format(RecRef.Delete(false)));
        Observer.Observe('count_after', Format(RecRef.Count()));
        RecRef.Field(1).Value := 'D1';
        B := RecRef.Delete();
        Observer.Observe('delete_missing', 'no error');
        Observer.Expect('delete', 'Yes');
        Observer.Expect('count', '4');
        Observer.Expect('delete_true', 'Yes');
        Observer.Expect('delete_false', 'Yes');
        Observer.Expect('count_after', '2');
        Observer.Expect('delete_missing', 'no error');
        Observer.Verify();
    end;
}
