// Pins the "Key" and SumIndexFields columns of the Key virtual table for tables whose TableType only a Target = OnPrem app may
// use (AL0447 in an extension app): ExternalSQL, Exchange and MicrosoftGraph (AL Runner issues 11181 and 8583).
// Each column lists a field by its declared name, whatever way the property spells it, and quotes a name that holds a comma.
// These tables have no row for the SystemId key.
// Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/properties/devenv-tabletype-property
// local object: the tests read the keys of the tables declared here.

table 98653 "LT Key OnPrem ExternalSql"
{
    DataClassification = SystemMetadata;
    TableType = ExternalSQL;

    fields
    {
        field(1; PK; Integer) { }
        field(2; Amt; Decimal) { }
        field(3; "B,C"; Integer) { }
        field(4; "S,T"; Decimal) { }
    }

    keys
    {
        key(PK; PK) { Clustered = true; }
        key(K2; "B,C") { }
        key(K3; "B,C", PK) { SumIndexFields = AMT, "S,T"; }
        key(K4; aMT) { SumIndexFields = amt; }
    }
}

table 98654 "LT Key OnPrem Exchange"
{
    DataClassification = SystemMetadata;
    TableType = Exchange;

    fields
    {
        field(1; PK; Integer) { }
        field(2; Amt; Decimal) { }
        field(3; "B,C"; Integer) { }
        field(4; "S,T"; Decimal) { }
    }

    keys
    {
        key(PK; PK) { Clustered = true; }
        key(K2; "B,C") { }
        key(K3; "B,C", PK) { SumIndexFields = AMT, "S,T"; }
        key(K4; aMT) { SumIndexFields = amt; }
    }
}

table 98655 "LT Key OnPrem Graph"
{
    DataClassification = SystemMetadata;
    TableType = MicrosoftGraph;

    fields
    {
        field(1; PK; Integer) { }
        field(2; Amt; Decimal) { }
        field(3; "B,C"; Integer) { }
        field(4; "S,T"; Decimal) { }
    }

    keys
    {
        key(PK; PK) { Clustered = true; }
        key(K2; "B,C") { }
        key(K3; "B,C", PK) { SumIndexFields = AMT, "S,T"; }
        key(K4; aMT) { SumIndexFields = amt; }
    }
}

codeunit 98654 "LT Key OnPrem Types"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure ExternalSql_KeyAndSumIndexFieldsLists()
    begin
        AssertKey(Database::"LT Key OnPrem ExternalSql", 2, '"B,C"', '');
        AssertKey(Database::"LT Key OnPrem ExternalSql", 3, '"B,C",PK', 'Amt,"S,T"');
        AssertKey(Database::"LT Key OnPrem ExternalSql", 4, 'Amt', 'Amt');
    end;

    [Test]
    procedure ExternalSql_HasNoSystemIdKey()
    var
        KeyRow: Record "Key";
    begin
        KeyRow.SetRange(TableNo, Database::"LT Key OnPrem ExternalSql");
        Assert.AreEqual(4, KeyRow.Count(), 'one row per declared key');
    end;

    [Test]
    procedure Exchange_KeyAndSumIndexFieldsLists()
    begin
        AssertKey(Database::"LT Key OnPrem Exchange", 2, '"B,C"', '');
        AssertKey(Database::"LT Key OnPrem Exchange", 3, '"B,C",PK', 'Amt,"S,T"');
        AssertKey(Database::"LT Key OnPrem Exchange", 4, 'Amt', 'Amt');
    end;

    [Test]
    procedure Exchange_HasNoSystemIdKey()
    var
        KeyRow: Record "Key";
    begin
        KeyRow.SetRange(TableNo, Database::"LT Key OnPrem Exchange");
        Assert.AreEqual(4, KeyRow.Count(), 'one row per declared key');
    end;

    [Test]
    procedure Graph_KeyAndSumIndexFieldsLists()
    begin
        AssertKey(Database::"LT Key OnPrem Graph", 2, '"B,C"', '');
        AssertKey(Database::"LT Key OnPrem Graph", 3, '"B,C",PK', 'Amt,"S,T"');
        AssertKey(Database::"LT Key OnPrem Graph", 4, 'Amt', 'Amt');
    end;

    [Test]
    procedure Graph_HasNoSystemIdKey()
    var
        KeyRow: Record "Key";
    begin
        KeyRow.SetRange(TableNo, Database::"LT Key OnPrem Graph");
        Assert.AreEqual(4, KeyRow.Count(), 'one row per declared key');
    end;

    [Test]
    procedure ExternalSql_Ref_CountsNoSystemIdKey()
    var
        TempRec: Record "LT Key OnPrem ExternalSql" temporary;
        Ref: RecordRef;
    begin
        Ref.GetTable(TempRec);
        Assert.AreEqual(4, Ref.KeyCount(), 'KeyCount');
        asserterror Ref.CurrentKeyIndex(5);
        Assert.ExpectedErrorCode('DB:KeyNotFound');
    end;

    [Test]
    procedure Exchange_Ref_CountsNoSystemIdKey()
    var
        TempRec: Record "LT Key OnPrem Exchange" temporary;
        Ref: RecordRef;
    begin
        Ref.GetTable(TempRec);
        Assert.AreEqual(4, Ref.KeyCount(), 'KeyCount');
        asserterror Ref.CurrentKeyIndex(5);
        Assert.ExpectedErrorCode('DB:KeyNotFound');
    end;

    [Test]
    procedure Graph_Ref_CountsNoSystemIdKey()
    var
        TempRec: Record "LT Key OnPrem Graph" temporary;
        Ref: RecordRef;
    begin
        Ref.GetTable(TempRec);
        Assert.AreEqual(4, Ref.KeyCount(), 'KeyCount');
        asserterror Ref.CurrentKeyIndex(5);
        Assert.ExpectedErrorCode('DB:KeyNotFound');
    end;

    local procedure AssertKey(TableNo: Integer; KeyNo: Integer; ExpectedKey: Text; ExpectedSumIndexFields: Text)
    var
        KeyRow: Record "Key";
    begin
        KeyRow.Get(TableNo, KeyNo);
        Assert.AreEqual(ExpectedKey, KeyRow."Key", StrSubstNo('Key of key %1', KeyNo));
        Assert.AreEqual(ExpectedSumIndexFields, KeyRow.SumIndexFields, StrSubstNo('SumIndexFields of key %1', KeyNo));
    end;
}
