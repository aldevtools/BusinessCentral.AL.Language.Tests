// @from 29
// @expect AL0926 | The 'dataset' section is not valid here. In a report object, the expected section order is: dataset, requestpage, rendering, labels. Metadata sections must appear before var declarations, triggers, and procedures.
// A report whose procedure comes before its dataset: AL0926 at dataset.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4808.
table 56460 "MNC SO4228 T"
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

report 56461 "MNC SO4228 R"
{
    ProcessingOnly = true;
    Extensible = true;
    procedure P()
    begin
    end;
    dataset
    {
        dataitem(Row; "MNC SO4228 T")
        {
            column(Id; Id) { }
        }
    }
}
