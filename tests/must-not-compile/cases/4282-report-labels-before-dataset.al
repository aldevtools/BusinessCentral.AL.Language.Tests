// @from 29
// @expect AL0926 | The 'dataset' section is not valid here. In a report object, the expected section order is: dataset, requestpage, rendering, labels. Metadata sections must appear before var declarations, triggers, and procedures.
// A report whose labels section comes before its dataset section: AL0926 at dataset.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4858.
table 56568 "MNC SO4282 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

report 56569 "MNC SO4282 R"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;

    labels
    {
        Title1 = 'Title';
    }
    dataset
    {
        dataitem(Row2; "MNC SO4282 T")
        {
            column(Id2; Id) { }
        }
    }
}
