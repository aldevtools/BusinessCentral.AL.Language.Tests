// @from 29
// @expect AL0926 | The 'labels' section is not valid here. In a reportextension object, the expected section order is: dataset, requestpage, rendering, labels. Metadata sections must appear before var declarations, triggers, and procedures.
// A report extension whose labels section comes right after its var section (al-runner issue 10466): AL0926 at labels.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4983.
table 58868 "MNC SO4982 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

report 58869 "MNC SO4982 R"
{
    dataset
    {
        dataitem(D; "MNC SO4982 T")
        {
            column(Id; Id) { }
        }
    }
}

reportextension 58870 "MNC SO4982 X" extends "MNC SO4982 R"
{
    var
        X: Integer;

    labels
    {
        Title = 'Title';
    }
}
