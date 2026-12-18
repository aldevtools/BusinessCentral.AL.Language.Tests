// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-tablerelation-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160, support app). Own objects 59220..59249: the enum 59220, the related tables 59221..59236, 59240 and
//   59243, the source tables and table extensions 59237..59239, 59241, 59242 and 59244..59246, the test codeunits 59248 and 59249.
// local object: the source fields, their TableRelation, and the type, key and obsolete state of both tables are what the tests measure.
// Probe (AL Runner issue 10396): Field.RelationTableNo and Field.RelationFieldNo of TableRelation shapes that corpus pull requests 2274, 2287
//   and 2291 do not have. A companion of the FieldRelationFieldNo*.al files in this folder.
// Each cell reads one field with Record.Get on the Field table and gives RelationTableNo/RelationFieldNo; "no row": Get found none.
// MEASURED on BC 27.5, 28.5 and 29.0 (the run is cited in the pull request), the same on the three, as predicted, for every cell but the five controls: the related table and 0 for a relation that names no field, the number of the field for one that names one,
//   0/0 for a conditional relation, and for a relation that modify() adds to another one the values of the first.
// PREDICTED, not measured yet: the five control cells, which read a field with a plain relation beside the 0/0 cells: flowfilter_control,
//   constbranch_control and branchwhere_control (field 10, 59240/0), extensionfilter_own_control and extensionfilter_baseapp_control (23/0).
//   They show that the 0/0 of their test is the relation's and not that of a field without one.
// Controls: the same-type cells of Type_<type> (Code[20] onto Code[20], and so on), and Vendor, are the ground already measured by corpus
//   pull request 2287; the other type pairs are the cells.
// Cells (339), by the name of the test FieldTable_<Group>; each <cell> is the name of the field, after the group:
//   Type_<type>      17 source types, each onto the same 16 primary keys: one field of 13 types, two and three Code fields, and Integer
//                    and Code. 272 cells. Ground: the same type, and Vendor, for 12 of the types (2287); none for the other pairs and for MediaSet.
//   Where            where() with four, five and six conditions; one that names the field, and one onto Vendor.
//   FlowFilter       a FlowFilter field with one if branch: a filter condition, plain, with a named field and with an else; a const condition (control).
//   ConstBranch      an if branch with a const condition on the blank member of an Option that is not its first member, and on a DateTime field.
//   BranchWhere      an if branch whose related table has a where().
//   ModifyWhere      modify() with a where(), on a field without and with a relation; the last one is a relation with a where() that modify() adds Vendor to.
//   ModifyFilter     modify() that gives an if branch with a filter condition to a field without a relation and to one with Customer; the last one is the reverse.
//   ExtensionFilter  a field of a table extension of this app's table and of Item Category (Base Application) with one if branch.
//   PendingSource    a source table with ObsoleteState = Pending.
//   RemovedSource    a source table with ObsoleteState = Removed, also onto a Removed table of the same app.
//   RemovedField     a field with ObsoleteState = Removed of a live table, onto a Removed table of the same app.
// Ground for the last ten groups: two and three conditions, a Pending related table, Removed fields and modify() without a where() (2287); none
//   for a Removed table.
// A live object cannot name a Removed table of its own app, a Removed table cannot name itself, and modify() cannot name a Removed field
//   (all AL0433), so only Removed fields and the Removed table name one here; the tests give
//   the obsolete tables by number.
// Nothing is written and no row is read but those of the Field table.
// Not measured: modify() of one field by two extensions (a companion with the cross-app fixtures has it); external tables; a Removed table of
//   another app; ObsoleteState = Moved and PendingMove; keys of type Duration, DateFormula or Media.
// BC versions: 27, 28, 29 by CI

enum 59220 "MD RelPair Kind"
{
    Extensible = false;

    value(0; A) { }
    value(1; B) { }
}

table 59221 "MD RelPair Key Code20"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key 1"; Code[20]) { }
    }

    keys
    {
        key(PK; "Key 1") { Clustered = true; }
    }
}

table 59222 "MD RelPair Key Text50"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key 1"; Text[50]) { }
    }

    keys
    {
        key(PK; "Key 1") { Clustered = true; }
    }
}

table 59223 "MD RelPair Key Integer"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key 1"; Integer) { }
    }

    keys
    {
        key(PK; "Key 1") { Clustered = true; }
    }
}

table 59224 "MD RelPair Key BigInteger"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key 1"; BigInteger) { }
    }

    keys
    {
        key(PK; "Key 1") { Clustered = true; }
    }
}

table 59225 "MD RelPair Key Decimal"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key 1"; Decimal) { }
    }

    keys
    {
        key(PK; "Key 1") { Clustered = true; }
    }
}

table 59226 "MD RelPair Key Guid"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key 1"; Guid) { }
    }

    keys
    {
        key(PK; "Key 1") { Clustered = true; }
    }
}

table 59227 "MD RelPair Key Option"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key 1"; Option)
        {
            OptionMembers = A,B;
        }
    }

    keys
    {
        key(PK; "Key 1") { Clustered = true; }
    }
}

table 59228 "MD RelPair Key Enum"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key 1"; Enum "MD RelPair Kind") { }
    }

    keys
    {
        key(PK; "Key 1") { Clustered = true; }
    }
}

table 59229 "MD RelPair Key Date"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key 1"; Date) { }
    }

    keys
    {
        key(PK; "Key 1") { Clustered = true; }
    }
}

table 59230 "MD RelPair Key DateTime"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key 1"; DateTime) { }
    }

    keys
    {
        key(PK; "Key 1") { Clustered = true; }
    }
}

table 59231 "MD RelPair Key Time"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key 1"; Time) { }
    }

    keys
    {
        key(PK; "Key 1") { Clustered = true; }
    }
}

table 59232 "MD RelPair Key Boolean"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key 1"; Boolean) { }
    }

    keys
    {
        key(PK; "Key 1") { Clustered = true; }
    }
}

table 59233 "MD RelPair Key RecordId"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key 1"; RecordId) { }
    }

    keys
    {
        key(PK; "Key 1") { Clustered = true; }
    }
}

table 59234 "MD RelPair Key TwoCodes"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key 1"; Code[20]) { }
        field(2; "Key 2"; Code[20]) { }
    }

    keys
    {
        key(PK; "Key 1", "Key 2") { Clustered = true; }
    }
}

table 59235 "MD RelPair Key IntegerCode"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key 1"; Integer) { }
        field(2; "Key 2"; Code[20]) { }
    }

    keys
    {
        key(PK; "Key 1", "Key 2") { Clustered = true; }
    }
}

table 59236 "MD RelPair Key ThreeCodes"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key 1"; Code[20]) { }
        field(2; "Key 2"; Code[20]) { }
        field(3; "Key 3"; Code[20]) { }
    }

    keys
    {
        key(PK; "Key 1", "Key 2", "Key 3") { Clustered = true; }
    }
}

table 59237 "MD RelPair Source One"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(10; Code20_Code20; Code[20])
        {
            TableRelation = "MD RelPair Key Code20";
        }
        field(11; Code20_Text50; Code[20])
        {
            TableRelation = "MD RelPair Key Text50";
        }
        field(12; Code20_Integer; Code[20])
        {
            TableRelation = "MD RelPair Key Integer";
        }
        field(13; Code20_BigInteger; Code[20])
        {
            TableRelation = "MD RelPair Key BigInteger";
        }
        field(14; Code20_Decimal; Code[20])
        {
            TableRelation = "MD RelPair Key Decimal";
        }
        field(15; Code20_Guid; Code[20])
        {
            TableRelation = "MD RelPair Key Guid";
        }
        field(16; Code20_Option; Code[20])
        {
            TableRelation = "MD RelPair Key Option";
        }
        field(17; Code20_Enum; Code[20])
        {
            TableRelation = "MD RelPair Key Enum";
        }
        field(18; Code20_Date; Code[20])
        {
            TableRelation = "MD RelPair Key Date";
        }
        field(19; Code20_DateTime; Code[20])
        {
            TableRelation = "MD RelPair Key DateTime";
        }
        field(20; Code20_Time; Code[20])
        {
            TableRelation = "MD RelPair Key Time";
        }
        field(21; Code20_Boolean; Code[20])
        {
            TableRelation = "MD RelPair Key Boolean";
        }
        field(22; Code20_RecordId; Code[20])
        {
            TableRelation = "MD RelPair Key RecordId";
        }
        field(23; Code20_TwoCodes; Code[20])
        {
            TableRelation = "MD RelPair Key TwoCodes";
        }
        field(24; Code20_IntegerCode; Code[20])
        {
            TableRelation = "MD RelPair Key IntegerCode";
        }
        field(25; Code20_ThreeCodes; Code[20])
        {
            TableRelation = "MD RelPair Key ThreeCodes";
        }
        field(26; Text50_Code20; Text[50])
        {
            TableRelation = "MD RelPair Key Code20";
        }
        field(27; Text50_Text50; Text[50])
        {
            TableRelation = "MD RelPair Key Text50";
        }
        field(28; Text50_Integer; Text[50])
        {
            TableRelation = "MD RelPair Key Integer";
        }
        field(29; Text50_BigInteger; Text[50])
        {
            TableRelation = "MD RelPair Key BigInteger";
        }
        field(30; Text50_Decimal; Text[50])
        {
            TableRelation = "MD RelPair Key Decimal";
        }
        field(31; Text50_Guid; Text[50])
        {
            TableRelation = "MD RelPair Key Guid";
        }
        field(32; Text50_Option; Text[50])
        {
            TableRelation = "MD RelPair Key Option";
        }
        field(33; Text50_Enum; Text[50])
        {
            TableRelation = "MD RelPair Key Enum";
        }
        field(34; Text50_Date; Text[50])
        {
            TableRelation = "MD RelPair Key Date";
        }
        field(35; Text50_DateTime; Text[50])
        {
            TableRelation = "MD RelPair Key DateTime";
        }
        field(36; Text50_Time; Text[50])
        {
            TableRelation = "MD RelPair Key Time";
        }
        field(37; Text50_Boolean; Text[50])
        {
            TableRelation = "MD RelPair Key Boolean";
        }
        field(38; Text50_RecordId; Text[50])
        {
            TableRelation = "MD RelPair Key RecordId";
        }
        field(39; Text50_TwoCodes; Text[50])
        {
            TableRelation = "MD RelPair Key TwoCodes";
        }
        field(40; Text50_IntegerCode; Text[50])
        {
            TableRelation = "MD RelPair Key IntegerCode";
        }
        field(41; Text50_ThreeCodes; Text[50])
        {
            TableRelation = "MD RelPair Key ThreeCodes";
        }
        field(42; RecordId_Code20; RecordId)
        {
            TableRelation = "MD RelPair Key Code20";
        }
        field(43; RecordId_Text50; RecordId)
        {
            TableRelation = "MD RelPair Key Text50";
        }
        field(44; RecordId_Integer; RecordId)
        {
            TableRelation = "MD RelPair Key Integer";
        }
        field(45; RecordId_BigInteger; RecordId)
        {
            TableRelation = "MD RelPair Key BigInteger";
        }
        field(46; RecordId_Decimal; RecordId)
        {
            TableRelation = "MD RelPair Key Decimal";
        }
        field(47; RecordId_Guid; RecordId)
        {
            TableRelation = "MD RelPair Key Guid";
        }
        field(48; RecordId_Option; RecordId)
        {
            TableRelation = "MD RelPair Key Option";
        }
        field(49; RecordId_Enum; RecordId)
        {
            TableRelation = "MD RelPair Key Enum";
        }
        field(50; RecordId_Date; RecordId)
        {
            TableRelation = "MD RelPair Key Date";
        }
        field(51; RecordId_DateTime; RecordId)
        {
            TableRelation = "MD RelPair Key DateTime";
        }
        field(52; RecordId_Time; RecordId)
        {
            TableRelation = "MD RelPair Key Time";
        }
        field(53; RecordId_Boolean; RecordId)
        {
            TableRelation = "MD RelPair Key Boolean";
        }
        field(54; RecordId_RecordId; RecordId)
        {
            TableRelation = "MD RelPair Key RecordId";
        }
        field(55; RecordId_TwoCodes; RecordId)
        {
            TableRelation = "MD RelPair Key TwoCodes";
        }
        field(56; RecordId_IntegerCode; RecordId)
        {
            TableRelation = "MD RelPair Key IntegerCode";
        }
        field(57; RecordId_ThreeCodes; RecordId)
        {
            TableRelation = "MD RelPair Key ThreeCodes";
        }
        field(58; DateFormula_Code20; DateFormula)
        {
            TableRelation = "MD RelPair Key Code20";
        }
        field(59; DateFormula_Text50; DateFormula)
        {
            TableRelation = "MD RelPair Key Text50";
        }
        field(60; DateFormula_Integer; DateFormula)
        {
            TableRelation = "MD RelPair Key Integer";
        }
        field(61; DateFormula_BigInteger; DateFormula)
        {
            TableRelation = "MD RelPair Key BigInteger";
        }
        field(62; DateFormula_Decimal; DateFormula)
        {
            TableRelation = "MD RelPair Key Decimal";
        }
        field(63; DateFormula_Guid; DateFormula)
        {
            TableRelation = "MD RelPair Key Guid";
        }
        field(64; DateFormula_Option; DateFormula)
        {
            TableRelation = "MD RelPair Key Option";
        }
        field(65; DateFormula_Enum; DateFormula)
        {
            TableRelation = "MD RelPair Key Enum";
        }
        field(66; DateFormula_Date; DateFormula)
        {
            TableRelation = "MD RelPair Key Date";
        }
        field(67; DateFormula_DateTime; DateFormula)
        {
            TableRelation = "MD RelPair Key DateTime";
        }
        field(68; DateFormula_Time; DateFormula)
        {
            TableRelation = "MD RelPair Key Time";
        }
        field(69; DateFormula_Boolean; DateFormula)
        {
            TableRelation = "MD RelPair Key Boolean";
        }
        field(70; DateFormula_RecordId; DateFormula)
        {
            TableRelation = "MD RelPair Key RecordId";
        }
        field(71; DateFormula_TwoCodes; DateFormula)
        {
            TableRelation = "MD RelPair Key TwoCodes";
        }
        field(72; DateFormula_IntegerCode; DateFormula)
        {
            TableRelation = "MD RelPair Key IntegerCode";
        }
        field(73; DateFormula_ThreeCodes; DateFormula)
        {
            TableRelation = "MD RelPair Key ThreeCodes";
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 59238 "MD RelPair Source Two"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(10; Integer_Code20; Integer)
        {
            TableRelation = "MD RelPair Key Code20";
        }
        field(11; Integer_Text50; Integer)
        {
            TableRelation = "MD RelPair Key Text50";
        }
        field(12; Integer_Integer; Integer)
        {
            TableRelation = "MD RelPair Key Integer";
        }
        field(13; Integer_BigInteger; Integer)
        {
            TableRelation = "MD RelPair Key BigInteger";
        }
        field(14; Integer_Decimal; Integer)
        {
            TableRelation = "MD RelPair Key Decimal";
        }
        field(15; Integer_Guid; Integer)
        {
            TableRelation = "MD RelPair Key Guid";
        }
        field(16; Integer_Option; Integer)
        {
            TableRelation = "MD RelPair Key Option";
        }
        field(17; Integer_Enum; Integer)
        {
            TableRelation = "MD RelPair Key Enum";
        }
        field(18; Integer_Date; Integer)
        {
            TableRelation = "MD RelPair Key Date";
        }
        field(19; Integer_DateTime; Integer)
        {
            TableRelation = "MD RelPair Key DateTime";
        }
        field(20; Integer_Time; Integer)
        {
            TableRelation = "MD RelPair Key Time";
        }
        field(21; Integer_Boolean; Integer)
        {
            TableRelation = "MD RelPair Key Boolean";
        }
        field(22; Integer_RecordId; Integer)
        {
            TableRelation = "MD RelPair Key RecordId";
        }
        field(23; Integer_TwoCodes; Integer)
        {
            TableRelation = "MD RelPair Key TwoCodes";
        }
        field(24; Integer_IntegerCode; Integer)
        {
            TableRelation = "MD RelPair Key IntegerCode";
        }
        field(25; Integer_ThreeCodes; Integer)
        {
            TableRelation = "MD RelPair Key ThreeCodes";
        }
        field(26; BigInteger_Code20; BigInteger)
        {
            TableRelation = "MD RelPair Key Code20";
        }
        field(27; BigInteger_Text50; BigInteger)
        {
            TableRelation = "MD RelPair Key Text50";
        }
        field(28; BigInteger_Integer; BigInteger)
        {
            TableRelation = "MD RelPair Key Integer";
        }
        field(29; BigInteger_BigInteger; BigInteger)
        {
            TableRelation = "MD RelPair Key BigInteger";
        }
        field(30; BigInteger_Decimal; BigInteger)
        {
            TableRelation = "MD RelPair Key Decimal";
        }
        field(31; BigInteger_Guid; BigInteger)
        {
            TableRelation = "MD RelPair Key Guid";
        }
        field(32; BigInteger_Option; BigInteger)
        {
            TableRelation = "MD RelPair Key Option";
        }
        field(33; BigInteger_Enum; BigInteger)
        {
            TableRelation = "MD RelPair Key Enum";
        }
        field(34; BigInteger_Date; BigInteger)
        {
            TableRelation = "MD RelPair Key Date";
        }
        field(35; BigInteger_DateTime; BigInteger)
        {
            TableRelation = "MD RelPair Key DateTime";
        }
        field(36; BigInteger_Time; BigInteger)
        {
            TableRelation = "MD RelPair Key Time";
        }
        field(37; BigInteger_Boolean; BigInteger)
        {
            TableRelation = "MD RelPair Key Boolean";
        }
        field(38; BigInteger_RecordId; BigInteger)
        {
            TableRelation = "MD RelPair Key RecordId";
        }
        field(39; BigInteger_TwoCodes; BigInteger)
        {
            TableRelation = "MD RelPair Key TwoCodes";
        }
        field(40; BigInteger_IntegerCode; BigInteger)
        {
            TableRelation = "MD RelPair Key IntegerCode";
        }
        field(41; BigInteger_ThreeCodes; BigInteger)
        {
            TableRelation = "MD RelPair Key ThreeCodes";
        }
        field(42; Decimal_Code20; Decimal)
        {
            TableRelation = "MD RelPair Key Code20";
        }
        field(43; Decimal_Text50; Decimal)
        {
            TableRelation = "MD RelPair Key Text50";
        }
        field(44; Decimal_Integer; Decimal)
        {
            TableRelation = "MD RelPair Key Integer";
        }
        field(45; Decimal_BigInteger; Decimal)
        {
            TableRelation = "MD RelPair Key BigInteger";
        }
        field(46; Decimal_Decimal; Decimal)
        {
            TableRelation = "MD RelPair Key Decimal";
        }
        field(47; Decimal_Guid; Decimal)
        {
            TableRelation = "MD RelPair Key Guid";
        }
        field(48; Decimal_Option; Decimal)
        {
            TableRelation = "MD RelPair Key Option";
        }
        field(49; Decimal_Enum; Decimal)
        {
            TableRelation = "MD RelPair Key Enum";
        }
        field(50; Decimal_Date; Decimal)
        {
            TableRelation = "MD RelPair Key Date";
        }
        field(51; Decimal_DateTime; Decimal)
        {
            TableRelation = "MD RelPair Key DateTime";
        }
        field(52; Decimal_Time; Decimal)
        {
            TableRelation = "MD RelPair Key Time";
        }
        field(53; Decimal_Boolean; Decimal)
        {
            TableRelation = "MD RelPair Key Boolean";
        }
        field(54; Decimal_RecordId; Decimal)
        {
            TableRelation = "MD RelPair Key RecordId";
        }
        field(55; Decimal_TwoCodes; Decimal)
        {
            TableRelation = "MD RelPair Key TwoCodes";
        }
        field(56; Decimal_IntegerCode; Decimal)
        {
            TableRelation = "MD RelPair Key IntegerCode";
        }
        field(57; Decimal_ThreeCodes; Decimal)
        {
            TableRelation = "MD RelPair Key ThreeCodes";
        }
        field(58; Guid_Code20; Guid)
        {
            TableRelation = "MD RelPair Key Code20";
        }
        field(59; Guid_Text50; Guid)
        {
            TableRelation = "MD RelPair Key Text50";
        }
        field(60; Guid_Integer; Guid)
        {
            TableRelation = "MD RelPair Key Integer";
        }
        field(61; Guid_BigInteger; Guid)
        {
            TableRelation = "MD RelPair Key BigInteger";
        }
        field(62; Guid_Decimal; Guid)
        {
            TableRelation = "MD RelPair Key Decimal";
        }
        field(63; Guid_Guid; Guid)
        {
            TableRelation = "MD RelPair Key Guid";
        }
        field(64; Guid_Option; Guid)
        {
            TableRelation = "MD RelPair Key Option";
        }
        field(65; Guid_Enum; Guid)
        {
            TableRelation = "MD RelPair Key Enum";
        }
        field(66; Guid_Date; Guid)
        {
            TableRelation = "MD RelPair Key Date";
        }
        field(67; Guid_DateTime; Guid)
        {
            TableRelation = "MD RelPair Key DateTime";
        }
        field(68; Guid_Time; Guid)
        {
            TableRelation = "MD RelPair Key Time";
        }
        field(69; Guid_Boolean; Guid)
        {
            TableRelation = "MD RelPair Key Boolean";
        }
        field(70; Guid_RecordId; Guid)
        {
            TableRelation = "MD RelPair Key RecordId";
        }
        field(71; Guid_TwoCodes; Guid)
        {
            TableRelation = "MD RelPair Key TwoCodes";
        }
        field(72; Guid_IntegerCode; Guid)
        {
            TableRelation = "MD RelPair Key IntegerCode";
        }
        field(73; Guid_ThreeCodes; Guid)
        {
            TableRelation = "MD RelPair Key ThreeCodes";
        }
        field(74; Option_Code20; Option)
        {
            OptionMembers = A,B;
            TableRelation = "MD RelPair Key Code20";
        }
        field(75; Option_Text50; Option)
        {
            OptionMembers = A,B;
            TableRelation = "MD RelPair Key Text50";
        }
        field(76; Option_Integer; Option)
        {
            OptionMembers = A,B;
            TableRelation = "MD RelPair Key Integer";
        }
        field(77; Option_BigInteger; Option)
        {
            OptionMembers = A,B;
            TableRelation = "MD RelPair Key BigInteger";
        }
        field(78; Option_Decimal; Option)
        {
            OptionMembers = A,B;
            TableRelation = "MD RelPair Key Decimal";
        }
        field(79; Option_Guid; Option)
        {
            OptionMembers = A,B;
            TableRelation = "MD RelPair Key Guid";
        }
        field(80; Option_Option; Option)
        {
            OptionMembers = A,B;
            TableRelation = "MD RelPair Key Option";
        }
        field(81; Option_Enum; Option)
        {
            OptionMembers = A,B;
            TableRelation = "MD RelPair Key Enum";
        }
        field(82; Option_Date; Option)
        {
            OptionMembers = A,B;
            TableRelation = "MD RelPair Key Date";
        }
        field(83; Option_DateTime; Option)
        {
            OptionMembers = A,B;
            TableRelation = "MD RelPair Key DateTime";
        }
        field(84; Option_Time; Option)
        {
            OptionMembers = A,B;
            TableRelation = "MD RelPair Key Time";
        }
        field(85; Option_Boolean; Option)
        {
            OptionMembers = A,B;
            TableRelation = "MD RelPair Key Boolean";
        }
        field(86; Option_RecordId; Option)
        {
            OptionMembers = A,B;
            TableRelation = "MD RelPair Key RecordId";
        }
        field(87; Option_TwoCodes; Option)
        {
            OptionMembers = A,B;
            TableRelation = "MD RelPair Key TwoCodes";
        }
        field(88; Option_IntegerCode; Option)
        {
            OptionMembers = A,B;
            TableRelation = "MD RelPair Key IntegerCode";
        }
        field(89; Option_ThreeCodes; Option)
        {
            OptionMembers = A,B;
            TableRelation = "MD RelPair Key ThreeCodes";
        }
        field(90; Enum_Code20; Enum "MD RelPair Kind")
        {
            TableRelation = "MD RelPair Key Code20";
        }
        field(91; Enum_Text50; Enum "MD RelPair Kind")
        {
            TableRelation = "MD RelPair Key Text50";
        }
        field(92; Enum_Integer; Enum "MD RelPair Kind")
        {
            TableRelation = "MD RelPair Key Integer";
        }
        field(93; Enum_BigInteger; Enum "MD RelPair Kind")
        {
            TableRelation = "MD RelPair Key BigInteger";
        }
        field(94; Enum_Decimal; Enum "MD RelPair Kind")
        {
            TableRelation = "MD RelPair Key Decimal";
        }
        field(95; Enum_Guid; Enum "MD RelPair Kind")
        {
            TableRelation = "MD RelPair Key Guid";
        }
        field(96; Enum_Option; Enum "MD RelPair Kind")
        {
            TableRelation = "MD RelPair Key Option";
        }
        field(97; Enum_Enum; Enum "MD RelPair Kind")
        {
            TableRelation = "MD RelPair Key Enum";
        }
        field(98; Enum_Date; Enum "MD RelPair Kind")
        {
            TableRelation = "MD RelPair Key Date";
        }
        field(99; Enum_DateTime; Enum "MD RelPair Kind")
        {
            TableRelation = "MD RelPair Key DateTime";
        }
        field(100; Enum_Time; Enum "MD RelPair Kind")
        {
            TableRelation = "MD RelPair Key Time";
        }
        field(101; Enum_Boolean; Enum "MD RelPair Kind")
        {
            TableRelation = "MD RelPair Key Boolean";
        }
        field(102; Enum_RecordId; Enum "MD RelPair Kind")
        {
            TableRelation = "MD RelPair Key RecordId";
        }
        field(103; Enum_TwoCodes; Enum "MD RelPair Kind")
        {
            TableRelation = "MD RelPair Key TwoCodes";
        }
        field(104; Enum_IntegerCode; Enum "MD RelPair Kind")
        {
            TableRelation = "MD RelPair Key IntegerCode";
        }
        field(105; Enum_ThreeCodes; Enum "MD RelPair Kind")
        {
            TableRelation = "MD RelPair Key ThreeCodes";
        }
        field(106; Date_Code20; Date)
        {
            TableRelation = "MD RelPair Key Code20";
        }
        field(107; Date_Text50; Date)
        {
            TableRelation = "MD RelPair Key Text50";
        }
        field(108; Date_Integer; Date)
        {
            TableRelation = "MD RelPair Key Integer";
        }
        field(109; Date_BigInteger; Date)
        {
            TableRelation = "MD RelPair Key BigInteger";
        }
        field(110; Date_Decimal; Date)
        {
            TableRelation = "MD RelPair Key Decimal";
        }
        field(111; Date_Guid; Date)
        {
            TableRelation = "MD RelPair Key Guid";
        }
        field(112; Date_Option; Date)
        {
            TableRelation = "MD RelPair Key Option";
        }
        field(113; Date_Enum; Date)
        {
            TableRelation = "MD RelPair Key Enum";
        }
        field(114; Date_Date; Date)
        {
            TableRelation = "MD RelPair Key Date";
        }
        field(115; Date_DateTime; Date)
        {
            TableRelation = "MD RelPair Key DateTime";
        }
        field(116; Date_Time; Date)
        {
            TableRelation = "MD RelPair Key Time";
        }
        field(117; Date_Boolean; Date)
        {
            TableRelation = "MD RelPair Key Boolean";
        }
        field(118; Date_RecordId; Date)
        {
            TableRelation = "MD RelPair Key RecordId";
        }
        field(119; Date_TwoCodes; Date)
        {
            TableRelation = "MD RelPair Key TwoCodes";
        }
        field(120; Date_IntegerCode; Date)
        {
            TableRelation = "MD RelPair Key IntegerCode";
        }
        field(121; Date_ThreeCodes; Date)
        {
            TableRelation = "MD RelPair Key ThreeCodes";
        }
        field(122; DateTime_Code20; DateTime)
        {
            TableRelation = "MD RelPair Key Code20";
        }
        field(123; DateTime_Text50; DateTime)
        {
            TableRelation = "MD RelPair Key Text50";
        }
        field(124; DateTime_Integer; DateTime)
        {
            TableRelation = "MD RelPair Key Integer";
        }
        field(125; DateTime_BigInteger; DateTime)
        {
            TableRelation = "MD RelPair Key BigInteger";
        }
        field(126; DateTime_Decimal; DateTime)
        {
            TableRelation = "MD RelPair Key Decimal";
        }
        field(127; DateTime_Guid; DateTime)
        {
            TableRelation = "MD RelPair Key Guid";
        }
        field(128; DateTime_Option; DateTime)
        {
            TableRelation = "MD RelPair Key Option";
        }
        field(129; DateTime_Enum; DateTime)
        {
            TableRelation = "MD RelPair Key Enum";
        }
        field(130; DateTime_Date; DateTime)
        {
            TableRelation = "MD RelPair Key Date";
        }
        field(131; DateTime_DateTime; DateTime)
        {
            TableRelation = "MD RelPair Key DateTime";
        }
        field(132; DateTime_Time; DateTime)
        {
            TableRelation = "MD RelPair Key Time";
        }
        field(133; DateTime_Boolean; DateTime)
        {
            TableRelation = "MD RelPair Key Boolean";
        }
        field(134; DateTime_RecordId; DateTime)
        {
            TableRelation = "MD RelPair Key RecordId";
        }
        field(135; DateTime_TwoCodes; DateTime)
        {
            TableRelation = "MD RelPair Key TwoCodes";
        }
        field(136; DateTime_IntegerCode; DateTime)
        {
            TableRelation = "MD RelPair Key IntegerCode";
        }
        field(137; DateTime_ThreeCodes; DateTime)
        {
            TableRelation = "MD RelPair Key ThreeCodes";
        }
        field(138; Time_Code20; Time)
        {
            TableRelation = "MD RelPair Key Code20";
        }
        field(139; Time_Text50; Time)
        {
            TableRelation = "MD RelPair Key Text50";
        }
        field(140; Time_Integer; Time)
        {
            TableRelation = "MD RelPair Key Integer";
        }
        field(141; Time_BigInteger; Time)
        {
            TableRelation = "MD RelPair Key BigInteger";
        }
        field(142; Time_Decimal; Time)
        {
            TableRelation = "MD RelPair Key Decimal";
        }
        field(143; Time_Guid; Time)
        {
            TableRelation = "MD RelPair Key Guid";
        }
        field(144; Time_Option; Time)
        {
            TableRelation = "MD RelPair Key Option";
        }
        field(145; Time_Enum; Time)
        {
            TableRelation = "MD RelPair Key Enum";
        }
        field(146; Time_Date; Time)
        {
            TableRelation = "MD RelPair Key Date";
        }
        field(147; Time_DateTime; Time)
        {
            TableRelation = "MD RelPair Key DateTime";
        }
        field(148; Time_Time; Time)
        {
            TableRelation = "MD RelPair Key Time";
        }
        field(149; Time_Boolean; Time)
        {
            TableRelation = "MD RelPair Key Boolean";
        }
        field(150; Time_RecordId; Time)
        {
            TableRelation = "MD RelPair Key RecordId";
        }
        field(151; Time_TwoCodes; Time)
        {
            TableRelation = "MD RelPair Key TwoCodes";
        }
        field(152; Time_IntegerCode; Time)
        {
            TableRelation = "MD RelPair Key IntegerCode";
        }
        field(153; Time_ThreeCodes; Time)
        {
            TableRelation = "MD RelPair Key ThreeCodes";
        }
        field(154; Boolean_Code20; Boolean)
        {
            TableRelation = "MD RelPair Key Code20";
        }
        field(155; Boolean_Text50; Boolean)
        {
            TableRelation = "MD RelPair Key Text50";
        }
        field(156; Boolean_Integer; Boolean)
        {
            TableRelation = "MD RelPair Key Integer";
        }
        field(157; Boolean_BigInteger; Boolean)
        {
            TableRelation = "MD RelPair Key BigInteger";
        }
        field(158; Boolean_Decimal; Boolean)
        {
            TableRelation = "MD RelPair Key Decimal";
        }
        field(159; Boolean_Guid; Boolean)
        {
            TableRelation = "MD RelPair Key Guid";
        }
        field(160; Boolean_Option; Boolean)
        {
            TableRelation = "MD RelPair Key Option";
        }
        field(161; Boolean_Enum; Boolean)
        {
            TableRelation = "MD RelPair Key Enum";
        }
        field(162; Boolean_Date; Boolean)
        {
            TableRelation = "MD RelPair Key Date";
        }
        field(163; Boolean_DateTime; Boolean)
        {
            TableRelation = "MD RelPair Key DateTime";
        }
        field(164; Boolean_Time; Boolean)
        {
            TableRelation = "MD RelPair Key Time";
        }
        field(165; Boolean_Boolean; Boolean)
        {
            TableRelation = "MD RelPair Key Boolean";
        }
        field(166; Boolean_RecordId; Boolean)
        {
            TableRelation = "MD RelPair Key RecordId";
        }
        field(167; Boolean_TwoCodes; Boolean)
        {
            TableRelation = "MD RelPair Key TwoCodes";
        }
        field(168; Boolean_IntegerCode; Boolean)
        {
            TableRelation = "MD RelPair Key IntegerCode";
        }
        field(169; Boolean_ThreeCodes; Boolean)
        {
            TableRelation = "MD RelPair Key ThreeCodes";
        }
        field(170; Duration_Code20; Duration)
        {
            TableRelation = "MD RelPair Key Code20";
        }
        field(171; Duration_Text50; Duration)
        {
            TableRelation = "MD RelPair Key Text50";
        }
        field(172; Duration_Integer; Duration)
        {
            TableRelation = "MD RelPair Key Integer";
        }
        field(173; Duration_BigInteger; Duration)
        {
            TableRelation = "MD RelPair Key BigInteger";
        }
        field(174; Duration_Decimal; Duration)
        {
            TableRelation = "MD RelPair Key Decimal";
        }
        field(175; Duration_Guid; Duration)
        {
            TableRelation = "MD RelPair Key Guid";
        }
        field(176; Duration_Option; Duration)
        {
            TableRelation = "MD RelPair Key Option";
        }
        field(177; Duration_Enum; Duration)
        {
            TableRelation = "MD RelPair Key Enum";
        }
        field(178; Duration_Date; Duration)
        {
            TableRelation = "MD RelPair Key Date";
        }
        field(179; Duration_DateTime; Duration)
        {
            TableRelation = "MD RelPair Key DateTime";
        }
        field(180; Duration_Time; Duration)
        {
            TableRelation = "MD RelPair Key Time";
        }
        field(181; Duration_Boolean; Duration)
        {
            TableRelation = "MD RelPair Key Boolean";
        }
        field(182; Duration_RecordId; Duration)
        {
            TableRelation = "MD RelPair Key RecordId";
        }
        field(183; Duration_TwoCodes; Duration)
        {
            TableRelation = "MD RelPair Key TwoCodes";
        }
        field(184; Duration_IntegerCode; Duration)
        {
            TableRelation = "MD RelPair Key IntegerCode";
        }
        field(185; Duration_ThreeCodes; Duration)
        {
            TableRelation = "MD RelPair Key ThreeCodes";
        }
        field(186; Media_Code20; Media)
        {
            TableRelation = "MD RelPair Key Code20";
        }
        field(187; Media_Text50; Media)
        {
            TableRelation = "MD RelPair Key Text50";
        }
        field(188; Media_Integer; Media)
        {
            TableRelation = "MD RelPair Key Integer";
        }
        field(189; Media_BigInteger; Media)
        {
            TableRelation = "MD RelPair Key BigInteger";
        }
        field(190; Media_Decimal; Media)
        {
            TableRelation = "MD RelPair Key Decimal";
        }
        field(191; Media_Guid; Media)
        {
            TableRelation = "MD RelPair Key Guid";
        }
        field(192; Media_Option; Media)
        {
            TableRelation = "MD RelPair Key Option";
        }
        field(193; Media_Enum; Media)
        {
            TableRelation = "MD RelPair Key Enum";
        }
        field(194; Media_Date; Media)
        {
            TableRelation = "MD RelPair Key Date";
        }
        field(195; Media_DateTime; Media)
        {
            TableRelation = "MD RelPair Key DateTime";
        }
        field(196; Media_Time; Media)
        {
            TableRelation = "MD RelPair Key Time";
        }
        field(197; Media_Boolean; Media)
        {
            TableRelation = "MD RelPair Key Boolean";
        }
        field(198; Media_RecordId; Media)
        {
            TableRelation = "MD RelPair Key RecordId";
        }
        field(199; Media_TwoCodes; Media)
        {
            TableRelation = "MD RelPair Key TwoCodes";
        }
        field(200; Media_IntegerCode; Media)
        {
            TableRelation = "MD RelPair Key IntegerCode";
        }
        field(201; Media_ThreeCodes; Media)
        {
            TableRelation = "MD RelPair Key ThreeCodes";
        }
        field(202; MediaSet_Code20; MediaSet)
        {
            TableRelation = "MD RelPair Key Code20";
        }
        field(203; MediaSet_Text50; MediaSet)
        {
            TableRelation = "MD RelPair Key Text50";
        }
        field(204; MediaSet_Integer; MediaSet)
        {
            TableRelation = "MD RelPair Key Integer";
        }
        field(205; MediaSet_BigInteger; MediaSet)
        {
            TableRelation = "MD RelPair Key BigInteger";
        }
        field(206; MediaSet_Decimal; MediaSet)
        {
            TableRelation = "MD RelPair Key Decimal";
        }
        field(207; MediaSet_Guid; MediaSet)
        {
            TableRelation = "MD RelPair Key Guid";
        }
        field(208; MediaSet_Option; MediaSet)
        {
            TableRelation = "MD RelPair Key Option";
        }
        field(209; MediaSet_Enum; MediaSet)
        {
            TableRelation = "MD RelPair Key Enum";
        }
        field(210; MediaSet_Date; MediaSet)
        {
            TableRelation = "MD RelPair Key Date";
        }
        field(211; MediaSet_DateTime; MediaSet)
        {
            TableRelation = "MD RelPair Key DateTime";
        }
        field(212; MediaSet_Time; MediaSet)
        {
            TableRelation = "MD RelPair Key Time";
        }
        field(213; MediaSet_Boolean; MediaSet)
        {
            TableRelation = "MD RelPair Key Boolean";
        }
        field(214; MediaSet_RecordId; MediaSet)
        {
            TableRelation = "MD RelPair Key RecordId";
        }
        field(215; MediaSet_TwoCodes; MediaSet)
        {
            TableRelation = "MD RelPair Key TwoCodes";
        }
        field(216; MediaSet_IntegerCode; MediaSet)
        {
            TableRelation = "MD RelPair Key IntegerCode";
        }
        field(217; MediaSet_ThreeCodes; MediaSet)
        {
            TableRelation = "MD RelPair Key ThreeCodes";
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 59240 "MD RelPair Target"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Kind; Option)
        {
            OptionMembers = A,B;
        }
        field(3; "Group Code"; Code[20]) { }
        field(4; Amount; Integer) { }
        field(5; Blocked; Boolean) { }
        field(6; Description; Text[50]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 59239 "MD RelPair Shapes"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Kind; Option)
        {
            OptionMembers = A,B;
        }
        field(3; Grp; Code[20]) { }
        field(4; Qty; Integer) { }
        field(5; Flag; Boolean) { }
        field(6; Info; Text[50]) { }
        field(7; Place; Option)
        {
            OptionMembers = A," ",B;
        }
        field(8; Moment; DateTime) { }
        field(10; Where_Four; Code[20])
        {
            TableRelation = "MD RelPair Target" where(Kind = const(A), "Group Code" = const('X'), Amount = const(1), Blocked = const(false));
        }
        field(11; Where_FiveMixed; Code[20])
        {
            TableRelation = "MD RelPair Target" where(Kind = const(A), "Group Code" = filter('A*|B*'), Amount = filter(1 .. 9), Blocked = const(false), Description = field(Info));
        }
        field(12; Where_FiveField; Code[20])
        {
            TableRelation = "MD RelPair Target" where(Kind = field(Kind), "Group Code" = field(Grp), Amount = field(Qty), Blocked = field(Flag), Description = field(Info));
        }
        field(13; Where_SixWithKeyField; Code[20])
        {
            TableRelation = "MD RelPair Target" where(Kind = const(A), "Group Code" = filter('A*|B*'), Amount = filter(1 .. 9), Blocked = const(false), Description = field(Info), "Code" = filter('A*'));
        }
        field(14; Where_FourNamed; Code[20])
        {
            TableRelation = "MD RelPair Target"."Code" where(Kind = const(A), "Group Code" = const('X'), Amount = const(1), Blocked = const(false));
        }
        field(15; Where_VendorFour; Code[20])
        {
            TableRelation = Vendor where("Country/Region Code" = const('XX'), "Language Code" = const('YY'), "Currency Code" = filter('A*|B*'), "Vendor Posting Group" = field(Grp));
        }
        field(16; FlowFilter_Plain; Code[20])
        {
            TableRelation = if (Kind = filter(A)) Vendor;
            FieldClass = FlowFilter;
        }
        field(17; FlowFilter_Named; Code[20])
        {
            TableRelation = if (Kind = filter(A)) Vendor."No.";
            FieldClass = FlowFilter;
        }
        field(18; FlowFilter_Else; Code[20])
        {
            TableRelation = if (Kind = filter(A)) Vendor else "MD RelPair Target";
            FieldClass = FlowFilter;
        }
        field(19; FlowFilter_OneConst; Code[20])
        {
            TableRelation = if (Kind = const(A)) Vendor;
            FieldClass = FlowFilter;
        }
        field(20; BranchWhere_WhereConst; Code[20])
        {
            TableRelation = if (Kind = filter(A)) "MD RelPair Target" where("Group Code" = const('X'));
        }
        field(21; BranchWhere_WhereFilter; Code[20])
        {
            TableRelation = if (Kind = filter(A)) "MD RelPair Target" where("Group Code" = filter('A*|B*'));
        }
        field(22; BranchWhere_WhereField; Code[20])
        {
            TableRelation = if (Kind = filter(A)) "MD RelPair Target" where("Group Code" = field(Grp));
        }
        field(23; BranchWhere_WhereThree; Code[20])
        {
            TableRelation = if (Kind = filter(A)) "MD RelPair Target" where(Kind = const(A), "Group Code" = filter('A*'), Description = field(Info));
        }
        field(24; BranchWhere_WhereNamed; Code[20])
        {
            TableRelation = if (Kind = filter(A)) "MD RelPair Target"."Code" where("Group Code" = field(Grp));
        }
        field(25; BranchWhere_WhereElse; Code[20])
        {
            TableRelation = if (Kind = filter(A)) "MD RelPair Target" where("Group Code" = filter('A*')) else Vendor where("Currency Code" = field(Grp));
        }
        field(26; BranchWhere_ConstWhereFilter; Code[20])
        {
            TableRelation = if (Kind = const(A)) "MD RelPair Target" where("Group Code" = filter('A*'));
        }
        field(27; ConstBranch_BlankSecond; Code[20])
        {
            TableRelation = if (Place = const(" ")) Vendor;
        }
        field(28; ConstBranch_BlankSecondNamed; Code[20])
        {
            TableRelation = if (Place = const(" ")) Vendor."No.";
        }
        field(29; ConstBranch_BlankSecondWhere; Code[20])
        {
            TableRelation = if (Place = const(" ")) "MD RelPair Target" where("Group Code" = const('X'));
        }
        field(30; ConstBranch_DateTime; Code[20])
        {
            TableRelation = if (Moment = const(0DT)) Vendor;
        }
        field(31; ModifyWhere_BareWhereConst; Code[20]) { }
        field(32; ModifyWhere_BareWhereFilter; Code[20]) { }
        field(33; ModifyWhere_BareWhereField; Code[20]) { }
        field(34; ModifyWhere_BareWhereFour; Code[20]) { }
        field(35; ModifyWhere_BareWhereNamed; Code[20]) { }
        field(36; ModifyWhere_VendorThenWhere; Code[20])
        {
            TableRelation = Vendor;
        }
        field(37; ModifyWhere_WhereThenVendor; Code[20])
        {
            TableRelation = "MD RelPair Target" where("Group Code" = field(Grp));
        }
        field(38; ModifyFilter_BareToPlain; Code[20]) { }
        field(39; ModifyFilter_BareToNamed; Code[20]) { }
        field(40; ModifyFilter_BareToElse; Code[20]) { }
        field(41; ModifyFilter_BareToWhere; Code[20]) { }
        field(42; ModifyFilter_CustomerToPlain; Code[20])
        {
            TableRelation = Customer;
        }
        field(43; ModifyFilter_CustomerToNamed; Code[20])
        {
            TableRelation = Customer;
        }
        field(44; ModifyFilter_CustomerToElse; Code[20])
        {
            TableRelation = Customer;
        }
        field(45; ModifyFilter_FilterToCustomer; Code[20])
        {
            TableRelation = if (Kind = filter(A)) Vendor;
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 59241 "MD RelPair Shapes Ext" extends "MD RelPair Shapes"
{
    fields
    {
        modify(ModifyWhere_BareWhereConst)
        {
            TableRelation = "MD RelPair Target" where("Group Code" = const('X'));
        }
        modify(ModifyWhere_BareWhereFilter)
        {
            TableRelation = "MD RelPair Target" where("Group Code" = filter('A*'));
        }
        modify(ModifyWhere_BareWhereField)
        {
            TableRelation = "MD RelPair Target" where("Group Code" = field(Grp));
        }
        modify(ModifyWhere_BareWhereFour)
        {
            TableRelation = "MD RelPair Target" where(Kind = const(A), "Group Code" = const('X'), Amount = const(1), Blocked = const(false));
        }
        modify(ModifyWhere_BareWhereNamed)
        {
            TableRelation = "MD RelPair Target"."Code" where("Group Code" = field(Grp));
        }
        modify(ModifyWhere_VendorThenWhere)
        {
            TableRelation = "MD RelPair Target" where("Group Code" = field(Grp));
        }
        modify(ModifyWhere_WhereThenVendor)
        {
            TableRelation = Vendor;
        }
        modify(ModifyFilter_BareToPlain)
        {
            TableRelation = if (Kind = filter(A)) Vendor;
        }
        modify(ModifyFilter_BareToNamed)
        {
            TableRelation = if (Kind = filter(A)) Vendor."No.";
        }
        modify(ModifyFilter_BareToElse)
        {
            TableRelation = if (Kind = filter(A)) Vendor else "MD RelPair Target";
        }
        modify(ModifyFilter_BareToWhere)
        {
            TableRelation = if (Kind = filter(A)) "MD RelPair Target" where("Group Code" = field(Grp));
        }
        modify(ModifyFilter_CustomerToPlain)
        {
            TableRelation = if (Kind = filter(A)) Vendor;
        }
        modify(ModifyFilter_CustomerToNamed)
        {
            TableRelation = if (Kind = filter(A)) Vendor."No.";
        }
        modify(ModifyFilter_CustomerToElse)
        {
            TableRelation = if (Kind = filter(A)) Vendor else "MD RelPair Target";
        }
        modify(ModifyFilter_FilterToCustomer)
        {
            TableRelation = Customer;
        }
        field(59239; ExtOwn_Plain; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = if (Kind = filter(A)) Vendor;
        }
        field(59240; ExtOwn_Named; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = if (Kind = filter(A)) Vendor."No.";
        }
        field(59241; ExtOwn_Else; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = if (Kind = filter(A)) Vendor else "MD RelPair Target";
        }
        field(59242; ExtOwn_OneConst; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = if (Kind = const(A)) Vendor;
        }
        // Control of FieldTable_ExtensionFilter: a plain relation in the same table extension.
        field(59243; ExtOwn_Control; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = Vendor;
        }
    }
}

tableextension 59242 "MD RelPair Item Category Ext" extends "Item Category"
{
    fields
    {
        field(59250; "MD RelPair Plain"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = if (Description = filter('A*')) Vendor;
        }
        field(59251; "MD RelPair Named"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = if (Description = filter('A*')) Vendor."No.";
        }
        field(59252; "MD RelPair Else"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = if (Description = filter('A*')) Vendor else "MD RelPair Target";
        }
        field(59253; "MD RelPair OneConst"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = if (Description = const('A')) Vendor;
        }
        field(59254; "MD RelPair Where"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = if (Description = filter('A*')) "MD RelPair Target" where("Group Code" = field(Code));
        }
        // Control of FieldTable_ExtensionFilter: a plain relation in the same table extension.
        field(59255; "MD RelPair Control"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = Vendor;
        }
    }
}

table 59243 "MD RelPair Removed Key"
{
    DataClassification = SystemMetadata;
    ObsoleteState = Removed;
    ObsoleteReason = 'the property is under test';
    ObsoleteTag = '1.0';

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; "Group Code"; Code[20]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 59244 "MD RelPair Pending Source"
{
    DataClassification = SystemMetadata;
    ObsoleteState = Pending;
    ObsoleteReason = 'the property is under test';
    ObsoleteTag = '1.0';

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Kind; Option)
        {
            OptionMembers = A,B;
        }
        field(3; Grp; Code[20]) { }
        field(10; Vendor; Code[20])
        {
            TableRelation = Vendor;
        }
        field(11; VendorNamed; Code[20])
        {
            TableRelation = Vendor."No.";
        }
        field(12; Own; Code[20])
        {
            TableRelation = "MD RelPair Target";
        }
        field(13; OwnWhere; Code[20])
        {
            TableRelation = "MD RelPair Target" where("Group Code" = field(Grp));
        }
        field(14; Conditional; Code[20])
        {
            TableRelation = if (Kind = const(A)) Vendor else "MD RelPair Target";
        }
        field(15; Itself; Code[20])
        {
            TableRelation = "MD RelPair Pending Source";
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 59245 "MD RelPair Removed Source"
{
    DataClassification = SystemMetadata;
    ObsoleteState = Removed;
    ObsoleteReason = 'the property is under test';
    ObsoleteTag = '1.0';

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Kind; Option)
        {
            OptionMembers = A,B;
        }
        field(3; Grp; Code[20]) { }
        field(10; Vendor; Code[20])
        {
            TableRelation = Vendor;
        }
        field(11; VendorNamed; Code[20])
        {
            TableRelation = Vendor."No.";
        }
        field(12; Own; Code[20])
        {
            TableRelation = "MD RelPair Target";
        }
        field(13; OwnWhere; Code[20])
        {
            TableRelation = "MD RelPair Target" where("Group Code" = field(Grp));
        }
        field(14; Conditional; Code[20])
        {
            TableRelation = if (Kind = const(A)) Vendor else "MD RelPair Target";
        }
        field(15; OntoRemoved; Code[20])
        {
            TableRelation = "MD RelPair Removed Key";
        }
        field(16; OntoRemovedWhere; Code[20])
        {
            TableRelation = "MD RelPair Removed Key" where("Group Code" = field(Grp));
        }
        field(17; OntoRemovedNamed; Code[20])
        {
            TableRelation = "MD RelPair Removed Key"."Code";
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 59246 "MD RelPair Removed Fields"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Grp; Code[20]) { }
        field(10; OntoRemoved; Code[20])
        {
            TableRelation = "MD RelPair Removed Key";
            ObsoleteState = Removed;
            ObsoleteReason = 'the property is under test';
            ObsoleteTag = '1.0';
        }
        field(11; OntoRemovedWhere; Code[20])
        {
            TableRelation = "MD RelPair Removed Key" where("Group Code" = field(Grp));
            ObsoleteState = Removed;
            ObsoleteReason = 'the property is under test';
            ObsoleteTag = '1.0';
        }
        field(12; OntoRemovedNamed; Code[20])
        {
            TableRelation = "MD RelPair Removed Key"."Code";
            ObsoleteState = Removed;
            ObsoleteReason = 'the property is under test';
            ObsoleteTag = '1.0';
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 59248 "MD RelPair Type Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // The Field row of one field, as RelationTableNo/RelationFieldNo.
    local procedure ObserveRelation(var Observer: Codeunit "Probe Observer"; Cell: Text; TableNo: Integer; FieldNo: Integer)
    var
        FieldRec: Record Field;
    begin
        if FieldRec.Get(TableNo, FieldNo) then
            Observer.Observe(Cell, Format(FieldRec.RelationTableNo) + '/' + Format(FieldRec.RelationFieldNo))
        else
            Observer.Observe(Cell, 'no row');
    end;

    // Code[20] onto each of the 16 keys.
    [Test]
    procedure FieldTable_Type_Code20()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'code20_code20', Database::"MD RelPair Source One", 10);
        ObserveRelation(Observer, 'code20_text50', Database::"MD RelPair Source One", 11);
        ObserveRelation(Observer, 'code20_integer', Database::"MD RelPair Source One", 12);
        ObserveRelation(Observer, 'code20_biginteger', Database::"MD RelPair Source One", 13);
        ObserveRelation(Observer, 'code20_decimal', Database::"MD RelPair Source One", 14);
        ObserveRelation(Observer, 'code20_guid', Database::"MD RelPair Source One", 15);
        ObserveRelation(Observer, 'code20_option', Database::"MD RelPair Source One", 16);
        ObserveRelation(Observer, 'code20_enum', Database::"MD RelPair Source One", 17);
        ObserveRelation(Observer, 'code20_date', Database::"MD RelPair Source One", 18);
        ObserveRelation(Observer, 'code20_datetime', Database::"MD RelPair Source One", 19);
        ObserveRelation(Observer, 'code20_time', Database::"MD RelPair Source One", 20);
        ObserveRelation(Observer, 'code20_boolean', Database::"MD RelPair Source One", 21);
        ObserveRelation(Observer, 'code20_recordid', Database::"MD RelPair Source One", 22);
        ObserveRelation(Observer, 'code20_twocodes', Database::"MD RelPair Source One", 23);
        ObserveRelation(Observer, 'code20_integercode', Database::"MD RelPair Source One", 24);
        ObserveRelation(Observer, 'code20_threecodes', Database::"MD RelPair Source One", 25);
        Observer.Expect('code20_code20', '59221/0');
        Observer.Expect('code20_text50', '59222/0');
        Observer.Expect('code20_integer', '59223/0');
        Observer.Expect('code20_biginteger', '59224/0');
        Observer.Expect('code20_decimal', '59225/0');
        Observer.Expect('code20_guid', '59226/0');
        Observer.Expect('code20_option', '59227/0');
        Observer.Expect('code20_enum', '59228/0');
        Observer.Expect('code20_date', '59229/0');
        Observer.Expect('code20_datetime', '59230/0');
        Observer.Expect('code20_time', '59231/0');
        Observer.Expect('code20_boolean', '59232/0');
        Observer.Expect('code20_recordid', '59233/0');
        Observer.Expect('code20_twocodes', '59234/0');
        Observer.Expect('code20_integercode', '59235/0');
        Observer.Expect('code20_threecodes', '59236/0');
        Observer.Verify();
    end;

    // Text[50] onto each of the 16 keys.
    [Test]
    procedure FieldTable_Type_Text50()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'text50_code20', Database::"MD RelPair Source One", 26);
        ObserveRelation(Observer, 'text50_text50', Database::"MD RelPair Source One", 27);
        ObserveRelation(Observer, 'text50_integer', Database::"MD RelPair Source One", 28);
        ObserveRelation(Observer, 'text50_biginteger', Database::"MD RelPair Source One", 29);
        ObserveRelation(Observer, 'text50_decimal', Database::"MD RelPair Source One", 30);
        ObserveRelation(Observer, 'text50_guid', Database::"MD RelPair Source One", 31);
        ObserveRelation(Observer, 'text50_option', Database::"MD RelPair Source One", 32);
        ObserveRelation(Observer, 'text50_enum', Database::"MD RelPair Source One", 33);
        ObserveRelation(Observer, 'text50_date', Database::"MD RelPair Source One", 34);
        ObserveRelation(Observer, 'text50_datetime', Database::"MD RelPair Source One", 35);
        ObserveRelation(Observer, 'text50_time', Database::"MD RelPair Source One", 36);
        ObserveRelation(Observer, 'text50_boolean', Database::"MD RelPair Source One", 37);
        ObserveRelation(Observer, 'text50_recordid', Database::"MD RelPair Source One", 38);
        ObserveRelation(Observer, 'text50_twocodes', Database::"MD RelPair Source One", 39);
        ObserveRelation(Observer, 'text50_integercode', Database::"MD RelPair Source One", 40);
        ObserveRelation(Observer, 'text50_threecodes', Database::"MD RelPair Source One", 41);
        Observer.Expect('text50_code20', '59221/0');
        Observer.Expect('text50_text50', '59222/0');
        Observer.Expect('text50_integer', '59223/0');
        Observer.Expect('text50_biginteger', '59224/0');
        Observer.Expect('text50_decimal', '59225/0');
        Observer.Expect('text50_guid', '59226/0');
        Observer.Expect('text50_option', '59227/0');
        Observer.Expect('text50_enum', '59228/0');
        Observer.Expect('text50_date', '59229/0');
        Observer.Expect('text50_datetime', '59230/0');
        Observer.Expect('text50_time', '59231/0');
        Observer.Expect('text50_boolean', '59232/0');
        Observer.Expect('text50_recordid', '59233/0');
        Observer.Expect('text50_twocodes', '59234/0');
        Observer.Expect('text50_integercode', '59235/0');
        Observer.Expect('text50_threecodes', '59236/0');
        Observer.Verify();
    end;

    // Integer onto each of the 16 keys.
    [Test]
    procedure FieldTable_Type_Integer()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'integer_code20', Database::"MD RelPair Source Two", 10);
        ObserveRelation(Observer, 'integer_text50', Database::"MD RelPair Source Two", 11);
        ObserveRelation(Observer, 'integer_integer', Database::"MD RelPair Source Two", 12);
        ObserveRelation(Observer, 'integer_biginteger', Database::"MD RelPair Source Two", 13);
        ObserveRelation(Observer, 'integer_decimal', Database::"MD RelPair Source Two", 14);
        ObserveRelation(Observer, 'integer_guid', Database::"MD RelPair Source Two", 15);
        ObserveRelation(Observer, 'integer_option', Database::"MD RelPair Source Two", 16);
        ObserveRelation(Observer, 'integer_enum', Database::"MD RelPair Source Two", 17);
        ObserveRelation(Observer, 'integer_date', Database::"MD RelPair Source Two", 18);
        ObserveRelation(Observer, 'integer_datetime', Database::"MD RelPair Source Two", 19);
        ObserveRelation(Observer, 'integer_time', Database::"MD RelPair Source Two", 20);
        ObserveRelation(Observer, 'integer_boolean', Database::"MD RelPair Source Two", 21);
        ObserveRelation(Observer, 'integer_recordid', Database::"MD RelPair Source Two", 22);
        ObserveRelation(Observer, 'integer_twocodes', Database::"MD RelPair Source Two", 23);
        ObserveRelation(Observer, 'integer_integercode', Database::"MD RelPair Source Two", 24);
        ObserveRelation(Observer, 'integer_threecodes', Database::"MD RelPair Source Two", 25);
        Observer.Expect('integer_code20', '59221/0');
        Observer.Expect('integer_text50', '59222/0');
        Observer.Expect('integer_integer', '59223/0');
        Observer.Expect('integer_biginteger', '59224/0');
        Observer.Expect('integer_decimal', '59225/0');
        Observer.Expect('integer_guid', '59226/0');
        Observer.Expect('integer_option', '59227/0');
        Observer.Expect('integer_enum', '59228/0');
        Observer.Expect('integer_date', '59229/0');
        Observer.Expect('integer_datetime', '59230/0');
        Observer.Expect('integer_time', '59231/0');
        Observer.Expect('integer_boolean', '59232/0');
        Observer.Expect('integer_recordid', '59233/0');
        Observer.Expect('integer_twocodes', '59234/0');
        Observer.Expect('integer_integercode', '59235/0');
        Observer.Expect('integer_threecodes', '59236/0');
        Observer.Verify();
    end;

    // BigInteger onto each of the 16 keys.
    [Test]
    procedure FieldTable_Type_BigInteger()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'biginteger_code20', Database::"MD RelPair Source Two", 26);
        ObserveRelation(Observer, 'biginteger_text50', Database::"MD RelPair Source Two", 27);
        ObserveRelation(Observer, 'biginteger_integer', Database::"MD RelPair Source Two", 28);
        ObserveRelation(Observer, 'biginteger_biginteger', Database::"MD RelPair Source Two", 29);
        ObserveRelation(Observer, 'biginteger_decimal', Database::"MD RelPair Source Two", 30);
        ObserveRelation(Observer, 'biginteger_guid', Database::"MD RelPair Source Two", 31);
        ObserveRelation(Observer, 'biginteger_option', Database::"MD RelPair Source Two", 32);
        ObserveRelation(Observer, 'biginteger_enum', Database::"MD RelPair Source Two", 33);
        ObserveRelation(Observer, 'biginteger_date', Database::"MD RelPair Source Two", 34);
        ObserveRelation(Observer, 'biginteger_datetime', Database::"MD RelPair Source Two", 35);
        ObserveRelation(Observer, 'biginteger_time', Database::"MD RelPair Source Two", 36);
        ObserveRelation(Observer, 'biginteger_boolean', Database::"MD RelPair Source Two", 37);
        ObserveRelation(Observer, 'biginteger_recordid', Database::"MD RelPair Source Two", 38);
        ObserveRelation(Observer, 'biginteger_twocodes', Database::"MD RelPair Source Two", 39);
        ObserveRelation(Observer, 'biginteger_integercode', Database::"MD RelPair Source Two", 40);
        ObserveRelation(Observer, 'biginteger_threecodes', Database::"MD RelPair Source Two", 41);
        Observer.Expect('biginteger_code20', '59221/0');
        Observer.Expect('biginteger_text50', '59222/0');
        Observer.Expect('biginteger_integer', '59223/0');
        Observer.Expect('biginteger_biginteger', '59224/0');
        Observer.Expect('biginteger_decimal', '59225/0');
        Observer.Expect('biginteger_guid', '59226/0');
        Observer.Expect('biginteger_option', '59227/0');
        Observer.Expect('biginteger_enum', '59228/0');
        Observer.Expect('biginteger_date', '59229/0');
        Observer.Expect('biginteger_datetime', '59230/0');
        Observer.Expect('biginteger_time', '59231/0');
        Observer.Expect('biginteger_boolean', '59232/0');
        Observer.Expect('biginteger_recordid', '59233/0');
        Observer.Expect('biginteger_twocodes', '59234/0');
        Observer.Expect('biginteger_integercode', '59235/0');
        Observer.Expect('biginteger_threecodes', '59236/0');
        Observer.Verify();
    end;

    // Decimal onto each of the 16 keys.
    [Test]
    procedure FieldTable_Type_Decimal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'decimal_code20', Database::"MD RelPair Source Two", 42);
        ObserveRelation(Observer, 'decimal_text50', Database::"MD RelPair Source Two", 43);
        ObserveRelation(Observer, 'decimal_integer', Database::"MD RelPair Source Two", 44);
        ObserveRelation(Observer, 'decimal_biginteger', Database::"MD RelPair Source Two", 45);
        ObserveRelation(Observer, 'decimal_decimal', Database::"MD RelPair Source Two", 46);
        ObserveRelation(Observer, 'decimal_guid', Database::"MD RelPair Source Two", 47);
        ObserveRelation(Observer, 'decimal_option', Database::"MD RelPair Source Two", 48);
        ObserveRelation(Observer, 'decimal_enum', Database::"MD RelPair Source Two", 49);
        ObserveRelation(Observer, 'decimal_date', Database::"MD RelPair Source Two", 50);
        ObserveRelation(Observer, 'decimal_datetime', Database::"MD RelPair Source Two", 51);
        ObserveRelation(Observer, 'decimal_time', Database::"MD RelPair Source Two", 52);
        ObserveRelation(Observer, 'decimal_boolean', Database::"MD RelPair Source Two", 53);
        ObserveRelation(Observer, 'decimal_recordid', Database::"MD RelPair Source Two", 54);
        ObserveRelation(Observer, 'decimal_twocodes', Database::"MD RelPair Source Two", 55);
        ObserveRelation(Observer, 'decimal_integercode', Database::"MD RelPair Source Two", 56);
        ObserveRelation(Observer, 'decimal_threecodes', Database::"MD RelPair Source Two", 57);
        Observer.Expect('decimal_code20', '59221/0');
        Observer.Expect('decimal_text50', '59222/0');
        Observer.Expect('decimal_integer', '59223/0');
        Observer.Expect('decimal_biginteger', '59224/0');
        Observer.Expect('decimal_decimal', '59225/0');
        Observer.Expect('decimal_guid', '59226/0');
        Observer.Expect('decimal_option', '59227/0');
        Observer.Expect('decimal_enum', '59228/0');
        Observer.Expect('decimal_date', '59229/0');
        Observer.Expect('decimal_datetime', '59230/0');
        Observer.Expect('decimal_time', '59231/0');
        Observer.Expect('decimal_boolean', '59232/0');
        Observer.Expect('decimal_recordid', '59233/0');
        Observer.Expect('decimal_twocodes', '59234/0');
        Observer.Expect('decimal_integercode', '59235/0');
        Observer.Expect('decimal_threecodes', '59236/0');
        Observer.Verify();
    end;

    // Guid onto each of the 16 keys.
    [Test]
    procedure FieldTable_Type_Guid()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'guid_code20', Database::"MD RelPair Source Two", 58);
        ObserveRelation(Observer, 'guid_text50', Database::"MD RelPair Source Two", 59);
        ObserveRelation(Observer, 'guid_integer', Database::"MD RelPair Source Two", 60);
        ObserveRelation(Observer, 'guid_biginteger', Database::"MD RelPair Source Two", 61);
        ObserveRelation(Observer, 'guid_decimal', Database::"MD RelPair Source Two", 62);
        ObserveRelation(Observer, 'guid_guid', Database::"MD RelPair Source Two", 63);
        ObserveRelation(Observer, 'guid_option', Database::"MD RelPair Source Two", 64);
        ObserveRelation(Observer, 'guid_enum', Database::"MD RelPair Source Two", 65);
        ObserveRelation(Observer, 'guid_date', Database::"MD RelPair Source Two", 66);
        ObserveRelation(Observer, 'guid_datetime', Database::"MD RelPair Source Two", 67);
        ObserveRelation(Observer, 'guid_time', Database::"MD RelPair Source Two", 68);
        ObserveRelation(Observer, 'guid_boolean', Database::"MD RelPair Source Two", 69);
        ObserveRelation(Observer, 'guid_recordid', Database::"MD RelPair Source Two", 70);
        ObserveRelation(Observer, 'guid_twocodes', Database::"MD RelPair Source Two", 71);
        ObserveRelation(Observer, 'guid_integercode', Database::"MD RelPair Source Two", 72);
        ObserveRelation(Observer, 'guid_threecodes', Database::"MD RelPair Source Two", 73);
        Observer.Expect('guid_code20', '59221/0');
        Observer.Expect('guid_text50', '59222/0');
        Observer.Expect('guid_integer', '59223/0');
        Observer.Expect('guid_biginteger', '59224/0');
        Observer.Expect('guid_decimal', '59225/0');
        Observer.Expect('guid_guid', '59226/0');
        Observer.Expect('guid_option', '59227/0');
        Observer.Expect('guid_enum', '59228/0');
        Observer.Expect('guid_date', '59229/0');
        Observer.Expect('guid_datetime', '59230/0');
        Observer.Expect('guid_time', '59231/0');
        Observer.Expect('guid_boolean', '59232/0');
        Observer.Expect('guid_recordid', '59233/0');
        Observer.Expect('guid_twocodes', '59234/0');
        Observer.Expect('guid_integercode', '59235/0');
        Observer.Expect('guid_threecodes', '59236/0');
        Observer.Verify();
    end;

    // Option onto each of the 16 keys.
    [Test]
    procedure FieldTable_Type_Option()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'option_code20', Database::"MD RelPair Source Two", 74);
        ObserveRelation(Observer, 'option_text50', Database::"MD RelPair Source Two", 75);
        ObserveRelation(Observer, 'option_integer', Database::"MD RelPair Source Two", 76);
        ObserveRelation(Observer, 'option_biginteger', Database::"MD RelPair Source Two", 77);
        ObserveRelation(Observer, 'option_decimal', Database::"MD RelPair Source Two", 78);
        ObserveRelation(Observer, 'option_guid', Database::"MD RelPair Source Two", 79);
        ObserveRelation(Observer, 'option_option', Database::"MD RelPair Source Two", 80);
        ObserveRelation(Observer, 'option_enum', Database::"MD RelPair Source Two", 81);
        ObserveRelation(Observer, 'option_date', Database::"MD RelPair Source Two", 82);
        ObserveRelation(Observer, 'option_datetime', Database::"MD RelPair Source Two", 83);
        ObserveRelation(Observer, 'option_time', Database::"MD RelPair Source Two", 84);
        ObserveRelation(Observer, 'option_boolean', Database::"MD RelPair Source Two", 85);
        ObserveRelation(Observer, 'option_recordid', Database::"MD RelPair Source Two", 86);
        ObserveRelation(Observer, 'option_twocodes', Database::"MD RelPair Source Two", 87);
        ObserveRelation(Observer, 'option_integercode', Database::"MD RelPair Source Two", 88);
        ObserveRelation(Observer, 'option_threecodes', Database::"MD RelPair Source Two", 89);
        Observer.Expect('option_code20', '59221/0');
        Observer.Expect('option_text50', '59222/0');
        Observer.Expect('option_integer', '59223/0');
        Observer.Expect('option_biginteger', '59224/0');
        Observer.Expect('option_decimal', '59225/0');
        Observer.Expect('option_guid', '59226/0');
        Observer.Expect('option_option', '59227/0');
        Observer.Expect('option_enum', '59228/0');
        Observer.Expect('option_date', '59229/0');
        Observer.Expect('option_datetime', '59230/0');
        Observer.Expect('option_time', '59231/0');
        Observer.Expect('option_boolean', '59232/0');
        Observer.Expect('option_recordid', '59233/0');
        Observer.Expect('option_twocodes', '59234/0');
        Observer.Expect('option_integercode', '59235/0');
        Observer.Expect('option_threecodes', '59236/0');
        Observer.Verify();
    end;

    // Enum "MD RelPair Kind" onto each of the 16 keys.
    [Test]
    procedure FieldTable_Type_Enum()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'enum_code20', Database::"MD RelPair Source Two", 90);
        ObserveRelation(Observer, 'enum_text50', Database::"MD RelPair Source Two", 91);
        ObserveRelation(Observer, 'enum_integer', Database::"MD RelPair Source Two", 92);
        ObserveRelation(Observer, 'enum_biginteger', Database::"MD RelPair Source Two", 93);
        ObserveRelation(Observer, 'enum_decimal', Database::"MD RelPair Source Two", 94);
        ObserveRelation(Observer, 'enum_guid', Database::"MD RelPair Source Two", 95);
        ObserveRelation(Observer, 'enum_option', Database::"MD RelPair Source Two", 96);
        ObserveRelation(Observer, 'enum_enum', Database::"MD RelPair Source Two", 97);
        ObserveRelation(Observer, 'enum_date', Database::"MD RelPair Source Two", 98);
        ObserveRelation(Observer, 'enum_datetime', Database::"MD RelPair Source Two", 99);
        ObserveRelation(Observer, 'enum_time', Database::"MD RelPair Source Two", 100);
        ObserveRelation(Observer, 'enum_boolean', Database::"MD RelPair Source Two", 101);
        ObserveRelation(Observer, 'enum_recordid', Database::"MD RelPair Source Two", 102);
        ObserveRelation(Observer, 'enum_twocodes', Database::"MD RelPair Source Two", 103);
        ObserveRelation(Observer, 'enum_integercode', Database::"MD RelPair Source Two", 104);
        ObserveRelation(Observer, 'enum_threecodes', Database::"MD RelPair Source Two", 105);
        Observer.Expect('enum_code20', '59221/0');
        Observer.Expect('enum_text50', '59222/0');
        Observer.Expect('enum_integer', '59223/0');
        Observer.Expect('enum_biginteger', '59224/0');
        Observer.Expect('enum_decimal', '59225/0');
        Observer.Expect('enum_guid', '59226/0');
        Observer.Expect('enum_option', '59227/0');
        Observer.Expect('enum_enum', '59228/0');
        Observer.Expect('enum_date', '59229/0');
        Observer.Expect('enum_datetime', '59230/0');
        Observer.Expect('enum_time', '59231/0');
        Observer.Expect('enum_boolean', '59232/0');
        Observer.Expect('enum_recordid', '59233/0');
        Observer.Expect('enum_twocodes', '59234/0');
        Observer.Expect('enum_integercode', '59235/0');
        Observer.Expect('enum_threecodes', '59236/0');
        Observer.Verify();
    end;

    // Date onto each of the 16 keys.
    [Test]
    procedure FieldTable_Type_Date()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'date_code20', Database::"MD RelPair Source Two", 106);
        ObserveRelation(Observer, 'date_text50', Database::"MD RelPair Source Two", 107);
        ObserveRelation(Observer, 'date_integer', Database::"MD RelPair Source Two", 108);
        ObserveRelation(Observer, 'date_biginteger', Database::"MD RelPair Source Two", 109);
        ObserveRelation(Observer, 'date_decimal', Database::"MD RelPair Source Two", 110);
        ObserveRelation(Observer, 'date_guid', Database::"MD RelPair Source Two", 111);
        ObserveRelation(Observer, 'date_option', Database::"MD RelPair Source Two", 112);
        ObserveRelation(Observer, 'date_enum', Database::"MD RelPair Source Two", 113);
        ObserveRelation(Observer, 'date_date', Database::"MD RelPair Source Two", 114);
        ObserveRelation(Observer, 'date_datetime', Database::"MD RelPair Source Two", 115);
        ObserveRelation(Observer, 'date_time', Database::"MD RelPair Source Two", 116);
        ObserveRelation(Observer, 'date_boolean', Database::"MD RelPair Source Two", 117);
        ObserveRelation(Observer, 'date_recordid', Database::"MD RelPair Source Two", 118);
        ObserveRelation(Observer, 'date_twocodes', Database::"MD RelPair Source Two", 119);
        ObserveRelation(Observer, 'date_integercode', Database::"MD RelPair Source Two", 120);
        ObserveRelation(Observer, 'date_threecodes', Database::"MD RelPair Source Two", 121);
        Observer.Expect('date_code20', '59221/0');
        Observer.Expect('date_text50', '59222/0');
        Observer.Expect('date_integer', '59223/0');
        Observer.Expect('date_biginteger', '59224/0');
        Observer.Expect('date_decimal', '59225/0');
        Observer.Expect('date_guid', '59226/0');
        Observer.Expect('date_option', '59227/0');
        Observer.Expect('date_enum', '59228/0');
        Observer.Expect('date_date', '59229/0');
        Observer.Expect('date_datetime', '59230/0');
        Observer.Expect('date_time', '59231/0');
        Observer.Expect('date_boolean', '59232/0');
        Observer.Expect('date_recordid', '59233/0');
        Observer.Expect('date_twocodes', '59234/0');
        Observer.Expect('date_integercode', '59235/0');
        Observer.Expect('date_threecodes', '59236/0');
        Observer.Verify();
    end;

    // DateTime onto each of the 16 keys.
    [Test]
    procedure FieldTable_Type_DateTime()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'datetime_code20', Database::"MD RelPair Source Two", 122);
        ObserveRelation(Observer, 'datetime_text50', Database::"MD RelPair Source Two", 123);
        ObserveRelation(Observer, 'datetime_integer', Database::"MD RelPair Source Two", 124);
        ObserveRelation(Observer, 'datetime_biginteger', Database::"MD RelPair Source Two", 125);
        ObserveRelation(Observer, 'datetime_decimal', Database::"MD RelPair Source Two", 126);
        ObserveRelation(Observer, 'datetime_guid', Database::"MD RelPair Source Two", 127);
        ObserveRelation(Observer, 'datetime_option', Database::"MD RelPair Source Two", 128);
        ObserveRelation(Observer, 'datetime_enum', Database::"MD RelPair Source Two", 129);
        ObserveRelation(Observer, 'datetime_date', Database::"MD RelPair Source Two", 130);
        ObserveRelation(Observer, 'datetime_datetime', Database::"MD RelPair Source Two", 131);
        ObserveRelation(Observer, 'datetime_time', Database::"MD RelPair Source Two", 132);
        ObserveRelation(Observer, 'datetime_boolean', Database::"MD RelPair Source Two", 133);
        ObserveRelation(Observer, 'datetime_recordid', Database::"MD RelPair Source Two", 134);
        ObserveRelation(Observer, 'datetime_twocodes', Database::"MD RelPair Source Two", 135);
        ObserveRelation(Observer, 'datetime_integercode', Database::"MD RelPair Source Two", 136);
        ObserveRelation(Observer, 'datetime_threecodes', Database::"MD RelPair Source Two", 137);
        Observer.Expect('datetime_code20', '59221/0');
        Observer.Expect('datetime_text50', '59222/0');
        Observer.Expect('datetime_integer', '59223/0');
        Observer.Expect('datetime_biginteger', '59224/0');
        Observer.Expect('datetime_decimal', '59225/0');
        Observer.Expect('datetime_guid', '59226/0');
        Observer.Expect('datetime_option', '59227/0');
        Observer.Expect('datetime_enum', '59228/0');
        Observer.Expect('datetime_date', '59229/0');
        Observer.Expect('datetime_datetime', '59230/0');
        Observer.Expect('datetime_time', '59231/0');
        Observer.Expect('datetime_boolean', '59232/0');
        Observer.Expect('datetime_recordid', '59233/0');
        Observer.Expect('datetime_twocodes', '59234/0');
        Observer.Expect('datetime_integercode', '59235/0');
        Observer.Expect('datetime_threecodes', '59236/0');
        Observer.Verify();
    end;

    // Time onto each of the 16 keys.
    [Test]
    procedure FieldTable_Type_Time()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'time_code20', Database::"MD RelPair Source Two", 138);
        ObserveRelation(Observer, 'time_text50', Database::"MD RelPair Source Two", 139);
        ObserveRelation(Observer, 'time_integer', Database::"MD RelPair Source Two", 140);
        ObserveRelation(Observer, 'time_biginteger', Database::"MD RelPair Source Two", 141);
        ObserveRelation(Observer, 'time_decimal', Database::"MD RelPair Source Two", 142);
        ObserveRelation(Observer, 'time_guid', Database::"MD RelPair Source Two", 143);
        ObserveRelation(Observer, 'time_option', Database::"MD RelPair Source Two", 144);
        ObserveRelation(Observer, 'time_enum', Database::"MD RelPair Source Two", 145);
        ObserveRelation(Observer, 'time_date', Database::"MD RelPair Source Two", 146);
        ObserveRelation(Observer, 'time_datetime', Database::"MD RelPair Source Two", 147);
        ObserveRelation(Observer, 'time_time', Database::"MD RelPair Source Two", 148);
        ObserveRelation(Observer, 'time_boolean', Database::"MD RelPair Source Two", 149);
        ObserveRelation(Observer, 'time_recordid', Database::"MD RelPair Source Two", 150);
        ObserveRelation(Observer, 'time_twocodes', Database::"MD RelPair Source Two", 151);
        ObserveRelation(Observer, 'time_integercode', Database::"MD RelPair Source Two", 152);
        ObserveRelation(Observer, 'time_threecodes', Database::"MD RelPair Source Two", 153);
        Observer.Expect('time_code20', '59221/0');
        Observer.Expect('time_text50', '59222/0');
        Observer.Expect('time_integer', '59223/0');
        Observer.Expect('time_biginteger', '59224/0');
        Observer.Expect('time_decimal', '59225/0');
        Observer.Expect('time_guid', '59226/0');
        Observer.Expect('time_option', '59227/0');
        Observer.Expect('time_enum', '59228/0');
        Observer.Expect('time_date', '59229/0');
        Observer.Expect('time_datetime', '59230/0');
        Observer.Expect('time_time', '59231/0');
        Observer.Expect('time_boolean', '59232/0');
        Observer.Expect('time_recordid', '59233/0');
        Observer.Expect('time_twocodes', '59234/0');
        Observer.Expect('time_integercode', '59235/0');
        Observer.Expect('time_threecodes', '59236/0');
        Observer.Verify();
    end;

    // Boolean onto each of the 16 keys.
    [Test]
    procedure FieldTable_Type_Boolean()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'boolean_code20', Database::"MD RelPair Source Two", 154);
        ObserveRelation(Observer, 'boolean_text50', Database::"MD RelPair Source Two", 155);
        ObserveRelation(Observer, 'boolean_integer', Database::"MD RelPair Source Two", 156);
        ObserveRelation(Observer, 'boolean_biginteger', Database::"MD RelPair Source Two", 157);
        ObserveRelation(Observer, 'boolean_decimal', Database::"MD RelPair Source Two", 158);
        ObserveRelation(Observer, 'boolean_guid', Database::"MD RelPair Source Two", 159);
        ObserveRelation(Observer, 'boolean_option', Database::"MD RelPair Source Two", 160);
        ObserveRelation(Observer, 'boolean_enum', Database::"MD RelPair Source Two", 161);
        ObserveRelation(Observer, 'boolean_date', Database::"MD RelPair Source Two", 162);
        ObserveRelation(Observer, 'boolean_datetime', Database::"MD RelPair Source Two", 163);
        ObserveRelation(Observer, 'boolean_time', Database::"MD RelPair Source Two", 164);
        ObserveRelation(Observer, 'boolean_boolean', Database::"MD RelPair Source Two", 165);
        ObserveRelation(Observer, 'boolean_recordid', Database::"MD RelPair Source Two", 166);
        ObserveRelation(Observer, 'boolean_twocodes', Database::"MD RelPair Source Two", 167);
        ObserveRelation(Observer, 'boolean_integercode', Database::"MD RelPair Source Two", 168);
        ObserveRelation(Observer, 'boolean_threecodes', Database::"MD RelPair Source Two", 169);
        Observer.Expect('boolean_code20', '59221/0');
        Observer.Expect('boolean_text50', '59222/0');
        Observer.Expect('boolean_integer', '59223/0');
        Observer.Expect('boolean_biginteger', '59224/0');
        Observer.Expect('boolean_decimal', '59225/0');
        Observer.Expect('boolean_guid', '59226/0');
        Observer.Expect('boolean_option', '59227/0');
        Observer.Expect('boolean_enum', '59228/0');
        Observer.Expect('boolean_date', '59229/0');
        Observer.Expect('boolean_datetime', '59230/0');
        Observer.Expect('boolean_time', '59231/0');
        Observer.Expect('boolean_boolean', '59232/0');
        Observer.Expect('boolean_recordid', '59233/0');
        Observer.Expect('boolean_twocodes', '59234/0');
        Observer.Expect('boolean_integercode', '59235/0');
        Observer.Expect('boolean_threecodes', '59236/0');
        Observer.Verify();
    end;

    // RecordId onto each of the 16 keys.
    [Test]
    procedure FieldTable_Type_RecordId()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'recordid_code20', Database::"MD RelPair Source One", 42);
        ObserveRelation(Observer, 'recordid_text50', Database::"MD RelPair Source One", 43);
        ObserveRelation(Observer, 'recordid_integer', Database::"MD RelPair Source One", 44);
        ObserveRelation(Observer, 'recordid_biginteger', Database::"MD RelPair Source One", 45);
        ObserveRelation(Observer, 'recordid_decimal', Database::"MD RelPair Source One", 46);
        ObserveRelation(Observer, 'recordid_guid', Database::"MD RelPair Source One", 47);
        ObserveRelation(Observer, 'recordid_option', Database::"MD RelPair Source One", 48);
        ObserveRelation(Observer, 'recordid_enum', Database::"MD RelPair Source One", 49);
        ObserveRelation(Observer, 'recordid_date', Database::"MD RelPair Source One", 50);
        ObserveRelation(Observer, 'recordid_datetime', Database::"MD RelPair Source One", 51);
        ObserveRelation(Observer, 'recordid_time', Database::"MD RelPair Source One", 52);
        ObserveRelation(Observer, 'recordid_boolean', Database::"MD RelPair Source One", 53);
        ObserveRelation(Observer, 'recordid_recordid', Database::"MD RelPair Source One", 54);
        ObserveRelation(Observer, 'recordid_twocodes', Database::"MD RelPair Source One", 55);
        ObserveRelation(Observer, 'recordid_integercode', Database::"MD RelPair Source One", 56);
        ObserveRelation(Observer, 'recordid_threecodes', Database::"MD RelPair Source One", 57);
        Observer.Expect('recordid_code20', '59221/0');
        Observer.Expect('recordid_text50', '59222/0');
        Observer.Expect('recordid_integer', '59223/0');
        Observer.Expect('recordid_biginteger', '59224/0');
        Observer.Expect('recordid_decimal', '59225/0');
        Observer.Expect('recordid_guid', '59226/0');
        Observer.Expect('recordid_option', '59227/0');
        Observer.Expect('recordid_enum', '59228/0');
        Observer.Expect('recordid_date', '59229/0');
        Observer.Expect('recordid_datetime', '59230/0');
        Observer.Expect('recordid_time', '59231/0');
        Observer.Expect('recordid_boolean', '59232/0');
        Observer.Expect('recordid_recordid', '59233/0');
        Observer.Expect('recordid_twocodes', '59234/0');
        Observer.Expect('recordid_integercode', '59235/0');
        Observer.Expect('recordid_threecodes', '59236/0');
        Observer.Verify();
    end;

    // Duration onto each of the 16 keys.
    [Test]
    procedure FieldTable_Type_Duration()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'duration_code20', Database::"MD RelPair Source Two", 170);
        ObserveRelation(Observer, 'duration_text50', Database::"MD RelPair Source Two", 171);
        ObserveRelation(Observer, 'duration_integer', Database::"MD RelPair Source Two", 172);
        ObserveRelation(Observer, 'duration_biginteger', Database::"MD RelPair Source Two", 173);
        ObserveRelation(Observer, 'duration_decimal', Database::"MD RelPair Source Two", 174);
        ObserveRelation(Observer, 'duration_guid', Database::"MD RelPair Source Two", 175);
        ObserveRelation(Observer, 'duration_option', Database::"MD RelPair Source Two", 176);
        ObserveRelation(Observer, 'duration_enum', Database::"MD RelPair Source Two", 177);
        ObserveRelation(Observer, 'duration_date', Database::"MD RelPair Source Two", 178);
        ObserveRelation(Observer, 'duration_datetime', Database::"MD RelPair Source Two", 179);
        ObserveRelation(Observer, 'duration_time', Database::"MD RelPair Source Two", 180);
        ObserveRelation(Observer, 'duration_boolean', Database::"MD RelPair Source Two", 181);
        ObserveRelation(Observer, 'duration_recordid', Database::"MD RelPair Source Two", 182);
        ObserveRelation(Observer, 'duration_twocodes', Database::"MD RelPair Source Two", 183);
        ObserveRelation(Observer, 'duration_integercode', Database::"MD RelPair Source Two", 184);
        ObserveRelation(Observer, 'duration_threecodes', Database::"MD RelPair Source Two", 185);
        Observer.Expect('duration_code20', '59221/0');
        Observer.Expect('duration_text50', '59222/0');
        Observer.Expect('duration_integer', '59223/0');
        Observer.Expect('duration_biginteger', '59224/0');
        Observer.Expect('duration_decimal', '59225/0');
        Observer.Expect('duration_guid', '59226/0');
        Observer.Expect('duration_option', '59227/0');
        Observer.Expect('duration_enum', '59228/0');
        Observer.Expect('duration_date', '59229/0');
        Observer.Expect('duration_datetime', '59230/0');
        Observer.Expect('duration_time', '59231/0');
        Observer.Expect('duration_boolean', '59232/0');
        Observer.Expect('duration_recordid', '59233/0');
        Observer.Expect('duration_twocodes', '59234/0');
        Observer.Expect('duration_integercode', '59235/0');
        Observer.Expect('duration_threecodes', '59236/0');
        Observer.Verify();
    end;

    // DateFormula onto each of the 16 keys.
    [Test]
    procedure FieldTable_Type_DateFormula()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'dateformula_code20', Database::"MD RelPair Source One", 58);
        ObserveRelation(Observer, 'dateformula_text50', Database::"MD RelPair Source One", 59);
        ObserveRelation(Observer, 'dateformula_integer', Database::"MD RelPair Source One", 60);
        ObserveRelation(Observer, 'dateformula_biginteger', Database::"MD RelPair Source One", 61);
        ObserveRelation(Observer, 'dateformula_decimal', Database::"MD RelPair Source One", 62);
        ObserveRelation(Observer, 'dateformula_guid', Database::"MD RelPair Source One", 63);
        ObserveRelation(Observer, 'dateformula_option', Database::"MD RelPair Source One", 64);
        ObserveRelation(Observer, 'dateformula_enum', Database::"MD RelPair Source One", 65);
        ObserveRelation(Observer, 'dateformula_date', Database::"MD RelPair Source One", 66);
        ObserveRelation(Observer, 'dateformula_datetime', Database::"MD RelPair Source One", 67);
        ObserveRelation(Observer, 'dateformula_time', Database::"MD RelPair Source One", 68);
        ObserveRelation(Observer, 'dateformula_boolean', Database::"MD RelPair Source One", 69);
        ObserveRelation(Observer, 'dateformula_recordid', Database::"MD RelPair Source One", 70);
        ObserveRelation(Observer, 'dateformula_twocodes', Database::"MD RelPair Source One", 71);
        ObserveRelation(Observer, 'dateformula_integercode', Database::"MD RelPair Source One", 72);
        ObserveRelation(Observer, 'dateformula_threecodes', Database::"MD RelPair Source One", 73);
        Observer.Expect('dateformula_code20', '59221/0');
        Observer.Expect('dateformula_text50', '59222/0');
        Observer.Expect('dateformula_integer', '59223/0');
        Observer.Expect('dateformula_biginteger', '59224/0');
        Observer.Expect('dateformula_decimal', '59225/0');
        Observer.Expect('dateformula_guid', '59226/0');
        Observer.Expect('dateformula_option', '59227/0');
        Observer.Expect('dateformula_enum', '59228/0');
        Observer.Expect('dateformula_date', '59229/0');
        Observer.Expect('dateformula_datetime', '59230/0');
        Observer.Expect('dateformula_time', '59231/0');
        Observer.Expect('dateformula_boolean', '59232/0');
        Observer.Expect('dateformula_recordid', '59233/0');
        Observer.Expect('dateformula_twocodes', '59234/0');
        Observer.Expect('dateformula_integercode', '59235/0');
        Observer.Expect('dateformula_threecodes', '59236/0');
        Observer.Verify();
    end;

    // Media onto each of the 16 keys.
    [Test]
    procedure FieldTable_Type_Media()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'media_code20', Database::"MD RelPair Source Two", 186);
        ObserveRelation(Observer, 'media_text50', Database::"MD RelPair Source Two", 187);
        ObserveRelation(Observer, 'media_integer', Database::"MD RelPair Source Two", 188);
        ObserveRelation(Observer, 'media_biginteger', Database::"MD RelPair Source Two", 189);
        ObserveRelation(Observer, 'media_decimal', Database::"MD RelPair Source Two", 190);
        ObserveRelation(Observer, 'media_guid', Database::"MD RelPair Source Two", 191);
        ObserveRelation(Observer, 'media_option', Database::"MD RelPair Source Two", 192);
        ObserveRelation(Observer, 'media_enum', Database::"MD RelPair Source Two", 193);
        ObserveRelation(Observer, 'media_date', Database::"MD RelPair Source Two", 194);
        ObserveRelation(Observer, 'media_datetime', Database::"MD RelPair Source Two", 195);
        ObserveRelation(Observer, 'media_time', Database::"MD RelPair Source Two", 196);
        ObserveRelation(Observer, 'media_boolean', Database::"MD RelPair Source Two", 197);
        ObserveRelation(Observer, 'media_recordid', Database::"MD RelPair Source Two", 198);
        ObserveRelation(Observer, 'media_twocodes', Database::"MD RelPair Source Two", 199);
        ObserveRelation(Observer, 'media_integercode', Database::"MD RelPair Source Two", 200);
        ObserveRelation(Observer, 'media_threecodes', Database::"MD RelPair Source Two", 201);
        Observer.Expect('media_code20', '59221/0');
        Observer.Expect('media_text50', '59222/0');
        Observer.Expect('media_integer', '59223/0');
        Observer.Expect('media_biginteger', '59224/0');
        Observer.Expect('media_decimal', '59225/0');
        Observer.Expect('media_guid', '59226/0');
        Observer.Expect('media_option', '59227/0');
        Observer.Expect('media_enum', '59228/0');
        Observer.Expect('media_date', '59229/0');
        Observer.Expect('media_datetime', '59230/0');
        Observer.Expect('media_time', '59231/0');
        Observer.Expect('media_boolean', '59232/0');
        Observer.Expect('media_recordid', '59233/0');
        Observer.Expect('media_twocodes', '59234/0');
        Observer.Expect('media_integercode', '59235/0');
        Observer.Expect('media_threecodes', '59236/0');
        Observer.Verify();
    end;

    // MediaSet onto each of the 16 keys.
    [Test]
    procedure FieldTable_Type_MediaSet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'mediaset_code20', Database::"MD RelPair Source Two", 202);
        ObserveRelation(Observer, 'mediaset_text50', Database::"MD RelPair Source Two", 203);
        ObserveRelation(Observer, 'mediaset_integer', Database::"MD RelPair Source Two", 204);
        ObserveRelation(Observer, 'mediaset_biginteger', Database::"MD RelPair Source Two", 205);
        ObserveRelation(Observer, 'mediaset_decimal', Database::"MD RelPair Source Two", 206);
        ObserveRelation(Observer, 'mediaset_guid', Database::"MD RelPair Source Two", 207);
        ObserveRelation(Observer, 'mediaset_option', Database::"MD RelPair Source Two", 208);
        ObserveRelation(Observer, 'mediaset_enum', Database::"MD RelPair Source Two", 209);
        ObserveRelation(Observer, 'mediaset_date', Database::"MD RelPair Source Two", 210);
        ObserveRelation(Observer, 'mediaset_datetime', Database::"MD RelPair Source Two", 211);
        ObserveRelation(Observer, 'mediaset_time', Database::"MD RelPair Source Two", 212);
        ObserveRelation(Observer, 'mediaset_boolean', Database::"MD RelPair Source Two", 213);
        ObserveRelation(Observer, 'mediaset_recordid', Database::"MD RelPair Source Two", 214);
        ObserveRelation(Observer, 'mediaset_twocodes', Database::"MD RelPair Source Two", 215);
        ObserveRelation(Observer, 'mediaset_integercode', Database::"MD RelPair Source Two", 216);
        ObserveRelation(Observer, 'mediaset_threecodes', Database::"MD RelPair Source Two", 217);
        Observer.Expect('mediaset_code20', '59221/0');
        Observer.Expect('mediaset_text50', '59222/0');
        Observer.Expect('mediaset_integer', '59223/0');
        Observer.Expect('mediaset_biginteger', '59224/0');
        Observer.Expect('mediaset_decimal', '59225/0');
        Observer.Expect('mediaset_guid', '59226/0');
        Observer.Expect('mediaset_option', '59227/0');
        Observer.Expect('mediaset_enum', '59228/0');
        Observer.Expect('mediaset_date', '59229/0');
        Observer.Expect('mediaset_datetime', '59230/0');
        Observer.Expect('mediaset_time', '59231/0');
        Observer.Expect('mediaset_boolean', '59232/0');
        Observer.Expect('mediaset_recordid', '59233/0');
        Observer.Expect('mediaset_twocodes', '59234/0');
        Observer.Expect('mediaset_integercode', '59235/0');
        Observer.Expect('mediaset_threecodes', '59236/0');
        Observer.Verify();
    end;
}

codeunit 59249 "MD RelPair Shape Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // The Field row of one field, as RelationTableNo/RelationFieldNo.
    local procedure ObserveRelation(var Observer: Codeunit "Probe Observer"; Cell: Text; TableNo: Integer; FieldNo: Integer)
    var
        FieldRec: Record Field;
    begin
        if FieldRec.Get(TableNo, FieldNo) then
            Observer.Observe(Cell, Format(FieldRec.RelationTableNo) + '/' + Format(FieldRec.RelationFieldNo))
        else
            Observer.Observe(Cell, 'no row');
    end;

    // Where() with four, five and six conditions; one that names the field, and one onto Vendor.
    [Test]
    procedure FieldTable_Where()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'where_four', Database::"MD RelPair Shapes", 10);
        ObserveRelation(Observer, 'where_fivemixed', Database::"MD RelPair Shapes", 11);
        ObserveRelation(Observer, 'where_fivefield', Database::"MD RelPair Shapes", 12);
        ObserveRelation(Observer, 'where_sixwithkeyfield', Database::"MD RelPair Shapes", 13);
        ObserveRelation(Observer, 'where_fournamed', Database::"MD RelPair Shapes", 14);
        ObserveRelation(Observer, 'where_vendorfour', Database::"MD RelPair Shapes", 15);
        Observer.Expect('where_four', '59240/0');
        Observer.Expect('where_fivemixed', '59240/0');
        Observer.Expect('where_fivefield', '59240/0');
        Observer.Expect('where_sixwithkeyfield', '59240/0');
        Observer.Expect('where_fournamed', '59240/1');
        Observer.Expect('where_vendorfour', '23/0');
        Observer.Verify();
    end;

    // A FlowFilter field with one if branch: a filter condition, plain, with a named field and with an else; a const condition (control).
    [Test]
    procedure FieldTable_FlowFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'flowfilter_plain', Database::"MD RelPair Shapes", 16);
        ObserveRelation(Observer, 'flowfilter_named', Database::"MD RelPair Shapes", 17);
        ObserveRelation(Observer, 'flowfilter_else', Database::"MD RelPair Shapes", 18);
        ObserveRelation(Observer, 'flowfilter_oneconst', Database::"MD RelPair Shapes", 19);
        // Control: a field of the same table with a relation reads non-zero here (where_four, FieldTable_Where).
        ObserveRelation(Observer, 'flowfilter_control', Database::"MD RelPair Shapes", 10);
        Observer.Expect('flowfilter_plain', '0/0');
        Observer.Expect('flowfilter_named', '0/0');
        Observer.Expect('flowfilter_else', '0/0');
        Observer.Expect('flowfilter_oneconst', '0/0');
        Observer.Expect('flowfilter_control', '59240/0');
        Observer.Verify();
    end;

    // An if branch with a const condition on the blank member of an Option that is not its first member, and on a DateTime field.
    [Test]
    procedure FieldTable_ConstBranch()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'constbranch_blanksecond', Database::"MD RelPair Shapes", 27);
        ObserveRelation(Observer, 'constbranch_blanksecondnamed', Database::"MD RelPair Shapes", 28);
        ObserveRelation(Observer, 'constbranch_blanksecondwhere', Database::"MD RelPair Shapes", 29);
        ObserveRelation(Observer, 'constbranch_datetime', Database::"MD RelPair Shapes", 30);
        // Control: a field of the same table with a relation reads non-zero here (where_four, FieldTable_Where).
        ObserveRelation(Observer, 'constbranch_control', Database::"MD RelPair Shapes", 10);
        Observer.Expect('constbranch_blanksecond', '0/0');
        Observer.Expect('constbranch_blanksecondnamed', '0/0');
        Observer.Expect('constbranch_blanksecondwhere', '0/0');
        Observer.Expect('constbranch_datetime', '0/0');
        Observer.Expect('constbranch_control', '59240/0');
        Observer.Verify();
    end;

    // An if branch whose related table has a where().
    [Test]
    procedure FieldTable_BranchWhere()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'branchwhere_whereconst', Database::"MD RelPair Shapes", 20);
        ObserveRelation(Observer, 'branchwhere_wherefilter', Database::"MD RelPair Shapes", 21);
        ObserveRelation(Observer, 'branchwhere_wherefield', Database::"MD RelPair Shapes", 22);
        ObserveRelation(Observer, 'branchwhere_wherethree', Database::"MD RelPair Shapes", 23);
        ObserveRelation(Observer, 'branchwhere_wherenamed', Database::"MD RelPair Shapes", 24);
        ObserveRelation(Observer, 'branchwhere_whereelse', Database::"MD RelPair Shapes", 25);
        ObserveRelation(Observer, 'branchwhere_constwherefilter', Database::"MD RelPair Shapes", 26);
        // Control: a field of the same table with a relation reads non-zero here (where_four, FieldTable_Where).
        ObserveRelation(Observer, 'branchwhere_control', Database::"MD RelPair Shapes", 10);
        Observer.Expect('branchwhere_whereconst', '0/0');
        Observer.Expect('branchwhere_wherefilter', '0/0');
        Observer.Expect('branchwhere_wherefield', '0/0');
        Observer.Expect('branchwhere_wherethree', '0/0');
        Observer.Expect('branchwhere_wherenamed', '0/0');
        Observer.Expect('branchwhere_whereelse', '0/0');
        Observer.Expect('branchwhere_constwherefilter', '0/0');
        Observer.Expect('branchwhere_control', '59240/0');
        Observer.Verify();
    end;

    // Modify() with a where(), on a field without and with a relation; the last one is a relation with a where() that modify() adds Vendor to.
    [Test]
    procedure FieldTable_ModifyWhere()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'modifywhere_barewhereconst', Database::"MD RelPair Shapes", 31);
        ObserveRelation(Observer, 'modifywhere_barewherefilter', Database::"MD RelPair Shapes", 32);
        ObserveRelation(Observer, 'modifywhere_barewherefield', Database::"MD RelPair Shapes", 33);
        ObserveRelation(Observer, 'modifywhere_barewherefour', Database::"MD RelPair Shapes", 34);
        ObserveRelation(Observer, 'modifywhere_barewherenamed', Database::"MD RelPair Shapes", 35);
        ObserveRelation(Observer, 'modifywhere_vendorthenwhere', Database::"MD RelPair Shapes", 36);
        ObserveRelation(Observer, 'modifywhere_wherethenvendor', Database::"MD RelPair Shapes", 37);
        Observer.Expect('modifywhere_barewhereconst', '59240/0');
        Observer.Expect('modifywhere_barewherefilter', '59240/0');
        Observer.Expect('modifywhere_barewherefield', '59240/0');
        Observer.Expect('modifywhere_barewherefour', '59240/0');
        Observer.Expect('modifywhere_barewherenamed', '59240/1');
        Observer.Expect('modifywhere_vendorthenwhere', '23/0');
        Observer.Expect('modifywhere_wherethenvendor', '59240/0');
        Observer.Verify();
    end;

    // Modify() that gives an if branch with a filter condition to a field without a relation and to one with Customer; the last one is the reverse.
    [Test]
    procedure FieldTable_ModifyFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'modifyfilter_baretoplain', Database::"MD RelPair Shapes", 38);
        ObserveRelation(Observer, 'modifyfilter_baretonamed', Database::"MD RelPair Shapes", 39);
        ObserveRelation(Observer, 'modifyfilter_baretoelse', Database::"MD RelPair Shapes", 40);
        ObserveRelation(Observer, 'modifyfilter_baretowhere', Database::"MD RelPair Shapes", 41);
        ObserveRelation(Observer, 'modifyfilter_customertoplain', Database::"MD RelPair Shapes", 42);
        ObserveRelation(Observer, 'modifyfilter_customertonamed', Database::"MD RelPair Shapes", 43);
        ObserveRelation(Observer, 'modifyfilter_customertoelse', Database::"MD RelPair Shapes", 44);
        ObserveRelation(Observer, 'modifyfilter_filtertocustomer', Database::"MD RelPair Shapes", 45);
        Observer.Expect('modifyfilter_baretoplain', '0/0');
        Observer.Expect('modifyfilter_baretonamed', '0/0');
        Observer.Expect('modifyfilter_baretoelse', '0/0');
        Observer.Expect('modifyfilter_baretowhere', '0/0');
        Observer.Expect('modifyfilter_customertoplain', '18/0');
        Observer.Expect('modifyfilter_customertonamed', '18/0');
        Observer.Expect('modifyfilter_customertoelse', '18/0');
        Observer.Expect('modifyfilter_filtertocustomer', '0/0');
        Observer.Verify();
    end;

    // A field of a table extension of this app's table and of Item Category (Base Application) with one if branch.
    [Test]
    procedure FieldTable_ExtensionFilter()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'extensionfilter_own_plain', Database::"MD RelPair Shapes", 59239);
        ObserveRelation(Observer, 'extensionfilter_own_named', Database::"MD RelPair Shapes", 59240);
        ObserveRelation(Observer, 'extensionfilter_own_else', Database::"MD RelPair Shapes", 59241);
        ObserveRelation(Observer, 'extensionfilter_own_oneconst', Database::"MD RelPair Shapes", 59242);
        ObserveRelation(Observer, 'extensionfilter_baseapp_plain', Database::"Item Category", 59250);
        ObserveRelation(Observer, 'extensionfilter_baseapp_named', Database::"Item Category", 59251);
        ObserveRelation(Observer, 'extensionfilter_baseapp_else', Database::"Item Category", 59252);
        ObserveRelation(Observer, 'extensionfilter_baseapp_oneconst', Database::"Item Category", 59253);
        ObserveRelation(Observer, 'extensionfilter_baseapp_where', Database::"Item Category", 59254);
        // Controls: a plain relation in each of the two table extensions reads non-zero.
        ObserveRelation(Observer, 'extensionfilter_own_control', Database::"MD RelPair Shapes", 59243);
        ObserveRelation(Observer, 'extensionfilter_baseapp_control', Database::"Item Category", 59255);
        Observer.Expect('extensionfilter_own_plain', '0/0');
        Observer.Expect('extensionfilter_own_named', '0/0');
        Observer.Expect('extensionfilter_own_else', '0/0');
        Observer.Expect('extensionfilter_own_oneconst', '0/0');
        Observer.Expect('extensionfilter_baseapp_plain', '0/0');
        Observer.Expect('extensionfilter_baseapp_named', '0/0');
        Observer.Expect('extensionfilter_baseapp_else', '0/0');
        Observer.Expect('extensionfilter_baseapp_oneconst', '0/0');
        Observer.Expect('extensionfilter_baseapp_where', '0/0');
        Observer.Expect('extensionfilter_own_control', '23/0');
        Observer.Expect('extensionfilter_baseapp_control', '23/0');
        Observer.Verify();
    end;

    // A source table with ObsoleteState = Pending.
    [Test]
    procedure FieldTable_PendingSource()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'pendingsource_vendor', 59244, 10);
        ObserveRelation(Observer, 'pendingsource_vendornamed', 59244, 11);
        ObserveRelation(Observer, 'pendingsource_own', 59244, 12);
        ObserveRelation(Observer, 'pendingsource_ownwhere', 59244, 13);
        ObserveRelation(Observer, 'pendingsource_conditional', 59244, 14);
        ObserveRelation(Observer, 'pendingsource_itself', 59244, 15);
        Observer.Expect('pendingsource_vendor', '23/0');
        Observer.Expect('pendingsource_vendornamed', '23/1');
        Observer.Expect('pendingsource_own', '59240/0');
        Observer.Expect('pendingsource_ownwhere', '59240/0');
        Observer.Expect('pendingsource_conditional', '0/0');
        Observer.Expect('pendingsource_itself', '59244/0');
        Observer.Verify();
    end;

    // A source table with ObsoleteState = Removed, also onto a Removed table of the same app.
    [Test]
    procedure FieldTable_RemovedSource()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'removedsource_vendor', 59245, 10);
        ObserveRelation(Observer, 'removedsource_vendornamed', 59245, 11);
        ObserveRelation(Observer, 'removedsource_own', 59245, 12);
        ObserveRelation(Observer, 'removedsource_ownwhere', 59245, 13);
        ObserveRelation(Observer, 'removedsource_conditional', 59245, 14);
        ObserveRelation(Observer, 'removedsource_ontoremoved', 59245, 15);
        ObserveRelation(Observer, 'removedsource_ontoremovedwhere', 59245, 16);
        ObserveRelation(Observer, 'removedsource_ontoremovednamed', 59245, 17);
        Observer.Expect('removedsource_vendor', '23/0');
        Observer.Expect('removedsource_vendornamed', '23/1');
        Observer.Expect('removedsource_own', '59240/0');
        Observer.Expect('removedsource_ownwhere', '59240/0');
        Observer.Expect('removedsource_conditional', '0/0');
        Observer.Expect('removedsource_ontoremoved', '59243/0');
        Observer.Expect('removedsource_ontoremovedwhere', '59243/0');
        Observer.Expect('removedsource_ontoremovednamed', '59243/1');
        Observer.Verify();
    end;

    // A field with ObsoleteState = Removed of a live table, onto a Removed table of the same app.
    [Test]
    procedure FieldTable_RemovedField()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveRelation(Observer, 'removedfield_ontoremoved', 59246, 10);
        ObserveRelation(Observer, 'removedfield_ontoremovedwhere', 59246, 11);
        ObserveRelation(Observer, 'removedfield_ontoremovednamed', 59246, 12);
        Observer.Expect('removedfield_ontoremoved', '59243/0');
        Observer.Expect('removedfield_ontoremovedwhere', '59243/0');
        Observer.Expect('removedfield_ontoremovednamed', '59243/1');
        Observer.Verify();
    end;
}
