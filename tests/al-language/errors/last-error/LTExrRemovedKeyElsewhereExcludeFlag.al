tableextension 94775 "LT EXR Return Reason Ext" extends "Return Reason"
{
    fields
    {
        field(94775; "LT EXR Removed Fld"; Integer) { DataClassification = SystemMetadata; }
    }
    keys
    {
        key(LTExrRemoved; "LT EXR Removed Fld") { ObsoleteState = Removed; ObsoleteReason = 'x'; ObsoleteTag = '1.0'; }
    }
}

table 94776 "LT EXR No Keys"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
    }
}

tableextension 94777 "LT EXR No Keys Ext" extends "LT EXR No Keys"
{
    fields
    {
        field(94777; "LT EXR No Keys Fld"; Integer) { DataClassification = SystemMetadata; }
    }
    keys
    {
        key(LTExrRemoved; "LT EXR No Keys Fld") { ObsoleteState = Removed; ObsoleteReason = 'x'; ObsoleteTag = '1.0'; }
    }
}

table 94778 "LT EXR Removed Temp"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(Old; Qty) { ObsoleteState = Removed; ObsoleteReason = 'x'; ObsoleteTag = '1.0'; }
    }
}

table 94761 "LT EXR Removed CRM"
{
    DataClassification = SystemMetadata;
    TableType = CRM;
    ExternalName = 'ltexr_crmremoved';
    fields
    {
        field(1; Id; Guid) { ExternalName = 'ltexr_crmremovedid'; ExternalType = 'Uniqueidentifier'; ExternalAccess = Insert; }
        field(2; Qty; Integer) { ExternalName = 'ltexr_crmremoved_qty'; ExternalType = 'Integer'; }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(Old; Qty) { ObsoleteState = Removed; ObsoleteReason = 'x'; ObsoleteTag = '1.0'; }
    }
}

table 94762 "LT EXR Plain CRM"
{
    DataClassification = SystemMetadata;
    TableType = CRM;
    ExternalName = 'ltexr_crmplain';
    fields
    {
        field(1; Id; Guid) { ExternalName = 'ltexr_crmplainid'; ExternalType = 'Uniqueidentifier'; ExternalAccess = Insert; }
        field(2; Qty; Integer) { ExternalName = 'ltexr_crmplain_qty'; ExternalType = 'Integer'; }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 94763 "LT EXR Removed CDS"
{
    DataClassification = SystemMetadata;
    TableType = CDS;
    ExternalName = 'ltexr_cdsremoved';
    fields
    {
        field(1; Id; Guid) { ExternalName = 'ltexr_cdsremovedid'; ExternalType = 'Uniqueidentifier'; ExternalAccess = Insert; }
        field(2; Qty; Integer) { ExternalName = 'ltexr_cdsremoved_qty'; ExternalType = 'Integer'; }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(Old; Qty) { ObsoleteState = Removed; ObsoleteReason = 'x'; ObsoleteTag = '1.0'; }
    }
}

table 94764 "LT EXR Plain CDS"
{
    DataClassification = SystemMetadata;
    TableType = CDS;
    ExternalName = 'ltexr_cdsplain';
    fields
    {
        field(1; Id; Guid) { ExternalName = 'ltexr_cdsplainid'; ExternalType = 'Uniqueidentifier'; ExternalAccess = Insert; }
        field(2; Qty; Integer) { ExternalName = 'ltexr_cdsplain_qty'; ExternalType = 'Integer'; }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 94779 "LT EXR Removed Key Elsewhere"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Assert";
        ConnectionNameTok: Label 'LTEXRKEY', Locked = true;
        TestConnectionStringTok: Label '@@test@@', Locked = true;

    // CLAIM: A Removed key that an extension declares on a table of another app raises the array error.
    [Test]
    procedure KeyIndex_RemovedKeyOfABaseTableExtension()
    var
        R: RecordRef;
        Count: Integer;
        I: Integer;
    begin
        R.Open(Database::"Return Reason");
        Count := R.KeyCount();
        foreach I in Outside(Count) do begin
            ClearLastError();
            Assert.IsFalse(TryKeyIndex(R, I), StrSubstNo('KeyIndex(%1)', I));
            Assert.AreEqual('AL:IndexOutOfRange | Index was outside the bounds of the array.', GetLastErrorCode() + ' | ' + GetLastErrorText(true), StrSubstNo('KeyIndex(%1)', I));
        end;
    end;

    // CLAIM: A base table with no Removed key raises Index out of bounds.
    [Test]
    procedure KeyIndex_BaseTableWithoutRemovedKey()
    var
        R: RecordRef;
        Count: Integer;
        I: Integer;
    begin
        R.Open(Database::"Payment Method");
        Count := R.KeyCount();
        foreach I in Outside(Count) do begin
            ClearLastError();
            Assert.IsFalse(TryKeyIndex(R, I), StrSubstNo('KeyIndex(%1)', I));
            Assert.AreEqual('IndexOutOfBounds | Index out of bounds.', GetLastErrorCode() + ' | ' + GetLastErrorText(true), StrSubstNo('KeyIndex(%1)', I));
        end;
    end;

    // CLAIM: The same for a table without a keys section whose extension declares the Removed key.
    [Test]
    procedure KeyIndex_RemovedKeyInExtensionOfTableWithoutKeys()
    var
        R: RecordRef;
        Count: Integer;
        I: Integer;
    begin
        R.Open(Database::"LT EXR No Keys");
        Count := R.KeyCount();
        foreach I in Outside(Count) do begin
            ClearLastError();
            Assert.IsFalse(TryKeyIndex(R, I), StrSubstNo('KeyIndex(%1)', I));
            Assert.AreEqual('AL:IndexOutOfRange | Index was outside the bounds of the array.', GetLastErrorCode() + ' | ' + GetLastErrorText(true), StrSubstNo('KeyIndex(%1)', I));
        end;
    end;

    // CLAIM: The same for a table with TableType = Temporary.
    [Test]
    procedure KeyIndex_RemovedKeyOfTemporaryTable()
    var
        R: RecordRef;
        Count: Integer;
        I: Integer;
    begin
        R.Open(Database::"LT EXR Removed Temp");
        Count := R.KeyCount();
        foreach I in Outside(Count) do begin
            ClearLastError();
            Assert.IsFalse(TryKeyIndex(R, I), StrSubstNo('KeyIndex(%1)', I));
            Assert.AreEqual('AL:IndexOutOfRange | Index was outside the bounds of the array.', GetLastErrorCode() + ' | ' + GetLastErrorText(true), StrSubstNo('KeyIndex(%1)', I));
        end;
    end;

    // CLAIM: The same for a table with TableType = CRM on a test table connection.
    [Test]
    procedure KeyIndex_RemovedKeyOfCrmTable()
    var
        R: RecordRef;
        Count: Integer;
        I: Integer;
    begin
        UseTestConnection();
        R.Open(Database::"LT EXR Removed CRM");
        Count := R.KeyCount();
        foreach I in Outside(Count) do begin
            ClearLastError();
            Assert.IsFalse(TryKeyIndex(R, I), StrSubstNo('KeyIndex(%1)', I));
            Assert.AreEqual('AL:IndexOutOfRange | Index was outside the bounds of the array.', GetLastErrorCode() + ' | ' + GetLastErrorText(true), StrSubstNo('KeyIndex(%1)', I));
        end;
        R.Close();
        UnregisterTableConnection(TableConnectionType::CRM, ConnectionNameTok);
    end;

    // CLAIM: A CRM table with no Removed key raises Index out of bounds.
    [Test]
    procedure KeyIndex_CrmTableWithoutRemovedKey()
    var
        R: RecordRef;
        Count: Integer;
        I: Integer;
    begin
        UseTestConnection();
        R.Open(Database::"LT EXR Plain CRM");
        Count := R.KeyCount();
        foreach I in Outside(Count) do begin
            ClearLastError();
            Assert.IsFalse(TryKeyIndex(R, I), StrSubstNo('KeyIndex(%1)', I));
            Assert.AreEqual('IndexOutOfBounds | Index out of bounds.', GetLastErrorCode() + ' | ' + GetLastErrorText(true), StrSubstNo('KeyIndex(%1)', I));
        end;
        R.Close();
        UnregisterTableConnection(TableConnectionType::CRM, ConnectionNameTok);
    end;

    // CLAIM: The same for a table with TableType = CDS.
    [Test]
    procedure KeyIndex_RemovedKeyOfCdsTable()
    var
        R: RecordRef;
        Count: Integer;
        I: Integer;
    begin
        UseTestConnection();
        R.Open(Database::"LT EXR Removed CDS");
        Count := R.KeyCount();
        foreach I in Outside(Count) do begin
            ClearLastError();
            Assert.IsFalse(TryKeyIndex(R, I), StrSubstNo('KeyIndex(%1)', I));
            Assert.AreEqual('AL:IndexOutOfRange | Index was outside the bounds of the array.', GetLastErrorCode() + ' | ' + GetLastErrorText(true), StrSubstNo('KeyIndex(%1)', I));
        end;
        R.Close();
        UnregisterTableConnection(TableConnectionType::CRM, ConnectionNameTok);
    end;

    // CLAIM: A CDS table with no Removed key raises Index out of bounds.
    [Test]
    procedure KeyIndex_CdsTableWithoutRemovedKey()
    var
        R: RecordRef;
        Count: Integer;
        I: Integer;
    begin
        UseTestConnection();
        R.Open(Database::"LT EXR Plain CDS");
        Count := R.KeyCount();
        foreach I in Outside(Count) do begin
            ClearLastError();
            Assert.IsFalse(TryKeyIndex(R, I), StrSubstNo('KeyIndex(%1)', I));
            Assert.AreEqual('IndexOutOfBounds | Index out of bounds.', GetLastErrorCode() + ' | ' + GetLastErrorText(true), StrSubstNo('KeyIndex(%1)', I));
        end;
        R.Close();
        UnregisterTableConnection(TableConnectionType::CRM, ConnectionNameTok);
    end;

    local procedure UseTestConnection()
    begin
        if HasTableConnection(TableConnectionType::CRM, ConnectionNameTok) then
            UnregisterTableConnection(TableConnectionType::CRM, ConnectionNameTok);
        RegisterTableConnection(TableConnectionType::CRM, ConnectionNameTok, TestConnectionStringTok);
        SetDefaultTableConnection(TableConnectionType::CRM, ConnectionNameTok);
    end;

    local procedure Outside(KeyCount: Integer) L: List of [Integer]
    begin
        L.Add(-1);
        L.Add(0);
        L.Add(KeyCount + 1);
        L.Add(KeyCount + 2);
    end;

    [TryFunction]
    local procedure TryKeyIndex(var R: RecordRef; I: Integer)
    var
        K: KeyRef;
    begin
        K := R.KeyIndex(I);
    end;
}
