// Pins that the rows of the Key virtual table do not depend on the TableType of the table (AL Runner issues 11181, 8583 and
// 12000): the same keys (primary, secondary, disabled, Pending and Removed, each with SumIndexFields, SQLIndex, MaintainSQLIndex,
// MaintainSIFTIndex, Unique, IncludedFields and Clustered) in a table of each type read the same. Only the key on the SystemId differs:
// a table with no TableType or with TableType Normal has it, a table of another type does not.
// Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/properties/devenv-tabletype-property
// local object: the tests read the keys of the tables declared here.

table 98066 "LT KTM Live ExtSql"
{
    DataClassification = SystemMetadata;
    TableType = ExternalSQL;
    fields
    {
        field(1; PK; Integer) { }
        field(2; A; Integer) { }
        field(3; B; Integer) { }
        field(4; Amt; Decimal) { }
        field(5; "B,C"; Integer) { }
        field(6; "Say ""Hi"""; Decimal) { }
    }

    keys
    {
        key(PK; PK) {  }
        key(Plain; A) {  }
        key(Sum; B) { SumIndexFields = Amt; }
        key(SumNoSift; Amt) { SumIndexFields = Amt; MaintainSIFTIndex = false; }
        key(SumSift; A, B) { SumIndexFields = Amt; MaintainSIFTIndex = true; }
        key(SumNoSql; B, A) { SumIndexFields = Amt; MaintainSQLIndex = false; }
        key(Sql; A, Amt) { SQLIndex = Amt, A; }
        key(SqlNoSql; Amt, A) { SQLIndex = Amt; MaintainSQLIndex = false; }
        key(SqlSum; B, Amt) { SQLIndex = B; SumIndexFields = Amt; MaintainSQLIndex = true; }
        key(Uniq; A, PK) { Unique = true; }
        key(Incl; B, PK) { IncludedFields = Amt; }
        key(UniqSum; Amt, PK) { Unique = true; SumIndexFields = Amt; }
        key(NoClust; A, B, PK) { Clustered = false; }
        key(EnTrue; B, A, PK) { Enabled = true; }
        key(Dis; A, B, Amt) { Enabled = false; }
        key(DisSum; B, A, Amt) { Enabled = false; SumIndexFields = Amt; }
        key(DisSumSift; Amt, A, B) { Enabled = false; SumIndexFields = Amt; MaintainSIFTIndex = true; }
        key(DisSumNoSift; Amt, B, A) { Enabled = false; SumIndexFields = Amt; MaintainSIFTIndex = false; }
        key(DisSql; A, Amt, B) { Enabled = false; SQLIndex = B, A; }
        key(DisSqlNoSql; B, Amt, A) { Enabled = false; SQLIndex = B; MaintainSQLIndex = false; }
        key(DisSqlSum; Amt, B) { Enabled = false; SQLIndex = B; SumIndexFields = Amt; MaintainSQLIndex = true; }
        key(DisUniq; Amt, B, PK) { Enabled = false; Unique = true; }
        key(DisIncl; Amt, A, PK) { Enabled = false; IncludedFields = B; }
        key(Pend; A, Amt, PK) { ObsoleteState = Pending; ObsoleteReason = 'soon'; }
        key(PendSum; B, Amt, PK) { ObsoleteState = Pending; ObsoleteReason = 'soon'; SumIndexFields = Amt; SQLIndex = B; }
        key(PendDisSum; A, B, Amt, PK) { ObsoleteState = Pending; ObsoleteReason = 'soon'; Enabled = false; SumIndexFields = Amt; }
        key(Names; "B,C", "Say ""Hi""") { SumIndexFields = "say ""hi""", AMT; SQLIndex = "b,c", "SAY ""HI"""; }
    }
}

table 98067 "LT KTM Gone ExtSql"
{
    DataClassification = SystemMetadata;
    TableType = ExternalSQL;
    fields
    {
        field(1; PK; Integer) { }
        field(2; A; Integer) { }
        field(3; B; Integer) { }
        field(4; Amt; Decimal) { }
        field(5; "B,C"; Integer) { }
        field(6; "Say ""Hi"""; Decimal) { }
    }

    keys
    {
        key(PK; PK) {  }
        key(GPlain; A) { ObsoleteState = Removed; ObsoleteReason = 'gone'; }
        key(Two; B) { SumIndexFields = Amt; }
        key(GSum; Amt) { ObsoleteState = Removed; ObsoleteReason = 'gone'; SumIndexFields = Amt; }
        key(GSumNoSift; A, B) { ObsoleteState = Removed; ObsoleteReason = 'gone'; SumIndexFields = Amt; MaintainSIFTIndex = false; }
        key(GSql; B, A) { ObsoleteState = Removed; ObsoleteReason = 'gone'; SQLIndex = A, B; }
        key(GSqlNoSql; A, Amt) { ObsoleteState = Removed; ObsoleteReason = 'gone'; SQLIndex = A; MaintainSQLIndex = false; }
        key(GDis; Amt, A) { ObsoleteState = Removed; ObsoleteReason = 'gone'; Enabled = false; }
        key(GDisSum; B, Amt) { ObsoleteState = Removed; ObsoleteReason = 'gone'; Enabled = false; SumIndexFields = Amt; }
        key(GDisSql; Amt, B) { ObsoleteState = Removed; ObsoleteReason = 'gone'; Enabled = false; SQLIndex = B; }
        key(GUniq; A, PK) { ObsoleteState = Removed; ObsoleteReason = 'gone'; Unique = true; }
        key(GIncl; B, PK) { ObsoleteState = Removed; ObsoleteReason = 'gone'; IncludedFields = Amt; }
        key(GNames; "B,C", PK) { ObsoleteState = Removed; ObsoleteReason = 'gone'; SumIndexFields = "SAY ""hi"""; SQLIndex = "b,C"; }
        key(Dis; Amt, PK) { Enabled = false; }
        key(Last; A, B, PK) {  }
    }
}

table 98068 "LT KTM DisClust ExtSql"
{
    DataClassification = SystemMetadata;
    TableType = ExternalSQL;
    fields
    {
        field(1; PK; Integer) { }
        field(2; A; Integer) { }
        field(3; B; Integer) { }
        field(4; Amt; Decimal) { }
        field(5; "B,C"; Integer) { }
        field(6; "Say ""Hi"""; Decimal) { }
    }

    keys
    {
        key(PK; PK) {  }
        key(K2; A) { Enabled = false; Clustered = true; SumIndexFields = Amt; }
    }
}

table 98069 "LT KTM GoneClust ExtSql"
{
    DataClassification = SystemMetadata;
    TableType = ExternalSQL;
    fields
    {
        field(1; PK; Integer) { }
        field(2; A; Integer) { }
        field(3; B; Integer) { }
        field(4; Amt; Decimal) { }
        field(5; "B,C"; Integer) { }
        field(6; "Say ""Hi"""; Decimal) { }
    }

    keys
    {
        key(PK; PK) {  }
        key(K2; A) { ObsoleteState = Removed; ObsoleteReason = 'gone'; Clustered = true; }
        key(K3; B) {  }
    }
}

table 98070 "LT KTM PkProps ExtSql"
{
    DataClassification = SystemMetadata;
    TableType = ExternalSQL;
    fields
    {
        field(1; PK; Integer) { }
        field(2; A; Integer) { }
        field(3; B; Integer) { }
        field(4; Amt; Decimal) { }
        field(5; "B,C"; Integer) { }
        field(6; "Say ""Hi"""; Decimal) { }
    }

    keys
    {
        key(PK; PK, A) { SumIndexFields = Amt; SQLIndex = A, PK; }
        key(K2; B) {  }
    }
}

table 98071 "LT KTM Live Exchange"
{
    DataClassification = SystemMetadata;
    TableType = Exchange;
    fields
    {
        field(1; PK; Integer) { }
        field(2; A; Integer) { }
        field(3; B; Integer) { }
        field(4; Amt; Decimal) { }
        field(5; "B,C"; Integer) { }
        field(6; "Say ""Hi"""; Decimal) { }
    }

    keys
    {
        key(PK; PK) {  }
        key(Plain; A) {  }
        key(Sum; B) { SumIndexFields = Amt; }
        key(SumNoSift; Amt) { SumIndexFields = Amt; MaintainSIFTIndex = false; }
        key(SumSift; A, B) { SumIndexFields = Amt; MaintainSIFTIndex = true; }
        key(SumNoSql; B, A) { SumIndexFields = Amt; MaintainSQLIndex = false; }
        key(Sql; A, Amt) { SQLIndex = Amt, A; }
        key(SqlNoSql; Amt, A) { SQLIndex = Amt; MaintainSQLIndex = false; }
        key(SqlSum; B, Amt) { SQLIndex = B; SumIndexFields = Amt; MaintainSQLIndex = true; }
        key(Uniq; A, PK) { Unique = true; }
        key(Incl; B, PK) { IncludedFields = Amt; }
        key(UniqSum; Amt, PK) { Unique = true; SumIndexFields = Amt; }
        key(NoClust; A, B, PK) { Clustered = false; }
        key(EnTrue; B, A, PK) { Enabled = true; }
        key(Dis; A, B, Amt) { Enabled = false; }
        key(DisSum; B, A, Amt) { Enabled = false; SumIndexFields = Amt; }
        key(DisSumSift; Amt, A, B) { Enabled = false; SumIndexFields = Amt; MaintainSIFTIndex = true; }
        key(DisSumNoSift; Amt, B, A) { Enabled = false; SumIndexFields = Amt; MaintainSIFTIndex = false; }
        key(DisSql; A, Amt, B) { Enabled = false; SQLIndex = B, A; }
        key(DisSqlNoSql; B, Amt, A) { Enabled = false; SQLIndex = B; MaintainSQLIndex = false; }
        key(DisSqlSum; Amt, B) { Enabled = false; SQLIndex = B; SumIndexFields = Amt; MaintainSQLIndex = true; }
        key(DisUniq; Amt, B, PK) { Enabled = false; Unique = true; }
        key(DisIncl; Amt, A, PK) { Enabled = false; IncludedFields = B; }
        key(Pend; A, Amt, PK) { ObsoleteState = Pending; ObsoleteReason = 'soon'; }
        key(PendSum; B, Amt, PK) { ObsoleteState = Pending; ObsoleteReason = 'soon'; SumIndexFields = Amt; SQLIndex = B; }
        key(PendDisSum; A, B, Amt, PK) { ObsoleteState = Pending; ObsoleteReason = 'soon'; Enabled = false; SumIndexFields = Amt; }
        key(Names; "B,C", "Say ""Hi""") { SumIndexFields = "say ""hi""", AMT; SQLIndex = "b,c", "SAY ""HI"""; }
    }
}

table 98072 "LT KTM Gone Exchange"
{
    DataClassification = SystemMetadata;
    TableType = Exchange;
    fields
    {
        field(1; PK; Integer) { }
        field(2; A; Integer) { }
        field(3; B; Integer) { }
        field(4; Amt; Decimal) { }
        field(5; "B,C"; Integer) { }
        field(6; "Say ""Hi"""; Decimal) { }
    }

    keys
    {
        key(PK; PK) {  }
        key(GPlain; A) { ObsoleteState = Removed; ObsoleteReason = 'gone'; }
        key(Two; B) { SumIndexFields = Amt; }
        key(GSum; Amt) { ObsoleteState = Removed; ObsoleteReason = 'gone'; SumIndexFields = Amt; }
        key(GSumNoSift; A, B) { ObsoleteState = Removed; ObsoleteReason = 'gone'; SumIndexFields = Amt; MaintainSIFTIndex = false; }
        key(GSql; B, A) { ObsoleteState = Removed; ObsoleteReason = 'gone'; SQLIndex = A, B; }
        key(GSqlNoSql; A, Amt) { ObsoleteState = Removed; ObsoleteReason = 'gone'; SQLIndex = A; MaintainSQLIndex = false; }
        key(GDis; Amt, A) { ObsoleteState = Removed; ObsoleteReason = 'gone'; Enabled = false; }
        key(GDisSum; B, Amt) { ObsoleteState = Removed; ObsoleteReason = 'gone'; Enabled = false; SumIndexFields = Amt; }
        key(GDisSql; Amt, B) { ObsoleteState = Removed; ObsoleteReason = 'gone'; Enabled = false; SQLIndex = B; }
        key(GUniq; A, PK) { ObsoleteState = Removed; ObsoleteReason = 'gone'; Unique = true; }
        key(GIncl; B, PK) { ObsoleteState = Removed; ObsoleteReason = 'gone'; IncludedFields = Amt; }
        key(GNames; "B,C", PK) { ObsoleteState = Removed; ObsoleteReason = 'gone'; SumIndexFields = "SAY ""hi"""; SQLIndex = "b,C"; }
        key(Dis; Amt, PK) { Enabled = false; }
        key(Last; A, B, PK) {  }
    }
}

table 98073 "LT KTM DisClust Exchange"
{
    DataClassification = SystemMetadata;
    TableType = Exchange;
    fields
    {
        field(1; PK; Integer) { }
        field(2; A; Integer) { }
        field(3; B; Integer) { }
        field(4; Amt; Decimal) { }
        field(5; "B,C"; Integer) { }
        field(6; "Say ""Hi"""; Decimal) { }
    }

    keys
    {
        key(PK; PK) {  }
        key(K2; A) { Enabled = false; Clustered = true; SumIndexFields = Amt; }
    }
}

table 98074 "LT KTM GoneClust Exchange"
{
    DataClassification = SystemMetadata;
    TableType = Exchange;
    fields
    {
        field(1; PK; Integer) { }
        field(2; A; Integer) { }
        field(3; B; Integer) { }
        field(4; Amt; Decimal) { }
        field(5; "B,C"; Integer) { }
        field(6; "Say ""Hi"""; Decimal) { }
    }

    keys
    {
        key(PK; PK) {  }
        key(K2; A) { ObsoleteState = Removed; ObsoleteReason = 'gone'; Clustered = true; }
        key(K3; B) {  }
    }
}

table 98075 "LT KTM PkProps Exchange"
{
    DataClassification = SystemMetadata;
    TableType = Exchange;
    fields
    {
        field(1; PK; Integer) { }
        field(2; A; Integer) { }
        field(3; B; Integer) { }
        field(4; Amt; Decimal) { }
        field(5; "B,C"; Integer) { }
        field(6; "Say ""Hi"""; Decimal) { }
    }

    keys
    {
        key(PK; PK, A) { SumIndexFields = Amt; SQLIndex = A, PK; }
        key(K2; B) {  }
    }
}

table 98076 "LT KTM Live Graph"
{
    DataClassification = SystemMetadata;
    TableType = MicrosoftGraph;
    fields
    {
        field(1; PK; Integer) { }
        field(2; A; Integer) { }
        field(3; B; Integer) { }
        field(4; Amt; Decimal) { }
        field(5; "B,C"; Integer) { }
        field(6; "Say ""Hi"""; Decimal) { }
    }

    keys
    {
        key(PK; PK) {  }
        key(Plain; A) {  }
        key(Sum; B) { SumIndexFields = Amt; }
        key(SumNoSift; Amt) { SumIndexFields = Amt; MaintainSIFTIndex = false; }
        key(SumSift; A, B) { SumIndexFields = Amt; MaintainSIFTIndex = true; }
        key(SumNoSql; B, A) { SumIndexFields = Amt; MaintainSQLIndex = false; }
        key(Sql; A, Amt) { SQLIndex = Amt, A; }
        key(SqlNoSql; Amt, A) { SQLIndex = Amt; MaintainSQLIndex = false; }
        key(SqlSum; B, Amt) { SQLIndex = B; SumIndexFields = Amt; MaintainSQLIndex = true; }
        key(Uniq; A, PK) { Unique = true; }
        key(Incl; B, PK) { IncludedFields = Amt; }
        key(UniqSum; Amt, PK) { Unique = true; SumIndexFields = Amt; }
        key(NoClust; A, B, PK) { Clustered = false; }
        key(EnTrue; B, A, PK) { Enabled = true; }
        key(Dis; A, B, Amt) { Enabled = false; }
        key(DisSum; B, A, Amt) { Enabled = false; SumIndexFields = Amt; }
        key(DisSumSift; Amt, A, B) { Enabled = false; SumIndexFields = Amt; MaintainSIFTIndex = true; }
        key(DisSumNoSift; Amt, B, A) { Enabled = false; SumIndexFields = Amt; MaintainSIFTIndex = false; }
        key(DisSql; A, Amt, B) { Enabled = false; SQLIndex = B, A; }
        key(DisSqlNoSql; B, Amt, A) { Enabled = false; SQLIndex = B; MaintainSQLIndex = false; }
        key(DisSqlSum; Amt, B) { Enabled = false; SQLIndex = B; SumIndexFields = Amt; MaintainSQLIndex = true; }
        key(DisUniq; Amt, B, PK) { Enabled = false; Unique = true; }
        key(DisIncl; Amt, A, PK) { Enabled = false; IncludedFields = B; }
        key(Pend; A, Amt, PK) { ObsoleteState = Pending; ObsoleteReason = 'soon'; }
        key(PendSum; B, Amt, PK) { ObsoleteState = Pending; ObsoleteReason = 'soon'; SumIndexFields = Amt; SQLIndex = B; }
        key(PendDisSum; A, B, Amt, PK) { ObsoleteState = Pending; ObsoleteReason = 'soon'; Enabled = false; SumIndexFields = Amt; }
        key(Names; "B,C", "Say ""Hi""") { SumIndexFields = "say ""hi""", AMT; SQLIndex = "b,c", "SAY ""HI"""; }
    }
}

table 98077 "LT KTM Gone Graph"
{
    DataClassification = SystemMetadata;
    TableType = MicrosoftGraph;
    fields
    {
        field(1; PK; Integer) { }
        field(2; A; Integer) { }
        field(3; B; Integer) { }
        field(4; Amt; Decimal) { }
        field(5; "B,C"; Integer) { }
        field(6; "Say ""Hi"""; Decimal) { }
    }

    keys
    {
        key(PK; PK) {  }
        key(GPlain; A) { ObsoleteState = Removed; ObsoleteReason = 'gone'; }
        key(Two; B) { SumIndexFields = Amt; }
        key(GSum; Amt) { ObsoleteState = Removed; ObsoleteReason = 'gone'; SumIndexFields = Amt; }
        key(GSumNoSift; A, B) { ObsoleteState = Removed; ObsoleteReason = 'gone'; SumIndexFields = Amt; MaintainSIFTIndex = false; }
        key(GSql; B, A) { ObsoleteState = Removed; ObsoleteReason = 'gone'; SQLIndex = A, B; }
        key(GSqlNoSql; A, Amt) { ObsoleteState = Removed; ObsoleteReason = 'gone'; SQLIndex = A; MaintainSQLIndex = false; }
        key(GDis; Amt, A) { ObsoleteState = Removed; ObsoleteReason = 'gone'; Enabled = false; }
        key(GDisSum; B, Amt) { ObsoleteState = Removed; ObsoleteReason = 'gone'; Enabled = false; SumIndexFields = Amt; }
        key(GDisSql; Amt, B) { ObsoleteState = Removed; ObsoleteReason = 'gone'; Enabled = false; SQLIndex = B; }
        key(GUniq; A, PK) { ObsoleteState = Removed; ObsoleteReason = 'gone'; Unique = true; }
        key(GIncl; B, PK) { ObsoleteState = Removed; ObsoleteReason = 'gone'; IncludedFields = Amt; }
        key(GNames; "B,C", PK) { ObsoleteState = Removed; ObsoleteReason = 'gone'; SumIndexFields = "SAY ""hi"""; SQLIndex = "b,C"; }
        key(Dis; Amt, PK) { Enabled = false; }
        key(Last; A, B, PK) {  }
    }
}

table 98078 "LT KTM DisClust Graph"
{
    DataClassification = SystemMetadata;
    TableType = MicrosoftGraph;
    fields
    {
        field(1; PK; Integer) { }
        field(2; A; Integer) { }
        field(3; B; Integer) { }
        field(4; Amt; Decimal) { }
        field(5; "B,C"; Integer) { }
        field(6; "Say ""Hi"""; Decimal) { }
    }

    keys
    {
        key(PK; PK) {  }
        key(K2; A) { Enabled = false; Clustered = true; SumIndexFields = Amt; }
    }
}

table 98079 "LT KTM GoneClust Graph"
{
    DataClassification = SystemMetadata;
    TableType = MicrosoftGraph;
    fields
    {
        field(1; PK; Integer) { }
        field(2; A; Integer) { }
        field(3; B; Integer) { }
        field(4; Amt; Decimal) { }
        field(5; "B,C"; Integer) { }
        field(6; "Say ""Hi"""; Decimal) { }
    }

    keys
    {
        key(PK; PK) {  }
        key(K2; A) { ObsoleteState = Removed; ObsoleteReason = 'gone'; Clustered = true; }
        key(K3; B) {  }
    }
}

table 98080 "LT KTM PkProps Graph"
{
    DataClassification = SystemMetadata;
    TableType = MicrosoftGraph;
    fields
    {
        field(1; PK; Integer) { }
        field(2; A; Integer) { }
        field(3; B; Integer) { }
        field(4; Amt; Decimal) { }
        field(5; "B,C"; Integer) { }
        field(6; "Say ""Hi"""; Decimal) { }
    }

    keys
    {
        key(PK; PK, A) { SumIndexFields = Amt; SQLIndex = A, PK; }
        key(K2; B) {  }
    }
}

codeunit 98065 "LT Key OnPrem Matrix"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Live_ExternalSQL()
    begin
        LiveRows(Database::"LT KTM Live ExtSql", false);
    end;

    [Test]
    procedure Index_ExternalSQL()
    begin
        LiveIndex(Database::"LT KTM Live ExtSql", 27);
    end;

    [Test]
    procedure Gone_ExternalSQL()
    begin
        GoneRows(Database::"LT KTM Gone ExtSql", false);
    end;

    [Test]
    procedure DisClust_ExternalSQL()
    begin
        DisClustRows(Database::"LT KTM DisClust ExtSql", false);
    end;

    [Test]
    procedure GoneClust_ExternalSQL()
    begin
        GoneClustRows(Database::"LT KTM GoneClust ExtSql", false);
    end;

    [Test]
    procedure PkProps_ExternalSQL()
    begin
        PkPropsRows(Database::"LT KTM PkProps ExtSql", false);
    end;

    [Test]
    procedure Live_Exchange()
    begin
        LiveRows(Database::"LT KTM Live Exchange", false);
    end;

    [Test]
    procedure Index_Exchange()
    begin
        LiveIndex(Database::"LT KTM Live Exchange", 27);
    end;

    [Test]
    procedure Gone_Exchange()
    begin
        GoneRows(Database::"LT KTM Gone Exchange", false);
    end;

    [Test]
    procedure DisClust_Exchange()
    begin
        DisClustRows(Database::"LT KTM DisClust Exchange", false);
    end;

    [Test]
    procedure GoneClust_Exchange()
    begin
        GoneClustRows(Database::"LT KTM GoneClust Exchange", false);
    end;

    [Test]
    procedure PkProps_Exchange()
    begin
        PkPropsRows(Database::"LT KTM PkProps Exchange", false);
    end;

    [Test]
    procedure Live_MicrosoftGraph()
    begin
        LiveRows(Database::"LT KTM Live Graph", false);
    end;

    [Test]
    procedure Index_MicrosoftGraph()
    begin
        LiveIndex(Database::"LT KTM Live Graph", 27);
    end;

    [Test]
    procedure Gone_MicrosoftGraph()
    begin
        GoneRows(Database::"LT KTM Gone Graph", false);
    end;

    [Test]
    procedure DisClust_MicrosoftGraph()
    begin
        DisClustRows(Database::"LT KTM DisClust Graph", false);
    end;

    [Test]
    procedure GoneClust_MicrosoftGraph()
    begin
        GoneClustRows(Database::"LT KTM GoneClust Graph", false);
    end;

    [Test]
    procedure PkProps_MicrosoftGraph()
    begin
        PkPropsRows(Database::"LT KTM PkProps Graph", false);
    end;

    local procedure LiveRows(TableNo: Integer; HasSystemIdKey: Boolean)
    begin
        Row(TableNo, 1, 'PK|||true|true|false|true|0|false');
        Row(TableNo, 2, 'A|||true|true|false|false|0|false');
        Row(TableNo, 3, 'B|Amt||true|true|true|false|0|false');
        Row(TableNo, 4, 'Amt|Amt||true|true|false|false|0|false');
        Row(TableNo, 5, 'A,B|Amt||true|true|true|false|0|false');
        Row(TableNo, 6, 'B,A|Amt||true|false|true|false|0|false');
        Row(TableNo, 7, 'A,Amt||Amt,A|true|true|false|false|0|false');
        Row(TableNo, 8, 'Amt,A|||true|false|false|false|0|false');
        Row(TableNo, 9, 'B,Amt|Amt|B|true|true|true|false|0|false');
        Row(TableNo, 10, 'A,PK|||true|true|false|false|0|true');
        Row(TableNo, 11, 'B,PK|||true|true|false|false|0|false');
        Row(TableNo, 12, 'Amt,PK|Amt||true|true|true|false|0|true');
        Row(TableNo, 13, 'A,B,PK|||true|true|false|false|0|false');
        Row(TableNo, 14, 'B,A,PK|||true|true|false|false|0|false');
        Row(TableNo, 15, 'A,B,Amt|||false|false|false|false|0|false');
        Row(TableNo, 16, 'B,A,Amt|Amt||false|false|false|false|0|false');
        Row(TableNo, 17, 'Amt,A,B|Amt||false|false|false|false|0|false');
        Row(TableNo, 18, 'Amt,B,A|Amt||false|false|false|false|0|false');
        Row(TableNo, 19, 'A,Amt,B||B,A|false|false|false|false|0|false');
        Row(TableNo, 20, 'B,Amt,A|||false|false|false|false|0|false');
        Row(TableNo, 21, 'Amt,B|Amt|B|false|false|false|false|0|false');
        Row(TableNo, 22, 'Amt,B,PK|||false|false|false|false|0|true');
        Row(TableNo, 23, 'Amt,A,PK|||false|false|false|false|0|false');
        Row(TableNo, 24, 'A,Amt,PK|||true|true|false|false|1|false');
        Row(TableNo, 25, 'B,Amt,PK|Amt|B|true|true|true|false|1|false');
        Row(TableNo, 26, 'A,B,Amt,PK|Amt||false|false|false|false|1|false');
        Row(TableNo, 27, '"B,C",Say "Hi"|Say "Hi",Amt|"B,C",Say "Hi"|true|true|true|false|0|false');
        Last(TableNo, 27, HasSystemIdKey);
    end;

    local procedure GoneRows(TableNo: Integer; HasSystemIdKey: Boolean)
    begin
        Row(TableNo, 1, 'PK|||true|true|false|true|0|false');
        Row(TableNo, 2, 'A|||true|true|false|false|2|false');
        Row(TableNo, 3, 'B|Amt||true|true|true|false|0|false');
        Row(TableNo, 4, 'Amt|Amt||true|true|true|false|2|false');
        Row(TableNo, 5, 'A,B|Amt||true|true|false|false|2|false');
        Row(TableNo, 6, 'B,A||A,B|true|true|false|false|2|false');
        Row(TableNo, 7, 'A,Amt|||true|false|false|false|2|false');
        Row(TableNo, 8, 'Amt,A|||false|false|false|false|2|false');
        Row(TableNo, 9, 'B,Amt|Amt||false|false|false|false|2|false');
        Row(TableNo, 10, 'Amt,B||B|false|false|false|false|2|false');
        Row(TableNo, 11, 'A,PK|||true|true|false|false|2|true');
        Row(TableNo, 12, 'B,PK|||true|true|false|false|2|false');
        Row(TableNo, 13, '"B,C",PK|Say "Hi"|"B,C"|true|true|true|false|2|false');
        Row(TableNo, 14, 'Amt,PK|||false|false|false|false|0|false');
        Row(TableNo, 15, 'A,B,PK|||true|true|false|false|0|false');
        Last(TableNo, 15, HasSystemIdKey);
    end;

    local procedure DisClustRows(TableNo: Integer; HasSystemIdKey: Boolean)
    begin
        Row(TableNo, 1, 'PK|||true|true|false|false|0|false');
        Row(TableNo, 2, 'A|Amt||false|false|false|true|0|false');
        Last(TableNo, 2, HasSystemIdKey);
    end;

    local procedure GoneClustRows(TableNo: Integer; HasSystemIdKey: Boolean)
    begin
        Row(TableNo, 1, 'PK|||true|true|false|false|0|false');
        Row(TableNo, 2, 'A|||true|true|false|true|2|false');
        Row(TableNo, 3, 'B|||true|true|false|false|0|false');
        Last(TableNo, 3, HasSystemIdKey);
    end;

    local procedure PkPropsRows(TableNo: Integer; HasSystemIdKey: Boolean)
    begin
        Row(TableNo, 1, 'PK,A|Amt|A,PK|true|true|true|true|0|false');
        Row(TableNo, 2, 'B|||true|true|false|false|0|false');
        Last(TableNo, 2, HasSystemIdKey);
    end;

    // KeyCount, a disabled key and the first index outside the keys, on a RecordRef opened temporary.
    local procedure LiveIndex(TableNo: Integer; Count: Integer)
    var
        Ref: RecordRef;
        KeyR: KeyRef;
    begin
        Ref.Open(TableNo, true);
        Assert.AreEqual(Count, Ref.KeyCount(), 'KeyCount');
        KeyR := Ref.KeyIndex(15);
        Assert.IsFalse(KeyR.Active(), 'the disabled key is not active');
        Ref.CurrentKeyIndex(Count);
        Assert.AreEqual(Count, Ref.CurrentKeyIndex(), 'the last key');
        asserterror Ref.CurrentKeyIndex(15);
        Assert.AreEqual('DB:KeyNotFound', GetLastErrorCode(), 'the disabled key');
        asserterror Ref.CurrentKeyIndex(Count + 1);
        Assert.AreEqual('DB:KeyNotFound', GetLastErrorCode(), 'CurrentKeyIndex above KeyCount');
        asserterror KeyR := Ref.KeyIndex(Count + 1);
        Assert.AreEqual('IndexOutOfBounds', GetLastErrorCode(), 'KeyIndex above KeyCount');
    end;

    // Key|SumIndexFields|SQLIndex|Enabled|MaintainSQLIndex|MaintainSIFTIndex|Clustered|ObsoleteState|Unique
    local procedure Row(TableNo: Integer; KeyNo: Integer; Expected: Text)
    var
        KeyRow: Record "Key";
    begin
        KeyRow.Get(TableNo, KeyNo);
        Assert.AreEqual(Expected,
            StrSubstNo('%1|%2|%3|%4|%5|', KeyRow."Key", KeyRow.SumIndexFields, KeyRow.SQLIndex, Format(KeyRow.Enabled, 0, 9), Format(KeyRow.MaintainSQLIndex, 0, 9)) +
            StrSubstNo('%1|%2|%3|%4', Format(KeyRow.MaintainSIFTIndex, 0, 9), Format(KeyRow.Clustered, 0, 9), Format(KeyRow.ObsoleteState, 0, 9), Format(KeyRow.Unique, 0, 9)),
            StrSubstNo('key %1', KeyNo));
    end;

    // The key on the SystemId follows the declared ones, or there is no further row.
    local procedure Last(TableNo: Integer; Declared: Integer; HasSystemIdKey: Boolean)
    var
        KeyRow: Record "Key";
    begin
        KeyRow.SetRange(TableNo, TableNo);
        if HasSystemIdKey then
            Row(TableNo, Declared + 1, '$systemId||$systemId|true|true|false|false|0|true')
        else
            Assert.AreEqual(Declared, KeyRow.Count(), 'no key on the SystemId');
    end;
}
