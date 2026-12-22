// @expect AL0797 | Table 'MNC Moved 5607' is moved. Reason: Moved to another app.. Tag: 1.0.
// The Permissions property of a query names the Moved table (by name).
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57860 "MNC Moved 5607"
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

query 57861 "MNC Perm 5607"
{
    Permissions = tabledata "MNC Moved 5607" = R;

    elements
    {
        dataitem(D; "MNC Other 5607")
        {
            column(Id; Id) { }
        }
    }
}

table 57862 "MNC Other 5607"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}
