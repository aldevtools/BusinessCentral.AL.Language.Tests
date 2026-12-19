// @from 29
// @expect AL0926 | The 'fields' section is not valid here. In a table object, the expected section order is: fields, keys, fieldgroups. Metadata sections must appear before var declarations, triggers, and procedures.
// A table with a second fields section after keys: AL0926 at the second fields.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4826.
table 56496 "MNC SO4248 T"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
    fields
    {
        field(2; Id2; Integer) { }
    }
}
