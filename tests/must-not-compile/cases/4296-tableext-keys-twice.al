// @from 29
// @expect AL0926 | The 'keys' section is not valid here. In a tableextension object, the expected section order is: fields, keys, fieldgroups. Metadata sections must appear before var declarations, triggers, and procedures.
// A table extension with fields, then two keys sections: AL0926 at the second.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4872.
table 52955 "MNC SO4296 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

tableextension 52956 "MNC SO4296 TE" extends "MNC SO4296 T"
{
    fields
    {
        field(50001; Extra1; Integer) { }
    }
    keys
    {
        key(ByCode2; Code2) { }
    }
    keys
    {
        key(ByCode3; Code2) { }
    }
}
