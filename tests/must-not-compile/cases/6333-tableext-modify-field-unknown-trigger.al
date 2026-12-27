// @expect AL0162 | 'OnValidate' is not a valid trigger
// OnValidate is a field trigger; a modify of a field in a table extension does not take it.
table 59604 "MNC TN Table 6333"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

tableextension 59605 "MNC TN Table Ext 6333" extends "MNC TN Table 6333"
{
    fields
    {
        modify(Name)
        {
            trigger OnValidate()
            begin
            end;
        }
    }
}
