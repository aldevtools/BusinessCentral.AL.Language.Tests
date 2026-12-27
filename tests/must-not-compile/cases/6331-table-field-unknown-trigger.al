// @expect AL0162 | 'OnInsert' is not a valid trigger
// A table trigger on a table field.
table 59601 "MNC TN Table 6331"
{
    fields
    {
        field(1; Id; Integer)
        {
            trigger OnInsert()
            begin
            end;
        }
    }
    keys { key(PK; Id) { Clustered = true; } }
}
