// @from 29
// @expect AL0926 | The 'requestpage' section is not valid here. In a report object, the expected section order is: dataset, requestpage, rendering, labels. Metadata sections must appear before var declarations, triggers, and procedures.
// A report whose rendering section comes before its requestpage section: AL0926 at requestpage.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4857.
table 56566 "MNC SO4281 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

report 56567 "MNC SO4281 R"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = Lay1;

    rendering
    {
        layout(Lay1)
        {
            Type = RDLC;
            LayoutFile = 'Lay1.rdl';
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
