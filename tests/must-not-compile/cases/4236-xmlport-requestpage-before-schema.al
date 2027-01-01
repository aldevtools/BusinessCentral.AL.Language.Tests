// @from 29
// @expect AL0926 | The 'schema' section is not valid here. In a xmlport object, the expected section order is: schema, requestpage. Metadata sections must appear before var declarations, triggers, and procedures.
// An xmlport whose requestpage comes before its schema: AL0926 at schema.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4816.
table 56479 "MNC SO4236 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

xmlport 56480 "MNC SO4236 X"
{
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
    schema
    {
        textelement(Root)
        {
            tableelement(Row; "MNC SO4236 T")
            {
                fieldelement(Id; Row.Id) { }
            }
        }
    }
}
