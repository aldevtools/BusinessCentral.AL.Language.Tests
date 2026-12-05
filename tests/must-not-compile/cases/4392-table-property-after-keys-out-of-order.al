// @expect AL0926 | The 'keys' section is not valid here. In a table object, the expected section order is: fields, keys, fieldgroups. Metadata sections must appear before var declarations, triggers, and procedures.
// A table with fields, fieldgroups, keys and a property: AL0926 at keys only.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 54959 "MNC LP4392 T"
{
    fields { field(1; Id; Integer) { } }
    fieldgroups { }
    keys { key(PK; Id) { Clustered = true; } }

    Caption = 'Late';
}
