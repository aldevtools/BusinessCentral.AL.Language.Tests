// @from 29
// @expect AL0926 | The 'requestpage' section is not valid here. In a reportextension object, the expected section order is: dataset, requestpage, rendering, labels. Metadata sections must appear before var declarations, triggers, and procedures.
// A report extension whose requestpage section comes right after its var section (al-runner issue 10466): AL0926 at requestpage.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4975.
table 58844 "MNC SO4974 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

report 58845 "MNC SO4974 R"
{
    dataset
    {
        dataitem(D; "MNC SO4974 T")
        {
            column(Id; Id) { }
        }
    }
}

reportextension 58846 "MNC SO4974 X" extends "MNC SO4974 R"
{
    var
        X: Integer;

    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(Opt; Opt) { }
            }
        }
    }
}
