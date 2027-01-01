// @from 29
// @expect AL0926 | The 'requestpage' section is not valid here. In a report object, the expected section order is: dataset, requestpage, rendering, labels. Metadata sections must appear before var declarations, triggers, and procedures.
// @expect AL0926 | The 'dataset' section is not valid here. In a report object, the expected section order is: dataset, requestpage, rendering, labels. Metadata sections must appear before var declarations, triggers, and procedures.
// A report with rendering, then a request page with a property after its layout, then dataset: AL0926 at requestpage and dataset; the request page's property is not flagged.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4909.
table 54955 "MNC LP4390 T"
{
    fields { field(1; Id; Integer) { } field(2; Name; Text[50]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

report 54956 "MNC LP4390 R"
{
    ProcessingOnly = true;

    rendering
    {
    }
    requestpage
    {
        layout
        {
            area(Content) { }
        }

        SaveValues = true;
    }
    dataset
    {
        dataitem(Row; "MNC LP4390 T") { }
    }
}
