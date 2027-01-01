// @from 29
// @expect AL0926 | The 'keys' section is not valid here. In a table object, the expected section order is: fields, keys, fieldgroups. Metadata sections must appear before var declarations, triggers, and procedures.
// A table with fields, then fieldgroups before keys: AL0926 at keys.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4871.
table 52954 "MNC SO4295 T"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Code2; Code[20]) { }
    }
    fieldgroups
    {
        fieldgroup(Grp2; Id) { }
    }
    keys
    {
        key(K3; Code2) { }
    }
}
