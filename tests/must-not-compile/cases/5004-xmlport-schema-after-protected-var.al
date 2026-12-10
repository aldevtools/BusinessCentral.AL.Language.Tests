// @from 29
// @expect AL0926 | The 'schema' section is not valid here. In a xmlport object, the expected section order is: schema, requestpage. Metadata sections must appear before var declarations, triggers, and procedures.
// An xmlport whose schema section comes right after its protected var section (al-runner issue 10466): AL0926 at schema.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 5005.
table 58908 "MNC SO5004 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

xmlport 58909 "MNC SO5004 X"
{
    protected var
        X: Integer;

    schema
    {
        textelement(Root)
        {
        }
    }
}
