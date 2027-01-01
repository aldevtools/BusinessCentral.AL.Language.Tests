// @expect AL0797 | Table 'MNC Moved 5568' is moved. Reason: Moved to another app.. Tag: 1.0.
// @expect AL0797 | Table 'MNC Moved 5568' is moved. Reason: Moved to another app.. Tag: 1.0.
// The table that holds the relation is Pending or Removed.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57230 "MNC Moved 5568"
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

table 57231 "MNC Host 5568P"
{
    ObsoleteState = Pending;
    ObsoleteReason = 'r';
    ObsoleteTag = '1.0';

    fields
    {
        field(1; Id; Integer) { }
        field(2; Rel; Code[20]) { TableRelation = "MNC Moved 5568"; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 57241 "MNC Host 5568R"
{
    ObsoleteState = Removed;
    ObsoleteReason = 'r';
    ObsoleteTag = '1.0';

    fields
    {
        field(1; Id; Integer) { }
        field(2; Rel; Code[20]) { TableRelation = "MNC Moved 5568"; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
