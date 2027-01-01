// @expect AL0797 | Table 'MNC Moved 5526' is moved. Reason: Moved to another app.. Tag: 1.0.
// A TableRelation names a field of a Moved table ("MNC Moved 5526"."Code") (al-runner issue 10956).
table 55530 "MNC Moved 5526"
{
    ObsoleteState = Moved;
    ObsoleteReason = 'Moved to another app.';
    ObsoleteTag = '1.0';
    MovedTo = '5c6d7e8f-1a2b-4c3d-9e0f-a1b2c3d4e5f8';

    fields
    {
        field(1; "Code"; Code[20]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 55531 "MNC Source 5526"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; ToMovedCode; Code[20]) { TableRelation = "MNC Moved 5526"."Code"; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
