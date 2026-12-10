// @from 29
// @expect AL0926 | The 'fieldgroups' section is not valid here. In a table object, the expected section order is: fields, keys, fieldgroups. Metadata sections must appear before var declarations, triggers, and procedures.
// A table with fields, then two fieldgroups sections: AL0926 at the second.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4870.
table 56599 "MNC SO4294 T"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Code2; Code[20]) { }
    }
    fieldgroups
    {
        fieldgroup(Grp2; Id) { }
    }
    fieldgroups
    {
        fieldgroup(Grp3; Id) { }
    }
}
