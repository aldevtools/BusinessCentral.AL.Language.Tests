// @expect AL0162 | 'OnBeforeValidate' is not a valid trigger
// OnBeforeValidate is a trigger of a modify of a field control; a modify of a part does not take it.
page 59646 "MNC TN Sub Page 6355" { }

page 59647 "MNC TN Page 6355"
{
    layout { area(Content) { part(Lines; "MNC TN Sub Page 6355") { ApplicationArea = All; } } }
}

pageextension 59648 "MNC TN Page Ext 6355" extends "MNC TN Page 6355"
{
    layout
    {
        modify(Lines)
        {
            trigger OnBeforeValidate()
            begin
            end;
        }
    }
}
