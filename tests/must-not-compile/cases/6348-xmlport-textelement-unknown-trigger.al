// @expect AL0162 | 'OnAfterAssignField' is not a valid trigger
// A field node trigger on an XMLport textelement.
xmlport 59634 "MNC TN XmlPort 6348"
{
    schema
    {
        textelement(Root)
        {
            trigger OnAfterAssignField()
            begin
            end;
        }
    }
}
