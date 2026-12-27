// @expect AL0162 | 'OnInsert' is not a valid trigger
// A table trigger on a field that a table extension adds.
table 55651"MNC TN Table 6332"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 55652"MNC TN Table Ext 6332" extends "MNC TN Table 6332"
{
    fields
    {
        field(55652;"MNC Added"; Integer)
        {
            trigger OnInsert()
            begin
            end;
        }
    }
}
