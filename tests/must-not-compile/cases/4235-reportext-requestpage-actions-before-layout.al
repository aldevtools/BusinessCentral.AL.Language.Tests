// @from 29
// @expect AL0926 | The 'layout' section is not valid here. In a requestpage object, the expected section order is: layout, actions. Metadata sections must appear before var declarations, triggers, and procedures.
// A report extension request page whose actions section comes before its layout section: AL0926 at layout.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4815.
table 56476 "MNC SO4235 T"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

report 56477 "MNC SO4235 R"
{
    ProcessingOnly = true;
    Extensible = true;
    dataset
    {
        dataitem(Row; "MNC SO4235 T")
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
            }
        }
        actions
        {
            area(Processing)
            {
            }
        }
    }
}

reportextension 56478 "MNC SO4235 RE" extends "MNC SO4235 R"
{
    dataset
    {
        add(Row)
        {
            column(Id2; Id) { }
        }
    }
    requestpage
    {
        actions
        {
            addlast(Processing)
            {
            }
        }
        layout
        {
            addlast(Content)
            {
            }
        }
    }
}
