// @from 29
// @expect AL0926 | The 'dataset' section is not valid here. In a reportextension object, the expected section order is: dataset, requestpage, rendering, labels. Metadata sections must appear before var declarations, triggers, and procedures.
// A report extension whose requestpage comes before its dataset: AL0926 at dataset.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4813.
table 56470 "MNC SO4233 T"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

report 56471 "MNC SO4233 R"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    ProcessingOnly = true;
    Extensible = true;

    dataset
    {
        dataitem(Row; "MNC SO4233 T")
        {
            column(Id; Id) { }
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    field(Flag; Flag) { ApplicationArea = All; }
                }
            }
        }
        actions
        {
            area(Processing)
            {
            }
        }
    }
    var
        Flag: Boolean;
}

reportextension 56472 "MNC SO4233 RE" extends "MNC SO4233 R"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(Flag2; Flag2) { ApplicationArea = All; }
            }
        }
    }
    dataset
    {
        add(Row)
        {
            column(Id2; Id) { }
        }
    }
    var
        Flag2: Boolean;
}
