// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: self-contained tables 72016 to 72018, test codeunit 72009
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: Record.RecordId, TableCaption, TableName, FieldCaption, FieldName, FieldNo, IsTemporary, ChangeCompany (type only), LockTable, ReadIsolation, Consistent, Relation, system fields
// (SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt, SystemModifiedBy exist; no values), CurrentKey, GetPosition/SetPosition, Fields count,
// and the errors for unknown field numbers.
// BC versions: 29 (27 and 28 by CI)

codeunit 56586 "LT RcB Meta Test IsTemporary"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure IsTemporary_Variants()
    var
        Normal: Record "LT RcB Meta";
        Tmp: Record "LT RcB Meta" temporary;
        TableTmp: Record "LT RcB Meta Tmp";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('normal', Format(Normal.IsTemporary()));
        Observer.Observe('temporary var', Format(Tmp.IsTemporary()));
        Observer.Observe('TableType temporary', Format(TableTmp.IsTemporary()));
        Observer.Expect('normal', 'No');
        Observer.Expect('temporary var', 'Yes');
        Observer.Expect('TableType temporary', 'Yes');
        Observer.Verify();
    end;
}
