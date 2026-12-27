// @from 29
// @expect AL0926 | The 'actions' section is not valid here. In a requestpage object, the expected section order is: layout, actions. Metadata sections must appear before var declarations, triggers, and procedures.
// A report request page with two actions sections: AL0926 at the second.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4877.
table 52965 "MNC SO4301 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

report 52966 "MNC SO4301 R"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row1; "MNC SO4301 T")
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
        actions
        {
            area(Processing)
            {
                action(Run2) { ApplicationArea = All; trigger OnAction() begin end; }
            }
        }
        actions
        {
            area(Processing)
            {
                action(Run3) { ApplicationArea = All; trigger OnAction() begin end; }
            }
        }
    }
    var
        Flag: Boolean;
}
