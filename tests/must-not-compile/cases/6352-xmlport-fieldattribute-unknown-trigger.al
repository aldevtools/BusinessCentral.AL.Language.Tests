// @expect AL0162 | 'OnAfterAssignVariable' is not a valid trigger
// A text node trigger on an XMLport fieldattribute.
table 59640 "MNC TN Table 6352"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

xmlport 59641 "MNC TN XmlPort 6352"
{
    schema
    {
        textelement(Root)
        {
            tableelement(Item; "MNC TN Table 6352")
            {
                fieldattribute(Id; Item.Id)
                {
                    trigger OnAfterAssignVariable()
                    begin
                    end;
                }
            }
        }
    }
}
