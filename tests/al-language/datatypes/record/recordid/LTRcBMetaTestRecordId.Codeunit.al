// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: self-contained tables 72016 to 72018, test codeunit 72009
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: Record.RecordId, TableCaption, TableName, FieldCaption, FieldName, FieldNo, IsTemporary, ChangeCompany (type only), LockTable, ReadIsolation, Consistent, Relation, system fields
// (SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt, SystemModifiedBy exist; no values), CurrentKey, GetPosition/SetPosition, Fields count,
// and the errors for unknown field numbers.
// BC versions: 29 (27 and 28 by CI)

codeunit 56583 "LT RcB Meta Test RecordId"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure RecordId_Basics()
    var
        Rec: Record "LT RcB Meta";
        RecId: RecordId;
        Observer: Codeunit "Probe Observer";
    begin
        Rec.DeleteAll();
        Rec.Id := 7;
        Rec.Insert();
        RecId := Rec.RecordId();
        Observer.Observe('format', Format(RecId));
        Observer.Observe('table no matches', Format(RecId.TableNo = Database::"LT RcB Meta"));
        Rec.Id := 8;
        Observer.Observe('follows pk', Format(Rec.RecordId()));
        Observer.Observe('differs', Format(Rec.RecordId() = RecId));
        Rec.Id := 7;
        Observer.Observe('equal', Format(Rec.RecordId() = RecId));
        Observer.Observe('Get by RecordId', Format(Rec.Get(RecId)));
        Observer.Expect('format', 'LT RcB Meta: 7');
        Observer.Expect('table no matches', 'Yes');
        Observer.Expect('follows pk', 'LT RcB Meta: 8');
        Observer.Expect('differs', 'No');
        Observer.Expect('equal', 'Yes');
        Observer.Expect('Get by RecordId', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure RecordId_Empty_And_Composite()
    var
        Rec: Record "LT RcB Meta";
        Rec2: Record "LT RcB Meta Parent";
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('empty record', Format(Rec.RecordId()));
        Rec2.Code := 'C1';
        Observer.Observe('code pk', Format(Rec2.RecordId()));
        Observer.Observe('tableno', Format(Rec2.RecordId().TableNo = Database::"LT RcB Meta Parent"));
        Observer.Expect('empty record', 'LT RcB Meta: 0');
        Observer.Expect('code pk', 'LT RcB Meta Parent: C1');
        Observer.Expect('tableno', 'Yes');
        Observer.Verify();
    end;
}
