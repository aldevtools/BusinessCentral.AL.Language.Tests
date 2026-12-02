// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: self-contained tables 72016 to 72018, test codeunit 72009
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: Record.RecordId, TableCaption, TableName, FieldCaption, FieldName, FieldNo, IsTemporary, ChangeCompany (type only), LockTable, ReadIsolation, Consistent, Relation, system fields
// (SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt, SystemModifiedBy exist; no values), CurrentKey, GetPosition/SetPosition, Fields count,
// and the errors for unknown field numbers.
// BC versions: 29 (27 and 28 by CI)

codeunit 56582 "LT RcB Meta Test System-fields"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure SystemId_GetBySystemId_Unique()
    var
        Rec: Record "LT RcB Meta";
        Other: Record "LT RcB Meta";
        Observer: Codeunit "Probe Observer";
    begin
        Rec.DeleteAll();
        Rec.Id := 1;
        Rec.Insert();
        Rec.Id := 2;
        Rec.Insert();
        Rec.Get(1);
        Other.Get(2);
        Observer.Observe('different ids', Format(Rec.SystemId <> Other.SystemId));
        Other.GetBySystemId(Rec.SystemId);
        Observer.Observe('GetBySystemId', Format(Other.Id));
        Observer.Observe('GetBySystemId null', Format(Other.GetBySystemId(CreateGuid())));
        Observer.Expect('different ids', 'Yes');
        Observer.Expect('GetBySystemId', '1');
        Observer.Expect('GetBySystemId null', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure SystemId_Rename_Keeps()
    var
        Rec: Record "LT RcB Meta";
        Before: Guid;
        Observer: Codeunit "Probe Observer";
    begin
        Rec.DeleteAll();
        Rec.Id := 1;
        Rec.Insert();
        Rec.Get(1);
        Before := Rec.SystemId;
        Rec.Rename(2);
        Observer.Observe('same after rename', Format(Rec.SystemId = Before));
        Rec.Get(2);
        Observer.Observe('same after get', Format(Rec.SystemId = Before));
        Observer.Expect('same after rename', 'Yes');
        Observer.Expect('same after get', 'Yes');
        Observer.Verify();
    end;
}
