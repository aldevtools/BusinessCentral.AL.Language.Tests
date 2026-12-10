// @from 29
// @expect AL0926 | The 'actions' section is not valid here. In a requestpage object, the expected section order is: layout, actions. Metadata sections must appear before var declarations, triggers, and procedures.
// A report extension whose request page has an actions section right after the request page's own var section (al-runner issue 10466): AL0926 at actions.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 5036.
table 59180 "MNC SO5035 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

report 59181 "MNC SO5035 R"
{
    dataset { dataitem(D; "MNC SO5035 T") { } }
}

reportextension 59182 "MNC SO5035 RX" extends "MNC SO5035 R"
{
    requestpage
    {
        var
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
