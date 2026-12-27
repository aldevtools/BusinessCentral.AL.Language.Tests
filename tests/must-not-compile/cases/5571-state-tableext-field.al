// @expect AL0797 | Table 'MNC Moved 5571' is moved. Reason: Moved to another app.. Tag: 1.0.
// @expect AL0797 | Table 'MNC Moved 5571' is moved. Reason: Moved to another app.. Tag: 1.0.
// The table extension field that holds the relation is Pending or Removed.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57320 "MNC Moved 5571"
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

table 57321 "MNC Base 5571P"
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

tableextension 57322 "MNC Ext 5571P" extends "MNC Base 5571P"
{
    fields
    {
        field(57322; Rel; Code[20]) { ObsoleteState = Pending; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; TableRelation = "MNC Moved 5571"; }
    }
}

table 57331 "MNC Base 5571R"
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

tableextension 57332 "MNC Ext 5571R" extends "MNC Base 5571R"
{
    fields
    {
        field(57332; Rel; Code[20]) { ObsoleteState = Removed; ObsoleteReason = 'r'; ObsoleteTag = '1.0'; TableRelation = "MNC Moved 5571"; }
    }
}
