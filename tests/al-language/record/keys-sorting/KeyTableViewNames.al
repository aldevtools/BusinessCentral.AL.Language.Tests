// Pins which field a name in a RecordRef.SetView text reaches (the name SystemId names no field there; $systemId, the
// caption and the field number do), on an ordinary and on a temporary-type table; and which keys a CRM and a CDS table
// opened as temporary records have (no SystemId key). AL Runner issues 11181 and 8583.
// Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-table-keys
// local object: the test enumerates the table's keys.

table 83322 "LT KeyView Ordinary"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; Pk; Guid) { }
        field(2; Name; Text[50]) { }
        field(3; City; Text[50]) { }
        field(6; Plain; Integer) { }
        field(7; Row; Integer) { }
    }

    keys
    {
        key(PK; Pk) { }
        key(K2; Name) { }
        key(K3; City, Name) { }
    }
}

table 83323 "LT KeyView Temporary"
{
    DataClassification = CustomerContent;
    TableType = Temporary;

    fields
    {
        field(1; Pk; Guid) { }
        field(2; Name; Text[50]) { }
        field(3; City; Text[50]) { }
        field(6; Plain; Integer) { }
        field(7; Row; Integer) { }
    }

    keys
    {
        key(PK; Pk) { }
        key(K2; Name) { }
        key(K3; City, Name) { }
    }
}

table 83324 "LT KeyView Crm"
{
    DataClassification = CustomerContent;
    ExternalName = 'account';
    TableType = CRM;

    fields
    {
        field(1; Pk; Guid) { ExternalName = 'accountid'; ExternalType = 'Uniqueidentifier'; }
        field(2; Name; Text[50]) { ExternalName = 'name'; ExternalType = 'String'; }
        field(3; City; Text[50]) { ExternalName = 'city'; ExternalType = 'String'; }
        field(6; Plain; Integer) { ExternalName = 'plain'; ExternalType = 'Integer'; }
        field(7; Row; Integer) { ExternalName = 'row'; ExternalType = 'Integer'; }
    }

    keys
    {
        key(PK; Pk) { }
        key(K2; Name) { }
        key(K3; City, Name) { }
    }
}

table 83325 "LT KeyView Cds"
{
    DataClassification = CustomerContent;
    ExternalName = 'account';
    TableType = CDS;

    fields
    {
        field(1; Pk; Guid) { ExternalName = 'accountid'; ExternalType = 'Uniqueidentifier'; }
        field(2; Name; Text[50]) { ExternalName = 'name'; ExternalType = 'String'; }
        field(3; City; Text[50]) { ExternalName = 'city'; ExternalType = 'String'; }
        field(6; Plain; Integer) { ExternalName = 'plain'; ExternalType = 'Integer'; }
        field(7; Row; Integer) { ExternalName = 'row'; ExternalType = 'Integer'; }
    }

    keys
    {
        key(PK; Pk) { }
        key(K2; Name) { }
        key(K3; City, Name) { }
    }
}

codeunit 83302 "LT KeyView Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        CrmRec: Record "LT KeyView Crm" temporary;
        CdsRec: Record "LT KeyView Cds" temporary;

    [Test]
    procedure Ordinary_SortingOnSystemIdFromEachKey()
    var
        Ref: RecordRef;
    begin
        Make('NO', Ref);
        Assert.AreEqual('c1 S(Field1) 123', View(Ref, 'SORTING(SystemId)'), 'SORTING(SystemId) step 1');
        Make('NO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c1 S(Field1) 123', View(Ref, 'SORTING(SystemId)'), 'SORTING(SystemId) step 2');
        Make('NO', Ref);
        Ref.CurrentKeyIndex(3);
        Assert.AreEqual('c1 S(Field1) 123', View(Ref, 'SORTING(SystemId)'), 'SORTING(SystemId) step 3');
        Make('NO', Ref);
        Assert.AreEqual('c-1 S(Field6) 321', View(Ref, 'SORTING(Field6)'), 'SORTING(Field6) step 4');
        Assert.AreEqual('c1 S(Field1) 123', View(Ref, 'SORTING(SystemId)'), 'SORTING(SystemId) step 5');
    end;

    [Test]
    procedure Ordinary_SortingOnTheSystemIdFieldNumber()
    var
        Ref: RecordRef;
    begin
        Make('NO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c4 S(Field2000000000) 213', View(Ref, 'SORTING(Field2000000000)'), 'SORTING(Field2000000000) from key 2');
        Make('NO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c3 S(Field3,Field2) 231', View(Ref, 'SORTING(SystemId,Field3)'), 'SORTING(SystemId,Field3) from key 2');
        Make('NO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c3 S(Field3,Field2) 231', View(Ref, 'SORTING(Field3,SystemId)'), 'SORTING(Field3,SystemId) from key 2');
    end;

    [Test]
    procedure Ordinary_SortingListsWithSystemId()
    var
        Ref: RecordRef;
    begin
        Make('NO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c1 S(Field1) 123', View(Ref, 'SORTING(SystemId,Field1)'), 'SORTING(SystemId,Field1) from key 2');
        Make('NO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c-1 S(Field6) 321', View(Ref, 'SORTING(Field6,SystemId)'), 'SORTING(Field6,SystemId) from key 2');
        Make('NO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c-1 S(Field6) 321', View(Ref, 'SORTING(Field6)'), 'SORTING(Field6) from key 2');
    end;

    [Test]
    procedure Ordinary_NamesInSorting()
    var
        Ref: RecordRef;
    begin
        Make('NO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c4 S(Field2000000000) 213', View(Ref, 'SORTING($systemId)'), 'SORTING($systemId) from key 2');
        Make('NO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c4 S(Field2000000000) 213', View(Ref, 'SORTING("$systemId")'), 'SORTING("$systemId") from key 2');
        Make('NO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c4 S(Field2000000000) 213', View(Ref, 'SORTING(System ID)'), 'SORTING(System ID) from key 2');
        Make('NO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c4 S(Field2000000000) 213', View(Ref, 'SORTING("System ID")'), 'SORTING("System ID") from key 2');
        Make('NO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c-1 S(Field2000000000,Field3) 213', View(Ref, 'SORTING(System ID,Field3)'), 'SORTING(System ID,Field3) from key 2');
        Make('NO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c1 S(Field1) 123', View(Ref, 'SORTING("SystemId")'), 'SORTING("SystemId") from key 2');
        Make('NO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c1 S(Field1) 123', View(Ref, 'SORTING(systemid)'), 'SORTING(systemid) from key 2');
        Make('NO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c1 S(Field1) 123', View(Ref, 'SORTING(SystemId,SystemId)'), 'SORTING(SystemId,SystemId) from key 2');
        Make('NO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c1 S(Field1) 123', View(Ref, 'SORTING(SystemId,NoSuchName)'), 'SORTING(SystemId,NoSuchName) from key 2');
        Make('NO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c3 S(Field3,Field2) 231', View(Ref, 'SORTING(NoSuchName,Field3)'), 'SORTING(NoSuchName,Field3) from key 2');
        Make('NO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c3 S(Field3,Field2) 231', View(Ref, 'SORTING(Field3,NoSuchName)'), 'SORTING(Field3,NoSuchName) from key 2');
        Make('NO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c-1 S(Field6,Field2) 321', View(Ref, 'SORTING(Field6,NoSuchName,Field2)'), 'SORTING(Field6,NoSuchName,Field2) from key 2');
    end;

    [Test]
    procedure Ordinary_SystemFieldsInSorting()
    var
        Ref: RecordRef;
    begin
        Make('NO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c-1 S(Field2000000001) 123', View(Ref, 'SORTING(SystemCreatedAt)'), 'SORTING(SystemCreatedAt) from key 2');
        Make('NO', Ref);
        Ref.CurrentKeyIndex(2);
        // No row order here: the platform stamps SystemCreatedAt from the clock, so it depends on the clock whether Field3 decides.
        Ref.SetView('SORTING(SystemCreatedAt,Field3)');
        Assert.AreEqual('VERSION(1) SORTING(Field2000000001,Field3)', Ref.GetView(false), 'SORTING(SystemCreatedAt,Field3) from key 2');
        Assert.AreEqual(-1, Ref.CurrentKeyIndex, 'CurrentKeyIndex after SORTING(SystemCreatedAt,Field3)');
        Make('NO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c-1 S(Field2000000001) 123', View(Ref, 'SORTING(Field2000000001)'), 'SORTING(Field2000000001) from key 2');
        Make('NO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c-1 S(Field2000000004) 123', View(Ref, 'SORTING(SystemModifiedBy)'), 'SORTING(SystemModifiedBy) from key 2');
        Make('NO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c1 S(Field1) 123', View(Ref, 'SORTING(SystemRowVersion)'), 'SORTING(SystemRowVersion) from key 2');
        Make('NO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c-1 S(Field2000000000,Field3) 213', View(Ref, 'SORTING(Field2000000000,Field3)'), 'SORTING(Field2000000000,Field3) from key 2');
        Make('NO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c-1 S(Field3,Field2000000000) 231', View(Ref, 'SORTING(Field3,Field2000000000)'), 'SORTING(Field3,Field2000000000) from key 2');
    end;

    [Test]
    procedure Ordinary_SystemIdInWhere()
    var
        Ref: RecordRef;
    begin
        Make('NO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c1 S(Field1) 123', View(Ref, 'WHERE(SystemId=FILTER({11111111-1111-1111-1111-111111111111}))'), 'WHERE(SystemId=FILTER({11111111-1111-1111-1111-111111111111})) from key 2');
        Make('NO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c1 S(Field1) 123', View(Ref, 'WHERE(SystemId=CONST({11111111-1111-1111-1111-111111111111}))'), 'WHERE(SystemId=CONST({11111111-1111-1111-1111-111111111111})) from key 2');
        Make('NO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c1 S(Field1) WHERE(Field2000000000=1({11111111-1111-1111-1111-111111111111})) 2', View(Ref, 'WHERE($systemId=FILTER({11111111-1111-1111-1111-111111111111}))'), 'WHERE($systemId=FILTER({11111111-1111-1111-1111-111111111111})) from key 2');
        Make('NO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c1 S(Field1) WHERE(Field2000000000=1({11111111-1111-1111-1111-111111111111})) 2', View(Ref, 'WHERE(Field2000000000=FILTER({11111111-1111-1111-1111-111111111111}))'), 'WHERE(Field2000000000=FILTER({11111111-1111-1111-1111-111111111111})) from key 2');
        Make('NO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c1 S(Field1) WHERE(Field7=1(>1)) 23', View(Ref, 'WHERE(SystemId=FILTER({11111111-1111-1111-1111-111111111111}),Field7=FILTER(>1))'), 'WHERE(SystemId=FILTER({11111111-1111-1111-1111-111111111111}),Field7=FILTER(>1)) from key 2');
        Make('NO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c1 S(Field1) WHERE(Field7=1(>1)) 23', View(Ref, 'WHERE(Field7=FILTER(>1),SystemId=FILTER({11111111-1111-1111-1111-111111111111}))'), 'WHERE(Field7=FILTER(>1),SystemId=FILTER({11111111-1111-1111-1111-111111111111})) from key 2');
    end;

    [Test]
    procedure TemporaryType_SortingOnSystemIdFromEachKey()
    var
        Ref: RecordRef;
    begin
        Make('TO', Ref);
        Assert.AreEqual('c1 S(Field1) 123', View(Ref, 'SORTING(SystemId)'), 'SORTING(SystemId) step 1');
        Make('TO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c1 S(Field1) 123', View(Ref, 'SORTING(SystemId)'), 'SORTING(SystemId) step 2');
        Make('TO', Ref);
        Ref.CurrentKeyIndex(3);
        Assert.AreEqual('c1 S(Field1) 123', View(Ref, 'SORTING(SystemId)'), 'SORTING(SystemId) step 3');
        Make('TO', Ref);
        Assert.AreEqual('c-1 S(Field6) 321', View(Ref, 'SORTING(Field6)'), 'SORTING(Field6) step 4');
        Assert.AreEqual('c1 S(Field1) 123', View(Ref, 'SORTING(SystemId)'), 'SORTING(SystemId) step 5');
    end;

    [Test]
    procedure TemporaryType_SortingOnTheSystemIdFieldNumber()
    var
        Ref: RecordRef;
    begin
        Make('TO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c-1 S(Field2000000000) 213', View(Ref, 'SORTING(Field2000000000)'), 'SORTING(Field2000000000) from key 2');
        Make('TO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c3 S(Field3,Field2) 231', View(Ref, 'SORTING(SystemId,Field3)'), 'SORTING(SystemId,Field3) from key 2');
        Make('TO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c3 S(Field3,Field2) 231', View(Ref, 'SORTING(Field3,SystemId)'), 'SORTING(Field3,SystemId) from key 2');
    end;

    [Test]
    procedure TemporaryType_SortingListsWithSystemId()
    var
        Ref: RecordRef;
    begin
        Make('TO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c1 S(Field1) 123', View(Ref, 'SORTING(SystemId,Field1)'), 'SORTING(SystemId,Field1) from key 2');
        Make('TO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c-1 S(Field6) 321', View(Ref, 'SORTING(Field6,SystemId)'), 'SORTING(Field6,SystemId) from key 2');
        Make('TO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c-1 S(Field6) 321', View(Ref, 'SORTING(Field6)'), 'SORTING(Field6) from key 2');
    end;

    [Test]
    procedure TemporaryType_NamesInSorting()
    var
        Ref: RecordRef;
    begin
        Make('TO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c-1 S(Field2000000000) 213', View(Ref, 'SORTING($systemId)'), 'SORTING($systemId) from key 2');
        Make('TO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c-1 S(Field2000000000) 213', View(Ref, 'SORTING("$systemId")'), 'SORTING("$systemId") from key 2');
        Make('TO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c-1 S(Field2000000000) 213', View(Ref, 'SORTING(System ID)'), 'SORTING(System ID) from key 2');
        Make('TO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c-1 S(Field2000000000) 213', View(Ref, 'SORTING("System ID")'), 'SORTING("System ID") from key 2');
        Make('TO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c-1 S(Field2000000000,Field3) 213', View(Ref, 'SORTING(System ID,Field3)'), 'SORTING(System ID,Field3) from key 2');
        Make('TO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c1 S(Field1) 123', View(Ref, 'SORTING("SystemId")'), 'SORTING("SystemId") from key 2');
        Make('TO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c1 S(Field1) 123', View(Ref, 'SORTING(systemid)'), 'SORTING(systemid) from key 2');
        Make('TO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c1 S(Field1) 123', View(Ref, 'SORTING(SystemId,SystemId)'), 'SORTING(SystemId,SystemId) from key 2');
        Make('TO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c1 S(Field1) 123', View(Ref, 'SORTING(SystemId,NoSuchName)'), 'SORTING(SystemId,NoSuchName) from key 2');
        Make('TO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c3 S(Field3,Field2) 231', View(Ref, 'SORTING(NoSuchName,Field3)'), 'SORTING(NoSuchName,Field3) from key 2');
        Make('TO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c3 S(Field3,Field2) 231', View(Ref, 'SORTING(Field3,NoSuchName)'), 'SORTING(Field3,NoSuchName) from key 2');
        Make('TO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c-1 S(Field6,Field2) 321', View(Ref, 'SORTING(Field6,NoSuchName,Field2)'), 'SORTING(Field6,NoSuchName,Field2) from key 2');
    end;

    [Test]
    procedure TemporaryType_SystemFieldsInSorting()
    var
        Ref: RecordRef;
    begin
        Make('TO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c-1 S(Field2000000001) 123', View(Ref, 'SORTING(SystemCreatedAt)'), 'SORTING(SystemCreatedAt) from key 2');
        Make('TO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c-1 S(Field2000000001,Field3) 231', View(Ref, 'SORTING(SystemCreatedAt,Field3)'), 'SORTING(SystemCreatedAt,Field3) from key 2');
        Make('TO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c-1 S(Field2000000001) 123', View(Ref, 'SORTING(Field2000000001)'), 'SORTING(Field2000000001) from key 2');
        Make('TO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c-1 S(Field2000000004) 123', View(Ref, 'SORTING(SystemModifiedBy)'), 'SORTING(SystemModifiedBy) from key 2');
        Make('TO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c1 S(Field1) 123', View(Ref, 'SORTING(SystemRowVersion)'), 'SORTING(SystemRowVersion) from key 2');
        Make('TO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c-1 S(Field2000000000,Field3) 213', View(Ref, 'SORTING(Field2000000000,Field3)'), 'SORTING(Field2000000000,Field3) from key 2');
        Make('TO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c-1 S(Field3,Field2000000000) 231', View(Ref, 'SORTING(Field3,Field2000000000)'), 'SORTING(Field3,Field2000000000) from key 2');
    end;

    [Test]
    procedure TemporaryType_SystemIdInWhere()
    var
        Ref: RecordRef;
    begin
        Make('TO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c1 S(Field1) 123', View(Ref, 'WHERE(SystemId=FILTER({11111111-1111-1111-1111-111111111111}))'), 'WHERE(SystemId=FILTER({11111111-1111-1111-1111-111111111111})) from key 2');
        Make('TO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c1 S(Field1) 123', View(Ref, 'WHERE(SystemId=CONST({11111111-1111-1111-1111-111111111111}))'), 'WHERE(SystemId=CONST({11111111-1111-1111-1111-111111111111})) from key 2');
        Make('TO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c1 S(Field1) WHERE(Field2000000000=1({11111111-1111-1111-1111-111111111111})) 2', View(Ref, 'WHERE($systemId=FILTER({11111111-1111-1111-1111-111111111111}))'), 'WHERE($systemId=FILTER({11111111-1111-1111-1111-111111111111})) from key 2');
        Make('TO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c1 S(Field1) WHERE(Field2000000000=1({11111111-1111-1111-1111-111111111111})) 2', View(Ref, 'WHERE(Field2000000000=FILTER({11111111-1111-1111-1111-111111111111}))'), 'WHERE(Field2000000000=FILTER({11111111-1111-1111-1111-111111111111})) from key 2');
        Make('TO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c1 S(Field1) WHERE(Field7=1(>1)) 23', View(Ref, 'WHERE(SystemId=FILTER({11111111-1111-1111-1111-111111111111}),Field7=FILTER(>1))'), 'WHERE(SystemId=FILTER({11111111-1111-1111-1111-111111111111}),Field7=FILTER(>1)) from key 2');
        Make('TO', Ref);
        Ref.CurrentKeyIndex(2);
        Assert.AreEqual('c1 S(Field1) WHERE(Field7=1(>1)) 23', View(Ref, 'WHERE(Field7=FILTER(>1),SystemId=FILTER({11111111-1111-1111-1111-111111111111}))'), 'WHERE(Field7=FILTER(>1),SystemId=FILTER({11111111-1111-1111-1111-111111111111})) from key 2');
    end;

    [Test]
    procedure Crm_OpenTemporary_HasNoSystemIdKey()
    var
        Ref: RecordRef;
        Unused: Text;
    begin
        Make('COt', Ref);
        Assert.AreEqual(3, Ref.KeyCount(), 'KeyCount');
        Assert.AreEqual('c1 S(Field1) 123', Snap(Ref), 'as opened');
        asserterror Unused := Ref.KeyIndex(4).FieldIndex(1).Name;
        Assert.AreEqual('IndexOutOfBounds', GetLastErrorCode(), 'KeyIndex code');
        Assert.AreEqual('Index out of bounds.', GetLastErrorText(), 'KeyIndex text');
        asserterror Ref.CurrentKeyIndex(4);
        Assert.AreEqual('DB:KeyNotFound', GetLastErrorCode(), 'CurrentKeyIndex code');
        Assert.AreEqual('The LT KeyView Crm table does not have an active key at index 4.', GetLastErrorText(), 'CurrentKeyIndex text');
        Assert.AreEqual('c1 S(Field1) 123', Snap(Ref), 'after the refused calls');
        Assert.AreEqual('c1 S(Field1) 123', View(Ref, 'SORTING(SystemId)'), 'SORTING(SystemId)');
    end;

    [Test]
    procedure Crm_GetTable_HasNoSystemIdKey()
    var
        Ref: RecordRef;
        Unused: Text;
    begin
        Make('CG', Ref);
        Assert.AreEqual(3, Ref.KeyCount(), 'KeyCount');
        Assert.AreEqual('c1 S(Field1) 123', Snap(Ref), 'as opened');
        asserterror Unused := Ref.KeyIndex(4).FieldIndex(1).Name;
        Assert.AreEqual('IndexOutOfBounds', GetLastErrorCode(), 'KeyIndex code');
        Assert.AreEqual('Index out of bounds.', GetLastErrorText(), 'KeyIndex text');
        asserterror Ref.CurrentKeyIndex(4);
        Assert.AreEqual('DB:KeyNotFound', GetLastErrorCode(), 'CurrentKeyIndex code');
        Assert.AreEqual('The LT KeyView Crm table does not have an active key at index 4.', GetLastErrorText(), 'CurrentKeyIndex text');
        Assert.AreEqual('c1 S(Field1) 123', Snap(Ref), 'after the refused calls');
        Assert.AreEqual('c1 S(Field1) 123', View(Ref, 'SORTING(SystemId)'), 'SORTING(SystemId)');
    end;

    [Test]
    procedure Crm_SetCurrentKeyOnSystemId()
    var
        Ref: RecordRef;
    begin
        Make('CG', Ref);
        CrmRec.Reset();
        CrmRec.SetCurrentKey(SystemId);
        Ref.GetTable(CrmRec);
        Assert.AreEqual('c-1 S(Field2000000000) 213', Snap(Ref), 'SetCurrentKey(SystemId)');
        Assert.AreEqual('c1 S(Field1) 123', View(Ref, 'SORTING(SystemId)'), 'SetView after SetCurrentKey(SystemId)');
        CrmRec.Reset();
        CrmRec.SetCurrentKey(Plain);
        Ref.GetTable(CrmRec);
        Assert.AreEqual('c-1 S(Field6) 321', Snap(Ref), 'SetCurrentKey(Plain)');
        Assert.AreEqual('c1 S(Field1) 123', View(Ref, 'SORTING(SystemId)'), 'SetView after SetCurrentKey(Plain)');
        CrmRec.Reset();
        CrmRec.SetCurrentKey(SystemId, Name);
        Ref.GetTable(CrmRec);
        Assert.AreEqual('c-1 S(Field2000000000,Field2) 213', Snap(Ref), 'SetCurrentKey(SystemId, Name)');
        CrmRec.Reset();
        CrmRec.SetCurrentKey(Name, SystemId);
        Ref.GetTable(CrmRec);
        Assert.AreEqual('c-1 S(Field2,Field2000000000) 312', Snap(Ref), 'SetCurrentKey(Name, SystemId)');
    end;

    [Test]
    procedure Cds_OpenTemporary_HasNoSystemIdKey()
    var
        Ref: RecordRef;
        Unused: Text;
    begin
        Make('DOt', Ref);
        Assert.AreEqual(3, Ref.KeyCount(), 'KeyCount');
        Assert.AreEqual('c1 S(Field1) 123', Snap(Ref), 'as opened');
        asserterror Unused := Ref.KeyIndex(4).FieldIndex(1).Name;
        Assert.AreEqual('IndexOutOfBounds', GetLastErrorCode(), 'KeyIndex code');
        Assert.AreEqual('Index out of bounds.', GetLastErrorText(), 'KeyIndex text');
        asserterror Ref.CurrentKeyIndex(4);
        Assert.AreEqual('DB:KeyNotFound', GetLastErrorCode(), 'CurrentKeyIndex code');
        Assert.AreEqual('The LT KeyView Cds table does not have an active key at index 4.', GetLastErrorText(), 'CurrentKeyIndex text');
        Assert.AreEqual('c1 S(Field1) 123', Snap(Ref), 'after the refused calls');
        Assert.AreEqual('c1 S(Field1) 123', View(Ref, 'SORTING(SystemId)'), 'SORTING(SystemId)');
    end;

    [Test]
    procedure Cds_GetTable_HasNoSystemIdKey()
    var
        Ref: RecordRef;
        Unused: Text;
    begin
        Make('DG', Ref);
        Assert.AreEqual(3, Ref.KeyCount(), 'KeyCount');
        Assert.AreEqual('c1 S(Field1) 123', Snap(Ref), 'as opened');
        asserterror Unused := Ref.KeyIndex(4).FieldIndex(1).Name;
        Assert.AreEqual('IndexOutOfBounds', GetLastErrorCode(), 'KeyIndex code');
        Assert.AreEqual('Index out of bounds.', GetLastErrorText(), 'KeyIndex text');
        asserterror Ref.CurrentKeyIndex(4);
        Assert.AreEqual('DB:KeyNotFound', GetLastErrorCode(), 'CurrentKeyIndex code');
        Assert.AreEqual('The LT KeyView Cds table does not have an active key at index 4.', GetLastErrorText(), 'CurrentKeyIndex text');
        Assert.AreEqual('c1 S(Field1) 123', Snap(Ref), 'after the refused calls');
        Assert.AreEqual('c1 S(Field1) 123', View(Ref, 'SORTING(SystemId)'), 'SORTING(SystemId)');
    end;

    [Test]
    procedure Cds_SetCurrentKeyOnSystemId()
    var
        Ref: RecordRef;
    begin
        Make('DG', Ref);
        CdsRec.Reset();
        CdsRec.SetCurrentKey(SystemId);
        Ref.GetTable(CdsRec);
        Assert.AreEqual('c-1 S(Field2000000000) 213', Snap(Ref), 'SetCurrentKey(SystemId)');
        Assert.AreEqual('c1 S(Field1) 123', View(Ref, 'SORTING(SystemId)'), 'SetView after SetCurrentKey(SystemId)');
        CdsRec.Reset();
        CdsRec.SetCurrentKey(Plain);
        Ref.GetTable(CdsRec);
        Assert.AreEqual('c-1 S(Field6) 321', Snap(Ref), 'SetCurrentKey(Plain)');
        Assert.AreEqual('c1 S(Field1) 123', View(Ref, 'SORTING(SystemId)'), 'SetView after SetCurrentKey(Plain)');
        CdsRec.Reset();
        CdsRec.SetCurrentKey(SystemId, Name);
        Ref.GetTable(CdsRec);
        Assert.AreEqual('c-1 S(Field2000000000,Field2) 213', Snap(Ref), 'SetCurrentKey(SystemId, Name)');
        CdsRec.Reset();
        CdsRec.SetCurrentKey(Name, SystemId);
        Ref.GetTable(CdsRec);
        Assert.AreEqual('c-1 S(Field2,Field2000000000) 312', Snap(Ref), 'SetCurrentKey(Name, SystemId)');
    end;

    // Three rows. In the order of the rows they read: by Pk 123, by Name 312, by City 231, by Plain 321, by SystemId 213.
    local procedure Make(Kind: Text; var Ref: RecordRef)
    var
    begin
        CrmRec.Reset();
        CdsRec.Reset();
        Clear(Ref);
        case Kind of
            'NO':
                Ref.Open(Database::"LT KeyView Ordinary");
            'TO':
                Ref.Open(Database::"LT KeyView Temporary");
            'COt':
                Ref.Open(Database::"LT KeyView Crm", true);
            'CG':
                Ref.GetTable(CrmRec);
            'DOt':
                Ref.Open(Database::"LT KeyView Cds", true);
            'DG':
                Ref.GetTable(CdsRec);
        end;
        if Ref.IsEmpty() then begin
            AddRow(Ref, 1, 'B', 'C', 3, '2');
            AddRow(Ref, 2, 'C', 'A', 2, '1');
            AddRow(Ref, 3, 'A', 'B', 1, '3');
        end;
        Ref.Reset();
    end;

    local procedure RepeatedGuid(Digit: Text) Value: Guid
    begin
        Evaluate(Value, ConvertStr('00000000-0000-0000-0000-000000000000', '0', Digit));
    end;

    local procedure AddRow(var Ref: RecordRef; Row: Integer; NameValue: Text; CityValue: Text; PlainValue: Integer; SystemIdDigit: Text)
    begin
        Ref.Init();
        Ref.Field(1).Value := RepeatedGuid(Format(Row));
        Ref.Field(2).Value := NameValue;
        Ref.Field(3).Value := CityValue;
        Ref.Field(6).Value := PlainValue;
        Ref.Field(7).Value := Row;
        Ref.Field(Ref.SystemIdNo).Value := RepeatedGuid(SystemIdDigit);
        Ref.Insert(false, true);
    end;

    // "c<CurrentKeyIndex> <view, with S for SORTING> <the Row values in the order read>"
    local procedure Snap(var Ref: RecordRef) Result: Text
    var
        ViewText: Text;
    begin
        ViewText := Ref.GetView(false);
        Result := 'c' + Format(Ref.CurrentKeyIndex) + ' ' + ViewText.Replace('VERSION(1) ', '').Replace('SORTING', 'S') + ' ';
        if Ref.FindSet() then
            repeat
                Result += Format(Ref.Field(7).Value);
            until Ref.Next() = 0;
    end;

    local procedure View(var Ref: RecordRef; NewView: Text): Text
    begin
        Ref.SetView(NewView);
        exit(Snap(Ref));
    end;
}
