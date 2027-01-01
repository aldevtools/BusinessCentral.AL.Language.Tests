// Probe: RecordRef.Open of a table with TableType = CRM, and Find, CurrentCompany, ChangeCompany, AreFieldsLoaded, SetLoadFields,
//   CalcFields, SetAutoCalcFields and the SystemId on a record of one (AL Runner issue 11633)
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-open-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 59338 (CRM) and 59339 (what its FlowFields read), test codeunit 59338
// The test connection is '@@test@@', registered and default; Seed puts rows 1 (one, 10) and 2 (two, 20) into it. In the names: Conn is
//   connected, NoConn is unregistered after the record or RecordRef was opened, Reregistered is the same name registered again (which
//   starts empty), Bound is a record used while connected, Fresh is one not used before. Every cell uses local variables.
// Reading: whether the measured statements raised, the error code and text, and a value they gave.
// CrmRecordMoveOrder.al and CrmRecordRefMoves.al measure a RecordRef that took a record by GetTable, and RecordRef.Copy of an opened one.
// Not measured here: a Blob field, the events and triggers of the table, a table with TableType = CDS, setting ReadIsolation.
// BC versions: 27, 28, 29 by CI

// local object: a CRM table with a FlowField, which the shared CRM table does not have.
table 59338 "REC CrmOpen Row"
{
    TableType = CRM;
    ExternalName = 'rec_crmopenrow';
    Caption = 'REC CrmOpen Row Caption';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; EntityId; Guid)
        {
            ExternalName = 'rec_crmopenrowid';
            ExternalType = 'Uniqueidentifier';
            ExternalAccess = Insert;
            DataClassification = SystemMetadata;
        }
        field(2; Name; Text[100])
        {
            ExternalName = 'rec_name';
            ExternalType = 'String';
            DataClassification = SystemMetadata;
        }
        field(3; Amount; Integer)
        {
            ExternalName = 'rec_amount';
            ExternalType = 'Integer';
            DataClassification = SystemMetadata;
        }
        field(4; Entries; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("REC CrmOpen Side" where("Row Id" = field(EntityId)));
            Editable = false;
        }
        field(5; Total; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = sum("REC CrmOpen Side"."Entry No." where("Row Id" = field(EntityId)));
            Editable = false;
        }
        field(6; Found; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = exist("REC CrmOpen Side" where("Row Id" = field(EntityId)));
            Editable = false;
        }
        field(7; Last; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = max("REC CrmOpen Side"."Entry No." where("Row Id" = field(EntityId)));
            Editable = false;
        }
        field(8; Seen; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("REC CrmOpen Side"."Entry No." where("Row Id" = field(EntityId)));
            Editable = false;
        }
    }

    keys
    {
        key(PK; EntityId)
        {
            Clustered = true;
        }
    }
}

// local object: the ordinary table the FlowField counts.
table 59339 "REC CrmOpen Side"
{
    Caption = 'REC CrmOpen Side Caption';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            DataClassification = SystemMetadata;
        }
        field(2; "Row Id"; Guid)
        {
            DataClassification = SystemMetadata;
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
    }
}

codeunit 59338 "REC CrmOpen Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure RefOpened_Number_Conn()
    // CLAIM: Number on a RecordRef opened on the table while its connection is registered: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Format(Ref.Number() = Database::"REC CrmOpen Row");
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Number_NoConn()
    // CLAIM: Number on a RecordRef opened while connected, the connection unregistered since: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Ref.Number() = Database::"REC CrmOpen Row");
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Name_Conn()
    // CLAIM: Name on a RecordRef opened on the table while its connection is registered: no error, reads REC CrmOpen Row.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Ref.Name();
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=REC CrmOpen Row');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Name_NoConn()
    // CLAIM: Name on a RecordRef opened while connected, the connection unregistered since: no error, reads REC CrmOpen Row.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Held := Ref.Name();
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=REC CrmOpen Row');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Caption_Conn()
    // CLAIM: Caption on a RecordRef opened on the table while its connection is registered: no error, reads REC CrmOpen Row Caption.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Ref.Caption();
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=REC CrmOpen Row Caption');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Caption_NoConn()
    // CLAIM: Caption on a RecordRef opened while connected, the connection unregistered since: no error, reads REC CrmOpen Row Caption.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Held := Ref.Caption();
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=REC CrmOpen Row Caption');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_FieldCount_Conn()
    // CLAIM: FieldCount on a RecordRef opened on the table while its connection is registered: no error, reads 8.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Format(Ref.FieldCount());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=8');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_FieldCount_NoConn()
    // CLAIM: FieldCount on a RecordRef opened while connected, the connection unregistered since: no error, reads 8.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Ref.FieldCount());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=8');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_KeyCount_Conn()
    // CLAIM: KeyCount on a RecordRef opened on the table while its connection is registered: no error, reads 1.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Format(Ref.KeyCount());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_KeyCount_NoConn()
    // CLAIM: KeyCount on a RecordRef opened while connected, the connection unregistered since: no error, reads 1.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Ref.KeyCount());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_FieldIndex_Conn()
    // CLAIM: FieldIndex on a RecordRef opened on the table while its connection is registered: no error, reads Name.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Ref.FieldIndex(2).Name();
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Name');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_FieldIndex_NoConn()
    // CLAIM: FieldIndex on a RecordRef opened while connected, the connection unregistered since: no error, reads Name.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Held := Ref.FieldIndex(2).Name();
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Name');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_FieldExist_Conn()
    // CLAIM: FieldExist on a RecordRef opened on the table while its connection is registered: no error, reads YesNo.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Format(Ref.FieldExist(2)) + Format(Ref.FieldExist(9));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesNo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_FieldExist_NoConn()
    // CLAIM: FieldExist on a RecordRef opened while connected, the connection unregistered since: no error, reads YesNo.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Ref.FieldExist(2)) + Format(Ref.FieldExist(9));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesNo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_KeyIndex_Conn()
    // CLAIM: KeyIndex on a RecordRef opened on the table while its connection is registered: no error, reads Field1.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Format(Ref.KeyIndex(1));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Field1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_KeyIndex_NoConn()
    // CLAIM: KeyIndex on a RecordRef opened while connected, the connection unregistered since: no error, reads Field1.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Ref.KeyIndex(1));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Field1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_CurrentKey_Conn()
    // CLAIM: CurrentKey on a RecordRef opened on the table while its connection is registered: no error, reads EntityId.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Ref.CurrentKey();
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=EntityId');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_CurrentKey_NoConn()
    // CLAIM: CurrentKey on a RecordRef opened while connected, the connection unregistered since: no error, reads EntityId.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Held := Ref.CurrentKey();
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=EntityId');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_CurrentKeyIndex_Conn()
    // CLAIM: CurrentKeyIndex on a RecordRef opened on the table while its connection is registered: no error, reads 1.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Format(Ref.CurrentKeyIndex());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_CurrentKeyIndex_NoConn()
    // CLAIM: CurrentKeyIndex on a RecordRef opened while connected, the connection unregistered since: no error, reads 1.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Ref.CurrentKeyIndex());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_SystemIdNo_Conn()
    // CLAIM: SystemIdNo on a RecordRef opened on the table while its connection is registered: no error, reads 2000000000.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Format(Ref.SystemIdNo());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2000000000');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_SystemIdNo_NoConn()
    // CLAIM: SystemIdNo on a RecordRef opened while connected, the connection unregistered since: no error, reads 2000000000.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Ref.SystemIdNo());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2000000000');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_IsTemporary_Conn()
    // CLAIM: IsTemporary on a RecordRef opened on the table while its connection is registered: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Format(Ref.IsTemporary());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_IsTemporary_NoConn()
    // CLAIM: IsTemporary on a RecordRef opened while connected, the connection unregistered since: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Ref.IsTemporary());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_IsDirty_Conn()
    // CLAIM: IsDirty on a RecordRef opened on the table while its connection is registered: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Format(Ref.IsDirty());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_IsDirty_NoConn()
    // CLAIM: IsDirty on a RecordRef opened while connected, the connection unregistered since: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Ref.IsDirty());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_CurrentCompany_Conn()
    // CLAIM: CurrentCompany on a RecordRef opened on the table while its connection is registered: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Format(Ref.CurrentCompany() = CompanyName());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_CurrentCompany_NoConn()
    // CLAIM: CurrentCompany on a RecordRef opened while connected, the connection unregistered since: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Ref.CurrentCompany() = CompanyName());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_ChangeCompanyOwn_Conn()
    // CLAIM: ChangeCompanyOwn on a RecordRef opened on the table while its connection is registered: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Format(Ref.ChangeCompany(CompanyName()));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_ChangeCompanyOwn_NoConn()
    // CLAIM: ChangeCompanyOwn on a RecordRef opened while connected, the connection unregistered since: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Ref.ChangeCompany(CompanyName()));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_RecordId_Conn()
    // CLAIM: RecordId on a RecordRef opened on the table while its connection is registered: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Format(Ref.RecordId().TableNo() = Database::"REC CrmOpen Row");
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_RecordId_NoConn()
    // CLAIM: RecordId on a RecordRef opened while connected, the connection unregistered since: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Ref.RecordId().TableNo() = Database::"REC CrmOpen Row");
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_ReadIsolation_Conn()
    // CLAIM: ReadIsolation on a RecordRef opened on the table while its connection is registered: no error, reads Default.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Format(Ref.ReadIsolation());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Default');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_ReadIsolation_NoConn()
    // CLAIM: ReadIsolation on a RecordRef opened while connected, the connection unregistered since: no error, reads Default.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Ref.ReadIsolation());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Default');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_LockTable_Conn()
    // CLAIM: LockTable on a RecordRef opened on the table while its connection is registered: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.LockTable();
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_LockTable_NoConn()
    // CLAIM: LockTable on a RecordRef opened while connected, the connection unregistered since: no error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Ref.LockTable();
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_HasLinks_Conn()
    // CLAIM: HasLinks on a RecordRef opened on the table while its connection is registered: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Format(Ref.HasLinks());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_HasLinks_NoConn()
    // CLAIM: HasLinks on a RecordRef opened while connected, the connection unregistered since: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Ref.HasLinks());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_IsEmpty_Conn()
    // CLAIM: IsEmpty on a RecordRef opened on the table while its connection is registered: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Format(Ref.IsEmpty());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_IsEmpty_NoConn()
    // CLAIM: IsEmpty on a RecordRef opened while connected, the connection unregistered since: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Ref.IsEmpty());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Count_Conn()
    // CLAIM: Count on a RecordRef opened on the table while its connection is registered: no error, reads 2.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Count_NoConn()
    // CLAIM: Count on a RecordRef opened while connected, the connection unregistered since: no error, reads 2.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_CountApprox_Conn()
    // CLAIM: CountApprox on a RecordRef opened on the table while its connection is registered: no error, reads 2.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Format(Ref.CountApprox());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_CountApprox_NoConn()
    // CLAIM: CountApprox on a RecordRef opened while connected, the connection unregistered since: no error, reads 2.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Ref.CountApprox());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_FindFirst_Conn()
    // CLAIM: FindFirst on a RecordRef opened on the table while its connection is registered: no error, reads Yesone.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Format(Ref.FindFirst()) + NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yesone');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_FindFirst_NoConn()
    // CLAIM: FindFirst on a RecordRef opened while connected, the connection unregistered since: no error, reads Yesone.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Ref.FindFirst()) + NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yesone');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_FindLast_Conn()
    // CLAIM: FindLast on a RecordRef opened on the table while its connection is registered: no error, reads Yestwo.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Format(Ref.FindLast()) + NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yestwo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_FindLast_NoConn()
    // CLAIM: FindLast on a RecordRef opened while connected, the connection unregistered since: no error, reads Yestwo.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Ref.FindLast()) + NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yestwo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_FindSetNext_Conn()
    // CLAIM: FindSetNext on a RecordRef opened on the table while its connection is registered: no error, reads Yesone1two0.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Format(Ref.FindSet()) + NameOf(Ref) + Format(Ref.Next()) + NameOf(Ref) + Format(Ref.Next());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yesone1two0');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_FindSetNext_NoConn()
    // CLAIM: FindSetNext on a RecordRef opened while connected, the connection unregistered since: no error, reads Yesone1two0.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Ref.FindSet()) + NameOf(Ref) + Format(Ref.Next()) + NameOf(Ref) + Format(Ref.Next());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yesone1two0');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_FindDash_Conn()
    // CLAIM: FindDash on a RecordRef opened on the table while its connection is registered: no error, reads Yesone.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Format(Ref.Find('-')) + NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yesone');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_FindDash_NoConn()
    // CLAIM: FindDash on a RecordRef opened while connected, the connection unregistered since: no error, reads Yesone.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Ref.Find('-')) + NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yesone');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_FindPlus_Conn()
    // CLAIM: FindPlus on a RecordRef opened on the table while its connection is registered: no error, reads Yestwo.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Format(Ref.Find('+')) + NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yestwo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_FindPlus_NoConn()
    // CLAIM: FindPlus on a RecordRef opened while connected, the connection unregistered since: no error, reads Yestwo.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Ref.Find('+')) + NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yestwo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_FindOwnKey_Conn()
    // CLAIM: FindOwnKey on a RecordRef opened on the table while its connection is registered: no error, reads Yestwo.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            SetId(Ref, 2);
            Held := Format(Ref.Find()) + NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yestwo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_FindOwnKey_NoConn()
    // CLAIM: FindOwnKey on a RecordRef opened while connected, the connection unregistered since: no error, reads Yestwo.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            SetId(Ref, 2);
            Held := Format(Ref.Find()) + NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yestwo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_FindOwnKeyMissing_Conn()
    // CLAIM: FindOwnKeyMissing on a RecordRef opened on the table while its connection is registered: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            SetId(Ref, 7);
            Held := Format(Ref.Find()) + NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_FindOwnKeyMissing_NoConn()
    // CLAIM: FindOwnKeyMissing on a RecordRef opened while connected, the connection unregistered since: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            SetId(Ref, 7);
            Held := Format(Ref.Find()) + NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_FindOwnKeyMissingStatement_Conn()
    // CLAIM: FindOwnKeyMissingStatement on a RecordRef opened on the table while its connection is registered: raises DB:RecordNotFound.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            SetId(Ref, 7);
            Ref.Find();
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=DB:RecordNotFound; text=The REC CrmOpen Row Caption does not exist. Identification fields and values: EntityId=''{00000000-0000-0000-0000-000000000007}''; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_FindOwnKeyMissingStatement_NoConn()
    // CLAIM: FindOwnKeyMissingStatement on a RecordRef opened while connected, the connection unregistered since: raises DB:RecordNotFound.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            SetId(Ref, 7);
            Ref.Find();
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=DB:RecordNotFound; text=The REC CrmOpen Row Caption does not exist. Identification fields and values: EntityId=''{00000000-0000-0000-0000-000000000007}''; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_FindEqualsText_Conn()
    // CLAIM: FindEqualsText on a RecordRef opened on the table while its connection is registered: no error, reads Yestwo.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            SetId(Ref, 2);
            Held := Format(Ref.Find('=')) + NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yestwo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_FindEqualsText_NoConn()
    // CLAIM: FindEqualsText on a RecordRef opened while connected, the connection unregistered since: no error, reads Yestwo.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            SetId(Ref, 2);
            Held := Format(Ref.Find('=')) + NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yestwo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_GetRecordId_Conn()
    // CLAIM: GetRecordId on a RecordRef opened on the table while its connection is registered: no error, reads Yestwo.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            SetId(Ref, 2);
            Held := Format(Ref.Get(Ref.RecordId())) + NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yestwo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_GetRecordId_NoConn()
    // CLAIM: GetRecordId on a RecordRef opened while connected, the connection unregistered since: no error, reads Yestwo.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            SetId(Ref, 2);
            Held := Format(Ref.Get(Ref.RecordId())) + NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yestwo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Insert_Conn()
    // CLAIM: Insert on a RecordRef opened on the table while its connection is registered: no error, reads Yes3.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            SetId(Ref, 5);
            Held := Format(Ref.Insert()) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes3');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Insert_NoConn()
    // CLAIM: Insert on a RecordRef opened while connected, the connection unregistered since: no error, reads Yes3.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            SetId(Ref, 5);
            Held := Format(Ref.Insert()) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes3');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_InsertEmptyKey_Conn()
    // CLAIM: InsertEmptyKey on a RecordRef opened on the table while its connection is registered: no error, reads YesNo3.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Format(Ref.Insert()) + Format(IsNullGuid(Ref.Field(1).Value())) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesNo3');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_InsertEmptyKey_NoConn()
    // CLAIM: InsertEmptyKey on a RecordRef opened while connected, the connection unregistered since: no error, reads YesNo3.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Ref.Insert()) + Format(IsNullGuid(Ref.Field(1).Value())) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesNo3');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_InsertDuplicate_Conn()
    // CLAIM: InsertDuplicate on a RecordRef opened on the table while its connection is registered: raises DB:RecordExists.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            SetId(Ref, 1);
            Ref.Insert();
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=DB:RecordExists; text=The record in table REC CrmOpen Row Caption already exists. Identification fields and values: EntityId=''{00000000-0000-0000-0000-000000000001}''; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_InsertDuplicate_NoConn()
    // CLAIM: InsertDuplicate on a RecordRef opened while connected, the connection unregistered since: raises DB:RecordExists.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            SetId(Ref, 1);
            Ref.Insert();
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=DB:RecordExists; text=The record in table REC CrmOpen Row Caption already exists. Identification fields and values: EntityId=''{00000000-0000-0000-0000-000000000001}''; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Modify_Conn()
    // CLAIM: Modify on a RecordRef opened on the table while its connection is registered: no error, reads Yesnew.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.FindFirst();
            Ref.Field(2).Value := 'new';
            Held := Format(Ref.Modify());
            Ref.FindFirst();
            Held += NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yesnew');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Modify_NoConn()
    // CLAIM: Modify on a RecordRef opened while connected, the connection unregistered since: raises the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Ref.FindFirst();
            Ref.Field(2).Value := 'new';
            Held := Format(Ref.Modify());
            Ref.FindFirst();
            Held += NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Delete_Conn()
    // CLAIM: Delete on a RecordRef opened on the table while its connection is registered: no error, reads Yes1.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.FindFirst();
            Held := Format(Ref.Delete()) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Delete_NoConn()
    // CLAIM: Delete on a RecordRef opened while connected, the connection unregistered since: no error, reads Yes1.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Ref.FindFirst();
            Held := Format(Ref.Delete()) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_DeleteAll_Conn()
    // CLAIM: DeleteAll on a RecordRef opened on the table while its connection is registered: no error, reads 0.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.DeleteAll();
            Held := Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=0');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_DeleteAll_NoConn()
    // CLAIM: DeleteAll on a RecordRef opened while connected, the connection unregistered since: no error, reads 0.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Ref.DeleteAll();
            Held := Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=0');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Rename_Conn()
    // CLAIM: Rename on a RecordRef opened on the table while its connection is registered: no error, reads Yes2.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.FindFirst();
            Held := Format(Ref.Rename(IdOf(6))) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Rename_NoConn()
    // CLAIM: Rename on a RecordRef opened while connected, the connection unregistered since: raises the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Ref.FindFirst();
            Held := Format(Ref.Rename(IdOf(6))) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_SetRangeFindSet_Conn()
    // CLAIM: SetRangeFindSet on a RecordRef opened on the table while its connection is registered: no error, reads Name: twoYestwo1.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.Field(2).SetRange('two');
            Held := Ref.GetFilters() + Format(Ref.FindSet()) + NameOf(Ref) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Name: twoYestwo1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_SetRangeFindSet_NoConn()
    // CLAIM: SetRangeFindSet on a RecordRef opened while connected, the connection unregistered since: no error, reads Name: twoYestwo1.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Ref.Field(2).SetRange('two');
            Held := Ref.GetFilters() + Format(Ref.FindSet()) + NameOf(Ref) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Name: twoYestwo1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_SetFilterIsEmpty_Conn()
    // CLAIM: SetFilterIsEmpty on a RecordRef opened on the table while its connection is registered: no error, reads Amount: >15YesNo1.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.Field(3).SetFilter('>%1', 15);
            Held := Ref.GetFilters() + Format(Ref.HasFilter()) + Format(Ref.IsEmpty()) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Amount: >15YesNo1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_SetFilterIsEmpty_NoConn()
    // CLAIM: SetFilterIsEmpty on a RecordRef opened while connected, the connection unregistered since: no error, reads Amount: >15YesNo1.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Ref.Field(3).SetFilter('>%1', 15);
            Held := Ref.GetFilters() + Format(Ref.HasFilter()) + Format(Ref.IsEmpty()) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Amount: >15YesNo1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_SetRecFilter_Conn()
    // CLAIM: SetRecFilter on a RecordRef opened on the table while its connection is registered: no error, reads Yes1.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            SetId(Ref, 1);
            Ref.SetRecFilter();
            Held := Format(Ref.HasFilter()) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_SetRecFilter_NoConn()
    // CLAIM: SetRecFilter on a RecordRef opened while connected, the connection unregistered since: no error, reads Yes1.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            SetId(Ref, 1);
            Ref.SetRecFilter();
            Held := Format(Ref.HasFilter()) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Reset_Conn()
    // CLAIM: Reset on a RecordRef opened on the table while its connection is registered: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.Field(2).SetRange('two');
            Ref.Reset();
            Held := Format(Ref.HasFilter());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Reset_NoConn()
    // CLAIM: Reset on a RecordRef opened while connected, the connection unregistered since: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Ref.Field(2).SetRange('two');
            Ref.Reset();
            Held := Format(Ref.HasFilter());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Init_Conn()
    // CLAIM: Init on a RecordRef opened on the table while its connection is registered: no error, reads <>.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.Field(2).Value := 'x';
            Ref.Init();
            Held := '<' + NameOf(Ref) + '>';
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=<>');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Init_NoConn()
    // CLAIM: Init on a RecordRef opened while connected, the connection unregistered since: no error, reads <>.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Ref.Field(2).Value := 'x';
            Ref.Init();
            Held := '<' + NameOf(Ref) + '>';
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=<>');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_GetView_Conn()
    // CLAIM: GetView on a RecordRef opened on the table while its connection is registered: no error, reads VERSION(1) SORTING(Field1).
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Ref.GetView(false);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=VERSION(1) SORTING(Field1)');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_GetView_NoConn()
    // CLAIM: GetView on a RecordRef opened while connected, the connection unregistered since: no error, reads VERSION(1) SORTING(Field1).
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Held := Ref.GetView(false);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=VERSION(1) SORTING(Field1)');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_SetView_Conn()
    // CLAIM: SetView on a RecordRef opened on the table while its connection is registered: no error, reads Name: two.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.SetView('WHERE(Field2=CONST(two))');
            Held := Ref.GetFilters();
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Name: two');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_SetView_NoConn()
    // CLAIM: SetView on a RecordRef opened while connected, the connection unregistered since: no error, reads Name: two.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Ref.SetView('WHERE(Field2=CONST(two))');
            Held := Ref.GetFilters();
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Name: two');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_GetPosition_Conn()
    // CLAIM: GetPosition on a RecordRef opened on the table while its connection is registered: no error, reads Field1=0({00000000-0000-0000-0000-000000000001}).
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            SetId(Ref, 1);
            Held := Ref.GetPosition(false);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Field1=0({00000000-0000-0000-0000-000000000001})');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_GetPosition_NoConn()
    // CLAIM: GetPosition on a RecordRef opened while connected, the connection unregistered since: no error, reads Field1=0({00000000-0000-0000-0000-000000000001}).
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            SetId(Ref, 1);
            Held := Ref.GetPosition(false);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Field1=0({00000000-0000-0000-0000-000000000001})');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_SetPosition_Conn()
    // CLAIM: SetPosition on a RecordRef opened on the table while its connection is registered: no error, reads {00000000-0000-0000-0000-000000000001}.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            SetId(Ref, 1);
            Ref.SetPosition(Ref.GetPosition(false));
            Held := Format(Ref.Field(1).Value());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value={00000000-0000-0000-0000-000000000001}');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_SetPosition_NoConn()
    // CLAIM: SetPosition on a RecordRef opened while connected, the connection unregistered since: no error, reads {00000000-0000-0000-0000-000000000001}.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            SetId(Ref, 1);
            Ref.SetPosition(Ref.GetPosition(false));
            Held := Format(Ref.Field(1).Value());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value={00000000-0000-0000-0000-000000000001}');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Ascending_Conn()
    // CLAIM: Ascending on a RecordRef opened on the table while its connection is registered: no error, reads NoYestwo.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.Ascending(false);
            Held := Format(Ref.Ascending()) + Format(Ref.FindFirst()) + NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoYestwo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Ascending_NoConn()
    // CLAIM: Ascending on a RecordRef opened while connected, the connection unregistered since: no error, reads NoYestwo.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Ref.Ascending(false);
            Held := Format(Ref.Ascending()) + Format(Ref.FindFirst()) + NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoYestwo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_FilterGroup_Conn()
    // CLAIM: FilterGroup on a RecordRef opened on the table while its connection is registered: no error, reads 22.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Format(Ref.FilterGroup(2)) + Format(Ref.FilterGroup());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=22');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_FilterGroup_NoConn()
    // CLAIM: FilterGroup on a RecordRef opened while connected, the connection unregistered since: no error, reads 22.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Ref.FilterGroup(2)) + Format(Ref.FilterGroup());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=22');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Mark_Conn()
    // CLAIM: Mark on a RecordRef opened on the table while its connection is registered: no error, reads YesYes1.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.FindFirst();
            Ref.Mark(true);
            Ref.MarkedOnly(true);
            Held := Format(Ref.Mark()) + Format(Ref.MarkedOnly()) + Format(Ref.Count());
            Ref.ClearMarks();
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Mark_NoConn()
    // CLAIM: Mark on a RecordRef opened while connected, the connection unregistered since: no error, reads YesYes1.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Ref.FindFirst();
            Ref.Mark(true);
            Ref.MarkedOnly(true);
            Held := Format(Ref.Mark()) + Format(Ref.MarkedOnly()) + Format(Ref.Count());
            Ref.ClearMarks();
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_SetLoadFields_Conn()
    // CLAIM: SetLoadFields on a RecordRef opened on the table while its connection is registered: no error, reads NoYesone.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Format(Ref.SetLoadFields(2)) + Format(Ref.FindFirst()) + NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoYesone');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_SetLoadFields_NoConn()
    // CLAIM: SetLoadFields on a RecordRef opened while connected, the connection unregistered since: no error, reads NoYesone.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Ref.SetLoadFields(2)) + Format(Ref.FindFirst()) + NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoYesone');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_AreFieldsLoaded_Conn()
    // CLAIM: AreFieldsLoaded on a RecordRef opened on the table while its connection is registered: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Format(Ref.AreFieldsLoaded(2));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_AreFieldsLoaded_NoConn()
    // CLAIM: AreFieldsLoaded on a RecordRef opened while connected, the connection unregistered since: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Ref.AreFieldsLoaded(2));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_AreFieldsLoadedAfterFind_Conn()
    // CLAIM: AreFieldsLoadedAfterFind on a RecordRef opened on the table while its connection is registered: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.FindFirst();
            Held := Format(Ref.AreFieldsLoaded(2)) + Format(Ref.AreFieldsLoaded(2, 3));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_AreFieldsLoadedAfterFind_NoConn()
    // CLAIM: AreFieldsLoadedAfterFind on a RecordRef opened while connected, the connection unregistered since: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Ref.FindFirst();
            Held := Format(Ref.AreFieldsLoaded(2)) + Format(Ref.AreFieldsLoaded(2, 3));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_AreFieldsLoadedAfterSetLoadFields_Conn()
    // CLAIM: AreFieldsLoadedAfterSetLoadFields on a RecordRef opened on the table while its connection is registered: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.SetLoadFields(2);
            Ref.FindFirst();
            Held := Format(Ref.AreFieldsLoaded(2)) + Format(Ref.AreFieldsLoaded(3));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_AreFieldsLoadedAfterSetLoadFields_NoConn()
    // CLAIM: AreFieldsLoadedAfterSetLoadFields on a RecordRef opened while connected, the connection unregistered since: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Ref.SetLoadFields(2);
            Ref.FindFirst();
            Held := Format(Ref.AreFieldsLoaded(2)) + Format(Ref.AreFieldsLoaded(3));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_CalcFields_Conn()
    // CLAIM: CalcFields on a RecordRef opened on the table while its connection is registered: no error, reads 2.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.FindFirst();
            Ref.Field(4).CalcField();
            Held := Format(Ref.Field(4).Value());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_CalcFields_NoConn()
    // CLAIM: CalcFields on a RecordRef opened while connected, the connection unregistered since: no error, reads 2.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Ref.FindFirst();
            Ref.Field(4).CalcField();
            Held := Format(Ref.Field(4).Value());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_SetAutoCalcFields_Conn()
    // CLAIM: SetAutoCalcFields on a RecordRef opened on the table while its connection is registered: no error, reads 2.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.SetAutoCalcFields(4);
            Ref.FindFirst();
            Held := Format(Ref.Field(4).Value());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_SetAutoCalcFields_NoConn()
    // CLAIM: SetAutoCalcFields on a RecordRef opened while connected, the connection unregistered since: no error, reads 2.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Ref.SetAutoCalcFields(4);
            Ref.FindFirst();
            Held := Format(Ref.Field(4).Value());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_WriteValue_Conn()
    // CLAIM: WriteValue on a RecordRef opened on the table while its connection is registered: no error, reads w.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.Field(2).Value := 'w';
            Held := NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=w');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_WriteValue_NoConn()
    // CLAIM: WriteValue on a RecordRef opened while connected, the connection unregistered since: no error, reads w.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Ref.Field(2).Value := 'w';
            Held := NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=w');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Validate_Conn()
    // CLAIM: Validate on a RecordRef opened on the table while its connection is registered: no error, reads w.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.Field(2).Validate('w');
            Held := NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=w');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Validate_NoConn()
    // CLAIM: Validate on a RecordRef opened while connected, the connection unregistered since: raises the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Ref.Field(2).Validate('w');
            Held := NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_TestField_Conn()
    // CLAIM: TestField on a RecordRef opened on the table while its connection is registered: raises TestField.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.Field(2).TestField();
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=TestField; text=Name must have a value in REC CrmOpen Row Caption: EntityId={00000000-0000-0000-0000-000000000000}. It cannot be zero or empty.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_TestField_NoConn()
    // CLAIM: TestField on a RecordRef opened while connected, the connection unregistered since: raises TestField.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Ref.Field(2).TestField();
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=TestField; text=Name must have a value in REC CrmOpen Row Caption: EntityId={00000000-0000-0000-0000-000000000000}. It cannot be zero or empty.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Duplicate_Conn()
    // CLAIM: Duplicate on a RecordRef opened on the table while its connection is registered: no error, reads w2.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Other: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.Field(2).Value := 'w';
            Other := Ref.Duplicate();
            Held := NameOf(Other) + Format(Other.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=w2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Duplicate_NoConn()
    // CLAIM: Duplicate on a RecordRef opened while connected, the connection unregistered since: raises the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Other: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Ref.Field(2).Value := 'w';
            Other := Ref.Duplicate();
            Held := NameOf(Other) + Format(Other.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_SetTable_Conn()
    // CLAIM: SetTable on a RecordRef opened on the table while its connection is registered: no error, reads w.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.Field(2).Value := 'w';
            Ref.SetTable(Row);
            Held := Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=w');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_SetTable_NoConn()
    // CLAIM: SetTable on a RecordRef opened while connected, the connection unregistered since: raises the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Ref.Field(2).Value := 'w';
            Ref.SetTable(Row);
            Held := Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_IntoVariant_Conn()
    // CLAIM: IntoVariant on a RecordRef opened on the table while its connection is registered: no error, reads Yesw.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Other: RecordRef;
        Any: Variant;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.Field(2).Value := 'w';
            Any := Ref;
            Held := Format(Any.IsRecordRef());
            Other := Any;
            Held += NameOf(Other);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yesw');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_IntoVariant_NoConn()
    // CLAIM: IntoVariant on a RecordRef opened while connected, the connection unregistered since: no error, reads Yesw.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Other: RecordRef;
        Any: Variant;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Ref.Field(2).Value := 'w';
            Any := Ref;
            Held := Format(Any.IsRecordRef());
            Other := Any;
            Held += NameOf(Other);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yesw');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_ByValue_Conn()
    // CLAIM: ByValue on a RecordRef opened on the table while its connection is registered: no error, reads w.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.Field(2).Value := 'w';
            Held := NameOfValue(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=w');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_ByValue_NoConn()
    // CLAIM: ByValue on a RecordRef opened while connected, the connection unregistered since: no error, reads w.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Ref.Field(2).Value := 'w';
            Held := NameOfValue(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=w');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_ByVar_Conn()
    // CLAIM: ByVar on a RecordRef opened on the table while its connection is registered: no error, reads w.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.Field(2).Value := 'w';
            Held := NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=w');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_ByVar_NoConn()
    // CLAIM: ByVar on a RecordRef opened while connected, the connection unregistered since: no error, reads w.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Ref.Field(2).Value := 'w';
            Held := NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=w');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Assign_Conn()
    // CLAIM: Assign on a RecordRef opened on the table while its connection is registered: no error, reads w.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Other: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.Field(2).Value := 'w';
            Other := Ref;
            Held := NameOf(Other);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=w');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Assign_NoConn()
    // CLAIM: Assign on a RecordRef opened while connected, the connection unregistered since: no error, reads w.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Other: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Ref.Field(2).Value := 'w';
            Other := Ref;
            Held := NameOf(Other);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=w');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Close_Conn()
    // CLAIM: Close on a RecordRef opened on the table while its connection is registered: no error, reads 0.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.Close();
            Held := Format(Ref.Number());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=0');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Close_NoConn()
    // CLAIM: Close on a RecordRef opened while connected, the connection unregistered since: no error, reads 0.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Ref.Close();
            Held := Format(Ref.Number());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=0');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Count_Reregistered()
    // CLAIM: Count on a RecordRef opened while connected, the same connection name registered again since: no error, reads 2.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        Connect('LTCRO');
        asserterror begin
            Held := Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_IsEmpty_Reregistered()
    // CLAIM: IsEmpty on a RecordRef opened while connected, the same connection name registered again since: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        Connect('LTCRO');
        asserterror begin
            Held := Format(Ref.IsEmpty());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_FindFirst_Reregistered()
    // CLAIM: FindFirst on a RecordRef opened while connected, the same connection name registered again since: no error, reads Yesone.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        Connect('LTCRO');
        asserterror begin
            Held := Format(Ref.FindFirst()) + NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yesone');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_FindOwnKey_Reregistered()
    // CLAIM: FindOwnKey on a RecordRef opened while connected, the same connection name registered again since: no error, reads Yestwo.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        Connect('LTCRO');
        asserterror begin
            SetId(Ref, 2);
            Held := Format(Ref.Find()) + NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yestwo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Insert_Reregistered()
    // CLAIM: Insert on a RecordRef opened while connected, the same connection name registered again since: no error, reads Yes3.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        Connect('LTCRO');
        asserterror begin
            SetId(Ref, 5);
            Held := Format(Ref.Insert()) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes3');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Modify_Reregistered()
    // CLAIM: Modify on a RecordRef opened while connected, the same connection name registered again since: no error, reads Yesnew.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        Connect('LTCRO');
        asserterror begin
            Ref.FindFirst();
            Ref.Field(2).Value := 'new';
            Held := Format(Ref.Modify());
            Ref.FindFirst();
            Held += NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yesnew');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Delete_Reregistered()
    // CLAIM: Delete on a RecordRef opened while connected, the same connection name registered again since: no error, reads Yes1.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        Connect('LTCRO');
        asserterror begin
            Ref.FindFirst();
            Held := Format(Ref.Delete()) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_Rename_Reregistered()
    // CLAIM: Rename on a RecordRef opened while connected, the same connection name registered again since: no error, reads Yes2.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        Connect('LTCRO');
        asserterror begin
            Ref.FindFirst();
            Held := Format(Ref.Rename(IdOf(6))) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_CurrentCompany_Reregistered()
    // CLAIM: CurrentCompany on a RecordRef opened while connected, the same connection name registered again since: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        Connect('LTCRO');
        asserterror begin
            Held := Format(Ref.CurrentCompany() = CompanyName());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_CalcFields_Reregistered()
    // CLAIM: CalcFields on a RecordRef opened while connected, the same connection name registered again since: no error, reads 2.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        Connect('LTCRO');
        asserterror begin
            Ref.FindFirst();
            Ref.Field(4).CalcField();
            Held := Format(Ref.Field(4).Value());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FindOwnKey_Conn()
    // CLAIM: FindOwnKey on a stored record not used before, the connection registered: no error, reads Yestwo.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.EntityId := IdOf(2);
            Held := Format(Row.Find()) + Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yestwo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FindOwnKey_BoundNoConn()
    // CLAIM: FindOwnKey on a stored record used while connected, the connection unregistered since: no error, reads Yestwo.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Row.EntityId := IdOf(2);
            Held := Format(Row.Find()) + Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yestwo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FindOwnKeyMissing_Conn()
    // CLAIM: FindOwnKeyMissing on a stored record not used before, the connection registered: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.EntityId := IdOf(7);
            Held := Format(Row.Find()) + Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FindOwnKeyMissing_BoundNoConn()
    // CLAIM: FindOwnKeyMissing on a stored record used while connected, the connection unregistered since: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Row.EntityId := IdOf(7);
            Held := Format(Row.Find()) + Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FindOwnKeyStatement_Conn()
    // CLAIM: FindOwnKeyStatement on a stored record not used before, the connection registered: no error, reads two.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.EntityId := IdOf(2);
            Row.Find();
            Held := Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=two');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FindOwnKeyStatement_BoundNoConn()
    // CLAIM: FindOwnKeyStatement on a stored record used while connected, the connection unregistered since: no error, reads two.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Row.EntityId := IdOf(2);
            Row.Find();
            Held := Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=two');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FindOwnKeyMissingStatement_Conn()
    // CLAIM: FindOwnKeyMissingStatement on a stored record not used before, the connection registered: raises DB:RecordNotFound.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.EntityId := IdOf(7);
            Row.Find();
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=DB:RecordNotFound; text=The REC CrmOpen Row Caption does not exist. Identification fields and values: EntityId=''{00000000-0000-0000-0000-000000000007}''; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FindOwnKeyMissingStatement_BoundNoConn()
    // CLAIM: FindOwnKeyMissingStatement on a stored record used while connected, the connection unregistered since: raises DB:RecordNotFound.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Row.EntityId := IdOf(7);
            Row.Find();
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=DB:RecordNotFound; text=The REC CrmOpen Row Caption does not exist. Identification fields and values: EntityId=''{00000000-0000-0000-0000-000000000007}''; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FindOwnKeyFiltered_Conn()
    // CLAIM: FindOwnKeyFiltered on a stored record not used before, the connection registered: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.EntityId := IdOf(2);
            Row.SetRange(Name, 'one');
            Held := Format(Row.Find()) + Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FindOwnKeyFiltered_BoundNoConn()
    // CLAIM: FindOwnKeyFiltered on a stored record used while connected, the connection unregistered since: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Row.EntityId := IdOf(2);
            Row.SetRange(Name, 'one');
            Held := Format(Row.Find()) + Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FindEquals_Conn()
    // CLAIM: FindEquals on a stored record not used before, the connection registered: no error, reads Yestwo.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.EntityId := IdOf(2);
            Held := Format(Row.Find('=')) + Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yestwo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FindEquals_BoundNoConn()
    // CLAIM: FindEquals on a stored record used while connected, the connection unregistered since: no error, reads Yestwo.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Row.EntityId := IdOf(2);
            Held := Format(Row.Find('=')) + Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yestwo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FindEqualsMissing_Conn()
    // CLAIM: FindEqualsMissing on a stored record not used before, the connection registered: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.EntityId := IdOf(7);
            Held := Format(Row.Find('=')) + Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FindEqualsMissing_BoundNoConn()
    // CLAIM: FindEqualsMissing on a stored record used while connected, the connection unregistered since: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Row.EntityId := IdOf(7);
            Held := Format(Row.Find('=')) + Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FindPlus_Conn()
    // CLAIM: FindPlus on a stored record not used before, the connection registered: no error, reads Yestwo.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Held := Format(Row.Find('+')) + Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yestwo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FindPlus_BoundNoConn()
    // CLAIM: FindPlus on a stored record used while connected, the connection unregistered since: no error, reads Yestwo.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Row.Find('+')) + Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yestwo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FindGreater_Conn()
    // CLAIM: FindGreater on a stored record not used before, the connection registered: no error, reads Yestwo.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.EntityId := IdOf(1);
            Held := Format(Row.Find('>')) + Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yestwo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FindGreater_BoundNoConn()
    // CLAIM: FindGreater on a stored record used while connected, the connection unregistered since: no error, reads Yestwo.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Row.EntityId := IdOf(1);
            Held := Format(Row.Find('>')) + Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yestwo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FindLess_Conn()
    // CLAIM: FindLess on a stored record not used before, the connection registered: no error, reads Yesone.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.EntityId := IdOf(2);
            Held := Format(Row.Find('<')) + Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yesone');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FindLess_BoundNoConn()
    // CLAIM: FindLess on a stored record used while connected, the connection unregistered since: no error, reads Yesone.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Row.EntityId := IdOf(2);
            Held := Format(Row.Find('<')) + Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yesone');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FindEqualsOrGreater_Conn()
    // CLAIM: FindEqualsOrGreater on a stored record not used before, the connection registered: no error, reads Yesone.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.EntityId := IdOf(0);
            Held := Format(Row.Find('=>')) + Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yesone');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FindEqualsOrGreater_BoundNoConn()
    // CLAIM: FindEqualsOrGreater on a stored record used while connected, the connection unregistered since: no error, reads Yesone.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Row.EntityId := IdOf(0);
            Held := Format(Row.Find('=>')) + Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yesone');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FindSpecial_Conn()
    // CLAIM: FindSpecial on a stored record not used before, the connection registered: no error, reads Yestwo.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.EntityId := IdOf(3);
            Held := Format(Row.Find('=<')) + Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yestwo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FindSpecial_BoundNoConn()
    // CLAIM: FindSpecial on a stored record used while connected, the connection unregistered since: no error, reads Yestwo.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Row.EntityId := IdOf(3);
            Held := Format(Row.Find('=<')) + Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yestwo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CurrentCompany_Conn()
    // CLAIM: CurrentCompany on a stored record not used before, the connection registered: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Held := Format(Row.CurrentCompany() = CompanyName());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CurrentCompany_BoundNoConn()
    // CLAIM: CurrentCompany on a stored record used while connected, the connection unregistered since: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Row.CurrentCompany() = CompanyName());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CurrentCompany_FreshNoConn()
    // CLAIM: CurrentCompany on a stored record not used before, no connection: raises the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        asserterror begin
            Held := Format(Row.CurrentCompany() = CompanyName());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_ChangeCompanyOwn_Conn()
    // CLAIM: ChangeCompanyOwn on a stored record not used before, the connection registered: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Held := Format(Row.ChangeCompany(CompanyName())) + Format(Row.CurrentCompany() = CompanyName());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_ChangeCompanyOwn_BoundNoConn()
    // CLAIM: ChangeCompanyOwn on a stored record used while connected, the connection unregistered since: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Row.ChangeCompany(CompanyName())) + Format(Row.CurrentCompany() = CompanyName());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_ChangeCompanyOwn_FreshNoConn()
    // CLAIM: ChangeCompanyOwn on a stored record not used before, no connection: raises the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        asserterror begin
            Held := Format(Row.ChangeCompany(CompanyName())) + Format(Row.CurrentCompany() = CompanyName());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_ChangeCompanyNone_Conn()
    // CLAIM: ChangeCompanyNone on a stored record not used before, the connection registered: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Held := Format(Row.ChangeCompany()) + Format(Row.CurrentCompany() = CompanyName());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_ChangeCompanyNone_BoundNoConn()
    // CLAIM: ChangeCompanyNone on a stored record used while connected, the connection unregistered since: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Row.ChangeCompany()) + Format(Row.CurrentCompany() = CompanyName());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_AreFieldsLoaded_Conn()
    // CLAIM: AreFieldsLoaded on a stored record not used before, the connection registered: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_AreFieldsLoaded_BoundNoConn()
    // CLAIM: AreFieldsLoaded on a stored record used while connected, the connection unregistered since: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_AreFieldsLoaded_FreshNoConn()
    // CLAIM: AreFieldsLoaded on a stored record not used before, no connection: raises the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_AreFieldsLoadedTwo_Conn()
    // CLAIM: AreFieldsLoadedTwo on a stored record not used before, the connection registered: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name, Amount));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_AreFieldsLoadedTwo_BoundNoConn()
    // CLAIM: AreFieldsLoadedTwo on a stored record used while connected, the connection unregistered since: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name, Amount));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_AreFieldsLoadedFlow_Conn()
    // CLAIM: AreFieldsLoadedFlow on a stored record not used before, the connection registered: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_AreFieldsLoadedFlow_BoundNoConn()
    // CLAIM: AreFieldsLoadedFlow on a stored record used while connected, the connection unregistered since: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_AreFieldsLoadedKey_Conn()
    // CLAIM: AreFieldsLoadedKey on a stored record not used before, the connection registered: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(EntityId));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_AreFieldsLoadedKey_BoundNoConn()
    // CLAIM: AreFieldsLoadedKey on a stored record used while connected, the connection unregistered since: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(EntityId));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_AreFieldsLoadedAfterFind_Conn()
    // CLAIM: AreFieldsLoadedAfterFind on a stored record not used before, the connection registered: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.FindFirst();
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_AreFieldsLoadedAfterFind_BoundNoConn()
    // CLAIM: AreFieldsLoadedAfterFind on a stored record used while connected, the connection unregistered since: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Row.FindFirst();
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_AreFieldsLoadedAfterSetLoadFields_Conn()
    // CLAIM: AreFieldsLoadedAfterSetLoadFields on a stored record not used before, the connection registered: no error, reads NoNoYesYes10Yes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.SetLoadFields(Name);
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Amount));
            Row.FindFirst();
            Held += Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Amount));
            Held += Format(Row.Amount) + Format(Row.AreFieldsLoaded(Amount));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoNoYesYes10Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_AreFieldsLoadedAfterSetLoadFields_BoundNoConn()
    // CLAIM: AreFieldsLoadedAfterSetLoadFields on a stored record used while connected, the connection unregistered since: no error, reads YesYesYesYes10Yes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Row.SetLoadFields(Name);
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Amount));
            Row.FindFirst();
            Held += Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Amount));
            Held += Format(Row.Amount) + Format(Row.AreFieldsLoaded(Amount));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYesYesYes10Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetAutoCalcFieldsFind_Conn()
    // CLAIM: SetAutoCalcFieldsFind on a stored record not used before, the connection registered: no error, reads Yes2.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Held := Format(Row.SetAutoCalcFields(Entries));
            Row.EntityId := IdOf(1);
            Row.Find();
            Held += Format(Row.Entries);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetAutoCalcFieldsFind_BoundNoConn()
    // CLAIM: SetAutoCalcFieldsFind on a stored record used while connected, the connection unregistered since: no error, reads Yes2.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Row.SetAutoCalcFields(Entries));
            Row.EntityId := IdOf(1);
            Row.Find();
            Held += Format(Row.Entries);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetAutoCalcFieldsFindFirst_Conn()
    // CLAIM: SetAutoCalcFieldsFindFirst on a stored record not used before, the connection registered: no error, reads 2.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.SetAutoCalcFields(Entries);
            Row.FindFirst();
            Held := Format(Row.Entries);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetAutoCalcFieldsFindFirst_BoundNoConn()
    // CLAIM: SetAutoCalcFieldsFindFirst on a stored record used while connected, the connection unregistered since: no error, reads 2.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Row.SetAutoCalcFields(Entries);
            Row.FindFirst();
            Held := Format(Row.Entries);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetAutoCalcFieldsFindFirst_FreshNoConn()
    // CLAIM: SetAutoCalcFieldsFindFirst on a stored record not used before, no connection: raises the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        asserterror begin
            Row.SetAutoCalcFields(Entries);
            Row.FindFirst();
            Held := Format(Row.Entries);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetAutoCalcFieldsGet_Conn()
    // CLAIM: SetAutoCalcFieldsGet on a stored record not used before, the connection registered: no error, reads 2.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.SetAutoCalcFields(Entries);
            Row.Get(IdOf(1));
            Held := Format(Row.Entries);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetAutoCalcFieldsGet_BoundNoConn()
    // CLAIM: SetAutoCalcFieldsGet on a stored record used while connected, the connection unregistered since: no error, reads 2.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Row.SetAutoCalcFields(Entries);
            Row.Get(IdOf(1));
            Held := Format(Row.Entries);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetAutoCalcFieldsFindSetNext_Conn()
    // CLAIM: SetAutoCalcFieldsFindSetNext on a stored record not used before, the connection registered: no error, reads 21.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.SetAutoCalcFields(Entries);
            Row.FindSet();
            Held := Format(Row.Entries);
            Row.Next();
            Held += Format(Row.Entries);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=21');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetAutoCalcFieldsFindSetNext_BoundNoConn()
    // CLAIM: SetAutoCalcFieldsFindSetNext on a stored record used while connected, the connection unregistered since: no error, reads 21.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Row.SetAutoCalcFields(Entries);
            Row.FindSet();
            Held := Format(Row.Entries);
            Row.Next();
            Held += Format(Row.Entries);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=21');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetAutoCalcFieldsNone_Conn()
    // CLAIM: SetAutoCalcFieldsNone on a stored record not used before, the connection registered: no error, reads 0.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.SetAutoCalcFields(Entries);
            Row.SetAutoCalcFields();
            Row.FindFirst();
            Held := Format(Row.Entries);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=0');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetAutoCalcFieldsNone_BoundNoConn()
    // CLAIM: SetAutoCalcFieldsNone on a stored record used while connected, the connection unregistered since: no error, reads 0.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Row.SetAutoCalcFields(Entries);
            Row.SetAutoCalcFields();
            Row.FindFirst();
            Held := Format(Row.Entries);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=0');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetAutoCalcFieldsNormalField_Conn()
    // CLAIM: SetAutoCalcFieldsNormalField on a stored record not used before, the connection registered: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Held := Format(Row.SetAutoCalcFields(Name));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetAutoCalcFieldsNormalField_BoundNoConn()
    // CLAIM: SetAutoCalcFieldsNormalField on a stored record used while connected, the connection unregistered since: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Row.SetAutoCalcFields(Name));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetAutoCalcFieldsNormalField_FreshNoConn()
    // CLAIM: SetAutoCalcFieldsNormalField on a stored record not used before, no connection: raises the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        asserterror begin
            Held := Format(Row.SetAutoCalcFields(Name));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CalcFields_Conn()
    // CLAIM: CalcFields on a stored record not used before, the connection registered: no error, reads 2.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.FindFirst();
            Row.CalcFields(Entries);
            Held := Format(Row.Entries);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CalcFields_BoundNoConn()
    // CLAIM: CalcFields on a stored record used while connected, the connection unregistered since: no error, reads 2.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Row.FindFirst();
            Row.CalcFields(Entries);
            Held := Format(Row.Entries);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CalcFields_FreshNoConn()
    // CLAIM: CalcFields on a stored record not used before, no connection: raises the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        asserterror begin
            Row.FindFirst();
            Row.CalcFields(Entries);
            Held := Format(Row.Entries);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CalcFieldsMissingRow_Conn()
    // CLAIM: CalcFieldsMissingRow on a stored record not used before, the connection registered: no error, reads 2.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.EntityId := IdOf(1);
            Row.CalcFields(Entries);
            Held := Format(Row.Entries);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CalcFieldsMissingRow_BoundNoConn()
    // CLAIM: CalcFieldsMissingRow on a stored record used while connected, the connection unregistered since: no error, reads 2.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Row.EntityId := IdOf(1);
            Row.CalcFields(Entries);
            Held := Format(Row.Entries);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Open_NotDefault()
    // CLAIM: RecordRef.Open of the table, the connection registered, not the default: raises the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        RegisterTableConnection(TableConnectionType::CRM, 'LTCRO', '@@test@@');
        asserterror begin
            Ref.Open(Database::"REC CrmOpen Row");
            Held := Format(Ref.IsTemporary()) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Open_NumberVariable()
    // CLAIM: RecordRef.Open of the table, the number from a variable: no error, reads No2.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        No: Integer;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        No := Database::"REC CrmOpen Row";
        asserterror begin
            Ref.Open(No);
            Held := Format(Ref.IsTemporary()) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Open_TempFalse()
    // CLAIM: RecordRef.Open of the table, Temp false given: no error, reads No2.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Ref.Open(Database::"REC CrmOpen Row", false);
            Held := Format(Ref.IsTemporary()) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Open_TempTrue()
    // CLAIM: RecordRef.Open of the table, Temp true, the connection registered: no error, reads Yes0.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Ref.Open(Database::"REC CrmOpen Row", true);
            Held := Format(Ref.IsTemporary()) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes0');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Open_TempTrueNoConn()
    // CLAIM: RecordRef.Open of the table, Temp true, no connection: no error, reads Yes0.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        asserterror begin
            Ref.Open(Database::"REC CrmOpen Row", true);
            Held := Format(Ref.IsTemporary()) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes0');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Open_OwnCompany()
    // CLAIM: RecordRef.Open of the table, the session's company given: no error, reads No2.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Ref.Open(Database::"REC CrmOpen Row", false, CompanyName());
            Held := Format(Ref.IsTemporary()) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Open_EmptyCompany()
    // CLAIM: RecordRef.Open of the table, an empty company name given: no error, reads No2.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Ref.Open(Database::"REC CrmOpen Row", false, '');
            Held := Format(Ref.IsTemporary()) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Open_OwnCompanyNoConn()
    // CLAIM: RecordRef.Open of the table, the session's company given, no connection: raises the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        asserterror begin
            Ref.Open(Database::"REC CrmOpen Row", false, CompanyName());
            Held := Format(Ref.IsTemporary()) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Open_AfterOrdinaryTable()
    // CLAIM: RecordRef.Open of the table, a RecordRef open on an ordinary table: raises RecordAlreadyOpened.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Side");
        asserterror begin
            Ref.Open(Database::"REC CrmOpen Row");
            Held := Format(Ref.IsTemporary()) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=RecordAlreadyOpened; text=The record is already open.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Open_AfterItself()
    // CLAIM: RecordRef.Open of the table, a RecordRef open on the same table: raises RecordAlreadyOpened.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Ref.Field(2).Value := 'x';
        asserterror begin
            Ref.Open(Database::"REC CrmOpen Row");
            Held := Format(Ref.IsTemporary()) + Format(Ref.Count());
            Held += '<' + NameOf(Ref) + '>';
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=RecordAlreadyOpened; text=The record is already open.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Open_AfterClose()
    // CLAIM: RecordRef.Open of the table, a RecordRef closed before: no error, reads No2.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Ref.Close();
        asserterror begin
            Ref.Open(Database::"REC CrmOpen Row");
            Held := Format(Ref.IsTemporary()) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Open_TryUsed()
    // CLAIM: RecordRef.Open of the table, in a TryFunction whose result is used: no error, reads YesNo2.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Held := Format(TryOpen(Ref));
            Held += Format(Ref.IsTemporary()) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesNo2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Open_TryUsedNoConn()
    // CLAIM: RecordRef.Open of the table, in a TryFunction whose result is used, no connection: no error, reads NoArgument.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        asserterror begin
            Held := Format(TryOpen(Ref)) + GetLastErrorCode();
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoArgument');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Open_SecondDefault()
    // CLAIM: RecordRef.Open of the table, then another connection made the default: no error, reads No2.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Connect('LTCRP');
        asserterror begin
            Held := Format(Ref.IsTemporary()) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Open_AfterReregister()
    // CLAIM: RecordRef.Open of the table, the same name registered again before: no error, reads No0.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Disconnect('LTCRO');
        Connect('LTCRO');
        asserterror begin
            Ref.Open(Database::"REC CrmOpen Row");
            Held := Format(Ref.IsTemporary()) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No0');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Open_FieldRefKept()
    // CLAIM: RecordRef.Open of the table, then a filter by FieldRef without a connection: no error, reads Name: two1.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Held := NameOf(Ref);
        Disconnect('LTCRO');
        asserterror begin
            Ref.Field(2).SetRange('two');
            Held := Ref.GetFilters() + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Name: two1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Open_ThenGetTable()
    // CLAIM: RecordRef.Open of the table, then GetTable of a record: no error, reads two.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Row.FindLast();
        asserterror begin
            Ref.GetTable(Row);
            Held := NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=two');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefBound_Insert_Conn()
    // CLAIM: Insert on a RecordRef that took a used record by GetTable, connected: no error, reads Yes3.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := 'w';
        Ref.GetTable(Row);
        asserterror begin
            SetId(Ref, 5);
            Held := Format(Ref.Insert()) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes3');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefBound_Insert_NoConn()
    // CLAIM: Insert on a RecordRef that took a used record by GetTable, the connection unregistered since: no error, reads Yes3.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := 'w';
        Ref.GetTable(Row);
        Disconnect('LTCRO');
        asserterror begin
            SetId(Ref, 5);
            Held := Format(Ref.Insert()) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes3');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefBound_InsertEmptyKey_Conn()
    // CLAIM: InsertEmptyKey on a RecordRef that took a used record by GetTable, connected: no error, reads YesNo3.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := 'w';
        Ref.GetTable(Row);
        asserterror begin
            Held := Format(Ref.Insert()) + Format(IsNullGuid(Ref.Field(1).Value())) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesNo3');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefBound_InsertEmptyKey_NoConn()
    // CLAIM: InsertEmptyKey on a RecordRef that took a used record by GetTable, the connection unregistered since: no error, reads YesNo3.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := 'w';
        Ref.GetTable(Row);
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Ref.Insert()) + Format(IsNullGuid(Ref.Field(1).Value())) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesNo3');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefBound_Modify_Conn()
    // CLAIM: Modify on a RecordRef that took a used record by GetTable, connected: no error, reads Yesnew.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := 'w';
        Ref.GetTable(Row);
        asserterror begin
            Ref.FindFirst();
            Ref.Field(2).Value := 'new';
            Held := Format(Ref.Modify());
            Ref.FindFirst();
            Held += NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yesnew');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefBound_Modify_NoConn()
    // CLAIM: Modify on a RecordRef that took a used record by GetTable, the connection unregistered since: raises the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := 'w';
        Ref.GetTable(Row);
        Disconnect('LTCRO');
        asserterror begin
            Ref.FindFirst();
            Ref.Field(2).Value := 'new';
            Held := Format(Ref.Modify());
            Ref.FindFirst();
            Held += NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefBound_Delete_Conn()
    // CLAIM: Delete on a RecordRef that took a used record by GetTable, connected: no error, reads Yes1.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := 'w';
        Ref.GetTable(Row);
        asserterror begin
            Ref.FindFirst();
            Held := Format(Ref.Delete()) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefBound_Delete_NoConn()
    // CLAIM: Delete on a RecordRef that took a used record by GetTable, the connection unregistered since: no error, reads Yes1.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := 'w';
        Ref.GetTable(Row);
        Disconnect('LTCRO');
        asserterror begin
            Ref.FindFirst();
            Held := Format(Ref.Delete()) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefBound_DeleteAll_Conn()
    // CLAIM: DeleteAll on a RecordRef that took a used record by GetTable, connected: no error, reads 0.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := 'w';
        Ref.GetTable(Row);
        asserterror begin
            Ref.DeleteAll();
            Held := Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=0');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefBound_DeleteAll_NoConn()
    // CLAIM: DeleteAll on a RecordRef that took a used record by GetTable, the connection unregistered since: no error, reads 0.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := 'w';
        Ref.GetTable(Row);
        Disconnect('LTCRO');
        asserterror begin
            Ref.DeleteAll();
            Held := Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=0');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefBound_Rename_Conn()
    // CLAIM: Rename on a RecordRef that took a used record by GetTable, connected: no error, reads Yes2.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := 'w';
        Ref.GetTable(Row);
        asserterror begin
            Ref.FindFirst();
            Held := Format(Ref.Rename(IdOf(6))) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefBound_Rename_NoConn()
    // CLAIM: Rename on a RecordRef that took a used record by GetTable, the connection unregistered since: raises the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := 'w';
        Ref.GetTable(Row);
        Disconnect('LTCRO');
        asserterror begin
            Ref.FindFirst();
            Held := Format(Ref.Rename(IdOf(6))) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefBound_Count_Conn()
    // CLAIM: Count on a RecordRef that took a used record by GetTable, connected: no error, reads 2.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := 'w';
        Ref.GetTable(Row);
        asserterror begin
            Held := Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefBound_Count_NoConn()
    // CLAIM: Count on a RecordRef that took a used record by GetTable, the connection unregistered since: no error, reads 2.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := 'w';
        Ref.GetTable(Row);
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefBound_FindOwnKey_Conn()
    // CLAIM: FindOwnKey on a RecordRef that took a used record by GetTable, connected: no error, reads Yestwo.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := 'w';
        Ref.GetTable(Row);
        asserterror begin
            SetId(Ref, 2);
            Held := Format(Ref.Find()) + NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yestwo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefBound_FindOwnKey_NoConn()
    // CLAIM: FindOwnKey on a RecordRef that took a used record by GetTable, the connection unregistered since: no error, reads Yestwo.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := 'w';
        Ref.GetTable(Row);
        Disconnect('LTCRO');
        asserterror begin
            SetId(Ref, 2);
            Held := Format(Ref.Find()) + NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yestwo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefBound_AreFieldsLoaded_Conn()
    // CLAIM: AreFieldsLoaded on a RecordRef that took a used record by GetTable, connected: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := 'w';
        Ref.GetTable(Row);
        asserterror begin
            Held := Format(Ref.AreFieldsLoaded(2));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefBound_AreFieldsLoaded_NoConn()
    // CLAIM: AreFieldsLoaded on a RecordRef that took a used record by GetTable, the connection unregistered since: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := 'w';
        Ref.GetTable(Row);
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Ref.AreFieldsLoaded(2));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefBound_CurrentCompany_Conn()
    // CLAIM: CurrentCompany on a RecordRef that took a used record by GetTable, connected: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := 'w';
        Ref.GetTable(Row);
        asserterror begin
            Held := Format(Ref.CurrentCompany() = CompanyName());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefBound_CurrentCompany_NoConn()
    // CLAIM: CurrentCompany on a RecordRef that took a used record by GetTable, the connection unregistered since: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := 'w';
        Ref.GetTable(Row);
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Ref.CurrentCompany() = CompanyName());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefBound_Validate_Conn()
    // CLAIM: Validate on a RecordRef that took a used record by GetTable, connected: no error, reads w.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := 'w';
        Ref.GetTable(Row);
        asserterror begin
            Ref.Field(2).Validate('w');
            Held := NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=w');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefBound_Validate_NoConn()
    // CLAIM: Validate on a RecordRef that took a used record by GetTable, the connection unregistered since: raises the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := 'w';
        Ref.GetTable(Row);
        Disconnect('LTCRO');
        asserterror begin
            Ref.Field(2).Validate('w');
            Held := NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Insert_BoundNoConn()
    // CLAIM: Insert on a stored record used while connected, the connection unregistered since: no error, reads Yes3.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Row.EntityId := IdOf(5);
            Held := Format(Row.Insert()) + Format(Row.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes3');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_InsertEmptyKey_BoundNoConn()
    // CLAIM: InsertEmptyKey on a stored record used while connected, the connection unregistered since: no error, reads Yes3.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Row.Insert()) + Format(Row.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes3');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Modify_BoundNoConn()
    // CLAIM: Modify on a stored record used while connected, the connection unregistered since: raises the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Row.FindFirst();
            Row.Name := 'new';
            Held := Format(Row.Modify());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Rename_BoundNoConn()
    // CLAIM: Rename on a stored record used while connected, the connection unregistered since: raises the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Row.FindFirst();
            Held := Format(Row.Rename(IdOf(6)));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_Delete_BoundNoConn()
    // CLAIM: Delete on a stored record used while connected, the connection unregistered since: no error, reads Yes1.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Row.FindFirst();
            Held := Format(Row.Delete()) + Format(Row.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_DeleteAll_BoundNoConn()
    // CLAIM: DeleteAll on a stored record used while connected, the connection unregistered since: no error, reads 0.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Row.DeleteAll();
            Held := Format(Row.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=0');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FindEqualsGreaterLess_BoundNoConn()
    // CLAIM: FindEqualsGreaterLess on a stored record used while connected, the connection unregistered since: no error, reads Yestwo.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Row.EntityId := IdOf(7);
            Held := Format(Row.Find('=><')) + Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yestwo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_FindDash_BoundNoConn()
    // CLAIM: FindDash on a stored record used while connected, the connection unregistered since: no error, reads Yesone.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Row.Find('-')) + Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yesone');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_Init()
    // CLAIM: AreFieldsLoaded of a stored record after Init: no error, reads NoNo.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Init();
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoNo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_SetRange()
    // CLAIM: AreFieldsLoaded of a stored record after SetRange: no error, reads NoNo.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.SetRange(Name, 'one');
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoNo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_ReadField()
    // CLAIM: AreFieldsLoaded of a stored record after ReadField: no error, reads NoNo.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Held := Row.Name;
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoNo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_WriteField()
    // CLAIM: AreFieldsLoaded of a stored record after WriteField: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := 'x';
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_Reset()
    // CLAIM: AreFieldsLoaded of a stored record after Reset: no error, reads NoNo.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Reset();
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoNo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_ClearUsed()
    // CLAIM: AreFieldsLoaded of a stored record after ClearUsed: no error, reads NoNo.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := 'x';
        Clear(Row);
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoNo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_FindMissing()
    // CLAIM: AreFieldsLoaded of a stored record after FindMissing: no error, reads NoNo.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.SetRange(Name, 'none');
        if Row.FindFirst() then;
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoNo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_Insert()
    // CLAIM: AreFieldsLoaded of a stored record after Insert: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Insert();
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_ByVar()
    // CLAIM: AreFieldsLoaded of a stored record after ByVar: no error, reads NoNo.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Touch(Row);
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoNo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_AssignedFrom()
    // CLAIM: AreFieldsLoaded of a stored record after AssignedFrom: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Row2: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row2.FindFirst();
        Row := Row2;
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_AssignedFromFresh()
    // CLAIM: AreFieldsLoaded of a stored record after AssignedFromFresh: no error, reads NoNo.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Row2: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row := Row2;
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoNo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_CopyFresh()
    // CLAIM: AreFieldsLoaded of a stored record after CopyFresh: no error, reads NoNo.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Row2: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Copy(Row2);
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoNo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_CalcFields()
    // CLAIM: AreFieldsLoaded of a stored record after CalcFields: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.CalcFields(Entries);
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_Count()
    // CLAIM: AreFieldsLoaded of a stored record after Count: no error, reads NoNo.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        if Row.Count() = 2 then;
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoNo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure LoadedRef_Init()
    // CLAIM: AreFieldsLoaded of an opened RecordRef after Init: no error, reads NoNo.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Ref.Init();
        asserterror begin
            Held := Format(Ref.AreFieldsLoaded(2)) + Format(Ref.AreFieldsLoaded(4));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoNo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure LoadedRef_ReadField()
    // CLAIM: AreFieldsLoaded of an opened RecordRef after ReadField: no error, reads NoNo.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Held := NameOf(Ref);
        asserterror begin
            Held := Format(Ref.AreFieldsLoaded(2)) + Format(Ref.AreFieldsLoaded(4));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoNo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure LoadedRef_WriteField()
    // CLAIM: AreFieldsLoaded of an opened RecordRef after WriteField: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Ref.Field(2).Value := 'x';
        asserterror begin
            Held := Format(Ref.AreFieldsLoaded(2)) + Format(Ref.AreFieldsLoaded(4));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure LoadedRef_SetRange()
    // CLAIM: AreFieldsLoaded of an opened RecordRef after SetRange: no error, reads NoNo.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Ref.Field(2).SetRange('one');
        asserterror begin
            Held := Format(Ref.AreFieldsLoaded(2)) + Format(Ref.AreFieldsLoaded(4));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoNo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_Temporary()
    // CLAIM: AreFieldsLoaded of a temporary record not used: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        TempRow: Record "REC CrmOpen Row" temporary;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        asserterror begin
            Held := Format(TempRow.AreFieldsLoaded(Name));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_Get()
    // CLAIM: AreFieldsLoaded of a stored record after Get: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Get(IdOf(1));
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_FindSetNext()
    // CLAIM: AreFieldsLoaded of a stored record after FindSetNext: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.FindSet();
        Row.Next();
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_FindLast()
    // CLAIM: AreFieldsLoaded of a stored record after FindLast: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.FindLast();
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_FindOwnKey()
    // CLAIM: AreFieldsLoaded of a stored record after FindOwnKey: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.EntityId := IdOf(1);
        Row.Find();
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_FindThenModify()
    // CLAIM: AreFieldsLoaded of a stored record after FindThenModify: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.FindFirst();
        Row.Name := 'n';
        Row.Modify();
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_FindThenDelete()
    // CLAIM: AreFieldsLoaded of a stored record after FindThenDelete: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.FindFirst();
        Row.Delete();
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_FindThenRename()
    // CLAIM: AreFieldsLoaded of a stored record after FindThenRename: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.FindFirst();
        Row.Rename(IdOf(6));
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_FindThenInit()
    // CLAIM: AreFieldsLoaded of a stored record after FindThenInit: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.FindFirst();
        Row.Init();
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_FindThenClear()
    // CLAIM: AreFieldsLoaded of a stored record after FindThenClear: no error, reads NoNo.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.FindFirst();
        Clear(Row);
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoNo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_FindThenReset()
    // CLAIM: AreFieldsLoaded of a stored record after FindThenReset: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.FindFirst();
        Row.Reset();
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_ValidateField()
    // CLAIM: AreFieldsLoaded of a stored record after ValidateField: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Validate(Name, 'v');
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_TransferFields()
    // CLAIM: AreFieldsLoaded of a stored record after TransferFields: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Row2: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row2.FindFirst();
        Row.TransferFields(Row2);
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_CopyRead()
    // CLAIM: AreFieldsLoaded of a stored record after CopyRead: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Row2: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row2.FindFirst();
        Row.Copy(Row2);
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_WriteThenInit()
    // CLAIM: AreFieldsLoaded of a stored record after WriteThenInit: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := 'x';
        Row.Init();
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_SetPosition()
    // CLAIM: AreFieldsLoaded of a stored record after SetPosition: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.SetPosition(Row.GetPosition());
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_SetAutoCalcFields()
    // CLAIM: AreFieldsLoaded of a stored record after SetAutoCalcFields: no error, reads NoNo.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.SetAutoCalcFields(Entries);
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoNo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Loaded_NextAtEnd()
    // CLAIM: AreFieldsLoaded of a stored record after NextAtEnd: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.FindLast();
        if Row.Next() = 0 then;
        asserterror begin
            Held := Format(Row.AreFieldsLoaded(Name)) + Format(Row.AreFieldsLoaded(Entries));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CalcFieldsTotal_Conn()
    // CLAIM: CalcFields of the FlowField Total: no error, reads 3.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.FindFirst();
            Row.CalcFields(Total);
            Held := Format(Row.Total);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=3');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetAutoCalcFieldsTotal_Conn()
    // CLAIM: SetAutoCalcFields of the FlowField Total, then FindLast: no error, reads 3.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.SetAutoCalcFields(Total);
            Row.FindLast();
            Held := Format(Row.Total);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=3');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CalcFieldsFound_Conn()
    // CLAIM: CalcFields of the FlowField Found: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.FindFirst();
            Row.CalcFields(Found);
            Held := Format(Row.Found);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetAutoCalcFieldsFound_Conn()
    // CLAIM: SetAutoCalcFields of the FlowField Found, then FindLast: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.SetAutoCalcFields(Found);
            Row.FindLast();
            Held := Format(Row.Found);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CalcFieldsLast_Conn()
    // CLAIM: CalcFields of the FlowField Last: no error, reads 2.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.FindFirst();
            Row.CalcFields(Last);
            Held := Format(Row.Last);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetAutoCalcFieldsLast_Conn()
    // CLAIM: SetAutoCalcFields of the FlowField Last, then FindLast: no error, reads 3.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.SetAutoCalcFields(Last);
            Row.FindLast();
            Held := Format(Row.Last);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=3');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CalcFieldsSeen_Conn()
    // CLAIM: CalcFields of the FlowField Seen: no error, reads 1.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.FindFirst();
            Row.CalcFields(Seen);
            Held := Format(Row.Seen);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetAutoCalcFieldsSeen_Conn()
    // CLAIM: SetAutoCalcFields of the FlowField Seen, then FindLast: no error, reads 3.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.SetAutoCalcFields(Seen);
            Row.FindLast();
            Held := Format(Row.Seen);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=3');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetAutoCalcFieldsTwo_Conn()
    // CLAIM: SetAutoCalcFields of two FlowFields: no error, reads 23.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.SetAutoCalcFields(Entries, Total);
            Row.FindFirst();
            Held := Format(Row.Entries) + Format(Row.Total);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=23');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CalcFieldsTwo_Conn()
    // CLAIM: CalcFields of two FlowFields: no error, reads 23.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.FindFirst();
            Row.CalcFields(Entries, Total);
            Held := Format(Row.Entries) + Format(Row.Total);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=23');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CalcFieldsNormalField_Conn()
    // CLAIM: CalcFields of a normal field: raises DB:Ok.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.FindFirst();
            Row.CalcFields(Name);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=DB:Ok; text=The Name field in the REC CrmOpen Row Caption table must be a FlowField.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure OpenedTemp_KeyCount()
    // CLAIM: KeyCount on a RecordRef opened temporary: no error, reads 1.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        asserterror begin
            Ref.Open(Database::"REC CrmOpen Row", true);
            Held := Format(Ref.KeyCount());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure TempGetTable_KeyCount()
    // CLAIM: KeyCount on a RecordRef that took a temporary record: no error, reads 1.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        TempRow: Record "REC CrmOpen Row" temporary;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        asserterror begin
            Ref.GetTable(TempRow);
            Held := Format(Ref.KeyCount());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure OpenedTemp_KeyIndexTwo()
    // CLAIM: KeyIndexTwo on a RecordRef opened temporary: raises IndexOutOfBounds.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        asserterror begin
            Ref.Open(Database::"REC CrmOpen Row", true);
            Held := Format(Ref.KeyIndex(2));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=IndexOutOfBounds; text=Index out of bounds.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure TempGetTable_KeyIndexTwo()
    // CLAIM: KeyIndexTwo on a RecordRef that took a temporary record: raises IndexOutOfBounds.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        TempRow: Record "REC CrmOpen Row" temporary;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        asserterror begin
            Ref.GetTable(TempRow);
            Held := Format(Ref.KeyIndex(2));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=IndexOutOfBounds; text=Index out of bounds.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_KeyIndexTwo_Conn()
    // CLAIM: KeyIndexTwo on an opened RecordRef: raises IndexOutOfBounds.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Format(Ref.KeyIndex(2));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=IndexOutOfBounds; text=Index out of bounds.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure OpenedTemp_SetCurrentKeyIndexTwo()
    // CLAIM: SetCurrentKeyIndexTwo on a RecordRef opened temporary: raises DB:KeyNotFound.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        asserterror begin
            Ref.Open(Database::"REC CrmOpen Row", true);
            Ref.CurrentKeyIndex(2);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=DB:KeyNotFound; text=The REC CrmOpen Row Caption table does not have an active key at index 2.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure TempGetTable_SetCurrentKeyIndexTwo()
    // CLAIM: SetCurrentKeyIndexTwo on a RecordRef that took a temporary record: raises DB:KeyNotFound.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        TempRow: Record "REC CrmOpen Row" temporary;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        asserterror begin
            Ref.GetTable(TempRow);
            Ref.CurrentKeyIndex(2);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=DB:KeyNotFound; text=The REC CrmOpen Row Caption table does not have an active key at index 2.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_SetCurrentKeyIndexTwo_Conn()
    // CLAIM: SetCurrentKeyIndexTwo on an opened RecordRef: raises DB:KeyNotFound.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.CurrentKeyIndex(2);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=DB:KeyNotFound; text=The REC CrmOpen Row Caption table does not have an active key at index 2.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure OpenedTemp_SetCurrentKeyIndexOne()
    // CLAIM: SetCurrentKeyIndexOne on a RecordRef opened temporary: no error, reads 1.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        asserterror begin
            Ref.Open(Database::"REC CrmOpen Row", true);
            Ref.CurrentKeyIndex(1);
            Held := Format(Ref.CurrentKeyIndex());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure TempGetTable_SetCurrentKeyIndexOne()
    // CLAIM: SetCurrentKeyIndexOne on a RecordRef that took a temporary record: no error, reads 1.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        TempRow: Record "REC CrmOpen Row" temporary;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        asserterror begin
            Ref.GetTable(TempRow);
            Ref.CurrentKeyIndex(1);
            Held := Format(Ref.CurrentKeyIndex());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_SetCurrentKeyIndexOne_Conn()
    // CLAIM: SetCurrentKeyIndexOne on an opened RecordRef: no error, reads 1.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.CurrentKeyIndex(1);
            Held := Format(Ref.CurrentKeyIndex());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=1');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetLoadFieldsThenGet_Conn()
    // CLAIM: the result of SetLoadFields and AreFieldsLoaded of another field after Get: no error, reads NoYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Held := Format(Row.SetLoadFields(Name));
            Row.Get(IdOf(1));
            Held += Format(Row.AreFieldsLoaded(Amount));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetLoadFieldsThenFindLast_Conn()
    // CLAIM: the result of SetLoadFields and AreFieldsLoaded of another field after FindLast: no error, reads NoYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Held := Format(Row.SetLoadFields(Name));
            Row.FindLast();
            Held += Format(Row.AreFieldsLoaded(Amount));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetLoadFieldsThenFindSetNext_Conn()
    // CLAIM: the result of SetLoadFields and AreFieldsLoaded of another field after FindSetNext: no error, reads NoYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Held := Format(Row.SetLoadFields(Name));
            Row.FindSet();
            Row.Next();
            Held += Format(Row.AreFieldsLoaded(Amount));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetLoadFieldsThenFindOwnKey_Conn()
    // CLAIM: the result of SetLoadFields and AreFieldsLoaded of another field after FindOwnKey: no error, reads NoYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Held := Format(Row.SetLoadFields(Name));
            Row.EntityId := IdOf(1);
            Row.Find();
            Held += Format(Row.AreFieldsLoaded(Amount));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetLoadFieldsThenFindDash_Conn()
    // CLAIM: the result of SetLoadFields and AreFieldsLoaded of another field after FindDash: no error, reads NoYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Held := Format(Row.SetLoadFields(Name));
            Row.Find('-');
            Held += Format(Row.AreFieldsLoaded(Amount));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetLoadFieldsThenNothing_Conn()
    // CLAIM: the result of SetLoadFields and AreFieldsLoaded of another field after Nothing: no error, reads NoNo.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Held := Format(Row.SetLoadFields(Name));
            Held += Format(Row.AreFieldsLoaded(Amount));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoNo');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_AddLoadFields_Conn()
    // CLAIM: AddLoadFields on a stored record that read a row: no error, reads NoYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.FindFirst();
        asserterror begin
            Held := Format(Row.AddLoadFields(Name));
            Held += Format(Row.AreFieldsLoaded(Amount));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_AddLoadFields_Conn()
    // CLAIM: AddLoadFields on an opened RecordRef that read a row: no error, reads NoYes.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Ref.FindFirst();
        asserterror begin
            Held := Format(Ref.AddLoadFields(2)) + Format(Ref.AreFieldsLoaded(3));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_LoadFields_Conn()
    // CLAIM: LoadFields on a stored record that read a row: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.FindFirst();
        asserterror begin
            Held := Format(Row.LoadFields(Name));
            Held += Format(Row.AreFieldsLoaded(Amount));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_LoadFields_Conn()
    // CLAIM: LoadFields on an opened RecordRef that read a row: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Ref.FindFirst();
        asserterror begin
            Held := Format(Ref.LoadFields(2)) + Format(Ref.AreFieldsLoaded(3));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Temporary_SetLoadFields()
    // CLAIM: the result of SetLoadFields on a temporary record: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        TempRow: Record "REC CrmOpen Row" temporary;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        asserterror begin
            Held := Format(TempRow.SetLoadFields(Name));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetAutoCalcFieldsNormalFieldStatement_Conn()
    // CLAIM: SetAutoCalcFields of a normal field, as a statement: raises DB:Ok.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.SetAutoCalcFields(Name);
            Row.FindFirst();
            Held := Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=DB:Ok; text=The Name field in the REC CrmOpen Row Caption table must be a FlowField.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SetAutoCalcFieldsMixed_Conn()
    // CLAIM: SetAutoCalcFields of a FlowField and a normal field: no error, reads No0.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Held := Format(Row.SetAutoCalcFields(Entries, Name));
            Row.FindFirst();
            Held += Format(Row.Entries);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No0');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_SetAutoCalcFieldsNormalField_Conn()
    // CLAIM: SetAutoCalcFields of a normal field on an opened RecordRef: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Format(Ref.SetAutoCalcFields(2));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_SetAutoCalcFieldsNormalFieldStatement_Conn()
    // CLAIM: SetAutoCalcFields of a normal field on an opened RecordRef, as a statement: raises DB:Ok.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.SetAutoCalcFields(2);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=DB:Ok; text=The Name field in the REC CrmOpen Row Caption table must be a FlowField.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_SetAutoCalcFieldsResult_Conn()
    // CLAIM: the result of SetAutoCalcFields of a FlowField on an opened RecordRef: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Format(Ref.SetAutoCalcFields(4));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_ReadIsolationRead_Conn()
    // CLAIM: ReadIsolation of a stored record: no error, reads Default.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Held := Format(Row.ReadIsolation());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Default');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_ReadIsolationRead_BoundNoConn()
    // CLAIM: ReadIsolation of a stored record used while connected, the connection unregistered since: no error, reads Default.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Row.ReadIsolation());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Default');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_ReadIsolationRead_FreshNoConn()
    // CLAIM: ReadIsolation of a stored record not used before, no connection: raises the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        asserterror begin
            Held := Format(Row.ReadIsolation());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Ordinary_SetCurrentKeyIndexNine()
    // CLAIM: SetCurrentKeyIndex outside the keys of an ordinary table with a caption: raises DB:KeyNotFound.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Ref.Open(Database::"REC CrmOpen Side");
        asserterror begin
            Ref.CurrentKeyIndex(9);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=DB:KeyNotFound; text=The REC CrmOpen Side Caption table does not have an active key at index 9.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Open_OtherCompany()
    // CLAIM: RecordRef.Open of the table, another company given: no error, reads No2.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Company: Record Company;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Company.SetFilter(Name, '<>%1', CompanyName());
        Company.FindFirst();
        asserterror begin
            Ref.Open(Database::"REC CrmOpen Row", false, Company.Name);
            Held := Format(Ref.IsTemporary()) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Open_OtherCompanyNoConn()
    // CLAIM: RecordRef.Open of the table, another company given, no connection: raises the connection error.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Company: Record Company;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Company.SetFilter(Name, '<>%1', CompanyName());
        Company.FindFirst();
        asserterror begin
            Ref.Open(Database::"REC CrmOpen Row", false, Company.Name);
            Held := Format(Ref.IsTemporary()) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=Argument; text=Table connection  for table type CRM must be registered using RegisterTableConnection or cmdlet New-NAVTableConnection before it can be used.; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Open_MissingCompany()
    // CLAIM: RecordRef.Open of the table, a company that is not there: no error, reads No2.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Ref.Open(Database::"REC CrmOpen Row", false, 'NONE');
            Held := Format(Ref.IsTemporary()) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_ChangeCompanyOther_Conn()
    // CLAIM: ChangeCompany to another company, then Count: no error, reads YesYes2.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Company: Record Company;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Company.SetFilter(Name, '<>%1', CompanyName());
        Company.FindFirst();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Format(Ref.ChangeCompany(Company.Name)) + Format(Ref.CurrentCompany() = Company.Name) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_ChangeCompanyOther_Conn()
    // CLAIM: ChangeCompany to another company, then Count: no error, reads YesYes2.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Company: Record Company;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Company.SetFilter(Name, '<>%1', CompanyName());
        Company.FindFirst();
        asserterror begin
            Held := Format(Row.ChangeCompany(Company.Name)) + Format(Row.CurrentCompany() = Company.Name) + Format(Row.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SystemIdInsert_Conn()
    // CLAIM: the SystemId of the buffer after Insert: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.EntityId := IdOf(5);
            Row.Insert();
            Held := Format(IsNullGuid(Row.SystemId));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SystemIdInsertTrue_Conn()
    // CLAIM: the SystemId of the buffer after Insert(true): no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.EntityId := IdOf(5);
            Row.Insert(true);
            Held := Format(IsNullGuid(Row.SystemId));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SystemIdInsertEmptyKey_Conn()
    // CLAIM: the SystemId of the buffer after an Insert that gives the key: no error, reads NoYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.Insert();
            Held := Format(IsNullGuid(Row.EntityId)) + Format(IsNullGuid(Row.SystemId));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=NoYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SystemIdInsertGiven_Conn()
    // CLAIM: the SystemId after Insert of a buffer that has one: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Row2: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.EntityId := IdOf(5);
            Row.SystemId := IdOf(9);
            Row.Insert();
            Row2.Get(IdOf(5));
            Held := Format(Row.SystemId = IdOf(9)) + Format(Row2.SystemId = IdOf(9));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SystemIdInsertKept_Conn()
    // CLAIM: the SystemId after Insert(false, true) of a buffer that has one: no error, reads YesYes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Row2: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.EntityId := IdOf(5);
            Row.SystemId := IdOf(9);
            Row.Insert(false, true);
            Row2.Get(IdOf(5));
            Held := Format(Row.SystemId = IdOf(9)) + Format(Row2.SystemId = IdOf(9));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=YesYes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SystemIdRead_Conn()
    // CLAIM: the SystemId of a row read: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.FindFirst();
            Held := Format(IsNullGuid(Row.SystemId));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SystemIdModify_Conn()
    // CLAIM: the SystemId after Modify: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.FindFirst();
            Row.Name := 'n';
            Row.Modify();
            Held := Format(IsNullGuid(Row.SystemId));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SystemIdRename_Conn()
    // CLAIM: the SystemId after Rename: no error, reads Yes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.FindFirst();
            Row.Rename(IdOf(6));
            Held := Format(IsNullGuid(Row.SystemId));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SystemIdFilter_Conn()
    // CLAIM: Count under a filter on a SystemId that is not the null Guid: no error, reads 0.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.SetFilter(SystemId, '<>%1', IdOf(0));
            Held := Format(Row.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=0');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_GetBySystemIdNull_Conn()
    // CLAIM: GetBySystemId of the null Guid: no error, reads Yesone.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Held := Format(Row.GetBySystemId(IdOf(0))) + Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yesone');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_GetBySystemIdOther_Conn()
    // CLAIM: GetBySystemId of a Guid no row has: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Held := Format(Row.GetBySystemId(IdOf(1))) + Row.Name;
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_SystemIdField_Conn()
    // CLAIM: the value of the SystemId field of a row read, on an opened RecordRef: no error, reads {00000000-0000-0000-0000-000000000000}.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.FindFirst();
            Held := Format(Ref.Field(Ref.SystemIdNo()).Value());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value={00000000-0000-0000-0000-000000000000}');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_SystemIdInsert_Conn()
    // CLAIM: the value of the SystemId field after Insert, on an opened RecordRef: no error, reads {00000000-0000-0000-0000-000000000000}.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            SetId(Ref, 5);
            Ref.Insert();
            Held := Format(Ref.Field(Ref.SystemIdNo()).Value());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value={00000000-0000-0000-0000-000000000000}');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_GetBySystemIdNull_Conn()
    // CLAIM: GetBySystemId of the null Guid, on an opened RecordRef: no error, reads Yesone.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Format(Ref.GetBySystemId(IdOf(0))) + NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yesone');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_GetBySystemIdNullStatement_Conn()
    // CLAIM: GetBySystemId of the null Guid, as a statement, on an opened RecordRef: no error, reads one.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.GetBySystemId(IdOf(0));
            Held := NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=one');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_GetBySystemIdNullFiltered_Conn()
    // CLAIM: GetBySystemId of the null Guid under a filter on Name, on an opened RecordRef: no error, reads Yesone.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.Field(2).SetRange('two');
            Held := Format(Ref.GetBySystemId(IdOf(0))) + NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yesone');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_GetBySystemIdOther_Conn()
    // CLAIM: GetBySystemId of a Guid no row has, on an opened RecordRef: no error, reads No.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Held := Format(Ref.GetBySystemId(IdOf(1))) + NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=No');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_GetBySystemIdOtherStatement_Conn()
    // CLAIM: GetBySystemId of a Guid no row has, as a statement, on an opened RecordRef: raises DB:RecordNotFound.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.GetBySystemId(IdOf(1));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=Yes; code=DB:RecordNotFound; text=The REC CrmOpen Row Caption does not exist. Identification fields and values: {x}; value=');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_GetBySystemIdGiven_Conn()
    // CLAIM: GetBySystemId of the SystemId an Insert was given, on an opened RecordRef: no error, reads Yesfive.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            SetId(Ref, 5);
            Ref.Field(2).Value := 'five';
            Ref.Field(Ref.SystemIdNo()).Value := IdOf(9);
            Ref.Insert();
            Ref.FindFirst();
            Held := Format(Ref.GetBySystemId(IdOf(9))) + NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yesfive');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_GetBySystemIdNull_NoConn()
    // CLAIM: GetBySystemId of the null Guid on a RecordRef opened while connected, the connection unregistered since: no error, reads Yesone.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Ref.GetBySystemId(IdOf(0))) + NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yesone');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefBound_GetBySystemIdNull_Conn()
    // CLAIM: GetBySystemId of the null Guid on a RecordRef that took a used record by GetTable: no error, reads Yesone.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := 'w';
        Ref.GetTable(Row);
        asserterror begin
            Held := Format(Ref.GetBySystemId(IdOf(0))) + NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yesone');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SystemIdInsertKeptEmptyTwice_Conn()
    // CLAIM: two inserts with InsertWithSystemId of a buffer without a SystemId: no error, reads 4Yes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.EntityId := IdOf(5);
            Row.Insert(false, true);
            Row.EntityId := IdOf(6);
            Row.Insert(false, true);
            Held := Format(Row.Count()) + Format(IsNullGuid(Row.SystemId));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=4Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SystemIdInsertKeptEmptyUsed_Conn()
    // CLAIM: the result of an Insert with InsertWithSystemId of a buffer without a SystemId: no error, reads Yes3.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.EntityId := IdOf(5);
            Held := Format(Row.Insert(false, true)) + Format(Row.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes3');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SystemIdInsertGivenTwice_Conn()
    // CLAIM: two inserts of a buffer with the same SystemId: no error, reads 4Yes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.EntityId := IdOf(5);
            Row.SystemId := IdOf(9);
            Row.Insert();
            Row.EntityId := IdOf(6);
            Row.Insert();
            Held := Format(Row.Count()) + Format(Row.SystemId = IdOf(9));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=4Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SystemIdInsertKeptTwice_Conn()
    // CLAIM: two inserts with InsertWithSystemId of the same SystemId: no error, reads 4Yes.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.EntityId := IdOf(5);
            Row.SystemId := IdOf(9);
            Row.Insert(false, true);
            Row.EntityId := IdOf(6);
            Row.Insert(false, true);
            Held := Format(Row.Count()) + Format(Row.SystemId = IdOf(9));
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=4Yes');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_SystemIdInsertKeptTwiceUsed_Conn()
    // CLAIM: the result of a second Insert with InsertWithSystemId of the same SystemId: no error, reads Yes4.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.EntityId := IdOf(5);
            Row.SystemId := IdOf(9);
            Row.Insert(false, true);
            Row.EntityId := IdOf(6);
            Held := Format(Row.Insert(false, true)) + Format(Row.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes4');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_LockTable_Conn()
    // CLAIM: LockTable on a stored record not used before: no error, reads 2.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Row.LockTable();
            Held := Format(Row.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CountApprox_Conn()
    // CLAIM: CountApprox on a stored record not used before: no error, reads 2.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        asserterror begin
            Held := Format(Row.CountApprox());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_LockTable_BoundNoConn()
    // CLAIM: LockTable on a stored record used while connected, the connection unregistered since: no error, reads 2.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Row.LockTable();
            Held := Format(Row.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure Record_CountApprox_BoundNoConn()
    // CLAIM: CountApprox on a stored record used while connected, the connection unregistered since: no error, reads 2.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC CrmOpen Row";
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Row.Name := '';
        Disconnect('LTCRO');
        asserterror begin
            Held := Format(Row.CountApprox());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=2');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_SystemIdInsertKeptEmptyTwice_Conn()
    // CLAIM: two inserts with InsertWithSystemId of a buffer without a SystemId, on an opened RecordRef: no error, reads 4.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            SetId(Ref, 5);
            Ref.Insert(false, true);
            SetId(Ref, 6);
            Ref.Insert(false, true);
            Held := Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=4');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_SystemIdInsertKeptEmptyUsed_Conn()
    // CLAIM: the result of an Insert with InsertWithSystemId of a buffer without a SystemId, on an opened RecordRef: no error, reads Yes3.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            SetId(Ref, 5);
            Held := Format(Ref.Insert(false, true)) + Format(Ref.Count());
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yes3');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_GetBySystemIdNullDescending_Conn()
    // CLAIM: GetBySystemId of the null Guid in descending order, on an opened RecordRef: no error, reads Yesone.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.Ascending(false);
            Held := Format(Ref.GetBySystemId(IdOf(0))) + NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yesone');
        LeaveDisconnected();
        Observer.Verify();
    end;

    [Test]
    procedure RefOpened_GetBySystemIdNullOtherOrder_Conn()
    // CLAIM: GetBySystemId of the null Guid, sorted by Amount descending, on an opened RecordRef: no error, reads Yesone.
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
        Held: Text;
        Reading: Text;
    begin
        Initialize();
        Connect('LTCRO');
        Seed();
        Ref.Open(Database::"REC CrmOpen Row");
        asserterror begin
            Ref.SetView('SORTING(Field3) ORDER(Descending)');
            Held := Format(Ref.GetBySystemId(IdOf(0))) + NameOf(Ref);
            Error('cell done');
        end;
        Reading := Outcome() + '; value=' + Held;
        Observer.Observe('reading', Reading);
        Observer.Expect('reading', 'raised=No; code=; text=; value=Yesone');
        LeaveDisconnected();
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Side: Record "REC CrmOpen Side";
        EntryNo: Integer;
    begin
        LeaveDisconnected();
        // Two entries for row 1, one for row 2; committed, so that the asserterror of a cell keeps them.
        Side.DeleteAll();
        for EntryNo := 1 to 3 do begin
            Side."Entry No." := EntryNo;
            Side."Row Id" := IdOf((EntryNo + 1) div 2);
            Side.Insert();
        end;
        Commit();
        ClearLastError();
    end;

    // Every test ends here, before Verify: no connection stays registered for the next test or codeunit.
    local procedure LeaveDisconnected()
    begin
        if HasTableConnection(TableConnectionType::CRM, 'LTCRO') then
            Disconnect('LTCRO');
        if HasTableConnection(TableConnectionType::CRM, 'LTCRP') then
            Disconnect('LTCRP');
    end;

    local procedure Connect(Name: Text)
    begin
        RegisterTableConnection(TableConnectionType::CRM, Name, '@@test@@');
        SetDefaultTableConnection(TableConnectionType::CRM, Name);
    end;

    local procedure Disconnect(Name: Text)
    begin
        UnregisterTableConnection(TableConnectionType::CRM, Name);
    end;

    // Rows 1 (one, 10) and 2 (two, 20) in the default connection.
    local procedure Seed()
    var
        Seeded: Record "REC CrmOpen Row";
    begin
        Seeded.EntityId := IdOf(1);
        Seeded.Name := 'one';
        Seeded.Amount := 10;
        Seeded.Insert();
        Seeded.EntityId := IdOf(2);
        Seeded.Name := 'two';
        Seeded.Amount := 20;
        Seeded.Insert();
    end;

    local procedure IdOf(Number: Integer) Id: Guid
    begin
        Evaluate(Id, '{00000000-0000-0000-0000-00000000000' + Format(Number) + '}');
    end;

    local procedure SetId(var Target: RecordRef; Number: Integer)
    begin
        Target.Field(1).Value := IdOf(Number);
    end;

    local procedure NameOf(var Target: RecordRef): Text
    begin
        exit(Format(Target.Field(2).Value()));
    end;

    local procedure NameOfValue(Target: RecordRef): Text
    begin
        exit(Format(Target.Field(2).Value()));
    end;

    local procedure Touch(var Target: Record "REC CrmOpen Row")
    begin
    end;

    [TryFunction]
    local procedure TryOpen(var Target: RecordRef)
    begin
        Target.Open(Database::"REC CrmOpen Row");
    end;

    local procedure Outcome(): Text
    begin
        if GetLastErrorText() = 'cell done' then
            exit('raised=No; code=; text=');
        exit('raised=Yes; code=' + GetLastErrorCode() + '; text=' + GetLastErrorText());
    end;
}
