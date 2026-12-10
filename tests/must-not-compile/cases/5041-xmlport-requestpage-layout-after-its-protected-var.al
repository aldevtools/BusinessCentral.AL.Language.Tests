// @from 29
// @expect AL0926 | The 'layout' section is not valid here. In a requestpage object, the expected section order is: layout, actions. Metadata sections must appear before var declarations, triggers, and procedures.
// An xmlport whose request page has a layout section right after the request page's own protected var section (al-runner issue 10466): AL0926 at layout.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 5042.
table 59196 "MNC SO5041 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

xmlport 59197 "MNC SO5041 X"
{
    schema { textelement(Root) { } }

    requestpage
    {
        protected var
            X: Integer;

        layout
        {
            area(Content)
            {
                field(Flag; Flag) { }
            }
        }
    }
}
