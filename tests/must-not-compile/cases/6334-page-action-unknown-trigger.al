// @expect AL0162 | 'OnValidate' is not a valid trigger
// A field trigger on a page action.
page 59606 "MNC TN Page 6334"
{
    actions
    {
        area(Processing)
        {
            action(Act)
            {
                ApplicationArea = All;
                trigger OnValidate()
                begin
                end;
            }
        }
    }
}
