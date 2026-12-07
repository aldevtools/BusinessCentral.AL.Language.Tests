// @from 29
// @expect AL0926 | The 'labels' section is not valid here. In a report object, the expected section order is: dataset, requestpage, rendering, labels. Metadata sections must appear before var declarations, triggers, and procedures.
// A report with two labels sections: AL0926 at the second.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4856.
table 56564 "MNC SO4280 T"
{
    fields { field(1; Id; Integer) { } field(2; Code2; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
    fieldgroups { fieldgroup(DropDown; Id) { } }
}

report 56565 "MNC SO4280 R"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;

    labels
    {
        Title1 = 'Title';
    }
    labels
    {
        Title2 = 'Title';
    }
}
