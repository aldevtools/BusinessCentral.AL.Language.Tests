// @from 29
// @expect AL0926 | The 'layout' section is not valid here. In a requestpage object, the expected section order is: layout, actions. Metadata sections must appear before var declarations, triggers, and procedures.
// An xmlport request page with two layout sections: AL0926 at the second.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4880.
table 52973 "MNC SO4304 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

xmlport 52974 "MNC SO4304 X"
{
    schema
    {
        textelement(Root1)
        {
            tableelement(Row1; "MNC SO4304 T")
            {
                fieldelement(Id1; Row1.Id) { }
            }
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options1)
                {
                    field(Flag1; Flag) { ApplicationArea = All; }
                }
            }
        }
        layout
        {
            area(Content)
            {
                group(Options2)
                {
                    field(Flag2; Flag) { ApplicationArea = All; }
                }
            }
        }
    }
    var
        Flag: Boolean;
}
