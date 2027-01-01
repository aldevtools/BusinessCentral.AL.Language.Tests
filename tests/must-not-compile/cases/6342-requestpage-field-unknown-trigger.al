// @expect AL0162 | 'OnInit' is not a valid trigger
// A page trigger on a field control of a request page.
report 55672"MNC TN Report 6342"
{
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Fld; Choice)
                {
                    ApplicationArea = All;
                    trigger OnInit()
                    begin
                    end;
                }
            }
        }
    }

    var
        Choice: Integer;
}
