// @from 29
// @expect AL0926 | The 'dataset' section is not valid here. In a reportextension object, the expected section order is: dataset, requestpage, rendering, labels. Metadata sections must appear before var declarations, triggers, and procedures.
// A report extension whose dataset section comes right after its protected var section (al-runner issue 10466): AL0926 at dataset.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4973.
table 58838 "MNC SO4972 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

report 58839 "MNC SO4972 R"
{
    dataset
    {
        dataitem(D; "MNC SO4972 T")
        {
            column(Id; Id) { }
        }
    }
}

reportextension 58840 "MNC SO4972 X" extends "MNC SO4972 R"
{
    protected var
        X: Integer;

    dataset
    {
        add(D)
        {
            column(Flag; Flag) { }
        }
    }
}
