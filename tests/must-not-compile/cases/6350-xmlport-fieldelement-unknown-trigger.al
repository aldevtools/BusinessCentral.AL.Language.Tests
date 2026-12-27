// @expect AL0162 | 'OnAfterAssignVariable' is not a valid trigger
// A text node trigger on an XMLport fieldelement.
table 59637 "MNC TN Table 6350"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

xmlport 59638 "MNC TN XmlPort 6350"
{
    schema
    {
        textelement(Root)
        {
            tableelement(Item; "MNC TN Table 6350")
            {
                fieldelement(Id; Item.Id)
                {
                    trigger OnAfterAssignVariable()
                    begin
                    end;
                }
            }
        }
    }
}
