// @expect AL0162 | 'OnAfterAssignVariable' is not a valid trigger
// A text node trigger on an XMLport fieldelement.
table 55686"MNC TN Table 6350"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

xmlport 55687"MNC TN XmlPort 6350"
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
