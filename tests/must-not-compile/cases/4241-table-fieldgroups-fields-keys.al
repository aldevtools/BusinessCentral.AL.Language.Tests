// @from 29
// @expect AL0104 | Syntax error, 'fields' expected
// @expect AL0104 | Syntax error, '{' expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0926 | The 'fields' section is not valid here. In a table object, the expected section order is: fields, keys, fieldgroups. Metadata sections must appear before var declarations, triggers, and procedures.
// @expect AL0926 | The 'keys' section is not valid here. In a table object, the expected section order is: fields, keys, fieldgroups. Metadata sections must appear before var declarations, triggers, and procedures.
// A table whose fieldgroups section comes first: the three AL0104 of a missing fields section at fieldgroups, then AL0926 at fields and keys.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4821.
table 56489 "MNC SO4241 T"
{
    fieldgroups { fieldgroup(DropDown; Id) { } }
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}
