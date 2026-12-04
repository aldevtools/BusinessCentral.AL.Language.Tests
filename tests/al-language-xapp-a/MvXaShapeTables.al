// Live tables of cross-app fixture A whose Moved stubs in cross-app fixture B (MvXbShapeStubs.al) differ from them in one fact each:
// 61182's stub has an OnInsert trigger, 61183's stub has a field this table lacks, 61172's stub declares Name as Code[20] instead
// of Text[30]. Test: tests/al-language/table-objects/moved-tables/MvMovedStubShapes.al (al-runner PR 10276, review finding H1).
// local object: the owner app of the table is under test.

table 61182 "LT MV XA Trigger Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 61183 "LT MV XA Extra Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 61172 "LT MV XA Type Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
