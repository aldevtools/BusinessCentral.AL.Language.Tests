// @from 29
// @expect AL0926 | The 'requestpage' section is not valid here. In a report object, the expected section order is: dataset, requestpage, rendering, labels. Metadata sections must appear before var declarations, triggers, and procedures.
// A report with dataset, rendering, requestpage and a property: AL0926 at requestpage only.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4910.
table 54957 "MNC LP4391 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

report 54958 "MNC LP4391 R"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "MNC LP4391 T") { }
    }
    rendering
    {
    }
    requestpage
    {
    }

    Caption = 'Late';
}
