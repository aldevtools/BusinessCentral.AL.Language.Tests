// @expect AL0162 | 'OnBeforeValidate' is not a valid trigger
// OnBeforeValidate belongs to a modify; a field control that a page extension adds does not take it.
table 59608 "MNC TN Table 6336"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[20]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 59609 "MNC TN Page 6336"
{
    SourceTable = "MNC TN Table 6336";
    layout { area(Content) { group(Grp) { field(Fld; Rec.Id) { ApplicationArea = All; } } } }
}

pageextension 59610 "MNC TN Page Ext 6336" extends "MNC TN Page 6336"
{
    layout
    {
        addlast(Grp)
        {
            field(Added; Rec.Name)
            {
                ApplicationArea = All;
                trigger OnBeforeValidate()
                begin
                end;
            }
        }
    }
}
