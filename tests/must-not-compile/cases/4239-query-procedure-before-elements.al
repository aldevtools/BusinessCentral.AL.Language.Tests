// @from 29
// @expect AL0926 | The 'elements' section is not valid here. In a query object, the expected section order is: elements. Metadata sections must appear before var declarations, triggers, and procedures.
// A query whose procedure comes before its elements: AL0926 at elements.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4819.
table 56485 "MNC SO4239 T"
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

query 56486 "MNC SO4239 Q"
{
    QueryType = Normal;
    procedure P()
    begin
    end;
    elements
    {
        dataitem(Row; "MNC SO4239 T")
        {
            column(Id; Id) { }
        }
    }
}
