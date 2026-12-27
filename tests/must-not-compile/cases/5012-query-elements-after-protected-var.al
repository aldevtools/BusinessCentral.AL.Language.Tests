// @from 29
// @expect AL0926 | The 'elements' section is not valid here. In a query object, the expected section order is: elements. Metadata sections must appear before var declarations, triggers, and procedures.
// A query whose elements section comes right after its protected var section (al-runner issue 10466): AL0926 at elements.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 5013.
table 58924 "MNC SO5012 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

query 58925 "MNC SO5012 X"
{
    protected var
        X: Integer;

    elements
    {
        dataitem(D; "MNC SO5012 T")
        {
            column(Id; Id) { }
        }
    }
}
