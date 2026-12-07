// @from 29
// @expect AL0926 | The 'actions' section is not valid here. In a requestpage object, the expected section order is: layout, actions. Metadata sections must appear before var declarations, triggers, and procedures.
// An xmlport request page with two actions sections: AL0926 at the second.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4881.
table 52975 "MNC SO4305 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

xmlport 52976 "MNC SO4305 X"
{
    schema
    {
        textelement(Root1)
        {
            tableelement(Row1; "MNC SO4305 T")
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
        actions
        {
            area(Processing)
            {
                action(Run2) { ApplicationArea = All; trigger OnAction() begin end; }
            }
        }
        actions
        {
            area(Processing)
            {
                action(Run3) { ApplicationArea = All; trigger OnAction() begin end; }
            }
        }
    }
    var
        Flag: Boolean;
}
