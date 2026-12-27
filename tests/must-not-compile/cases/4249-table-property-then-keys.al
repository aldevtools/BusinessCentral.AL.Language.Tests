// @from 29
// @expect AL0104 | Syntax error, 'fields' expected
// @expect AL0104 | Syntax error, '{' expected
// @expect AL0104 | Syntax error, '}' expected
// @expect AL0926 | The 'fields' section is not valid here. In a table object, the expected section order is: fields, keys, fieldgroups. Metadata sections must appear before var declarations, triggers, and procedures.
// A table with a property, then keys before fields: the three AL0104 at keys, AL0926 at fields.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4827.
table 56497 "MNC SO4249 T"
{
    DataClassification = CustomerContent;
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
    fields
    {
        field(1; Id; Integer) { }
    }
}
