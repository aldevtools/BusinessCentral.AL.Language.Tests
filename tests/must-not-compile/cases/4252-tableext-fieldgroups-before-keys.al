// @expect AL0926 | The 'keys' section is not valid here. In a tableextension object, the expected section order is: fields, keys, fieldgroups. Metadata sections must appear before var declarations, triggers, and procedures.
// A table extension whose fieldgroups section comes before its keys: AL0926 at keys.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 56501 "MNC SO4252 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

tableextension 56502 "MNC SO4252 TE" extends "MNC SO4252 T"
{
    fields
    {
        field(54231; Extra; Integer) { }
    }
    fieldgroups
    {
        addlast(DropDown; Extra) { }
    }
    keys
    {
        key(ByExtra; Extra) { }
    }
}
