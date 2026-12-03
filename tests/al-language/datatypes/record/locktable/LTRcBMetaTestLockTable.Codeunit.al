// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: self-contained tables 72016 to 72018, test codeunit 72009
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: Record.RecordId, TableCaption, TableName, FieldCaption, FieldName, FieldNo, IsTemporary, ChangeCompany (type only), LockTable, ReadIsolation, Consistent, Relation, system fields
// (SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt, SystemModifiedBy exist; no values), CurrentKey, GetPosition/SetPosition, Fields count,
// and the errors for unknown field numbers.
// BC versions: 29 (27 and 28 by CI)

codeunit 56587 "LT RcB Meta Test LockTable"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure LockTable_Variants()
    var
        Rec: Record "LT RcB Meta";
        Observer: Codeunit "Probe Observer";
    begin
        Rec.DeleteAll();
        Rec.LockTable();
        Observer.Observe('locked', 'ok');
        Rec.LockTable(true);
        asserterror Rec.LockTable(false);
        Observer.ObserveError('af356');
        Observer.Expect('locked', 'ok');
        Observer.Expect('af356|text', 'The request to lock the LT RcB Meta table with a Wait parameter of FALSE is not supported.');
        Observer.Expect('af356|code', 'AL:LockTableBadParm');
        Observer.Verify();
    end;
}
