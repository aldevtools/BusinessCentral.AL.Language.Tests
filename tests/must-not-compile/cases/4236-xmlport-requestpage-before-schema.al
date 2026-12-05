// @expect AL0926 | The 'schema' section is not valid here. In a xmlport object, the expected section order is: schema, requestpage. Metadata sections must appear before var declarations, triggers, and procedures.
// An xmlport whose requestpage comes before its schema: AL0926 at schema.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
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
