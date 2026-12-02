// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-system-fields
// Scope: in-scope
// Fixtures used: self-contained tables 70520, 70521
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: system fields SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt, SystemModifiedBy as relations only (null/non-null, stability across reads, Modify, Rename, GetBySystemId, TransferFields, Copy).
// BC versions: 29 (27 and 28 by CI)

codeunit 56284 "LT DbT SystemFields Insert"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Prep()
    var
        Rec: Record "LT DbT Sys";
        Cp: Record "LT DbT Sys Copy";
    begin
        Rec.DeleteAll(false);
        Cp.DeleteAll(false);
    end;

    [Test]
    procedure Insert_SystemFieldsSet()
    var
        Rec: Record "LT DbT Sys";
        Observer: Codeunit "Probe Observer";
        NullId: Guid;
    begin
        Prep();
        Rec.Init();
        Rec.Id := 1;
        Observer.Observe('systemid before insert null', Format(Rec.SystemId = NullId));
        Rec.Insert(true);
        Observer.Observe('systemid after insert null', Format(Rec.SystemId = NullId));
        Observer.Observe('created at after insert zero', Format(Rec.SystemCreatedAt = 0DT));
        Observer.Observe('modified at after insert zero', Format(Rec.SystemModifiedAt = 0DT));
        Observer.Observe('created by null', Format(IsNullGuid(Rec.SystemCreatedBy)));
        Observer.Observe('modified by null', Format(IsNullGuid(Rec.SystemModifiedBy)));
        Rec.Get(1);
        Observer.Observe('systemid after get null', Format(IsNullGuid(Rec.SystemId)));
        Observer.Observe('created at after get zero', Format(Rec.SystemCreatedAt = 0DT));
        Observer.Observe('modified at >= created at', Format(Rec.SystemModifiedAt >= Rec.SystemCreatedAt));
        Observer.Observe('created by null after get', Format(IsNullGuid(Rec.SystemCreatedBy)));
        Observer.Observe('modified by null after get', Format(IsNullGuid(Rec.SystemModifiedBy)));
        Observer.Expect('systemid before insert null', 'Yes');
        Observer.Expect('systemid after insert null', 'No');
        Observer.Expect('created at after insert zero', 'No');
        Observer.Expect('modified at after insert zero', 'No');
        Observer.Expect('created by null', 'No');
        Observer.Expect('modified by null', 'No');
        Observer.Expect('systemid after get null', 'No');
        Observer.Expect('created at after get zero', 'No');
        Observer.Expect('modified at >= created at', 'Yes');
        Observer.Expect('created by null after get', 'No');
        Observer.Expect('modified by null after get', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_InsertFalse()
    var
        Rec: Record "LT DbT Sys";
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Rec.Id := 1;
        Rec.Insert(false);
        Rec.Get(1);
        Observer.Observe('systemid null', Format(IsNullGuid(Rec.SystemId)));
        Observer.Observe('created at zero', Format(Rec.SystemCreatedAt = 0DT));
        Observer.Observe('modified >= created', Format(Rec.SystemModifiedAt >= Rec.SystemCreatedAt));
        Observer.Expect('systemid null', 'No');
        Observer.Expect('created at zero', 'No');
        Observer.Expect('modified >= created', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_ExplicitSystemId()
    var
        Rec: Record "LT DbT Sys";
        Wanted: Guid;
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Wanted := CreateGuid();
        Rec.Init();
        Rec.Id := 1;
        Rec.SystemId := Wanted;
        Rec.Insert(true);
        Observer.Observe('kept after insert', Format(Rec.SystemId = Wanted));
        Rec.Get(1);
        Observer.Observe('kept after get', Format(Rec.SystemId = Wanted));
        Observer.Expect('kept after insert', 'No');
        Observer.Expect('kept after get', 'No');
        Observer.Verify();
    end;
}
