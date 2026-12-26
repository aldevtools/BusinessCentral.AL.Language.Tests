// Pins the columns of the Key virtual table that come from the key's own properties: SQLIndex, Enabled, MaintainSQLIndex,
// MaintainSIFTIndex, Clustered and ObsoleteState (AL Runner issues 11181 and 8583). Every table below declares its own keys,
// because the keys are what is under test.
// The tests also read the "Key" and SumIndexFields columns, the rows each table type has, KeyRef.Active(), KeyCount,
// and SetView, SetCurrentKey, CurrentKeyIndex and KeyIndex on a temporary-type table.
// Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-table-keys
// local object: the test enumerates the table's keys.

table 83300 "LT Key Prop A"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; A; Code[10]) { }
        field(3; B; Code[10]) { }
        field(4; Amt; Decimal) { }
    }

    keys
    {
        key(PK; "Entry No.") { }
        key(K2; A, B) { }
        key(K3; B) { Enabled = false; }
        key(K4; A) { Clustered = false; }
        key(K5; B, A) { SQLIndex = A, B; }
        key(K6; A, Amt) { MaintainSQLIndex = false; }
        key(K7; B, Amt) { MaintainSQLIndex = true; }
        key(K8; Amt) { SumIndexFields = Amt; }
        key(K9; Amt, A) { SumIndexFields = Amt; MaintainSIFTIndex = false; }
        key(K10; Amt, B) { Enabled = false; MaintainSQLIndex = true; }
        key(K11; B, "Entry No.") { Unique = true; }
        key(K12; A, "Entry No.") { ObsoleteState = Pending; ObsoleteReason = 'x'; }
        key(K13; Amt, "Entry No.") { Enabled = false; SQLIndex = "Entry No."; MaintainSQLIndex = false; }
        key(K14; B, A, Amt) { SQLIndex = Amt, B; }
        key(K15; A, B, Amt) { Enabled = false; SumIndexFields = Amt; }
        key(K16; A, B, "Entry No.") { Enabled = false; Clustered = false; Unique = true; }
        key(K17; B, "Entry No.", A) { SumIndexFields = Amt; MaintainSQLIndex = false; }
    }
}

table 83301 "LT Key Prop T"
{
    DataClassification = CustomerContent;
    TableType = Temporary;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; A; Code[10]) { }
        field(3; B; Code[10]) { }
        field(4; Amt; Decimal) { }
    }

    keys
    {
        key(PK; "Entry No.") { }
        key(K2; A, B) { }
        key(K3; B) { Enabled = false; }
        key(K4; A) { Clustered = false; }
        key(K5; B, A) { SQLIndex = A, B; }
        key(K6; A, Amt) { MaintainSQLIndex = false; }
        key(K7; B, Amt) { MaintainSQLIndex = true; }
        key(K8; Amt) { SumIndexFields = Amt; }
        key(K9; Amt, A) { SumIndexFields = Amt; MaintainSIFTIndex = false; }
        key(K10; Amt, B) { Enabled = false; MaintainSQLIndex = true; }
        key(K11; B, "Entry No.") { Unique = true; }
        key(K12; A, "Entry No.") { ObsoleteState = Pending; ObsoleteReason = 'x'; }
        key(K13; Amt, "Entry No.") { Enabled = false; SQLIndex = "Entry No."; MaintainSQLIndex = false; }
        key(K14; B, A, Amt) { SQLIndex = Amt, B; }
        key(K15; A, B, Amt) { Enabled = false; SumIndexFields = Amt; }
        key(K16; A, B, "Entry No.") { Enabled = false; Clustered = false; Unique = true; }
        key(K17; B, "Entry No.", A) { SumIndexFields = Amt; MaintainSQLIndex = false; }
    }
}

table 83302 "LT Key Prop B"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; A; Code[10]) { }
        field(3; B; Code[10]) { }
        field(4; Amt; Decimal) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = false; }
        key(K2; A) { Clustered = true; }
        key(K3; B) { Enabled = false; }
    }
}

table 83303 "LT Key Prop C"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; A; Code[10]) { }
        field(3; B; Code[10]) { }
        field(4; Amt; Decimal) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(K2; A) { Clustered = false; }
    }
}

table 83304 "LT Key Prop D"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; A; Code[10]) { }
        field(3; B; Code[10]) { }
        field(4; Amt; Decimal) { }
    }

    keys
    {
        key(PK; "Entry No.") { }
        key(K2; A) { Clustered = true; }
    }
}

table 83305 "LT Key Prop E"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; A; Code[10]) { }
        field(3; B; Code[10]) { }
        field(4; Amt; Decimal) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = false; }
        key(K2; A) { }
    }
}

table 83306 "LT Key Prop F"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; A; Code[10]) { }
        field(3; B; Code[10]) { }
        field(4; Amt; Decimal) { }
    }

    keys
    {
        key(PK; "Entry No.", A) { SQLIndex = A, "Entry No."; }
        key(K2; B) { }
    }
}

table 83307 "LT Key Prop H"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; A; Code[10]) { }
        field(3; B; Code[10]) { }
        field(4; Amt; Decimal) { }
    }

    keys
    {
        key(PK; "Entry No.") { }
        key(H2; A, B) { Enabled = false; SQLIndex = B, A; }
        key(H3; B, A) { SQLIndex = A; MaintainSQLIndex = false; }
        key(H4; A) { Enabled = false; Clustered = true; }
        key(H5; B) { SQLIndex = B; MaintainSQLIndex = true; }
        key(H6; Amt) { Enabled = true; }
    }
}

table 83308 "LT Key Prop I"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; A; Code[10]) { }
        field(3; B; Code[10]) { }
        field(4; Amt; Decimal) { }
    }
}

table 83309 "LT Key Prop J"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; A; Code[10]) { }
        field(3; B; Code[10]) { }
        field(4; Amt; Decimal) { }
    }

    keys
    {
        key(PK; "Entry No.") { }
        key(J2; A) { ObsoleteState = Removed; ObsoleteReason = 'r'; }
        key(J3; B) { ObsoleteState = Removed; ObsoleteReason = 'r'; MaintainSQLIndex = false; SQLIndex = B; }
        key(J4; Amt) { ObsoleteState = Removed; ObsoleteReason = 'r'; Enabled = false; }
        key(J5; A, B) { ObsoleteState = Removed; ObsoleteReason = 'r'; Clustered = true; }
        key(J6; B, A) { ObsoleteState = Removed; ObsoleteReason = 'r'; SQLIndex = A, B; SumIndexFields = Amt; }
        key(J7; A, Amt) { }
    }
}

table 83310 "LT Key Prop U"
{
    DataClassification = CustomerContent;
    TableType = Temporary;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; A; Code[10]) { }
        field(3; B; Code[10]) { }
        field(4; Amt; Decimal) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = false; }
        key(K2; A) { Clustered = true; }
    }
}

table 83312 "LT Key Prop K"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; A; Code[10]) { }
        field(3; B; Code[10]) { }
        field(4; Amt; Decimal) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = false; }
        key(K2; A) { Enabled = false; Clustered = true; }
    }
}

table 83311 "LT Key Prop V"
{
    DataClassification = CustomerContent;
    TableType = Temporary;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; A; Code[10]) { }
        field(3; B; Code[10]) { }
        field(4; Amt; Decimal) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(K2; A) { }
    }
}

tableextension 83300 "LT Key Prop D Ext" extends "LT Key Prop D"
{
    keys
    {
        key(X1; B) { }
        key(X2; Amt) { Enabled = false; }
        key(X3; A, B) { MaintainSQLIndex = false; }
        key(X4; B, A) { SQLIndex = A, B; }
    }
}

table 83313 "LT Key Prop S"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Code[10]) { }
        field(3; City; Code[10]) { }
        field(4; "Amount, LCY"; Decimal) { }
        field(5; "Say ""Hi"""; Decimal) { }
        field(6; "Plain Amt"; Decimal) { }
    }

    keys
    {
        key(PK; "Entry No.") {  }
        key(K2; Name, City) { SQLIndex = city, NAME; }
        key(K3; City) { SumIndexFields = "amount, lcy", "PLAIN AMT"; }
        key(K4; "Amount, LCY", City) { SQLIndex = city, "Amount, LCY"; }
        key(K5; "Say ""Hi""", Name) { SQLIndex = "say ""hi""", name; }
        key(K6; CITY, name, "plain amt") {  }
        key(K7; Name) { SumIndexFields = "Say ""Hi""", "Amount, LCY"; }
        key(K8; City, "Entry No.") { SQLIndex = "ENTRY NO.", city; MaintainSQLIndex = false; }
        key(K9; Name, "Entry No.") { SQLIndex = "entry no.", NAME; Enabled = false; }
        key(K10; City, "Plain Amt") { ObsoleteState = Removed; ObsoleteReason = 'r'; SQLIndex = "PLAIN AMT", CITY; SumIndexFields = "plain amt"; }
        key(K11; "AMOUNT, LCY") {  }
    }
}

table 83314 "LT Key Prop CRM"
{
    ExternalName = 'account';
    TableType = CRM;
    DataClassification = CustomerContent;

    fields
    {
        field(1; accountid; Guid) { ExternalName = 'accountid'; ExternalType = 'Uniqueidentifier'; ExternalAccess = Insert; }
        field(2; name; Text[160]) { ExternalName = 'name'; ExternalType = 'String'; }
        field(3; city; Text[80]) { ExternalName = 'city'; ExternalType = 'String'; }
    }

    keys
    {
        key(PK; accountid) { Clustered = true; }
        key(K2; name) { SQLIndex = name; }
        key(K3; city) { MaintainSQLIndex = false; SQLIndex = city; }
    }
}

table 83315 "LT Key Prop CRMB"
{
    ExternalName = 'account';
    TableType = CRM;
    DataClassification = CustomerContent;

    fields
    {
        field(1; accountid; Guid) { ExternalName = 'accountid'; ExternalType = 'Uniqueidentifier'; ExternalAccess = Insert; }
        field(2; name; Text[160]) { ExternalName = 'name'; ExternalType = 'String'; }
        field(3; city; Text[80]) { ExternalName = 'city'; ExternalType = 'String'; }
    }

    keys
    {
        key(PK; accountid) {  }
        key(K2; name) { Clustered = true; }
    }
}

table 83316 "LT Key Prop CDS"
{
    ExternalName = 'account';
    TableType = CDS;
    DataClassification = CustomerContent;

    fields
    {
        field(1; accountid; Guid) { ExternalName = 'accountid'; ExternalType = 'Uniqueidentifier'; ExternalAccess = Insert; }
        field(2; name; Text[160]) { ExternalName = 'name'; ExternalType = 'String'; }
        field(3; city; Text[80]) { ExternalName = 'city'; ExternalType = 'String'; }
    }

    keys
    {
        key(PK; accountid) { Clustered = true; }
        key(K2; name) { SQLIndex = name; }
        key(K3; city) { MaintainSQLIndex = false; SQLIndex = city; }
    }
}

codeunit 83300 "LT Key Property Rows"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    // Key|SumIndexFields|SQLIndex|Enabled|MaintainSQLIndex|MaintainSIFTIndex|Clustered|ObsoleteState
    local procedure Row(TableNo: Integer; KeyNo: Integer): Text
    var
        KeyRow: Record "Key";
    begin
        KeyRow.Get(TableNo, KeyNo);
        exit(StrSubstNo('%1|%2|%3|%4|%5|%6|%7|%8',
            KeyRow."Key", KeyRow.SumIndexFields, KeyRow.SQLIndex, Format(KeyRow.Enabled, 0, 9),
            Format(KeyRow.MaintainSQLIndex, 0, 9), Format(KeyRow.MaintainSIFTIndex, 0, 9),
            Format(KeyRow.Clustered, 0, 9), Format(KeyRow.ObsoleteState, 0, 9)));
    end;

    local procedure RowCount(TableNo: Integer): Integer
    var
        KeyRow: Record "Key";
    begin
        KeyRow.SetRange(TableNo, TableNo);
        exit(KeyRow.Count());
    end;

    [Test]
    procedure Ordinary_RowCount()
    begin
        Assert.AreEqual(18, RowCount(Database::"LT Key Prop A"), 'rows of the Key table');
    end;

    [Test]
    procedure Ordinary_Row01()
    begin
        Assert.AreEqual('Entry No.|||true|true|false|true|0', Row(Database::"LT Key Prop A", 1), 'key 1');
    end;

    [Test]
    procedure Ordinary_Row02()
    begin
        Assert.AreEqual('A,B|||true|true|false|false|0', Row(Database::"LT Key Prop A", 2), 'key 2');
    end;

    [Test]
    procedure Ordinary_Row03()
    begin
        Assert.AreEqual('B|||false|false|false|false|0', Row(Database::"LT Key Prop A", 3), 'key 3');
    end;

    [Test]
    procedure Ordinary_Row04()
    begin
        Assert.AreEqual('A|||true|true|false|false|0', Row(Database::"LT Key Prop A", 4), 'key 4');
    end;

    [Test]
    procedure Ordinary_Row05()
    begin
        Assert.AreEqual('B,A||A,B|true|true|false|false|0', Row(Database::"LT Key Prop A", 5), 'key 5');
    end;

    [Test]
    procedure Ordinary_Row06()
    begin
        Assert.AreEqual('A,Amt|||true|false|false|false|0', Row(Database::"LT Key Prop A", 6), 'key 6');
    end;

    [Test]
    procedure Ordinary_Row07()
    begin
        Assert.AreEqual('B,Amt|||true|true|false|false|0', Row(Database::"LT Key Prop A", 7), 'key 7');
    end;

    [Test]
    procedure Ordinary_Row08()
    begin
        Assert.AreEqual('Amt|Amt||true|true|true|false|0', Row(Database::"LT Key Prop A", 8), 'key 8');
    end;

    [Test]
    procedure Ordinary_Row09()
    begin
        Assert.AreEqual('Amt,A|Amt||true|true|false|false|0', Row(Database::"LT Key Prop A", 9), 'key 9');
    end;

    [Test]
    procedure Ordinary_Row10()
    begin
        Assert.AreEqual('Amt,B|||false|false|false|false|0', Row(Database::"LT Key Prop A", 10), 'key 10');
    end;

    [Test]
    procedure Ordinary_Row11()
    begin
        Assert.AreEqual('B,Entry No.|||true|true|false|false|0', Row(Database::"LT Key Prop A", 11), 'key 11');
    end;

    [Test]
    procedure Ordinary_Row12()
    begin
        Assert.AreEqual('A,Entry No.|||true|true|false|false|1', Row(Database::"LT Key Prop A", 12), 'key 12');
    end;

    [Test]
    procedure Ordinary_Row13()
    begin
        Assert.AreEqual('Amt,Entry No.|||false|false|false|false|0', Row(Database::"LT Key Prop A", 13), 'key 13');
    end;

    [Test]
    procedure Ordinary_Row14()
    begin
        Assert.AreEqual('B,A,Amt||Amt,B|true|true|false|false|0', Row(Database::"LT Key Prop A", 14), 'key 14');
    end;

    [Test]
    procedure Ordinary_Row15()
    begin
        Assert.AreEqual('A,B,Amt|Amt||false|false|false|false|0', Row(Database::"LT Key Prop A", 15), 'key 15');
    end;

    [Test]
    procedure Ordinary_Row16()
    begin
        Assert.AreEqual('A,B,Entry No.|||false|false|false|false|0', Row(Database::"LT Key Prop A", 16), 'key 16');
    end;

    [Test]
    procedure Ordinary_Row17()
    begin
        Assert.AreEqual('B,Entry No.,A|Amt||true|false|true|false|0', Row(Database::"LT Key Prop A", 17), 'key 17');
    end;

    [Test]
    procedure Ordinary_Row18()
    begin
        Assert.AreEqual('$systemId||$systemId|true|true|false|false|0', Row(Database::"LT Key Prop A", 18), 'key 18');
    end;

    [Test]
    procedure Temporarytype_RowCount()
    begin
        Assert.AreEqual(17, RowCount(Database::"LT Key Prop T"), 'rows of the Key table');
    end;

    [Test]
    procedure Temporarytype_Row01()
    begin
        Assert.AreEqual('Entry No.|||true|true|false|true|0', Row(Database::"LT Key Prop T", 1), 'key 1');
    end;

    [Test]
    procedure Temporarytype_Row02()
    begin
        Assert.AreEqual('A,B|||true|true|false|false|0', Row(Database::"LT Key Prop T", 2), 'key 2');
    end;

    [Test]
    procedure Temporarytype_Row03()
    begin
        Assert.AreEqual('B|||false|false|false|false|0', Row(Database::"LT Key Prop T", 3), 'key 3');
    end;

    [Test]
    procedure Temporarytype_Row04()
    begin
        Assert.AreEqual('A|||true|true|false|false|0', Row(Database::"LT Key Prop T", 4), 'key 4');
    end;

    [Test]
    procedure Temporarytype_Row05()
    begin
        Assert.AreEqual('B,A||A,B|true|true|false|false|0', Row(Database::"LT Key Prop T", 5), 'key 5');
    end;

    [Test]
    procedure Temporarytype_Row06()
    begin
        Assert.AreEqual('A,Amt|||true|false|false|false|0', Row(Database::"LT Key Prop T", 6), 'key 6');
    end;

    [Test]
    procedure Temporarytype_Row07()
    begin
        Assert.AreEqual('B,Amt|||true|true|false|false|0', Row(Database::"LT Key Prop T", 7), 'key 7');
    end;

    [Test]
    procedure Temporarytype_Row08()
    begin
        Assert.AreEqual('Amt|Amt||true|true|true|false|0', Row(Database::"LT Key Prop T", 8), 'key 8');
    end;

    [Test]
    procedure Temporarytype_Row09()
    begin
        Assert.AreEqual('Amt,A|Amt||true|true|false|false|0', Row(Database::"LT Key Prop T", 9), 'key 9');
    end;

    [Test]
    procedure Temporarytype_Row10()
    begin
        Assert.AreEqual('Amt,B|||false|false|false|false|0', Row(Database::"LT Key Prop T", 10), 'key 10');
    end;

    [Test]
    procedure Temporarytype_Row11()
    begin
        Assert.AreEqual('B,Entry No.|||true|true|false|false|0', Row(Database::"LT Key Prop T", 11), 'key 11');
    end;

    [Test]
    procedure Temporarytype_Row12()
    begin
        Assert.AreEqual('A,Entry No.|||true|true|false|false|1', Row(Database::"LT Key Prop T", 12), 'key 12');
    end;

    [Test]
    procedure Temporarytype_Row13()
    begin
        Assert.AreEqual('Amt,Entry No.|||false|false|false|false|0', Row(Database::"LT Key Prop T", 13), 'key 13');
    end;

    [Test]
    procedure Temporarytype_Row14()
    begin
        Assert.AreEqual('B,A,Amt||Amt,B|true|true|false|false|0', Row(Database::"LT Key Prop T", 14), 'key 14');
    end;

    [Test]
    procedure Temporarytype_Row15()
    begin
        Assert.AreEqual('A,B,Amt|Amt||false|false|false|false|0', Row(Database::"LT Key Prop T", 15), 'key 15');
    end;

    [Test]
    procedure Temporarytype_Row16()
    begin
        Assert.AreEqual('A,B,Entry No.|||false|false|false|false|0', Row(Database::"LT Key Prop T", 16), 'key 16');
    end;

    [Test]
    procedure Temporarytype_Row17()
    begin
        Assert.AreEqual('B,Entry No.,A|Amt||true|false|true|false|0', Row(Database::"LT Key Prop T", 17), 'key 17');
    end;

    [Test]
    procedure PkFalseSecondTrue_RowCount()
    begin
        Assert.AreEqual(4, RowCount(Database::"LT Key Prop B"), 'rows of the Key table');
    end;

    [Test]
    procedure PkFalseSecondTrue_Row01()
    begin
        Assert.AreEqual('Entry No.|||true|true|false|false|0', Row(Database::"LT Key Prop B", 1), 'key 1');
    end;

    [Test]
    procedure PkFalseSecondTrue_Row02()
    begin
        Assert.AreEqual('A|||true|true|false|true|0', Row(Database::"LT Key Prop B", 2), 'key 2');
    end;

    [Test]
    procedure PkFalseSecondTrue_Row03()
    begin
        Assert.AreEqual('B|||false|false|false|false|0', Row(Database::"LT Key Prop B", 3), 'key 3');
    end;

    [Test]
    procedure PkFalseSecondTrue_Row04()
    begin
        Assert.AreEqual('$systemId||$systemId|true|true|false|false|0', Row(Database::"LT Key Prop B", 4), 'key 4');
    end;

    [Test]
    procedure PkTrue_RowCount()
    begin
        Assert.AreEqual(3, RowCount(Database::"LT Key Prop C"), 'rows of the Key table');
    end;

    [Test]
    procedure PkTrue_Row01()
    begin
        Assert.AreEqual('Entry No.|||true|true|false|true|0', Row(Database::"LT Key Prop C", 1), 'key 1');
    end;

    [Test]
    procedure PkTrue_Row02()
    begin
        Assert.AreEqual('A|||true|true|false|false|0', Row(Database::"LT Key Prop C", 2), 'key 2');
    end;

    [Test]
    procedure PkTrue_Row03()
    begin
        Assert.AreEqual('$systemId||$systemId|true|true|false|false|0', Row(Database::"LT Key Prop C", 3), 'key 3');
    end;

    [Test]
    procedure SecondTrueWithExtension_RowCount()
    begin
        Assert.AreEqual(7, RowCount(Database::"LT Key Prop D"), 'rows of the Key table');
    end;

    [Test]
    procedure SecondTrueWithExtension_Row01()
    begin
        Assert.AreEqual('Entry No.|||true|true|false|false|0', Row(Database::"LT Key Prop D", 1), 'key 1');
    end;

    [Test]
    procedure SecondTrueWithExtension_Row02()
    begin
        Assert.AreEqual('A|||true|true|false|true|0', Row(Database::"LT Key Prop D", 2), 'key 2');
    end;

    [Test]
    procedure SecondTrueWithExtension_Row03()
    begin
        Assert.AreEqual('B|||true|true|false|false|0', Row(Database::"LT Key Prop D", 3), 'key 3');
    end;

    [Test]
    procedure SecondTrueWithExtension_Row04()
    begin
        Assert.AreEqual('Amt|||false|false|false|false|0', Row(Database::"LT Key Prop D", 4), 'key 4');
    end;

    [Test]
    procedure SecondTrueWithExtension_Row05()
    begin
        Assert.AreEqual('A,B|||true|false|false|false|0', Row(Database::"LT Key Prop D", 5), 'key 5');
    end;

    [Test]
    procedure SecondTrueWithExtension_Row06()
    begin
        Assert.AreEqual('B,A||A,B|true|true|false|false|0', Row(Database::"LT Key Prop D", 6), 'key 6');
    end;

    [Test]
    procedure SecondTrueWithExtension_Row07()
    begin
        Assert.AreEqual('$systemId||$systemId|true|true|false|false|0', Row(Database::"LT Key Prop D", 7), 'key 7');
    end;

    [Test]
    procedure PkFalseNoOther_RowCount()
    begin
        Assert.AreEqual(3, RowCount(Database::"LT Key Prop E"), 'rows of the Key table');
    end;

    [Test]
    procedure PkFalseNoOther_Row01()
    begin
        Assert.AreEqual('Entry No.|||true|true|false|true|0', Row(Database::"LT Key Prop E", 1), 'key 1');
    end;

    [Test]
    procedure PkFalseNoOther_Row02()
    begin
        Assert.AreEqual('A|||true|true|false|false|0', Row(Database::"LT Key Prop E", 2), 'key 2');
    end;

    [Test]
    procedure PkFalseNoOther_Row03()
    begin
        Assert.AreEqual('$systemId||$systemId|true|true|false|false|0', Row(Database::"LT Key Prop E", 3), 'key 3');
    end;

    [Test]
    procedure PkSqlIndex_RowCount()
    begin
        Assert.AreEqual(3, RowCount(Database::"LT Key Prop F"), 'rows of the Key table');
    end;

    [Test]
    procedure PkSqlIndex_Row01()
    begin
        Assert.AreEqual('Entry No.,A||A,Entry No.|true|true|false|true|0', Row(Database::"LT Key Prop F", 1), 'key 1');
    end;

    [Test]
    procedure PkSqlIndex_Row02()
    begin
        Assert.AreEqual('B|||true|true|false|false|0', Row(Database::"LT Key Prop F", 2), 'key 2');
    end;

    [Test]
    procedure PkSqlIndex_Row03()
    begin
        Assert.AreEqual('$systemId||$systemId|true|true|false|false|0', Row(Database::"LT Key Prop F", 3), 'key 3');
    end;

    [Test]
    procedure DisabledAndSqlIndex_RowCount()
    begin
        Assert.AreEqual(7, RowCount(Database::"LT Key Prop H"), 'rows of the Key table');
    end;

    [Test]
    procedure DisabledAndSqlIndex_Row01()
    begin
        Assert.AreEqual('Entry No.|||true|true|false|false|0', Row(Database::"LT Key Prop H", 1), 'key 1');
    end;

    [Test]
    procedure DisabledAndSqlIndex_Row02()
    begin
        Assert.AreEqual('A,B||B,A|false|false|false|false|0', Row(Database::"LT Key Prop H", 2), 'key 2');
    end;

    [Test]
    procedure DisabledAndSqlIndex_Row03()
    begin
        Assert.AreEqual('B,A|||true|false|false|false|0', Row(Database::"LT Key Prop H", 3), 'key 3');
    end;

    [Test]
    procedure DisabledAndSqlIndex_Row04()
    begin
        Assert.AreEqual('A|||false|false|false|true|0', Row(Database::"LT Key Prop H", 4), 'key 4');
    end;

    [Test]
    procedure DisabledAndSqlIndex_Row05()
    begin
        Assert.AreEqual('B||B|true|true|false|false|0', Row(Database::"LT Key Prop H", 5), 'key 5');
    end;

    [Test]
    procedure DisabledAndSqlIndex_Row06()
    begin
        Assert.AreEqual('Amt|||true|true|false|false|0', Row(Database::"LT Key Prop H", 6), 'key 6');
    end;

    [Test]
    procedure DisabledAndSqlIndex_Row07()
    begin
        Assert.AreEqual('$systemId||$systemId|true|true|false|false|0', Row(Database::"LT Key Prop H", 7), 'key 7');
    end;

    [Test]
    procedure NoKeys_RowCount()
    begin
        Assert.AreEqual(2, RowCount(Database::"LT Key Prop I"), 'rows of the Key table');
    end;

    [Test]
    procedure NoKeys_Row01()
    begin
        Assert.AreEqual('Entry No.|||true|true|false|true|0', Row(Database::"LT Key Prop I", 1), 'key 1');
    end;

    [Test]
    procedure NoKeys_Row02()
    begin
        Assert.AreEqual('$systemId||$systemId|true|true|false|false|0', Row(Database::"LT Key Prop I", 2), 'key 2');
    end;

    [Test]
    procedure RemovedKeys_RowCount()
    begin
        Assert.AreEqual(8, RowCount(Database::"LT Key Prop J"), 'rows of the Key table');
    end;

    [Test]
    procedure RemovedKeys_Row01()
    begin
        Assert.AreEqual('Entry No.|||true|true|false|false|0', Row(Database::"LT Key Prop J", 1), 'key 1');
    end;

    [Test]
    procedure RemovedKeys_Row02()
    begin
        Assert.AreEqual('A|||true|true|false|false|2', Row(Database::"LT Key Prop J", 2), 'key 2');
    end;

    [Test]
    procedure RemovedKeys_Row03()
    begin
        Assert.AreEqual('B|||true|false|false|false|2', Row(Database::"LT Key Prop J", 3), 'key 3');
    end;

    [Test]
    procedure RemovedKeys_Row04()
    begin
        Assert.AreEqual('Amt|||false|false|false|false|2', Row(Database::"LT Key Prop J", 4), 'key 4');
    end;

    [Test]
    procedure RemovedKeys_Row05()
    begin
        Assert.AreEqual('A,B|||true|true|false|true|2', Row(Database::"LT Key Prop J", 5), 'key 5');
    end;

    [Test]
    procedure RemovedKeys_Row06()
    begin
        Assert.AreEqual('B,A|Amt|A,B|true|true|true|false|2', Row(Database::"LT Key Prop J", 6), 'key 6');
    end;

    [Test]
    procedure RemovedKeys_Row07()
    begin
        Assert.AreEqual('A,Amt|||true|true|false|false|0', Row(Database::"LT Key Prop J", 7), 'key 7');
    end;

    [Test]
    procedure RemovedKeys_Row08()
    begin
        Assert.AreEqual('$systemId||$systemId|true|true|false|false|0', Row(Database::"LT Key Prop J", 8), 'key 8');
    end;

    [Test]
    procedure TempPkFalse_RowCount()
    begin
        Assert.AreEqual(2, RowCount(Database::"LT Key Prop U"), 'rows of the Key table');
    end;

    [Test]
    procedure TempPkFalse_Row01()
    begin
        Assert.AreEqual('Entry No.|||true|true|false|false|0', Row(Database::"LT Key Prop U", 1), 'key 1');
    end;

    [Test]
    procedure TempPkFalse_Row02()
    begin
        Assert.AreEqual('A|||true|true|false|true|0', Row(Database::"LT Key Prop U", 2), 'key 2');
    end;

    [Test]
    procedure DisabledClusteredSecond_RowCount()
    begin
        Assert.AreEqual(3, RowCount(Database::"LT Key Prop K"), 'rows of the Key table');
    end;

    [Test]
    procedure DisabledClusteredSecond_Row01()
    begin
        Assert.AreEqual('Entry No.|||true|true|false|false|0', Row(Database::"LT Key Prop K", 1), 'key 1');
    end;

    [Test]
    procedure DisabledClusteredSecond_Row02()
    begin
        Assert.AreEqual('A|||false|false|false|true|0', Row(Database::"LT Key Prop K", 2), 'key 2');
    end;

    [Test]
    procedure DisabledClusteredSecond_Row03()
    begin
        Assert.AreEqual('$systemId||$systemId|true|true|false|false|0', Row(Database::"LT Key Prop K", 3), 'key 3');
    end;

    [Test]
    procedure TempPkTrue_RowCount()
    begin
        Assert.AreEqual(2, RowCount(Database::"LT Key Prop V"), 'rows of the Key table');
    end;

    [Test]
    procedure TempPkTrue_Row01()
    begin
        Assert.AreEqual('Entry No.|||true|true|false|true|0', Row(Database::"LT Key Prop V", 1), 'key 1');
    end;

    [Test]
    procedure TempPkTrue_Row02()
    begin
        Assert.AreEqual('A|||true|true|false|false|0', Row(Database::"LT Key Prop V", 2), 'key 2');
    end;

    [Test]
    procedure Ref_DisabledKeysAreNotActive()
    var
        Ref: RecordRef;
        KeyRef: KeyRef;
        Actives: Text;
        i: Integer;
    begin
        Ref.Open(Database::"LT Key Prop A");
        for i := 1 to Ref.KeyCount() do begin
            KeyRef := Ref.KeyIndex(i);
            Actives += Format(KeyRef.Active(), 0, 9) + ';';
        end;
        Assert.AreEqual(
            'true;true;false;true;true;true;true;true;true;false;true;true;false;true;false;false;true;true;', Actives,
            'Active of every key in KeyIndex order');
    end;

    [Test]
    procedure Ref_DisabledKeyWithSqlIndexIsNotActive()
    var
        Ref: RecordRef;
    begin
        Ref.Open(Database::"LT Key Prop H");
        Assert.IsFalse(Ref.KeyIndex(2).Active(), 'a disabled key that declares SQLIndex');
    end;

    [Test]
    procedure Ref_DisabledClusteredKeyIsNotActive()
    var
        Ref: RecordRef;
    begin
        Ref.Open(Database::"LT Key Prop H");
        Assert.IsFalse(Ref.KeyIndex(4).Active(), 'a disabled key that declares Clustered = true');
    end;

    [Test]
    procedure Ref_DisabledKeyWithSqlIndexCannotBeSelected()
    var
        Ref: RecordRef;
    begin
        Ref.Open(Database::"LT Key Prop H");
        asserterror Ref.CurrentKeyIndex(2);
        Assert.AreEqual('DB:KeyNotFound', GetLastErrorCode(), 'code');
        Assert.AreEqual('The LT Key Prop H table does not have an active key at index 2.', GetLastErrorText(), 'text');
    end;

    [Test]
    procedure Ref_TemporaryTypeTableHasNoSystemIdKey()
    var
        Ref: RecordRef;
    begin
        Ref.Open(Database::"LT Key Prop T");
        Assert.AreEqual(17, Ref.KeyCount(), 'KeyCount of a TableType = Temporary table');
    end;

    [Test]
    procedure Ref_NormalTableHasTheSystemIdKey()
    var
        Ref: RecordRef;
    begin
        Ref.Open(Database::"LT Key Prop A");
        Assert.AreEqual(18, Ref.KeyCount(), 'KeyCount of an ordinary table with the same keys');
    end;

    [Test]
    procedure Ref_TemporaryRecordOfNormalTableKeepsTheSystemIdKey()
    var
        Ref: RecordRef;
    begin
        Ref.Open(Database::"LT Key Prop D", true);
        Assert.AreEqual(7, Ref.KeyCount(), 'KeyCount of a temporary record of a Normal table');
    end;

    [Test]
    procedure Spellings_RowCount()
    begin
        Assert.AreEqual(12, RowCount(Database::"LT Key Prop S"), 'rows of the Key table');
    end;

    [Test]
    procedure Spellings_Row01()
    begin
        Assert.AreEqual('Entry No.|||true|true|false|true|0', Row(Database::"LT Key Prop S", 1), 'key 1');
    end;

    [Test]
    procedure Spellings_Row02()
    begin
        Assert.AreEqual('Name,City||City,Name|true|true|false|false|0', Row(Database::"LT Key Prop S", 2), 'key 2');
    end;

    [Test]
    procedure Spellings_Row03()
    begin
        Assert.AreEqual('City|"Amount, LCY",Plain Amt||true|true|true|false|0', Row(Database::"LT Key Prop S", 3), 'key 3');
    end;

    [Test]
    procedure Spellings_Row04()
    begin
        Assert.AreEqual('"Amount, LCY",City||City,"Amount, LCY"|true|true|false|false|0', Row(Database::"LT Key Prop S", 4), 'key 4');
    end;

    [Test]
    procedure Spellings_Row05()
    begin
        Assert.AreEqual('Say "Hi",Name||Say "Hi",Name|true|true|false|false|0', Row(Database::"LT Key Prop S", 5), 'key 5');
    end;

    [Test]
    procedure Spellings_Row06()
    begin
        Assert.AreEqual('City,Name,Plain Amt|||true|true|false|false|0', Row(Database::"LT Key Prop S", 6), 'key 6');
    end;

    [Test]
    procedure Spellings_Row07()
    begin
        Assert.AreEqual('Name|Say "Hi","Amount, LCY"||true|true|true|false|0', Row(Database::"LT Key Prop S", 7), 'key 7');
    end;

    [Test]
    procedure Spellings_Row08()
    begin
        Assert.AreEqual('City,Entry No.|||true|false|false|false|0', Row(Database::"LT Key Prop S", 8), 'key 8');
    end;

    [Test]
    procedure Spellings_Row09()
    begin
        Assert.AreEqual('Name,Entry No.||Entry No.,Name|false|false|false|false|0', Row(Database::"LT Key Prop S", 9), 'key 9');
    end;

    [Test]
    procedure Spellings_Row10()
    begin
        Assert.AreEqual('City,Plain Amt|Plain Amt|Plain Amt,City|true|true|true|false|2', Row(Database::"LT Key Prop S", 10), 'key 10');
    end;

    [Test]
    procedure Spellings_Row11()
    begin
        Assert.AreEqual('"Amount, LCY"|||true|true|false|false|0', Row(Database::"LT Key Prop S", 11), 'key 11');
    end;

    [Test]
    procedure Spellings_Row12()
    begin
        Assert.AreEqual('$systemId||$systemId|true|true|false|false|0', Row(Database::"LT Key Prop S", 12), 'key 12');
    end;

    [Test]
    procedure CrmClusteredPk_RowCount()
    begin
        Assert.AreEqual(3, RowCount(Database::"LT Key Prop CRM"), 'rows of the Key table');
    end;

    [Test]
    procedure CrmClusteredPk_Row01()
    begin
        Assert.AreEqual('accountid|||true|true|false|true|0', Row(Database::"LT Key Prop CRM", 1), 'key 1');
    end;

    [Test]
    procedure CrmClusteredPk_Row02()
    begin
        Assert.AreEqual('name||name|true|true|false|false|0', Row(Database::"LT Key Prop CRM", 2), 'key 2');
    end;

    [Test]
    procedure CrmClusteredPk_Row03()
    begin
        Assert.AreEqual('city|||true|false|false|false|0', Row(Database::"LT Key Prop CRM", 3), 'key 3');
    end;

    [Test]
    procedure CrmClusteredSecond_RowCount()
    begin
        Assert.AreEqual(2, RowCount(Database::"LT Key Prop CRMB"), 'rows of the Key table');
    end;

    [Test]
    procedure CrmClusteredSecond_Row01()
    begin
        Assert.AreEqual('accountid|||true|true|false|false|0', Row(Database::"LT Key Prop CRMB", 1), 'key 1');
    end;

    [Test]
    procedure CrmClusteredSecond_Row02()
    begin
        Assert.AreEqual('name|||true|true|false|true|0', Row(Database::"LT Key Prop CRMB", 2), 'key 2');
    end;

    [Test]
    procedure Cds_RowCount()
    begin
        Assert.AreEqual(3, RowCount(Database::"LT Key Prop CDS"), 'rows of the Key table');
    end;

    [Test]
    procedure Cds_Row01()
    begin
        Assert.AreEqual('accountid|||true|true|false|true|0', Row(Database::"LT Key Prop CDS", 1), 'key 1');
    end;

    [Test]
    procedure Cds_Row02()
    begin
        Assert.AreEqual('name||name|true|true|false|false|0', Row(Database::"LT Key Prop CDS", 2), 'key 2');
    end;

    [Test]
    procedure Cds_Row03()
    begin
        Assert.AreEqual('city|||true|false|false|false|0', Row(Database::"LT Key Prop CDS", 3), 'key 3');
    end;

    [Test]
    procedure Temporarytype_SystemIdRowIsMissing()
    var
        KeyRow: Record "Key";
    begin
        KeyRow.SetRange(TableNo, Database::"LT Key Prop T");
        KeyRow.SetRange("Key", '$systemId');
        Assert.IsTrue(KeyRow.IsEmpty(), 'IsEmpty of the $systemId row');
        Assert.IsFalse(KeyRow.Get(Database::"LT Key Prop T", 18), 'Get of the row after the declared keys');
    end;

    [Test]
    procedure Ref_TemporaryTypeSetViewOnSystemId()
    var
        Ref: RecordRef;
    begin
        Ref.Open(Database::"LT Key Prop T");
        Ref.SetView('SORTING(SystemId)');
        Assert.AreEqual(1, Ref.CurrentKeyIndex(), 'CurrentKeyIndex');
        Assert.AreEqual('VERSION(1) SORTING(Field1)', Ref.GetView(false), 'view');
    end;

    [Test]
    procedure Ref_TemporaryTypeSetCurrentKeyOnSystemId()
    var
        Rec: Record "LT Key Prop T";
        Ref: RecordRef;
    begin
        Rec.SetCurrentKey(SystemId);
        Ref.GetTable(Rec);
        Assert.AreEqual(-1, Ref.CurrentKeyIndex(), 'CurrentKeyIndex');
        Assert.AreEqual('VERSION(1) SORTING(Field2000000000)', Ref.GetView(false), 'view');
    end;

    [Test]
    procedure Ref_TemporaryTypeCurrentKeyIndexAboveCount()
    var
        Ref: RecordRef;
    begin
        Ref.Open(Database::"LT Key Prop T");
        asserterror Ref.CurrentKeyIndex(Ref.KeyCount() + 1);
        Assert.AreEqual('DB:KeyNotFound', GetLastErrorCode(), 'code');
        Assert.AreEqual('The LT Key Prop T table does not have an active key at index 18.', GetLastErrorText(), 'text');
        Assert.AreEqual(1, Ref.CurrentKeyIndex(), 'CurrentKeyIndex');
    end;

    [Test]
    procedure Ref_TemporaryTypeKeyIndexAboveCount()
    var
        Ref: RecordRef;
        KRef: KeyRef;
    begin
        Ref.Open(Database::"LT Key Prop T");
        asserterror KRef := Ref.KeyIndex(Ref.KeyCount() + 1);
        Assert.AreEqual('IndexOutOfBounds', GetLastErrorCode(), 'code');
        Assert.AreEqual('Index out of bounds.', GetLastErrorText(), 'text');
    end;
}
