// @from 29
// @expect AL0926 | The 'layout' section is not valid here. In a requestpage object, the expected section order is: layout, actions. Metadata sections must appear before var declarations, triggers, and procedures.
// A report extension request page with two layout sections: AL0926 at the second.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4878.
table 52967 "MNC SO4302 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

report 52968 "MNC SO4302 R"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    Extensible = true;
    DefaultRenderingLayout = Std;

    dataset
    {
        dataitem(Row; "MNC SO4302 T")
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

reportextension 52969 "MNC SO4302 RE" extends "MNC SO4302 R"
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
        layout
        {
            addlast(Content)
            {
                group(Options2)
                {
                    field(Flag2; ExtFlag) { ApplicationArea = All; }
                }
            }
        }
    }
    var
        ExtFlag: Boolean;
}
