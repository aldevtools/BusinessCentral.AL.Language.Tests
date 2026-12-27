// @expect AL0797 | Table 'MNC Moved 5529' is moved. Reason: Moved to another app.. Tag: 1.0.
// A FlowField of a table extension names a Moved table in its CalcFormula.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 56060 "MNC Moved 5529"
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

table 56061 "MNC Base 5529"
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

tableextension 56062 "MNC Ext 5529" extends "MNC Base 5529"
{
    fields
    {
        field(56062; Total; Integer) { FieldClass = FlowField; CalcFormula = count("MNC Moved 5529"); }
    }
}
