// @expect AL0797 | Table 'MNC Moved 5542' is moved. Reason: Moved to another app.. Tag: 1.0.
// A report extension adds a data item over a Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 56450 "MNC Moved 5542"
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

report 56451 "MNC Report 5542"
{
    dataset
    {
        dataitem(Base; Integer) { column(N; Number) { } }
    }
}

reportextension 56452 "MNC ReportExt 5542" extends "MNC Report 5542"
{
    dataset
    {
        add(Base)
        {
            column(Extra; Number) { }
        }
        addlast(Base) { dataitem(D; "MNC Moved 5542") { column(Code; Code) { } } }
    }
}
