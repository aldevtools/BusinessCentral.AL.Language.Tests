// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-findset-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own codeunits 60003, 60004, 60007 and tables 60015, 60016
// Facts: which hand-overs keep what ReadIsolation() answers after FindSet(true) (al-runner issue 10532, pull request 11347).
//   RecordRef: Reset, Clear, Close and LockTable end UpdLock; assignment keeps it. A Variant keeps it, also as a parameter, an
//   event argument, an array element and a returned value; a record assigned from it, returned as a record or passed by value
//   does not. Virtual and system tables and a raising FindSet(true) answer UpdLock.
// Probe: values observed on a local BC 28.5 tier; 27.5 and 29.0 checked by the corpus CI.
// BC versions: 27, 28, 29
table 60015 "LT FSH Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Total; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = sum("LT FSH Line".Qty where(RowId = field(Id)));
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(N; Name) { }
    }
}

table 60016 "LT FSH Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; RowId; Integer) { }
        field(3; Qty; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 60004 "LT FSH Publisher"
{
    [IntegrationEvent(false, false)]
    procedure OnByValue(X: Record "LT FSH Row"; var Obs: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnVariant(X: Variant; var Obs: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnByVar(var X: Record "LT FSH Row"; var Obs: Text)
    begin
    end;
}

codeunit 60007 "LT FSH Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT FSH Publisher", 'OnByValue', '', false, false)]
    local procedure ByValue(X: Record "LT FSH Row"; var Obs: Text)
    begin
        Obs := Format(X.ReadIsolation());
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT FSH Publisher", 'OnVariant', '', false, false)]
    local procedure ByVariant(X: Variant; var Obs: Text)
    var
        RecRef: RecordRef;
    begin
        RecRef.GetTable(X);
        Obs := Format(RecRef.ReadIsolation());
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT FSH Publisher", 'OnByVar', '', false, false)]
    local procedure ByVar(var X: Record "LT FSH Row"; var Obs: Text)
    begin
        Obs := Format(X.ReadIsolation());
    end;
}

codeunit 60003 "LT FSH Hand On Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure RecordRefFindSetTrueThenLockTable()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        RecRef.LockTable();
        Obs := Format(RecRef.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefFindSetTrueThenReset()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        RecRef.Reset();
        Obs := Format(RecRef.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefFindSetTrueThenClear()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        Clear(RecRef);
        RecRef.Open(Database::"LT FSH Row");
        Obs := Format(RecRef.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefFindSetTrueThenCloseOpen()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        RecRef.Close();
        RecRef.Open(Database::"LT FSH Row");
        Obs := Format(RecRef.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefFindSetTrueThenSetReadCommitted()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        RecRef.ReadIsolation := IsolationLevel::ReadCommitted;
        Obs := Format(RecRef.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'ReadCommitted');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefFindSetTrueThenSetDefault()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        RecRef.ReadIsolation := IsolationLevel::Default;
        Obs := Format(RecRef.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefSetReadCommittedThenFindSetTrue()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.ReadIsolation := IsolationLevel::ReadCommitted;
        RecRef.FindSet(true);
        Obs := Format(RecRef.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefSetReadUncommittedThenFindSetTrue()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.ReadIsolation := IsolationLevel::ReadUncommitted;
        RecRef.FindSet(true);
        Obs := Format(RecRef.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefLockTableThenFindSetTrue()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.LockTable();
        RecRef.FindSet(true);
        Obs := Format(RecRef.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefLockTableThenFindSet()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.LockTable();
        RecRef.FindSet();
        Obs := Format(RecRef.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefFindSetTrueLockTableFindSet()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        RecRef.LockTable();
        RecRef.FindSet();
        Obs := Format(RecRef.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefFindSetTrueThenFindSetFalse()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        RecRef.FindSet(false);
        Obs := Format(RecRef.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefAssignAfterFindSetTrue()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Dup: RecordRef;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        Dup := RecRef;
        Obs := Format(Dup.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure RecordRefVariantAfterFindSetTrue()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Dup: RecordRef;
        V: Variant;
        Obs: Text;
    begin
        Seed();
        RecRef.Open(Database::"LT FSH Row");
        RecRef.FindSet(true);
        V := RecRef;
        Dup := V;
        Obs := Format(Dup.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VariantRecordAfterFindSetTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        Other: Record "LT FSH Row";
        V: Variant;
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        V := R;
        Other := V;
        Obs := Format(Other.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure VariantParamAfterFindSetTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        Obs := FromVariant(R);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure VariantHeldPassedOn()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        V: Variant;
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        V := R;
        Obs := FromVariant(V);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure GetTableFromVariantAfterFindSetTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        RecRef: RecordRef;
        V: Variant;
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        V := R;
        RecRef.GetTable(V);
        Obs := Format(RecRef.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure EventByValueAfterFindSetTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        Pub: Codeunit "LT FSH Publisher";
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        Pub.OnByValue(R, Obs);
        Obs += ' caller=' + Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default caller=UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure EventByVarAfterFindSetTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        Pub: Codeunit "LT FSH Publisher";
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        Pub.OnByVar(R, Obs);
        Obs += ' caller=' + Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock caller=UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayElementAfterFindSetTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        Arr: array[2] of Record "LT FSH Row";
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        Arr[1] := R;
        Obs := Format(Arr[1].ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure IntegerFindSetTrue()
    var
        Observer: Codeunit "Probe Observer";
        Int: Record Integer;
        Obs: Text;
    begin
        Int.SetRange(Number, 1, 3);
        if Int.FindSet(true) then Obs := 'found ' else Obs := 'none ';
        Obs += Format(Int.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'found UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure IntegerFindSet()
    var
        Observer: Codeunit "Probe Observer";
        Int: Record Integer;
        Obs: Text;
    begin
        Int.SetRange(Number, 1, 3);
        if Int.FindSet() then Obs := 'found ' else Obs := 'none ';
        Obs += Format(Int.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'found Default');
        Observer.Verify();
    end;

    [Test]
    procedure IntegerSetReadCommittedFindSetTrue()
    var
        Observer: Codeunit "Probe Observer";
        Int: Record Integer;
        Obs: Text;
    begin
        Int.ReadIsolation := IsolationLevel::ReadCommitted;
        Int.SetRange(Number, 1, 3);
        if Int.FindSet(true) then;
        Obs := Format(Int.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure DateFindSetTrue()
    var
        Observer: Codeunit "Probe Observer";
        Dt: Record Date;
        Obs: Text;
    begin
        Dt.SetRange("Period Type", Dt."Period Type"::Date);
        Dt.SetRange("Period Start", DMY2Date(1, 1, 2026), DMY2Date(3, 1, 2026));
        if Dt.FindSet(true) then Obs := 'found ' else Obs := 'none ';
        Obs += Format(Dt.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'found UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure DateFindSet()
    var
        Observer: Codeunit "Probe Observer";
        Dt: Record Date;
        Obs: Text;
    begin
        Dt.SetRange("Period Type", Dt."Period Type"::Date);
        Dt.SetRange("Period Start", DMY2Date(1, 1, 2026), DMY2Date(3, 1, 2026));
        if Dt.FindSet() then Obs := 'found ' else Obs := 'none ';
        Obs += Format(Dt.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'found Default');
        Observer.Verify();
    end;

    [Test]
    procedure DateSetReadCommittedFindSetTrue()
    var
        Observer: Codeunit "Probe Observer";
        Dt: Record Date;
        Obs: Text;
    begin
        Dt.ReadIsolation := IsolationLevel::ReadCommitted;
        Dt.SetRange("Period Type", Dt."Period Type"::Date);
        Dt.SetRange("Period Start", DMY2Date(1, 1, 2026), DMY2Date(3, 1, 2026));
        if Dt.FindSet(true) then;
        Obs := Format(Dt.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure AllObjFindSetTrue()
    var
        Observer: Codeunit "Probe Observer";
        AllObjRec: Record AllObj;
        Obs: Text;
    begin
        AllObjRec.SetRange("Object Type", AllObjRec."Object Type"::Table);
        AllObjRec.SetRange("Object ID", 50100);
        if AllObjRec.FindSet(true) then Obs := 'found ' else Obs := 'none ';
        Obs += Format(AllObjRec.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'found UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure AllObjFindSet()
    var
        Observer: Codeunit "Probe Observer";
        AllObjRec: Record AllObj;
        Obs: Text;
    begin
        AllObjRec.SetRange("Object Type", AllObjRec."Object Type"::Table);
        AllObjRec.SetRange("Object ID", 50100);
        if AllObjRec.FindSet() then Obs := 'found ' else Obs := 'none ';
        Obs += Format(AllObjRec.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'found Default');
        Observer.Verify();
    end;

    [Test]
    procedure AllObjSetReadCommittedFindSetTrue()
    var
        Observer: Codeunit "Probe Observer";
        AllObjRec: Record AllObj;
        Obs: Text;
    begin
        AllObjRec.ReadIsolation := IsolationLevel::ReadCommitted;
        AllObjRec.SetRange("Object Type", AllObjRec."Object Type"::Table);
        AllObjRec.SetRange("Object ID", 50100);
        if AllObjRec.FindSet(true) then;
        Obs := Format(AllObjRec.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure FieldFindSetTrue()
    var
        Observer: Codeunit "Probe Observer";
        Fld: Record Field;
        Obs: Text;
    begin
        Fld.SetRange(TableNo, 50100);
        if Fld.FindSet(true) then Obs := 'found ' else Obs := 'none ';
        Obs += Format(Fld.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'found UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure FieldFindSet()
    var
        Observer: Codeunit "Probe Observer";
        Fld: Record Field;
        Obs: Text;
    begin
        Fld.SetRange(TableNo, 50100);
        if Fld.FindSet() then Obs := 'found ' else Obs := 'none ';
        Obs += Format(Fld.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'found Default');
        Observer.Verify();
    end;

    [Test]
    procedure FieldSetReadCommittedFindSetTrue()
    var
        Observer: Codeunit "Probe Observer";
        Fld: Record Field;
        Obs: Text;
    begin
        Fld.ReadIsolation := IsolationLevel::ReadCommitted;
        Fld.SetRange(TableNo, 50100);
        if Fld.FindSet(true) then;
        Obs := Format(Fld.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure UserFindSetTrue()
    var
        Observer: Codeunit "Probe Observer";
        Usr: Record User;
        Obs: Text;
    begin
        if Usr.FindSet(true) then Obs := 'found ' else Obs := 'none ';
        Obs += Format(Usr.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'found UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure UserFindSet()
    var
        Observer: Codeunit "Probe Observer";
        Usr: Record User;
        Obs: Text;
    begin
        if Usr.FindSet() then Obs := 'found ' else Obs := 'none ';
        Obs += Format(Usr.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'found Default');
        Observer.Verify();
    end;

    [Test]
    procedure UserSetReadCommittedFindSetTrue()
    var
        Observer: Codeunit "Probe Observer";
        Usr: Record User;
        Obs: Text;
    begin
        Usr.ReadIsolation := IsolationLevel::ReadCommitted;
        if Usr.FindSet(true) then;
        Obs := Format(Usr.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure TenantWebServiceFindSetTrue()
    var
        Observer: Codeunit "Probe Observer";
        Tws: Record "Tenant Web Service";
        Obs: Text;
    begin
        if Tws.FindSet(true) then Obs := 'found ' else Obs := 'none ';
        Obs += Format(Tws.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'found UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure TenantWebServiceFindSet()
    var
        Observer: Codeunit "Probe Observer";
        Tws: Record "Tenant Web Service";
        Obs: Text;
    begin
        if Tws.FindSet() then Obs := 'found ' else Obs := 'none ';
        Obs += Format(Tws.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'found Default');
        Observer.Verify();
    end;

    [Test]
    procedure TenantWebServiceSetReadCommittedFindSetTrue()
    var
        Observer: Codeunit "Probe Observer";
        Tws: Record "Tenant Web Service";
        Obs: Text;
    begin
        Tws.ReadIsolation := IsolationLevel::ReadCommitted;
        if Tws.FindSet(true) then;
        Obs := Format(Tws.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure IntegerRecordRefFindSetTrue()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        FRef: FieldRef;
        Obs: Text;
    begin
        RecRef.Open(2000000026);
        FRef := RecRef.Field(1);
        FRef.SetRange(1, 3);
        RecRef.FindSet(true);
        Obs := Format(RecRef.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure IntegerFindSetTrueByValue()
    var
        Observer: Codeunit "Probe Observer";
        Int: Record Integer;
        Obs: Text;
    begin
        Int.SetRange(Number, 1, 3);
        Int.FindSet(true);
        Obs := IntByValue(Int) + ' caller=' + Format(Int.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default caller=UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure ChangeCompanySameFindSetTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        Obs: Text;
    begin
        Seed();
        R.ChangeCompany(CompanyName());
        R.FindSet(true);
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure ChangeCompanyAfterFindSetTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        R.ChangeCompany(CompanyName());
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VariantBeforeFindSetTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        RecRef: RecordRef;
        V: Variant;
        Obs: Text;
    begin
        Seed();
        V := R;
        R.FindSet(true);
        RecRef.GetTable(V);
        Obs := Format(RecRef.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure VariantOfVariant()
    var
        Observer: Codeunit "Probe Observer";
        V2: Variant;
        R: Record "LT FSH Row";
        RecRef: RecordRef;
        V: Variant;
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        V := R;
        V2 := V;
        RecRef.GetTable(V2);
        Obs := Format(RecRef.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VariantThenResetSource()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        RecRef: RecordRef;
        V: Variant;
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        V := R;
        R.Reset();
        RecRef.GetTable(V);
        Obs := Format(RecRef.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VariantAssignedLevel()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        RecRef: RecordRef;
        V: Variant;
        Obs: Text;
    begin
        Seed();
        R.ReadIsolation := IsolationLevel::ReadCommitted;
        V := R;
        RecRef.GetTable(V);
        Obs := Format(RecRef.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'ReadCommitted');
        Observer.Verify();
    end;

    [Test]
    procedure VariantParamGetTable()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        Obs := TableOfVariant(R);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VariantHeldParamGetTable()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        V: Variant;
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        V := R;
        Obs := TableOfVariant(V);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VariantVarParamGetTable()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        V: Variant;
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        V := R;
        Obs := TableOfVarVariant(V);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure EventVariantByValue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        Pub: Codeunit "LT FSH Publisher";
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        Pub.OnVariant(R, Obs);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure EventVariantHeld()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        V: Variant;
        Pub: Codeunit "LT FSH Publisher";
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        V := R;
        Pub.OnVariant(V, Obs);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure RecordParamGetTable()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        Obs := TableOfRecord(R);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayByValueElement()
    var
        Observer: Codeunit "Probe Observer";
        Arr: array[2] of Record "LT FSH Row";
        Obs: Text;
    begin
        Seed();
        Arr[1].FindSet(true);
        Obs := FirstOf(Arr) + ' caller=' + Format(Arr[1].ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default caller=UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VariantToRecordThenGetTable()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        Other: Record "LT FSH Row";
        RecRef: RecordRef;
        V: Variant;
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        V := R;
        Other := V;
        RecRef.GetTable(Other);
        Obs := Format(RecRef.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure FlowOverflowFindSetTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        Obs: Text;
    begin
        Seed();
        FillLines();
        R.SetAutoCalcFields(Total);
        asserterror R.FindSet(true);
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure FlowFilterOverflowFindSetTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        Obs: Text;
    begin
        Seed();
        FillLines();
        R.SetFilter(Total, '<>0');
        asserterror R.FindSet(true);
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure FlowOverflowFindSet()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        Obs: Text;
    begin
        Seed();
        FillLines();
        R.SetAutoCalcFields(Total);
        asserterror R.FindSet();
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure FlowOverflowSetReadCommittedFindSetTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        Obs: Text;
    begin
        Seed();
        FillLines();
        R.ReadIsolation := IsolationLevel::ReadCommitted;
        R.SetAutoCalcFields(Total);
        asserterror R.FindSet(true);
        Obs := Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure FlowOverflowRecordRefFindSetTrue()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        FRef: FieldRef;
        Obs: Text;
    begin
        Seed();
        FillLines();
        RecRef.Open(Database::"LT FSH Row");
        FRef := RecRef.Field(3);
        FRef.SetFilter('<>0');
        asserterror RecRef.FindSet(true);
        Obs := Format(RecRef.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure ChangeCompanyMissingOnly()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        Obs: Text;
    begin
        Seed();
        asserterror R.ChangeCompany('NO SUCH COMPANY');
        Obs := 'changecompany raised';
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'changecompany raised');
        Observer.Verify();
    end;

    [Test]
    procedure ReturnedVariantGetTable()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        RecRef: RecordRef;
        V: Variant;
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        V := AsVariant(R);
        RecRef.GetTable(V);
        Obs := Format(RecRef.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure ReturnedRecordGetTable()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        RecRef: RecordRef;
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        RecRef.GetTable(AsRecord(R));
        Obs := Format(RecRef.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure VariantArrayByValue()
    var
        Observer: Codeunit "Probe Observer";
        VArr: array[2] of Variant;
        R: Record "LT FSH Row";
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        VArr[1] := R;
        Obs := FirstOfVariants(VArr);
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure VariantArrayElement()
    var
        Observer: Codeunit "Probe Observer";
        VArr: array[2] of Variant;
        R: Record "LT FSH Row";
        RecRef: RecordRef;
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        VArr[1] := R;
        RecRef.GetTable(VArr[1]);
        Obs := Format(RecRef.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure NamedReturnedRecordGetTable()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        RecRef: RecordRef;
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        RecRef.GetTable(AsNamed(R));
        Obs := Format(RecRef.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure LocalFindSetReturnedGetTable()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
        Obs: Text;
    begin
        Seed();
        RecRef.GetTable(FoundRecord());
        Obs := Format(RecRef.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default');
        Observer.Verify();
    end;

    [Test]
    procedure ReturnedRecordGetterDirect()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        Obs := Format(AsRecord(R).ReadIsolation()) + ' caller=' + Format(R.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'Default caller=UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure NamedReturnedVariantGetTable()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT FSH Row";
        RecRef: RecordRef;
        V: Variant;
        Obs: Text;
    begin
        Seed();
        R.FindSet(true);
        V := AsNamedVariant(R);
        RecRef.GetTable(V);
        Obs := Format(RecRef.ReadIsolation());
        Observer.Observe('result', Obs);
        Observer.Expect('result', 'UpdLock');
        Observer.Verify();
    end;

    local procedure Seed()
    var
        R: Record "LT FSH Row";
        i: Integer;
    begin
        R.DeleteAll();
        for i := 1 to 3 do begin
            R.Id := i;
            R.Name := Format(4 - i);
            R.Insert();
        end;
    end;

    local procedure FromVariant(V: Variant): Text
    var
        X: Record "LT FSH Row";
    begin
        X := V;
        exit(Format(X.ReadIsolation()));
    end;

    local procedure FillLines()
    var
        L: Record "LT FSH Line";
        i: Integer;
    begin
        L.DeleteAll();
        for i := 1 to 2 do begin
            L.Id := i;
            L.RowId := 1;
            L.Qty := 2000000000;
            L.Insert();
        end;
    end;

    local procedure TableOfVariant(X: Variant): Text
    var
        RecRef: RecordRef;
    begin
        RecRef.GetTable(X);
        exit(Format(RecRef.ReadIsolation()));
    end;

    local procedure TableOfVarVariant(var X: Variant): Text
    var
        RecRef: RecordRef;
    begin
        RecRef.GetTable(X);
        exit(Format(RecRef.ReadIsolation()));
    end;

    local procedure TableOfRecord(X: Record "LT FSH Row"): Text
    var
        RecRef: RecordRef;
    begin
        RecRef.GetTable(X);
        exit(Format(RecRef.ReadIsolation()));
    end;

    local procedure FirstOf(A: array[2] of Record "LT FSH Row"): Text
    begin
        exit(Format(A[1].ReadIsolation()));
    end;

    local procedure AsVariant(var X: Record "LT FSH Row"): Variant
    begin
        exit(X);
    end;

    local procedure AsRecord(var X: Record "LT FSH Row"): Record "LT FSH Row"
    begin
        exit(X);
    end;

    local procedure FirstOfVariants(A: array[2] of Variant): Text
    var
        RecRef: RecordRef;
    begin
        RecRef.GetTable(A[1]);
        exit(Format(RecRef.ReadIsolation()));
    end;

    local procedure AsNamed(var X: Record "LT FSH Row") Result: Record "LT FSH Row"
    begin
        Result := X;
    end;

    local procedure AsNamedVariant(var X: Record "LT FSH Row") Result: Variant
    begin
        Result := X;
    end;

    local procedure FoundRecord(): Record "LT FSH Row"
    var
        X: Record "LT FSH Row";
    begin
        X.FindSet(true);
        exit(X);
    end;

    local procedure IntByValue(X: Record Integer): Text
    begin
        exit(Format(X.ReadIsolation()));
    end;
}
