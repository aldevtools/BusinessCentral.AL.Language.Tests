// @from 29
// @expect AL0926 | The 'elements' section is not valid here. In a query object, the expected section order is: elements. Metadata sections must appear before var declarations, triggers, and procedures.
// A query whose elements section comes right after its var section (al-runner issue 10466): AL0926 at elements.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 5011.
table 58920 "MNC SO5010 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

query 58921 "MNC SO5010 X"
{
    var
        X: Integer;

    elements
    {
        dataitem(D; "MNC SO5010 T")
        {
            column(Id; Id) { }
        }
    }
}
