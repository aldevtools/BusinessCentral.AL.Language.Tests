// @expect AL0162 | 'OnPreReport' is not a valid trigger
// A report trigger on a data item that a report extension adds.
table 55674"MNC TN Table 6344"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

report 55675"MNC TN Report 6344"
{
    dataset { dataitem(Item; "MNC TN Table 6344") { column(Id; Id) { } } }
}

reportextension 55676"MNC TN Report Ext 6344" extends "MNC TN Report 6344"
{
    dataset
    {
        addlast(Item)
        {
            dataitem(Added; "MNC TN Table 6344")
            {
                trigger OnPreReport()
                begin
                end;
            }
        }
    }
}
