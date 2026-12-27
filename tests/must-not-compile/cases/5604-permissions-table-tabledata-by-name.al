// @expect AL0797 | Table 'MNC Moved 5604' is moved. Reason: Moved to another app.. Tag: 1.0.
// The Permissions property of a table names the Moved table (by name).
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57854 "MNC Moved 5604"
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

table 57855 "MNC Perm 5604"
{
    Permissions = tabledata "MNC Moved 5604" = R;
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}
