// @from 29
// @expect AL0926 | The 'fields' section is not valid here. In a tableextension object, the expected section order is: fields, keys, fieldgroups. Metadata sections must appear before var declarations, triggers, and procedures.
// A table extension with two fields sections: AL0926 at the second.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4832.
table 56505 "MNC SO4254 T"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

tableextension 56506 "MNC SO4254 TE" extends "MNC SO4254 T"
{
    fields
    {
        field(54261; Extra; Integer) { }
    }
    fields
    {
        field(54262; Extra2; Integer) { }
    }
}
