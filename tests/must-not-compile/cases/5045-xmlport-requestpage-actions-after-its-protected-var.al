// @from 29
// @expect AL0926 | The 'actions' section is not valid here. In a requestpage object, the expected section order is: layout, actions. Metadata sections must appear before var declarations, triggers, and procedures.
// An xmlport whose request page has an actions section right after the request page's own protected var section (al-runner issue 10466): AL0926 at actions.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 5046.
table 59204 "MNC SO5045 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

xmlport 59205 "MNC SO5045 X"
{
    schema { textelement(Root) { } }

    requestpage
    {
        protected var
            X: Integer;

        actions
        {
            area(Processing)
            {
                action(Go) { }
            }
        }
    }
}
