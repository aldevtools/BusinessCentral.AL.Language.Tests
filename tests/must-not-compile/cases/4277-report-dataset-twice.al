// @expect AL0926 | The 'dataset' section is not valid here. In a report object, the expected section order is: dataset, requestpage, rendering, labels. Metadata sections must appear before var declarations, triggers, and procedures.
// A report with two dataset sections: AL0926 at the second.
// The AL 30.0 compiler gives the same on BC 27, 28 and 29.
table 56558 "MNC SO4277 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

report 56559 "MNC SO4277 R"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;

    dataset
    {
        dataitem(Row1; "MNC SO4277 T")
        {
            column(Id1; Id) { }
        }
    }
    dataset
    {
        dataitem(Row2; "MNC SO4277 T")
        {
            column(Id2; Id) { }
        }
    }
}
