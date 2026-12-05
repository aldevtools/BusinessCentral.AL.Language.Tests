// @expect AL0926 | The 'fields' section is not valid here. In a tableextension object, the expected section order is: fields, keys, fieldgroups. Metadata sections must appear before var declarations, triggers, and procedures.
// A table extension whose keys section comes before its fields: AL0926 at fields only; a table extension needs no fields section.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 56499 "MNC SO4251 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

tableextension 56500 "MNC SO4251 TE" extends "MNC SO4251 T"
{
    keys
    {
        key(ByExtra; Extra) { }
    }
    fields
    {
        field(54231; Extra; Integer) { }
    }
}
