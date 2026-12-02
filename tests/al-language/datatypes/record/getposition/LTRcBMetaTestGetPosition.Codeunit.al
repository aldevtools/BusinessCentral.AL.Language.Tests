// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: self-contained tables 72016 to 72018, test codeunit 72009
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: Record.RecordId, TableCaption, TableName, FieldCaption, FieldName, FieldNo, IsTemporary, ChangeCompany (type only), LockTable, ReadIsolation, Consistent, Relation, system fields
// (SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt, SystemModifiedBy exist; no values), CurrentKey, GetPosition/SetPosition, Fields count,
// and the errors for unknown field numbers.
// BC versions: 29 (27 and 28 by CI)

codeunit 56584 "LT RcB Meta Test GetPosition"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure GetPosition_SetPosition()
    var
        Rec: Record "LT RcB Meta";
        Rec2: Record "LT RcB Meta";
        Pos: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Rec.DeleteAll();
        Rec.Id := 3;
        Rec."Long Name" := 'abc';
        Rec.Insert();
        Pos := Rec.GetPosition();
        Observer.Observe('position', Pos);
        Observer.Observe('position no fields', Rec.GetPosition(false));
        Rec2.SetPosition(Pos);
        Observer.Observe('set position id', Format(Rec2.Id));
        Observer.Observe('found by position', Format(Rec2.Find('=')));
        Observer.Observe('name after find', Rec2."Long Name");
        Rec2.SetPosition(Rec.GetPosition(true));
        Observer.Expect('position', 'Identifier=CONST(3)');
        Observer.Expect('position no fields', 'Field1=0(3)');
        Observer.Expect('set position id', '3');
        Observer.Expect('found by position', 'Yes');
        Observer.Expect('name after find', 'abc');
        Observer.Verify();
    end;
}
