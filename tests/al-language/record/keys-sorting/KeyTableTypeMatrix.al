// Pins that the rows of the Key virtual table do not depend on the TableType of the table (AL Runner issues 11181, 8583 and
// 12000): the same keys (primary, secondary, disabled, Pending and Removed, each with SumIndexFields, SQLIndex, MaintainSQLIndex,
// MaintainSIFTIndex, Unique, IncludedFields and Clustered) in a table of each type read the same. Only the key on the SystemId differs:
// a table with no TableType or with TableType Normal has it, a table of another type does not.
// Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/properties/devenv-tabletype-property
// local object: the tests read the keys of the tables declared here.

table 84551 "LT KTM Live None"
{
    DataClassification = SystemMetadata;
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

table 84552 "LT KTM Gone None"
{
    DataClassification = SystemMetadata;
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

table 84553 "LT KTM DisClust None"
{
    DataClassification = SystemMetadata;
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

table 84554 "LT KTM GoneClust None"
{
    DataClassification = SystemMetadata;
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

table 84555 "LT KTM PkProps None"
{
    DataClassification = SystemMetadata;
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

table 84556 "LT KTM Live Normal"
{
    DataClassification = SystemMetadata;
    TableType = Normal;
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

table 84557 "LT KTM Gone Normal"
{
    DataClassification = SystemMetadata;
    TableType = Normal;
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

table 84558 "LT KTM DisClust Normal"
{
    DataClassification = SystemMetadata;
    TableType = Normal;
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

table 84559 "LT KTM GoneClust Normal"
{
    DataClassification = SystemMetadata;
    TableType = Normal;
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

table 84560 "LT KTM PkProps Normal"
{
    DataClassification = SystemMetadata;
    TableType = Normal;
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

table 84561 "LT KTM Live Temporary"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;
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

table 84562 "LT KTM Gone Temporary"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;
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

table 84563 "LT KTM DisClust Temporary"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;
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

table 84564 "LT KTM GoneClust Temporary"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;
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

table 84565 "LT KTM PkProps Temporary"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;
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

table 84566 "LT KTM Live CRM"
{
    DataClassification = SystemMetadata;
    TableType = CRM;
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

table 84567 "LT KTM Gone CRM"
{
    DataClassification = SystemMetadata;
    TableType = CRM;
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

table 84568 "LT KTM DisClust CRM"
{
    DataClassification = SystemMetadata;
    TableType = CRM;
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

table 84569 "LT KTM GoneClust CRM"
{
    DataClassification = SystemMetadata;
    TableType = CRM;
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

table 84570 "LT KTM PkProps CRM"
{
    DataClassification = SystemMetadata;
    TableType = CRM;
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

table 84571 "LT KTM Live CDS"
{
    DataClassification = SystemMetadata;
    TableType = CDS;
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

table 84572 "LT KTM Gone CDS"
{
    DataClassification = SystemMetadata;
    TableType = CDS;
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

table 84573 "LT KTM DisClust CDS"
{
    DataClassification = SystemMetadata;
    TableType = CDS;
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

table 84574 "LT KTM GoneClust CDS"
{
    DataClassification = SystemMetadata;
    TableType = CDS;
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

table 84575 "LT KTM PkProps CDS"
{
    DataClassification = SystemMetadata;
    TableType = CDS;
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

codeunit 84550 "LT Key Type Matrix"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Live_None()
    begin
        LiveRows(Database::"LT KTM Live None", true);
    end;

    [Test]
    procedure Index_None()
    begin
        LiveIndex(Database::"LT KTM Live None", 28);
    end;

    [Test]
    procedure Gone_None()
    begin
        GoneRows(Database::"LT KTM Gone None", true);
    end;

    [Test]
    procedure DisClust_None()
    begin
        DisClustRows(Database::"LT KTM DisClust None", true);
    end;

    [Test]
    procedure GoneClust_None()
    begin
        GoneClustRows(Database::"LT KTM GoneClust None", true);
    end;

    [Test]
    procedure PkProps_None()
    begin
        PkPropsRows(Database::"LT KTM PkProps None", true);
    end;

    [Test]
    procedure Live_Normal()
    begin
        LiveRows(Database::"LT KTM Live Normal", true);
    end;

    [Test]
    procedure Index_Normal()
    begin
        LiveIndex(Database::"LT KTM Live Normal", 28);
    end;

    [Test]
    procedure Gone_Normal()
    begin
        GoneRows(Database::"LT KTM Gone Normal", true);
    end;

    [Test]
    procedure DisClust_Normal()
    begin
        DisClustRows(Database::"LT KTM DisClust Normal", true);
    end;

    [Test]
    procedure GoneClust_Normal()
    begin
        GoneClustRows(Database::"LT KTM GoneClust Normal", true);
    end;

    [Test]
    procedure PkProps_Normal()
    begin
        PkPropsRows(Database::"LT KTM PkProps Normal", true);
    end;

    [Test]
    procedure Live_Temporary()
    begin
        LiveRows(Database::"LT KTM Live Temporary", false);
    end;

    [Test]
    procedure Index_Temporary()
    begin
        LiveIndex(Database::"LT KTM Live Temporary", 27);
    end;

    [Test]
    procedure Gone_Temporary()
    begin
        GoneRows(Database::"LT KTM Gone Temporary", false);
    end;

    [Test]
    procedure DisClust_Temporary()
    begin
        DisClustRows(Database::"LT KTM DisClust Temporary", false);
    end;

    [Test]
    procedure GoneClust_Temporary()
    begin
        GoneClustRows(Database::"LT KTM GoneClust Temporary", false);
    end;

    [Test]
    procedure PkProps_Temporary()
    begin
        PkPropsRows(Database::"LT KTM PkProps Temporary", false);
    end;

    [Test]
    procedure Live_CRM()
    begin
        LiveRows(Database::"LT KTM Live CRM", false);
    end;

    [Test]
    procedure Index_CRM()
    begin
        LiveIndex(Database::"LT KTM Live CRM", 27);
    end;

    [Test]
    procedure Gone_CRM()
    begin
        GoneRows(Database::"LT KTM Gone CRM", false);
    end;

    [Test]
    procedure DisClust_CRM()
    begin
        DisClustRows(Database::"LT KTM DisClust CRM", false);
    end;

    [Test]
    procedure GoneClust_CRM()
    begin
        GoneClustRows(Database::"LT KTM GoneClust CRM", false);
    end;

    [Test]
    procedure PkProps_CRM()
    begin
        PkPropsRows(Database::"LT KTM PkProps CRM", false);
    end;

    [Test]
    procedure Live_CDS()
    begin
        LiveRows(Database::"LT KTM Live CDS", false);
    end;

    [Test]
    procedure Index_CDS()
    begin
        LiveIndex(Database::"LT KTM Live CDS", 27);
    end;

    [Test]
    procedure Gone_CDS()
    begin
        GoneRows(Database::"LT KTM Gone CDS", false);
    end;

    [Test]
    procedure DisClust_CDS()
    begin
        DisClustRows(Database::"LT KTM DisClust CDS", false);
    end;

    [Test]
    procedure GoneClust_CDS()
    begin
        GoneClustRows(Database::"LT KTM GoneClust CDS", false);
    end;

    [Test]
    procedure PkProps_CDS()
    begin
        PkPropsRows(Database::"LT KTM PkProps CDS", false);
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
