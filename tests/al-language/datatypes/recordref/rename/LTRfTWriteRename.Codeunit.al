// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-insert-method
// Scope: in-scope
// Fixtures used: tables 73000, 73001 (RfTObjects.al), codeunit 73010 (RfTHelpers.al), Probe Observer
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Init, Insert, Modify, Delete, Rename, DeleteAll, Validate, TestField, FieldError on RecordRef/FieldRef.
// BC versions: 29 (27 and 28 by CI)

codeunit 56682 "LT RfT Write Rename"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Rename_Variants()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT RfT Helper";
        RecRef: RecordRef;
        Rec: Record "LT RfT Data";
        B: Boolean;
    begin
        Helper.Seed();
        RecRef.Open(73001);
        Rec.Code := 'D1';
        RecRef.Get(Rec.RecordId());
        Observer.Observe('rename', Format(RecRef.Rename('D1X')));
        Observer.Observe('get_new', Format(Rec.Get('D1X')));
        Observer.Observe('get_old', Format(Rec.Get('D1')));
        Observer.Observe('current_after', Format(RecRef.Field(1).Value));
        asserterror B := RecRef.Rename('D2');
        Observer.ObserveError('rename_existing');
        asserterror B := RecRef.Rename('a', 'b');
        Observer.ObserveError('rename_too_many');
        Observer.Expect('rename', 'Yes');
        Observer.Expect('get_new', 'Yes');
        Observer.Expect('get_old', 'No');
        Observer.Expect('current_after', 'D1X');
        Observer.Expect('rename_existing|text', 'The record in table RfT Data Caption already exists. Identification fields and values: Code Caption=''D2''');
        Observer.Expect('rename_existing|code', 'DB:RecordExists');
        Observer.Expect('rename_too_many|text', 'The number of field arguments does not match the primary key size.');
        Observer.Expect('rename_too_many|code', 'RenameArgument');
        Observer.Verify();
    end;
}
