// @from 29
// @expect AL0926 | The 'requestpage' section is not valid here. In a report object, the expected section order is: dataset, requestpage, rendering, labels. Metadata sections must appear before var declarations, triggers, and procedures.
// A report with two requestpage sections, the second with actions before layout: AL0926 at the second requestpage only, as 4306.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4884.
table 52983 "MNC SO4309 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

report 52984 "MNC SO4309 R"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;

    dataset
    {
        dataitem(Row1; "MNC SO4309 T")
        {
            column(Id1; Id) { }
        }
    }
    requestpage
    {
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
    requestpage
    {
        actions
        {
            area(Processing)
            {
                action(Run2) { ApplicationArea = All; trigger OnAction() begin end; }
            }
        }
        layout
        {
            area(Content)
            {
                group(Options2)
                {
                    field(Flag2; Flag) { ApplicationArea = All; }
                }
            }
        }
    }
    var
        Flag: Boolean;
}
