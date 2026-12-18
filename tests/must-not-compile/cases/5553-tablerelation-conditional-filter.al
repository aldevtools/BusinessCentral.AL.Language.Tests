// @expect AL0797 | Table 'MNC Moved 5553' is moved. Reason: Moved to another app.. Tag: 1.0.
// A conditional TableRelation with a filter() condition names a Moved table (case 5525 uses const()).
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 56780 "MNC Moved 5553"
{
    ObsoleteState = Moved;
    ObsoleteReason = 'Moved to another app.';
    ObsoleteTag = '1.0';
    MovedTo = '5c6d7e8f-1a2b-4c3d-9e0f-a1b2c3d4e5f8';

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Amt; Decimal) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 56781 "MNC Other 5553"
{
    fields
    {
        field(1; "Code"; Code[20]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 56782 "MNC Host 5553"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Rel; Code[20]) { TableRelation = if (Id = filter(1 | 2)) "MNC Moved 5553" else "MNC Other 5553"; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
