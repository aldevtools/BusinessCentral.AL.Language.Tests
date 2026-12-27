// @expect AL0162 | 'OnBeforeAction' is not a valid trigger
// OnBeforeAction belongs to a modify; an action that a page extension adds does not take it.
page 59611 "MNC TN Page 6337"
{
    actions { area(Processing) { action(Act) { ApplicationArea = All; } } }
}

pageextension 59612 "MNC TN Page Ext 6337" extends "MNC TN Page 6337"
{
    actions
    {
        addlast(Processing)
        {
            action(Added)
            {
                ApplicationArea = All;
                trigger OnBeforeAction()
                begin
                end;
            }
        }
    }
}
