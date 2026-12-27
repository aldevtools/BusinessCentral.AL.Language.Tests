// @expect AL0162 | 'OnValidate' is not a valid trigger
// A field trigger on a fileuploadaction.
page 59607 "MNC TN Page 6335"
{
    actions
    {
        area(Processing)
        {
            fileuploadaction(Upload)
            {
                ApplicationArea = All;
                trigger OnValidate()
                begin
                end;
            }
        }
    }
}
