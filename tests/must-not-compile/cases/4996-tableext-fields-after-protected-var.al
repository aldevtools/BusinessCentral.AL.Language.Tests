// @from 29
// @expect AL0926 | The 'fields' section is not valid here. In a tableextension object, the expected section order is: fields, keys, fieldgroups. Metadata sections must appear before var declarations, triggers, and procedures.
// A table extension whose fields section comes right after its protected var section (al-runner issue 10466): AL0926 at fields.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4997.
table 58892 "MNC SO4996 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 58893 "MNC SO4996 X" extends "MNC SO4996 T"
{
    protected var
        X: Integer;

    fields
    {
        field(50100; Extra; Integer) { }
    }
}
