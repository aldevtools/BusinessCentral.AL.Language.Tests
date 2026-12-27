// @expect AL0162 | 'OnPreReport' is not a valid trigger
// A report trigger on a report data item.
table 59621 "MNC TN Table 6341"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

report 59622 "MNC TN Report 6341"
{
    dataset
    {
        dataitem(Item; "MNC TN Table 6341")
        {
            column(Id; Id) { }
            trigger OnPreReport()
            begin
            end;
        }
    }
}
