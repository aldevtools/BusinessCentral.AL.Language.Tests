// @expect AL0797 | Table 'MNC Moved 5611' is moved. Reason: Moved to another app.. Tag: 1.0.
// The Permissions property of a query names the Moved table (by id).
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57869 "MNC Moved 5611"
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

query 57870 "MNC Perm 5611"
{
    Permissions = tabledata 57869 = R;

    elements
    {
        dataitem(D; "MNC Other 5611")
        {
            column(Id; Id) { }
        }
    }
}

table 57871 "MNC Other 5611"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}
