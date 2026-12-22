// @from 29
// @expect AL0926 | The 'keys' section is not valid here. In a tableextension object, the expected section order is: fields, keys, fieldgroups. Metadata sections must appear before var declarations, triggers, and procedures.
// A table extension whose keys section comes right after its protected var section (al-runner issue 10466): AL0926 at keys.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 5001.
table 58900 "MNC SO5000 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 58901 "MNC SO5000 X" extends "MNC SO5000 T"
{
    protected var
        X: Integer;

    keys
    {
        key(K2; Flag) { }
    }
}
