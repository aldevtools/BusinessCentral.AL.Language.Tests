// @from 29
// @expect AL0926 | The 'requestpage' section is not valid here. In a report object, the expected section order is: dataset, requestpage, rendering, labels. Metadata sections must appear before var declarations, triggers, and procedures.
// A report whose requestpage comes after its var section and has actions before layout: AL0926 at requestpage only; the order inside a request page out of its place is not checked.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4882.
table 52977 "MNC SO4306 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

report 52978 "MNC SO4306 R"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row1; "MNC SO4306 T")
        {
            column(Id1; Id) { }
        }
    }
    var
        Flag: Boolean;

    requestpage
    {
        actions
        {
            area(Processing)
            {
                action(Run1) { ApplicationArea = All; trigger OnAction() begin end; }
            }
        }
        layout
        {
            area(Content)
            {
                group(Options1)
                {
                    field(Flag1; Flag) { ApplicationArea = All; }
                }
            }
        }
    }
}
