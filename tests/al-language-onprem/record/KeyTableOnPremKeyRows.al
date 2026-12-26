// Pins the rows of the Key virtual table and the keys a RecordRef counts for tables of TableType ExternalSQL, Exchange and
// MicrosoftGraph (AL Runner issues 11181 and 8583): names with a comma or a double quote, SQLIndex, MaintainSQLIndex, the
// Clustered value of the primary key, a Removed key and no key on the SystemId.
// Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/properties/devenv-tabletype-property
// local object: the tests read the keys of the tables declared here.

table 98656 "LT Key OnPrem Rows ExternalSql"
{
    DataClassification = SystemMetadata;
    TableType = ExternalSQL;

    fields
    {
        field(1; PK; Integer) { }
        field(2; Amt; Decimal) { }
        field(3; "B,C"; Integer) { }
        field(4; "Say ""Hi"""; Decimal) { }
        field(5; "Q""x,y"; Decimal) { }
    }

    keys
    {
        key(PK; PK) { }
        key(K2; Amt) { ObsoleteState = Removed; }
        key(K3; "Say ""Hi""") { SumIndexFields = "say ""hi"""; SQLIndex = "SAY ""HI"""; }
        key(K4; "B,C", PK) { SumIndexFields = "q""X,y", AMT; SQLIndex = "b,c", pk; Clustered = true; }
        key(K5; Amt, PK) { MaintainSQLIndex = false; SQLIndex = Amt; }
    }
}

table 98657 "LT Key OnPrem Rows Exchange"
{
    DataClassification = SystemMetadata;
    TableType = Exchange;

    fields
    {
        field(1; PK; Integer) { }
        field(2; Amt; Decimal) { }
        field(3; "B,C"; Integer) { }
        field(4; "Say ""Hi"""; Decimal) { }
        field(5; "Q""x,y"; Decimal) { }
    }

    keys
    {
        key(PK; PK) { }
        key(K2; Amt) { ObsoleteState = Removed; }
        key(K3; "Say ""Hi""") { SumIndexFields = "say ""hi"""; SQLIndex = "SAY ""HI"""; }
        key(K4; "B,C", PK) { SumIndexFields = "q""X,y", AMT; SQLIndex = "b,c", pk; Clustered = true; }
        key(K5; Amt, PK) { MaintainSQLIndex = false; SQLIndex = Amt; }
    }
}

table 98658 "LT Key OnPrem Rows Graph"
{
    DataClassification = SystemMetadata;
    TableType = MicrosoftGraph;

    fields
    {
        field(1; PK; Integer) { }
        field(2; Amt; Decimal) { }
        field(3; "B,C"; Integer) { }
        field(4; "Say ""Hi"""; Decimal) { }
        field(5; "Q""x,y"; Decimal) { }
    }

    keys
    {
        key(PK; PK) { }
        key(K2; Amt) { ObsoleteState = Removed; }
        key(K3; "Say ""Hi""") { SumIndexFields = "say ""hi"""; SQLIndex = "SAY ""HI"""; }
        key(K4; "B,C", PK) { SumIndexFields = "q""X,y", AMT; SQLIndex = "b,c", pk; Clustered = true; }
        key(K5; Amt, PK) { MaintainSQLIndex = false; SQLIndex = Amt; }
    }
}

codeunit 98656 "LT Key OnPrem Rows"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure ExternalSql_RowCount()
    var
        KeyRow: Record "Key";
    begin
        KeyRow.SetRange(TableNo, Database::"LT Key OnPrem Rows ExternalSql");
        Assert.AreEqual(5, KeyRow.Count(), 'one row per declared key, the Removed one included');
    end;

    [Test]
    procedure ExternalSql_PrimaryRow()
    begin
        AssertRow(Database::"LT Key OnPrem Rows ExternalSql", 1, 'PK', '', '', true, false);
    end;

    [Test]
    procedure ExternalSql_RemovedRow()
    var
        KeyRow: Record "Key";
    begin
        KeyRow.Get(Database::"LT Key OnPrem Rows ExternalSql", 2);
        Assert.AreEqual('Amt', KeyRow."Key", 'Key');
        Assert.AreEqual(KeyRow.ObsoleteState::Removed, KeyRow.ObsoleteState, 'ObsoleteState');
    end;

    [Test]
    procedure ExternalSql_QuotedRow()
    begin
        AssertRow(Database::"LT Key OnPrem Rows ExternalSql", 3, 'Say "Hi"', 'Say "Hi"', 'Say "Hi"', true, false);
    end;

    [Test]
    procedure ExternalSql_QuotedCommaRow()
    begin
        AssertRow(Database::"LT Key OnPrem Rows ExternalSql", 4, '"B,C",PK', '"Q"x,y",Amt', '"B,C",PK', true, true);
    end;

    [Test]
    procedure ExternalSql_NotMaintainedRow()
    begin
        AssertRow(Database::"LT Key OnPrem Rows ExternalSql", 5, 'Amt,PK', '', '', false, false);
    end;

    [Test]
    procedure ExternalSql_Ref_NoSystemIdKey()
    var
        TempRec: Record "LT Key OnPrem Rows ExternalSql" temporary;
        Ref: RecordRef;
    begin
        Ref.GetTable(TempRec);
        Assert.AreEqual(4, Ref.KeyCount(), 'KeyCount');
        Assert.AreEqual('Say "Hi"', Ref.KeyIndex(2).FieldIndex(1).Name(), 'KeyIndex(2)');
        asserterror Ref.CurrentKeyIndex(5);
        Assert.ExpectedError('Index was outside the bounds of the array.');
    end;

    [Test]
    procedure Exchange_RowCount()
    var
        KeyRow: Record "Key";
    begin
        KeyRow.SetRange(TableNo, Database::"LT Key OnPrem Rows Exchange");
        Assert.AreEqual(5, KeyRow.Count(), 'one row per declared key, the Removed one included');
    end;

    [Test]
    procedure Exchange_PrimaryRow()
    begin
        AssertRow(Database::"LT Key OnPrem Rows Exchange", 1, 'PK', '', '', true, false);
    end;

    [Test]
    procedure Exchange_RemovedRow()
    var
        KeyRow: Record "Key";
    begin
        KeyRow.Get(Database::"LT Key OnPrem Rows Exchange", 2);
        Assert.AreEqual('Amt', KeyRow."Key", 'Key');
        Assert.AreEqual(KeyRow.ObsoleteState::Removed, KeyRow.ObsoleteState, 'ObsoleteState');
    end;

    [Test]
    procedure Exchange_QuotedRow()
    begin
        AssertRow(Database::"LT Key OnPrem Rows Exchange", 3, 'Say "Hi"', 'Say "Hi"', 'Say "Hi"', true, false);
    end;

    [Test]
    procedure Exchange_QuotedCommaRow()
    begin
        AssertRow(Database::"LT Key OnPrem Rows Exchange", 4, '"B,C",PK', '"Q"x,y",Amt', '"B,C",PK', true, true);
    end;

    [Test]
    procedure Exchange_NotMaintainedRow()
    begin
        AssertRow(Database::"LT Key OnPrem Rows Exchange", 5, 'Amt,PK', '', '', false, false);
    end;

    [Test]
    procedure Exchange_Ref_NoSystemIdKey()
    var
        TempRec: Record "LT Key OnPrem Rows Exchange" temporary;
        Ref: RecordRef;
    begin
        Ref.GetTable(TempRec);
        Assert.AreEqual(4, Ref.KeyCount(), 'KeyCount');
        Assert.AreEqual('Say "Hi"', Ref.KeyIndex(2).FieldIndex(1).Name(), 'KeyIndex(2)');
        asserterror Ref.CurrentKeyIndex(5);
        Assert.ExpectedError('Index was outside the bounds of the array.');
    end;

    [Test]
    procedure Graph_RowCount()
    var
        KeyRow: Record "Key";
    begin
        KeyRow.SetRange(TableNo, Database::"LT Key OnPrem Rows Graph");
        Assert.AreEqual(5, KeyRow.Count(), 'one row per declared key, the Removed one included');
    end;

    [Test]
    procedure Graph_PrimaryRow()
    begin
        AssertRow(Database::"LT Key OnPrem Rows Graph", 1, 'PK', '', '', true, false);
    end;

    [Test]
    procedure Graph_RemovedRow()
    var
        KeyRow: Record "Key";
    begin
        KeyRow.Get(Database::"LT Key OnPrem Rows Graph", 2);
        Assert.AreEqual('Amt', KeyRow."Key", 'Key');
        Assert.AreEqual(KeyRow.ObsoleteState::Removed, KeyRow.ObsoleteState, 'ObsoleteState');
    end;

    [Test]
    procedure Graph_QuotedRow()
    begin
        AssertRow(Database::"LT Key OnPrem Rows Graph", 3, 'Say "Hi"', 'Say "Hi"', 'Say "Hi"', true, false);
    end;

    [Test]
    procedure Graph_QuotedCommaRow()
    begin
        AssertRow(Database::"LT Key OnPrem Rows Graph", 4, '"B,C",PK', '"Q"x,y",Amt', '"B,C",PK', true, true);
    end;

    [Test]
    procedure Graph_NotMaintainedRow()
    begin
        AssertRow(Database::"LT Key OnPrem Rows Graph", 5, 'Amt,PK', '', '', false, false);
    end;

    [Test]
    procedure Graph_Ref_NoSystemIdKey()
    var
        TempRec: Record "LT Key OnPrem Rows Graph" temporary;
        Ref: RecordRef;
    begin
        Ref.GetTable(TempRec);
        Assert.AreEqual(4, Ref.KeyCount(), 'KeyCount');
        Assert.AreEqual('Say "Hi"', Ref.KeyIndex(2).FieldIndex(1).Name(), 'KeyIndex(2)');
        asserterror Ref.CurrentKeyIndex(5);
        Assert.ExpectedError('Index was outside the bounds of the array.');
    end;

    local procedure AssertRow(TableNo: Integer; KeyNo: Integer; ExpectedKey: Text; ExpectedSum: Text; ExpectedSqlIndex: Text; ExpectedMaintained: Boolean; ExpectedClustered: Boolean)
    var
        KeyRow: Record "Key";
    begin
        KeyRow.Get(TableNo, KeyNo);
        Assert.AreEqual(ExpectedKey, KeyRow."Key", 'Key');
        Assert.AreEqual(ExpectedSum, KeyRow.SumIndexFields, 'SumIndexFields');
        Assert.AreEqual(ExpectedSqlIndex, KeyRow.SQLIndex, 'SQLIndex');
        Assert.AreEqual(ExpectedMaintained, KeyRow.MaintainSQLIndex, 'MaintainSQLIndex');
        Assert.AreEqual(ExpectedClustered, KeyRow.Clustered, 'Clustered');
    end;
}
