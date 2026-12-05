// @expect AL0926 | The 'layout' section is not valid here. In a requestpage object, the expected section order is: layout, actions. Metadata sections must appear before var declarations, triggers, and procedures.
// A report request page whose actions section comes before its layout section: AL0926 at layout, with the requestpage order.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 56462 "MNC SO4229 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

report 56463 "MNC SO4229 R"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "MNC SO4229 T")
        {
            column(Id; Id) { }
        }
    }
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
                group(Options)
                {
                    field(Flag; Flag) { ApplicationArea = All; }
                }
            }
        }
    }
    var
        Flag: Boolean;
}
