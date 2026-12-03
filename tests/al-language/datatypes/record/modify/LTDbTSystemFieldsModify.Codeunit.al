// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-system-fields
// Scope: in-scope
// Fixtures used: self-contained tables 70520, 70521
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: system fields SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt, SystemModifiedBy as relations only (null/non-null, stability across reads, Modify, Rename, GetBySystemId, TransferFields, Copy).
// BC versions: 29 (27 and 28 by CI)

codeunit 56285 "LT DbT SystemFields Modify"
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
    procedure Modify_KeepsSystemId()
    var
        A: Record "LT DbT Sys";
        B: Record "LT DbT Sys";
        Before: Guid;
        BeforeCreated: DateTime;
        BeforeCreatedBy: Guid;
        BeforeModified: DateTime;
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Add(1, 'a');
        A.Get(1);
        Before := A.SystemId;
        BeforeCreated := A.SystemCreatedAt;
        BeforeCreatedBy := A.SystemCreatedBy;
        BeforeModified := A.SystemModifiedAt;
        A.Name := 'changed';
        A.Modify(true);
        Observer.Observe('systemid on variable after modify', Format(A.SystemId = Before));
        B.Get(1);
        Observer.Observe('systemid after modify', Format(B.SystemId = Before));
        Observer.Observe('created at unchanged', Format(B.SystemCreatedAt = BeforeCreated));
        Observer.Observe('created by unchanged', Format(B.SystemCreatedBy = BeforeCreatedBy));
        Observer.Observe('modified at >= before', Format(B.SystemModifiedAt >= BeforeModified));
        Observer.Observe('modified at >= created at', Format(B.SystemModifiedAt >= B.SystemCreatedAt));
        Observer.Expect('systemid on variable after modify', 'Yes');
        Observer.Expect('systemid after modify', 'Yes');
        Observer.Expect('created at unchanged', 'Yes');
        Observer.Expect('created by unchanged', 'Yes');
        Observer.Expect('modified at >= before', 'Yes');
        Observer.Expect('modified at >= created at', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_Unchanged()
    var
        A: Record "LT DbT Sys";
        B: Record "LT DbT Sys";
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Add(1, 'a');
        A.Get(1);
        A.Modify(true);
        B.Get(1);
        Observer.Observe('systemid', Format(A.SystemId = B.SystemId));
        Observer.Observe('modified at equal', Format(A.SystemModifiedAt = B.SystemModifiedAt));
        Observer.Observe('modified >= created', Format(B.SystemModifiedAt >= B.SystemCreatedAt));
        Observer.Expect('systemid', 'Yes');
        Observer.Expect('modified at equal', 'Yes');
        Observer.Expect('modified >= created', 'Yes');
        Observer.Verify();
    end;
}
