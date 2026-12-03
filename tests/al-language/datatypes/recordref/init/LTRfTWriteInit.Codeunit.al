// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-insert-method
// Scope: in-scope
// Fixtures used: tables 73000, 73001 (RfTObjects.al), codeunit 73010 (RfTHelpers.al), Probe Observer
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Init, Insert, Modify, Delete, Rename, DeleteAll, Validate, TestField, FieldError on RecordRef/FieldRef.
// BC versions: 29 (27 and 28 by CI)

codeunit 56683 "LT RfT Write Init"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Init_ClearsFields()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT RfT Helper";
        RecRef: RecordRef;
    begin
        Helper.Seed();
        RecRef.Open(73001);
        RecRef.FindFirst();
        Observer.Observe('before_txt', Format(RecRef.Field(2).Value));
        RecRef.Init();
        Observer.Observe('after_txt', Format(RecRef.Field(2).Value));
        Observer.Observe('after_code', Format(RecRef.Field(1).Value));
        Observer.Observe('after_int', Format(RecRef.Field(3).Value));
        Observer.Observe('after_opt', Format(RecRef.Field(9).Value));
        Observer.Observe('after_col', Format(RecRef.Field(10).Value));
        Observer.Expect('before_txt', 'Text 1');
        Observer.Expect('after_txt', '');
        Observer.Expect('after_code', 'D1');
        Observer.Expect('after_int', '0');
        Observer.Expect('after_opt', 'Erste');
        Observer.Expect('after_col', 'Red');
        Observer.Verify();
    end;
}
