// @from 29
// @expect AL0926 | The 'layout' section is not valid here. In a requestpage object, the expected section order is: layout, actions. Metadata sections must appear before var declarations, triggers, and procedures.
// A report's request page with actions, layout and a property: AL0926 at the request page's layout only.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4912.
table 54960 "MNC LP4393 T"
{
    fields { field(1; Id; Integer) { } }
}

report 54961 "MNC LP4393 R"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "MNC LP4393 T") { }
    }
    requestpage
    {
        actions { }
        layout { }

        SaveValues = true;
    }
}
