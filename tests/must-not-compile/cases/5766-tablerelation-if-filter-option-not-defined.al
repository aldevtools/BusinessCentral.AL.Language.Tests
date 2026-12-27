// @expect AL0383 | The option value 'C' is not defined on field 'Kind'.
// A TableRelation if-condition filter() that names an option value the Option field does not have (al-runner issue 10864): `A | C`
// on a field whose OptionMembers are A,B. The same relation with filter(A | B) compiles. 3109 has the filter() form for CalcFormula.
table 55768 "MNC TRO Target 5766"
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

table 55769 "MNC TRO Source 5766"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Kind; Option) { OptionMembers = A,B; }
        field(3; Rel; Code[20]) { TableRelation = if (Kind = filter(A | C)) "MNC TRO Target 5766"; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
