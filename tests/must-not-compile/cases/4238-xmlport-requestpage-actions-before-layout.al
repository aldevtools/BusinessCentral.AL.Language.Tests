// @expect AL0926 | The 'layout' section is not valid here. In a requestpage object, the expected section order is: layout, actions. Metadata sections must appear before var declarations, triggers, and procedures.
// An xmlport request page whose actions section comes before its layout section: AL0926 at layout.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 56483 "MNC SO4238 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

xmlport 56484 "MNC SO4238 X"
{
    schema
    {
        textelement(Root)
        {
            tableelement(Row; "MNC SO4238 T")
            {
                fieldelement(Id; Row.Id) { }
            }
        }
    }
    requestpage
    {
        actions
        {
            area(Processing)
            {
            }
        }
        layout
        {
            area(Content)
            {
            }
        }
    }
}
