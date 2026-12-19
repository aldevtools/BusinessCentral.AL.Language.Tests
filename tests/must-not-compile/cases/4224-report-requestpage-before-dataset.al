// @from 29
// @expect AL0926 | The 'dataset' section is not valid here. In a report object, the expected section order is: dataset, requestpage, rendering, labels. Metadata sections must appear before var declarations, triggers, and procedures.
// A report whose requestpage comes before its dataset: AL0926 at dataset.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4804.
table 56452 "MNC SO4224 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

report 56453 "MNC SO4224 R"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    field(Flag; Flag) { ApplicationArea = All; }
                }
            }
        }
        actions
        {
            area(Processing)
            {
            }
        }
    }
    dataset
    {
        dataitem(Row; "MNC SO4224 T")
        {
            column(Id; Id) { }
        }
    }
    var
        Flag: Boolean;
}
