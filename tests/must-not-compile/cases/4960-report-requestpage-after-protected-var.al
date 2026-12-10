// @from 29
// @expect AL0926 | The 'requestpage' section is not valid here. In a report object, the expected section order is: dataset, requestpage, rendering, labels. Metadata sections must appear before var declarations, triggers, and procedures.
// A report whose requestpage section comes right after its protected var section (al-runner issue 10466): AL0926 at requestpage.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4961.
table 58812 "MNC SO4960 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

report 58813 "MNC SO4960 X"
{
    protected var
        X: Integer;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Flag; Flag) { }
            }
        }
    }
}
