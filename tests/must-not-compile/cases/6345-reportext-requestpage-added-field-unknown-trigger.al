// @expect AL0162 | 'OnBeforeValidate' is not a valid trigger
// OnBeforeValidate belongs to a modify; a request page control that a report extension adds does not take it.
report 55677"MNC TN Report 6345"
{
    requestpage
    {
        layout { area(Content) { field(Fld; Choice) { ApplicationArea = All; } } }
    }

    var
        Choice: Integer;
}

reportextension 55678"MNC TN Report Ext 6345" extends "MNC TN Report 6345"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(Added; AddedChoice)
                {
                    ApplicationArea = All;
                    trigger OnBeforeValidate()
                    begin
                    end;
                }
            }
        }
    }

    var
        AddedChoice: Integer;
}
