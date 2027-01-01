// @expect AL0797 | Table 'MNC Moved 5559' is moved. Reason: Moved to another app.. Tag: 1.0.
// A report data item names the Moved table by its object id.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 56960 "MNC Moved 5559"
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

report 56961 "MNC Report 5559"
{
    dataset
    {
        dataitem(D; 56960) { column(Code; Code) { } }
    }
}
