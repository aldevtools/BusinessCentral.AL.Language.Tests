// @expect AL0926 | The 'fieldgroups' section is not valid here. In a tableextension object, the expected section order is: fields, keys, fieldgroups. Metadata sections must appear before var declarations, triggers, and procedures.
// A table extension with two fieldgroups sections: AL0926 at the second.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 52957 "MNC SO4297 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

tableextension 52958 "MNC SO4297 TE" extends "MNC SO4297 T"
{
    fieldgroups
    {
        addlast(DropDown; Code2) { }
    }
    fieldgroups
    {
        addlast(DropDown; Code2) { }
    }
}
