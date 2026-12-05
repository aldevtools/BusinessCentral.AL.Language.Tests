// @expect AL0926 | The 'fieldgroups' section is not valid here. In a table object, the expected section order is: fields, keys, fieldgroups. Metadata sections must appear before var declarations, triggers, and procedures.
// A table with fields, then two fieldgroups sections: AL0926 at the second.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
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
