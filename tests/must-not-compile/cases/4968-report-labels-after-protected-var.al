// @from 29
// @expect AL0926 | The 'labels' section is not valid here. In a report object, the expected section order is: dataset, requestpage, rendering, labels. Metadata sections must appear before var declarations, triggers, and procedures.
// A report whose labels section comes right after its protected var section (al-runner issue 10466): AL0926 at labels.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4969.
table 58828 "MNC SO4968 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

report 58829 "MNC SO4968 X"
{
    protected var
        X: Integer;

    labels
    {
        Title = 'Title';
    }
}
