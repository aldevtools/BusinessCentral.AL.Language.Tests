// Cross-app fixture B of tests/al-language/objects/table/properties/tablerelation/FieldRelationFieldNoFamilies.al (al-runner issue 10396): a related table
// with Access = Internal, and a table extension of fixture A's table 79967 whose fields relate to it. Another app cannot name an Internal
// table, so the only cross-app shape that compiles is this one: the source table in A, the field and the related table in B. No code uses
// them; only their Field rows are read.

table 79968 "MD RelFam XB Internal"
{
    DataClassification = SystemMetadata;
    Access = Internal;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; F1; Code[20]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

tableextension 79969 "MD RelFam XB Host Ext" extends "MD RelFam XA Host"
{
    fields
    {
        field(79968; "MD RelFam XB Internal"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = "MD RelFam XB Internal";
        }
        field(79969; "MD RelFam XB Internal Where"; Code[20])
        {
            DataClassification = SystemMetadata;
            TableRelation = "MD RelFam XB Internal" where(F1 = const('A'));
        }
    }
}
