// @from 29
// @expect AL0926 | The 'schema' section is not valid here. In a xmlport object, the expected section order is: schema, requestpage. Metadata sections must appear before var declarations, triggers, and procedures.
// An xmlport with two schema sections: AL0926 at the second.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4875.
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
