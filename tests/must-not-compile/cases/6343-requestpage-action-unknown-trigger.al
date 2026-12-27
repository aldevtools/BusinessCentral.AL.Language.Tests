// @expect AL0162 | 'OnValidate' is not a valid trigger
// A field trigger on an action of a request page.
report 59624 "MNC TN Report 6343"
{
    requestpage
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
}
