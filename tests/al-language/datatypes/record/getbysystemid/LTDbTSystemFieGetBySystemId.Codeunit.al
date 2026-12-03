// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-system-fields
// Scope: in-scope
// Fixtures used: self-contained tables 70520, 70521
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: system fields SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt, SystemModifiedBy as relations only (null/non-null, stability across reads, Modify, Rename, GetBySystemId, TransferFields, Copy).
// BC versions: 29 (27 and 28 by CI)

codeunit 56283 "LT DbT SystemFie GetBySystemId"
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

    local procedure Add(Id: Integer; Name: Text)
    var
        Rec: Record "LT DbT Sys";
    begin
        Rec.Init();
        Rec.Id := Id;
        Rec.Name := CopyStr(Name, 1, 30);
        Rec.Insert(true);
    end;

    [Test]
    procedure GetBySystemId_RoundTrip()
    var
        A: Record "LT DbT Sys";
        B: Record "LT DbT Sys";
        Found: Boolean;
        Missing: Guid;
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Add(1, 'a');
        Add(2, 'b');
        A.Get(2);
        Found := B.GetBySystemId(A.SystemId);
        Observer.Observe('found', Format(Found));
        Observer.Observe('id', Format(B.Id));
        Observer.Observe('name', B.Name);
        Missing := CreateGuid();
        Found := B.GetBySystemId(Missing);
        Observer.Observe('missing returns', Format(Found));
        Found := B.GetBySystemId(A.SystemId);
        Observer.Observe('id after refind', Format(B.Id));
        Observer.Expect('found', 'Yes');
        Observer.Expect('id', '2');
        Observer.Expect('name', 'b');
        Observer.Expect('missing returns', 'No');
        Observer.Expect('id after refind', '2');
        Observer.Verify();
    end;

    [Test]
    procedure GetBySystemId_NullGuid()
    var
        B: Record "LT DbT Sys";
        NullId: Guid;
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Add(1, 'a');
        Observer.Observe('null guid returns', Format(B.GetBySystemId(NullId)));
        Observer.Expect('null guid returns', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure GetBySystemId_AfterRename()
    var
        A: Record "LT DbT Sys";
        B: Record "LT DbT Sys";
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Add(1, 'a');
        A.Get(1);
        A.Rename(5);
        Observer.Observe('found', Format(B.GetBySystemId(A.SystemId)));
        Observer.Observe('new key', Format(B.Id));
        Observer.Expect('found', 'Yes');
        Observer.Expect('new key', '5');
        Observer.Verify();
    end;

    [Test]
    procedure GetBySystemId_AfterDelete()
    var
        A: Record "LT DbT Sys";
        B: Record "LT DbT Sys";
        Old: Guid;
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Add(1, 'a');
        A.Get(1);
        Old := A.SystemId;
        A.Delete(true);
        Observer.Observe('found after delete', Format(B.GetBySystemId(Old)));
        Observer.Expect('found after delete', 'No');
        Observer.Verify();
    end;
}
