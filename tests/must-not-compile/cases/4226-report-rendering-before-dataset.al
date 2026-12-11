// @from 29
// @expect AL0926 | The 'dataset' section is not valid here. In a report object, the expected section order is: dataset, requestpage, rendering, labels. Metadata sections must appear before var declarations, triggers, and procedures.
// @expect AL0926 | The 'requestpage' section is not valid here. In a report object, the expected section order is: dataset, requestpage, rendering, labels. Metadata sections must appear before var declarations, triggers, and procedures.
// A report with rendering, dataset, requestpage: AL0926 at dataset and at requestpage (requestpage would be in place after dataset alone).
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4806.
table 56456 "MNC SO4226 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

report 56457 "MNC SO4226 R"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = Std;

    rendering
    {
        layout(Std)
        {
            Type = RDLC;
            LayoutFile = 'Std.rdl';
        }
    }
    dataset
    {
        dataitem(Row; "MNC SO4226 T")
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
