// @from 29
// @expect AL0926 | The 'rendering' section is not valid here. In a reportextension object, the expected section order is: dataset, requestpage, rendering, labels. Metadata sections must appear before var declarations, triggers, and procedures.
// A report extension whose rendering section comes right after its protected var section (al-runner issue 10466): AL0926 at rendering.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4981.
table 58862 "MNC SO4980 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

report 58863 "MNC SO4980 R"
{
    dataset
    {
        dataitem(D; "MNC SO4980 T")
        {
            column(Id; Id) { }
        }
    }
}

reportextension 58864 "MNC SO4980 X" extends "MNC SO4980 R"
{
    protected var
        X: Integer;

    rendering
    {
        layout(Lay)
        {
            Type = RDLC;
            LayoutFile = 'x.rdl';
        }
    }
}
