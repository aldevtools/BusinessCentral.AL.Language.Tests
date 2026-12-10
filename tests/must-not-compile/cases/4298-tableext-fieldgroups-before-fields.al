// @from 29
// @expect AL0926 | The 'fields' section is not valid here. In a tableextension object, the expected section order is: fields, keys, fieldgroups. Metadata sections must appear before var declarations, triggers, and procedures.
// A table extension whose fieldgroups section comes before its fields section: AL0926 at fields.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4874.
table 52959 "MNC SO4298 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

tableextension 52960 "MNC SO4298 TE" extends "MNC SO4298 T"
{
    fieldgroups
    {
        addlast(DropDown; Code2) { }
    }
    fields
    {
        field(50002; Extra2; Integer) { }
    }
}
