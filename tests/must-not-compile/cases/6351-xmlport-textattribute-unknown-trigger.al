// @expect AL0162 | 'OnAfterAssignField' is not a valid trigger
// A field node trigger on an XMLport textattribute.
xmlport 59639 "MNC TN XmlPort 6351"
{
    schema
    {
        textelement(Root)
        {
            textattribute(Attr)
            {
                trigger OnAfterAssignField()
                begin
                end;
            }
        }
    }
}
