// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-insert-method
// Scope: in-scope
// Fixtures used: tables 73000, 73001 (RfTObjects.al), codeunit 73010 (RfTHelpers.al), Probe Observer
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Init, Insert, Modify, Delete, Rename, DeleteAll, Validate, TestField, FieldError on RecordRef/FieldRef.
// BC versions: 29 (27 and 28 by CI)

codeunit 56684 "LT RfT Write Relation"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure RecordId_And_Rec_Relation()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT RfT Helper";
        RecRef: RecordRef;
        Rec: Record "LT RfT Data";
        RecId: RecordId;
    begin
        Helper.Seed();
        RecRef.Open(73001);
        RecRef.Field(1).Value := 'D1';
        Rec.Code := 'D1';
        Observer.Observe('equal_no_find', Format(RecRef.RecordId() = Rec.RecordId()));
        Observer.Observe('format_no_find', Format(RecRef.RecordId()));
        RecRef.Field(1).Value := 'D9';
        Observer.Observe('format_other', Format(RecRef.RecordId()));
        RecId := RecRef.RecordId();
        Observer.Observe('table_of_id', Format(RecId.TableNo()));
        Observer.Expect('equal_no_find', 'Yes');
        Observer.Expect('format_no_find', 'LT RfT Data: D1');
        Observer.Expect('format_other', 'LT RfT Data: D9');
        Observer.Expect('table_of_id', '73001');
        Observer.Verify();
    end;
}
