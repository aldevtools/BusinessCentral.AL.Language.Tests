// @expect AL0797 | Table 'MNC Moved 5523' is moved. Reason: Moved to another app.. Tag: 1.0.
// A field's TableRelation names a table of the same app whose ObsoleteState is Moved (with MovedTo). The AL compiler rejects the
// relation at the table name. Found for al-runner issue 10956: al-runner compiled the file and ran a test that read the relation.
table 55523 "MNC Moved 5523"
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

table 55524 "MNC Source 5523"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; ToMoved; Code[20]) { TableRelation = "MNC Moved 5523"; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
