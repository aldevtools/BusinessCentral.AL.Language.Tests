// @from 29
// @expect AL0926 | The 'fields' section is not valid here. In a tableextension object, the expected section order is: fields, keys, fieldgroups. Metadata sections must appear before var declarations, triggers, and procedures.
// A table extension whose fields section comes right after its var section (al-runner issue 10466): AL0926 at fields.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4995.
table 58888 "MNC SO4994 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 58889 "MNC SO4994 X" extends "MNC SO4994 T"
{
    var
        X: Integer;

    fields
    {
        field(50100; Extra; Integer) { }
    }
}
