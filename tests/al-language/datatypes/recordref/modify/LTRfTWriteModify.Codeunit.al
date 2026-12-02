// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-insert-method
// Scope: in-scope
// Fixtures used: tables 73000, 73001 (RfTObjects.al), codeunit 73010 (RfTHelpers.al), Probe Observer
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Init, Insert, Modify, Delete, Rename, DeleteAll, Validate, TestField, FieldError on RecordRef/FieldRef.
// BC versions: 29 (27 and 28 by CI)

codeunit 56679 "LT RfT Write Modify"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Modify_Variants()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT RfT Helper";
        RecRef: RecordRef;
        Rec: Record "LT RfT Data";
    begin
        Helper.Seed();
        RecRef.Open(73001);
        Rec.Code := 'D1';
        RecRef.Get(Rec.RecordId());
        RecRef.Field(2).Value := 'changed';
        Observer.Observe('modify', Format(RecRef.Modify()));
        Rec.Get('D1');
        Observer.Observe('txt', Rec.Txt);
        RecRef.Field(2).Value := 'changed2';
        Observer.Observe('modify_true', Format(RecRef.Modify(true)));
        RecRef.Field(2).Value := 'changed3';
        Observer.Observe('modify_false', Format(RecRef.Modify(false)));
        Observer.Expect('modify', 'Yes');
        Observer.Expect('txt', 'changed');
        Observer.Expect('modify_true', 'Yes');
        Observer.Expect('modify_false', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_Missing_Row()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT RfT Helper";
        RecRef: RecordRef;
        B: Boolean;
    begin
        Helper.Seed();
        RecRef.Open(73001);
        RecRef.Field(1).Value := 'NOPE';
        B := RecRef.Modify();
        Observer.Observe('modify_missing', 'no error');
        Observer.Expect('modify_missing', 'no error');
        Observer.Verify();
    end;
}
