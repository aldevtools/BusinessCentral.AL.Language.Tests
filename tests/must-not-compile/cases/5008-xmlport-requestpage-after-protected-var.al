// @from 29
// @expect AL0926 | The 'requestpage' section is not valid here. In a xmlport object, the expected section order is: schema, requestpage. Metadata sections must appear before var declarations, triggers, and procedures.
// An xmlport whose requestpage section comes right after its protected var section (al-runner issue 10466): AL0926 at requestpage.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 5009.
table 58916 "MNC SO5008 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

xmlport 58917 "MNC SO5008 X"
{
    protected var
        X: Integer;

    requestpage
    {
        layout
        {
        }
    }
}
