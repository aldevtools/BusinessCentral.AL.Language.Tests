// Cross-app fixture A of tests/al-language/objects/table/properties/tablerelation/FieldRelationFieldNoFamilies.al (al-runner issue 10396): the related
// tables of another app than the source, one temporary and one obsolete, a two-field key, and the host table whose fields the main test app
// and cross-app fixture B give a TableRelation with modify() or a table extension. No code uses them; only their Field rows are read.

table 79962 "MD RelFam XA Target"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; F1; Code[20]) { }
        field(3; F2; Code[20]) { }
        field(4; F3; Code[20]) { }
        field(5; F4; Code[20]) { }
        field(6; Name; Text[50]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 79963 "MD RelFam XA Temporary"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;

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

table 79964 "MD RelFam XA Pending"
{
    DataClassification = SystemMetadata;
    ObsoleteState = Pending;
    ObsoleteReason = 'the property is under test';
    ObsoleteTag = '1.0';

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

table 79965 "MD RelFam XA Two Keys"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; F1; Code[20]) { }
    }

    keys
    {
        key(PK; "Code", "Line No.") { Clustered = true; }
    }
}

table 79966 "MD RelFam XA Other"
{
    DataClassification = SystemMetadata;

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

table 79967 "MD RelFam XA Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Kind; Option) { OptionMembers = A,B; }
        field(3; Grp; Code[20]) { }
        // Pattern abab: no relation; the main test app gives one with modify().
        field(10; ABAB_GivesCode20; Code[20]) { }
        field(11; ABAB_GivesCode10; Code[10]) { }
        field(12; ABAB_GivesCode2048; Code[2048]) { }
        field(13; ABAB_GivesText100; Text[100]) { }
        field(14; ABAB_GivesWhereConst; Code[20]) { }
        field(15; ABAB_GivesWhereField; Code[20]) { }
        // Pattern aaab: no relation; the main test app gives one with modify().
        field(20; AAAB_GivesCode20; Code[20]) { }
        field(21; AAAB_GivesCode10; Code[10]) { }
        field(22; AAAB_GivesCode2048; Code[2048]) { }
        field(23; AAAB_GivesText100; Text[100]) { }
        field(24; AAAB_GivesWhereConst; Code[20]) { }
        field(25; AAAB_GivesWhereField; Code[20]) { }
        // Pattern abab: a relation onto "MD RelFam XA Target"; the main test app adds one with modify().
        field(50; ABAB_AddsCode20; Code[20])
        {
            TableRelation = "MD RelFam XA Target";
        }
        field(51; ABAB_AddsCode10; Code[10])
        {
            TableRelation = "MD RelFam XA Target";
        }
        field(52; ABAB_AddsCode2048; Code[2048])
        {
            TableRelation = "MD RelFam XA Target";
        }
        field(53; ABAB_AddsText100; Text[100])
        {
            TableRelation = "MD RelFam XA Target";
        }
        field(54; ABAB_AddsWhereConst; Code[20])
        {
            TableRelation = "MD RelFam XA Target";
        }
        // Pattern aaab: a relation onto "MD RelFam XA Target"; the main test app adds one with modify().
        field(60; AAAB_AddsCode20; Code[20])
        {
            TableRelation = "MD RelFam XA Target";
        }
        field(61; AAAB_AddsCode10; Code[10])
        {
            TableRelation = "MD RelFam XA Target";
        }
        field(62; AAAB_AddsCode2048; Code[2048])
        {
            TableRelation = "MD RelFam XA Target";
        }
        field(63; AAAB_AddsText100; Text[100])
        {
            TableRelation = "MD RelFam XA Target";
        }
        field(64; AAAB_AddsWhereConst; Code[20])
        {
            TableRelation = "MD RelFam XA Target";
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}
