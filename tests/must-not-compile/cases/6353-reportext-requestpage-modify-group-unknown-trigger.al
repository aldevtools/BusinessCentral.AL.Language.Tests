// @expect AL0162 | 'OnBeforeValidate' is not a valid trigger
// OnBeforeValidate is a trigger of a modify of a field control; a modify of a request page group does not take it.
report 59642 "MNC TN Report 6353"
{
    requestpage
    {
        layout { area(Content) { group(Grp) { field(Fld; Choice) { ApplicationArea = All; } } } }
    }

    var
        Choice: Integer;
}

reportextension 59643 "MNC TN Report Ext 6353" extends "MNC TN Report 6353"
{
    requestpage
    {
        layout
        {
            modify(Grp)
            {
                trigger OnBeforeValidate()
                begin
                end;
            }
        }
    }
}
