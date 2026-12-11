// @from 29
// @expect AL0926 | The 'rendering' section is not valid here. In a report object, the expected section order is: dataset, requestpage, rendering, labels. Metadata sections must appear before var declarations, triggers, and procedures.
// A report whose rendering section comes right after its protected var section (al-runner issue 10466): AL0926 at rendering.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4965.
table 58820 "MNC SO4964 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

report 58821 "MNC SO4964 X"
{
    protected var
        X: Integer;

    rendering
    {
        layout(Lay)
        {
            Type = RDLC;
            LayoutFile = 'x.rdl';
        }
    }
}
