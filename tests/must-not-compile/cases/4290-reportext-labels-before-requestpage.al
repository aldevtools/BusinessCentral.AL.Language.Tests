// @from 29
// @expect AL0926 | The 'requestpage' section is not valid here. In a reportextension object, the expected section order is: dataset, requestpage, rendering, labels. Metadata sections must appear before var declarations, triggers, and procedures.
// A report extension whose labels section comes before its requestpage section: AL0926 at requestpage.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4866.
table 56591 "MNC SO4290 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

report 56592 "MNC SO4290 R"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    Extensible = true;
    DefaultRenderingLayout = Std;

    dataset
    {
        dataitem(Row; "MNC SO4290 T")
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

reportextension 56593 "MNC SO4290 RE" extends "MNC SO4290 R"
{
    labels
    {
        ExtTitle1 = 'Title';
    }
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(Flag2; ExtFlag) { ApplicationArea = All; }
            }
        }
    }
    var
        ExtFlag: Boolean;
}
