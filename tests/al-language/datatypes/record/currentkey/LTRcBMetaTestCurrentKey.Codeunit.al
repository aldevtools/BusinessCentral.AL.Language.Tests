// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: self-contained tables 72016 to 72018, test codeunit 72009
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: Record.RecordId, TableCaption, TableName, FieldCaption, FieldName, FieldNo, IsTemporary, ChangeCompany (type only), LockTable, ReadIsolation, Consistent, Relation, system fields
// (SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt, SystemModifiedBy exist; no values), CurrentKey, GetPosition/SetPosition, Fields count,
// and the errors for unknown field numbers.
// BC versions: 29 (27 and 28 by CI)

codeunit 56585 "LT RcB Meta Test CurrentKey"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure CurrentKey_Default_And_Set()
    var
        Rec: Record "LT RcB Meta";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('default', Rec.CurrentKey());
        Rec.SetCurrentKey("Long Name");
        Observer.Observe('after set', Rec.CurrentKey());
        Rec.SetCurrentKey("Long Name", Id);
        Observer.Observe('after set two', Rec.CurrentKey());
        Rec.SetCurrentKey(Id);
        Observer.Observe('back to pk', Rec.CurrentKey());
        Rec.SetCurrentKey(Dec);
        Observer.Observe('adhoc', Rec.CurrentKey());
        Rec.Reset();
        Observer.Observe('after reset', Rec.CurrentKey());
        Observer.Expect('default', 'Identifier');
        Observer.Expect('after set', 'Long Name Caption,Identifier');
        Observer.Expect('after set two', 'Long Name Caption,Identifier');
        Observer.Expect('back to pk', 'Identifier');
        Observer.Expect('adhoc', 'Dec');
        Observer.Expect('after reset', 'Identifier');
        Observer.Verify();
    end;
}
