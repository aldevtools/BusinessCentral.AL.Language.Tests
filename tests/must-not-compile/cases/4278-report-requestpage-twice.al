// @from 29
// @expect AL0926 | The 'requestpage' section is not valid here. In a report object, the expected section order is: dataset, requestpage, rendering, labels. Metadata sections must appear before var declarations, triggers, and procedures.
// A report with two requestpage sections: AL0926 at the second.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4854.
table 56560 "MNC SO4278 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

report 56561 "MNC SO4278 R"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;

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
