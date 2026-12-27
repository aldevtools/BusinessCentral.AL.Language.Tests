// @expect AL0383 | The option value ' ' is not defined on field 'Kind'.
// A TableRelation if-condition const(" ") on an Option field that has no blank member (al-runner issue 10864). The same relation
// compiles when the field has the blank member: LTTRArms.Codeunit.al pins `OptionMembers = " ",A` with `if (Opt = const(" "))`.
table 55764 "MNC TRO Target 5764"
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

table 55765 "MNC TRO Source 5764"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Kind; Option) { OptionMembers = A,B; }
        field(3; Rel; Code[20]) { TableRelation = if (Kind = const(" ")) "MNC TRO Target 5764"; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
