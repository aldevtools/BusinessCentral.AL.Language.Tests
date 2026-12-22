// @from 29
// @expect AL0926 | The 'requestpage' section is not valid here. In a report object, the expected section order is: dataset, requestpage, rendering, labels. Metadata sections must appear before var declarations, triggers, and procedures.
// A report whose requestpage comes after rendering and has actions before layout: AL0926 at requestpage only, as 4306.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4883.
table 52981 "MNC SO4308 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

report 52982 "MNC SO4308 R"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultRenderingLayout = Lay1;

    dataset
    {
        dataitem(Row1; "MNC SO4308 T")
        {
            column(Id1; Id) { }
        }
    }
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
    var
        Flag: Boolean;
}
