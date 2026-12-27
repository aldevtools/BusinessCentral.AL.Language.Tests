// @expect AL0162 | 'OnBeforeValidate' is not a valid trigger
// OnBeforeValidate is a trigger of a modify of a field control; a modify of a group does not take it.
table 59616 "MNC TN Table 6339"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 59617 "MNC TN Page 6339"
{
    SourceTable = "MNC TN Table 6339";
    layout { area(Content) { group(Grp) { field(Fld; Rec.Id) { ApplicationArea = All; } } } }
}

pageextension 59618 "MNC TN Page Ext 6339" extends "MNC TN Page 6339"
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
