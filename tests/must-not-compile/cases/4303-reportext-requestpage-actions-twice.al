// @from 29
// @expect AL0926 | The 'actions' section is not valid here. In a requestpage object, the expected section order is: layout, actions. Metadata sections must appear before var declarations, triggers, and procedures.
// A report extension request page with two actions sections: AL0926 at the second.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4879.
table 52970 "MNC SO4303 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

report 52971 "MNC SO4303 R"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    Extensible = true;
    DefaultRenderingLayout = Std;

    dataset
    {
        dataitem(Row; "MNC SO4303 T")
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
    rendering
    {
        layout(Std)
        {
            Type = RDLC;
            LayoutFile = 'Std.rdl';
        }
    }
    labels
    {
        Title = 'Title';
    }
    var
        Flag: Boolean;
}

reportextension 52972 "MNC SO4303 RE" extends "MNC SO4303 R"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                group(Options1)
                {
                    field(Flag1; ExtFlag) { ApplicationArea = All; }
                }
            }
        }
        actions
        {
            addlast(Processing)
            {
                action(Run2) { ApplicationArea = All; trigger OnAction() begin end; }
            }
        }
        actions
        {
            addlast(Processing)
            {
                action(Run3) { ApplicationArea = All; trigger OnAction() begin end; }
            }
        }
    }
    var
        ExtFlag: Boolean;
}
