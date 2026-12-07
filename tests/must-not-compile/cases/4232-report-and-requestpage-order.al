// @from 29
// @expect AL0926 | The 'layout' section is not valid here. In a requestpage object, the expected section order is: layout, actions. Metadata sections must appear before var declarations, triggers, and procedures.
// @expect AL0926 | The 'dataset' section is not valid here. In a report object, the expected section order is: dataset, requestpage, rendering, labels. Metadata sections must appear before var declarations, triggers, and procedures.
// A report with requestpage before dataset, whose request page has actions before layout: the two orders are checked apart, AL0926 at each.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4812.
table 56468 "MNC SO4232 T"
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

report 56469 "MNC SO4232 R"
{
    ProcessingOnly = true;
    Extensible = true;
    requestpage
    {
        actions
        {
            area(Processing)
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
    dataset
    {
        dataitem(Row; "MNC SO4232 T")
        {
            column(Id; Id) { }
        }
    }
}
