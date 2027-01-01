// @expect AL0797 | Table 'MNC Moved 5528' is moved. Reason: Moved to another app.. Tag: 1.0.
// A FlowField CalcFormula (lookup with a where clause) names a Moved table.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 56030 "MNC Moved 5528"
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

table 56031 "MNC Host 5528"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Rel; Code[20]) { FieldClass = FlowField; CalcFormula = lookup("MNC Moved 5528".Code where (Code = field(Id))); }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
