// @expect AL0162 | 'OnInsert' is not a valid trigger
// A table trigger on a field that a table extension adds.
table 59602 "MNC TN Table 6332"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 59603 "MNC TN Table Ext 6332" extends "MNC TN Table 6332"
{
    fields
    {
        field(59603; "MNC Added"; Integer)
        {
            trigger OnInsert()
            begin
            end;
        }
    }
}
