// @from 29
// @expect AL0926 | The 'layout' section is not valid here. In a requestpage object, the expected section order is: layout, actions. Metadata sections must appear before var declarations, triggers, and procedures.
// A report whose request page has a layout section right after the request page's own var section (al-runner issue 10466): AL0926 at layout.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 5024.
table 59152 "MNC SO5023 T"
{
    fields { field(1; Id; Integer) { } field(2; Flag; Boolean) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

report 59153 "MNC SO5023 R"
{
    dataset { dataitem(D; "MNC SO5023 T") { } }

    requestpage
    {
        var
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
