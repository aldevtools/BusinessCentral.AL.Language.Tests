// @expect AL0797 | Table 'MNC Moved 5524' is moved. Reason: Moved to another app.. Tag: 1.0.
// A table extension adds a field whose TableRelation names a Moved table of the same app (al-runner issue 10956).
table 55525 "MNC Moved 5524"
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

tableextension 55526 "MNC Customer 5524" extends Customer
{
    fields
    {
        field(55526; "MNC To Moved 5524"; Code[20]) { TableRelation = "MNC Moved 5524"; }
    }
}
