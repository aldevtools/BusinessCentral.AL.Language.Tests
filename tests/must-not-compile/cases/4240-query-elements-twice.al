// @from 29
// @expect AL0926 | The 'elements' section is not valid here. In a query object, the expected section order is: elements. Metadata sections must appear before var declarations, triggers, and procedures.
// A query with two elements sections: AL0926 at the second.
// BC 29's compiler (AL 18.0) gives this; BC 27 and 28: case 4820.
table 56487 "MNC SO4240 T"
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

query 56488 "MNC SO4240 Q"
{
    QueryType = Normal;
    elements
    {
        dataitem(Row; "MNC SO4240 T")
        {
            column(Id; Id) { }
        }
    }
    elements
    {
        dataitem(Row2; "MNC SO4240 T")
        {
            column(Id2; Id) { }
        }
    }
}
