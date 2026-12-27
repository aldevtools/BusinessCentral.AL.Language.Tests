// @expect AL0162 | 'OnValidate' is not a valid trigger
// A modify of a request page field control in a report extension does not take OnValidate.
report 59630 "MNC TN Report 6346"
{
    requestpage
    {
        layout { area(Content) { field(Fld; Choice) { ApplicationArea = All; } } }
    }

    var
        Choice: Integer;
}

reportextension 59631 "MNC TN Report Ext 6346" extends "MNC TN Report 6346"
{
    requestpage
    {
        layout
        {
            modify(Fld)
            {
                trigger OnValidate()
                begin
                end;
            }
        }
    }
}
