// @expect AL0383 | The option value 'C' is not defined on field 'Kind'.
// A TableRelation if-condition const(C) on an Option field whose OptionMembers do not have C (al-runner issue 10864).
table 55766 "MNC TRO Target 5765"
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

table 55767 "MNC TRO Source 5765"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Kind; Option) { OptionMembers = A,B; }
        field(3; Rel; Code[20]) { TableRelation = if (Kind = const(C)) "MNC TRO Target 5765"; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
