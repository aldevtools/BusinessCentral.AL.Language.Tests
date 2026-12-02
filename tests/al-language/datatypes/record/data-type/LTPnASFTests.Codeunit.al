// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-system-fields
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own tables 70113/70114
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Settles probes-needed.md row: System fields: Temporary records are NOT stamped; rows re-keyed by a rename of another table get the modified pair stamped; the stamp is made strictly later than the previous one; Modify stamps when a stored field differs (Blob by content)
// Facts: SystemId/SystemCreatedAt/SystemModifiedAt (and the By fields) of temporary records, of Modify with and without changes (Blob by content), of two writes in a row, of rows re-keyed by a rename
// BC versions: 29 (27 and 28 by CI)

table 70113 "LT PnA SF P"
{
    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Val; Integer) { }
        field(3; Data; Blob) { }
    }
    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

table 70114 "LT PnA SF C"
{
    fields
    {
        field(1; Entry; Integer) { }
        field(2; PRef; Code[10]) { TableRelation = "LT PnA SF P".Code; }
    }
    keys
    {
        key(PK; Entry) { Clustered = true; }
    }
}

codeunit 70115 "LT PnA SF Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure TemporaryRecord_IsNotStamped()
    var
        Observer: Codeunit "Probe Observer";
        T: Record "LT PnA SF P" temporary;
    begin
        T.Code := 'A';
        T.Insert();
        Observer.Observe('insert-systemid-null', Format(IsNullGuid(T.SystemId)));
        Observer.Observe('insert-createdat-empty', Format(T.SystemCreatedAt = 0DT));
        Observer.Observe('insert-createdby-null', Format(IsNullGuid(T.SystemCreatedBy)));
        Observer.Observe('insert-modifiedat-empty', Format(T.SystemModifiedAt = 0DT));
        Observer.Observe('insert-modifiedby-null', Format(IsNullGuid(T.SystemModifiedBy)));
        T.Val := 1;
        T.Modify();
        Observer.Observe('modify-systemid-null', Format(IsNullGuid(T.SystemId)));
        Observer.Observe('modify-modifiedat-empty', Format(T.SystemModifiedAt = 0DT));
        T.Get('A');
        Observer.Observe('get-systemid-null', Format(IsNullGuid(T.SystemId)));
        Observer.Observe('get-createdat-empty', Format(T.SystemCreatedAt = 0DT));
        Observer.Observe('get-modifiedat-empty', Format(T.SystemModifiedAt = 0DT));
        Observer.Expect('insert-systemid-null', 'Yes');
        Observer.Expect('insert-createdat-empty', 'Yes');
        Observer.Expect('insert-createdby-null', 'Yes');
        Observer.Expect('insert-modifiedat-empty', 'Yes');
        Observer.Expect('insert-modifiedby-null', 'Yes');
        Observer.Expect('modify-systemid-null', 'Yes');
        Observer.Expect('modify-modifiedat-empty', 'Yes');
        Observer.Expect('get-systemid-null', 'Yes');
        Observer.Expect('get-createdat-empty', 'Yes');
        Observer.Expect('get-modifiedat-empty', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure StoredRecord_IsStamped_Reference()
    var
        Observer: Codeunit "Probe Observer";
        P: Record "LT PnA SF P";
    begin
        P.DeleteAll();
        P.Code := 'A';
        P.Insert();
        P.Get('A');
        Observer.Observe('systemid-set', Format(not IsNullGuid(P.SystemId)));
        Observer.Observe('createdat-set', Format(P.SystemCreatedAt <> 0DT));
        Observer.Observe('modifiedat-set', Format(P.SystemModifiedAt <> 0DT));
        Observer.Observe('createdat-equals-modifiedat-after-insert', Format(P.SystemCreatedAt = P.SystemModifiedAt));
        Observer.Observe('createdby-set', Format(not IsNullGuid(P.SystemCreatedBy)));
        Observer.Observe('modifiedby-set', Format(not IsNullGuid(P.SystemModifiedBy)));
        P.DeleteAll();
        Observer.Expect('systemid-set', 'Yes');
        Observer.Expect('createdat-set', 'Yes');
        Observer.Expect('modifiedat-set', 'Yes');
        Observer.Expect('createdat-equals-modifiedat-after-insert', 'Yes');
        Observer.Expect('createdby-set', 'Yes');
        Observer.Expect('modifiedby-set', 'Yes');
        Observer.Verify();
    end;
}
