// @expect AL0107 | Syntax error, identifier expected
// @expect AL0104 | Syntax error, ')' expected
// A CalcFormula with the object id instead of the name is a syntax error, not AL0797. The result does not depend on the Moved state; the case stays as the result the runner cites for the id form.
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
table 57140 "MNC Moved 5565"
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

table 59999 "MNC Host 5565"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Rel; Integer) { FieldClass = FlowField; CalcFormula = count(57140); }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
