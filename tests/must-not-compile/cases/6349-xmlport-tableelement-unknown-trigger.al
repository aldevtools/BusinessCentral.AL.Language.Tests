// @expect AL0162 | 'OnAfterAssignVariable' is not a valid trigger
// A text node trigger on an XMLport tableelement.
table 59635 "MNC TN Table 6349"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

xmlport 59636 "MNC TN XmlPort 6349"
{
    schema
    {
        textelement(Root)
        {
            tableelement(Item; "MNC TN Table 6349")
            {
                trigger OnAfterAssignVariable()
                begin
                end;
            }
        }
    }
}
