// @expect AL0926 | The 'fields' section is not valid here. In a tableextension object, the expected section order is: fields, keys, fieldgroups. Metadata sections must appear before var declarations, triggers, and procedures.
// A table extension with two fields sections: AL0926 at the second.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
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
