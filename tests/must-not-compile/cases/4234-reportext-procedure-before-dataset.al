// @from 29
// @expect AL0926 | The 'dataset' section is not valid here. In a reportextension object, the expected section order is: dataset, requestpage, rendering, labels. Metadata sections must appear before var declarations, triggers, and procedures.
// A report extension whose procedure comes before its dataset: AL0926 at dataset.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4814.
table 56473 "MNC SO4234 T"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

report 56474 "MNC SO4234 R"
{
    ProcessingOnly = true;
    Extensible = true;
    dataset
    {
        dataitem(Row; "MNC SO4234 T")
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
            }
        }
        actions
        {
            area(Processing)
            {
            }
        }
    }
}

reportextension 56475 "MNC SO4234 RE" extends "MNC SO4234 R"
{
    procedure P()
    begin
    end;
    dataset
    {
        add(Row)
        {
            column(Id2; Id) { }
        }
    }
}
