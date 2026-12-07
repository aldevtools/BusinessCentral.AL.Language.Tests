// @from 29
// @expect AL0926 | The 'dataset' section is not valid here. In a reportextension object, the expected section order is: dataset, requestpage, rendering, labels. Metadata sections must appear before var declarations, triggers, and procedures.
// A report extension whose rendering section comes before its dataset section: AL0926 at dataset.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4863.
table 56582 "MNC SO4287 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

report 56583 "MNC SO4287 R"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    Extensible = true;
    DefaultRenderingLayout = Std;

    dataset
    {
        dataitem(Row; "MNC SO4287 T")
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

reportextension 56584 "MNC SO4287 RE" extends "MNC SO4287 R"
{
    rendering
    {
        layout(Lay1)
        {
            Type = RDLC;
            LayoutFile = 'Lay1.rdl';
        }
    }
    dataset
    {
        add(Row)
        {
            column(Id2; Id) { }
        }
    }
    var
        ExtFlag: Boolean;
}
