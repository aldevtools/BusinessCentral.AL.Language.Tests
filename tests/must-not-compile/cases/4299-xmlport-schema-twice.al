// @expect AL0926 | The 'schema' section is not valid here. In a xmlport object, the expected section order is: schema, requestpage. Metadata sections must appear before var declarations, triggers, and procedures.
// An xmlport with two schema sections: AL0926 at the second.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 52961 "MNC SO4299 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

xmlport 52962 "MNC SO4299 X"
{
    schema
    {
        textelement(Root1)
        {
            tableelement(Row1; "MNC SO4299 T")
            {
                fieldelement(Id1; Row1.Id) { }
            }
        }
    }
    schema
    {
        textelement(Root2)
        {
            tableelement(Row2; "MNC SO4299 T")
            {
                fieldelement(Id2; Row2.Id) { }
            }
        }
    }
}
