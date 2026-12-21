// @from 29
// @expect AL0926 | The 'layout' section is not valid here. In a requestpage object, the expected section order is: layout, actions. Metadata sections must appear before var declarations, triggers, and procedures.
// A report request page with two layout sections: AL0926 at the second.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4811.
table 56466 "MNC SO4231 T"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

report 56467 "MNC SO4231 R"
{
    ProcessingOnly = true;
    Extensible = true;
    dataset
    {
        dataitem(Row; "MNC SO4231 T")
        {
            column(Id; Id) { }
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
            }
        }
        layout
        {
            area(Content)
            {
            }
        }
    }
}
