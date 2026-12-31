// The rows of the list part, and the one row of the FactBox. Both parts hold them in a temporary table.
table 99952 "Repro Box Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Line No."; Integer)
        {
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "Line No.")
        {
            Clustered = true;
        }
    }
}
