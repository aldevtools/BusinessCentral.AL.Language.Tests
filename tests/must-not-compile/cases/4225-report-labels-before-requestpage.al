// @from 29
// @expect AL0926 | The 'requestpage' section is not valid here. In a report object, the expected section order is: dataset, requestpage, rendering, labels. Metadata sections must appear before var declarations, triggers, and procedures.
// A report whose labels section comes before its requestpage: AL0926 at requestpage.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4805.
table 56454 "MNC SO4225 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

report 56455 "MNC SO4225 R"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "MNC SO4225 T")
        {
            column(Id; Id) { }
        }
    }
    labels
    {
        Title = 'Title';
    }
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
    var
        Flag: Boolean;
}
