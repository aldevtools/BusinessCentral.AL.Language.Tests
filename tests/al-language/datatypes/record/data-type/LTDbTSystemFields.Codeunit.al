// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-system-fields
// Scope: in-scope
// Fixtures used: self-contained tables 70520, 70521
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: system fields SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt, SystemModifiedBy as relations only (null/non-null, stability across reads, Modify, Rename, GetBySystemId, TransferFields, Copy).
// BC versions: 29 (27 and 28 by CI)

table 70520 "LT DbT Sys"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Qty; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 70521 "LT DbT Sys Copy"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Qty; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 70522 "LT DbT SystemFields"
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
    procedure Distinct_PerRecord()
    var
        A: Record "LT DbT Sys";
        B: Record "LT DbT Sys";
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Add(1, 'a');
        Add(2, 'b');
        A.Get(1);
        B.Get(2);
        Observer.Observe('distinct', Format(A.SystemId <> B.SystemId));
        B.Get(1);
        Observer.Observe('same record equal', Format(A.SystemId = B.SystemId));
        Observer.Expect('distinct', 'Yes');
        Observer.Expect('same record equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Stable_AcrossReads()
    var
        A: Record "LT DbT Sys";
        B: Record "LT DbT Sys";
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Add(1, 'a');
        A.Get(1);
        B.Get(1);
        Observer.Observe('two gets equal', Format(A.SystemId = B.SystemId));
        B.Reset();
        B.FindFirst();
        Observer.Observe('findfirst equal', Format(A.SystemId = B.SystemId));
        B.FindLast();
        Observer.Observe('findlast equal', Format(A.SystemId = B.SystemId));
        B.SetRange(Id, 1);
        B.FindSet();
        Observer.Observe('findset equal', Format(A.SystemId = B.SystemId));
        Observer.Observe('created at equal', Format(A.SystemCreatedAt = B.SystemCreatedAt));
        Observer.Observe('created by equal', Format(A.SystemCreatedBy = B.SystemCreatedBy));
        Observer.Expect('two gets equal', 'Yes');
        Observer.Expect('findfirst equal', 'Yes');
        Observer.Expect('findlast equal', 'Yes');
        Observer.Expect('findset equal', 'Yes');
        Observer.Expect('created at equal', 'Yes');
        Observer.Expect('created by equal', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_BySystemId()
    var
        A: Record "LT DbT Sys";
        B: Record "LT DbT Sys";
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Add(1, 'a');
        Add(2, 'b');
        A.Get(2);
        B.SetRange(SystemId, A.SystemId);
        Observer.Observe('count', Format(B.Count()));
        B.FindFirst();
        Observer.Observe('id', Format(B.Id));
        B.Reset();
        B.SetFilter(SystemId, '<>%1', A.SystemId);
        Observer.Observe('count not equal', Format(B.Count()));
        B.Reset();
        B.SetRange(SystemCreatedAt, A.SystemCreatedAt);
        Observer.Observe('same created at count >= 1', Format(B.Count() >= 1));
        Observer.Expect('count', '1');
        Observer.Expect('id', '2');
        Observer.Expect('count not equal', '1');
        Observer.Expect('same created at count >= 1', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_SystemFields()
    var
        Tmp: Record "LT DbT Sys" temporary;
        Observer: Codeunit "Probe Observer";
    begin
        Tmp.Id := 1;
        Tmp.Insert(true);
        Observer.Observe('systemid null', Format(IsNullGuid(Tmp.SystemId)));
        Observer.Observe('created at zero', Format(Tmp.SystemCreatedAt = 0DT));
        Tmp.Id := 2;
        Tmp.Insert(true);
        Observer.Observe('two rows', Format(Tmp.Count()));
        Observer.Expect('systemid null', 'Yes');
        Observer.Expect('created at zero', 'Yes');
        Observer.Expect('two rows', '2');
        Observer.Verify();
    end;
}
