// @from 29
// @expect AL0104 | Syntax error, 'fields' expected
// @expect AL0104 | Syntax error, '{' expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0926 | The 'fields' section is not valid here. In a table object, the expected section order is: fields, keys, fieldgroups. Metadata sections must appear before var declarations, triggers, and procedures.
// A table whose keys section comes before its fields: the three AL0104 at keys, AL0926 at fields.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4822.
table 56490 "MNC SO4242 T"
{
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
    fields
    {
        field(1; Id; Integer) { }
    }
}
